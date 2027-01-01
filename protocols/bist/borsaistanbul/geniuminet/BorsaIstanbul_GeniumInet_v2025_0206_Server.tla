------------ MODULE BorsaIstanbul_GeniumInet_v2025_0206_Server -------------
(***************************************************************************)
(* Borsa İstanbul A.Ş. Genium Inet v2025.0206                              *)
(*                                                                         *)
(* Generated from the binary model. A field is the bytes it occupies; an   *)
(* integer is read only where a rule depends on one - a length, a count, a *)
(* message type - which are the dependencies the parse rules run on.       *)
(*                                                                         *)
(* TLC checks that every record decodes back to what was encoded, that it  *)
(* is written with each field where the model places it, that a dispatch   *)
(* selects the message its type names, and that a derived length or count  *)
(* is written from what it describes.                                      *)
(*                                                                         *)
(* Note: TLC evaluates integers in 32 bits, so a field wider than that has *)
(* no range it can enumerate; every field is checked as its bytes, which   *)
(* is exact at any width.                                                  *)
(*                                                                         *)
(* License: MIT No Attribution                                             *)
(*                                                                         *)
(* Note: Sequenced Data Packet fills what is left of the frame Packet      *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: a Server Soup Bin Tcp Packet that ends the session is the last of *)
(* its Server Packet: nothing may follow it.                               *)
(***************************************************************************)
EXTENDS Integers, Sequences

(***************************************************************************)
(* Wire primitives                                                         *)
(***************************************************************************)

Byte == 0 .. 255

(* An unsigned integer, least significant byte first. Read only where a rule *)
(* depends on the value: a length, a count, a message type. *)
RECURSIVE DecodeUIntLE(_)
DecodeUIntLE(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE Head(bytes) + 256 * DecodeUIntLE(Tail(bytes))

RECURSIVE EncodeUIntLE(_, _)
EncodeUIntLE(value, width) ==
    IF width = 0
    THEN << >>
    ELSE <<value % 256>> \o EncodeUIntLE(value \div 256, width - 1)

(* The same, most significant byte first, which is how a big endian protocol writes it *)
RECURSIVE DecodeUIntBE(_)
DecodeUIntBE(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE DecodeUIntBE(SubSeq(bytes, 1, Len(bytes) - 1)) * 256 + bytes[Len(bytes)]

RECURSIVE EncodeUIntBE(_, _)
EncodeUIntBE(value, width) ==
    IF width = 0
    THEN << >>
    ELSE EncodeUIntBE(value \div 256, width - 1) \o <<value % 256>>

(***************************************************************************)
(* A decoder yields the value it read and the bytes left, or fails         *)
(***************************************************************************)

Fail == [ok |-> FALSE]
Ok(value, rest) == [ok |-> TRUE, value |-> value, rest |-> rest]

(* The bytes a field of this width occupies, kept as they lie *)
ReadBytes(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(SubSeq(bytes, 1, width), SubSeq(bytes, width + 1, Len(bytes)))

(* The integer a rule depends on, in the byte order the field states *)
ReadUIntLE(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(DecodeUIntLE(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

ReadUIntBE(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(DecodeUIntBE(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

(* The integer a text protocol writes as the characters of itself: a count of one is *)
(* the character "1", which is the byte 49. Read by its digits, and written back *)
(* zero filled to the width the field states, which is how such a field is filled. *)
Digit == 48 .. 57

RECURSIVE DecodeDigits(_)
DecodeDigits(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE DecodeDigits(SubSeq(bytes, 1, Len(bytes) - 1)) * 10 + (bytes[Len(bytes)] - 48)

RECURSIVE EncodeDigits(_, _)
EncodeDigits(value, width) ==
    IF width = 0
    THEN << >>
    ELSE EncodeDigits(value \div 10, width - 1) \o <<48 + (value % 10)>>

(* A field written as digits that holds anything else is no number, so it is not read: *)
(* the value would not be what the bytes say, and would not write back as them. *)
ReadDigits(bytes, width) ==
    IF Len(bytes) < width \/ \E i \in 1 .. width : bytes[i] \notin Digit
    THEN Fail
    ELSE Ok(DecodeDigits(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

(***************************************************************************)
(* The values a field is checked at: zero, the spaces a text field is      *)
(* padded with, and                                                        *)
(* every bit set, which is where an encoding goes wrong if it goes wrong   *)
(***************************************************************************)

Sample(width) ==
    { [i \in 1 .. width |-> 0],
      [i \in 1 .. width |-> 32],
      [i \in 1 .. width |-> 255] }

(* The bytes a field of no width of its own is checked at: none, one, and a short run *)
SampleBytes == { << >>, <<0>>, <<32, 255>> }

(* The lists a record is checked over: none, one, and a run of two. What a run has *)
(* to get right is reading one entry after another, which two of a kind already say. *)
SampleLists(entries) ==
    { << >> }
        \cup { <<one>> : one \in entries }
        \cup { <<one, one>> : one \in entries }

(***************************************************************************)
(* Debug Packet                                                            *)
(***************************************************************************)

DebugPacket ==
    [ debugText : SampleBytes ]

EncodeDebugPacket(message) ==
    message.debugText

DecodeDebugPacket(bytes) ==
    LET debugText == Ok(bytes, << >>) IN IF ~debugText.ok THEN Fail ELSE
    Ok([ debugText |-> debugText.value ], debugText.rest)

ZeroDebugPacket ==
    [ debugText |-> << >> ]

(* Debug Packet at zero, then each field in turn at the values it is checked at *)
CheckedDebugPacket ==
    { ZeroDebugPacket }
        \cup { [ZeroDebugPacket EXCEPT !.debugText = one] : one \in SampleBytes }

(***************************************************************************)
(* Login Accepted Packet: 30 bytes                                         *)
(***************************************************************************)

LoginAcceptedPacket ==
    [ acceptedSession        : Sample(10),
      acceptedSequenceNumber : Sample(20) ]

EncodeLoginAcceptedPacket(message) ==
    message.acceptedSession
        \o message.acceptedSequenceNumber

DecodeLoginAcceptedPacket(bytes) ==
    LET acceptedSession == ReadBytes(bytes, 10) IN IF ~acceptedSession.ok THEN Fail ELSE
    LET acceptedSequenceNumber == ReadBytes(acceptedSession.rest, 20) IN IF ~acceptedSequenceNumber.ok THEN Fail ELSE
    Ok([ acceptedSession        |-> acceptedSession.value,
         acceptedSequenceNumber |-> acceptedSequenceNumber.value ], acceptedSequenceNumber.rest)

ZeroLoginAcceptedPacket ==
    [ acceptedSession        |-> [i \in 1 .. 10 |-> 0],
      acceptedSequenceNumber |-> [i \in 1 .. 20 |-> 0] ]

(* Login Accepted Packet at zero, then each field in turn at the values it is checked at *)
CheckedLoginAcceptedPacket ==
    { ZeroLoginAcceptedPacket }
        \cup { [ZeroLoginAcceptedPacket EXCEPT !.acceptedSession = one] : one \in Sample(10) }
        \cup { [ZeroLoginAcceptedPacket EXCEPT !.acceptedSequenceNumber = one] : one \in Sample(20) }

(***************************************************************************)
(* Login Rejected Packet: 1 bytes                                          *)
(***************************************************************************)

LoginRejectedPacket ==
    [ rejectReasonCode : Sample(1) ]

EncodeLoginRejectedPacket(message) ==
    message.rejectReasonCode

DecodeLoginRejectedPacket(bytes) ==
    LET rejectReasonCode == ReadBytes(bytes, 1) IN IF ~rejectReasonCode.ok THEN Fail ELSE
    Ok([ rejectReasonCode |-> rejectReasonCode.value ], rejectReasonCode.rest)

ZeroLoginRejectedPacket ==
    [ rejectReasonCode |-> [i \in 1 .. 1 |-> 0] ]

(* Login Rejected Packet at zero, then each field in turn at the values it is checked at *)
CheckedLoginRejectedPacket ==
    { ZeroLoginRejectedPacket }
        \cup { [ZeroLoginRejectedPacket EXCEPT !.rejectReasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Accepted: 136 bytes                                               *)
(***************************************************************************)

OrderAccepted ==
    [ nanoseconds         : Sample(8),
      orderToken          : Sample(14),
      orderBookId         : Sample(4),
      side                : Sample(1),
      orderId             : Sample(8),
      quantity            : Sample(8),
      price               : Sample(4),
      timeInForce         : Sample(1),
      openClose           : Sample(1),
      clientAccount       : Sample(16),
      orderState          : Sample(1),
      customerInfo        : Sample(15),
      exchangeInfoAlpha32 : Sample(32),
      preTradeQuantity    : Sample(8),
      displayQuantity     : Sample(8),
      clientCategory      : Sample(1),
      offHours            : Sample(1),
      smpLevel            : Sample(1),
      smpMethod           : Sample(1),
      smpId               : Sample(3) ]

EncodeOrderAccepted(message) ==
    message.nanoseconds
        \o message.orderToken
        \o message.orderBookId
        \o message.side
        \o message.orderId
        \o message.quantity
        \o message.price
        \o message.timeInForce
        \o message.openClose
        \o message.clientAccount
        \o message.orderState
        \o message.customerInfo
        \o message.exchangeInfoAlpha32
        \o message.preTradeQuantity
        \o message.displayQuantity
        \o message.clientCategory
        \o message.offHours
        \o message.smpLevel
        \o message.smpMethod
        \o message.smpId

DecodeOrderAccepted(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 8) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderToken == ReadBytes(nanoseconds.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET orderBookId == ReadBytes(orderToken.rest, 4) IN IF ~orderBookId.ok THEN Fail ELSE
    LET side == ReadBytes(orderBookId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderId == ReadBytes(side.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderId.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET openClose == ReadBytes(timeInForce.rest, 1) IN IF ~openClose.ok THEN Fail ELSE
    LET clientAccount == ReadBytes(openClose.rest, 16) IN IF ~clientAccount.ok THEN Fail ELSE
    LET orderState == ReadBytes(clientAccount.rest, 1) IN IF ~orderState.ok THEN Fail ELSE
    LET customerInfo == ReadBytes(orderState.rest, 15) IN IF ~customerInfo.ok THEN Fail ELSE
    LET exchangeInfoAlpha32 == ReadBytes(customerInfo.rest, 32) IN IF ~exchangeInfoAlpha32.ok THEN Fail ELSE
    LET preTradeQuantity == ReadBytes(exchangeInfoAlpha32.rest, 8) IN IF ~preTradeQuantity.ok THEN Fail ELSE
    LET displayQuantity == ReadBytes(preTradeQuantity.rest, 8) IN IF ~displayQuantity.ok THEN Fail ELSE
    LET clientCategory == ReadBytes(displayQuantity.rest, 1) IN IF ~clientCategory.ok THEN Fail ELSE
    LET offHours == ReadBytes(clientCategory.rest, 1) IN IF ~offHours.ok THEN Fail ELSE
    LET smpLevel == ReadBytes(offHours.rest, 1) IN IF ~smpLevel.ok THEN Fail ELSE
    LET smpMethod == ReadBytes(smpLevel.rest, 1) IN IF ~smpMethod.ok THEN Fail ELSE
    LET smpId == ReadBytes(smpMethod.rest, 3) IN IF ~smpId.ok THEN Fail ELSE
    Ok([ nanoseconds         |-> nanoseconds.value,
         orderToken          |-> orderToken.value,
         orderBookId         |-> orderBookId.value,
         side                |-> side.value,
         orderId             |-> orderId.value,
         quantity            |-> quantity.value,
         price               |-> price.value,
         timeInForce         |-> timeInForce.value,
         openClose           |-> openClose.value,
         clientAccount       |-> clientAccount.value,
         orderState          |-> orderState.value,
         customerInfo        |-> customerInfo.value,
         exchangeInfoAlpha32 |-> exchangeInfoAlpha32.value,
         preTradeQuantity    |-> preTradeQuantity.value,
         displayQuantity     |-> displayQuantity.value,
         clientCategory      |-> clientCategory.value,
         offHours            |-> offHours.value,
         smpLevel            |-> smpLevel.value,
         smpMethod           |-> smpMethod.value,
         smpId               |-> smpId.value ], smpId.rest)

ZeroOrderAccepted ==
    [ nanoseconds         |-> [i \in 1 .. 8 |-> 0],
      orderToken          |-> [i \in 1 .. 14 |-> 0],
      orderBookId         |-> [i \in 1 .. 4 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      orderId             |-> [i \in 1 .. 8 |-> 0],
      quantity            |-> [i \in 1 .. 8 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      timeInForce         |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 1 |-> 0],
      clientAccount       |-> [i \in 1 .. 16 |-> 0],
      orderState          |-> [i \in 1 .. 1 |-> 0],
      customerInfo        |-> [i \in 1 .. 15 |-> 0],
      exchangeInfoAlpha32 |-> [i \in 1 .. 32 |-> 0],
      preTradeQuantity    |-> [i \in 1 .. 8 |-> 0],
      displayQuantity     |-> [i \in 1 .. 8 |-> 0],
      clientCategory      |-> [i \in 1 .. 1 |-> 0],
      offHours            |-> [i \in 1 .. 1 |-> 0],
      smpLevel            |-> [i \in 1 .. 1 |-> 0],
      smpMethod           |-> [i \in 1 .. 1 |-> 0],
      smpId               |-> [i \in 1 .. 3 |-> 0] ]

(* Order Accepted at zero, then each field in turn at the values it is checked at *)
CheckedOrderAccepted ==
    { ZeroOrderAccepted }
        \cup { [ZeroOrderAccepted EXCEPT !.nanoseconds = one] : one \in Sample(8) }
        \cup { [ZeroOrderAccepted EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderAccepted EXCEPT !.orderBookId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAccepted EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAccepted EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderAccepted EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderAccepted EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.openClose = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.clientAccount = one] : one \in Sample(16) }
        \cup { [ZeroOrderAccepted EXCEPT !.orderState = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.customerInfo = one] : one \in Sample(15) }
        \cup { [ZeroOrderAccepted EXCEPT !.exchangeInfoAlpha32 = one] : one \in Sample(32) }
        \cup { [ZeroOrderAccepted EXCEPT !.preTradeQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderAccepted EXCEPT !.displayQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderAccepted EXCEPT !.clientCategory = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.offHours = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.smpLevel = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.smpMethod = one] : one \in Sample(1) }
        \cup { [ZeroOrderAccepted EXCEPT !.smpId = one] : one \in Sample(3) }

(***************************************************************************)
(* Order Rejected: 26 bytes                                                *)
(***************************************************************************)

OrderRejected ==
    [ nanoseconds : Sample(8),
      orderToken  : Sample(14),
      rejectCode  : Sample(4) ]

EncodeOrderRejected(message) ==
    message.nanoseconds
        \o message.orderToken
        \o message.rejectCode

DecodeOrderRejected(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 8) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderToken == ReadBytes(nanoseconds.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(orderToken.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         orderToken  |-> orderToken.value,
         rejectCode  |-> rejectCode.value ], rejectCode.rest)

ZeroOrderRejected ==
    [ nanoseconds |-> [i \in 1 .. 8 |-> 0],
      orderToken  |-> [i \in 1 .. 14 |-> 0],
      rejectCode  |-> [i \in 1 .. 4 |-> 0] ]

(* Order Rejected at zero, then each field in turn at the values it is checked at *)
CheckedOrderRejected ==
    { ZeroOrderRejected }
        \cup { [ZeroOrderRejected EXCEPT !.nanoseconds = one] : one \in Sample(8) }
        \cup { [ZeroOrderRejected EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderRejected EXCEPT !.rejectCode = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Replaced: 144 bytes                                               *)
(***************************************************************************)

OrderReplaced ==
    [ nanoseconds           : Sample(8),
      replacementOrderToken : Sample(14),
      previousOrderToken    : Sample(14),
      orderBookId           : Sample(4),
      side                  : Sample(1),
      orderId               : Sample(8),
      quantity              : Sample(8),
      price                 : Sample(4),
      timeInForce           : Sample(1),
      replaceOpenClose      : Sample(1),
      clientAccount         : Sample(16),
      orderState            : Sample(1),
      customerInfo          : Sample(15),
      exchangeInfoAlpha32   : Sample(32),
      preTradeQuantity      : Sample(8),
      displayQuantity       : Sample(8),
      clientCategory        : Sample(1) ]

EncodeOrderReplaced(message) ==
    message.nanoseconds
        \o message.replacementOrderToken
        \o message.previousOrderToken
        \o message.orderBookId
        \o message.side
        \o message.orderId
        \o message.quantity
        \o message.price
        \o message.timeInForce
        \o message.replaceOpenClose
        \o message.clientAccount
        \o message.orderState
        \o message.customerInfo
        \o message.exchangeInfoAlpha32
        \o message.preTradeQuantity
        \o message.displayQuantity
        \o message.clientCategory

DecodeOrderReplaced(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 8) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET replacementOrderToken == ReadBytes(nanoseconds.rest, 14) IN IF ~replacementOrderToken.ok THEN Fail ELSE
    LET previousOrderToken == ReadBytes(replacementOrderToken.rest, 14) IN IF ~previousOrderToken.ok THEN Fail ELSE
    LET orderBookId == ReadBytes(previousOrderToken.rest, 4) IN IF ~orderBookId.ok THEN Fail ELSE
    LET side == ReadBytes(orderBookId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderId == ReadBytes(side.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderId.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET replaceOpenClose == ReadBytes(timeInForce.rest, 1) IN IF ~replaceOpenClose.ok THEN Fail ELSE
    LET clientAccount == ReadBytes(replaceOpenClose.rest, 16) IN IF ~clientAccount.ok THEN Fail ELSE
    LET orderState == ReadBytes(clientAccount.rest, 1) IN IF ~orderState.ok THEN Fail ELSE
    LET customerInfo == ReadBytes(orderState.rest, 15) IN IF ~customerInfo.ok THEN Fail ELSE
    LET exchangeInfoAlpha32 == ReadBytes(customerInfo.rest, 32) IN IF ~exchangeInfoAlpha32.ok THEN Fail ELSE
    LET preTradeQuantity == ReadBytes(exchangeInfoAlpha32.rest, 8) IN IF ~preTradeQuantity.ok THEN Fail ELSE
    LET displayQuantity == ReadBytes(preTradeQuantity.rest, 8) IN IF ~displayQuantity.ok THEN Fail ELSE
    LET clientCategory == ReadBytes(displayQuantity.rest, 1) IN IF ~clientCategory.ok THEN Fail ELSE
    Ok([ nanoseconds           |-> nanoseconds.value,
         replacementOrderToken |-> replacementOrderToken.value,
         previousOrderToken    |-> previousOrderToken.value,
         orderBookId           |-> orderBookId.value,
         side                  |-> side.value,
         orderId               |-> orderId.value,
         quantity              |-> quantity.value,
         price                 |-> price.value,
         timeInForce           |-> timeInForce.value,
         replaceOpenClose      |-> replaceOpenClose.value,
         clientAccount         |-> clientAccount.value,
         orderState            |-> orderState.value,
         customerInfo          |-> customerInfo.value,
         exchangeInfoAlpha32   |-> exchangeInfoAlpha32.value,
         preTradeQuantity      |-> preTradeQuantity.value,
         displayQuantity       |-> displayQuantity.value,
         clientCategory        |-> clientCategory.value ], clientCategory.rest)

ZeroOrderReplaced ==
    [ nanoseconds           |-> [i \in 1 .. 8 |-> 0],
      replacementOrderToken |-> [i \in 1 .. 14 |-> 0],
      previousOrderToken    |-> [i \in 1 .. 14 |-> 0],
      orderBookId           |-> [i \in 1 .. 4 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      quantity              |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 4 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      replaceOpenClose      |-> [i \in 1 .. 1 |-> 0],
      clientAccount         |-> [i \in 1 .. 16 |-> 0],
      orderState            |-> [i \in 1 .. 1 |-> 0],
      customerInfo          |-> [i \in 1 .. 15 |-> 0],
      exchangeInfoAlpha32   |-> [i \in 1 .. 32 |-> 0],
      preTradeQuantity      |-> [i \in 1 .. 8 |-> 0],
      displayQuantity       |-> [i \in 1 .. 8 |-> 0],
      clientCategory        |-> [i \in 1 .. 1 |-> 0] ]

(* Order Replaced at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaced ==
    { ZeroOrderReplaced }
        \cup { [ZeroOrderReplaced EXCEPT !.nanoseconds = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaced EXCEPT !.replacementOrderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderReplaced EXCEPT !.previousOrderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderReplaced EXCEPT !.orderBookId = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaced EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderReplaced EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaced EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaced EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaced EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderReplaced EXCEPT !.replaceOpenClose = one] : one \in Sample(1) }
        \cup { [ZeroOrderReplaced EXCEPT !.clientAccount = one] : one \in Sample(16) }
        \cup { [ZeroOrderReplaced EXCEPT !.orderState = one] : one \in Sample(1) }
        \cup { [ZeroOrderReplaced EXCEPT !.customerInfo = one] : one \in Sample(15) }
        \cup { [ZeroOrderReplaced EXCEPT !.exchangeInfoAlpha32 = one] : one \in Sample(32) }
        \cup { [ZeroOrderReplaced EXCEPT !.preTradeQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaced EXCEPT !.displayQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaced EXCEPT !.clientCategory = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Canceled: 36 bytes                                                *)
(***************************************************************************)

OrderCanceled ==
    [ nanoseconds : Sample(8),
      orderToken  : Sample(14),
      orderBookId : Sample(4),
      side        : Sample(1),
      orderId     : Sample(8),
      reason      : Sample(1) ]

EncodeOrderCanceled(message) ==
    message.nanoseconds
        \o message.orderToken
        \o message.orderBookId
        \o message.side
        \o message.orderId
        \o message.reason

DecodeOrderCanceled(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 8) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderToken == ReadBytes(nanoseconds.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET orderBookId == ReadBytes(orderToken.rest, 4) IN IF ~orderBookId.ok THEN Fail ELSE
    LET side == ReadBytes(orderBookId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderId == ReadBytes(side.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET reason == ReadBytes(orderId.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         orderToken  |-> orderToken.value,
         orderBookId |-> orderBookId.value,
         side        |-> side.value,
         orderId     |-> orderId.value,
         reason      |-> reason.value ], reason.rest)

ZeroOrderCanceled ==
    [ nanoseconds |-> [i \in 1 .. 8 |-> 0],
      orderToken  |-> [i \in 1 .. 14 |-> 0],
      orderBookId |-> [i \in 1 .. 4 |-> 0],
      side        |-> [i \in 1 .. 1 |-> 0],
      orderId     |-> [i \in 1 .. 8 |-> 0],
      reason      |-> [i \in 1 .. 1 |-> 0] ]

(* Order Canceled at zero, then each field in turn at the values it is checked at *)
CheckedOrderCanceled ==
    { ZeroOrderCanceled }
        \cup { [ZeroOrderCanceled EXCEPT !.nanoseconds = one] : one \in Sample(8) }
        \cup { [ZeroOrderCanceled EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderCanceled EXCEPT !.orderBookId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCanceled EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderCanceled EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCanceled EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Executed: 67 bytes                                                *)
(***************************************************************************)

OrderExecuted ==
    [ nanoseconds               : Sample(8),
      orderToken                : Sample(14),
      orderBookId               : Sample(4),
      tradedQuantity            : Sample(8),
      tradePrice                : Sample(4),
      matchId                   : Sample(12),
      clientCategory            : Sample(1),
      reservedNumericUnsigned16 : Sample(16) ]

EncodeOrderExecuted(message) ==
    message.nanoseconds
        \o message.orderToken
        \o message.orderBookId
        \o message.tradedQuantity
        \o message.tradePrice
        \o message.matchId
        \o message.clientCategory
        \o message.reservedNumericUnsigned16

DecodeOrderExecuted(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 8) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderToken == ReadBytes(nanoseconds.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET orderBookId == ReadBytes(orderToken.rest, 4) IN IF ~orderBookId.ok THEN Fail ELSE
    LET tradedQuantity == ReadBytes(orderBookId.rest, 8) IN IF ~tradedQuantity.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradedQuantity.rest, 4) IN IF ~tradePrice.ok THEN Fail ELSE
    LET matchId == ReadBytes(tradePrice.rest, 12) IN IF ~matchId.ok THEN Fail ELSE
    LET clientCategory == ReadBytes(matchId.rest, 1) IN IF ~clientCategory.ok THEN Fail ELSE
    LET reservedNumericUnsigned16 == ReadBytes(clientCategory.rest, 16) IN IF ~reservedNumericUnsigned16.ok THEN Fail ELSE
    Ok([ nanoseconds               |-> nanoseconds.value,
         orderToken                |-> orderToken.value,
         orderBookId               |-> orderBookId.value,
         tradedQuantity            |-> tradedQuantity.value,
         tradePrice                |-> tradePrice.value,
         matchId                   |-> matchId.value,
         clientCategory            |-> clientCategory.value,
         reservedNumericUnsigned16 |-> reservedNumericUnsigned16.value ], reservedNumericUnsigned16.rest)

ZeroOrderExecuted ==
    [ nanoseconds               |-> [i \in 1 .. 8 |-> 0],
      orderToken                |-> [i \in 1 .. 14 |-> 0],
      orderBookId               |-> [i \in 1 .. 4 |-> 0],
      tradedQuantity            |-> [i \in 1 .. 8 |-> 0],
      tradePrice                |-> [i \in 1 .. 4 |-> 0],
      matchId                   |-> [i \in 1 .. 12 |-> 0],
      clientCategory            |-> [i \in 1 .. 1 |-> 0],
      reservedNumericUnsigned16 |-> [i \in 1 .. 16 |-> 0] ]

(* Order Executed at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecuted ==
    { ZeroOrderExecuted }
        \cup { [ZeroOrderExecuted EXCEPT !.nanoseconds = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecuted EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderExecuted EXCEPT !.orderBookId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecuted EXCEPT !.tradedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecuted EXCEPT !.tradePrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecuted EXCEPT !.matchId = one] : one \in Sample(12) }
        \cup { [ZeroOrderExecuted EXCEPT !.clientCategory = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecuted EXCEPT !.reservedNumericUnsigned16 = one] : one \in Sample(16) }

(***************************************************************************)
(* Mass Quote Acknowledgement: 51 bytes                                    *)
(***************************************************************************)

MassQuoteAcknowledgement ==
    [ nanoseconds    : Sample(8),
      orderToken     : Sample(14),
      orderBookId    : Sample(4),
      quantity       : Sample(8),
      tradedQuantity : Sample(8),
      price          : Sample(4),
      quoteSide      : Sample(1),
      quoteStatus    : Sample(4) ]

EncodeMassQuoteAcknowledgement(message) ==
    message.nanoseconds
        \o message.orderToken
        \o message.orderBookId
        \o message.quantity
        \o message.tradedQuantity
        \o message.price
        \o message.quoteSide
        \o message.quoteStatus

DecodeMassQuoteAcknowledgement(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 8) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderToken == ReadBytes(nanoseconds.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET orderBookId == ReadBytes(orderToken.rest, 4) IN IF ~orderBookId.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderBookId.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET tradedQuantity == ReadBytes(quantity.rest, 8) IN IF ~tradedQuantity.ok THEN Fail ELSE
    LET price == ReadBytes(tradedQuantity.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET quoteSide == ReadBytes(price.rest, 1) IN IF ~quoteSide.ok THEN Fail ELSE
    LET quoteStatus == ReadBytes(quoteSide.rest, 4) IN IF ~quoteStatus.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         orderToken     |-> orderToken.value,
         orderBookId    |-> orderBookId.value,
         quantity       |-> quantity.value,
         tradedQuantity |-> tradedQuantity.value,
         price          |-> price.value,
         quoteSide      |-> quoteSide.value,
         quoteStatus    |-> quoteStatus.value ], quoteStatus.rest)

ZeroMassQuoteAcknowledgement ==
    [ nanoseconds    |-> [i \in 1 .. 8 |-> 0],
      orderToken     |-> [i \in 1 .. 14 |-> 0],
      orderBookId    |-> [i \in 1 .. 4 |-> 0],
      quantity       |-> [i \in 1 .. 8 |-> 0],
      tradedQuantity |-> [i \in 1 .. 8 |-> 0],
      price          |-> [i \in 1 .. 4 |-> 0],
      quoteSide      |-> [i \in 1 .. 1 |-> 0],
      quoteStatus    |-> [i \in 1 .. 4 |-> 0] ]

(* Mass Quote Acknowledgement at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteAcknowledgement ==
    { ZeroMassQuoteAcknowledgement }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.nanoseconds = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.orderBookId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.tradedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.quoteSide = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteAcknowledgement EXCEPT !.quoteStatus = one] : one \in Sample(4) }

(***************************************************************************)
(* Mass Quote Rejection: 30 bytes                                          *)
(***************************************************************************)

MassQuoteRejection ==
    [ nanoseconds : Sample(8),
      orderToken  : Sample(14),
      orderBookId : Sample(4),
      rejectCode  : Sample(4) ]

EncodeMassQuoteRejection(message) ==
    message.nanoseconds
        \o message.orderToken
        \o message.orderBookId
        \o message.rejectCode

DecodeMassQuoteRejection(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 8) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderToken == ReadBytes(nanoseconds.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET orderBookId == ReadBytes(orderToken.rest, 4) IN IF ~orderBookId.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(orderBookId.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         orderToken  |-> orderToken.value,
         orderBookId |-> orderBookId.value,
         rejectCode  |-> rejectCode.value ], rejectCode.rest)

ZeroMassQuoteRejection ==
    [ nanoseconds |-> [i \in 1 .. 8 |-> 0],
      orderToken  |-> [i \in 1 .. 14 |-> 0],
      orderBookId |-> [i \in 1 .. 4 |-> 0],
      rejectCode  |-> [i \in 1 .. 4 |-> 0] ]

(* Mass Quote Rejection at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteRejection ==
    { ZeroMassQuoteRejection }
        \cup { [ZeroMassQuoteRejection EXCEPT !.nanoseconds = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRejection EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroMassQuoteRejection EXCEPT !.orderBookId = one] : one \in Sample(4) }
        \cup { [ZeroMassQuoteRejection EXCEPT !.rejectCode = one] : one \in Sample(4) }

(***************************************************************************)
(* Sequenced Message, selected by Sequenced Message Type                   *)
(***************************************************************************)

OrderAcceptedCode == 65  \* "A"
OrderRejectedCode == 74  \* "J"
OrderReplacedCode == 85  \* "U"
OrderCanceledCode == 67  \* "C"
OrderExecutedCode == 69  \* "E"
MassQuoteAcknowledgementCode == 75  \* "K"
MassQuoteRejectionCode == 82  \* "R"

SequencedMessage ==
    [ tag : {OrderAcceptedCode}, body : OrderAccepted ]
        \cup [ tag : {OrderRejectedCode}, body : OrderRejected ]
        \cup [ tag : {OrderReplacedCode}, body : OrderReplaced ]
        \cup [ tag : {OrderCanceledCode}, body : OrderCanceled ]
        \cup [ tag : {OrderExecutedCode}, body : OrderExecuted ]
        \cup [ tag : {MassQuoteAcknowledgementCode}, body : MassQuoteAcknowledgement ]
        \cup [ tag : {MassQuoteRejectionCode}, body : MassQuoteRejection ]

EncodeSequencedMessage(message) ==
    CASE message.tag = OrderAcceptedCode -> EncodeOrderAccepted(message.body)
      [] message.tag = OrderRejectedCode -> EncodeOrderRejected(message.body)
      [] message.tag = OrderReplacedCode -> EncodeOrderReplaced(message.body)
      [] message.tag = OrderCanceledCode -> EncodeOrderCanceled(message.body)
      [] message.tag = OrderExecutedCode -> EncodeOrderExecuted(message.body)
      [] message.tag = MassQuoteAcknowledgementCode -> EncodeMassQuoteAcknowledgement(message.body)
      [] message.tag = MassQuoteRejectionCode -> EncodeMassQuoteRejection(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = OrderAcceptedCode -> DecodeOrderAccepted(bytes)
              [] tag = OrderRejectedCode -> DecodeOrderRejected(bytes)
              [] tag = OrderReplacedCode -> DecodeOrderReplaced(bytes)
              [] tag = OrderCanceledCode -> DecodeOrderCanceled(bytes)
              [] tag = OrderExecutedCode -> DecodeOrderExecuted(bytes)
              [] tag = MassQuoteAcknowledgementCode -> DecodeMassQuoteAcknowledgement(bytes)
              [] tag = MassQuoteRejectionCode -> DecodeMassQuoteRejection(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> OrderAcceptedCode, body |-> ZeroOrderAccepted]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> OrderAcceptedCode, body |-> one] : one \in CheckedOrderAccepted }
        \cup { [tag |-> OrderRejectedCode, body |-> one] : one \in CheckedOrderRejected }
        \cup { [tag |-> OrderReplacedCode, body |-> one] : one \in CheckedOrderReplaced }
        \cup { [tag |-> OrderCanceledCode, body |-> one] : one \in CheckedOrderCanceled }
        \cup { [tag |-> OrderExecutedCode, body |-> one] : one \in CheckedOrderExecuted }
        \cup { [tag |-> MassQuoteAcknowledgementCode, body |-> one] : one \in CheckedMassQuoteAcknowledgement }
        \cup { [tag |-> MassQuoteRejectionCode, body |-> one] : one \in CheckedMassQuoteRejection }

(***************************************************************************)
(* Sequenced Data Packet                                                   *)
(***************************************************************************)

SequencedDataPacket ==
    [ sequencedMessage : SequencedMessage ]

EncodeSequencedDataPacket(message) ==
    EncodeUIntBE(message.sequencedMessage.tag, 1)
        \o EncodeSequencedMessage(message.sequencedMessage)

DecodeSequencedDataPacket(bytes) ==
    LET sequencedMessageType == ReadUIntBE(bytes, 1) IN IF ~sequencedMessageType.ok THEN Fail ELSE
    LET sequencedMessage == DecodeSequencedMessage(sequencedMessageType.value, sequencedMessageType.rest) IN IF ~sequencedMessage.ok THEN Fail ELSE
    Ok([ sequencedMessage |-> sequencedMessage.value ], sequencedMessage.rest)

ZeroSequencedDataPacket ==
    [ sequencedMessage |-> ZeroSequencedMessage ]

(* Sequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedSequencedDataPacket ==
    { ZeroSequencedDataPacket }
        \cup { [ZeroSequencedDataPacket EXCEPT !.sequencedMessage = one] : one \in CheckedSequencedMessage }

(***************************************************************************)
(* Server Payload, selected by Server Packet Type                          *)
(***************************************************************************)

DebugPacketCode == 43  \* "+"
LoginAcceptedPacketCode == 65  \* "A"
LoginRejectedPacketCode == 74  \* "J"
SequencedDataPacketCode == 83  \* "S"
ServerHeartbeatCode == 72  \* "H"
EndOfSessionCode == 90  \* "Z"

ServerPayload ==
    [ tag : {DebugPacketCode}, body : DebugPacket ]
        \cup [ tag : {LoginAcceptedPacketCode}, body : LoginAcceptedPacket ]
        \cup [ tag : {LoginRejectedPacketCode}, body : LoginRejectedPacket ]
        \cup [ tag : {SequencedDataPacketCode}, body : SequencedDataPacket ]
        \cup [ tag : {ServerHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {EndOfSessionCode}, body : {[empty |-> 0]} ]

EncodeServerPayload(message) ==
    CASE message.tag = DebugPacketCode -> EncodeDebugPacket(message.body)
      [] message.tag = LoginAcceptedPacketCode -> EncodeLoginAcceptedPacket(message.body)
      [] message.tag = LoginRejectedPacketCode -> EncodeLoginRejectedPacket(message.body)
      [] message.tag = SequencedDataPacketCode -> EncodeSequencedDataPacket(message.body)
      [] message.tag = ServerHeartbeatCode -> << >>
      [] message.tag = EndOfSessionCode -> << >>

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = DebugPacketCode -> DecodeDebugPacket(bytes)
              [] tag = LoginAcceptedPacketCode -> DecodeLoginAcceptedPacket(bytes)
              [] tag = LoginRejectedPacketCode -> DecodeLoginRejectedPacket(bytes)
              [] tag = SequencedDataPacketCode -> DecodeSequencedDataPacket(bytes)
              [] tag = ServerHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = EndOfSessionCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> DebugPacketCode, body |-> one] : one \in CheckedDebugPacket }
        \cup { [tag |-> LoginAcceptedPacketCode, body |-> one] : one \in CheckedLoginAcceptedPacket }
        \cup { [tag |-> LoginRejectedPacketCode, body |-> one] : one \in CheckedLoginRejectedPacket }
        \cup { [tag |-> SequencedDataPacketCode, body |-> one] : one \in CheckedSequencedDataPacket }
        \cup { [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Server Soup Bin Tcp Packet, framed by Packet Length                     *)
(***************************************************************************)

ServerSoupBinTcpPacket ==
    [ serverPayload : ServerPayload ]

EncodeServerSoupBinTcpPacketBody(message) ==
    EncodeUIntBE(message.serverPayload.tag, 1)
        \o EncodeServerPayload(message.serverPayload)

(* Packet Length counts the bytes it frames, so it is written from them *)
EncodeServerSoupBinTcpPacket(message) ==
    LET body == EncodeServerSoupBinTcpPacketBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeServerSoupBinTcpPacketBody(bytes) ==
    LET serverPacketType == ReadUIntBE(bytes, 1) IN IF ~serverPacketType.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(serverPacketType.value, serverPacketType.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerSoupBinTcpPacket(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeServerSoupBinTcpPacketBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerSoupBinTcpPacket ==
    [ serverPayload |-> ZeroServerPayload ]

(* Server Soup Bin Tcp Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerSoupBinTcpPacket ==
    { ZeroServerSoupBinTcpPacket }
        \cup { [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

(* Does a Server Soup Bin Tcp Packet end the session? Nothing may follow one that does *)
EndsSessionServerSoupBinTcpPacket(message) == message.serverPayload.tag \in {EndOfSessionCode}

(* A run of Server Soup Bin Tcp Packet, written one after another *)
RECURSIVE EncodeServerSoupBinTcpPacketList(_)
EncodeServerSoupBinTcpPacketList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerSoupBinTcpPacket(Head(messages)) \o EncodeServerSoupBinTcpPacketList(Tail(messages))

(* As many Server Soup Bin Tcp Packet as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
(* Only the last of them may end the session, so one that does with bytes left fails *)
RECURSIVE ReadServerSoupBinTcpPacketAll(_)
ReadServerSoupBinTcpPacketAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerSoupBinTcpPacket(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE IF EndsSessionServerSoupBinTcpPacket(one.value) /\ one.rest # << >> THEN Fail
             ELSE LET more == ReadServerSoupBinTcpPacketAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Soup Bin Tcp Packet of each kind, for the lists that carry them *)
OneServerSoupBinTcpPacket ==
    { [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> LoginAcceptedPacketCode, body |-> ZeroLoginAcceptedPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> LoginRejectedPacketCode, body |-> ZeroLoginRejectedPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> SequencedDataPacketCode, body |-> ZeroSequencedDataPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]] }

(* The runs of Server Soup Bin Tcp Packet checked: none, one, two of a kind and each kind followed by *)
(* another, keeping those in which only the last may end the session *)
SampleServerSoupBinTcpPacketLists ==
    { run \in SampleLists(OneServerSoupBinTcpPacket) \cup { <<one, other>> : one \in OneServerSoupBinTcpPacket, other \in OneServerSoupBinTcpPacket } :
          \A at \in 1 .. Len(run) - 1 : ~EndsSessionServerSoupBinTcpPacket(run[at]) }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverSoupBinTcpPacket : SampleServerSoupBinTcpPacketLists ]

EncodeServerPacket(message) ==
    EncodeServerSoupBinTcpPacketList(message.serverSoupBinTcpPacket)

DecodeServerPacket(bytes) ==
    LET serverSoupBinTcpPacket == ReadServerSoupBinTcpPacketAll(bytes) IN IF ~serverSoupBinTcpPacket.ok THEN Fail ELSE
    Ok([ serverSoupBinTcpPacket |-> serverSoupBinTcpPacket.value ], serverSoupBinTcpPacket.rest)

ZeroServerPacket ==
    [ serverSoupBinTcpPacket |-> << >> ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverSoupBinTcpPacket = one] : one \in SampleServerSoupBinTcpPacketLists }

(***************************************************************************)
(* What TLC checks                                                         *)
(***************************************************************************)

(* An integer a rule depends on writes its width and reads back what was written *)
RoundTripUIntLE ==
    \A width \in 1 .. 3 :
        \A value \in {0, 1, 255, 256, 65535} :
            (value < 256 ^ width) =>
                /\ Len(EncodeUIntLE(value, width)) = width
                /\ DecodeUIntLE(EncodeUIntLE(value, width)) = value
                /\ Len(EncodeUIntBE(value, width)) = width
                /\ DecodeUIntBE(EncodeUIntBE(value, width)) = value
                /\ \A i \in 1 .. width : EncodeUIntLE(value, width)[i] \in Byte
                /\ \A i \in 1 .. width : EncodeUIntBE(value, width)[i] \in Byte

(* Every Debug Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripDebugPacket ==
    \A message \in CheckedDebugPacket :
        LET read == DecodeDebugPacket(EncodeDebugPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Accepted Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginAcceptedPacket ==
    \A message \in CheckedLoginAcceptedPacket :
        LET read == DecodeLoginAcceptedPacket(EncodeLoginAcceptedPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Rejected Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRejectedPacket ==
    \A message \in CheckedLoginRejectedPacket :
        LET read == DecodeLoginRejectedPacket(EncodeLoginRejectedPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Accepted decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAccepted ==
    \A message \in CheckedOrderAccepted :
        LET read == DecodeOrderAccepted(EncodeOrderAccepted(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Rejected decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderRejected ==
    \A message \in CheckedOrderRejected :
        LET read == DecodeOrderRejected(EncodeOrderRejected(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Replaced decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaced ==
    \A message \in CheckedOrderReplaced :
        LET read == DecodeOrderReplaced(EncodeOrderReplaced(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Canceled decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCanceled ==
    \A message \in CheckedOrderCanceled :
        LET read == DecodeOrderCanceled(EncodeOrderCanceled(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Executed decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecuted ==
    \A message \in CheckedOrderExecuted :
        LET read == DecodeOrderExecuted(EncodeOrderExecuted(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Acknowledgement decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteAcknowledgement ==
    \A message \in CheckedMassQuoteAcknowledgement :
        LET read == DecodeMassQuoteAcknowledgement(EncodeMassQuoteAcknowledgement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Rejection decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteRejection ==
    \A message \in CheckedMassQuoteRejection :
        LET read == DecodeMassQuoteRejection(EncodeMassQuoteRejection(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequenced Data Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedDataPacket ==
    \A message \in CheckedSequencedDataPacket :
        LET read == DecodeSequencedDataPacket(EncodeSequencedDataPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Soup Bin Tcp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripServerSoupBinTcpPacket ==
    \A message \in CheckedServerSoupBinTcpPacket :
        LET read == DecodeServerSoupBinTcpPacket(EncodeServerSoupBinTcpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripServerPacket ==
    \A message \in CheckedServerPacket :
        LET read == DecodeServerPacket(EncodeServerPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Sequenced Message is selected by the Sequenced Message Type it is written under *)
SelectsSequencedMessage ==
    \A message \in CheckedSequencedMessage :
        LET sent == EncodeSequencedMessage(message)
            read == DecodeSequencedMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Server Payload is selected by the Server Packet Type it is written under *)
SelectsServerPayload ==
    \A message \in CheckedServerPayload :
        LET sent == EncodeServerPayload(message)
            read == DecodeServerPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Packet Length is written from the bytes it frames *)
FramesServerSoupBinTcpPacket ==
    \A message \in CheckedServerSoupBinTcpPacket :
        LET bytes == EncodeServerSoupBinTcpPacket(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

(* A Server Soup Bin Tcp Packet that ends the session is the last of its Server Packet: a run with one after it does not decode *)
EndsSessionLastServerSoupBinTcpPacket ==
    \A last \in { one \in OneServerSoupBinTcpPacket : EndsSessionServerSoupBinTcpPacket(one) } :
        \A after \in OneServerSoupBinTcpPacket :
            ~ReadServerSoupBinTcpPacketAll(EncodeServerSoupBinTcpPacketList(<<last, after>>)).ok

(***************************************************************************)
(* Where the model says each byte lies. A round trip holds of a field      *)
(* written and read at the same wrong place, so each record is also held   *)
(* to messages laid out from the model: the widths, the order and the byte *)
(* orders it states, written here as numbers rather than worked out by the *)
(* encoders they check. A byte a field keeps as it lies holds its own      *)
(* position in its record; a length, a count or a type is the bytes the    *)
(* model says it is written as.                                            *)
(***************************************************************************)

(* Bytes from a position on, counted from one, each holding its position *)
Placed(first, width) == [index \in 1 .. width |-> (first + index - 1) % 256]

(* Debug Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidDebugPacket ==
    << [ value |-> [ debugText |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Debug Packet writes every byte where the model places it, and reads it from there *)
LayoutDebugPacket ==
    \A at \in DOMAIN LaidDebugPacket :
        LET laid == LaidDebugPacket[at]
            read == DecodeDebugPacket(laid.sent)
        IN  /\ EncodeDebugPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Accepted Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginAcceptedPacket ==
    << [ value |-> [ acceptedSession        |-> Placed(1, 10),
                     acceptedSequenceNumber |-> Placed(11, 20) ],
         sent  |-> Placed(1, 30) ] >>

(* Login Accepted Packet writes every byte where the model places it, and reads it from there *)
LayoutLoginAcceptedPacket ==
    \A at \in DOMAIN LaidLoginAcceptedPacket :
        LET laid == LaidLoginAcceptedPacket[at]
            read == DecodeLoginAcceptedPacket(laid.sent)
        IN  /\ EncodeLoginAcceptedPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Rejected Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRejectedPacket ==
    << [ value |-> [ rejectReasonCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Rejected Packet writes every byte where the model places it, and reads it from there *)
LayoutLoginRejectedPacket ==
    \A at \in DOMAIN LaidLoginRejectedPacket :
        LET laid == LaidLoginRejectedPacket[at]
            read == DecodeLoginRejectedPacket(laid.sent)
        IN  /\ EncodeLoginRejectedPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Accepted laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAccepted ==
    << [ value |-> [ nanoseconds         |-> Placed(1, 8),
                     orderToken          |-> Placed(9, 14),
                     orderBookId         |-> Placed(23, 4),
                     side                |-> Placed(27, 1),
                     orderId             |-> Placed(28, 8),
                     quantity            |-> Placed(36, 8),
                     price               |-> Placed(44, 4),
                     timeInForce         |-> Placed(48, 1),
                     openClose           |-> Placed(49, 1),
                     clientAccount       |-> Placed(50, 16),
                     orderState          |-> Placed(66, 1),
                     customerInfo        |-> Placed(67, 15),
                     exchangeInfoAlpha32 |-> Placed(82, 32),
                     preTradeQuantity    |-> Placed(114, 8),
                     displayQuantity     |-> Placed(122, 8),
                     clientCategory      |-> Placed(130, 1),
                     offHours            |-> Placed(131, 1),
                     smpLevel            |-> Placed(132, 1),
                     smpMethod           |-> Placed(133, 1),
                     smpId               |-> Placed(134, 3) ],
         sent  |-> Placed(1, 136) ] >>

(* Order Accepted writes every byte where the model places it, and reads it from there *)
LayoutOrderAccepted ==
    \A at \in DOMAIN LaidOrderAccepted :
        LET laid == LaidOrderAccepted[at]
            read == DecodeOrderAccepted(laid.sent)
        IN  /\ EncodeOrderAccepted(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Rejected laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderRejected ==
    << [ value |-> [ nanoseconds |-> Placed(1, 8),
                     orderToken  |-> Placed(9, 14),
                     rejectCode  |-> Placed(23, 4) ],
         sent  |-> Placed(1, 26) ] >>

(* Order Rejected writes every byte where the model places it, and reads it from there *)
LayoutOrderRejected ==
    \A at \in DOMAIN LaidOrderRejected :
        LET laid == LaidOrderRejected[at]
            read == DecodeOrderRejected(laid.sent)
        IN  /\ EncodeOrderRejected(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replaced laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaced ==
    << [ value |-> [ nanoseconds           |-> Placed(1, 8),
                     replacementOrderToken |-> Placed(9, 14),
                     previousOrderToken    |-> Placed(23, 14),
                     orderBookId           |-> Placed(37, 4),
                     side                  |-> Placed(41, 1),
                     orderId               |-> Placed(42, 8),
                     quantity              |-> Placed(50, 8),
                     price                 |-> Placed(58, 4),
                     timeInForce           |-> Placed(62, 1),
                     replaceOpenClose      |-> Placed(63, 1),
                     clientAccount         |-> Placed(64, 16),
                     orderState            |-> Placed(80, 1),
                     customerInfo          |-> Placed(81, 15),
                     exchangeInfoAlpha32   |-> Placed(96, 32),
                     preTradeQuantity      |-> Placed(128, 8),
                     displayQuantity       |-> Placed(136, 8),
                     clientCategory        |-> Placed(144, 1) ],
         sent  |-> Placed(1, 144) ] >>

(* Order Replaced writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaced ==
    \A at \in DOMAIN LaidOrderReplaced :
        LET laid == LaidOrderReplaced[at]
            read == DecodeOrderReplaced(laid.sent)
        IN  /\ EncodeOrderReplaced(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Canceled laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCanceled ==
    << [ value |-> [ nanoseconds |-> Placed(1, 8),
                     orderToken  |-> Placed(9, 14),
                     orderBookId |-> Placed(23, 4),
                     side        |-> Placed(27, 1),
                     orderId     |-> Placed(28, 8),
                     reason      |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Order Canceled writes every byte where the model places it, and reads it from there *)
LayoutOrderCanceled ==
    \A at \in DOMAIN LaidOrderCanceled :
        LET laid == LaidOrderCanceled[at]
            read == DecodeOrderCanceled(laid.sent)
        IN  /\ EncodeOrderCanceled(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecuted ==
    << [ value |-> [ nanoseconds               |-> Placed(1, 8),
                     orderToken                |-> Placed(9, 14),
                     orderBookId               |-> Placed(23, 4),
                     tradedQuantity            |-> Placed(27, 8),
                     tradePrice                |-> Placed(35, 4),
                     matchId                   |-> Placed(39, 12),
                     clientCategory            |-> Placed(51, 1),
                     reservedNumericUnsigned16 |-> Placed(52, 16) ],
         sent  |-> Placed(1, 67) ] >>

(* Order Executed writes every byte where the model places it, and reads it from there *)
LayoutOrderExecuted ==
    \A at \in DOMAIN LaidOrderExecuted :
        LET laid == LaidOrderExecuted[at]
            read == DecodeOrderExecuted(laid.sent)
        IN  /\ EncodeOrderExecuted(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Acknowledgement laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteAcknowledgement ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 8),
                     orderToken     |-> Placed(9, 14),
                     orderBookId    |-> Placed(23, 4),
                     quantity       |-> Placed(27, 8),
                     tradedQuantity |-> Placed(35, 8),
                     price          |-> Placed(43, 4),
                     quoteSide      |-> Placed(47, 1),
                     quoteStatus    |-> Placed(48, 4) ],
         sent  |-> Placed(1, 51) ] >>

(* Mass Quote Acknowledgement writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteAcknowledgement ==
    \A at \in DOMAIN LaidMassQuoteAcknowledgement :
        LET laid == LaidMassQuoteAcknowledgement[at]
            read == DecodeMassQuoteAcknowledgement(laid.sent)
        IN  /\ EncodeMassQuoteAcknowledgement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Rejection laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteRejection ==
    << [ value |-> [ nanoseconds |-> Placed(1, 8),
                     orderToken  |-> Placed(9, 14),
                     orderBookId |-> Placed(23, 4),
                     rejectCode  |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Mass Quote Rejection writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteRejection ==
    \A at \in DOMAIN LaidMassQuoteRejection :
        LET laid == LaidMassQuoteRejection[at]
            read == DecodeMassQuoteRejection(laid.sent)
        IN  /\ EncodeMassQuoteRejection(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedDataPacket ==
    << [ value |-> [ sequencedMessage |-> [tag |-> OrderAcceptedCode, body |-> LaidOrderAccepted[1].value] ],
         sent  |-> <<65>> \o LaidOrderAccepted[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderRejectedCode, body |-> LaidOrderRejected[1].value] ],
         sent  |-> <<74>> \o LaidOrderRejected[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderReplacedCode, body |-> LaidOrderReplaced[1].value] ],
         sent  |-> <<85>> \o LaidOrderReplaced[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderCanceledCode, body |-> LaidOrderCanceled[1].value] ],
         sent  |-> <<67>> \o LaidOrderCanceled[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderExecutedCode, body |-> LaidOrderExecuted[1].value] ],
         sent  |-> <<69>> \o LaidOrderExecuted[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> MassQuoteAcknowledgementCode, body |-> LaidMassQuoteAcknowledgement[1].value] ],
         sent  |-> <<75>> \o LaidMassQuoteAcknowledgement[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> MassQuoteRejectionCode, body |-> LaidMassQuoteRejection[1].value] ],
         sent  |-> <<82>> \o LaidMassQuoteRejection[1].sent ] >>

(* Sequenced Data Packet writes every byte where the model places it, and reads it from there *)
LayoutSequencedDataPacket ==
    \A at \in DOMAIN LaidSequencedDataPacket :
        LET laid == LaidSequencedDataPacket[at]
            read == DecodeSequencedDataPacket(laid.sent)
        IN  /\ EncodeSequencedDataPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Soup Bin Tcp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerSoupBinTcpPacket ==
    << [ value |-> [ serverPayload |-> [tag |-> DebugPacketCode, body |-> LaidDebugPacket[1].value] ],
         sent  |-> <<0, 4, 43>> \o LaidDebugPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LoginAcceptedPacketCode, body |-> LaidLoginAcceptedPacket[1].value] ],
         sent  |-> <<0, 31, 65>> \o LaidLoginAcceptedPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LoginRejectedPacketCode, body |-> LaidLoginRejectedPacket[1].value] ],
         sent  |-> <<0, 2, 74>> \o LaidLoginRejectedPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> SequencedDataPacketCode, body |-> LaidSequencedDataPacket[1].value] ],
         sent  |-> <<0, 138, 83>> \o LaidSequencedDataPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 72>> ],
       [ value |-> [ serverPayload |-> [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 90>> ] >>

(* Server Soup Bin Tcp Packet writes every byte where the model places it, and reads it from there *)
LayoutServerSoupBinTcpPacket ==
    \A at \in DOMAIN LaidServerSoupBinTcpPacket :
        LET laid == LaidServerSoupBinTcpPacket[at]
            read == DecodeServerSoupBinTcpPacket(laid.sent)
        IN  /\ EncodeServerSoupBinTcpPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverSoupBinTcpPacket |-> <<LaidServerSoupBinTcpPacket[1].value, LaidServerSoupBinTcpPacket[2].value>> ],
         sent  |-> LaidServerSoupBinTcpPacket[1].sent \o LaidServerSoupBinTcpPacket[2].sent ] >>

(* Server Packet writes every byte where the model places it, and reads it from there *)
LayoutServerPacket ==
    \A at \in DOMAIN LaidServerPacket :
        LET laid == LaidServerPacket[at]
            read == DecodeServerPacket(laid.sent)
        IN  /\ EncodeServerPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

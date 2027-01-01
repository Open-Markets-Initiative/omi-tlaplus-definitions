---------------------- MODULE Deribit_OrdersApi_v1_4 -----------------------
(***************************************************************************)
(* Coinbase Orders Api v1.4                                                *)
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
(* Logon Message: 67 bytes                                                 *)
(***************************************************************************)

LogonMessage ==
    [ clientId      : Sample(16),
      secret        : Sample(48),
      resetSeqNum   : Sample(1),
      schemaVersion : Sample(2) ]

EncodeLogonMessage(message) ==
    message.clientId
        \o message.secret
        \o message.resetSeqNum
        \o message.schemaVersion

DecodeLogonMessage(bytes) ==
    LET clientId == ReadBytes(bytes, 16) IN IF ~clientId.ok THEN Fail ELSE
    LET secret == ReadBytes(clientId.rest, 48) IN IF ~secret.ok THEN Fail ELSE
    LET resetSeqNum == ReadBytes(secret.rest, 1) IN IF ~resetSeqNum.ok THEN Fail ELSE
    LET schemaVersion == ReadBytes(resetSeqNum.rest, 2) IN IF ~schemaVersion.ok THEN Fail ELSE
    Ok([ clientId      |-> clientId.value,
         secret        |-> secret.value,
         resetSeqNum   |-> resetSeqNum.value,
         schemaVersion |-> schemaVersion.value ], schemaVersion.rest)

ZeroLogonMessage ==
    [ clientId      |-> [i \in 1 .. 16 |-> 0],
      secret        |-> [i \in 1 .. 48 |-> 0],
      resetSeqNum   |-> [i \in 1 .. 1 |-> 0],
      schemaVersion |-> [i \in 1 .. 2 |-> 0] ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.clientId = one] : one \in Sample(16) }
        \cup { [ZeroLogonMessage EXCEPT !.secret = one] : one \in Sample(48) }
        \cup { [ZeroLogonMessage EXCEPT !.resetSeqNum = one] : one \in Sample(1) }
        \cup { [ZeroLogonMessage EXCEPT !.schemaVersion = one] : one \in Sample(2) }

(***************************************************************************)
(* Logon Conf Message: 6 bytes                                             *)
(***************************************************************************)

LogonConfMessage ==
    [ heartbeatIntervalSeconds : Sample(4),
      schemaVersion            : Sample(2) ]

EncodeLogonConfMessage(message) ==
    message.heartbeatIntervalSeconds
        \o message.schemaVersion

DecodeLogonConfMessage(bytes) ==
    LET heartbeatIntervalSeconds == ReadBytes(bytes, 4) IN IF ~heartbeatIntervalSeconds.ok THEN Fail ELSE
    LET schemaVersion == ReadBytes(heartbeatIntervalSeconds.rest, 2) IN IF ~schemaVersion.ok THEN Fail ELSE
    Ok([ heartbeatIntervalSeconds |-> heartbeatIntervalSeconds.value,
         schemaVersion            |-> schemaVersion.value ], schemaVersion.rest)

ZeroLogonConfMessage ==
    [ heartbeatIntervalSeconds |-> [i \in 1 .. 4 |-> 0],
      schemaVersion            |-> [i \in 1 .. 2 |-> 0] ]

(* Logon Conf Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonConfMessage ==
    { ZeroLogonConfMessage }
        \cup { [ZeroLogonConfMessage EXCEPT !.heartbeatIntervalSeconds = one] : one \in Sample(4) }
        \cup { [ZeroLogonConfMessage EXCEPT !.schemaVersion = one] : one \in Sample(2) }

(***************************************************************************)
(* Reason                                                                  *)
(***************************************************************************)

Reason ==
    [ reasonData : SampleBytes ]

EncodeReason(message) ==
    EncodeUIntBE(Len(message.reasonData), 1)
        \o message.reasonData

DecodeReason(bytes) ==
    LET reasonLength == ReadUIntBE(bytes, 1) IN IF ~reasonLength.ok THEN Fail ELSE
    LET reasonData == ReadBytes(reasonLength.rest, reasonLength.value) IN IF ~reasonData.ok THEN Fail ELSE
    Ok([ reasonData |-> reasonData.value ], reasonData.rest)

ZeroReason ==
    [ reasonData |-> << >> ]

(* Reason at zero, then each field in turn at the values it is checked at *)
CheckedReason ==
    { ZeroReason }
        \cup { [ZeroReason EXCEPT !.reasonData = one] : one \in SampleBytes }

(***************************************************************************)
(* Logout Message                                                          *)
(***************************************************************************)

LogoutMessage ==
    [ reason : Reason ]

EncodeLogoutMessage(message) ==
    EncodeReason(message.reason)

DecodeLogoutMessage(bytes) ==
    LET reason == DecodeReason(bytes) IN IF ~reason.ok THEN Fail ELSE
    Ok([ reason |-> reason.value ], reason.rest)

ZeroLogoutMessage ==
    [ reason |-> ZeroReason ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.reason = one] : one \in CheckedReason }

(***************************************************************************)
(* Reason                                                                  *)
(***************************************************************************)

Reason2 ==
    [ reasonData : SampleBytes ]

EncodeReason2(message) ==
    EncodeUIntBE(Len(message.reasonData), 1)
        \o message.reasonData

DecodeReason2(bytes) ==
    LET reasonLength == ReadUIntBE(bytes, 1) IN IF ~reasonLength.ok THEN Fail ELSE
    LET reasonData == ReadBytes(reasonLength.rest, reasonLength.value) IN IF ~reasonData.ok THEN Fail ELSE
    Ok([ reasonData |-> reasonData.value ], reasonData.rest)

ZeroReason2 ==
    [ reasonData |-> << >> ]

(* Reason at zero, then each field in turn at the values it is checked at *)
CheckedReason2 ==
    { ZeroReason2 }
        \cup { [ZeroReason2 EXCEPT !.reasonData = one] : one \in SampleBytes }

(***************************************************************************)
(* Logged Out Message                                                      *)
(***************************************************************************)

LoggedOutMessage ==
    [ reason : Reason2 ]

EncodeLoggedOutMessage(message) ==
    EncodeReason2(message.reason)

DecodeLoggedOutMessage(bytes) ==
    LET reason == DecodeReason2(bytes) IN IF ~reason.ok THEN Fail ELSE
    Ok([ reason |-> reason.value ], reason.rest)

ZeroLoggedOutMessage ==
    [ reason |-> ZeroReason2 ]

(* Logged Out Message at zero, then each field in turn at the values it is checked at *)
CheckedLoggedOutMessage ==
    { ZeroLoggedOutMessage }
        \cup { [ZeroLoggedOutMessage EXCEPT !.reason = one] : one \in CheckedReason2 }

(***************************************************************************)
(* Heartbeat Message: 8 bytes                                              *)
(***************************************************************************)

HeartbeatMessage ==
    [ correlationId : Sample(8) ]

EncodeHeartbeatMessage(message) ==
    message.correlationId

DecodeHeartbeatMessage(bytes) ==
    LET correlationId == ReadBytes(bytes, 8) IN IF ~correlationId.ok THEN Fail ELSE
    Ok([ correlationId |-> correlationId.value ], correlationId.rest)

ZeroHeartbeatMessage ==
    [ correlationId |-> [i \in 1 .. 8 |-> 0] ]

(* Heartbeat Message at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatMessage ==
    { ZeroHeartbeatMessage }
        \cup { [ZeroHeartbeatMessage EXCEPT !.correlationId = one] : one \in Sample(8) }

(***************************************************************************)
(* Test Request Message: 8 bytes                                           *)
(***************************************************************************)

TestRequestMessage ==
    [ correlationId : Sample(8) ]

EncodeTestRequestMessage(message) ==
    message.correlationId

DecodeTestRequestMessage(bytes) ==
    LET correlationId == ReadBytes(bytes, 8) IN IF ~correlationId.ok THEN Fail ELSE
    Ok([ correlationId |-> correlationId.value ], correlationId.rest)

ZeroTestRequestMessage ==
    [ correlationId |-> [i \in 1 .. 8 |-> 0] ]

(* Test Request Message at zero, then each field in turn at the values it is checked at *)
CheckedTestRequestMessage ==
    { ZeroTestRequestMessage }
        \cup { [ZeroTestRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }

(***************************************************************************)
(* Resend Request Message: 16 bytes                                        *)
(***************************************************************************)

ResendRequestMessage ==
    [ fromSequenceNumber : Sample(8),
      toSequenceNumber   : Sample(8) ]

EncodeResendRequestMessage(message) ==
    message.fromSequenceNumber
        \o message.toSequenceNumber

DecodeResendRequestMessage(bytes) ==
    LET fromSequenceNumber == ReadBytes(bytes, 8) IN IF ~fromSequenceNumber.ok THEN Fail ELSE
    LET toSequenceNumber == ReadBytes(fromSequenceNumber.rest, 8) IN IF ~toSequenceNumber.ok THEN Fail ELSE
    Ok([ fromSequenceNumber |-> fromSequenceNumber.value,
         toSequenceNumber   |-> toSequenceNumber.value ], toSequenceNumber.rest)

ZeroResendRequestMessage ==
    [ fromSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      toSequenceNumber   |-> [i \in 1 .. 8 |-> 0] ]

(* Resend Request Message at zero, then each field in turn at the values it is checked at *)
CheckedResendRequestMessage ==
    { ZeroResendRequestMessage }
        \cup { [ZeroResendRequestMessage EXCEPT !.fromSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroResendRequestMessage EXCEPT !.toSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Gap Fill Message: 8 bytes                                               *)
(***************************************************************************)

GapFillMessage ==
    [ newSequenceNumber : Sample(8) ]

EncodeGapFillMessage(message) ==
    message.newSequenceNumber

DecodeGapFillMessage(bytes) ==
    LET newSequenceNumber == ReadBytes(bytes, 8) IN IF ~newSequenceNumber.ok THEN Fail ELSE
    Ok([ newSequenceNumber |-> newSequenceNumber.value ], newSequenceNumber.rest)

ZeroGapFillMessage ==
    [ newSequenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Gap Fill Message at zero, then each field in turn at the values it is checked at *)
CheckedGapFillMessage ==
    { ZeroGapFillMessage }
        \cup { [ZeroGapFillMessage EXCEPT !.newSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Details                                                                 *)
(***************************************************************************)

Details ==
    [ detailsData : SampleBytes ]

EncodeDetails(message) ==
    EncodeUIntBE(Len(message.detailsData), 1)
        \o message.detailsData

DecodeDetails(bytes) ==
    LET detailsLength == ReadUIntBE(bytes, 1) IN IF ~detailsLength.ok THEN Fail ELSE
    LET detailsData == ReadBytes(detailsLength.rest, detailsLength.value) IN IF ~detailsData.ok THEN Fail ELSE
    Ok([ detailsData |-> detailsData.value ], detailsData.rest)

ZeroDetails ==
    [ detailsData |-> << >> ]

(* Details at zero, then each field in turn at the values it is checked at *)
CheckedDetails ==
    { ZeroDetails }
        \cup { [ZeroDetails EXCEPT !.detailsData = one] : one \in SampleBytes }

(***************************************************************************)
(* Reject Message                                                          *)
(***************************************************************************)

RejectMessage ==
    [ refSequenceNumber : Sample(8),
      rejectReason      : Sample(1),
      details           : Details ]

EncodeRejectMessage(message) ==
    message.refSequenceNumber
        \o message.rejectReason
        \o EncodeDetails(message.details)

DecodeRejectMessage(bytes) ==
    LET refSequenceNumber == ReadBytes(bytes, 8) IN IF ~refSequenceNumber.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(refSequenceNumber.rest, 1) IN IF ~rejectReason.ok THEN Fail ELSE
    LET details == DecodeDetails(rejectReason.rest) IN IF ~details.ok THEN Fail ELSE
    Ok([ refSequenceNumber |-> refSequenceNumber.value,
         rejectReason      |-> rejectReason.value,
         details           |-> details.value ], details.rest)

ZeroRejectMessage ==
    [ refSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      rejectReason      |-> [i \in 1 .. 1 |-> 0],
      details           |-> ZeroDetails ]

(* Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectMessage ==
    { ZeroRejectMessage }
        \cup { [ZeroRejectMessage EXCEPT !.refSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectReason = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.details = one] : one \in CheckedDetails }

(***************************************************************************)
(* Quantity: 9 bytes                                                       *)
(***************************************************************************)

Quantity ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeQuantity(message) ==
    message.mantissa
        \o message.exponent

DecodeQuantity(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroQuantity ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuantity ==
    { ZeroQuantity }
        \cup { [ZeroQuantity EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroQuantity EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Show Qty: 9 bytes                                                       *)
(***************************************************************************)

ShowQty ==
    [ mantissaOptional : Sample(8),
      exponent         : Sample(1) ]

EncodeShowQty(message) ==
    message.mantissaOptional
        \o message.exponent

DecodeShowQty(bytes) ==
    LET mantissaOptional == ReadBytes(bytes, 8) IN IF ~mantissaOptional.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissaOptional.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissaOptional |-> mantissaOptional.value,
         exponent         |-> exponent.value ], exponent.rest)

ZeroShowQty ==
    [ mantissaOptional |-> [i \in 1 .. 8 |-> 0],
      exponent         |-> [i \in 1 .. 1 |-> 0] ]

(* Show Qty at zero, then each field in turn at the values it is checked at *)
CheckedShowQty ==
    { ZeroShowQty }
        \cup { [ZeroShowQty EXCEPT !.mantissaOptional = one] : one \in Sample(8) }
        \cup { [ZeroShowQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Request Message: 63 bytes                                     *)
(***************************************************************************)

NewOrderRequestMessage ==
    [ clientOrderId         : Sample(8),
      correlationId         : Sample(8),
      instrumentId          : Sample(8),
      price                 : Sample(8),
      quantity              : Quantity,
      showQty               : ShowQty,
      selfMatchPreventionId : Sample(8),
      side                  : Sample(1),
      timeInForce           : Sample(1),
      flagsOrderFlags       : Sample(2),
      selfTradingMode       : Sample(1) ]

EncodeNewOrderRequestMessage(message) ==
    message.clientOrderId
        \o message.correlationId
        \o message.instrumentId
        \o message.price
        \o EncodeQuantity(message.quantity)
        \o EncodeShowQty(message.showQty)
        \o message.selfMatchPreventionId
        \o message.side
        \o message.timeInForce
        \o message.flagsOrderFlags
        \o message.selfTradingMode

DecodeNewOrderRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(correlationId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == DecodeQuantity(price.rest) IN IF ~quantity.ok THEN Fail ELSE
    LET showQty == DecodeShowQty(quantity.rest) IN IF ~showQty.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(showQty.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET side == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(side.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET flagsOrderFlags == ReadBytes(timeInForce.rest, 2) IN IF ~flagsOrderFlags.ok THEN Fail ELSE
    LET selfTradingMode == ReadBytes(flagsOrderFlags.rest, 1) IN IF ~selfTradingMode.ok THEN Fail ELSE
    Ok([ clientOrderId         |-> clientOrderId.value,
         correlationId         |-> correlationId.value,
         instrumentId          |-> instrumentId.value,
         price                 |-> price.value,
         quantity              |-> quantity.value,
         showQty               |-> showQty.value,
         selfMatchPreventionId |-> selfMatchPreventionId.value,
         side                  |-> side.value,
         timeInForce           |-> timeInForce.value,
         flagsOrderFlags       |-> flagsOrderFlags.value,
         selfTradingMode       |-> selfTradingMode.value ], selfTradingMode.rest)

ZeroNewOrderRequestMessage ==
    [ clientOrderId         |-> [i \in 1 .. 8 |-> 0],
      correlationId         |-> [i \in 1 .. 8 |-> 0],
      instrumentId          |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      quantity              |-> ZeroQuantity,
      showQty               |-> ZeroShowQty,
      selfMatchPreventionId |-> [i \in 1 .. 8 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      flagsOrderFlags       |-> [i \in 1 .. 2 |-> 0],
      selfTradingMode       |-> [i \in 1 .. 1 |-> 0] ]

(* New Order Request Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderRequestMessage ==
    { ZeroNewOrderRequestMessage }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.quantity = one] : one \in CheckedQuantity }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.showQty = one] : one \in CheckedShowQty }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.flagsOrderFlags = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderRequestMessage EXCEPT !.selfTradingMode = one] : one \in Sample(1) }

(***************************************************************************)
(* Quantity: 9 bytes                                                       *)
(***************************************************************************)

Quantity2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeQuantity2(message) ==
    message.mantissa
        \o message.exponent

DecodeQuantity2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroQuantity2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuantity2 ==
    { ZeroQuantity2 }
        \cup { [ZeroQuantity2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroQuantity2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Show Qty: 9 bytes                                                       *)
(***************************************************************************)

ShowQty2 ==
    [ mantissaOptional : Sample(8),
      exponent         : Sample(1) ]

EncodeShowQty2(message) ==
    message.mantissaOptional
        \o message.exponent

DecodeShowQty2(bytes) ==
    LET mantissaOptional == ReadBytes(bytes, 8) IN IF ~mantissaOptional.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissaOptional.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissaOptional |-> mantissaOptional.value,
         exponent         |-> exponent.value ], exponent.rest)

ZeroShowQty2 ==
    [ mantissaOptional |-> [i \in 1 .. 8 |-> 0],
      exponent         |-> [i \in 1 .. 1 |-> 0] ]

(* Show Qty at zero, then each field in turn at the values it is checked at *)
CheckedShowQty2 ==
    { ZeroShowQty2 }
        \cup { [ZeroShowQty2 EXCEPT !.mantissaOptional = one] : one \in Sample(8) }
        \cup { [ZeroShowQty2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Amend Order Request Message: 52 bytes                                   *)
(***************************************************************************)

AmendOrderRequestMessage ==
    [ clientOrderId          : Sample(8),
      correlationId          : Sample(8),
      instrumentId           : Sample(8),
      price                  : Sample(8),
      quantity               : Quantity2,
      showQty                : ShowQty2,
      flagsReplaceOrderFlags : Sample(2) ]

EncodeAmendOrderRequestMessage(message) ==
    message.clientOrderId
        \o message.correlationId
        \o message.instrumentId
        \o message.price
        \o EncodeQuantity2(message.quantity)
        \o EncodeShowQty2(message.showQty)
        \o message.flagsReplaceOrderFlags

DecodeAmendOrderRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(correlationId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == DecodeQuantity2(price.rest) IN IF ~quantity.ok THEN Fail ELSE
    LET showQty == DecodeShowQty2(quantity.rest) IN IF ~showQty.ok THEN Fail ELSE
    LET flagsReplaceOrderFlags == ReadBytes(showQty.rest, 2) IN IF ~flagsReplaceOrderFlags.ok THEN Fail ELSE
    Ok([ clientOrderId          |-> clientOrderId.value,
         correlationId          |-> correlationId.value,
         instrumentId           |-> instrumentId.value,
         price                  |-> price.value,
         quantity               |-> quantity.value,
         showQty                |-> showQty.value,
         flagsReplaceOrderFlags |-> flagsReplaceOrderFlags.value ], flagsReplaceOrderFlags.rest)

ZeroAmendOrderRequestMessage ==
    [ clientOrderId          |-> [i \in 1 .. 8 |-> 0],
      correlationId          |-> [i \in 1 .. 8 |-> 0],
      instrumentId           |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      quantity               |-> ZeroQuantity2,
      showQty                |-> ZeroShowQty2,
      flagsReplaceOrderFlags |-> [i \in 1 .. 2 |-> 0] ]

(* Amend Order Request Message at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrderRequestMessage ==
    { ZeroAmendOrderRequestMessage }
        \cup { [ZeroAmendOrderRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRequestMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRequestMessage EXCEPT !.quantity = one] : one \in CheckedQuantity2 }
        \cup { [ZeroAmendOrderRequestMessage EXCEPT !.showQty = one] : one \in CheckedShowQty2 }
        \cup { [ZeroAmendOrderRequestMessage EXCEPT !.flagsReplaceOrderFlags = one] : one \in Sample(2) }

(***************************************************************************)
(* Cancel Order Request Message: 24 bytes                                  *)
(***************************************************************************)

CancelOrderRequestMessage ==
    [ clientOrderId : Sample(8),
      correlationId : Sample(8),
      instrumentId  : Sample(8) ]

EncodeCancelOrderRequestMessage(message) ==
    message.clientOrderId
        \o message.correlationId
        \o message.instrumentId

DecodeCancelOrderRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(correlationId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    Ok([ clientOrderId |-> clientOrderId.value,
         correlationId |-> correlationId.value,
         instrumentId  |-> instrumentId.value ], instrumentId.rest)

ZeroCancelOrderRequestMessage ==
    [ clientOrderId |-> [i \in 1 .. 8 |-> 0],
      correlationId |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 8 |-> 0] ]

(* Cancel Order Request Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderRequestMessage ==
    { ZeroCancelOrderRequestMessage }
        \cup { [ZeroCancelOrderRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }

(***************************************************************************)
(* Cancel Order By Id Request Message: 24 bytes                            *)
(***************************************************************************)

CancelOrderByIdRequestMessage ==
    [ orderId       : Sample(8),
      correlationId : Sample(8),
      instrumentId  : Sample(8) ]

EncodeCancelOrderByIdRequestMessage(message) ==
    message.orderId
        \o message.correlationId
        \o message.instrumentId

DecodeCancelOrderByIdRequestMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(orderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(correlationId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    Ok([ orderId       |-> orderId.value,
         correlationId |-> correlationId.value,
         instrumentId  |-> instrumentId.value ], instrumentId.rest)

ZeroCancelOrderByIdRequestMessage ==
    [ orderId       |-> [i \in 1 .. 8 |-> 0],
      correlationId |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 8 |-> 0] ]

(* Cancel Order By Id Request Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderByIdRequestMessage ==
    { ZeroCancelOrderByIdRequestMessage }
        \cup { [ZeroCancelOrderByIdRequestMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderByIdRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderByIdRequestMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }

(***************************************************************************)
(* Bid Qty: 9 bytes                                                        *)
(***************************************************************************)

BidQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeBidQty(message) ==
    message.mantissa
        \o message.exponent

DecodeBidQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroBidQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Bid Qty at zero, then each field in turn at the values it is checked at *)
CheckedBidQty ==
    { ZeroBidQty }
        \cup { [ZeroBidQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Qty: 9 bytes                                                        *)
(***************************************************************************)

AskQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeAskQty(message) ==
    message.mantissa
        \o message.exponent

DecodeAskQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroAskQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Ask Qty at zero, then each field in turn at the values it is checked at *)
CheckedAskQty ==
    { ZeroAskQty }
        \cup { [ZeroAskQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroAskQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Request Group: 46 bytes                                           *)
(***************************************************************************)

QuoteRequestGroup ==
    [ instrumentId     : Sample(8),
      bidPriceOptional : Sample(8),
      askPriceOptional : Sample(8),
      bidQty           : BidQty,
      askQty           : AskQty,
      bidFlags         : Sample(2),
      askFlags         : Sample(2) ]

EncodeQuoteRequestGroup(message) ==
    message.instrumentId
        \o message.bidPriceOptional
        \o message.askPriceOptional
        \o EncodeBidQty(message.bidQty)
        \o EncodeAskQty(message.askQty)
        \o message.bidFlags
        \o message.askFlags

DecodeQuoteRequestGroup(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET bidPriceOptional == ReadBytes(instrumentId.rest, 8) IN IF ~bidPriceOptional.ok THEN Fail ELSE
    LET askPriceOptional == ReadBytes(bidPriceOptional.rest, 8) IN IF ~askPriceOptional.ok THEN Fail ELSE
    LET bidQty == DecodeBidQty(askPriceOptional.rest) IN IF ~bidQty.ok THEN Fail ELSE
    LET askQty == DecodeAskQty(bidQty.rest) IN IF ~askQty.ok THEN Fail ELSE
    LET bidFlags == ReadBytes(askQty.rest, 2) IN IF ~bidFlags.ok THEN Fail ELSE
    LET askFlags == ReadBytes(bidFlags.rest, 2) IN IF ~askFlags.ok THEN Fail ELSE
    Ok([ instrumentId     |-> instrumentId.value,
         bidPriceOptional |-> bidPriceOptional.value,
         askPriceOptional |-> askPriceOptional.value,
         bidQty           |-> bidQty.value,
         askQty           |-> askQty.value,
         bidFlags         |-> bidFlags.value,
         askFlags         |-> askFlags.value ], askFlags.rest)

ZeroQuoteRequestGroup ==
    [ instrumentId     |-> [i \in 1 .. 8 |-> 0],
      bidPriceOptional |-> [i \in 1 .. 8 |-> 0],
      askPriceOptional |-> [i \in 1 .. 8 |-> 0],
      bidQty           |-> ZeroBidQty,
      askQty           |-> ZeroAskQty,
      bidFlags         |-> [i \in 1 .. 2 |-> 0],
      askFlags         |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Request Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestGroup ==
    { ZeroQuoteRequestGroup }
        \cup { [ZeroQuoteRequestGroup EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestGroup EXCEPT !.bidPriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestGroup EXCEPT !.askPriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestGroup EXCEPT !.bidQty = one] : one \in CheckedBidQty }
        \cup { [ZeroQuoteRequestGroup EXCEPT !.askQty = one] : one \in CheckedAskQty }
        \cup { [ZeroQuoteRequestGroup EXCEPT !.bidFlags = one] : one \in Sample(2) }
        \cup { [ZeroQuoteRequestGroup EXCEPT !.askFlags = one] : one \in Sample(2) }

(* A run of Quote Request Group, written one after another *)
RECURSIVE EncodeQuoteRequestGroupList(_)
EncodeQuoteRequestGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteRequestGroup(Head(messages)) \o EncodeQuoteRequestGroupList(Tail(messages))

(* As many Quote Request Group as the field that counts them says *)
RECURSIVE ReadQuoteRequestGroupList(_, _)
ReadQuoteRequestGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteRequestGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteRequestGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Request Group of each kind, for the lists that carry them *)
OneQuoteRequestGroup == { ZeroQuoteRequestGroup }

(***************************************************************************)
(* Quote Request Groups                                                    *)
(***************************************************************************)

QuoteRequestGroups ==
    [ blockLength       : Sample(2),
      quoteRequestGroup : SampleLists(OneQuoteRequestGroup) ]

EncodeQuoteRequestGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.quoteRequestGroup), 2)
        \o EncodeQuoteRequestGroupList(message.quoteRequestGroup)

DecodeQuoteRequestGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteRequestGroup == ReadQuoteRequestGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteRequestGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         quoteRequestGroup |-> quoteRequestGroup.value ], quoteRequestGroup.rest)

ZeroQuoteRequestGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      quoteRequestGroup |-> << >> ]

(* Quote Request Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestGroups ==
    { ZeroQuoteRequestGroups }
        \cup { [ZeroQuoteRequestGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroQuoteRequestGroups EXCEPT !.quoteRequestGroup = one] : one \in SampleLists(OneQuoteRequestGroup) }

(***************************************************************************)
(* Mass Quote Request Message                                              *)
(***************************************************************************)

MassQuoteRequestMessage ==
    [ quoteId               : Sample(8),
      correlationId         : Sample(8),
      mmpGroupId            : Sample(8),
      selfMatchPreventionId : Sample(8),
      flagsMassQuoteFlags   : Sample(1),
      quoteRequestGroups    : QuoteRequestGroups ]

EncodeMassQuoteRequestMessage(message) ==
    message.quoteId
        \o message.correlationId
        \o message.mmpGroupId
        \o message.selfMatchPreventionId
        \o message.flagsMassQuoteFlags
        \o EncodeQuoteRequestGroups(message.quoteRequestGroups)

DecodeMassQuoteRequestMessage(bytes) ==
    LET quoteId == ReadBytes(bytes, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(quoteId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(correlationId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET selfMatchPreventionId == ReadBytes(mmpGroupId.rest, 8) IN IF ~selfMatchPreventionId.ok THEN Fail ELSE
    LET flagsMassQuoteFlags == ReadBytes(selfMatchPreventionId.rest, 1) IN IF ~flagsMassQuoteFlags.ok THEN Fail ELSE
    LET quoteRequestGroups == DecodeQuoteRequestGroups(flagsMassQuoteFlags.rest) IN IF ~quoteRequestGroups.ok THEN Fail ELSE
    Ok([ quoteId               |-> quoteId.value,
         correlationId         |-> correlationId.value,
         mmpGroupId            |-> mmpGroupId.value,
         selfMatchPreventionId |-> selfMatchPreventionId.value,
         flagsMassQuoteFlags   |-> flagsMassQuoteFlags.value,
         quoteRequestGroups    |-> quoteRequestGroups.value ], quoteRequestGroups.rest)

ZeroMassQuoteRequestMessage ==
    [ quoteId               |-> [i \in 1 .. 8 |-> 0],
      correlationId         |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId            |-> [i \in 1 .. 8 |-> 0],
      selfMatchPreventionId |-> [i \in 1 .. 8 |-> 0],
      flagsMassQuoteFlags   |-> [i \in 1 .. 1 |-> 0],
      quoteRequestGroups    |-> ZeroQuoteRequestGroups ]

(* Mass Quote Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteRequestMessage ==
    { ZeroMassQuoteRequestMessage }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.selfMatchPreventionId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.flagsMassQuoteFlags = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRequestMessage EXCEPT !.quoteRequestGroups = one] : one \in CheckedQuoteRequestGroups }

(***************************************************************************)
(* Mass Cancel Request Message: 26 bytes                                   *)
(***************************************************************************)

MassCancelRequestMessage ==
    [ correlationId        : Sample(8),
      currencyPairId       : Sample(8),
      instrumentIdOptional : Sample(8),
      productType          : Sample(1),
      side                 : Sample(1) ]

EncodeMassCancelRequestMessage(message) ==
    message.correlationId
        \o message.currencyPairId
        \o message.instrumentIdOptional
        \o message.productType
        \o message.side

DecodeMassCancelRequestMessage(bytes) ==
    LET correlationId == ReadBytes(bytes, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET currencyPairId == ReadBytes(correlationId.rest, 8) IN IF ~currencyPairId.ok THEN Fail ELSE
    LET instrumentIdOptional == ReadBytes(currencyPairId.rest, 8) IN IF ~instrumentIdOptional.ok THEN Fail ELSE
    LET productType == ReadBytes(instrumentIdOptional.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET side == ReadBytes(productType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ correlationId        |-> correlationId.value,
         currencyPairId       |-> currencyPairId.value,
         instrumentIdOptional |-> instrumentIdOptional.value,
         productType          |-> productType.value,
         side                 |-> side.value ], side.rest)

ZeroMassCancelRequestMessage ==
    [ correlationId        |-> [i \in 1 .. 8 |-> 0],
      currencyPairId       |-> [i \in 1 .. 8 |-> 0],
      instrumentIdOptional |-> [i \in 1 .. 8 |-> 0],
      productType          |-> [i \in 1 .. 1 |-> 0],
      side                 |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelRequestMessage ==
    { ZeroMassCancelRequestMessage }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.currencyPairId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.instrumentIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelRequestMessage EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Mass Quote Cancel Request Message: 17 bytes                             *)
(***************************************************************************)

MassQuoteCancelRequestMessage ==
    [ correlationId : Sample(8),
      mmpGroupId    : Sample(8),
      side          : Sample(1) ]

EncodeMassQuoteCancelRequestMessage(message) ==
    message.correlationId
        \o message.mmpGroupId
        \o message.side

DecodeMassQuoteCancelRequestMessage(bytes) ==
    LET correlationId == ReadBytes(bytes, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(correlationId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET side == ReadBytes(mmpGroupId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ correlationId |-> correlationId.value,
         mmpGroupId    |-> mmpGroupId.value,
         side          |-> side.value ], side.rest)

ZeroMassQuoteCancelRequestMessage ==
    [ correlationId |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId    |-> [i \in 1 .. 8 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Quote Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteCancelRequestMessage ==
    { ZeroMassQuoteCancelRequestMessage }
        \cup { [ZeroMassQuoteCancelRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteCancelRequestMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteCancelRequestMessage EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Get Mass Quote Mmp Status Request Message: 16 bytes                     *)
(***************************************************************************)

GetMassQuoteMmpStatusRequestMessage ==
    [ correlationId : Sample(8),
      mmpGroupId    : Sample(8) ]

EncodeGetMassQuoteMmpStatusRequestMessage(message) ==
    message.correlationId
        \o message.mmpGroupId

DecodeGetMassQuoteMmpStatusRequestMessage(bytes) ==
    LET correlationId == ReadBytes(bytes, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(correlationId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    Ok([ correlationId |-> correlationId.value,
         mmpGroupId    |-> mmpGroupId.value ], mmpGroupId.rest)

ZeroGetMassQuoteMmpStatusRequestMessage ==
    [ correlationId |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId    |-> [i \in 1 .. 8 |-> 0] ]

(* Get Mass Quote Mmp Status Request Message at zero, then each field in turn at the values it is checked at *)
CheckedGetMassQuoteMmpStatusRequestMessage ==
    { ZeroGetMassQuoteMmpStatusRequestMessage }
        \cup { [ZeroGetMassQuoteMmpStatusRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroGetMassQuoteMmpStatusRequestMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }

(***************************************************************************)
(* Get Orders Mmp Status Request Message: 16 bytes                         *)
(***************************************************************************)

GetOrdersMmpStatusRequestMessage ==
    [ correlationId  : Sample(8),
      currencyPairId : Sample(8) ]

EncodeGetOrdersMmpStatusRequestMessage(message) ==
    message.correlationId
        \o message.currencyPairId

DecodeGetOrdersMmpStatusRequestMessage(bytes) ==
    LET correlationId == ReadBytes(bytes, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET currencyPairId == ReadBytes(correlationId.rest, 8) IN IF ~currencyPairId.ok THEN Fail ELSE
    Ok([ correlationId  |-> correlationId.value,
         currencyPairId |-> currencyPairId.value ], currencyPairId.rest)

ZeroGetOrdersMmpStatusRequestMessage ==
    [ correlationId  |-> [i \in 1 .. 8 |-> 0],
      currencyPairId |-> [i \in 1 .. 8 |-> 0] ]

(* Get Orders Mmp Status Request Message at zero, then each field in turn at the values it is checked at *)
CheckedGetOrdersMmpStatusRequestMessage ==
    { ZeroGetOrdersMmpStatusRequestMessage }
        \cup { [ZeroGetOrdersMmpStatusRequestMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroGetOrdersMmpStatusRequestMessage EXCEPT !.currencyPairId = one] : one \in Sample(8) }

(***************************************************************************)
(* Quantity: 9 bytes                                                       *)
(***************************************************************************)

Quantity3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeQuantity3(message) ==
    message.mantissa
        \o message.exponent

DecodeQuantity3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroQuantity3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuantity3 ==
    { ZeroQuantity3 }
        \cup { [ZeroQuantity3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroQuantity3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Total Filled: 9 bytes                                                   *)
(***************************************************************************)

TotalFilled ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeTotalFilled(message) ==
    message.mantissa
        \o message.exponent

DecodeTotalFilled(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroTotalFilled ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Total Filled at zero, then each field in turn at the values it is checked at *)
CheckedTotalFilled ==
    { ZeroTotalFilled }
        \cup { [ZeroTotalFilled EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroTotalFilled EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Visible Qty: 9 bytes                                                    *)
(***************************************************************************)

VisibleQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeVisibleQty(message) ==
    message.mantissa
        \o message.exponent

DecodeVisibleQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroVisibleQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Visible Qty at zero, then each field in turn at the values it is checked at *)
CheckedVisibleQty ==
    { ZeroVisibleQty }
        \cup { [ZeroVisibleQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroVisibleQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty ==
    { ZeroFillQty }
        \cup { [ZeroFillQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Group: 25 bytes                                                   *)
(***************************************************************************)

FillsGroup ==
    [ matchId   : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty ]

EncodeFillsGroup(message) ==
    message.matchId
        \o message.fillPrice
        \o EncodeFillQty(message.fillQty)

DecodeFillsGroup(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(matchId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value ], fillQty.rest)

ZeroFillsGroup ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup ==
    { ZeroFillsGroup }
        \cup { [ZeroFillsGroup EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup EXCEPT !.fillQty = one] : one \in CheckedFillQty }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroupList(_)
EncodeFillsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup(Head(messages)) \o EncodeFillsGroupList(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroupList(_, _)
ReadFillsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup == { ZeroFillsGroup }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup) ]

EncodeFillsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.fillsGroup), 2)
        \o EncodeFillsGroupList(message.fillsGroup)

DecodeFillsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroupList(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups ==
    { ZeroFillsGroups }
        \cup { [ZeroFillsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty2(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty2 ==
    { ZeroFillQty2 }
        \cup { [ZeroFillQty2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Legs Group: 34 bytes                                                    *)
(***************************************************************************)

LegsGroup ==
    [ matchId   : Sample(8),
      fillId    : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty2,
      legSide   : Sample(1) ]

EncodeLegsGroup(message) ==
    message.matchId
        \o message.fillId
        \o message.fillPrice
        \o EncodeFillQty2(message.fillQty)
        \o message.legSide

DecodeLegsGroup(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillId == ReadBytes(matchId.rest, 8) IN IF ~fillId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty2(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(fillQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillId    |-> fillId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value,
         legSide   |-> legSide.value ], legSide.rest)

ZeroLegsGroup ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillId    |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty2,
      legSide   |-> [i \in 1 .. 1 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup ==
    { ZeroLegsGroup }
        \cup { [ZeroLegsGroup EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup EXCEPT !.fillId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup EXCEPT !.fillQty = one] : one \in CheckedFillQty2 }
        \cup { [ZeroLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroupList(_)
EncodeLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup(Head(messages)) \o EncodeLegsGroupList(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroupList(_, _)
ReadLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup == { ZeroLegsGroup }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup) ]

EncodeLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.legsGroup), 2)
        \o EncodeLegsGroupList(message.legsGroup)

DecodeLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups ==
    { ZeroLegsGroups }
        \cup { [ZeroLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup) }

(***************************************************************************)
(* New Order Response Message                                              *)
(***************************************************************************)

NewOrderResponseMessage ==
    [ timestamp     : Sample(8),
      execId        : Sample(8),
      clientOrderId : Sample(8),
      correlationId : Sample(8),
      orderId       : Sample(8),
      instrumentId  : Sample(8),
      price         : Sample(8),
      quantity      : Quantity3,
      totalFilled   : TotalFilled,
      visibleQty    : VisibleQty,
      receiveTime   : Sample(8),
      side          : Sample(1),
      status        : Sample(1),
      cancelReason  : Sample(1),
      fillsGroups   : FillsGroups,
      legsGroups    : LegsGroups ]

EncodeNewOrderResponseMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.clientOrderId
        \o message.correlationId
        \o message.orderId
        \o message.instrumentId
        \o message.price
        \o EncodeQuantity3(message.quantity)
        \o EncodeTotalFilled(message.totalFilled)
        \o EncodeVisibleQty(message.visibleQty)
        \o message.receiveTime
        \o message.side
        \o message.status
        \o message.cancelReason
        \o EncodeFillsGroups(message.fillsGroups)
        \o EncodeLegsGroups(message.legsGroups)

DecodeNewOrderResponseMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(execId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET orderId == ReadBytes(correlationId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == DecodeQuantity3(price.rest) IN IF ~quantity.ok THEN Fail ELSE
    LET totalFilled == DecodeTotalFilled(quantity.rest) IN IF ~totalFilled.ok THEN Fail ELSE
    LET visibleQty == DecodeVisibleQty(totalFilled.rest) IN IF ~visibleQty.ok THEN Fail ELSE
    LET receiveTime == ReadBytes(visibleQty.rest, 8) IN IF ~receiveTime.ok THEN Fail ELSE
    LET side == ReadBytes(receiveTime.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET status == ReadBytes(side.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(status.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups(cancelReason.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups(fillsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         execId        |-> execId.value,
         clientOrderId |-> clientOrderId.value,
         correlationId |-> correlationId.value,
         orderId       |-> orderId.value,
         instrumentId  |-> instrumentId.value,
         price         |-> price.value,
         quantity      |-> quantity.value,
         totalFilled   |-> totalFilled.value,
         visibleQty    |-> visibleQty.value,
         receiveTime   |-> receiveTime.value,
         side          |-> side.value,
         status        |-> status.value,
         cancelReason  |-> cancelReason.value,
         fillsGroups   |-> fillsGroups.value,
         legsGroups    |-> legsGroups.value ], legsGroups.rest)

ZeroNewOrderResponseMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      clientOrderId |-> [i \in 1 .. 8 |-> 0],
      correlationId |-> [i \in 1 .. 8 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 8 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      quantity      |-> ZeroQuantity3,
      totalFilled   |-> ZeroTotalFilled,
      visibleQty    |-> ZeroVisibleQty,
      receiveTime   |-> [i \in 1 .. 8 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      status        |-> [i \in 1 .. 1 |-> 0],
      cancelReason  |-> [i \in 1 .. 1 |-> 0],
      fillsGroups   |-> ZeroFillsGroups,
      legsGroups    |-> ZeroLegsGroups ]

(* New Order Response Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderResponseMessage ==
    { ZeroNewOrderResponseMessage }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.quantity = one] : one \in CheckedQuantity3 }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.totalFilled = one] : one \in CheckedTotalFilled }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.visibleQty = one] : one \in CheckedVisibleQty }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.receiveTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups }
        \cup { [ZeroNewOrderResponseMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups }

(***************************************************************************)
(* Details                                                                 *)
(***************************************************************************)

Details2 ==
    [ detailsData : SampleBytes ]

EncodeDetails2(message) ==
    EncodeUIntBE(Len(message.detailsData), 1)
        \o message.detailsData

DecodeDetails2(bytes) ==
    LET detailsLength == ReadUIntBE(bytes, 1) IN IF ~detailsLength.ok THEN Fail ELSE
    LET detailsData == ReadBytes(detailsLength.rest, detailsLength.value) IN IF ~detailsData.ok THEN Fail ELSE
    Ok([ detailsData |-> detailsData.value ], detailsData.rest)

ZeroDetails2 ==
    [ detailsData |-> << >> ]

(* Details at zero, then each field in turn at the values it is checked at *)
CheckedDetails2 ==
    { ZeroDetails2 }
        \cup { [ZeroDetails2 EXCEPT !.detailsData = one] : one \in SampleBytes }

(***************************************************************************)
(* New Order Reject Message                                                *)
(***************************************************************************)

NewOrderRejectMessage ==
    [ timestamp         : Sample(8),
      execId            : Sample(8),
      clientOrderId     : Sample(8),
      correlationId     : Sample(8),
      orderId           : Sample(8),
      instrumentId      : Sample(8),
      orderRejectReason : Sample(1),
      details           : Details2 ]

EncodeNewOrderRejectMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.clientOrderId
        \o message.correlationId
        \o message.orderId
        \o message.instrumentId
        \o message.orderRejectReason
        \o EncodeDetails2(message.details)

DecodeNewOrderRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(execId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET orderId == ReadBytes(correlationId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderRejectReason == ReadBytes(instrumentId.rest, 1) IN IF ~orderRejectReason.ok THEN Fail ELSE
    LET details == DecodeDetails2(orderRejectReason.rest) IN IF ~details.ok THEN Fail ELSE
    Ok([ timestamp         |-> timestamp.value,
         execId            |-> execId.value,
         clientOrderId     |-> clientOrderId.value,
         correlationId     |-> correlationId.value,
         orderId           |-> orderId.value,
         instrumentId      |-> instrumentId.value,
         orderRejectReason |-> orderRejectReason.value,
         details           |-> details.value ], details.rest)

ZeroNewOrderRejectMessage ==
    [ timestamp         |-> [i \in 1 .. 8 |-> 0],
      execId            |-> [i \in 1 .. 8 |-> 0],
      clientOrderId     |-> [i \in 1 .. 8 |-> 0],
      correlationId     |-> [i \in 1 .. 8 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      instrumentId      |-> [i \in 1 .. 8 |-> 0],
      orderRejectReason |-> [i \in 1 .. 1 |-> 0],
      details           |-> ZeroDetails2 ]

(* New Order Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderRejectMessage ==
    { ZeroNewOrderRejectMessage }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.orderRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderRejectMessage EXCEPT !.details = one] : one \in CheckedDetails2 }

(***************************************************************************)
(* Quantity: 9 bytes                                                       *)
(***************************************************************************)

Quantity4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeQuantity4(message) ==
    message.mantissa
        \o message.exponent

DecodeQuantity4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroQuantity4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuantity4 ==
    { ZeroQuantity4 }
        \cup { [ZeroQuantity4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroQuantity4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Total Filled: 9 bytes                                                   *)
(***************************************************************************)

TotalFilled2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeTotalFilled2(message) ==
    message.mantissa
        \o message.exponent

DecodeTotalFilled2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroTotalFilled2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Total Filled at zero, then each field in turn at the values it is checked at *)
CheckedTotalFilled2 ==
    { ZeroTotalFilled2 }
        \cup { [ZeroTotalFilled2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroTotalFilled2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Visible Qty: 9 bytes                                                    *)
(***************************************************************************)

VisibleQty2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeVisibleQty2(message) ==
    message.mantissa
        \o message.exponent

DecodeVisibleQty2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroVisibleQty2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Visible Qty at zero, then each field in turn at the values it is checked at *)
CheckedVisibleQty2 ==
    { ZeroVisibleQty2 }
        \cup { [ZeroVisibleQty2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroVisibleQty2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty3(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty3 ==
    { ZeroFillQty3 }
        \cup { [ZeroFillQty3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Group: 25 bytes                                                   *)
(***************************************************************************)

FillsGroup2 ==
    [ matchId   : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty3 ]

EncodeFillsGroup2(message) ==
    message.matchId
        \o message.fillPrice
        \o EncodeFillQty3(message.fillQty)

DecodeFillsGroup2(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(matchId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty3(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value ], fillQty.rest)

ZeroFillsGroup2 ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty3 ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup2 ==
    { ZeroFillsGroup2 }
        \cup { [ZeroFillsGroup2 EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup2 EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup2 EXCEPT !.fillQty = one] : one \in CheckedFillQty3 }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroup2List(_)
EncodeFillsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup2(Head(messages)) \o EncodeFillsGroup2List(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroup2List(_, _)
ReadFillsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup2 == { ZeroFillsGroup2 }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups2 ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup2) ]

EncodeFillsGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.fillsGroup), 2)
        \o EncodeFillsGroup2List(message.fillsGroup)

DecodeFillsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups2 ==
    { ZeroFillsGroups2 }
        \cup { [ZeroFillsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups2 EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup2) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty4(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty4 ==
    { ZeroFillQty4 }
        \cup { [ZeroFillQty4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Legs Group: 34 bytes                                                    *)
(***************************************************************************)

LegsGroup2 ==
    [ matchId   : Sample(8),
      fillId    : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty4,
      legSide   : Sample(1) ]

EncodeLegsGroup2(message) ==
    message.matchId
        \o message.fillId
        \o message.fillPrice
        \o EncodeFillQty4(message.fillQty)
        \o message.legSide

DecodeLegsGroup2(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillId == ReadBytes(matchId.rest, 8) IN IF ~fillId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty4(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(fillQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillId    |-> fillId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value,
         legSide   |-> legSide.value ], legSide.rest)

ZeroLegsGroup2 ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillId    |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty4,
      legSide   |-> [i \in 1 .. 1 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup2 ==
    { ZeroLegsGroup2 }
        \cup { [ZeroLegsGroup2 EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup2 EXCEPT !.fillId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup2 EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup2 EXCEPT !.fillQty = one] : one \in CheckedFillQty4 }
        \cup { [ZeroLegsGroup2 EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroup2List(_)
EncodeLegsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup2(Head(messages)) \o EncodeLegsGroup2List(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroup2List(_, _)
ReadLegsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup2 == { ZeroLegsGroup2 }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups2 ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup2) ]

EncodeLegsGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.legsGroup), 2)
        \o EncodeLegsGroup2List(message.legsGroup)

DecodeLegsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups2 ==
    { ZeroLegsGroups2 }
        \cup { [ZeroLegsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups2 EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup2) }

(***************************************************************************)
(* Amend Order Response Message                                            *)
(***************************************************************************)

AmendOrderResponseMessage ==
    [ timestamp     : Sample(8),
      execId        : Sample(8),
      clientOrderId : Sample(8),
      correlationId : Sample(8),
      orderId       : Sample(8),
      instrumentId  : Sample(8),
      price         : Sample(8),
      quantity      : Quantity4,
      totalFilled   : TotalFilled2,
      visibleQty    : VisibleQty2,
      receiveTime   : Sample(8),
      status        : Sample(1),
      cancelReason  : Sample(1),
      fillsGroups   : FillsGroups2,
      legsGroups    : LegsGroups2 ]

EncodeAmendOrderResponseMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.clientOrderId
        \o message.correlationId
        \o message.orderId
        \o message.instrumentId
        \o message.price
        \o EncodeQuantity4(message.quantity)
        \o EncodeTotalFilled2(message.totalFilled)
        \o EncodeVisibleQty2(message.visibleQty)
        \o message.receiveTime
        \o message.status
        \o message.cancelReason
        \o EncodeFillsGroups2(message.fillsGroups)
        \o EncodeLegsGroups2(message.legsGroups)

DecodeAmendOrderResponseMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(execId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET orderId == ReadBytes(correlationId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == DecodeQuantity4(price.rest) IN IF ~quantity.ok THEN Fail ELSE
    LET totalFilled == DecodeTotalFilled2(quantity.rest) IN IF ~totalFilled.ok THEN Fail ELSE
    LET visibleQty == DecodeVisibleQty2(totalFilled.rest) IN IF ~visibleQty.ok THEN Fail ELSE
    LET receiveTime == ReadBytes(visibleQty.rest, 8) IN IF ~receiveTime.ok THEN Fail ELSE
    LET status == ReadBytes(receiveTime.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(status.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups2(cancelReason.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups2(fillsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         execId        |-> execId.value,
         clientOrderId |-> clientOrderId.value,
         correlationId |-> correlationId.value,
         orderId       |-> orderId.value,
         instrumentId  |-> instrumentId.value,
         price         |-> price.value,
         quantity      |-> quantity.value,
         totalFilled   |-> totalFilled.value,
         visibleQty    |-> visibleQty.value,
         receiveTime   |-> receiveTime.value,
         status        |-> status.value,
         cancelReason  |-> cancelReason.value,
         fillsGroups   |-> fillsGroups.value,
         legsGroups    |-> legsGroups.value ], legsGroups.rest)

ZeroAmendOrderResponseMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      clientOrderId |-> [i \in 1 .. 8 |-> 0],
      correlationId |-> [i \in 1 .. 8 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 8 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      quantity      |-> ZeroQuantity4,
      totalFilled   |-> ZeroTotalFilled2,
      visibleQty    |-> ZeroVisibleQty2,
      receiveTime   |-> [i \in 1 .. 8 |-> 0],
      status        |-> [i \in 1 .. 1 |-> 0],
      cancelReason  |-> [i \in 1 .. 1 |-> 0],
      fillsGroups   |-> ZeroFillsGroups2,
      legsGroups    |-> ZeroLegsGroups2 ]

(* Amend Order Response Message at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrderResponseMessage ==
    { ZeroAmendOrderResponseMessage }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.quantity = one] : one \in CheckedQuantity4 }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.totalFilled = one] : one \in CheckedTotalFilled2 }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.visibleQty = one] : one \in CheckedVisibleQty2 }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.receiveTime = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups2 }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups2 }

(***************************************************************************)
(* Details                                                                 *)
(***************************************************************************)

Details3 ==
    [ detailsData : SampleBytes ]

EncodeDetails3(message) ==
    EncodeUIntBE(Len(message.detailsData), 1)
        \o message.detailsData

DecodeDetails3(bytes) ==
    LET detailsLength == ReadUIntBE(bytes, 1) IN IF ~detailsLength.ok THEN Fail ELSE
    LET detailsData == ReadBytes(detailsLength.rest, detailsLength.value) IN IF ~detailsData.ok THEN Fail ELSE
    Ok([ detailsData |-> detailsData.value ], detailsData.rest)

ZeroDetails3 ==
    [ detailsData |-> << >> ]

(* Details at zero, then each field in turn at the values it is checked at *)
CheckedDetails3 ==
    { ZeroDetails3 }
        \cup { [ZeroDetails3 EXCEPT !.detailsData = one] : one \in SampleBytes }

(***************************************************************************)
(* Amend Order Reject Message                                              *)
(***************************************************************************)

AmendOrderRejectMessage ==
    [ timestamp         : Sample(8),
      execId            : Sample(8),
      clientOrderId     : Sample(8),
      correlationId     : Sample(8),
      orderId           : Sample(8),
      instrumentId      : Sample(8),
      orderRejectReason : Sample(1),
      details           : Details3 ]

EncodeAmendOrderRejectMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.clientOrderId
        \o message.correlationId
        \o message.orderId
        \o message.instrumentId
        \o message.orderRejectReason
        \o EncodeDetails3(message.details)

DecodeAmendOrderRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(execId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET orderId == ReadBytes(correlationId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderRejectReason == ReadBytes(instrumentId.rest, 1) IN IF ~orderRejectReason.ok THEN Fail ELSE
    LET details == DecodeDetails3(orderRejectReason.rest) IN IF ~details.ok THEN Fail ELSE
    Ok([ timestamp         |-> timestamp.value,
         execId            |-> execId.value,
         clientOrderId     |-> clientOrderId.value,
         correlationId     |-> correlationId.value,
         orderId           |-> orderId.value,
         instrumentId      |-> instrumentId.value,
         orderRejectReason |-> orderRejectReason.value,
         details           |-> details.value ], details.rest)

ZeroAmendOrderRejectMessage ==
    [ timestamp         |-> [i \in 1 .. 8 |-> 0],
      execId            |-> [i \in 1 .. 8 |-> 0],
      clientOrderId     |-> [i \in 1 .. 8 |-> 0],
      correlationId     |-> [i \in 1 .. 8 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      instrumentId      |-> [i \in 1 .. 8 |-> 0],
      orderRejectReason |-> [i \in 1 .. 1 |-> 0],
      details           |-> ZeroDetails3 ]

(* Amend Order Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrderRejectMessage ==
    { ZeroAmendOrderRejectMessage }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.orderRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroAmendOrderRejectMessage EXCEPT !.details = one] : one \in CheckedDetails3 }

(***************************************************************************)
(* Cancel Order Response Message: 56 bytes                                 *)
(***************************************************************************)

CancelOrderResponseMessage ==
    [ timestamp     : Sample(8),
      execId        : Sample(8),
      clientOrderId : Sample(8),
      correlationId : Sample(8),
      orderId       : Sample(8),
      instrumentId  : Sample(8),
      receiveTime   : Sample(8) ]

EncodeCancelOrderResponseMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.clientOrderId
        \o message.correlationId
        \o message.orderId
        \o message.instrumentId
        \o message.receiveTime

DecodeCancelOrderResponseMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(execId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET orderId == ReadBytes(correlationId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET receiveTime == ReadBytes(instrumentId.rest, 8) IN IF ~receiveTime.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         execId        |-> execId.value,
         clientOrderId |-> clientOrderId.value,
         correlationId |-> correlationId.value,
         orderId       |-> orderId.value,
         instrumentId  |-> instrumentId.value,
         receiveTime   |-> receiveTime.value ], receiveTime.rest)

ZeroCancelOrderResponseMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      clientOrderId |-> [i \in 1 .. 8 |-> 0],
      correlationId |-> [i \in 1 .. 8 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 8 |-> 0],
      receiveTime   |-> [i \in 1 .. 8 |-> 0] ]

(* Cancel Order Response Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderResponseMessage ==
    { ZeroCancelOrderResponseMessage }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.receiveTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Details                                                                 *)
(***************************************************************************)

Details4 ==
    [ detailsData : SampleBytes ]

EncodeDetails4(message) ==
    EncodeUIntBE(Len(message.detailsData), 1)
        \o message.detailsData

DecodeDetails4(bytes) ==
    LET detailsLength == ReadUIntBE(bytes, 1) IN IF ~detailsLength.ok THEN Fail ELSE
    LET detailsData == ReadBytes(detailsLength.rest, detailsLength.value) IN IF ~detailsData.ok THEN Fail ELSE
    Ok([ detailsData |-> detailsData.value ], detailsData.rest)

ZeroDetails4 ==
    [ detailsData |-> << >> ]

(* Details at zero, then each field in turn at the values it is checked at *)
CheckedDetails4 ==
    { ZeroDetails4 }
        \cup { [ZeroDetails4 EXCEPT !.detailsData = one] : one \in SampleBytes }

(***************************************************************************)
(* Cancel Order Reject Message                                             *)
(***************************************************************************)

CancelOrderRejectMessage ==
    [ timestamp               : Sample(8),
      execId                  : Sample(8),
      clientOrderId           : Sample(8),
      correlationId           : Sample(8),
      orderIdOptional         : Sample(8),
      instrumentId            : Sample(8),
      cancelOrderRejectReason : Sample(1),
      details                 : Details4 ]

EncodeCancelOrderRejectMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.clientOrderId
        \o message.correlationId
        \o message.orderIdOptional
        \o message.instrumentId
        \o message.cancelOrderRejectReason
        \o EncodeDetails4(message.details)

DecodeCancelOrderRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(execId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(clientOrderId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(correlationId.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderIdOptional.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET cancelOrderRejectReason == ReadBytes(instrumentId.rest, 1) IN IF ~cancelOrderRejectReason.ok THEN Fail ELSE
    LET details == DecodeDetails4(cancelOrderRejectReason.rest) IN IF ~details.ok THEN Fail ELSE
    Ok([ timestamp               |-> timestamp.value,
         execId                  |-> execId.value,
         clientOrderId           |-> clientOrderId.value,
         correlationId           |-> correlationId.value,
         orderIdOptional         |-> orderIdOptional.value,
         instrumentId            |-> instrumentId.value,
         cancelOrderRejectReason |-> cancelOrderRejectReason.value,
         details                 |-> details.value ], details.rest)

ZeroCancelOrderRejectMessage ==
    [ timestamp               |-> [i \in 1 .. 8 |-> 0],
      execId                  |-> [i \in 1 .. 8 |-> 0],
      clientOrderId           |-> [i \in 1 .. 8 |-> 0],
      correlationId           |-> [i \in 1 .. 8 |-> 0],
      orderIdOptional         |-> [i \in 1 .. 8 |-> 0],
      instrumentId            |-> [i \in 1 .. 8 |-> 0],
      cancelOrderRejectReason |-> [i \in 1 .. 1 |-> 0],
      details                 |-> ZeroDetails4 ]

(* Cancel Order Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderRejectMessage ==
    { ZeroCancelOrderRejectMessage }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.cancelOrderRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroCancelOrderRejectMessage EXCEPT !.details = one] : one \in CheckedDetails4 }

(***************************************************************************)
(* Bid Qty: 9 bytes                                                        *)
(***************************************************************************)

BidQty2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeBidQty2(message) ==
    message.mantissa
        \o message.exponent

DecodeBidQty2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroBidQty2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Bid Qty at zero, then each field in turn at the values it is checked at *)
CheckedBidQty2 ==
    { ZeroBidQty2 }
        \cup { [ZeroBidQty2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidQty2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Qty: 9 bytes                                                        *)
(***************************************************************************)

AskQty2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeAskQty2(message) ==
    message.mantissa
        \o message.exponent

DecodeAskQty2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroAskQty2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Ask Qty at zero, then each field in turn at the values it is checked at *)
CheckedAskQty2 ==
    { ZeroAskQty2 }
        \cup { [ZeroAskQty2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroAskQty2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Filled Qty: 9 bytes                                                 *)
(***************************************************************************)

BidFilledQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeBidFilledQty(message) ==
    message.mantissa
        \o message.exponent

DecodeBidFilledQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroBidFilledQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Bid Filled Qty at zero, then each field in turn at the values it is checked at *)
CheckedBidFilledQty ==
    { ZeroBidFilledQty }
        \cup { [ZeroBidFilledQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidFilledQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Filled Qty: 9 bytes                                                 *)
(***************************************************************************)

AskFilledQty ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeAskFilledQty(message) ==
    message.mantissa
        \o message.exponent

DecodeAskFilledQty(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroAskFilledQty ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Ask Filled Qty at zero, then each field in turn at the values it is checked at *)
CheckedAskFilledQty ==
    { ZeroAskFilledQty }
        \cup { [ZeroAskFilledQty EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroAskFilledQty EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Quote Response Group: 80 bytes                                          *)
(***************************************************************************)

QuoteResponseGroup ==
    [ instrumentId    : Sample(8),
      bidOrderId      : Sample(8),
      askOrderId      : Sample(8),
      bidPrice        : Sample(8),
      askPrice        : Sample(8),
      bidQty          : BidQty2,
      askQty          : AskQty2,
      bidFilledQty    : BidFilledQty,
      askFilledQty    : AskFilledQty,
      bidStatus       : Sample(1),
      askStatus       : Sample(1),
      bidRejectReason : Sample(1),
      askRejectReason : Sample(1) ]

EncodeQuoteResponseGroup(message) ==
    message.instrumentId
        \o message.bidOrderId
        \o message.askOrderId
        \o message.bidPrice
        \o message.askPrice
        \o EncodeBidQty2(message.bidQty)
        \o EncodeAskQty2(message.askQty)
        \o EncodeBidFilledQty(message.bidFilledQty)
        \o EncodeAskFilledQty(message.askFilledQty)
        \o message.bidStatus
        \o message.askStatus
        \o message.bidRejectReason
        \o message.askRejectReason

DecodeQuoteResponseGroup(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET bidOrderId == ReadBytes(instrumentId.rest, 8) IN IF ~bidOrderId.ok THEN Fail ELSE
    LET askOrderId == ReadBytes(bidOrderId.rest, 8) IN IF ~askOrderId.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askOrderId.rest, 8) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidPrice.rest, 8) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidQty == DecodeBidQty2(askPrice.rest) IN IF ~bidQty.ok THEN Fail ELSE
    LET askQty == DecodeAskQty2(bidQty.rest) IN IF ~askQty.ok THEN Fail ELSE
    LET bidFilledQty == DecodeBidFilledQty(askQty.rest) IN IF ~bidFilledQty.ok THEN Fail ELSE
    LET askFilledQty == DecodeAskFilledQty(bidFilledQty.rest) IN IF ~askFilledQty.ok THEN Fail ELSE
    LET bidStatus == ReadBytes(askFilledQty.rest, 1) IN IF ~bidStatus.ok THEN Fail ELSE
    LET askStatus == ReadBytes(bidStatus.rest, 1) IN IF ~askStatus.ok THEN Fail ELSE
    LET bidRejectReason == ReadBytes(askStatus.rest, 1) IN IF ~bidRejectReason.ok THEN Fail ELSE
    LET askRejectReason == ReadBytes(bidRejectReason.rest, 1) IN IF ~askRejectReason.ok THEN Fail ELSE
    Ok([ instrumentId    |-> instrumentId.value,
         bidOrderId      |-> bidOrderId.value,
         askOrderId      |-> askOrderId.value,
         bidPrice        |-> bidPrice.value,
         askPrice        |-> askPrice.value,
         bidQty          |-> bidQty.value,
         askQty          |-> askQty.value,
         bidFilledQty    |-> bidFilledQty.value,
         askFilledQty    |-> askFilledQty.value,
         bidStatus       |-> bidStatus.value,
         askStatus       |-> askStatus.value,
         bidRejectReason |-> bidRejectReason.value,
         askRejectReason |-> askRejectReason.value ], askRejectReason.rest)

ZeroQuoteResponseGroup ==
    [ instrumentId    |-> [i \in 1 .. 8 |-> 0],
      bidOrderId      |-> [i \in 1 .. 8 |-> 0],
      askOrderId      |-> [i \in 1 .. 8 |-> 0],
      bidPrice        |-> [i \in 1 .. 8 |-> 0],
      askPrice        |-> [i \in 1 .. 8 |-> 0],
      bidQty          |-> ZeroBidQty2,
      askQty          |-> ZeroAskQty2,
      bidFilledQty    |-> ZeroBidFilledQty,
      askFilledQty    |-> ZeroAskFilledQty,
      bidStatus       |-> [i \in 1 .. 1 |-> 0],
      askStatus       |-> [i \in 1 .. 1 |-> 0],
      bidRejectReason |-> [i \in 1 .. 1 |-> 0],
      askRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Response Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteResponseGroup ==
    { ZeroQuoteResponseGroup }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.bidOrderId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.askOrderId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.bidPrice = one] : one \in Sample(8) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.askPrice = one] : one \in Sample(8) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.bidQty = one] : one \in CheckedBidQty2 }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.askQty = one] : one \in CheckedAskQty2 }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.bidFilledQty = one] : one \in CheckedBidFilledQty }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.askFilledQty = one] : one \in CheckedAskFilledQty }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.bidStatus = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.askStatus = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.bidRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroQuoteResponseGroup EXCEPT !.askRejectReason = one] : one \in Sample(1) }

(* A run of Quote Response Group, written one after another *)
RECURSIVE EncodeQuoteResponseGroupList(_)
EncodeQuoteResponseGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteResponseGroup(Head(messages)) \o EncodeQuoteResponseGroupList(Tail(messages))

(* As many Quote Response Group as the field that counts them says *)
RECURSIVE ReadQuoteResponseGroupList(_, _)
ReadQuoteResponseGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteResponseGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteResponseGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Response Group of each kind, for the lists that carry them *)
OneQuoteResponseGroup == { ZeroQuoteResponseGroup }

(***************************************************************************)
(* Quote Response Groups                                                   *)
(***************************************************************************)

QuoteResponseGroups ==
    [ blockLength        : Sample(2),
      quoteResponseGroup : SampleLists(OneQuoteResponseGroup) ]

EncodeQuoteResponseGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.quoteResponseGroup), 2)
        \o EncodeQuoteResponseGroupList(message.quoteResponseGroup)

DecodeQuoteResponseGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteResponseGroup == ReadQuoteResponseGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteResponseGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         quoteResponseGroup |-> quoteResponseGroup.value ], quoteResponseGroup.rest)

ZeroQuoteResponseGroups ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      quoteResponseGroup |-> << >> ]

(* Quote Response Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteResponseGroups ==
    { ZeroQuoteResponseGroups }
        \cup { [ZeroQuoteResponseGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroQuoteResponseGroups EXCEPT !.quoteResponseGroup = one] : one \in SampleLists(OneQuoteResponseGroup) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty5 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty5(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty5(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty5 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty5 ==
    { ZeroFillQty5 }
        \cup { [ZeroFillQty5 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty5 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Fills Group: 33 bytes                                               *)
(***************************************************************************)

BidFillsGroup ==
    [ matchId      : Sample(8),
      instrumentId : Sample(8),
      fillPrice    : Sample(8),
      fillQty      : FillQty5 ]

EncodeBidFillsGroup(message) ==
    message.matchId
        \o message.instrumentId
        \o message.fillPrice
        \o EncodeFillQty5(message.fillQty)

DecodeBidFillsGroup(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(matchId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(instrumentId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty5(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    Ok([ matchId      |-> matchId.value,
         instrumentId |-> instrumentId.value,
         fillPrice    |-> fillPrice.value,
         fillQty      |-> fillQty.value ], fillQty.rest)

ZeroBidFillsGroup ==
    [ matchId      |-> [i \in 1 .. 8 |-> 0],
      instrumentId |-> [i \in 1 .. 8 |-> 0],
      fillPrice    |-> [i \in 1 .. 8 |-> 0],
      fillQty      |-> ZeroFillQty5 ]

(* Bid Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedBidFillsGroup ==
    { ZeroBidFillsGroup }
        \cup { [ZeroBidFillsGroup EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroBidFillsGroup EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroBidFillsGroup EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroBidFillsGroup EXCEPT !.fillQty = one] : one \in CheckedFillQty5 }

(* A run of Bid Fills Group, written one after another *)
RECURSIVE EncodeBidFillsGroupList(_)
EncodeBidFillsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidFillsGroup(Head(messages)) \o EncodeBidFillsGroupList(Tail(messages))

(* As many Bid Fills Group as the field that counts them says *)
RECURSIVE ReadBidFillsGroupList(_, _)
ReadBidFillsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidFillsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidFillsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bid Fills Group of each kind, for the lists that carry them *)
OneBidFillsGroup == { ZeroBidFillsGroup }

(***************************************************************************)
(* Bid Fills Groups                                                        *)
(***************************************************************************)

BidFillsGroups ==
    [ blockLength   : Sample(2),
      bidFillsGroup : SampleLists(OneBidFillsGroup) ]

EncodeBidFillsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.bidFillsGroup), 2)
        \o EncodeBidFillsGroupList(message.bidFillsGroup)

DecodeBidFillsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET bidFillsGroup == ReadBidFillsGroupList(numInGroup.rest, numInGroup.value) IN IF ~bidFillsGroup.ok THEN Fail ELSE
    Ok([ blockLength   |-> blockLength.value,
         bidFillsGroup |-> bidFillsGroup.value ], bidFillsGroup.rest)

ZeroBidFillsGroups ==
    [ blockLength   |-> [i \in 1 .. 2 |-> 0],
      bidFillsGroup |-> << >> ]

(* Bid Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedBidFillsGroups ==
    { ZeroBidFillsGroups }
        \cup { [ZeroBidFillsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBidFillsGroups EXCEPT !.bidFillsGroup = one] : one \in SampleLists(OneBidFillsGroup) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty6 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty6(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty6(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty6 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty6 ==
    { ZeroFillQty6 }
        \cup { [ZeroFillQty6 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty6 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask Fills Group: 33 bytes                                               *)
(***************************************************************************)

AskFillsGroup ==
    [ matchId      : Sample(8),
      instrumentId : Sample(8),
      fillPrice    : Sample(8),
      fillQty      : FillQty6 ]

EncodeAskFillsGroup(message) ==
    message.matchId
        \o message.instrumentId
        \o message.fillPrice
        \o EncodeFillQty6(message.fillQty)

DecodeAskFillsGroup(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(matchId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(instrumentId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty6(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    Ok([ matchId      |-> matchId.value,
         instrumentId |-> instrumentId.value,
         fillPrice    |-> fillPrice.value,
         fillQty      |-> fillQty.value ], fillQty.rest)

ZeroAskFillsGroup ==
    [ matchId      |-> [i \in 1 .. 8 |-> 0],
      instrumentId |-> [i \in 1 .. 8 |-> 0],
      fillPrice    |-> [i \in 1 .. 8 |-> 0],
      fillQty      |-> ZeroFillQty6 ]

(* Ask Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedAskFillsGroup ==
    { ZeroAskFillsGroup }
        \cup { [ZeroAskFillsGroup EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroAskFillsGroup EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroAskFillsGroup EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroAskFillsGroup EXCEPT !.fillQty = one] : one \in CheckedFillQty6 }

(* A run of Ask Fills Group, written one after another *)
RECURSIVE EncodeAskFillsGroupList(_)
EncodeAskFillsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAskFillsGroup(Head(messages)) \o EncodeAskFillsGroupList(Tail(messages))

(* As many Ask Fills Group as the field that counts them says *)
RECURSIVE ReadAskFillsGroupList(_, _)
ReadAskFillsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAskFillsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAskFillsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ask Fills Group of each kind, for the lists that carry them *)
OneAskFillsGroup == { ZeroAskFillsGroup }

(***************************************************************************)
(* Ask Fills Groups                                                        *)
(***************************************************************************)

AskFillsGroups ==
    [ blockLength   : Sample(2),
      askFillsGroup : SampleLists(OneAskFillsGroup) ]

EncodeAskFillsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.askFillsGroup), 2)
        \o EncodeAskFillsGroupList(message.askFillsGroup)

DecodeAskFillsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET askFillsGroup == ReadAskFillsGroupList(numInGroup.rest, numInGroup.value) IN IF ~askFillsGroup.ok THEN Fail ELSE
    Ok([ blockLength   |-> blockLength.value,
         askFillsGroup |-> askFillsGroup.value ], askFillsGroup.rest)

ZeroAskFillsGroups ==
    [ blockLength   |-> [i \in 1 .. 2 |-> 0],
      askFillsGroup |-> << >> ]

(* Ask Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedAskFillsGroups ==
    { ZeroAskFillsGroups }
        \cup { [ZeroAskFillsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAskFillsGroups EXCEPT !.askFillsGroup = one] : one \in SampleLists(OneAskFillsGroup) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty7 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty7(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty7(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty7 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty7 ==
    { ZeroFillQty7 }
        \cup { [ZeroFillQty7 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty7 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Legs Group: 34 bytes                                                    *)
(***************************************************************************)

LegsGroup3 ==
    [ matchId   : Sample(8),
      fillId    : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty7,
      legSide   : Sample(1) ]

EncodeLegsGroup3(message) ==
    message.matchId
        \o message.fillId
        \o message.fillPrice
        \o EncodeFillQty7(message.fillQty)
        \o message.legSide

DecodeLegsGroup3(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillId == ReadBytes(matchId.rest, 8) IN IF ~fillId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty7(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(fillQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillId    |-> fillId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value,
         legSide   |-> legSide.value ], legSide.rest)

ZeroLegsGroup3 ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillId    |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty7,
      legSide   |-> [i \in 1 .. 1 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup3 ==
    { ZeroLegsGroup3 }
        \cup { [ZeroLegsGroup3 EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup3 EXCEPT !.fillId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup3 EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup3 EXCEPT !.fillQty = one] : one \in CheckedFillQty7 }
        \cup { [ZeroLegsGroup3 EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroup3List(_)
EncodeLegsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup3(Head(messages)) \o EncodeLegsGroup3List(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroup3List(_, _)
ReadLegsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup3 == { ZeroLegsGroup3 }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups3 ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup3) ]

EncodeLegsGroups3(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.legsGroup), 2)
        \o EncodeLegsGroup3List(message.legsGroup)

DecodeLegsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroup3List(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups3 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups3 ==
    { ZeroLegsGroups3 }
        \cup { [ZeroLegsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups3 EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup3) }

(***************************************************************************)
(* Mass Quote Response Message                                             *)
(***************************************************************************)

MassQuoteResponseMessage ==
    [ timestamp           : Sample(8),
      execId              : Sample(8),
      quoteId             : Sample(8),
      correlationId       : Sample(8),
      mmpGroupId          : Sample(8),
      receiveTime         : Sample(8),
      quoteResponseGroups : QuoteResponseGroups,
      bidFillsGroups      : BidFillsGroups,
      askFillsGroups      : AskFillsGroups,
      legsGroups          : LegsGroups3 ]

EncodeMassQuoteResponseMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.quoteId
        \o message.correlationId
        \o message.mmpGroupId
        \o message.receiveTime
        \o EncodeQuoteResponseGroups(message.quoteResponseGroups)
        \o EncodeBidFillsGroups(message.bidFillsGroups)
        \o EncodeAskFillsGroups(message.askFillsGroups)
        \o EncodeLegsGroups3(message.legsGroups)

DecodeMassQuoteResponseMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET quoteId == ReadBytes(execId.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(quoteId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(correlationId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET receiveTime == ReadBytes(mmpGroupId.rest, 8) IN IF ~receiveTime.ok THEN Fail ELSE
    LET quoteResponseGroups == DecodeQuoteResponseGroups(receiveTime.rest) IN IF ~quoteResponseGroups.ok THEN Fail ELSE
    LET bidFillsGroups == DecodeBidFillsGroups(quoteResponseGroups.rest) IN IF ~bidFillsGroups.ok THEN Fail ELSE
    LET askFillsGroups == DecodeAskFillsGroups(bidFillsGroups.rest) IN IF ~askFillsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups3(askFillsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         execId              |-> execId.value,
         quoteId             |-> quoteId.value,
         correlationId       |-> correlationId.value,
         mmpGroupId          |-> mmpGroupId.value,
         receiveTime         |-> receiveTime.value,
         quoteResponseGroups |-> quoteResponseGroups.value,
         bidFillsGroups      |-> bidFillsGroups.value,
         askFillsGroups      |-> askFillsGroups.value,
         legsGroups          |-> legsGroups.value ], legsGroups.rest)

ZeroMassQuoteResponseMessage ==
    [ timestamp           |-> [i \in 1 .. 8 |-> 0],
      execId              |-> [i \in 1 .. 8 |-> 0],
      quoteId             |-> [i \in 1 .. 8 |-> 0],
      correlationId       |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId          |-> [i \in 1 .. 8 |-> 0],
      receiveTime         |-> [i \in 1 .. 8 |-> 0],
      quoteResponseGroups |-> ZeroQuoteResponseGroups,
      bidFillsGroups      |-> ZeroBidFillsGroups,
      askFillsGroups      |-> ZeroAskFillsGroups,
      legsGroups          |-> ZeroLegsGroups3 ]

(* Mass Quote Response Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteResponseMessage ==
    { ZeroMassQuoteResponseMessage }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.receiveTime = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.quoteResponseGroups = one] : one \in CheckedQuoteResponseGroups }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.bidFillsGroups = one] : one \in CheckedBidFillsGroups }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.askFillsGroups = one] : one \in CheckedAskFillsGroups }
        \cup { [ZeroMassQuoteResponseMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups3 }

(***************************************************************************)
(* Details                                                                 *)
(***************************************************************************)

Details5 ==
    [ detailsData : SampleBytes ]

EncodeDetails5(message) ==
    EncodeUIntBE(Len(message.detailsData), 1)
        \o message.detailsData

DecodeDetails5(bytes) ==
    LET detailsLength == ReadUIntBE(bytes, 1) IN IF ~detailsLength.ok THEN Fail ELSE
    LET detailsData == ReadBytes(detailsLength.rest, detailsLength.value) IN IF ~detailsData.ok THEN Fail ELSE
    Ok([ detailsData |-> detailsData.value ], detailsData.rest)

ZeroDetails5 ==
    [ detailsData |-> << >> ]

(* Details at zero, then each field in turn at the values it is checked at *)
CheckedDetails5 ==
    { ZeroDetails5 }
        \cup { [ZeroDetails5 EXCEPT !.detailsData = one] : one \in SampleBytes }

(***************************************************************************)
(* Mass Quote Reject Message                                               *)
(***************************************************************************)

MassQuoteRejectMessage ==
    [ timestamp             : Sample(8),
      execId                : Sample(8),
      quoteId               : Sample(8),
      correlationId         : Sample(8),
      mmpGroupId            : Sample(8),
      massQuoteRejectReason : Sample(1),
      details               : Details5 ]

EncodeMassQuoteRejectMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.quoteId
        \o message.correlationId
        \o message.mmpGroupId
        \o message.massQuoteRejectReason
        \o EncodeDetails5(message.details)

DecodeMassQuoteRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET quoteId == ReadBytes(execId.rest, 8) IN IF ~quoteId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(quoteId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(correlationId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET massQuoteRejectReason == ReadBytes(mmpGroupId.rest, 1) IN IF ~massQuoteRejectReason.ok THEN Fail ELSE
    LET details == DecodeDetails5(massQuoteRejectReason.rest) IN IF ~details.ok THEN Fail ELSE
    Ok([ timestamp             |-> timestamp.value,
         execId                |-> execId.value,
         quoteId               |-> quoteId.value,
         correlationId         |-> correlationId.value,
         mmpGroupId            |-> mmpGroupId.value,
         massQuoteRejectReason |-> massQuoteRejectReason.value,
         details               |-> details.value ], details.rest)

ZeroMassQuoteRejectMessage ==
    [ timestamp             |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      quoteId               |-> [i \in 1 .. 8 |-> 0],
      correlationId         |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId            |-> [i \in 1 .. 8 |-> 0],
      massQuoteRejectReason |-> [i \in 1 .. 1 |-> 0],
      details               |-> ZeroDetails5 ]

(* Mass Quote Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteRejectMessage ==
    { ZeroMassQuoteRejectMessage }
        \cup { [ZeroMassQuoteRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRejectMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRejectMessage EXCEPT !.quoteId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRejectMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRejectMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteRejectMessage EXCEPT !.massQuoteRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroMassQuoteRejectMessage EXCEPT !.details = one] : one \in CheckedDetails5 }

(***************************************************************************)
(* Mass Cancel Response Message: 36 bytes                                  *)
(***************************************************************************)

MassCancelResponseMessage ==
    [ timestamp       : Sample(8),
      execId          : Sample(8),
      correlationId   : Sample(8),
      receiveTime     : Sample(8),
      totalOrderCount : Sample(4) ]

EncodeMassCancelResponseMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.correlationId
        \o message.receiveTime
        \o message.totalOrderCount

DecodeMassCancelResponseMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(execId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET receiveTime == ReadBytes(correlationId.rest, 8) IN IF ~receiveTime.ok THEN Fail ELSE
    LET totalOrderCount == ReadBytes(receiveTime.rest, 4) IN IF ~totalOrderCount.ok THEN Fail ELSE
    Ok([ timestamp       |-> timestamp.value,
         execId          |-> execId.value,
         correlationId   |-> correlationId.value,
         receiveTime     |-> receiveTime.value,
         totalOrderCount |-> totalOrderCount.value ], totalOrderCount.rest)

ZeroMassCancelResponseMessage ==
    [ timestamp       |-> [i \in 1 .. 8 |-> 0],
      execId          |-> [i \in 1 .. 8 |-> 0],
      correlationId   |-> [i \in 1 .. 8 |-> 0],
      receiveTime     |-> [i \in 1 .. 8 |-> 0],
      totalOrderCount |-> [i \in 1 .. 4 |-> 0] ]

(* Mass Cancel Response Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelResponseMessage ==
    { ZeroMassCancelResponseMessage }
        \cup { [ZeroMassCancelResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelResponseMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelResponseMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelResponseMessage EXCEPT !.receiveTime = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelResponseMessage EXCEPT !.totalOrderCount = one] : one \in Sample(4) }

(***************************************************************************)
(* Details                                                                 *)
(***************************************************************************)

Details6 ==
    [ detailsData : SampleBytes ]

EncodeDetails6(message) ==
    EncodeUIntBE(Len(message.detailsData), 1)
        \o message.detailsData

DecodeDetails6(bytes) ==
    LET detailsLength == ReadUIntBE(bytes, 1) IN IF ~detailsLength.ok THEN Fail ELSE
    LET detailsData == ReadBytes(detailsLength.rest, detailsLength.value) IN IF ~detailsData.ok THEN Fail ELSE
    Ok([ detailsData |-> detailsData.value ], detailsData.rest)

ZeroDetails6 ==
    [ detailsData |-> << >> ]

(* Details at zero, then each field in turn at the values it is checked at *)
CheckedDetails6 ==
    { ZeroDetails6 }
        \cup { [ZeroDetails6 EXCEPT !.detailsData = one] : one \in SampleBytes }

(***************************************************************************)
(* Mass Cancel Reject Message                                              *)
(***************************************************************************)

MassCancelRejectMessage ==
    [ timestamp              : Sample(8),
      execId                 : Sample(8),
      correlationId          : Sample(8),
      massCancelRejectReason : Sample(1),
      details                : Details6 ]

EncodeMassCancelRejectMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.correlationId
        \o message.massCancelRejectReason
        \o EncodeDetails6(message.details)

DecodeMassCancelRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET correlationId == ReadBytes(execId.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET massCancelRejectReason == ReadBytes(correlationId.rest, 1) IN IF ~massCancelRejectReason.ok THEN Fail ELSE
    LET details == DecodeDetails6(massCancelRejectReason.rest) IN IF ~details.ok THEN Fail ELSE
    Ok([ timestamp              |-> timestamp.value,
         execId                 |-> execId.value,
         correlationId          |-> correlationId.value,
         massCancelRejectReason |-> massCancelRejectReason.value,
         details                |-> details.value ], details.rest)

ZeroMassCancelRejectMessage ==
    [ timestamp              |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      correlationId          |-> [i \in 1 .. 8 |-> 0],
      massCancelRejectReason |-> [i \in 1 .. 1 |-> 0],
      details                |-> ZeroDetails6 ]

(* Mass Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelRejectMessage ==
    { ZeroMassCancelRejectMessage }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.massCancelRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.details = one] : one \in CheckedDetails6 }

(***************************************************************************)
(* Get Mass Quote Mmp Status Response Message: 32 bytes                    *)
(***************************************************************************)

GetMassQuoteMmpStatusResponseMessage ==
    [ timestamp       : Sample(8),
      correlationId   : Sample(8),
      mmpGroupId      : Sample(8),
      frozenUntilTime : Sample(8) ]

EncodeGetMassQuoteMmpStatusResponseMessage(message) ==
    message.timestamp
        \o message.correlationId
        \o message.mmpGroupId
        \o message.frozenUntilTime

DecodeGetMassQuoteMmpStatusResponseMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET correlationId == ReadBytes(timestamp.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(correlationId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET frozenUntilTime == ReadBytes(mmpGroupId.rest, 8) IN IF ~frozenUntilTime.ok THEN Fail ELSE
    Ok([ timestamp       |-> timestamp.value,
         correlationId   |-> correlationId.value,
         mmpGroupId      |-> mmpGroupId.value,
         frozenUntilTime |-> frozenUntilTime.value ], frozenUntilTime.rest)

ZeroGetMassQuoteMmpStatusResponseMessage ==
    [ timestamp       |-> [i \in 1 .. 8 |-> 0],
      correlationId   |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId      |-> [i \in 1 .. 8 |-> 0],
      frozenUntilTime |-> [i \in 1 .. 8 |-> 0] ]

(* Get Mass Quote Mmp Status Response Message at zero, then each field in turn at the values it is checked at *)
CheckedGetMassQuoteMmpStatusResponseMessage ==
    { ZeroGetMassQuoteMmpStatusResponseMessage }
        \cup { [ZeroGetMassQuoteMmpStatusResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroGetMassQuoteMmpStatusResponseMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroGetMassQuoteMmpStatusResponseMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroGetMassQuoteMmpStatusResponseMessage EXCEPT !.frozenUntilTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Get Mass Quote Mmp Status Reject Message: 17 bytes                      *)
(***************************************************************************)

GetMassQuoteMmpStatusRejectMessage ==
    [ timestamp             : Sample(8),
      correlationId         : Sample(8),
      mmpStatusRejectReason : Sample(1) ]

EncodeGetMassQuoteMmpStatusRejectMessage(message) ==
    message.timestamp
        \o message.correlationId
        \o message.mmpStatusRejectReason

DecodeGetMassQuoteMmpStatusRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET correlationId == ReadBytes(timestamp.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpStatusRejectReason == ReadBytes(correlationId.rest, 1) IN IF ~mmpStatusRejectReason.ok THEN Fail ELSE
    Ok([ timestamp             |-> timestamp.value,
         correlationId         |-> correlationId.value,
         mmpStatusRejectReason |-> mmpStatusRejectReason.value ], mmpStatusRejectReason.rest)

ZeroGetMassQuoteMmpStatusRejectMessage ==
    [ timestamp             |-> [i \in 1 .. 8 |-> 0],
      correlationId         |-> [i \in 1 .. 8 |-> 0],
      mmpStatusRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Get Mass Quote Mmp Status Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedGetMassQuoteMmpStatusRejectMessage ==
    { ZeroGetMassQuoteMmpStatusRejectMessage }
        \cup { [ZeroGetMassQuoteMmpStatusRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroGetMassQuoteMmpStatusRejectMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroGetMassQuoteMmpStatusRejectMessage EXCEPT !.mmpStatusRejectReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Get Orders Mmp Status Response Message: 32 bytes                        *)
(***************************************************************************)

GetOrdersMmpStatusResponseMessage ==
    [ timestamp       : Sample(8),
      correlationId   : Sample(8),
      currencyPairId  : Sample(8),
      frozenUntilTime : Sample(8) ]

EncodeGetOrdersMmpStatusResponseMessage(message) ==
    message.timestamp
        \o message.correlationId
        \o message.currencyPairId
        \o message.frozenUntilTime

DecodeGetOrdersMmpStatusResponseMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET correlationId == ReadBytes(timestamp.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET currencyPairId == ReadBytes(correlationId.rest, 8) IN IF ~currencyPairId.ok THEN Fail ELSE
    LET frozenUntilTime == ReadBytes(currencyPairId.rest, 8) IN IF ~frozenUntilTime.ok THEN Fail ELSE
    Ok([ timestamp       |-> timestamp.value,
         correlationId   |-> correlationId.value,
         currencyPairId  |-> currencyPairId.value,
         frozenUntilTime |-> frozenUntilTime.value ], frozenUntilTime.rest)

ZeroGetOrdersMmpStatusResponseMessage ==
    [ timestamp       |-> [i \in 1 .. 8 |-> 0],
      correlationId   |-> [i \in 1 .. 8 |-> 0],
      currencyPairId  |-> [i \in 1 .. 8 |-> 0],
      frozenUntilTime |-> [i \in 1 .. 8 |-> 0] ]

(* Get Orders Mmp Status Response Message at zero, then each field in turn at the values it is checked at *)
CheckedGetOrdersMmpStatusResponseMessage ==
    { ZeroGetOrdersMmpStatusResponseMessage }
        \cup { [ZeroGetOrdersMmpStatusResponseMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroGetOrdersMmpStatusResponseMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroGetOrdersMmpStatusResponseMessage EXCEPT !.currencyPairId = one] : one \in Sample(8) }
        \cup { [ZeroGetOrdersMmpStatusResponseMessage EXCEPT !.frozenUntilTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Get Orders Mmp Status Reject Message: 17 bytes                          *)
(***************************************************************************)

GetOrdersMmpStatusRejectMessage ==
    [ timestamp             : Sample(8),
      correlationId         : Sample(8),
      mmpStatusRejectReason : Sample(1) ]

EncodeGetOrdersMmpStatusRejectMessage(message) ==
    message.timestamp
        \o message.correlationId
        \o message.mmpStatusRejectReason

DecodeGetOrdersMmpStatusRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET correlationId == ReadBytes(timestamp.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET mmpStatusRejectReason == ReadBytes(correlationId.rest, 1) IN IF ~mmpStatusRejectReason.ok THEN Fail ELSE
    Ok([ timestamp             |-> timestamp.value,
         correlationId         |-> correlationId.value,
         mmpStatusRejectReason |-> mmpStatusRejectReason.value ], mmpStatusRejectReason.rest)

ZeroGetOrdersMmpStatusRejectMessage ==
    [ timestamp             |-> [i \in 1 .. 8 |-> 0],
      correlationId         |-> [i \in 1 .. 8 |-> 0],
      mmpStatusRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Get Orders Mmp Status Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedGetOrdersMmpStatusRejectMessage ==
    { ZeroGetOrdersMmpStatusRejectMessage }
        \cup { [ZeroGetOrdersMmpStatusRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroGetOrdersMmpStatusRejectMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroGetOrdersMmpStatusRejectMessage EXCEPT !.mmpStatusRejectReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty8 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty8(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty8(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty8 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty8 ==
    { ZeroFillQty8 }
        \cup { [ZeroFillQty8 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty8 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Total Filled: 9 bytes                                                   *)
(***************************************************************************)

TotalFilled3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeTotalFilled3(message) ==
    message.mantissa
        \o message.exponent

DecodeTotalFilled3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroTotalFilled3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Total Filled at zero, then each field in turn at the values it is checked at *)
CheckedTotalFilled3 ==
    { ZeroTotalFilled3 }
        \cup { [ZeroTotalFilled3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroTotalFilled3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Filled Fills Group: 60 bytes                                      *)
(***************************************************************************)

OrderFilledFillsGroup ==
    [ clientOrderId  : Sample(8),
      orderId        : Sample(8),
      instrumentId   : Sample(8),
      matchId        : Sample(8),
      price          : Sample(8),
      fillQty        : FillQty8,
      totalFilled    : TotalFilled3,
      side           : Sample(1),
      flagsFillFlags : Sample(1) ]

EncodeOrderFilledFillsGroup(message) ==
    message.clientOrderId
        \o message.orderId
        \o message.instrumentId
        \o message.matchId
        \o message.price
        \o EncodeFillQty8(message.fillQty)
        \o EncodeTotalFilled3(message.totalFilled)
        \o message.side
        \o message.flagsFillFlags

DecodeOrderFilledFillsGroup(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET matchId == ReadBytes(instrumentId.rest, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET price == ReadBytes(matchId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty8(price.rest) IN IF ~fillQty.ok THEN Fail ELSE
    LET totalFilled == DecodeTotalFilled3(fillQty.rest) IN IF ~totalFilled.ok THEN Fail ELSE
    LET side == ReadBytes(totalFilled.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET flagsFillFlags == ReadBytes(side.rest, 1) IN IF ~flagsFillFlags.ok THEN Fail ELSE
    Ok([ clientOrderId  |-> clientOrderId.value,
         orderId        |-> orderId.value,
         instrumentId   |-> instrumentId.value,
         matchId        |-> matchId.value,
         price          |-> price.value,
         fillQty        |-> fillQty.value,
         totalFilled    |-> totalFilled.value,
         side           |-> side.value,
         flagsFillFlags |-> flagsFillFlags.value ], flagsFillFlags.rest)

ZeroOrderFilledFillsGroup ==
    [ clientOrderId  |-> [i \in 1 .. 8 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      instrumentId   |-> [i \in 1 .. 8 |-> 0],
      matchId        |-> [i \in 1 .. 8 |-> 0],
      price          |-> [i \in 1 .. 8 |-> 0],
      fillQty        |-> ZeroFillQty8,
      totalFilled    |-> ZeroTotalFilled3,
      side           |-> [i \in 1 .. 1 |-> 0],
      flagsFillFlags |-> [i \in 1 .. 1 |-> 0] ]

(* Order Filled Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedOrderFilledFillsGroup ==
    { ZeroOrderFilledFillsGroup }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.fillQty = one] : one \in CheckedFillQty8 }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.totalFilled = one] : one \in CheckedTotalFilled3 }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderFilledFillsGroup EXCEPT !.flagsFillFlags = one] : one \in Sample(1) }

(* A run of Order Filled Fills Group, written one after another *)
RECURSIVE EncodeOrderFilledFillsGroupList(_)
EncodeOrderFilledFillsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrderFilledFillsGroup(Head(messages)) \o EncodeOrderFilledFillsGroupList(Tail(messages))

(* As many Order Filled Fills Group as the field that counts them says *)
RECURSIVE ReadOrderFilledFillsGroupList(_, _)
ReadOrderFilledFillsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrderFilledFillsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrderFilledFillsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Order Filled Fills Group of each kind, for the lists that carry them *)
OneOrderFilledFillsGroup == { ZeroOrderFilledFillsGroup }

(***************************************************************************)
(* Order Filled Fills Groups                                               *)
(***************************************************************************)

OrderFilledFillsGroups ==
    [ blockLength           : Sample(2),
      orderFilledFillsGroup : SampleLists(OneOrderFilledFillsGroup) ]

EncodeOrderFilledFillsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.orderFilledFillsGroup), 2)
        \o EncodeOrderFilledFillsGroupList(message.orderFilledFillsGroup)

DecodeOrderFilledFillsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET orderFilledFillsGroup == ReadOrderFilledFillsGroupList(numInGroup.rest, numInGroup.value) IN IF ~orderFilledFillsGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         orderFilledFillsGroup |-> orderFilledFillsGroup.value ], orderFilledFillsGroup.rest)

ZeroOrderFilledFillsGroups ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      orderFilledFillsGroup |-> << >> ]

(* Order Filled Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrderFilledFillsGroups ==
    { ZeroOrderFilledFillsGroups }
        \cup { [ZeroOrderFilledFillsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOrderFilledFillsGroups EXCEPT !.orderFilledFillsGroup = one] : one \in SampleLists(OneOrderFilledFillsGroup) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty9 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty9(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty9(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty9 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty9 ==
    { ZeroFillQty9 }
        \cup { [ZeroFillQty9 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty9 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Filled Legs Group: 34 bytes                                       *)
(***************************************************************************)

OrderFilledLegsGroup ==
    [ matchId : Sample(8),
      fillId  : Sample(8),
      price   : Sample(8),
      fillQty : FillQty9,
      legSide : Sample(1) ]

EncodeOrderFilledLegsGroup(message) ==
    message.matchId
        \o message.fillId
        \o message.price
        \o EncodeFillQty9(message.fillQty)
        \o message.legSide

DecodeOrderFilledLegsGroup(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillId == ReadBytes(matchId.rest, 8) IN IF ~fillId.ok THEN Fail ELSE
    LET price == ReadBytes(fillId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty9(price.rest) IN IF ~fillQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(fillQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ matchId |-> matchId.value,
         fillId  |-> fillId.value,
         price   |-> price.value,
         fillQty |-> fillQty.value,
         legSide |-> legSide.value ], legSide.rest)

ZeroOrderFilledLegsGroup ==
    [ matchId |-> [i \in 1 .. 8 |-> 0],
      fillId  |-> [i \in 1 .. 8 |-> 0],
      price   |-> [i \in 1 .. 8 |-> 0],
      fillQty |-> ZeroFillQty9,
      legSide |-> [i \in 1 .. 1 |-> 0] ]

(* Order Filled Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedOrderFilledLegsGroup ==
    { ZeroOrderFilledLegsGroup }
        \cup { [ZeroOrderFilledLegsGroup EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledLegsGroup EXCEPT !.fillId = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledLegsGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledLegsGroup EXCEPT !.fillQty = one] : one \in CheckedFillQty9 }
        \cup { [ZeroOrderFilledLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Order Filled Legs Group, written one after another *)
RECURSIVE EncodeOrderFilledLegsGroupList(_)
EncodeOrderFilledLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrderFilledLegsGroup(Head(messages)) \o EncodeOrderFilledLegsGroupList(Tail(messages))

(* As many Order Filled Legs Group as the field that counts them says *)
RECURSIVE ReadOrderFilledLegsGroupList(_, _)
ReadOrderFilledLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrderFilledLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrderFilledLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Order Filled Legs Group of each kind, for the lists that carry them *)
OneOrderFilledLegsGroup == { ZeroOrderFilledLegsGroup }

(***************************************************************************)
(* Order Filled Legs Groups                                                *)
(***************************************************************************)

OrderFilledLegsGroups ==
    [ blockLength          : Sample(2),
      orderFilledLegsGroup : SampleLists(OneOrderFilledLegsGroup) ]

EncodeOrderFilledLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.orderFilledLegsGroup), 2)
        \o EncodeOrderFilledLegsGroupList(message.orderFilledLegsGroup)

DecodeOrderFilledLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET orderFilledLegsGroup == ReadOrderFilledLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~orderFilledLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength          |-> blockLength.value,
         orderFilledLegsGroup |-> orderFilledLegsGroup.value ], orderFilledLegsGroup.rest)

ZeroOrderFilledLegsGroups ==
    [ blockLength          |-> [i \in 1 .. 2 |-> 0],
      orderFilledLegsGroup |-> << >> ]

(* Order Filled Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrderFilledLegsGroups ==
    { ZeroOrderFilledLegsGroups }
        \cup { [ZeroOrderFilledLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOrderFilledLegsGroups EXCEPT !.orderFilledLegsGroup = one] : one \in SampleLists(OneOrderFilledLegsGroup) }

(***************************************************************************)
(* Order Filled Message                                                    *)
(***************************************************************************)

OrderFilledMessage ==
    [ timestamp              : Sample(8),
      execId                 : Sample(8),
      orderFilledFillsGroups : OrderFilledFillsGroups,
      orderFilledLegsGroups  : OrderFilledLegsGroups ]

EncodeOrderFilledMessage(message) ==
    message.timestamp
        \o message.execId
        \o EncodeOrderFilledFillsGroups(message.orderFilledFillsGroups)
        \o EncodeOrderFilledLegsGroups(message.orderFilledLegsGroups)

DecodeOrderFilledMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET orderFilledFillsGroups == DecodeOrderFilledFillsGroups(execId.rest) IN IF ~orderFilledFillsGroups.ok THEN Fail ELSE
    LET orderFilledLegsGroups == DecodeOrderFilledLegsGroups(orderFilledFillsGroups.rest) IN IF ~orderFilledLegsGroups.ok THEN Fail ELSE
    Ok([ timestamp              |-> timestamp.value,
         execId                 |-> execId.value,
         orderFilledFillsGroups |-> orderFilledFillsGroups.value,
         orderFilledLegsGroups  |-> orderFilledLegsGroups.value ], orderFilledLegsGroups.rest)

ZeroOrderFilledMessage ==
    [ timestamp              |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      orderFilledFillsGroups |-> ZeroOrderFilledFillsGroups,
      orderFilledLegsGroups  |-> ZeroOrderFilledLegsGroups ]

(* Order Filled Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderFilledMessage ==
    { ZeroOrderFilledMessage }
        \cup { [ZeroOrderFilledMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrderFilledMessage EXCEPT !.orderFilledFillsGroups = one] : one \in CheckedOrderFilledFillsGroups }
        \cup { [ZeroOrderFilledMessage EXCEPT !.orderFilledLegsGroups = one] : one \in CheckedOrderFilledLegsGroups }

(***************************************************************************)
(* Total Filled: 9 bytes                                                   *)
(***************************************************************************)

TotalFilled4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeTotalFilled4(message) ==
    message.mantissa
        \o message.exponent

DecodeTotalFilled4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroTotalFilled4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Total Filled at zero, then each field in turn at the values it is checked at *)
CheckedTotalFilled4 ==
    { ZeroTotalFilled4 }
        \cup { [ZeroTotalFilled4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroTotalFilled4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Orders Canceled Group: 35 bytes                                         *)
(***************************************************************************)

OrdersCanceledGroup ==
    [ clientOrderId    : Sample(8),
      orderId          : Sample(8),
      instrumentId     : Sample(8),
      totalFilled      : TotalFilled4,
      cancelReason     : Sample(1),
      flagsCancelFlags : Sample(1) ]

EncodeOrdersCanceledGroup(message) ==
    message.clientOrderId
        \o message.orderId
        \o message.instrumentId
        \o EncodeTotalFilled4(message.totalFilled)
        \o message.cancelReason
        \o message.flagsCancelFlags

DecodeOrdersCanceledGroup(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET totalFilled == DecodeTotalFilled4(instrumentId.rest) IN IF ~totalFilled.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(totalFilled.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET flagsCancelFlags == ReadBytes(cancelReason.rest, 1) IN IF ~flagsCancelFlags.ok THEN Fail ELSE
    Ok([ clientOrderId    |-> clientOrderId.value,
         orderId          |-> orderId.value,
         instrumentId     |-> instrumentId.value,
         totalFilled      |-> totalFilled.value,
         cancelReason     |-> cancelReason.value,
         flagsCancelFlags |-> flagsCancelFlags.value ], flagsCancelFlags.rest)

ZeroOrdersCanceledGroup ==
    [ clientOrderId    |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      instrumentId     |-> [i \in 1 .. 8 |-> 0],
      totalFilled      |-> ZeroTotalFilled4,
      cancelReason     |-> [i \in 1 .. 1 |-> 0],
      flagsCancelFlags |-> [i \in 1 .. 1 |-> 0] ]

(* Orders Canceled Group at zero, then each field in turn at the values it is checked at *)
CheckedOrdersCanceledGroup ==
    { ZeroOrdersCanceledGroup }
        \cup { [ZeroOrdersCanceledGroup EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersCanceledGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersCanceledGroup EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersCanceledGroup EXCEPT !.totalFilled = one] : one \in CheckedTotalFilled4 }
        \cup { [ZeroOrdersCanceledGroup EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroOrdersCanceledGroup EXCEPT !.flagsCancelFlags = one] : one \in Sample(1) }

(* A run of Orders Canceled Group, written one after another *)
RECURSIVE EncodeOrdersCanceledGroupList(_)
EncodeOrdersCanceledGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrdersCanceledGroup(Head(messages)) \o EncodeOrdersCanceledGroupList(Tail(messages))

(* As many Orders Canceled Group as the field that counts them says *)
RECURSIVE ReadOrdersCanceledGroupList(_, _)
ReadOrdersCanceledGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrdersCanceledGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrdersCanceledGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Orders Canceled Group of each kind, for the lists that carry them *)
OneOrdersCanceledGroup == { ZeroOrdersCanceledGroup }

(***************************************************************************)
(* Orders Canceled Groups                                                  *)
(***************************************************************************)

OrdersCanceledGroups ==
    [ blockLength         : Sample(2),
      ordersCanceledGroup : SampleLists(OneOrdersCanceledGroup) ]

EncodeOrdersCanceledGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.ordersCanceledGroup), 2)
        \o EncodeOrdersCanceledGroupList(message.ordersCanceledGroup)

DecodeOrdersCanceledGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET ordersCanceledGroup == ReadOrdersCanceledGroupList(numInGroup.rest, numInGroup.value) IN IF ~ordersCanceledGroup.ok THEN Fail ELSE
    Ok([ blockLength         |-> blockLength.value,
         ordersCanceledGroup |-> ordersCanceledGroup.value ], ordersCanceledGroup.rest)

ZeroOrdersCanceledGroups ==
    [ blockLength         |-> [i \in 1 .. 2 |-> 0],
      ordersCanceledGroup |-> << >> ]

(* Orders Canceled Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrdersCanceledGroups ==
    { ZeroOrdersCanceledGroups }
        \cup { [ZeroOrdersCanceledGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOrdersCanceledGroups EXCEPT !.ordersCanceledGroup = one] : one \in SampleLists(OneOrdersCanceledGroup) }

(***************************************************************************)
(* Orders Canceled Message                                                 *)
(***************************************************************************)

OrdersCanceledMessage ==
    [ timestamp                : Sample(8),
      execId                   : Sample(8),
      flagsMultiPartEventFlags : Sample(1),
      ordersCanceledGroups     : OrdersCanceledGroups ]

EncodeOrdersCanceledMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.flagsMultiPartEventFlags
        \o EncodeOrdersCanceledGroups(message.ordersCanceledGroups)

DecodeOrdersCanceledMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET flagsMultiPartEventFlags == ReadBytes(execId.rest, 1) IN IF ~flagsMultiPartEventFlags.ok THEN Fail ELSE
    LET ordersCanceledGroups == DecodeOrdersCanceledGroups(flagsMultiPartEventFlags.rest) IN IF ~ordersCanceledGroups.ok THEN Fail ELSE
    Ok([ timestamp                |-> timestamp.value,
         execId                   |-> execId.value,
         flagsMultiPartEventFlags |-> flagsMultiPartEventFlags.value,
         ordersCanceledGroups     |-> ordersCanceledGroups.value ], ordersCanceledGroups.rest)

ZeroOrdersCanceledMessage ==
    [ timestamp                |-> [i \in 1 .. 8 |-> 0],
      execId                   |-> [i \in 1 .. 8 |-> 0],
      flagsMultiPartEventFlags |-> [i \in 1 .. 1 |-> 0],
      ordersCanceledGroups     |-> ZeroOrdersCanceledGroups ]

(* Orders Canceled Message at zero, then each field in turn at the values it is checked at *)
CheckedOrdersCanceledMessage ==
    { ZeroOrdersCanceledMessage }
        \cup { [ZeroOrdersCanceledMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrdersCanceledMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersCanceledMessage EXCEPT !.flagsMultiPartEventFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrdersCanceledMessage EXCEPT !.ordersCanceledGroups = one] : one \in CheckedOrdersCanceledGroups }

(***************************************************************************)
(* Quantity: 9 bytes                                                       *)
(***************************************************************************)

Quantity5 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeQuantity5(message) ==
    message.mantissa
        \o message.exponent

DecodeQuantity5(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroQuantity5 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuantity5 ==
    { ZeroQuantity5 }
        \cup { [ZeroQuantity5 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroQuantity5 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Total Filled: 9 bytes                                                   *)
(***************************************************************************)

TotalFilled5 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeTotalFilled5(message) ==
    message.mantissa
        \o message.exponent

DecodeTotalFilled5(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroTotalFilled5 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Total Filled at zero, then each field in turn at the values it is checked at *)
CheckedTotalFilled5 ==
    { ZeroTotalFilled5 }
        \cup { [ZeroTotalFilled5 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroTotalFilled5 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Visible Qty: 9 bytes                                                    *)
(***************************************************************************)

VisibleQty3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeVisibleQty3(message) ==
    message.mantissa
        \o message.exponent

DecodeVisibleQty3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroVisibleQty3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Visible Qty at zero, then each field in turn at the values it is checked at *)
CheckedVisibleQty3 ==
    { ZeroVisibleQty3 }
        \cup { [ZeroVisibleQty3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroVisibleQty3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty10 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty10(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty10(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty10 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty10 ==
    { ZeroFillQty10 }
        \cup { [ZeroFillQty10 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty10 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Fills Group: 25 bytes                                                   *)
(***************************************************************************)

FillsGroup3 ==
    [ matchId   : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty10 ]

EncodeFillsGroup3(message) ==
    message.matchId
        \o message.fillPrice
        \o EncodeFillQty10(message.fillQty)

DecodeFillsGroup3(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(matchId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty10(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value ], fillQty.rest)

ZeroFillsGroup3 ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty10 ]

(* Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroup3 ==
    { ZeroFillsGroup3 }
        \cup { [ZeroFillsGroup3 EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup3 EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroFillsGroup3 EXCEPT !.fillQty = one] : one \in CheckedFillQty10 }

(* A run of Fills Group, written one after another *)
RECURSIVE EncodeFillsGroup3List(_)
EncodeFillsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGroup3(Head(messages)) \o EncodeFillsGroup3List(Tail(messages))

(* As many Fills Group as the field that counts them says *)
RECURSIVE ReadFillsGroup3List(_, _)
ReadFillsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Group of each kind, for the lists that carry them *)
OneFillsGroup3 == { ZeroFillsGroup3 }

(***************************************************************************)
(* Fills Groups                                                            *)
(***************************************************************************)

FillsGroups3 ==
    [ blockLength : Sample(2),
      fillsGroup  : SampleLists(OneFillsGroup3) ]

EncodeFillsGroups3(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.fillsGroup), 2)
        \o EncodeFillsGroup3List(message.fillsGroup)

DecodeFillsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillsGroup == ReadFillsGroup3List(numInGroup.rest, numInGroup.value) IN IF ~fillsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         fillsGroup  |-> fillsGroup.value ], fillsGroup.rest)

ZeroFillsGroups3 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      fillsGroup  |-> << >> ]

(* Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillsGroups3 ==
    { ZeroFillsGroups3 }
        \cup { [ZeroFillsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFillsGroups3 EXCEPT !.fillsGroup = one] : one \in SampleLists(OneFillsGroup3) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty11 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty11(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty11(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty11 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty11 ==
    { ZeroFillQty11 }
        \cup { [ZeroFillQty11 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty11 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Legs Group: 34 bytes                                                    *)
(***************************************************************************)

LegsGroup4 ==
    [ matchId   : Sample(8),
      fillId    : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty11,
      legSide   : Sample(1) ]

EncodeLegsGroup4(message) ==
    message.matchId
        \o message.fillId
        \o message.fillPrice
        \o EncodeFillQty11(message.fillQty)
        \o message.legSide

DecodeLegsGroup4(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillId == ReadBytes(matchId.rest, 8) IN IF ~fillId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty11(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(fillQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillId    |-> fillId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value,
         legSide   |-> legSide.value ], legSide.rest)

ZeroLegsGroup4 ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillId    |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty11,
      legSide   |-> [i \in 1 .. 1 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup4 ==
    { ZeroLegsGroup4 }
        \cup { [ZeroLegsGroup4 EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup4 EXCEPT !.fillId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup4 EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup4 EXCEPT !.fillQty = one] : one \in CheckedFillQty11 }
        \cup { [ZeroLegsGroup4 EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroup4List(_)
EncodeLegsGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup4(Head(messages)) \o EncodeLegsGroup4List(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroup4List(_, _)
ReadLegsGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup4 == { ZeroLegsGroup4 }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups4 ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup4) ]

EncodeLegsGroups4(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.legsGroup), 2)
        \o EncodeLegsGroup4List(message.legsGroup)

DecodeLegsGroups4(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroup4List(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups4 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups4 ==
    { ZeroLegsGroups4 }
        \cup { [ZeroLegsGroups4 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups4 EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup4) }

(***************************************************************************)
(* Order Placed Message                                                    *)
(***************************************************************************)

OrderPlacedMessage ==
    [ timestamp     : Sample(8),
      execId        : Sample(8),
      clientOrderId : Sample(8),
      orderId       : Sample(8),
      instrumentId  : Sample(8),
      price         : Sample(8),
      quantity      : Quantity5,
      totalFilled   : TotalFilled5,
      visibleQty    : VisibleQty3,
      status        : Sample(1),
      cancelReason  : Sample(1),
      padding3      : Sample(3),
      correlationId : Sample(8),
      fillsGroups   : FillsGroups3,
      legsGroups    : LegsGroups4 ]

EncodeOrderPlacedMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.clientOrderId
        \o message.orderId
        \o message.instrumentId
        \o message.price
        \o EncodeQuantity5(message.quantity)
        \o EncodeTotalFilled5(message.totalFilled)
        \o EncodeVisibleQty3(message.visibleQty)
        \o message.status
        \o message.cancelReason
        \o message.padding3
        \o message.correlationId
        \o EncodeFillsGroups3(message.fillsGroups)
        \o EncodeLegsGroups4(message.legsGroups)

DecodeOrderPlacedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(execId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == DecodeQuantity5(price.rest) IN IF ~quantity.ok THEN Fail ELSE
    LET totalFilled == DecodeTotalFilled5(quantity.rest) IN IF ~totalFilled.ok THEN Fail ELSE
    LET visibleQty == DecodeVisibleQty3(totalFilled.rest) IN IF ~visibleQty.ok THEN Fail ELSE
    LET status == ReadBytes(visibleQty.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(status.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET padding3 == ReadBytes(cancelReason.rest, 3) IN IF ~padding3.ok THEN Fail ELSE
    LET correlationId == ReadBytes(padding3.rest, 8) IN IF ~correlationId.ok THEN Fail ELSE
    LET fillsGroups == DecodeFillsGroups3(correlationId.rest) IN IF ~fillsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups4(fillsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         execId        |-> execId.value,
         clientOrderId |-> clientOrderId.value,
         orderId       |-> orderId.value,
         instrumentId  |-> instrumentId.value,
         price         |-> price.value,
         quantity      |-> quantity.value,
         totalFilled   |-> totalFilled.value,
         visibleQty    |-> visibleQty.value,
         status        |-> status.value,
         cancelReason  |-> cancelReason.value,
         padding3      |-> padding3.value,
         correlationId |-> correlationId.value,
         fillsGroups   |-> fillsGroups.value,
         legsGroups    |-> legsGroups.value ], legsGroups.rest)

ZeroOrderPlacedMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      clientOrderId |-> [i \in 1 .. 8 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 8 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      quantity      |-> ZeroQuantity5,
      totalFilled   |-> ZeroTotalFilled5,
      visibleQty    |-> ZeroVisibleQty3,
      status        |-> [i \in 1 .. 1 |-> 0],
      cancelReason  |-> [i \in 1 .. 1 |-> 0],
      padding3      |-> [i \in 1 .. 3 |-> 0],
      correlationId |-> [i \in 1 .. 8 |-> 0],
      fillsGroups   |-> ZeroFillsGroups3,
      legsGroups    |-> ZeroLegsGroups4 ]

(* Order Placed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderPlacedMessage ==
    { ZeroOrderPlacedMessage }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.quantity = one] : one \in CheckedQuantity5 }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.totalFilled = one] : one \in CheckedTotalFilled5 }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.visibleQty = one] : one \in CheckedVisibleQty3 }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.padding3 = one] : one \in Sample(3) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.correlationId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.fillsGroups = one] : one \in CheckedFillsGroups3 }
        \cup { [ZeroOrderPlacedMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups4 }

(***************************************************************************)
(* Quantity: 9 bytes                                                       *)
(***************************************************************************)

Quantity6 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeQuantity6(message) ==
    message.mantissa
        \o message.exponent

DecodeQuantity6(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroQuantity6 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Quantity at zero, then each field in turn at the values it is checked at *)
CheckedQuantity6 ==
    { ZeroQuantity6 }
        \cup { [ZeroQuantity6 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroQuantity6 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Total Filled: 9 bytes                                                   *)
(***************************************************************************)

TotalFilled6 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeTotalFilled6(message) ==
    message.mantissa
        \o message.exponent

DecodeTotalFilled6(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroTotalFilled6 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Total Filled at zero, then each field in turn at the values it is checked at *)
CheckedTotalFilled6 ==
    { ZeroTotalFilled6 }
        \cup { [ZeroTotalFilled6 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroTotalFilled6 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Visible Qty: 9 bytes                                                    *)
(***************************************************************************)

VisibleQty4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeVisibleQty4(message) ==
    message.mantissa
        \o message.exponent

DecodeVisibleQty4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroVisibleQty4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Visible Qty at zero, then each field in turn at the values it is checked at *)
CheckedVisibleQty4 ==
    { ZeroVisibleQty4 }
        \cup { [ZeroVisibleQty4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroVisibleQty4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Orders Placed Group: 62 bytes                                           *)
(***************************************************************************)

OrdersPlacedGroup ==
    [ clientOrderId : Sample(8),
      orderId       : Sample(8),
      instrumentId  : Sample(8),
      price         : Sample(8),
      quantity      : Quantity6,
      totalFilled   : TotalFilled6,
      visibleQty    : VisibleQty4,
      side          : Sample(1),
      status        : Sample(1),
      cancelReason  : Sample(1) ]

EncodeOrdersPlacedGroup(message) ==
    message.clientOrderId
        \o message.orderId
        \o message.instrumentId
        \o message.price
        \o EncodeQuantity6(message.quantity)
        \o EncodeTotalFilled6(message.totalFilled)
        \o EncodeVisibleQty4(message.visibleQty)
        \o message.side
        \o message.status
        \o message.cancelReason

DecodeOrdersPlacedGroup(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == DecodeQuantity6(price.rest) IN IF ~quantity.ok THEN Fail ELSE
    LET totalFilled == DecodeTotalFilled6(quantity.rest) IN IF ~totalFilled.ok THEN Fail ELSE
    LET visibleQty == DecodeVisibleQty4(totalFilled.rest) IN IF ~visibleQty.ok THEN Fail ELSE
    LET side == ReadBytes(visibleQty.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET status == ReadBytes(side.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(status.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    Ok([ clientOrderId |-> clientOrderId.value,
         orderId       |-> orderId.value,
         instrumentId  |-> instrumentId.value,
         price         |-> price.value,
         quantity      |-> quantity.value,
         totalFilled   |-> totalFilled.value,
         visibleQty    |-> visibleQty.value,
         side          |-> side.value,
         status        |-> status.value,
         cancelReason  |-> cancelReason.value ], cancelReason.rest)

ZeroOrdersPlacedGroup ==
    [ clientOrderId |-> [i \in 1 .. 8 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 8 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      quantity      |-> ZeroQuantity6,
      totalFilled   |-> ZeroTotalFilled6,
      visibleQty    |-> ZeroVisibleQty4,
      side          |-> [i \in 1 .. 1 |-> 0],
      status        |-> [i \in 1 .. 1 |-> 0],
      cancelReason  |-> [i \in 1 .. 1 |-> 0] ]

(* Orders Placed Group at zero, then each field in turn at the values it is checked at *)
CheckedOrdersPlacedGroup ==
    { ZeroOrdersPlacedGroup }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.quantity = one] : one \in CheckedQuantity6 }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.totalFilled = one] : one \in CheckedTotalFilled6 }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.visibleQty = one] : one \in CheckedVisibleQty4 }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOrdersPlacedGroup EXCEPT !.cancelReason = one] : one \in Sample(1) }

(* A run of Orders Placed Group, written one after another *)
RECURSIVE EncodeOrdersPlacedGroupList(_)
EncodeOrdersPlacedGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrdersPlacedGroup(Head(messages)) \o EncodeOrdersPlacedGroupList(Tail(messages))

(* As many Orders Placed Group as the field that counts them says *)
RECURSIVE ReadOrdersPlacedGroupList(_, _)
ReadOrdersPlacedGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrdersPlacedGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrdersPlacedGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Orders Placed Group of each kind, for the lists that carry them *)
OneOrdersPlacedGroup == { ZeroOrdersPlacedGroup }

(***************************************************************************)
(* Orders Placed Groups                                                    *)
(***************************************************************************)

OrdersPlacedGroups ==
    [ blockLength       : Sample(2),
      ordersPlacedGroup : SampleLists(OneOrdersPlacedGroup) ]

EncodeOrdersPlacedGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.ordersPlacedGroup), 2)
        \o EncodeOrdersPlacedGroupList(message.ordersPlacedGroup)

DecodeOrdersPlacedGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET ordersPlacedGroup == ReadOrdersPlacedGroupList(numInGroup.rest, numInGroup.value) IN IF ~ordersPlacedGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         ordersPlacedGroup |-> ordersPlacedGroup.value ], ordersPlacedGroup.rest)

ZeroOrdersPlacedGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      ordersPlacedGroup |-> << >> ]

(* Orders Placed Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrdersPlacedGroups ==
    { ZeroOrdersPlacedGroups }
        \cup { [ZeroOrdersPlacedGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOrdersPlacedGroups EXCEPT !.ordersPlacedGroup = one] : one \in SampleLists(OneOrdersPlacedGroup) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty12 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty12(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty12(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty12 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty12 ==
    { ZeroFillQty12 }
        \cup { [ZeroFillQty12 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty12 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Orders Placed Fills Group: 33 bytes                                     *)
(***************************************************************************)

OrdersPlacedFillsGroup ==
    [ matchId   : Sample(8),
      orderId   : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty12 ]

EncodeOrdersPlacedFillsGroup(message) ==
    message.matchId
        \o message.orderId
        \o message.fillPrice
        \o EncodeFillQty12(message.fillQty)

DecodeOrdersPlacedFillsGroup(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET orderId == ReadBytes(matchId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(orderId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty12(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         orderId   |-> orderId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value ], fillQty.rest)

ZeroOrdersPlacedFillsGroup ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      orderId   |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty12 ]

(* Orders Placed Fills Group at zero, then each field in turn at the values it is checked at *)
CheckedOrdersPlacedFillsGroup ==
    { ZeroOrdersPlacedFillsGroup }
        \cup { [ZeroOrdersPlacedFillsGroup EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersPlacedFillsGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersPlacedFillsGroup EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrdersPlacedFillsGroup EXCEPT !.fillQty = one] : one \in CheckedFillQty12 }

(* A run of Orders Placed Fills Group, written one after another *)
RECURSIVE EncodeOrdersPlacedFillsGroupList(_)
EncodeOrdersPlacedFillsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrdersPlacedFillsGroup(Head(messages)) \o EncodeOrdersPlacedFillsGroupList(Tail(messages))

(* As many Orders Placed Fills Group as the field that counts them says *)
RECURSIVE ReadOrdersPlacedFillsGroupList(_, _)
ReadOrdersPlacedFillsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrdersPlacedFillsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrdersPlacedFillsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Orders Placed Fills Group of each kind, for the lists that carry them *)
OneOrdersPlacedFillsGroup == { ZeroOrdersPlacedFillsGroup }

(***************************************************************************)
(* Orders Placed Fills Groups                                              *)
(***************************************************************************)

OrdersPlacedFillsGroups ==
    [ blockLength            : Sample(2),
      ordersPlacedFillsGroup : SampleLists(OneOrdersPlacedFillsGroup) ]

EncodeOrdersPlacedFillsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.ordersPlacedFillsGroup), 2)
        \o EncodeOrdersPlacedFillsGroupList(message.ordersPlacedFillsGroup)

DecodeOrdersPlacedFillsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET ordersPlacedFillsGroup == ReadOrdersPlacedFillsGroupList(numInGroup.rest, numInGroup.value) IN IF ~ordersPlacedFillsGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         ordersPlacedFillsGroup |-> ordersPlacedFillsGroup.value ], ordersPlacedFillsGroup.rest)

ZeroOrdersPlacedFillsGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      ordersPlacedFillsGroup |-> << >> ]

(* Orders Placed Fills Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrdersPlacedFillsGroups ==
    { ZeroOrdersPlacedFillsGroups }
        \cup { [ZeroOrdersPlacedFillsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOrdersPlacedFillsGroups EXCEPT !.ordersPlacedFillsGroup = one] : one \in SampleLists(OneOrdersPlacedFillsGroup) }

(***************************************************************************)
(* Fill Qty: 9 bytes                                                       *)
(***************************************************************************)

FillQty13 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeFillQty13(message) ==
    message.mantissa
        \o message.exponent

DecodeFillQty13(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroFillQty13 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Fill Qty at zero, then each field in turn at the values it is checked at *)
CheckedFillQty13 ==
    { ZeroFillQty13 }
        \cup { [ZeroFillQty13 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFillQty13 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Legs Group: 34 bytes                                                    *)
(***************************************************************************)

LegsGroup5 ==
    [ matchId   : Sample(8),
      fillId    : Sample(8),
      fillPrice : Sample(8),
      fillQty   : FillQty13,
      legSide   : Sample(1) ]

EncodeLegsGroup5(message) ==
    message.matchId
        \o message.fillId
        \o message.fillPrice
        \o EncodeFillQty13(message.fillQty)
        \o message.legSide

DecodeLegsGroup5(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET fillId == ReadBytes(matchId.rest, 8) IN IF ~fillId.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillId.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET fillQty == DecodeFillQty13(fillPrice.rest) IN IF ~fillQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(fillQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ matchId   |-> matchId.value,
         fillId    |-> fillId.value,
         fillPrice |-> fillPrice.value,
         fillQty   |-> fillQty.value,
         legSide   |-> legSide.value ], legSide.rest)

ZeroLegsGroup5 ==
    [ matchId   |-> [i \in 1 .. 8 |-> 0],
      fillId    |-> [i \in 1 .. 8 |-> 0],
      fillPrice |-> [i \in 1 .. 8 |-> 0],
      fillQty   |-> ZeroFillQty13,
      legSide   |-> [i \in 1 .. 1 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup5 ==
    { ZeroLegsGroup5 }
        \cup { [ZeroLegsGroup5 EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup5 EXCEPT !.fillId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup5 EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup5 EXCEPT !.fillQty = one] : one \in CheckedFillQty13 }
        \cup { [ZeroLegsGroup5 EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroup5List(_)
EncodeLegsGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup5(Head(messages)) \o EncodeLegsGroup5List(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroup5List(_, _)
ReadLegsGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup5 == { ZeroLegsGroup5 }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups5 ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup5) ]

EncodeLegsGroups5(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.legsGroup), 2)
        \o EncodeLegsGroup5List(message.legsGroup)

DecodeLegsGroups5(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroup5List(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups5 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups5 ==
    { ZeroLegsGroups5 }
        \cup { [ZeroLegsGroups5 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups5 EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup5) }

(***************************************************************************)
(* Mass Quote Orders Placed Message                                        *)
(***************************************************************************)

MassQuoteOrdersPlacedMessage ==
    [ timestamp               : Sample(8),
      execId                  : Sample(8),
      mmpGroupId              : Sample(8),
      ordersPlacedGroups      : OrdersPlacedGroups,
      ordersPlacedFillsGroups : OrdersPlacedFillsGroups,
      legsGroups              : LegsGroups5 ]

EncodeMassQuoteOrdersPlacedMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.mmpGroupId
        \o EncodeOrdersPlacedGroups(message.ordersPlacedGroups)
        \o EncodeOrdersPlacedFillsGroups(message.ordersPlacedFillsGroups)
        \o EncodeLegsGroups5(message.legsGroups)

DecodeMassQuoteOrdersPlacedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(execId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET ordersPlacedGroups == DecodeOrdersPlacedGroups(mmpGroupId.rest) IN IF ~ordersPlacedGroups.ok THEN Fail ELSE
    LET ordersPlacedFillsGroups == DecodeOrdersPlacedFillsGroups(ordersPlacedGroups.rest) IN IF ~ordersPlacedFillsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups5(ordersPlacedFillsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    Ok([ timestamp               |-> timestamp.value,
         execId                  |-> execId.value,
         mmpGroupId              |-> mmpGroupId.value,
         ordersPlacedGroups      |-> ordersPlacedGroups.value,
         ordersPlacedFillsGroups |-> ordersPlacedFillsGroups.value,
         legsGroups              |-> legsGroups.value ], legsGroups.rest)

ZeroMassQuoteOrdersPlacedMessage ==
    [ timestamp               |-> [i \in 1 .. 8 |-> 0],
      execId                  |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId              |-> [i \in 1 .. 8 |-> 0],
      ordersPlacedGroups      |-> ZeroOrdersPlacedGroups,
      ordersPlacedFillsGroups |-> ZeroOrdersPlacedFillsGroups,
      legsGroups              |-> ZeroLegsGroups5 ]

(* Mass Quote Orders Placed Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteOrdersPlacedMessage ==
    { ZeroMassQuoteOrdersPlacedMessage }
        \cup { [ZeroMassQuoteOrdersPlacedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteOrdersPlacedMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteOrdersPlacedMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteOrdersPlacedMessage EXCEPT !.ordersPlacedGroups = one] : one \in CheckedOrdersPlacedGroups }
        \cup { [ZeroMassQuoteOrdersPlacedMessage EXCEPT !.ordersPlacedFillsGroups = one] : one \in CheckedOrdersPlacedFillsGroups }
        \cup { [ZeroMassQuoteOrdersPlacedMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups5 }

(***************************************************************************)
(* Mass Quote Mmp Triggered Message: 57 bytes                              *)
(***************************************************************************)

MassQuoteMmpTriggeredMessage ==
    [ timestamp     : Sample(8),
      execId        : Sample(8),
      mmpGroupId    : Sample(8),
      frozenUntil   : Sample(8),
      quantityLevel : Sample(8),
      vegaLevel     : Sample(8),
      deltaLevel    : Sample(8),
      trigger       : Sample(1) ]

EncodeMassQuoteMmpTriggeredMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.mmpGroupId
        \o message.frozenUntil
        \o message.quantityLevel
        \o message.vegaLevel
        \o message.deltaLevel
        \o message.trigger

DecodeMassQuoteMmpTriggeredMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(execId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET frozenUntil == ReadBytes(mmpGroupId.rest, 8) IN IF ~frozenUntil.ok THEN Fail ELSE
    LET quantityLevel == ReadBytes(frozenUntil.rest, 8) IN IF ~quantityLevel.ok THEN Fail ELSE
    LET vegaLevel == ReadBytes(quantityLevel.rest, 8) IN IF ~vegaLevel.ok THEN Fail ELSE
    LET deltaLevel == ReadBytes(vegaLevel.rest, 8) IN IF ~deltaLevel.ok THEN Fail ELSE
    LET trigger == ReadBytes(deltaLevel.rest, 1) IN IF ~trigger.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         execId        |-> execId.value,
         mmpGroupId    |-> mmpGroupId.value,
         frozenUntil   |-> frozenUntil.value,
         quantityLevel |-> quantityLevel.value,
         vegaLevel     |-> vegaLevel.value,
         deltaLevel    |-> deltaLevel.value,
         trigger       |-> trigger.value ], trigger.rest)

ZeroMassQuoteMmpTriggeredMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId    |-> [i \in 1 .. 8 |-> 0],
      frozenUntil   |-> [i \in 1 .. 8 |-> 0],
      quantityLevel |-> [i \in 1 .. 8 |-> 0],
      vegaLevel     |-> [i \in 1 .. 8 |-> 0],
      deltaLevel    |-> [i \in 1 .. 8 |-> 0],
      trigger       |-> [i \in 1 .. 1 |-> 0] ]

(* Mass Quote Mmp Triggered Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteMmpTriggeredMessage ==
    { ZeroMassQuoteMmpTriggeredMessage }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.frozenUntil = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.quantityLevel = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.vegaLevel = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.deltaLevel = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpTriggeredMessage EXCEPT !.trigger = one] : one \in Sample(1) }

(***************************************************************************)
(* Orders Mmp Triggered Message: 57 bytes                                  *)
(***************************************************************************)

OrdersMmpTriggeredMessage ==
    [ timestamp      : Sample(8),
      execId         : Sample(8),
      currencyPairId : Sample(8),
      frozenUntil    : Sample(8),
      quantityLevel  : Sample(8),
      vegaLevel      : Sample(8),
      deltaLevel     : Sample(8),
      trigger        : Sample(1) ]

EncodeOrdersMmpTriggeredMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.currencyPairId
        \o message.frozenUntil
        \o message.quantityLevel
        \o message.vegaLevel
        \o message.deltaLevel
        \o message.trigger

DecodeOrdersMmpTriggeredMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET currencyPairId == ReadBytes(execId.rest, 8) IN IF ~currencyPairId.ok THEN Fail ELSE
    LET frozenUntil == ReadBytes(currencyPairId.rest, 8) IN IF ~frozenUntil.ok THEN Fail ELSE
    LET quantityLevel == ReadBytes(frozenUntil.rest, 8) IN IF ~quantityLevel.ok THEN Fail ELSE
    LET vegaLevel == ReadBytes(quantityLevel.rest, 8) IN IF ~vegaLevel.ok THEN Fail ELSE
    LET deltaLevel == ReadBytes(vegaLevel.rest, 8) IN IF ~deltaLevel.ok THEN Fail ELSE
    LET trigger == ReadBytes(deltaLevel.rest, 1) IN IF ~trigger.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         execId         |-> execId.value,
         currencyPairId |-> currencyPairId.value,
         frozenUntil    |-> frozenUntil.value,
         quantityLevel  |-> quantityLevel.value,
         vegaLevel      |-> vegaLevel.value,
         deltaLevel     |-> deltaLevel.value,
         trigger        |-> trigger.value ], trigger.rest)

ZeroOrdersMmpTriggeredMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      execId         |-> [i \in 1 .. 8 |-> 0],
      currencyPairId |-> [i \in 1 .. 8 |-> 0],
      frozenUntil    |-> [i \in 1 .. 8 |-> 0],
      quantityLevel  |-> [i \in 1 .. 8 |-> 0],
      vegaLevel      |-> [i \in 1 .. 8 |-> 0],
      deltaLevel     |-> [i \in 1 .. 8 |-> 0],
      trigger        |-> [i \in 1 .. 1 |-> 0] ]

(* Orders Mmp Triggered Message at zero, then each field in turn at the values it is checked at *)
CheckedOrdersMmpTriggeredMessage ==
    { ZeroOrdersMmpTriggeredMessage }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.currencyPairId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.frozenUntil = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.quantityLevel = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.vegaLevel = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.deltaLevel = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpTriggeredMessage EXCEPT !.trigger = one] : one \in Sample(1) }

(***************************************************************************)
(* Mass Quote Mmp Unfrozen Message: 32 bytes                               *)
(***************************************************************************)

MassQuoteMmpUnfrozenMessage ==
    [ timestamp             : Sample(8),
      execId                : Sample(8),
      mmpGroupId            : Sample(8),
      correlationIdOptional : Sample(8) ]

EncodeMassQuoteMmpUnfrozenMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.mmpGroupId
        \o message.correlationIdOptional

DecodeMassQuoteMmpUnfrozenMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET mmpGroupId == ReadBytes(execId.rest, 8) IN IF ~mmpGroupId.ok THEN Fail ELSE
    LET correlationIdOptional == ReadBytes(mmpGroupId.rest, 8) IN IF ~correlationIdOptional.ok THEN Fail ELSE
    Ok([ timestamp             |-> timestamp.value,
         execId                |-> execId.value,
         mmpGroupId            |-> mmpGroupId.value,
         correlationIdOptional |-> correlationIdOptional.value ], correlationIdOptional.rest)

ZeroMassQuoteMmpUnfrozenMessage ==
    [ timestamp             |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      mmpGroupId            |-> [i \in 1 .. 8 |-> 0],
      correlationIdOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Mass Quote Mmp Unfrozen Message at zero, then each field in turn at the values it is checked at *)
CheckedMassQuoteMmpUnfrozenMessage ==
    { ZeroMassQuoteMmpUnfrozenMessage }
        \cup { [ZeroMassQuoteMmpUnfrozenMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpUnfrozenMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpUnfrozenMessage EXCEPT !.mmpGroupId = one] : one \in Sample(8) }
        \cup { [ZeroMassQuoteMmpUnfrozenMessage EXCEPT !.correlationIdOptional = one] : one \in Sample(8) }

(***************************************************************************)
(* Orders Mmp Unfrozen Message: 32 bytes                                   *)
(***************************************************************************)

OrdersMmpUnfrozenMessage ==
    [ timestamp             : Sample(8),
      execId                : Sample(8),
      currencyPairId        : Sample(8),
      correlationIdOptional : Sample(8) ]

EncodeOrdersMmpUnfrozenMessage(message) ==
    message.timestamp
        \o message.execId
        \o message.currencyPairId
        \o message.correlationIdOptional

DecodeOrdersMmpUnfrozenMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET execId == ReadBytes(timestamp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET currencyPairId == ReadBytes(execId.rest, 8) IN IF ~currencyPairId.ok THEN Fail ELSE
    LET correlationIdOptional == ReadBytes(currencyPairId.rest, 8) IN IF ~correlationIdOptional.ok THEN Fail ELSE
    Ok([ timestamp             |-> timestamp.value,
         execId                |-> execId.value,
         currencyPairId        |-> currencyPairId.value,
         correlationIdOptional |-> correlationIdOptional.value ], correlationIdOptional.rest)

ZeroOrdersMmpUnfrozenMessage ==
    [ timestamp             |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      currencyPairId        |-> [i \in 1 .. 8 |-> 0],
      correlationIdOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Orders Mmp Unfrozen Message at zero, then each field in turn at the values it is checked at *)
CheckedOrdersMmpUnfrozenMessage ==
    { ZeroOrdersMmpUnfrozenMessage }
        \cup { [ZeroOrdersMmpUnfrozenMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpUnfrozenMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpUnfrozenMessage EXCEPT !.currencyPairId = one] : one \in Sample(8) }
        \cup { [ZeroOrdersMmpUnfrozenMessage EXCEPT !.correlationIdOptional = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

LogonMessageCode == 1  \* 0x01
LogonConfMessageCode == 2  \* 0x02
LogoutMessageCode == 4  \* 0x04
LoggedOutMessageCode == 5  \* 0x05
HeartbeatMessageCode == 10  \* 0x0a
TestRequestMessageCode == 11  \* 0x0b
ResendRequestMessageCode == 20  \* 0x14
GapFillMessageCode == 21  \* 0x15
RejectMessageCode == 30  \* 0x1e
NewOrderRequestMessageCode == 100  \* 0x64
AmendOrderRequestMessageCode == 110  \* 0x6e
CancelOrderRequestMessageCode == 120  \* 0x78
CancelOrderByIdRequestMessageCode == 125  \* 0x7d
MassQuoteRequestMessageCode == 130  \* 0x82
MassCancelRequestMessageCode == 140  \* 0x8c
MassQuoteCancelRequestMessageCode == 145  \* 0x91
GetMassQuoteMmpStatusRequestMessageCode == 155  \* 0x9b
GetOrdersMmpStatusRequestMessageCode == 156  \* 0x9c
NewOrderResponseMessageCode == 200  \* 0xc8
NewOrderRejectMessageCode == 202  \* 0xca
AmendOrderResponseMessageCode == 210  \* 0xd2
AmendOrderRejectMessageCode == 212  \* 0xd4
CancelOrderResponseMessageCode == 220  \* 0xdc
CancelOrderRejectMessageCode == 222  \* 0xde
MassQuoteResponseMessageCode == 230  \* 0xe6
MassQuoteRejectMessageCode == 232  \* 0xe8
MassCancelResponseMessageCode == 240  \* 0xf0
MassCancelRejectMessageCode == 242  \* 0xf2
GetMassQuoteMmpStatusResponseMessageCode == 280  \* 0x118
GetMassQuoteMmpStatusRejectMessageCode == 281  \* 0x119
GetOrdersMmpStatusResponseMessageCode == 282  \* 0x11a
GetOrdersMmpStatusRejectMessageCode == 283  \* 0x11b
OrderFilledMessageCode == 300  \* 0x12c
OrdersCanceledMessageCode == 310  \* 0x136
OrderPlacedMessageCode == 312  \* 0x138
MassQuoteOrdersPlacedMessageCode == 314  \* 0x13a
MassQuoteMmpTriggeredMessageCode == 320  \* 0x140
OrdersMmpTriggeredMessageCode == 322  \* 0x142
MassQuoteMmpUnfrozenMessageCode == 324  \* 0x144
OrdersMmpUnfrozenMessageCode == 326  \* 0x146

Payload ==
    [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogonConfMessageCode}, body : LogonConfMessage ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {LoggedOutMessageCode}, body : LoggedOutMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : HeartbeatMessage ]
        \cup [ tag : {TestRequestMessageCode}, body : TestRequestMessage ]
        \cup [ tag : {ResendRequestMessageCode}, body : ResendRequestMessage ]
        \cup [ tag : {GapFillMessageCode}, body : GapFillMessage ]
        \cup [ tag : {RejectMessageCode}, body : RejectMessage ]
        \cup [ tag : {NewOrderRequestMessageCode}, body : NewOrderRequestMessage ]
        \cup [ tag : {AmendOrderRequestMessageCode}, body : AmendOrderRequestMessage ]
        \cup [ tag : {CancelOrderRequestMessageCode}, body : CancelOrderRequestMessage ]
        \cup [ tag : {CancelOrderByIdRequestMessageCode}, body : CancelOrderByIdRequestMessage ]
        \cup [ tag : {MassQuoteRequestMessageCode}, body : MassQuoteRequestMessage ]
        \cup [ tag : {MassCancelRequestMessageCode}, body : MassCancelRequestMessage ]
        \cup [ tag : {MassQuoteCancelRequestMessageCode}, body : MassQuoteCancelRequestMessage ]
        \cup [ tag : {GetMassQuoteMmpStatusRequestMessageCode}, body : GetMassQuoteMmpStatusRequestMessage ]
        \cup [ tag : {GetOrdersMmpStatusRequestMessageCode}, body : GetOrdersMmpStatusRequestMessage ]
        \cup [ tag : {NewOrderResponseMessageCode}, body : NewOrderResponseMessage ]
        \cup [ tag : {NewOrderRejectMessageCode}, body : NewOrderRejectMessage ]
        \cup [ tag : {AmendOrderResponseMessageCode}, body : AmendOrderResponseMessage ]
        \cup [ tag : {AmendOrderRejectMessageCode}, body : AmendOrderRejectMessage ]
        \cup [ tag : {CancelOrderResponseMessageCode}, body : CancelOrderResponseMessage ]
        \cup [ tag : {CancelOrderRejectMessageCode}, body : CancelOrderRejectMessage ]
        \cup [ tag : {MassQuoteResponseMessageCode}, body : MassQuoteResponseMessage ]
        \cup [ tag : {MassQuoteRejectMessageCode}, body : MassQuoteRejectMessage ]
        \cup [ tag : {MassCancelResponseMessageCode}, body : MassCancelResponseMessage ]
        \cup [ tag : {MassCancelRejectMessageCode}, body : MassCancelRejectMessage ]
        \cup [ tag : {GetMassQuoteMmpStatusResponseMessageCode}, body : GetMassQuoteMmpStatusResponseMessage ]
        \cup [ tag : {GetMassQuoteMmpStatusRejectMessageCode}, body : GetMassQuoteMmpStatusRejectMessage ]
        \cup [ tag : {GetOrdersMmpStatusResponseMessageCode}, body : GetOrdersMmpStatusResponseMessage ]
        \cup [ tag : {GetOrdersMmpStatusRejectMessageCode}, body : GetOrdersMmpStatusRejectMessage ]
        \cup [ tag : {OrderFilledMessageCode}, body : OrderFilledMessage ]
        \cup [ tag : {OrdersCanceledMessageCode}, body : OrdersCanceledMessage ]
        \cup [ tag : {OrderPlacedMessageCode}, body : OrderPlacedMessage ]
        \cup [ tag : {MassQuoteOrdersPlacedMessageCode}, body : MassQuoteOrdersPlacedMessage ]
        \cup [ tag : {MassQuoteMmpTriggeredMessageCode}, body : MassQuoteMmpTriggeredMessage ]
        \cup [ tag : {OrdersMmpTriggeredMessageCode}, body : OrdersMmpTriggeredMessage ]
        \cup [ tag : {MassQuoteMmpUnfrozenMessageCode}, body : MassQuoteMmpUnfrozenMessage ]
        \cup [ tag : {OrdersMmpUnfrozenMessageCode}, body : OrdersMmpUnfrozenMessage ]

EncodePayload(message) ==
    CASE message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogonConfMessageCode -> EncodeLogonConfMessage(message.body)
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = LoggedOutMessageCode -> EncodeLoggedOutMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> EncodeHeartbeatMessage(message.body)
      [] message.tag = TestRequestMessageCode -> EncodeTestRequestMessage(message.body)
      [] message.tag = ResendRequestMessageCode -> EncodeResendRequestMessage(message.body)
      [] message.tag = GapFillMessageCode -> EncodeGapFillMessage(message.body)
      [] message.tag = RejectMessageCode -> EncodeRejectMessage(message.body)
      [] message.tag = NewOrderRequestMessageCode -> EncodeNewOrderRequestMessage(message.body)
      [] message.tag = AmendOrderRequestMessageCode -> EncodeAmendOrderRequestMessage(message.body)
      [] message.tag = CancelOrderRequestMessageCode -> EncodeCancelOrderRequestMessage(message.body)
      [] message.tag = CancelOrderByIdRequestMessageCode -> EncodeCancelOrderByIdRequestMessage(message.body)
      [] message.tag = MassQuoteRequestMessageCode -> EncodeMassQuoteRequestMessage(message.body)
      [] message.tag = MassCancelRequestMessageCode -> EncodeMassCancelRequestMessage(message.body)
      [] message.tag = MassQuoteCancelRequestMessageCode -> EncodeMassQuoteCancelRequestMessage(message.body)
      [] message.tag = GetMassQuoteMmpStatusRequestMessageCode -> EncodeGetMassQuoteMmpStatusRequestMessage(message.body)
      [] message.tag = GetOrdersMmpStatusRequestMessageCode -> EncodeGetOrdersMmpStatusRequestMessage(message.body)
      [] message.tag = NewOrderResponseMessageCode -> EncodeNewOrderResponseMessage(message.body)
      [] message.tag = NewOrderRejectMessageCode -> EncodeNewOrderRejectMessage(message.body)
      [] message.tag = AmendOrderResponseMessageCode -> EncodeAmendOrderResponseMessage(message.body)
      [] message.tag = AmendOrderRejectMessageCode -> EncodeAmendOrderRejectMessage(message.body)
      [] message.tag = CancelOrderResponseMessageCode -> EncodeCancelOrderResponseMessage(message.body)
      [] message.tag = CancelOrderRejectMessageCode -> EncodeCancelOrderRejectMessage(message.body)
      [] message.tag = MassQuoteResponseMessageCode -> EncodeMassQuoteResponseMessage(message.body)
      [] message.tag = MassQuoteRejectMessageCode -> EncodeMassQuoteRejectMessage(message.body)
      [] message.tag = MassCancelResponseMessageCode -> EncodeMassCancelResponseMessage(message.body)
      [] message.tag = MassCancelRejectMessageCode -> EncodeMassCancelRejectMessage(message.body)
      [] message.tag = GetMassQuoteMmpStatusResponseMessageCode -> EncodeGetMassQuoteMmpStatusResponseMessage(message.body)
      [] message.tag = GetMassQuoteMmpStatusRejectMessageCode -> EncodeGetMassQuoteMmpStatusRejectMessage(message.body)
      [] message.tag = GetOrdersMmpStatusResponseMessageCode -> EncodeGetOrdersMmpStatusResponseMessage(message.body)
      [] message.tag = GetOrdersMmpStatusRejectMessageCode -> EncodeGetOrdersMmpStatusRejectMessage(message.body)
      [] message.tag = OrderFilledMessageCode -> EncodeOrderFilledMessage(message.body)
      [] message.tag = OrdersCanceledMessageCode -> EncodeOrdersCanceledMessage(message.body)
      [] message.tag = OrderPlacedMessageCode -> EncodeOrderPlacedMessage(message.body)
      [] message.tag = MassQuoteOrdersPlacedMessageCode -> EncodeMassQuoteOrdersPlacedMessage(message.body)
      [] message.tag = MassQuoteMmpTriggeredMessageCode -> EncodeMassQuoteMmpTriggeredMessage(message.body)
      [] message.tag = OrdersMmpTriggeredMessageCode -> EncodeOrdersMmpTriggeredMessage(message.body)
      [] message.tag = MassQuoteMmpUnfrozenMessageCode -> EncodeMassQuoteMmpUnfrozenMessage(message.body)
      [] message.tag = OrdersMmpUnfrozenMessageCode -> EncodeOrdersMmpUnfrozenMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogonConfMessageCode -> DecodeLogonConfMessage(bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = LoggedOutMessageCode -> DecodeLoggedOutMessage(bytes)
              [] tag = HeartbeatMessageCode -> DecodeHeartbeatMessage(bytes)
              [] tag = TestRequestMessageCode -> DecodeTestRequestMessage(bytes)
              [] tag = ResendRequestMessageCode -> DecodeResendRequestMessage(bytes)
              [] tag = GapFillMessageCode -> DecodeGapFillMessage(bytes)
              [] tag = RejectMessageCode -> DecodeRejectMessage(bytes)
              [] tag = NewOrderRequestMessageCode -> DecodeNewOrderRequestMessage(bytes)
              [] tag = AmendOrderRequestMessageCode -> DecodeAmendOrderRequestMessage(bytes)
              [] tag = CancelOrderRequestMessageCode -> DecodeCancelOrderRequestMessage(bytes)
              [] tag = CancelOrderByIdRequestMessageCode -> DecodeCancelOrderByIdRequestMessage(bytes)
              [] tag = MassQuoteRequestMessageCode -> DecodeMassQuoteRequestMessage(bytes)
              [] tag = MassCancelRequestMessageCode -> DecodeMassCancelRequestMessage(bytes)
              [] tag = MassQuoteCancelRequestMessageCode -> DecodeMassQuoteCancelRequestMessage(bytes)
              [] tag = GetMassQuoteMmpStatusRequestMessageCode -> DecodeGetMassQuoteMmpStatusRequestMessage(bytes)
              [] tag = GetOrdersMmpStatusRequestMessageCode -> DecodeGetOrdersMmpStatusRequestMessage(bytes)
              [] tag = NewOrderResponseMessageCode -> DecodeNewOrderResponseMessage(bytes)
              [] tag = NewOrderRejectMessageCode -> DecodeNewOrderRejectMessage(bytes)
              [] tag = AmendOrderResponseMessageCode -> DecodeAmendOrderResponseMessage(bytes)
              [] tag = AmendOrderRejectMessageCode -> DecodeAmendOrderRejectMessage(bytes)
              [] tag = CancelOrderResponseMessageCode -> DecodeCancelOrderResponseMessage(bytes)
              [] tag = CancelOrderRejectMessageCode -> DecodeCancelOrderRejectMessage(bytes)
              [] tag = MassQuoteResponseMessageCode -> DecodeMassQuoteResponseMessage(bytes)
              [] tag = MassQuoteRejectMessageCode -> DecodeMassQuoteRejectMessage(bytes)
              [] tag = MassCancelResponseMessageCode -> DecodeMassCancelResponseMessage(bytes)
              [] tag = MassCancelRejectMessageCode -> DecodeMassCancelRejectMessage(bytes)
              [] tag = GetMassQuoteMmpStatusResponseMessageCode -> DecodeGetMassQuoteMmpStatusResponseMessage(bytes)
              [] tag = GetMassQuoteMmpStatusRejectMessageCode -> DecodeGetMassQuoteMmpStatusRejectMessage(bytes)
              [] tag = GetOrdersMmpStatusResponseMessageCode -> DecodeGetOrdersMmpStatusResponseMessage(bytes)
              [] tag = GetOrdersMmpStatusRejectMessageCode -> DecodeGetOrdersMmpStatusRejectMessage(bytes)
              [] tag = OrderFilledMessageCode -> DecodeOrderFilledMessage(bytes)
              [] tag = OrdersCanceledMessageCode -> DecodeOrdersCanceledMessage(bytes)
              [] tag = OrderPlacedMessageCode -> DecodeOrderPlacedMessage(bytes)
              [] tag = MassQuoteOrdersPlacedMessageCode -> DecodeMassQuoteOrdersPlacedMessage(bytes)
              [] tag = MassQuoteMmpTriggeredMessageCode -> DecodeMassQuoteMmpTriggeredMessage(bytes)
              [] tag = OrdersMmpTriggeredMessageCode -> DecodeOrdersMmpTriggeredMessage(bytes)
              [] tag = MassQuoteMmpUnfrozenMessageCode -> DecodeMassQuoteMmpUnfrozenMessage(bytes)
              [] tag = OrdersMmpUnfrozenMessageCode -> DecodeOrdersMmpUnfrozenMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogonConfMessageCode, body |-> one] : one \in CheckedLogonConfMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> LoggedOutMessageCode, body |-> one] : one \in CheckedLoggedOutMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> one] : one \in CheckedHeartbeatMessage }
        \cup { [tag |-> TestRequestMessageCode, body |-> one] : one \in CheckedTestRequestMessage }
        \cup { [tag |-> ResendRequestMessageCode, body |-> one] : one \in CheckedResendRequestMessage }
        \cup { [tag |-> GapFillMessageCode, body |-> one] : one \in CheckedGapFillMessage }
        \cup { [tag |-> RejectMessageCode, body |-> one] : one \in CheckedRejectMessage }
        \cup { [tag |-> NewOrderRequestMessageCode, body |-> one] : one \in CheckedNewOrderRequestMessage }
        \cup { [tag |-> AmendOrderRequestMessageCode, body |-> one] : one \in CheckedAmendOrderRequestMessage }
        \cup { [tag |-> CancelOrderRequestMessageCode, body |-> one] : one \in CheckedCancelOrderRequestMessage }
        \cup { [tag |-> CancelOrderByIdRequestMessageCode, body |-> one] : one \in CheckedCancelOrderByIdRequestMessage }
        \cup { [tag |-> MassQuoteRequestMessageCode, body |-> one] : one \in CheckedMassQuoteRequestMessage }
        \cup { [tag |-> MassCancelRequestMessageCode, body |-> one] : one \in CheckedMassCancelRequestMessage }
        \cup { [tag |-> MassQuoteCancelRequestMessageCode, body |-> one] : one \in CheckedMassQuoteCancelRequestMessage }
        \cup { [tag |-> GetMassQuoteMmpStatusRequestMessageCode, body |-> one] : one \in CheckedGetMassQuoteMmpStatusRequestMessage }
        \cup { [tag |-> GetOrdersMmpStatusRequestMessageCode, body |-> one] : one \in CheckedGetOrdersMmpStatusRequestMessage }
        \cup { [tag |-> NewOrderResponseMessageCode, body |-> one] : one \in CheckedNewOrderResponseMessage }
        \cup { [tag |-> NewOrderRejectMessageCode, body |-> one] : one \in CheckedNewOrderRejectMessage }
        \cup { [tag |-> AmendOrderResponseMessageCode, body |-> one] : one \in CheckedAmendOrderResponseMessage }
        \cup { [tag |-> AmendOrderRejectMessageCode, body |-> one] : one \in CheckedAmendOrderRejectMessage }
        \cup { [tag |-> CancelOrderResponseMessageCode, body |-> one] : one \in CheckedCancelOrderResponseMessage }
        \cup { [tag |-> CancelOrderRejectMessageCode, body |-> one] : one \in CheckedCancelOrderRejectMessage }
        \cup { [tag |-> MassQuoteResponseMessageCode, body |-> one] : one \in CheckedMassQuoteResponseMessage }
        \cup { [tag |-> MassQuoteRejectMessageCode, body |-> one] : one \in CheckedMassQuoteRejectMessage }
        \cup { [tag |-> MassCancelResponseMessageCode, body |-> one] : one \in CheckedMassCancelResponseMessage }
        \cup { [tag |-> MassCancelRejectMessageCode, body |-> one] : one \in CheckedMassCancelRejectMessage }
        \cup { [tag |-> GetMassQuoteMmpStatusResponseMessageCode, body |-> one] : one \in CheckedGetMassQuoteMmpStatusResponseMessage }
        \cup { [tag |-> GetMassQuoteMmpStatusRejectMessageCode, body |-> one] : one \in CheckedGetMassQuoteMmpStatusRejectMessage }
        \cup { [tag |-> GetOrdersMmpStatusResponseMessageCode, body |-> one] : one \in CheckedGetOrdersMmpStatusResponseMessage }
        \cup { [tag |-> GetOrdersMmpStatusRejectMessageCode, body |-> one] : one \in CheckedGetOrdersMmpStatusRejectMessage }
        \cup { [tag |-> OrderFilledMessageCode, body |-> one] : one \in CheckedOrderFilledMessage }
        \cup { [tag |-> OrdersCanceledMessageCode, body |-> one] : one \in CheckedOrdersCanceledMessage }
        \cup { [tag |-> OrderPlacedMessageCode, body |-> one] : one \in CheckedOrderPlacedMessage }
        \cup { [tag |-> MassQuoteOrdersPlacedMessageCode, body |-> one] : one \in CheckedMassQuoteOrdersPlacedMessage }
        \cup { [tag |-> MassQuoteMmpTriggeredMessageCode, body |-> one] : one \in CheckedMassQuoteMmpTriggeredMessage }
        \cup { [tag |-> OrdersMmpTriggeredMessageCode, body |-> one] : one \in CheckedOrdersMmpTriggeredMessage }
        \cup { [tag |-> MassQuoteMmpUnfrozenMessageCode, body |-> one] : one \in CheckedMassQuoteMmpUnfrozenMessage }
        \cup { [tag |-> OrdersMmpUnfrozenMessageCode, body |-> one] : one \in CheckedOrdersMmpUnfrozenMessage }

(***************************************************************************)
(* Sbe Message, framed by Message Length                                   *)
(***************************************************************************)

SbeMessage ==
    [ protocolId         : Sample(1),
      sessionFlags       : Sample(1),
      schemaVersion      : Sample(2),
      sequenceNumber     : Sample(8),
      lastProcessedSeqNo : Sample(8),
      sendTimeNs         : Sample(8),
      payload            : Payload,
      padding            : SampleBytes ]

EncodeSbeMessageBody(message) ==
    EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaVersion
        \o message.sequenceNumber
        \o message.lastProcessedSeqNo
        \o message.sendTimeNs
        \o EncodePayload(message.payload)
        \o message.padding

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeSbeMessage(message) ==
    LET body == EncodeSbeMessageBody(message)
    IN  message.protocolId \o message.sessionFlags \o EncodeUIntLE(Len(body) + 4, 2) \o body

DecodeSbeMessage(bytes) ==
    LET protocolId == ReadBytes(bytes, 1) IN IF ~protocolId.ok THEN Fail ELSE
    LET sessionFlags == ReadBytes(protocolId.rest, 1) IN IF ~sessionFlags.ok THEN Fail ELSE
    LET length == ReadUIntLE(sessionFlags.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET templateId == ReadUIntLE(framed, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaVersion == ReadBytes(templateId.rest, 2) IN IF ~schemaVersion.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(schemaVersion.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET lastProcessedSeqNo == ReadBytes(sequenceNumber.rest, 8) IN IF ~lastProcessedSeqNo.ok THEN Fail ELSE
    LET sendTimeNs == ReadBytes(lastProcessedSeqNo.rest, 8) IN IF ~sendTimeNs.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, sendTimeNs.rest) IN IF ~payload.ok THEN Fail ELSE
    LET padding == Ok(payload.rest, << >>) IN IF ~padding.ok THEN Fail ELSE
    IF padding.rest # << >> THEN Fail ELSE
    Ok([ protocolId         |-> protocolId.value,
         sessionFlags       |-> sessionFlags.value,
         schemaVersion      |-> schemaVersion.value,
         sequenceNumber     |-> sequenceNumber.value,
         lastProcessedSeqNo |-> lastProcessedSeqNo.value,
         sendTimeNs         |-> sendTimeNs.value,
         payload            |-> payload.value,
         padding            |-> padding.value ], beyond)

ZeroSbeMessage ==
    [ protocolId         |-> [i \in 1 .. 1 |-> 0],
      sessionFlags       |-> [i \in 1 .. 1 |-> 0],
      schemaVersion      |-> [i \in 1 .. 2 |-> 0],
      sequenceNumber     |-> [i \in 1 .. 8 |-> 0],
      lastProcessedSeqNo |-> [i \in 1 .. 8 |-> 0],
      sendTimeNs         |-> [i \in 1 .. 8 |-> 0],
      payload            |-> ZeroPayload,
      padding            |-> << >> ]

(* Sbe Message at zero, then each field in turn at the values it is checked at *)
CheckedSbeMessage ==
    { ZeroSbeMessage }
        \cup { [ZeroSbeMessage EXCEPT !.protocolId = one] : one \in Sample(1) }
        \cup { [ZeroSbeMessage EXCEPT !.sessionFlags = one] : one \in Sample(1) }
        \cup { [ZeroSbeMessage EXCEPT !.schemaVersion = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSbeMessage EXCEPT !.lastProcessedSeqNo = one] : one \in Sample(8) }
        \cup { [ZeroSbeMessage EXCEPT !.sendTimeNs = one] : one \in Sample(8) }
        \cup { [ZeroSbeMessage EXCEPT !.payload = one] : one \in CheckedPayload }
        \cup { [ZeroSbeMessage EXCEPT !.padding = one] : one \in SampleBytes }

(* A run of Sbe Message, written one after another *)
RECURSIVE EncodeSbeMessageList(_)
EncodeSbeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSbeMessage(Head(messages)) \o EncodeSbeMessageList(Tail(messages))

(* As many Sbe Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadSbeMessageAll(_)
ReadSbeMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeSbeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSbeMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Sbe Message of each kind, for the lists that carry them *)
OneSbeMessage ==
    { [ZeroSbeMessage EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> LogonConfMessageCode, body |-> ZeroLogonConfMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> ZeroLogoutMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> LoggedOutMessageCode, body |-> ZeroLoggedOutMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> ZeroHeartbeatMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> TestRequestMessageCode, body |-> ZeroTestRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> ResendRequestMessageCode, body |-> ZeroResendRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> GapFillMessageCode, body |-> ZeroGapFillMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> ZeroRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> NewOrderRequestMessageCode, body |-> ZeroNewOrderRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> AmendOrderRequestMessageCode, body |-> ZeroAmendOrderRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> CancelOrderRequestMessageCode, body |-> ZeroCancelOrderRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> CancelOrderByIdRequestMessageCode, body |-> ZeroCancelOrderByIdRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassQuoteRequestMessageCode, body |-> ZeroMassQuoteRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassCancelRequestMessageCode, body |-> ZeroMassCancelRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassQuoteCancelRequestMessageCode, body |-> ZeroMassQuoteCancelRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> GetMassQuoteMmpStatusRequestMessageCode, body |-> ZeroGetMassQuoteMmpStatusRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> GetOrdersMmpStatusRequestMessageCode, body |-> ZeroGetOrdersMmpStatusRequestMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> NewOrderResponseMessageCode, body |-> ZeroNewOrderResponseMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> NewOrderRejectMessageCode, body |-> ZeroNewOrderRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> AmendOrderResponseMessageCode, body |-> ZeroAmendOrderResponseMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> AmendOrderRejectMessageCode, body |-> ZeroAmendOrderRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> CancelOrderResponseMessageCode, body |-> ZeroCancelOrderResponseMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> CancelOrderRejectMessageCode, body |-> ZeroCancelOrderRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassQuoteResponseMessageCode, body |-> ZeroMassQuoteResponseMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassQuoteRejectMessageCode, body |-> ZeroMassQuoteRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassCancelResponseMessageCode, body |-> ZeroMassCancelResponseMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassCancelRejectMessageCode, body |-> ZeroMassCancelRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> GetMassQuoteMmpStatusResponseMessageCode, body |-> ZeroGetMassQuoteMmpStatusResponseMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> GetMassQuoteMmpStatusRejectMessageCode, body |-> ZeroGetMassQuoteMmpStatusRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> GetOrdersMmpStatusResponseMessageCode, body |-> ZeroGetOrdersMmpStatusResponseMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> GetOrdersMmpStatusRejectMessageCode, body |-> ZeroGetOrdersMmpStatusRejectMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> OrderFilledMessageCode, body |-> ZeroOrderFilledMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> OrdersCanceledMessageCode, body |-> ZeroOrdersCanceledMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> OrderPlacedMessageCode, body |-> ZeroOrderPlacedMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassQuoteOrdersPlacedMessageCode, body |-> ZeroMassQuoteOrdersPlacedMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassQuoteMmpTriggeredMessageCode, body |-> ZeroMassQuoteMmpTriggeredMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> OrdersMmpTriggeredMessageCode, body |-> ZeroOrdersMmpTriggeredMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> MassQuoteMmpUnfrozenMessageCode, body |-> ZeroMassQuoteMmpUnfrozenMessage]],
      [ZeroSbeMessage EXCEPT !.payload = [tag |-> OrdersMmpUnfrozenMessageCode, body |-> ZeroOrdersMmpUnfrozenMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ sbeMessage : SampleLists(OneSbeMessage) ]

EncodePacket(message) ==
    EncodeSbeMessageList(message.sbeMessage)

DecodePacket(bytes) ==
    LET sbeMessage == ReadSbeMessageAll(bytes) IN IF ~sbeMessage.ok THEN Fail ELSE
    Ok([ sbeMessage |-> sbeMessage.value ], sbeMessage.rest)

ZeroPacket ==
    [ sbeMessage |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.sbeMessage = one] : one \in SampleLists(OneSbeMessage) }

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

(* Every Logon Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonMessage ==
    \A message \in CheckedLogonMessage :
        LET read == DecodeLogonMessage(EncodeLogonMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Conf Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonConfMessage ==
    \A message \in CheckedLogonConfMessage :
        LET read == DecodeLogonConfMessage(EncodeLogonConfMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reason decodes back to what was encoded, and leaves nothing over *)
RoundTripReason ==
    \A message \in CheckedReason :
        LET read == DecodeReason(EncodeReason(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutMessage ==
    \A message \in CheckedLogoutMessage :
        LET read == DecodeLogoutMessage(EncodeLogoutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reason decodes back to what was encoded, and leaves nothing over *)
RoundTripReason2 ==
    \A message \in CheckedReason2 :
        LET read == DecodeReason2(EncodeReason2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logged Out Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoggedOutMessage ==
    \A message \in CheckedLoggedOutMessage :
        LET read == DecodeLoggedOutMessage(EncodeLoggedOutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatMessage ==
    \A message \in CheckedHeartbeatMessage :
        LET read == DecodeHeartbeatMessage(EncodeHeartbeatMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Test Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTestRequestMessage ==
    \A message \in CheckedTestRequestMessage :
        LET read == DecodeTestRequestMessage(EncodeTestRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Resend Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripResendRequestMessage ==
    \A message \in CheckedResendRequestMessage :
        LET read == DecodeResendRequestMessage(EncodeResendRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gap Fill Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGapFillMessage ==
    \A message \in CheckedGapFillMessage :
        LET read == DecodeGapFillMessage(EncodeGapFillMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Details decodes back to what was encoded, and leaves nothing over *)
RoundTripDetails ==
    \A message \in CheckedDetails :
        LET read == DecodeDetails(EncodeDetails(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRejectMessage ==
    \A message \in CheckedRejectMessage :
        LET read == DecodeRejectMessage(EncodeRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantity ==
    \A message \in CheckedQuantity :
        LET read == DecodeQuantity(EncodeQuantity(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Show Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripShowQty ==
    \A message \in CheckedShowQty :
        LET read == DecodeShowQty(EncodeShowQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderRequestMessage ==
    \A message \in CheckedNewOrderRequestMessage :
        LET read == DecodeNewOrderRequestMessage(EncodeNewOrderRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantity2 ==
    \A message \in CheckedQuantity2 :
        LET read == DecodeQuantity2(EncodeQuantity2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Show Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripShowQty2 ==
    \A message \in CheckedShowQty2 :
        LET read == DecodeShowQty2(EncodeShowQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Order Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrderRequestMessage ==
    \A message \in CheckedAmendOrderRequestMessage :
        LET read == DecodeAmendOrderRequestMessage(EncodeAmendOrderRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderRequestMessage ==
    \A message \in CheckedCancelOrderRequestMessage :
        LET read == DecodeCancelOrderRequestMessage(EncodeCancelOrderRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order By Id Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderByIdRequestMessage ==
    \A message \in CheckedCancelOrderByIdRequestMessage :
        LET read == DecodeCancelOrderByIdRequestMessage(EncodeCancelOrderByIdRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQty ==
    \A message \in CheckedBidQty :
        LET read == DecodeBidQty(EncodeBidQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQty ==
    \A message \in CheckedAskQty :
        LET read == DecodeAskQty(EncodeAskQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestGroup ==
    \A message \in CheckedQuoteRequestGroup :
        LET read == DecodeQuoteRequestGroup(EncodeQuoteRequestGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestGroups ==
    \A message \in CheckedQuoteRequestGroups :
        LET read == DecodeQuoteRequestGroups(EncodeQuoteRequestGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteRequestMessage ==
    \A message \in CheckedMassQuoteRequestMessage :
        LET read == DecodeMassQuoteRequestMessage(EncodeMassQuoteRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelRequestMessage ==
    \A message \in CheckedMassCancelRequestMessage :
        LET read == DecodeMassCancelRequestMessage(EncodeMassCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteCancelRequestMessage ==
    \A message \in CheckedMassQuoteCancelRequestMessage :
        LET read == DecodeMassQuoteCancelRequestMessage(EncodeMassQuoteCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Get Mass Quote Mmp Status Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGetMassQuoteMmpStatusRequestMessage ==
    \A message \in CheckedGetMassQuoteMmpStatusRequestMessage :
        LET read == DecodeGetMassQuoteMmpStatusRequestMessage(EncodeGetMassQuoteMmpStatusRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Get Orders Mmp Status Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGetOrdersMmpStatusRequestMessage ==
    \A message \in CheckedGetOrdersMmpStatusRequestMessage :
        LET read == DecodeGetOrdersMmpStatusRequestMessage(EncodeGetOrdersMmpStatusRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantity3 ==
    \A message \in CheckedQuantity3 :
        LET read == DecodeQuantity3(EncodeQuantity3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Filled decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalFilled ==
    \A message \in CheckedTotalFilled :
        LET read == DecodeTotalFilled(EncodeTotalFilled(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Visible Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripVisibleQty ==
    \A message \in CheckedVisibleQty :
        LET read == DecodeVisibleQty(EncodeVisibleQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty ==
    \A message \in CheckedFillQty :
        LET read == DecodeFillQty(EncodeFillQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup ==
    \A message \in CheckedFillsGroup :
        LET read == DecodeFillsGroup(EncodeFillsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups ==
    \A message \in CheckedFillsGroups :
        LET read == DecodeFillsGroups(EncodeFillsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty2 ==
    \A message \in CheckedFillQty2 :
        LET read == DecodeFillQty2(EncodeFillQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup ==
    \A message \in CheckedLegsGroup :
        LET read == DecodeLegsGroup(EncodeLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups ==
    \A message \in CheckedLegsGroups :
        LET read == DecodeLegsGroups(EncodeLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderResponseMessage ==
    \A message \in CheckedNewOrderResponseMessage :
        LET read == DecodeNewOrderResponseMessage(EncodeNewOrderResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Details decodes back to what was encoded, and leaves nothing over *)
RoundTripDetails2 ==
    \A message \in CheckedDetails2 :
        LET read == DecodeDetails2(EncodeDetails2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderRejectMessage ==
    \A message \in CheckedNewOrderRejectMessage :
        LET read == DecodeNewOrderRejectMessage(EncodeNewOrderRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantity4 ==
    \A message \in CheckedQuantity4 :
        LET read == DecodeQuantity4(EncodeQuantity4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Filled decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalFilled2 ==
    \A message \in CheckedTotalFilled2 :
        LET read == DecodeTotalFilled2(EncodeTotalFilled2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Visible Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripVisibleQty2 ==
    \A message \in CheckedVisibleQty2 :
        LET read == DecodeVisibleQty2(EncodeVisibleQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty3 ==
    \A message \in CheckedFillQty3 :
        LET read == DecodeFillQty3(EncodeFillQty3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup2 ==
    \A message \in CheckedFillsGroup2 :
        LET read == DecodeFillsGroup2(EncodeFillsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups2 ==
    \A message \in CheckedFillsGroups2 :
        LET read == DecodeFillsGroups2(EncodeFillsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty4 ==
    \A message \in CheckedFillQty4 :
        LET read == DecodeFillQty4(EncodeFillQty4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup2 ==
    \A message \in CheckedLegsGroup2 :
        LET read == DecodeLegsGroup2(EncodeLegsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups2 ==
    \A message \in CheckedLegsGroups2 :
        LET read == DecodeLegsGroups2(EncodeLegsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Order Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrderResponseMessage ==
    \A message \in CheckedAmendOrderResponseMessage :
        LET read == DecodeAmendOrderResponseMessage(EncodeAmendOrderResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Details decodes back to what was encoded, and leaves nothing over *)
RoundTripDetails3 ==
    \A message \in CheckedDetails3 :
        LET read == DecodeDetails3(EncodeDetails3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Order Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrderRejectMessage ==
    \A message \in CheckedAmendOrderRejectMessage :
        LET read == DecodeAmendOrderRejectMessage(EncodeAmendOrderRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderResponseMessage ==
    \A message \in CheckedCancelOrderResponseMessage :
        LET read == DecodeCancelOrderResponseMessage(EncodeCancelOrderResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Details decodes back to what was encoded, and leaves nothing over *)
RoundTripDetails4 ==
    \A message \in CheckedDetails4 :
        LET read == DecodeDetails4(EncodeDetails4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderRejectMessage ==
    \A message \in CheckedCancelOrderRejectMessage :
        LET read == DecodeCancelOrderRejectMessage(EncodeCancelOrderRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQty2 ==
    \A message \in CheckedBidQty2 :
        LET read == DecodeBidQty2(EncodeBidQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQty2 ==
    \A message \in CheckedAskQty2 :
        LET read == DecodeAskQty2(EncodeAskQty2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Filled Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripBidFilledQty ==
    \A message \in CheckedBidFilledQty :
        LET read == DecodeBidFilledQty(EncodeBidFilledQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Filled Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripAskFilledQty ==
    \A message \in CheckedAskFilledQty :
        LET read == DecodeAskFilledQty(EncodeAskFilledQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Response Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteResponseGroup ==
    \A message \in CheckedQuoteResponseGroup :
        LET read == DecodeQuoteResponseGroup(EncodeQuoteResponseGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Response Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteResponseGroups ==
    \A message \in CheckedQuoteResponseGroups :
        LET read == DecodeQuoteResponseGroups(EncodeQuoteResponseGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty5 ==
    \A message \in CheckedFillQty5 :
        LET read == DecodeFillQty5(EncodeFillQty5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBidFillsGroup ==
    \A message \in CheckedBidFillsGroup :
        LET read == DecodeBidFillsGroup(EncodeBidFillsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBidFillsGroups ==
    \A message \in CheckedBidFillsGroups :
        LET read == DecodeBidFillsGroups(EncodeBidFillsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty6 ==
    \A message \in CheckedFillQty6 :
        LET read == DecodeFillQty6(EncodeFillQty6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAskFillsGroup ==
    \A message \in CheckedAskFillsGroup :
        LET read == DecodeAskFillsGroup(EncodeAskFillsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAskFillsGroups ==
    \A message \in CheckedAskFillsGroups :
        LET read == DecodeAskFillsGroups(EncodeAskFillsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty7 ==
    \A message \in CheckedFillQty7 :
        LET read == DecodeFillQty7(EncodeFillQty7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup3 ==
    \A message \in CheckedLegsGroup3 :
        LET read == DecodeLegsGroup3(EncodeLegsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups3 ==
    \A message \in CheckedLegsGroups3 :
        LET read == DecodeLegsGroups3(EncodeLegsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteResponseMessage ==
    \A message \in CheckedMassQuoteResponseMessage :
        LET read == DecodeMassQuoteResponseMessage(EncodeMassQuoteResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Details decodes back to what was encoded, and leaves nothing over *)
RoundTripDetails5 ==
    \A message \in CheckedDetails5 :
        LET read == DecodeDetails5(EncodeDetails5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteRejectMessage ==
    \A message \in CheckedMassQuoteRejectMessage :
        LET read == DecodeMassQuoteRejectMessage(EncodeMassQuoteRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelResponseMessage ==
    \A message \in CheckedMassCancelResponseMessage :
        LET read == DecodeMassCancelResponseMessage(EncodeMassCancelResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Details decodes back to what was encoded, and leaves nothing over *)
RoundTripDetails6 ==
    \A message \in CheckedDetails6 :
        LET read == DecodeDetails6(EncodeDetails6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelRejectMessage ==
    \A message \in CheckedMassCancelRejectMessage :
        LET read == DecodeMassCancelRejectMessage(EncodeMassCancelRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Get Mass Quote Mmp Status Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGetMassQuoteMmpStatusResponseMessage ==
    \A message \in CheckedGetMassQuoteMmpStatusResponseMessage :
        LET read == DecodeGetMassQuoteMmpStatusResponseMessage(EncodeGetMassQuoteMmpStatusResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Get Mass Quote Mmp Status Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGetMassQuoteMmpStatusRejectMessage ==
    \A message \in CheckedGetMassQuoteMmpStatusRejectMessage :
        LET read == DecodeGetMassQuoteMmpStatusRejectMessage(EncodeGetMassQuoteMmpStatusRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Get Orders Mmp Status Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGetOrdersMmpStatusResponseMessage ==
    \A message \in CheckedGetOrdersMmpStatusResponseMessage :
        LET read == DecodeGetOrdersMmpStatusResponseMessage(EncodeGetOrdersMmpStatusResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Get Orders Mmp Status Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGetOrdersMmpStatusRejectMessage ==
    \A message \in CheckedGetOrdersMmpStatusRejectMessage :
        LET read == DecodeGetOrdersMmpStatusRejectMessage(EncodeGetOrdersMmpStatusRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty8 ==
    \A message \in CheckedFillQty8 :
        LET read == DecodeFillQty8(EncodeFillQty8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Filled decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalFilled3 ==
    \A message \in CheckedTotalFilled3 :
        LET read == DecodeTotalFilled3(EncodeTotalFilled3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Filled Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderFilledFillsGroup ==
    \A message \in CheckedOrderFilledFillsGroup :
        LET read == DecodeOrderFilledFillsGroup(EncodeOrderFilledFillsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Filled Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderFilledFillsGroups ==
    \A message \in CheckedOrderFilledFillsGroups :
        LET read == DecodeOrderFilledFillsGroups(EncodeOrderFilledFillsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty9 ==
    \A message \in CheckedFillQty9 :
        LET read == DecodeFillQty9(EncodeFillQty9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Filled Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderFilledLegsGroup ==
    \A message \in CheckedOrderFilledLegsGroup :
        LET read == DecodeOrderFilledLegsGroup(EncodeOrderFilledLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Filled Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderFilledLegsGroups ==
    \A message \in CheckedOrderFilledLegsGroups :
        LET read == DecodeOrderFilledLegsGroups(EncodeOrderFilledLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Filled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderFilledMessage ==
    \A message \in CheckedOrderFilledMessage :
        LET read == DecodeOrderFilledMessage(EncodeOrderFilledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Filled decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalFilled4 ==
    \A message \in CheckedTotalFilled4 :
        LET read == DecodeTotalFilled4(EncodeTotalFilled4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Canceled Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersCanceledGroup ==
    \A message \in CheckedOrdersCanceledGroup :
        LET read == DecodeOrdersCanceledGroup(EncodeOrdersCanceledGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Canceled Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersCanceledGroups ==
    \A message \in CheckedOrdersCanceledGroups :
        LET read == DecodeOrdersCanceledGroups(EncodeOrdersCanceledGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Canceled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersCanceledMessage ==
    \A message \in CheckedOrdersCanceledMessage :
        LET read == DecodeOrdersCanceledMessage(EncodeOrdersCanceledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantity5 ==
    \A message \in CheckedQuantity5 :
        LET read == DecodeQuantity5(EncodeQuantity5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Filled decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalFilled5 ==
    \A message \in CheckedTotalFilled5 :
        LET read == DecodeTotalFilled5(EncodeTotalFilled5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Visible Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripVisibleQty3 ==
    \A message \in CheckedVisibleQty3 :
        LET read == DecodeVisibleQty3(EncodeVisibleQty3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty10 ==
    \A message \in CheckedFillQty10 :
        LET read == DecodeFillQty10(EncodeFillQty10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroup3 ==
    \A message \in CheckedFillsGroup3 :
        LET read == DecodeFillsGroup3(EncodeFillsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGroups3 ==
    \A message \in CheckedFillsGroups3 :
        LET read == DecodeFillsGroups3(EncodeFillsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty11 ==
    \A message \in CheckedFillQty11 :
        LET read == DecodeFillQty11(EncodeFillQty11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup4 ==
    \A message \in CheckedLegsGroup4 :
        LET read == DecodeLegsGroup4(EncodeLegsGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups4 ==
    \A message \in CheckedLegsGroups4 :
        LET read == DecodeLegsGroups4(EncodeLegsGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Placed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderPlacedMessage ==
    \A message \in CheckedOrderPlacedMessage :
        LET read == DecodeOrderPlacedMessage(EncodeOrderPlacedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantity6 ==
    \A message \in CheckedQuantity6 :
        LET read == DecodeQuantity6(EncodeQuantity6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Filled decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalFilled6 ==
    \A message \in CheckedTotalFilled6 :
        LET read == DecodeTotalFilled6(EncodeTotalFilled6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Visible Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripVisibleQty4 ==
    \A message \in CheckedVisibleQty4 :
        LET read == DecodeVisibleQty4(EncodeVisibleQty4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Placed Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersPlacedGroup ==
    \A message \in CheckedOrdersPlacedGroup :
        LET read == DecodeOrdersPlacedGroup(EncodeOrdersPlacedGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Placed Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersPlacedGroups ==
    \A message \in CheckedOrdersPlacedGroups :
        LET read == DecodeOrdersPlacedGroups(EncodeOrdersPlacedGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty12 ==
    \A message \in CheckedFillQty12 :
        LET read == DecodeFillQty12(EncodeFillQty12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Placed Fills Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersPlacedFillsGroup ==
    \A message \in CheckedOrdersPlacedFillsGroup :
        LET read == DecodeOrdersPlacedFillsGroup(EncodeOrdersPlacedFillsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Placed Fills Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersPlacedFillsGroups ==
    \A message \in CheckedOrdersPlacedFillsGroups :
        LET read == DecodeOrdersPlacedFillsGroups(EncodeOrdersPlacedFillsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripFillQty13 ==
    \A message \in CheckedFillQty13 :
        LET read == DecodeFillQty13(EncodeFillQty13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup5 ==
    \A message \in CheckedLegsGroup5 :
        LET read == DecodeLegsGroup5(EncodeLegsGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups5 ==
    \A message \in CheckedLegsGroups5 :
        LET read == DecodeLegsGroups5(EncodeLegsGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Orders Placed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteOrdersPlacedMessage ==
    \A message \in CheckedMassQuoteOrdersPlacedMessage :
        LET read == DecodeMassQuoteOrdersPlacedMessage(EncodeMassQuoteOrdersPlacedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Mmp Triggered Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteMmpTriggeredMessage ==
    \A message \in CheckedMassQuoteMmpTriggeredMessage :
        LET read == DecodeMassQuoteMmpTriggeredMessage(EncodeMassQuoteMmpTriggeredMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Mmp Triggered Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersMmpTriggeredMessage ==
    \A message \in CheckedOrdersMmpTriggeredMessage :
        LET read == DecodeOrdersMmpTriggeredMessage(EncodeOrdersMmpTriggeredMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Quote Mmp Unfrozen Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassQuoteMmpUnfrozenMessage ==
    \A message \in CheckedMassQuoteMmpUnfrozenMessage :
        LET read == DecodeMassQuoteMmpUnfrozenMessage(EncodeMassQuoteMmpUnfrozenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orders Mmp Unfrozen Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrdersMmpUnfrozenMessage ==
    \A message \in CheckedOrdersMmpUnfrozenMessage :
        LET read == DecodeOrdersMmpUnfrozenMessage(EncodeOrdersMmpUnfrozenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sbe Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSbeMessage ==
    \A message \in CheckedSbeMessage :
        LET read == DecodeSbeMessage(EncodeSbeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripPacket ==
    \A message \in CheckedPacket :
        LET read == DecodePacket(EncodePacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesSbeMessage ==
    \A message \in CheckedSbeMessage :
        LET bytes == EncodeSbeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 0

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

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ clientId      |-> Placed(1, 16),
                     secret        |-> Placed(17, 48),
                     resetSeqNum   |-> Placed(65, 1),
                     schemaVersion |-> Placed(66, 2) ],
         sent  |-> Placed(1, 67) ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Conf Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonConfMessage ==
    << [ value |-> [ heartbeatIntervalSeconds |-> Placed(1, 4),
                     schemaVersion            |-> Placed(5, 2) ],
         sent  |-> Placed(1, 6) ] >>

(* Logon Conf Message writes every byte where the model places it, and reads it from there *)
LayoutLogonConfMessage ==
    \A at \in DOMAIN LaidLogonConfMessage :
        LET laid == LaidLogonConfMessage[at]
            read == DecodeLogonConfMessage(laid.sent)
        IN  /\ EncodeLogonConfMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reason laid out: what each field holds, and the bytes the model sends it as *)
LaidReason ==
    << [ value |-> [ reasonData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Reason writes every byte where the model places it, and reads it from there *)
LayoutReason ==
    \A at \in DOMAIN LaidReason :
        LET laid == LaidReason[at]
            read == DecodeReason(laid.sent)
        IN  /\ EncodeReason(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ reason |-> LaidReason[1].value ],
         sent  |-> LaidReason[1].sent ] >>

(* Logout Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutMessage ==
    \A at \in DOMAIN LaidLogoutMessage :
        LET laid == LaidLogoutMessage[at]
            read == DecodeLogoutMessage(laid.sent)
        IN  /\ EncodeLogoutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reason laid out: what each field holds, and the bytes the model sends it as *)
LaidReason2 ==
    << [ value |-> [ reasonData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Reason writes every byte where the model places it, and reads it from there *)
LayoutReason2 ==
    \A at \in DOMAIN LaidReason2 :
        LET laid == LaidReason2[at]
            read == DecodeReason2(laid.sent)
        IN  /\ EncodeReason2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logged Out Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoggedOutMessage ==
    << [ value |-> [ reason |-> LaidReason2[1].value ],
         sent  |-> LaidReason2[1].sent ] >>

(* Logged Out Message writes every byte where the model places it, and reads it from there *)
LayoutLoggedOutMessage ==
    \A at \in DOMAIN LaidLoggedOutMessage :
        LET laid == LaidLoggedOutMessage[at]
            read == DecodeLoggedOutMessage(laid.sent)
        IN  /\ EncodeLoggedOutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Message laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatMessage ==
    << [ value |-> [ correlationId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Heartbeat Message writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatMessage ==
    \A at \in DOMAIN LaidHeartbeatMessage :
        LET laid == LaidHeartbeatMessage[at]
            read == DecodeHeartbeatMessage(laid.sent)
        IN  /\ EncodeHeartbeatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Test Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTestRequestMessage ==
    << [ value |-> [ correlationId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Test Request Message writes every byte where the model places it, and reads it from there *)
LayoutTestRequestMessage ==
    \A at \in DOMAIN LaidTestRequestMessage :
        LET laid == LaidTestRequestMessage[at]
            read == DecodeTestRequestMessage(laid.sent)
        IN  /\ EncodeTestRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Resend Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidResendRequestMessage ==
    << [ value |-> [ fromSequenceNumber |-> Placed(1, 8),
                     toSequenceNumber   |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Resend Request Message writes every byte where the model places it, and reads it from there *)
LayoutResendRequestMessage ==
    \A at \in DOMAIN LaidResendRequestMessage :
        LET laid == LaidResendRequestMessage[at]
            read == DecodeResendRequestMessage(laid.sent)
        IN  /\ EncodeResendRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gap Fill Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGapFillMessage ==
    << [ value |-> [ newSequenceNumber |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Gap Fill Message writes every byte where the model places it, and reads it from there *)
LayoutGapFillMessage ==
    \A at \in DOMAIN LaidGapFillMessage :
        LET laid == LaidGapFillMessage[at]
            read == DecodeGapFillMessage(laid.sent)
        IN  /\ EncodeGapFillMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Details laid out: what each field holds, and the bytes the model sends it as *)
LaidDetails ==
    << [ value |-> [ detailsData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Details writes every byte where the model places it, and reads it from there *)
LayoutDetails ==
    \A at \in DOMAIN LaidDetails :
        LET laid == LaidDetails[at]
            read == DecodeDetails(laid.sent)
        IN  /\ EncodeDetails(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectMessage ==
    << [ value |-> [ refSequenceNumber |-> Placed(1, 8),
                     rejectReason      |-> Placed(9, 1),
                     details           |-> LaidDetails[1].value ],
         sent  |-> Placed(1, 9) \o LaidDetails[1].sent ] >>

(* Reject Message writes every byte where the model places it, and reads it from there *)
LayoutRejectMessage ==
    \A at \in DOMAIN LaidRejectMessage :
        LET laid == LaidRejectMessage[at]
            read == DecodeRejectMessage(laid.sent)
        IN  /\ EncodeRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantity ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuantity ==
    \A at \in DOMAIN LaidQuantity :
        LET laid == LaidQuantity[at]
            read == DecodeQuantity(laid.sent)
        IN  /\ EncodeQuantity(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Show Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidShowQty ==
    << [ value |-> [ mantissaOptional |-> Placed(1, 8),
                     exponent         |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Show Qty writes every byte where the model places it, and reads it from there *)
LayoutShowQty ==
    \A at \in DOMAIN LaidShowQty :
        LET laid == LaidShowQty[at]
            read == DecodeShowQty(laid.sent)
        IN  /\ EncodeShowQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderRequestMessage ==
    << [ value |-> [ clientOrderId         |-> Placed(1, 8),
                     correlationId         |-> Placed(9, 8),
                     instrumentId          |-> Placed(17, 8),
                     price                 |-> Placed(25, 8),
                     quantity              |-> LaidQuantity[1].value,
                     showQty               |-> LaidShowQty[1].value,
                     selfMatchPreventionId |-> Placed(51, 8),
                     side                  |-> Placed(59, 1),
                     timeInForce           |-> Placed(60, 1),
                     flagsOrderFlags       |-> Placed(61, 2),
                     selfTradingMode       |-> Placed(63, 1) ],
         sent  |-> Placed(1, 32) \o LaidQuantity[1].sent \o LaidShowQty[1].sent \o Placed(51, 13) ] >>

(* New Order Request Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderRequestMessage ==
    \A at \in DOMAIN LaidNewOrderRequestMessage :
        LET laid == LaidNewOrderRequestMessage[at]
            read == DecodeNewOrderRequestMessage(laid.sent)
        IN  /\ EncodeNewOrderRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantity2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuantity2 ==
    \A at \in DOMAIN LaidQuantity2 :
        LET laid == LaidQuantity2[at]
            read == DecodeQuantity2(laid.sent)
        IN  /\ EncodeQuantity2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Show Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidShowQty2 ==
    << [ value |-> [ mantissaOptional |-> Placed(1, 8),
                     exponent         |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Show Qty writes every byte where the model places it, and reads it from there *)
LayoutShowQty2 ==
    \A at \in DOMAIN LaidShowQty2 :
        LET laid == LaidShowQty2[at]
            read == DecodeShowQty2(laid.sent)
        IN  /\ EncodeShowQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Amend Order Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAmendOrderRequestMessage ==
    << [ value |-> [ clientOrderId          |-> Placed(1, 8),
                     correlationId          |-> Placed(9, 8),
                     instrumentId           |-> Placed(17, 8),
                     price                  |-> Placed(25, 8),
                     quantity               |-> LaidQuantity2[1].value,
                     showQty                |-> LaidShowQty2[1].value,
                     flagsReplaceOrderFlags |-> Placed(51, 2) ],
         sent  |-> Placed(1, 32) \o LaidQuantity2[1].sent \o LaidShowQty2[1].sent \o Placed(51, 2) ] >>

(* Amend Order Request Message writes every byte where the model places it, and reads it from there *)
LayoutAmendOrderRequestMessage ==
    \A at \in DOMAIN LaidAmendOrderRequestMessage :
        LET laid == LaidAmendOrderRequestMessage[at]
            read == DecodeAmendOrderRequestMessage(laid.sent)
        IN  /\ EncodeAmendOrderRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderRequestMessage ==
    << [ value |-> [ clientOrderId |-> Placed(1, 8),
                     correlationId |-> Placed(9, 8),
                     instrumentId  |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Cancel Order Request Message writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderRequestMessage ==
    \A at \in DOMAIN LaidCancelOrderRequestMessage :
        LET laid == LaidCancelOrderRequestMessage[at]
            read == DecodeCancelOrderRequestMessage(laid.sent)
        IN  /\ EncodeCancelOrderRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order By Id Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderByIdRequestMessage ==
    << [ value |-> [ orderId       |-> Placed(1, 8),
                     correlationId |-> Placed(9, 8),
                     instrumentId  |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Cancel Order By Id Request Message writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderByIdRequestMessage ==
    \A at \in DOMAIN LaidCancelOrderByIdRequestMessage :
        LET laid == LaidCancelOrderByIdRequestMessage[at]
            read == DecodeCancelOrderByIdRequestMessage(laid.sent)
        IN  /\ EncodeCancelOrderByIdRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Bid Qty writes every byte where the model places it, and reads it from there *)
LayoutBidQty ==
    \A at \in DOMAIN LaidBidQty :
        LET laid == LaidBidQty[at]
            read == DecodeBidQty(laid.sent)
        IN  /\ EncodeBidQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Ask Qty writes every byte where the model places it, and reads it from there *)
LayoutAskQty ==
    \A at \in DOMAIN LaidAskQty :
        LET laid == LaidAskQty[at]
            read == DecodeAskQty(laid.sent)
        IN  /\ EncodeAskQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestGroup ==
    << [ value |-> [ instrumentId     |-> Placed(1, 8),
                     bidPriceOptional |-> Placed(9, 8),
                     askPriceOptional |-> Placed(17, 8),
                     bidQty           |-> LaidBidQty[1].value,
                     askQty           |-> LaidAskQty[1].value,
                     bidFlags         |-> Placed(43, 2),
                     askFlags         |-> Placed(45, 2) ],
         sent  |-> Placed(1, 24) \o LaidBidQty[1].sent \o LaidAskQty[1].sent \o Placed(43, 4) ] >>

(* Quote Request Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestGroup ==
    \A at \in DOMAIN LaidQuoteRequestGroup :
        LET laid == LaidQuoteRequestGroup[at]
            read == DecodeQuoteRequestGroup(laid.sent)
        IN  /\ EncodeQuoteRequestGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     quoteRequestGroup |-> <<LaidQuoteRequestGroup[1].value, LaidQuoteRequestGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidQuoteRequestGroup[1].sent \o LaidQuoteRequestGroup[1].sent ] >>

(* Quote Request Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestGroups ==
    \A at \in DOMAIN LaidQuoteRequestGroups :
        LET laid == LaidQuoteRequestGroups[at]
            read == DecodeQuoteRequestGroups(laid.sent)
        IN  /\ EncodeQuoteRequestGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteRequestMessage ==
    << [ value |-> [ quoteId               |-> Placed(1, 8),
                     correlationId         |-> Placed(9, 8),
                     mmpGroupId            |-> Placed(17, 8),
                     selfMatchPreventionId |-> Placed(25, 8),
                     flagsMassQuoteFlags   |-> Placed(33, 1),
                     quoteRequestGroups    |-> LaidQuoteRequestGroups[1].value ],
         sent  |-> Placed(1, 33) \o LaidQuoteRequestGroups[1].sent ] >>

(* Mass Quote Request Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteRequestMessage ==
    \A at \in DOMAIN LaidMassQuoteRequestMessage :
        LET laid == LaidMassQuoteRequestMessage[at]
            read == DecodeMassQuoteRequestMessage(laid.sent)
        IN  /\ EncodeMassQuoteRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelRequestMessage ==
    << [ value |-> [ correlationId        |-> Placed(1, 8),
                     currencyPairId       |-> Placed(9, 8),
                     instrumentIdOptional |-> Placed(17, 8),
                     productType          |-> Placed(25, 1),
                     side                 |-> Placed(26, 1) ],
         sent  |-> Placed(1, 26) ] >>

(* Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelRequestMessage ==
    \A at \in DOMAIN LaidMassCancelRequestMessage :
        LET laid == LaidMassCancelRequestMessage[at]
            read == DecodeMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteCancelRequestMessage ==
    << [ value |-> [ correlationId |-> Placed(1, 8),
                     mmpGroupId    |-> Placed(9, 8),
                     side          |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Mass Quote Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteCancelRequestMessage ==
    \A at \in DOMAIN LaidMassQuoteCancelRequestMessage :
        LET laid == LaidMassQuoteCancelRequestMessage[at]
            read == DecodeMassQuoteCancelRequestMessage(laid.sent)
        IN  /\ EncodeMassQuoteCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Get Mass Quote Mmp Status Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGetMassQuoteMmpStatusRequestMessage ==
    << [ value |-> [ correlationId |-> Placed(1, 8),
                     mmpGroupId    |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Get Mass Quote Mmp Status Request Message writes every byte where the model places it, and reads it from there *)
LayoutGetMassQuoteMmpStatusRequestMessage ==
    \A at \in DOMAIN LaidGetMassQuoteMmpStatusRequestMessage :
        LET laid == LaidGetMassQuoteMmpStatusRequestMessage[at]
            read == DecodeGetMassQuoteMmpStatusRequestMessage(laid.sent)
        IN  /\ EncodeGetMassQuoteMmpStatusRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Get Orders Mmp Status Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGetOrdersMmpStatusRequestMessage ==
    << [ value |-> [ correlationId  |-> Placed(1, 8),
                     currencyPairId |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Get Orders Mmp Status Request Message writes every byte where the model places it, and reads it from there *)
LayoutGetOrdersMmpStatusRequestMessage ==
    \A at \in DOMAIN LaidGetOrdersMmpStatusRequestMessage :
        LET laid == LaidGetOrdersMmpStatusRequestMessage[at]
            read == DecodeGetOrdersMmpStatusRequestMessage(laid.sent)
        IN  /\ EncodeGetOrdersMmpStatusRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantity3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuantity3 ==
    \A at \in DOMAIN LaidQuantity3 :
        LET laid == LaidQuantity3[at]
            read == DecodeQuantity3(laid.sent)
        IN  /\ EncodeQuantity3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Filled laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalFilled ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Total Filled writes every byte where the model places it, and reads it from there *)
LayoutTotalFilled ==
    \A at \in DOMAIN LaidTotalFilled :
        LET laid == LaidTotalFilled[at]
            read == DecodeTotalFilled(laid.sent)
        IN  /\ EncodeTotalFilled(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Visible Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidVisibleQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Visible Qty writes every byte where the model places it, and reads it from there *)
LayoutVisibleQty ==
    \A at \in DOMAIN LaidVisibleQty :
        LET laid == LaidVisibleQty[at]
            read == DecodeVisibleQty(laid.sent)
        IN  /\ EncodeVisibleQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty ==
    \A at \in DOMAIN LaidFillQty :
        LET laid == LaidFillQty[at]
            read == DecodeFillQty(laid.sent)
        IN  /\ EncodeFillQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillPrice |-> Placed(9, 8),
                     fillQty   |-> LaidFillQty[1].value ],
         sent  |-> Placed(1, 16) \o LaidFillQty[1].sent ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup ==
    \A at \in DOMAIN LaidFillsGroup :
        LET laid == LaidFillsGroup[at]
            read == DecodeFillsGroup(laid.sent)
        IN  /\ EncodeFillsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup[1].value, LaidFillsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidFillsGroup[1].sent \o LaidFillsGroup[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups ==
    \A at \in DOMAIN LaidFillsGroups :
        LET laid == LaidFillsGroups[at]
            read == DecodeFillsGroups(laid.sent)
        IN  /\ EncodeFillsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty2 ==
    \A at \in DOMAIN LaidFillQty2 :
        LET laid == LaidFillQty2[at]
            read == DecodeFillQty2(laid.sent)
        IN  /\ EncodeFillQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillId    |-> Placed(9, 8),
                     fillPrice |-> Placed(17, 8),
                     fillQty   |-> LaidFillQty2[1].value,
                     legSide   |-> Placed(34, 1) ],
         sent  |-> Placed(1, 24) \o LaidFillQty2[1].sent \o Placed(34, 1) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup ==
    \A at \in DOMAIN LaidLegsGroup :
        LET laid == LaidLegsGroup[at]
            read == DecodeLegsGroup(laid.sent)
        IN  /\ EncodeLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup[1].value, LaidLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidLegsGroup[1].sent \o LaidLegsGroup[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups ==
    \A at \in DOMAIN LaidLegsGroups :
        LET laid == LaidLegsGroups[at]
            read == DecodeLegsGroups(laid.sent)
        IN  /\ EncodeLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderResponseMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     execId        |-> Placed(9, 8),
                     clientOrderId |-> Placed(17, 8),
                     correlationId |-> Placed(25, 8),
                     orderId       |-> Placed(33, 8),
                     instrumentId  |-> Placed(41, 8),
                     price         |-> Placed(49, 8),
                     quantity      |-> LaidQuantity3[1].value,
                     totalFilled   |-> LaidTotalFilled[1].value,
                     visibleQty    |-> LaidVisibleQty[1].value,
                     receiveTime   |-> Placed(84, 8),
                     side          |-> Placed(92, 1),
                     status        |-> Placed(93, 1),
                     cancelReason  |-> Placed(94, 1),
                     fillsGroups   |-> LaidFillsGroups[1].value,
                     legsGroups    |-> LaidLegsGroups[1].value ],
         sent  |-> Placed(1, 56) \o LaidQuantity3[1].sent \o LaidTotalFilled[1].sent \o LaidVisibleQty[1].sent \o Placed(84, 11) \o LaidFillsGroups[1].sent \o LaidLegsGroups[1].sent ] >>

(* New Order Response Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderResponseMessage ==
    \A at \in DOMAIN LaidNewOrderResponseMessage :
        LET laid == LaidNewOrderResponseMessage[at]
            read == DecodeNewOrderResponseMessage(laid.sent)
        IN  /\ EncodeNewOrderResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Details laid out: what each field holds, and the bytes the model sends it as *)
LaidDetails2 ==
    << [ value |-> [ detailsData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Details writes every byte where the model places it, and reads it from there *)
LayoutDetails2 ==
    \A at \in DOMAIN LaidDetails2 :
        LET laid == LaidDetails2[at]
            read == DecodeDetails2(laid.sent)
        IN  /\ EncodeDetails2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderRejectMessage ==
    << [ value |-> [ timestamp         |-> Placed(1, 8),
                     execId            |-> Placed(9, 8),
                     clientOrderId     |-> Placed(17, 8),
                     correlationId     |-> Placed(25, 8),
                     orderId           |-> Placed(33, 8),
                     instrumentId      |-> Placed(41, 8),
                     orderRejectReason |-> Placed(49, 1),
                     details           |-> LaidDetails2[1].value ],
         sent  |-> Placed(1, 49) \o LaidDetails2[1].sent ] >>

(* New Order Reject Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderRejectMessage ==
    \A at \in DOMAIN LaidNewOrderRejectMessage :
        LET laid == LaidNewOrderRejectMessage[at]
            read == DecodeNewOrderRejectMessage(laid.sent)
        IN  /\ EncodeNewOrderRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantity4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuantity4 ==
    \A at \in DOMAIN LaidQuantity4 :
        LET laid == LaidQuantity4[at]
            read == DecodeQuantity4(laid.sent)
        IN  /\ EncodeQuantity4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Filled laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalFilled2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Total Filled writes every byte where the model places it, and reads it from there *)
LayoutTotalFilled2 ==
    \A at \in DOMAIN LaidTotalFilled2 :
        LET laid == LaidTotalFilled2[at]
            read == DecodeTotalFilled2(laid.sent)
        IN  /\ EncodeTotalFilled2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Visible Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidVisibleQty2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Visible Qty writes every byte where the model places it, and reads it from there *)
LayoutVisibleQty2 ==
    \A at \in DOMAIN LaidVisibleQty2 :
        LET laid == LaidVisibleQty2[at]
            read == DecodeVisibleQty2(laid.sent)
        IN  /\ EncodeVisibleQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty3 ==
    \A at \in DOMAIN LaidFillQty3 :
        LET laid == LaidFillQty3[at]
            read == DecodeFillQty3(laid.sent)
        IN  /\ EncodeFillQty3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup2 ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillPrice |-> Placed(9, 8),
                     fillQty   |-> LaidFillQty3[1].value ],
         sent  |-> Placed(1, 16) \o LaidFillQty3[1].sent ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup2 ==
    \A at \in DOMAIN LaidFillsGroup2 :
        LET laid == LaidFillsGroup2[at]
            read == DecodeFillsGroup2(laid.sent)
        IN  /\ EncodeFillsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups2 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup2[1].value, LaidFillsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidFillsGroup2[1].sent \o LaidFillsGroup2[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups2 ==
    \A at \in DOMAIN LaidFillsGroups2 :
        LET laid == LaidFillsGroups2[at]
            read == DecodeFillsGroups2(laid.sent)
        IN  /\ EncodeFillsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty4 ==
    \A at \in DOMAIN LaidFillQty4 :
        LET laid == LaidFillQty4[at]
            read == DecodeFillQty4(laid.sent)
        IN  /\ EncodeFillQty4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup2 ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillId    |-> Placed(9, 8),
                     fillPrice |-> Placed(17, 8),
                     fillQty   |-> LaidFillQty4[1].value,
                     legSide   |-> Placed(34, 1) ],
         sent  |-> Placed(1, 24) \o LaidFillQty4[1].sent \o Placed(34, 1) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup2 ==
    \A at \in DOMAIN LaidLegsGroup2 :
        LET laid == LaidLegsGroup2[at]
            read == DecodeLegsGroup2(laid.sent)
        IN  /\ EncodeLegsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups2 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup2[1].value, LaidLegsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidLegsGroup2[1].sent \o LaidLegsGroup2[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups2 ==
    \A at \in DOMAIN LaidLegsGroups2 :
        LET laid == LaidLegsGroups2[at]
            read == DecodeLegsGroups2(laid.sent)
        IN  /\ EncodeLegsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Amend Order Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAmendOrderResponseMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     execId        |-> Placed(9, 8),
                     clientOrderId |-> Placed(17, 8),
                     correlationId |-> Placed(25, 8),
                     orderId       |-> Placed(33, 8),
                     instrumentId  |-> Placed(41, 8),
                     price         |-> Placed(49, 8),
                     quantity      |-> LaidQuantity4[1].value,
                     totalFilled   |-> LaidTotalFilled2[1].value,
                     visibleQty    |-> LaidVisibleQty2[1].value,
                     receiveTime   |-> Placed(84, 8),
                     status        |-> Placed(92, 1),
                     cancelReason  |-> Placed(93, 1),
                     fillsGroups   |-> LaidFillsGroups2[1].value,
                     legsGroups    |-> LaidLegsGroups2[1].value ],
         sent  |-> Placed(1, 56) \o LaidQuantity4[1].sent \o LaidTotalFilled2[1].sent \o LaidVisibleQty2[1].sent \o Placed(84, 10) \o LaidFillsGroups2[1].sent \o LaidLegsGroups2[1].sent ] >>

(* Amend Order Response Message writes every byte where the model places it, and reads it from there *)
LayoutAmendOrderResponseMessage ==
    \A at \in DOMAIN LaidAmendOrderResponseMessage :
        LET laid == LaidAmendOrderResponseMessage[at]
            read == DecodeAmendOrderResponseMessage(laid.sent)
        IN  /\ EncodeAmendOrderResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Details laid out: what each field holds, and the bytes the model sends it as *)
LaidDetails3 ==
    << [ value |-> [ detailsData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Details writes every byte where the model places it, and reads it from there *)
LayoutDetails3 ==
    \A at \in DOMAIN LaidDetails3 :
        LET laid == LaidDetails3[at]
            read == DecodeDetails3(laid.sent)
        IN  /\ EncodeDetails3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Amend Order Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAmendOrderRejectMessage ==
    << [ value |-> [ timestamp         |-> Placed(1, 8),
                     execId            |-> Placed(9, 8),
                     clientOrderId     |-> Placed(17, 8),
                     correlationId     |-> Placed(25, 8),
                     orderId           |-> Placed(33, 8),
                     instrumentId      |-> Placed(41, 8),
                     orderRejectReason |-> Placed(49, 1),
                     details           |-> LaidDetails3[1].value ],
         sent  |-> Placed(1, 49) \o LaidDetails3[1].sent ] >>

(* Amend Order Reject Message writes every byte where the model places it, and reads it from there *)
LayoutAmendOrderRejectMessage ==
    \A at \in DOMAIN LaidAmendOrderRejectMessage :
        LET laid == LaidAmendOrderRejectMessage[at]
            read == DecodeAmendOrderRejectMessage(laid.sent)
        IN  /\ EncodeAmendOrderRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderResponseMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     execId        |-> Placed(9, 8),
                     clientOrderId |-> Placed(17, 8),
                     correlationId |-> Placed(25, 8),
                     orderId       |-> Placed(33, 8),
                     instrumentId  |-> Placed(41, 8),
                     receiveTime   |-> Placed(49, 8) ],
         sent  |-> Placed(1, 56) ] >>

(* Cancel Order Response Message writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderResponseMessage ==
    \A at \in DOMAIN LaidCancelOrderResponseMessage :
        LET laid == LaidCancelOrderResponseMessage[at]
            read == DecodeCancelOrderResponseMessage(laid.sent)
        IN  /\ EncodeCancelOrderResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Details laid out: what each field holds, and the bytes the model sends it as *)
LaidDetails4 ==
    << [ value |-> [ detailsData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Details writes every byte where the model places it, and reads it from there *)
LayoutDetails4 ==
    \A at \in DOMAIN LaidDetails4 :
        LET laid == LaidDetails4[at]
            read == DecodeDetails4(laid.sent)
        IN  /\ EncodeDetails4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Order Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelOrderRejectMessage ==
    << [ value |-> [ timestamp               |-> Placed(1, 8),
                     execId                  |-> Placed(9, 8),
                     clientOrderId           |-> Placed(17, 8),
                     correlationId           |-> Placed(25, 8),
                     orderIdOptional         |-> Placed(33, 8),
                     instrumentId            |-> Placed(41, 8),
                     cancelOrderRejectReason |-> Placed(49, 1),
                     details                 |-> LaidDetails4[1].value ],
         sent  |-> Placed(1, 49) \o LaidDetails4[1].sent ] >>

(* Cancel Order Reject Message writes every byte where the model places it, and reads it from there *)
LayoutCancelOrderRejectMessage ==
    \A at \in DOMAIN LaidCancelOrderRejectMessage :
        LET laid == LaidCancelOrderRejectMessage[at]
            read == DecodeCancelOrderRejectMessage(laid.sent)
        IN  /\ EncodeCancelOrderRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQty2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Bid Qty writes every byte where the model places it, and reads it from there *)
LayoutBidQty2 ==
    \A at \in DOMAIN LaidBidQty2 :
        LET laid == LaidBidQty2[at]
            read == DecodeBidQty2(laid.sent)
        IN  /\ EncodeBidQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQty2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Ask Qty writes every byte where the model places it, and reads it from there *)
LayoutAskQty2 ==
    \A at \in DOMAIN LaidAskQty2 :
        LET laid == LaidAskQty2[at]
            read == DecodeAskQty2(laid.sent)
        IN  /\ EncodeAskQty2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Filled Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidBidFilledQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Bid Filled Qty writes every byte where the model places it, and reads it from there *)
LayoutBidFilledQty ==
    \A at \in DOMAIN LaidBidFilledQty :
        LET laid == LaidBidFilledQty[at]
            read == DecodeBidFilledQty(laid.sent)
        IN  /\ EncodeBidFilledQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Filled Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidAskFilledQty ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Ask Filled Qty writes every byte where the model places it, and reads it from there *)
LayoutAskFilledQty ==
    \A at \in DOMAIN LaidAskFilledQty :
        LET laid == LaidAskFilledQty[at]
            read == DecodeAskFilledQty(laid.sent)
        IN  /\ EncodeAskFilledQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Response Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteResponseGroup ==
    << [ value |-> [ instrumentId    |-> Placed(1, 8),
                     bidOrderId      |-> Placed(9, 8),
                     askOrderId      |-> Placed(17, 8),
                     bidPrice        |-> Placed(25, 8),
                     askPrice        |-> Placed(33, 8),
                     bidQty          |-> LaidBidQty2[1].value,
                     askQty          |-> LaidAskQty2[1].value,
                     bidFilledQty    |-> LaidBidFilledQty[1].value,
                     askFilledQty    |-> LaidAskFilledQty[1].value,
                     bidStatus       |-> Placed(77, 1),
                     askStatus       |-> Placed(78, 1),
                     bidRejectReason |-> Placed(79, 1),
                     askRejectReason |-> Placed(80, 1) ],
         sent  |-> Placed(1, 40) \o LaidBidQty2[1].sent \o LaidAskQty2[1].sent \o LaidBidFilledQty[1].sent \o LaidAskFilledQty[1].sent \o Placed(77, 4) ] >>

(* Quote Response Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteResponseGroup ==
    \A at \in DOMAIN LaidQuoteResponseGroup :
        LET laid == LaidQuoteResponseGroup[at]
            read == DecodeQuoteResponseGroup(laid.sent)
        IN  /\ EncodeQuoteResponseGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Response Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteResponseGroups ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     quoteResponseGroup |-> <<LaidQuoteResponseGroup[1].value, LaidQuoteResponseGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidQuoteResponseGroup[1].sent \o LaidQuoteResponseGroup[1].sent ] >>

(* Quote Response Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteResponseGroups ==
    \A at \in DOMAIN LaidQuoteResponseGroups :
        LET laid == LaidQuoteResponseGroups[at]
            read == DecodeQuoteResponseGroups(laid.sent)
        IN  /\ EncodeQuoteResponseGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty5 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty5 ==
    \A at \in DOMAIN LaidFillQty5 :
        LET laid == LaidFillQty5[at]
            read == DecodeFillQty5(laid.sent)
        IN  /\ EncodeFillQty5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBidFillsGroup ==
    << [ value |-> [ matchId      |-> Placed(1, 8),
                     instrumentId |-> Placed(9, 8),
                     fillPrice    |-> Placed(17, 8),
                     fillQty      |-> LaidFillQty5[1].value ],
         sent  |-> Placed(1, 24) \o LaidFillQty5[1].sent ] >>

(* Bid Fills Group writes every byte where the model places it, and reads it from there *)
LayoutBidFillsGroup ==
    \A at \in DOMAIN LaidBidFillsGroup :
        LET laid == LaidBidFillsGroup[at]
            read == DecodeBidFillsGroup(laid.sent)
        IN  /\ EncodeBidFillsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBidFillsGroups ==
    << [ value |-> [ blockLength   |-> Placed(1, 2),
                     bidFillsGroup |-> <<LaidBidFillsGroup[1].value, LaidBidFillsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidBidFillsGroup[1].sent \o LaidBidFillsGroup[1].sent ] >>

(* Bid Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutBidFillsGroups ==
    \A at \in DOMAIN LaidBidFillsGroups :
        LET laid == LaidBidFillsGroups[at]
            read == DecodeBidFillsGroups(laid.sent)
        IN  /\ EncodeBidFillsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty6 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty6 ==
    \A at \in DOMAIN LaidFillQty6 :
        LET laid == LaidFillQty6[at]
            read == DecodeFillQty6(laid.sent)
        IN  /\ EncodeFillQty6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidAskFillsGroup ==
    << [ value |-> [ matchId      |-> Placed(1, 8),
                     instrumentId |-> Placed(9, 8),
                     fillPrice    |-> Placed(17, 8),
                     fillQty      |-> LaidFillQty6[1].value ],
         sent  |-> Placed(1, 24) \o LaidFillQty6[1].sent ] >>

(* Ask Fills Group writes every byte where the model places it, and reads it from there *)
LayoutAskFillsGroup ==
    \A at \in DOMAIN LaidAskFillsGroup :
        LET laid == LaidAskFillsGroup[at]
            read == DecodeAskFillsGroup(laid.sent)
        IN  /\ EncodeAskFillsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidAskFillsGroups ==
    << [ value |-> [ blockLength   |-> Placed(1, 2),
                     askFillsGroup |-> <<LaidAskFillsGroup[1].value, LaidAskFillsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidAskFillsGroup[1].sent \o LaidAskFillsGroup[1].sent ] >>

(* Ask Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutAskFillsGroups ==
    \A at \in DOMAIN LaidAskFillsGroups :
        LET laid == LaidAskFillsGroups[at]
            read == DecodeAskFillsGroups(laid.sent)
        IN  /\ EncodeAskFillsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty7 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty7 ==
    \A at \in DOMAIN LaidFillQty7 :
        LET laid == LaidFillQty7[at]
            read == DecodeFillQty7(laid.sent)
        IN  /\ EncodeFillQty7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup3 ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillId    |-> Placed(9, 8),
                     fillPrice |-> Placed(17, 8),
                     fillQty   |-> LaidFillQty7[1].value,
                     legSide   |-> Placed(34, 1) ],
         sent  |-> Placed(1, 24) \o LaidFillQty7[1].sent \o Placed(34, 1) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup3 ==
    \A at \in DOMAIN LaidLegsGroup3 :
        LET laid == LaidLegsGroup3[at]
            read == DecodeLegsGroup3(laid.sent)
        IN  /\ EncodeLegsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups3 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup3[1].value, LaidLegsGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidLegsGroup3[1].sent \o LaidLegsGroup3[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups3 ==
    \A at \in DOMAIN LaidLegsGroups3 :
        LET laid == LaidLegsGroups3[at]
            read == DecodeLegsGroups3(laid.sent)
        IN  /\ EncodeLegsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteResponseMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 8),
                     execId              |-> Placed(9, 8),
                     quoteId             |-> Placed(17, 8),
                     correlationId       |-> Placed(25, 8),
                     mmpGroupId          |-> Placed(33, 8),
                     receiveTime         |-> Placed(41, 8),
                     quoteResponseGroups |-> LaidQuoteResponseGroups[1].value,
                     bidFillsGroups      |-> LaidBidFillsGroups[1].value,
                     askFillsGroups      |-> LaidAskFillsGroups[1].value,
                     legsGroups          |-> LaidLegsGroups3[1].value ],
         sent  |-> Placed(1, 48) \o LaidQuoteResponseGroups[1].sent \o LaidBidFillsGroups[1].sent \o LaidAskFillsGroups[1].sent \o LaidLegsGroups3[1].sent ] >>

(* Mass Quote Response Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteResponseMessage ==
    \A at \in DOMAIN LaidMassQuoteResponseMessage :
        LET laid == LaidMassQuoteResponseMessage[at]
            read == DecodeMassQuoteResponseMessage(laid.sent)
        IN  /\ EncodeMassQuoteResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Details laid out: what each field holds, and the bytes the model sends it as *)
LaidDetails5 ==
    << [ value |-> [ detailsData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Details writes every byte where the model places it, and reads it from there *)
LayoutDetails5 ==
    \A at \in DOMAIN LaidDetails5 :
        LET laid == LaidDetails5[at]
            read == DecodeDetails5(laid.sent)
        IN  /\ EncodeDetails5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteRejectMessage ==
    << [ value |-> [ timestamp             |-> Placed(1, 8),
                     execId                |-> Placed(9, 8),
                     quoteId               |-> Placed(17, 8),
                     correlationId         |-> Placed(25, 8),
                     mmpGroupId            |-> Placed(33, 8),
                     massQuoteRejectReason |-> Placed(41, 1),
                     details               |-> LaidDetails5[1].value ],
         sent  |-> Placed(1, 41) \o LaidDetails5[1].sent ] >>

(* Mass Quote Reject Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteRejectMessage ==
    \A at \in DOMAIN LaidMassQuoteRejectMessage :
        LET laid == LaidMassQuoteRejectMessage[at]
            read == DecodeMassQuoteRejectMessage(laid.sent)
        IN  /\ EncodeMassQuoteRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelResponseMessage ==
    << [ value |-> [ timestamp       |-> Placed(1, 8),
                     execId          |-> Placed(9, 8),
                     correlationId   |-> Placed(17, 8),
                     receiveTime     |-> Placed(25, 8),
                     totalOrderCount |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Mass Cancel Response Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelResponseMessage ==
    \A at \in DOMAIN LaidMassCancelResponseMessage :
        LET laid == LaidMassCancelResponseMessage[at]
            read == DecodeMassCancelResponseMessage(laid.sent)
        IN  /\ EncodeMassCancelResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Details laid out: what each field holds, and the bytes the model sends it as *)
LaidDetails6 ==
    << [ value |-> [ detailsData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Details writes every byte where the model places it, and reads it from there *)
LayoutDetails6 ==
    \A at \in DOMAIN LaidDetails6 :
        LET laid == LaidDetails6[at]
            read == DecodeDetails6(laid.sent)
        IN  /\ EncodeDetails6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelRejectMessage ==
    << [ value |-> [ timestamp              |-> Placed(1, 8),
                     execId                 |-> Placed(9, 8),
                     correlationId          |-> Placed(17, 8),
                     massCancelRejectReason |-> Placed(25, 1),
                     details                |-> LaidDetails6[1].value ],
         sent  |-> Placed(1, 25) \o LaidDetails6[1].sent ] >>

(* Mass Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelRejectMessage ==
    \A at \in DOMAIN LaidMassCancelRejectMessage :
        LET laid == LaidMassCancelRejectMessage[at]
            read == DecodeMassCancelRejectMessage(laid.sent)
        IN  /\ EncodeMassCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Get Mass Quote Mmp Status Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGetMassQuoteMmpStatusResponseMessage ==
    << [ value |-> [ timestamp       |-> Placed(1, 8),
                     correlationId   |-> Placed(9, 8),
                     mmpGroupId      |-> Placed(17, 8),
                     frozenUntilTime |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Get Mass Quote Mmp Status Response Message writes every byte where the model places it, and reads it from there *)
LayoutGetMassQuoteMmpStatusResponseMessage ==
    \A at \in DOMAIN LaidGetMassQuoteMmpStatusResponseMessage :
        LET laid == LaidGetMassQuoteMmpStatusResponseMessage[at]
            read == DecodeGetMassQuoteMmpStatusResponseMessage(laid.sent)
        IN  /\ EncodeGetMassQuoteMmpStatusResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Get Mass Quote Mmp Status Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGetMassQuoteMmpStatusRejectMessage ==
    << [ value |-> [ timestamp             |-> Placed(1, 8),
                     correlationId         |-> Placed(9, 8),
                     mmpStatusRejectReason |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Get Mass Quote Mmp Status Reject Message writes every byte where the model places it, and reads it from there *)
LayoutGetMassQuoteMmpStatusRejectMessage ==
    \A at \in DOMAIN LaidGetMassQuoteMmpStatusRejectMessage :
        LET laid == LaidGetMassQuoteMmpStatusRejectMessage[at]
            read == DecodeGetMassQuoteMmpStatusRejectMessage(laid.sent)
        IN  /\ EncodeGetMassQuoteMmpStatusRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Get Orders Mmp Status Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGetOrdersMmpStatusResponseMessage ==
    << [ value |-> [ timestamp       |-> Placed(1, 8),
                     correlationId   |-> Placed(9, 8),
                     currencyPairId  |-> Placed(17, 8),
                     frozenUntilTime |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Get Orders Mmp Status Response Message writes every byte where the model places it, and reads it from there *)
LayoutGetOrdersMmpStatusResponseMessage ==
    \A at \in DOMAIN LaidGetOrdersMmpStatusResponseMessage :
        LET laid == LaidGetOrdersMmpStatusResponseMessage[at]
            read == DecodeGetOrdersMmpStatusResponseMessage(laid.sent)
        IN  /\ EncodeGetOrdersMmpStatusResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Get Orders Mmp Status Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGetOrdersMmpStatusRejectMessage ==
    << [ value |-> [ timestamp             |-> Placed(1, 8),
                     correlationId         |-> Placed(9, 8),
                     mmpStatusRejectReason |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Get Orders Mmp Status Reject Message writes every byte where the model places it, and reads it from there *)
LayoutGetOrdersMmpStatusRejectMessage ==
    \A at \in DOMAIN LaidGetOrdersMmpStatusRejectMessage :
        LET laid == LaidGetOrdersMmpStatusRejectMessage[at]
            read == DecodeGetOrdersMmpStatusRejectMessage(laid.sent)
        IN  /\ EncodeGetOrdersMmpStatusRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty8 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty8 ==
    \A at \in DOMAIN LaidFillQty8 :
        LET laid == LaidFillQty8[at]
            read == DecodeFillQty8(laid.sent)
        IN  /\ EncodeFillQty8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Filled laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalFilled3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Total Filled writes every byte where the model places it, and reads it from there *)
LayoutTotalFilled3 ==
    \A at \in DOMAIN LaidTotalFilled3 :
        LET laid == LaidTotalFilled3[at]
            read == DecodeTotalFilled3(laid.sent)
        IN  /\ EncodeTotalFilled3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Filled Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderFilledFillsGroup ==
    << [ value |-> [ clientOrderId  |-> Placed(1, 8),
                     orderId        |-> Placed(9, 8),
                     instrumentId   |-> Placed(17, 8),
                     matchId        |-> Placed(25, 8),
                     price          |-> Placed(33, 8),
                     fillQty        |-> LaidFillQty8[1].value,
                     totalFilled    |-> LaidTotalFilled3[1].value,
                     side           |-> Placed(59, 1),
                     flagsFillFlags |-> Placed(60, 1) ],
         sent  |-> Placed(1, 40) \o LaidFillQty8[1].sent \o LaidTotalFilled3[1].sent \o Placed(59, 2) ] >>

(* Order Filled Fills Group writes every byte where the model places it, and reads it from there *)
LayoutOrderFilledFillsGroup ==
    \A at \in DOMAIN LaidOrderFilledFillsGroup :
        LET laid == LaidOrderFilledFillsGroup[at]
            read == DecodeOrderFilledFillsGroup(laid.sent)
        IN  /\ EncodeOrderFilledFillsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Filled Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderFilledFillsGroups ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     orderFilledFillsGroup |-> <<LaidOrderFilledFillsGroup[1].value, LaidOrderFilledFillsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidOrderFilledFillsGroup[1].sent \o LaidOrderFilledFillsGroup[1].sent ] >>

(* Order Filled Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutOrderFilledFillsGroups ==
    \A at \in DOMAIN LaidOrderFilledFillsGroups :
        LET laid == LaidOrderFilledFillsGroups[at]
            read == DecodeOrderFilledFillsGroups(laid.sent)
        IN  /\ EncodeOrderFilledFillsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty9 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty9 ==
    \A at \in DOMAIN LaidFillQty9 :
        LET laid == LaidFillQty9[at]
            read == DecodeFillQty9(laid.sent)
        IN  /\ EncodeFillQty9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Filled Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderFilledLegsGroup ==
    << [ value |-> [ matchId |-> Placed(1, 8),
                     fillId  |-> Placed(9, 8),
                     price   |-> Placed(17, 8),
                     fillQty |-> LaidFillQty9[1].value,
                     legSide |-> Placed(34, 1) ],
         sent  |-> Placed(1, 24) \o LaidFillQty9[1].sent \o Placed(34, 1) ] >>

(* Order Filled Legs Group writes every byte where the model places it, and reads it from there *)
LayoutOrderFilledLegsGroup ==
    \A at \in DOMAIN LaidOrderFilledLegsGroup :
        LET laid == LaidOrderFilledLegsGroup[at]
            read == DecodeOrderFilledLegsGroup(laid.sent)
        IN  /\ EncodeOrderFilledLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Filled Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderFilledLegsGroups ==
    << [ value |-> [ blockLength          |-> Placed(1, 2),
                     orderFilledLegsGroup |-> <<LaidOrderFilledLegsGroup[1].value, LaidOrderFilledLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidOrderFilledLegsGroup[1].sent \o LaidOrderFilledLegsGroup[1].sent ] >>

(* Order Filled Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutOrderFilledLegsGroups ==
    \A at \in DOMAIN LaidOrderFilledLegsGroups :
        LET laid == LaidOrderFilledLegsGroups[at]
            read == DecodeOrderFilledLegsGroups(laid.sent)
        IN  /\ EncodeOrderFilledLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Filled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderFilledMessage ==
    << [ value |-> [ timestamp              |-> Placed(1, 8),
                     execId                 |-> Placed(9, 8),
                     orderFilledFillsGroups |-> LaidOrderFilledFillsGroups[1].value,
                     orderFilledLegsGroups  |-> LaidOrderFilledLegsGroups[1].value ],
         sent  |-> Placed(1, 16) \o LaidOrderFilledFillsGroups[1].sent \o LaidOrderFilledLegsGroups[1].sent ] >>

(* Order Filled Message writes every byte where the model places it, and reads it from there *)
LayoutOrderFilledMessage ==
    \A at \in DOMAIN LaidOrderFilledMessage :
        LET laid == LaidOrderFilledMessage[at]
            read == DecodeOrderFilledMessage(laid.sent)
        IN  /\ EncodeOrderFilledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Filled laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalFilled4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Total Filled writes every byte where the model places it, and reads it from there *)
LayoutTotalFilled4 ==
    \A at \in DOMAIN LaidTotalFilled4 :
        LET laid == LaidTotalFilled4[at]
            read == DecodeTotalFilled4(laid.sent)
        IN  /\ EncodeTotalFilled4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Canceled Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersCanceledGroup ==
    << [ value |-> [ clientOrderId    |-> Placed(1, 8),
                     orderId          |-> Placed(9, 8),
                     instrumentId     |-> Placed(17, 8),
                     totalFilled      |-> LaidTotalFilled4[1].value,
                     cancelReason     |-> Placed(34, 1),
                     flagsCancelFlags |-> Placed(35, 1) ],
         sent  |-> Placed(1, 24) \o LaidTotalFilled4[1].sent \o Placed(34, 2) ] >>

(* Orders Canceled Group writes every byte where the model places it, and reads it from there *)
LayoutOrdersCanceledGroup ==
    \A at \in DOMAIN LaidOrdersCanceledGroup :
        LET laid == LaidOrdersCanceledGroup[at]
            read == DecodeOrdersCanceledGroup(laid.sent)
        IN  /\ EncodeOrdersCanceledGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Canceled Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersCanceledGroups ==
    << [ value |-> [ blockLength         |-> Placed(1, 2),
                     ordersCanceledGroup |-> <<LaidOrdersCanceledGroup[1].value, LaidOrdersCanceledGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidOrdersCanceledGroup[1].sent \o LaidOrdersCanceledGroup[1].sent ] >>

(* Orders Canceled Groups writes every byte where the model places it, and reads it from there *)
LayoutOrdersCanceledGroups ==
    \A at \in DOMAIN LaidOrdersCanceledGroups :
        LET laid == LaidOrdersCanceledGroups[at]
            read == DecodeOrdersCanceledGroups(laid.sent)
        IN  /\ EncodeOrdersCanceledGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Canceled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersCanceledMessage ==
    << [ value |-> [ timestamp                |-> Placed(1, 8),
                     execId                   |-> Placed(9, 8),
                     flagsMultiPartEventFlags |-> Placed(17, 1),
                     ordersCanceledGroups     |-> LaidOrdersCanceledGroups[1].value ],
         sent  |-> Placed(1, 17) \o LaidOrdersCanceledGroups[1].sent ] >>

(* Orders Canceled Message writes every byte where the model places it, and reads it from there *)
LayoutOrdersCanceledMessage ==
    \A at \in DOMAIN LaidOrdersCanceledMessage :
        LET laid == LaidOrdersCanceledMessage[at]
            read == DecodeOrdersCanceledMessage(laid.sent)
        IN  /\ EncodeOrdersCanceledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantity5 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuantity5 ==
    \A at \in DOMAIN LaidQuantity5 :
        LET laid == LaidQuantity5[at]
            read == DecodeQuantity5(laid.sent)
        IN  /\ EncodeQuantity5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Filled laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalFilled5 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Total Filled writes every byte where the model places it, and reads it from there *)
LayoutTotalFilled5 ==
    \A at \in DOMAIN LaidTotalFilled5 :
        LET laid == LaidTotalFilled5[at]
            read == DecodeTotalFilled5(laid.sent)
        IN  /\ EncodeTotalFilled5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Visible Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidVisibleQty3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Visible Qty writes every byte where the model places it, and reads it from there *)
LayoutVisibleQty3 ==
    \A at \in DOMAIN LaidVisibleQty3 :
        LET laid == LaidVisibleQty3[at]
            read == DecodeVisibleQty3(laid.sent)
        IN  /\ EncodeVisibleQty3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty10 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty10 ==
    \A at \in DOMAIN LaidFillQty10 :
        LET laid == LaidFillQty10[at]
            read == DecodeFillQty10(laid.sent)
        IN  /\ EncodeFillQty10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroup3 ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillPrice |-> Placed(9, 8),
                     fillQty   |-> LaidFillQty10[1].value ],
         sent  |-> Placed(1, 16) \o LaidFillQty10[1].sent ] >>

(* Fills Group writes every byte where the model places it, and reads it from there *)
LayoutFillsGroup3 ==
    \A at \in DOMAIN LaidFillsGroup3 :
        LET laid == LaidFillsGroup3[at]
            read == DecodeFillsGroup3(laid.sent)
        IN  /\ EncodeFillsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGroups3 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     fillsGroup  |-> <<LaidFillsGroup3[1].value, LaidFillsGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidFillsGroup3[1].sent \o LaidFillsGroup3[1].sent ] >>

(* Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutFillsGroups3 ==
    \A at \in DOMAIN LaidFillsGroups3 :
        LET laid == LaidFillsGroups3[at]
            read == DecodeFillsGroups3(laid.sent)
        IN  /\ EncodeFillsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty11 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty11 ==
    \A at \in DOMAIN LaidFillQty11 :
        LET laid == LaidFillQty11[at]
            read == DecodeFillQty11(laid.sent)
        IN  /\ EncodeFillQty11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup4 ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillId    |-> Placed(9, 8),
                     fillPrice |-> Placed(17, 8),
                     fillQty   |-> LaidFillQty11[1].value,
                     legSide   |-> Placed(34, 1) ],
         sent  |-> Placed(1, 24) \o LaidFillQty11[1].sent \o Placed(34, 1) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup4 ==
    \A at \in DOMAIN LaidLegsGroup4 :
        LET laid == LaidLegsGroup4[at]
            read == DecodeLegsGroup4(laid.sent)
        IN  /\ EncodeLegsGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups4 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup4[1].value, LaidLegsGroup4[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidLegsGroup4[1].sent \o LaidLegsGroup4[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups4 ==
    \A at \in DOMAIN LaidLegsGroups4 :
        LET laid == LaidLegsGroups4[at]
            read == DecodeLegsGroups4(laid.sent)
        IN  /\ EncodeLegsGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Placed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderPlacedMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     execId        |-> Placed(9, 8),
                     clientOrderId |-> Placed(17, 8),
                     orderId       |-> Placed(25, 8),
                     instrumentId  |-> Placed(33, 8),
                     price         |-> Placed(41, 8),
                     quantity      |-> LaidQuantity5[1].value,
                     totalFilled   |-> LaidTotalFilled5[1].value,
                     visibleQty    |-> LaidVisibleQty3[1].value,
                     status        |-> Placed(76, 1),
                     cancelReason  |-> Placed(77, 1),
                     padding3      |-> Placed(78, 3),
                     correlationId |-> Placed(81, 8),
                     fillsGroups   |-> LaidFillsGroups3[1].value,
                     legsGroups    |-> LaidLegsGroups4[1].value ],
         sent  |-> Placed(1, 48) \o LaidQuantity5[1].sent \o LaidTotalFilled5[1].sent \o LaidVisibleQty3[1].sent \o Placed(76, 13) \o LaidFillsGroups3[1].sent \o LaidLegsGroups4[1].sent ] >>

(* Order Placed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderPlacedMessage ==
    \A at \in DOMAIN LaidOrderPlacedMessage :
        LET laid == LaidOrderPlacedMessage[at]
            read == DecodeOrderPlacedMessage(laid.sent)
        IN  /\ EncodeOrderPlacedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantity6 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Quantity writes every byte where the model places it, and reads it from there *)
LayoutQuantity6 ==
    \A at \in DOMAIN LaidQuantity6 :
        LET laid == LaidQuantity6[at]
            read == DecodeQuantity6(laid.sent)
        IN  /\ EncodeQuantity6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Filled laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalFilled6 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Total Filled writes every byte where the model places it, and reads it from there *)
LayoutTotalFilled6 ==
    \A at \in DOMAIN LaidTotalFilled6 :
        LET laid == LaidTotalFilled6[at]
            read == DecodeTotalFilled6(laid.sent)
        IN  /\ EncodeTotalFilled6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Visible Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidVisibleQty4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Visible Qty writes every byte where the model places it, and reads it from there *)
LayoutVisibleQty4 ==
    \A at \in DOMAIN LaidVisibleQty4 :
        LET laid == LaidVisibleQty4[at]
            read == DecodeVisibleQty4(laid.sent)
        IN  /\ EncodeVisibleQty4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Placed Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersPlacedGroup ==
    << [ value |-> [ clientOrderId |-> Placed(1, 8),
                     orderId       |-> Placed(9, 8),
                     instrumentId  |-> Placed(17, 8),
                     price         |-> Placed(25, 8),
                     quantity      |-> LaidQuantity6[1].value,
                     totalFilled   |-> LaidTotalFilled6[1].value,
                     visibleQty    |-> LaidVisibleQty4[1].value,
                     side          |-> Placed(60, 1),
                     status        |-> Placed(61, 1),
                     cancelReason  |-> Placed(62, 1) ],
         sent  |-> Placed(1, 32) \o LaidQuantity6[1].sent \o LaidTotalFilled6[1].sent \o LaidVisibleQty4[1].sent \o Placed(60, 3) ] >>

(* Orders Placed Group writes every byte where the model places it, and reads it from there *)
LayoutOrdersPlacedGroup ==
    \A at \in DOMAIN LaidOrdersPlacedGroup :
        LET laid == LaidOrdersPlacedGroup[at]
            read == DecodeOrdersPlacedGroup(laid.sent)
        IN  /\ EncodeOrdersPlacedGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Placed Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersPlacedGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     ordersPlacedGroup |-> <<LaidOrdersPlacedGroup[1].value, LaidOrdersPlacedGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidOrdersPlacedGroup[1].sent \o LaidOrdersPlacedGroup[1].sent ] >>

(* Orders Placed Groups writes every byte where the model places it, and reads it from there *)
LayoutOrdersPlacedGroups ==
    \A at \in DOMAIN LaidOrdersPlacedGroups :
        LET laid == LaidOrdersPlacedGroups[at]
            read == DecodeOrdersPlacedGroups(laid.sent)
        IN  /\ EncodeOrdersPlacedGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty12 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty12 ==
    \A at \in DOMAIN LaidFillQty12 :
        LET laid == LaidFillQty12[at]
            read == DecodeFillQty12(laid.sent)
        IN  /\ EncodeFillQty12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Placed Fills Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersPlacedFillsGroup ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     orderId   |-> Placed(9, 8),
                     fillPrice |-> Placed(17, 8),
                     fillQty   |-> LaidFillQty12[1].value ],
         sent  |-> Placed(1, 24) \o LaidFillQty12[1].sent ] >>

(* Orders Placed Fills Group writes every byte where the model places it, and reads it from there *)
LayoutOrdersPlacedFillsGroup ==
    \A at \in DOMAIN LaidOrdersPlacedFillsGroup :
        LET laid == LaidOrdersPlacedFillsGroup[at]
            read == DecodeOrdersPlacedFillsGroup(laid.sent)
        IN  /\ EncodeOrdersPlacedFillsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Placed Fills Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersPlacedFillsGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     ordersPlacedFillsGroup |-> <<LaidOrdersPlacedFillsGroup[1].value, LaidOrdersPlacedFillsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidOrdersPlacedFillsGroup[1].sent \o LaidOrdersPlacedFillsGroup[1].sent ] >>

(* Orders Placed Fills Groups writes every byte where the model places it, and reads it from there *)
LayoutOrdersPlacedFillsGroups ==
    \A at \in DOMAIN LaidOrdersPlacedFillsGroups :
        LET laid == LaidOrdersPlacedFillsGroups[at]
            read == DecodeOrdersPlacedFillsGroups(laid.sent)
        IN  /\ EncodeOrdersPlacedFillsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidFillQty13 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fill Qty writes every byte where the model places it, and reads it from there *)
LayoutFillQty13 ==
    \A at \in DOMAIN LaidFillQty13 :
        LET laid == LaidFillQty13[at]
            read == DecodeFillQty13(laid.sent)
        IN  /\ EncodeFillQty13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup5 ==
    << [ value |-> [ matchId   |-> Placed(1, 8),
                     fillId    |-> Placed(9, 8),
                     fillPrice |-> Placed(17, 8),
                     fillQty   |-> LaidFillQty13[1].value,
                     legSide   |-> Placed(34, 1) ],
         sent  |-> Placed(1, 24) \o LaidFillQty13[1].sent \o Placed(34, 1) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup5 ==
    \A at \in DOMAIN LaidLegsGroup5 :
        LET laid == LaidLegsGroup5[at]
            read == DecodeLegsGroup5(laid.sent)
        IN  /\ EncodeLegsGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups5 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup5[1].value, LaidLegsGroup5[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidLegsGroup5[1].sent \o LaidLegsGroup5[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups5 ==
    \A at \in DOMAIN LaidLegsGroups5 :
        LET laid == LaidLegsGroups5[at]
            read == DecodeLegsGroups5(laid.sent)
        IN  /\ EncodeLegsGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Orders Placed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteOrdersPlacedMessage ==
    << [ value |-> [ timestamp               |-> Placed(1, 8),
                     execId                  |-> Placed(9, 8),
                     mmpGroupId              |-> Placed(17, 8),
                     ordersPlacedGroups      |-> LaidOrdersPlacedGroups[1].value,
                     ordersPlacedFillsGroups |-> LaidOrdersPlacedFillsGroups[1].value,
                     legsGroups              |-> LaidLegsGroups5[1].value ],
         sent  |-> Placed(1, 24) \o LaidOrdersPlacedGroups[1].sent \o LaidOrdersPlacedFillsGroups[1].sent \o LaidLegsGroups5[1].sent ] >>

(* Mass Quote Orders Placed Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteOrdersPlacedMessage ==
    \A at \in DOMAIN LaidMassQuoteOrdersPlacedMessage :
        LET laid == LaidMassQuoteOrdersPlacedMessage[at]
            read == DecodeMassQuoteOrdersPlacedMessage(laid.sent)
        IN  /\ EncodeMassQuoteOrdersPlacedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Mmp Triggered Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteMmpTriggeredMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     execId        |-> Placed(9, 8),
                     mmpGroupId    |-> Placed(17, 8),
                     frozenUntil   |-> Placed(25, 8),
                     quantityLevel |-> Placed(33, 8),
                     vegaLevel     |-> Placed(41, 8),
                     deltaLevel    |-> Placed(49, 8),
                     trigger       |-> Placed(57, 1) ],
         sent  |-> Placed(1, 57) ] >>

(* Mass Quote Mmp Triggered Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteMmpTriggeredMessage ==
    \A at \in DOMAIN LaidMassQuoteMmpTriggeredMessage :
        LET laid == LaidMassQuoteMmpTriggeredMessage[at]
            read == DecodeMassQuoteMmpTriggeredMessage(laid.sent)
        IN  /\ EncodeMassQuoteMmpTriggeredMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Mmp Triggered Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersMmpTriggeredMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     execId         |-> Placed(9, 8),
                     currencyPairId |-> Placed(17, 8),
                     frozenUntil    |-> Placed(25, 8),
                     quantityLevel  |-> Placed(33, 8),
                     vegaLevel      |-> Placed(41, 8),
                     deltaLevel     |-> Placed(49, 8),
                     trigger        |-> Placed(57, 1) ],
         sent  |-> Placed(1, 57) ] >>

(* Orders Mmp Triggered Message writes every byte where the model places it, and reads it from there *)
LayoutOrdersMmpTriggeredMessage ==
    \A at \in DOMAIN LaidOrdersMmpTriggeredMessage :
        LET laid == LaidOrdersMmpTriggeredMessage[at]
            read == DecodeOrdersMmpTriggeredMessage(laid.sent)
        IN  /\ EncodeOrdersMmpTriggeredMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Quote Mmp Unfrozen Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassQuoteMmpUnfrozenMessage ==
    << [ value |-> [ timestamp             |-> Placed(1, 8),
                     execId                |-> Placed(9, 8),
                     mmpGroupId            |-> Placed(17, 8),
                     correlationIdOptional |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Mass Quote Mmp Unfrozen Message writes every byte where the model places it, and reads it from there *)
LayoutMassQuoteMmpUnfrozenMessage ==
    \A at \in DOMAIN LaidMassQuoteMmpUnfrozenMessage :
        LET laid == LaidMassQuoteMmpUnfrozenMessage[at]
            read == DecodeMassQuoteMmpUnfrozenMessage(laid.sent)
        IN  /\ EncodeMassQuoteMmpUnfrozenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orders Mmp Unfrozen Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrdersMmpUnfrozenMessage ==
    << [ value |-> [ timestamp             |-> Placed(1, 8),
                     execId                |-> Placed(9, 8),
                     currencyPairId        |-> Placed(17, 8),
                     correlationIdOptional |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Orders Mmp Unfrozen Message writes every byte where the model places it, and reads it from there *)
LayoutOrdersMmpUnfrozenMessage ==
    \A at \in DOMAIN LaidOrdersMmpUnfrozenMessage :
        LET laid == LaidOrdersMmpUnfrozenMessage[at]
            read == DecodeOrdersMmpUnfrozenMessage(laid.sent)
        IN  /\ EncodeOrdersMmpUnfrozenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sbe Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSbeMessage ==
    LET first ==
            [ protocolId         |-> Placed(1, 1),
              sessionFlags       |-> Placed(2, 1),
              schemaVersion      |-> Placed(7, 2),
              sequenceNumber     |-> Placed(9, 8),
              lastProcessedSeqNo |-> Placed(17, 8),
              sendTimeNs         |-> Placed(25, 8),
              payload            |-> [tag |-> LogonMessageCode, body |-> LaidLogonMessage[1].value],
              padding            |-> Placed(100, 3) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<102, 0, 1, 0>> \o Placed(7, 26) \o LaidLogonMessage[1].sent \o Placed(100, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonConfMessageCode, body |-> LaidLogonConfMessage[1].value], !.padding = Placed(39, 3)],
         sent  |-> Placed(1, 2) \o <<41, 0, 2, 0>> \o Placed(7, 26) \o LaidLogonConfMessage[1].sent \o Placed(39, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value], !.padding = Placed(37, 3)],
         sent  |-> Placed(1, 2) \o <<39, 0, 4, 0>> \o Placed(7, 26) \o LaidLogoutMessage[1].sent \o Placed(37, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LoggedOutMessageCode, body |-> LaidLoggedOutMessage[1].value], !.padding = Placed(37, 3)],
         sent  |-> Placed(1, 2) \o <<39, 0, 5, 0>> \o Placed(7, 26) \o LaidLoggedOutMessage[1].sent \o Placed(37, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> LaidHeartbeatMessage[1].value], !.padding = Placed(41, 3)],
         sent  |-> Placed(1, 2) \o <<43, 0, 10, 0>> \o Placed(7, 26) \o LaidHeartbeatMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TestRequestMessageCode, body |-> LaidTestRequestMessage[1].value], !.padding = Placed(41, 3)],
         sent  |-> Placed(1, 2) \o <<43, 0, 11, 0>> \o Placed(7, 26) \o LaidTestRequestMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ResendRequestMessageCode, body |-> LaidResendRequestMessage[1].value], !.padding = Placed(49, 3)],
         sent  |-> Placed(1, 2) \o <<51, 0, 20, 0>> \o Placed(7, 26) \o LaidResendRequestMessage[1].sent \o Placed(49, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> GapFillMessageCode, body |-> LaidGapFillMessage[1].value], !.padding = Placed(41, 3)],
         sent  |-> Placed(1, 2) \o <<43, 0, 21, 0>> \o Placed(7, 26) \o LaidGapFillMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> LaidRejectMessage[1].value], !.padding = Placed(46, 3)],
         sent  |-> Placed(1, 2) \o <<48, 0, 30, 0>> \o Placed(7, 26) \o LaidRejectMessage[1].sent \o Placed(46, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderRequestMessageCode, body |-> LaidNewOrderRequestMessage[1].value], !.padding = Placed(96, 3)],
         sent  |-> Placed(1, 2) \o <<98, 0, 100, 0>> \o Placed(7, 26) \o LaidNewOrderRequestMessage[1].sent \o Placed(96, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AmendOrderRequestMessageCode, body |-> LaidAmendOrderRequestMessage[1].value], !.padding = Placed(85, 3)],
         sent  |-> Placed(1, 2) \o <<87, 0, 110, 0>> \o Placed(7, 26) \o LaidAmendOrderRequestMessage[1].sent \o Placed(85, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelOrderRequestMessageCode, body |-> LaidCancelOrderRequestMessage[1].value], !.padding = Placed(57, 3)],
         sent  |-> Placed(1, 2) \o <<59, 0, 120, 0>> \o Placed(7, 26) \o LaidCancelOrderRequestMessage[1].sent \o Placed(57, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelOrderByIdRequestMessageCode, body |-> LaidCancelOrderByIdRequestMessage[1].value], !.padding = Placed(57, 3)],
         sent  |-> Placed(1, 2) \o <<59, 0, 125, 0>> \o Placed(7, 26) \o LaidCancelOrderByIdRequestMessage[1].sent \o Placed(57, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteRequestMessageCode, body |-> LaidMassQuoteRequestMessage[1].value], !.padding = Placed(162, 3)],
         sent  |-> Placed(1, 2) \o <<164, 0, 130, 0>> \o Placed(7, 26) \o LaidMassQuoteRequestMessage[1].sent \o Placed(162, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassCancelRequestMessageCode, body |-> LaidMassCancelRequestMessage[1].value], !.padding = Placed(59, 3)],
         sent  |-> Placed(1, 2) \o <<61, 0, 140, 0>> \o Placed(7, 26) \o LaidMassCancelRequestMessage[1].sent \o Placed(59, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteCancelRequestMessageCode, body |-> LaidMassQuoteCancelRequestMessage[1].value], !.padding = Placed(50, 3)],
         sent  |-> Placed(1, 2) \o <<52, 0, 145, 0>> \o Placed(7, 26) \o LaidMassQuoteCancelRequestMessage[1].sent \o Placed(50, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> GetMassQuoteMmpStatusRequestMessageCode, body |-> LaidGetMassQuoteMmpStatusRequestMessage[1].value], !.padding = Placed(49, 3)],
         sent  |-> Placed(1, 2) \o <<51, 0, 155, 0>> \o Placed(7, 26) \o LaidGetMassQuoteMmpStatusRequestMessage[1].sent \o Placed(49, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> GetOrdersMmpStatusRequestMessageCode, body |-> LaidGetOrdersMmpStatusRequestMessage[1].value], !.padding = Placed(49, 3)],
         sent  |-> Placed(1, 2) \o <<51, 0, 156, 0>> \o Placed(7, 26) \o LaidGetOrdersMmpStatusRequestMessage[1].sent \o Placed(49, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderResponseMessageCode, body |-> LaidNewOrderResponseMessage[1].value], !.padding = Placed(253, 3)],
         sent  |-> Placed(1, 2) \o <<255, 0, 200, 0>> \o Placed(7, 26) \o LaidNewOrderResponseMessage[1].sent \o Placed(253, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderRejectMessageCode, body |-> LaidNewOrderRejectMessage[1].value], !.padding = Placed(86, 3)],
         sent  |-> Placed(1, 2) \o <<88, 0, 202, 0>> \o Placed(7, 26) \o LaidNewOrderRejectMessage[1].sent \o Placed(86, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AmendOrderResponseMessageCode, body |-> LaidAmendOrderResponseMessage[1].value], !.padding = Placed(252, 3)],
         sent  |-> Placed(1, 2) \o <<254, 0, 210, 0>> \o Placed(7, 26) \o LaidAmendOrderResponseMessage[1].sent \o Placed(252, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AmendOrderRejectMessageCode, body |-> LaidAmendOrderRejectMessage[1].value], !.padding = Placed(86, 3)],
         sent  |-> Placed(1, 2) \o <<88, 0, 212, 0>> \o Placed(7, 26) \o LaidAmendOrderRejectMessage[1].sent \o Placed(86, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelOrderResponseMessageCode, body |-> LaidCancelOrderResponseMessage[1].value], !.padding = Placed(89, 3)],
         sent  |-> Placed(1, 2) \o <<91, 0, 220, 0>> \o Placed(7, 26) \o LaidCancelOrderResponseMessage[1].sent \o Placed(89, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelOrderRejectMessageCode, body |-> LaidCancelOrderRejectMessage[1].value], !.padding = Placed(86, 3)],
         sent  |-> Placed(1, 2) \o <<88, 0, 222, 0>> \o Placed(7, 26) \o LaidCancelOrderRejectMessage[1].sent \o Placed(86, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteResponseMessageCode, body |-> LaidMassQuoteResponseMessage[1].value], !.padding = Placed(457, 3)],
         sent  |-> Placed(1, 2) \o <<203, 1, 230, 0>> \o Placed(7, 26) \o LaidMassQuoteResponseMessage[1].sent \o Placed(457, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteRejectMessageCode, body |-> LaidMassQuoteRejectMessage[1].value], !.padding = Placed(78, 3)],
         sent  |-> Placed(1, 2) \o <<80, 0, 232, 0>> \o Placed(7, 26) \o LaidMassQuoteRejectMessage[1].sent \o Placed(78, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassCancelResponseMessageCode, body |-> LaidMassCancelResponseMessage[1].value], !.padding = Placed(69, 3)],
         sent  |-> Placed(1, 2) \o <<71, 0, 240, 0>> \o Placed(7, 26) \o LaidMassCancelResponseMessage[1].sent \o Placed(69, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassCancelRejectMessageCode, body |-> LaidMassCancelRejectMessage[1].value], !.padding = Placed(62, 3)],
         sent  |-> Placed(1, 2) \o <<64, 0, 242, 0>> \o Placed(7, 26) \o LaidMassCancelRejectMessage[1].sent \o Placed(62, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> GetMassQuoteMmpStatusResponseMessageCode, body |-> LaidGetMassQuoteMmpStatusResponseMessage[1].value], !.padding = Placed(65, 3)],
         sent  |-> Placed(1, 2) \o <<67, 0, 24, 1>> \o Placed(7, 26) \o LaidGetMassQuoteMmpStatusResponseMessage[1].sent \o Placed(65, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> GetMassQuoteMmpStatusRejectMessageCode, body |-> LaidGetMassQuoteMmpStatusRejectMessage[1].value], !.padding = Placed(50, 3)],
         sent  |-> Placed(1, 2) \o <<52, 0, 25, 1>> \o Placed(7, 26) \o LaidGetMassQuoteMmpStatusRejectMessage[1].sent \o Placed(50, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> GetOrdersMmpStatusResponseMessageCode, body |-> LaidGetOrdersMmpStatusResponseMessage[1].value], !.padding = Placed(65, 3)],
         sent  |-> Placed(1, 2) \o <<67, 0, 26, 1>> \o Placed(7, 26) \o LaidGetOrdersMmpStatusResponseMessage[1].sent \o Placed(65, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> GetOrdersMmpStatusRejectMessageCode, body |-> LaidGetOrdersMmpStatusRejectMessage[1].value], !.padding = Placed(50, 3)],
         sent  |-> Placed(1, 2) \o <<52, 0, 27, 1>> \o Placed(7, 26) \o LaidGetOrdersMmpStatusRejectMessage[1].sent \o Placed(50, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderFilledMessageCode, body |-> LaidOrderFilledMessage[1].value], !.padding = Placed(245, 3)],
         sent  |-> Placed(1, 2) \o <<247, 0, 44, 1>> \o Placed(7, 26) \o LaidOrderFilledMessage[1].sent \o Placed(245, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrdersCanceledMessageCode, body |-> LaidOrdersCanceledMessage[1].value], !.padding = Placed(124, 3)],
         sent  |-> Placed(1, 2) \o <<126, 0, 54, 1>> \o Placed(7, 26) \o LaidOrdersCanceledMessage[1].sent \o Placed(124, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderPlacedMessageCode, body |-> LaidOrderPlacedMessage[1].value], !.padding = Placed(247, 3)],
         sent  |-> Placed(1, 2) \o <<249, 0, 56, 1>> \o Placed(7, 26) \o LaidOrderPlacedMessage[1].sent \o Placed(247, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteOrdersPlacedMessageCode, body |-> LaidMassQuoteOrdersPlacedMessage[1].value], !.padding = Placed(327, 3)],
         sent  |-> Placed(1, 2) \o <<73, 1, 58, 1>> \o Placed(7, 26) \o LaidMassQuoteOrdersPlacedMessage[1].sent \o Placed(327, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteMmpTriggeredMessageCode, body |-> LaidMassQuoteMmpTriggeredMessage[1].value], !.padding = Placed(90, 3)],
         sent  |-> Placed(1, 2) \o <<92, 0, 64, 1>> \o Placed(7, 26) \o LaidMassQuoteMmpTriggeredMessage[1].sent \o Placed(90, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrdersMmpTriggeredMessageCode, body |-> LaidOrdersMmpTriggeredMessage[1].value], !.padding = Placed(90, 3)],
         sent  |-> Placed(1, 2) \o <<92, 0, 66, 1>> \o Placed(7, 26) \o LaidOrdersMmpTriggeredMessage[1].sent \o Placed(90, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassQuoteMmpUnfrozenMessageCode, body |-> LaidMassQuoteMmpUnfrozenMessage[1].value], !.padding = Placed(65, 3)],
         sent  |-> Placed(1, 2) \o <<67, 0, 68, 1>> \o Placed(7, 26) \o LaidMassQuoteMmpUnfrozenMessage[1].sent \o Placed(65, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrdersMmpUnfrozenMessageCode, body |-> LaidOrdersMmpUnfrozenMessage[1].value], !.padding = Placed(65, 3)],
         sent  |-> Placed(1, 2) \o <<67, 0, 70, 1>> \o Placed(7, 26) \o LaidOrdersMmpUnfrozenMessage[1].sent \o Placed(65, 3) ] >>

(* Sbe Message writes every byte where the model places it, and reads it from there *)
LayoutSbeMessage ==
    \A at \in DOMAIN LaidSbeMessage :
        LET laid == LaidSbeMessage[at]
            read == DecodeSbeMessage(laid.sent)
        IN  /\ EncodeSbeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ sbeMessage |-> <<LaidSbeMessage[1].value, LaidSbeMessage[2].value>> ],
         sent  |-> LaidSbeMessage[1].sent \o LaidSbeMessage[2].sent ] >>

(* Packet writes every byte where the model places it, and reads it from there *)
LayoutPacket ==
    \A at \in DOMAIN LaidPacket :
        LET laid == LaidPacket[at]
            read == DecodePacket(laid.sent)
        IN  /\ EncodePacket(laid.value) = laid.sent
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

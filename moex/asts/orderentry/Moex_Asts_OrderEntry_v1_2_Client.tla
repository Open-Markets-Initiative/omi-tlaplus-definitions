----------------- MODULE Moex_Asts_OrderEntry_v1_2_Client ------------------
(***************************************************************************)
(* Moscow Exchange ASTS Order Entry v1.2                                   *)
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
(* Sequence Message: 16 bytes                                              *)
(***************************************************************************)

SequenceMessage ==
    [ sendingTime       : Sample(8),
      nextSeqNoOptional : Sample(8) ]

EncodeSequenceMessage(message) ==
    message.sendingTime
        \o message.nextSeqNoOptional

DecodeSequenceMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET nextSeqNoOptional == ReadBytes(sendingTime.rest, 8) IN IF ~nextSeqNoOptional.ok THEN Fail ELSE
    Ok([ sendingTime       |-> sendingTime.value,
         nextSeqNoOptional |-> nextSeqNoOptional.value ], nextSeqNoOptional.rest)

ZeroSequenceMessage ==
    [ sendingTime       |-> [i \in 1 .. 8 |-> 0],
      nextSeqNoOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Sequence Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceMessage ==
    { ZeroSequenceMessage }
        \cup { [ZeroSequenceMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroSequenceMessage EXCEPT !.nextSeqNoOptional = one] : one \in Sample(8) }

(***************************************************************************)
(* Retransmit Request Message: 20 bytes                                    *)
(***************************************************************************)

RetransmitRequestMessage ==
    [ sendingTime : Sample(8),
      beginSeqNo  : Sample(8),
      count       : Sample(4) ]

EncodeRetransmitRequestMessage(message) ==
    message.sendingTime
        \o message.beginSeqNo
        \o message.count

DecodeRetransmitRequestMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET beginSeqNo == ReadBytes(sendingTime.rest, 8) IN IF ~beginSeqNo.ok THEN Fail ELSE
    LET count == ReadBytes(beginSeqNo.rest, 4) IN IF ~count.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value,
         beginSeqNo  |-> beginSeqNo.value,
         count       |-> count.value ], count.rest)

ZeroRetransmitRequestMessage ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0],
      beginSeqNo  |-> [i \in 1 .. 8 |-> 0],
      count       |-> [i \in 1 .. 4 |-> 0] ]

(* Retransmit Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitRequestMessage ==
    { ZeroRetransmitRequestMessage }
        \cup { [ZeroRetransmitRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequestMessage EXCEPT !.beginSeqNo = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequestMessage EXCEPT !.count = one] : one \in Sample(4) }

(***************************************************************************)
(* Terminate Message: 9 bytes                                              *)
(***************************************************************************)

TerminateMessage ==
    [ sendingTime     : Sample(8),
      terminationCode : Sample(1) ]

EncodeTerminateMessage(message) ==
    message.sendingTime
        \o message.terminationCode

DecodeTerminateMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET terminationCode == ReadBytes(sendingTime.rest, 1) IN IF ~terminationCode.ok THEN Fail ELSE
    Ok([ sendingTime     |-> sendingTime.value,
         terminationCode |-> terminationCode.value ], terminationCode.rest)

ZeroTerminateMessage ==
    [ sendingTime     |-> [i \in 1 .. 8 |-> 0],
      terminationCode |-> [i \in 1 .. 1 |-> 0] ]

(* Terminate Message at zero, then each field in turn at the values it is checked at *)
CheckedTerminateMessage ==
    { ZeroTerminateMessage }
        \cup { [ZeroTerminateMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroTerminateMessage EXCEPT !.terminationCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Establish Message: 30 bytes                                             *)
(***************************************************************************)

EstablishMessage ==
    [ sendingTime       : Sample(8),
      keepAliveInterval : Sample(2),
      username          : Sample(12),
      password          : Sample(8) ]

EncodeEstablishMessage(message) ==
    message.sendingTime
        \o message.keepAliveInterval
        \o message.username
        \o message.password

DecodeEstablishMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET keepAliveInterval == ReadBytes(sendingTime.rest, 2) IN IF ~keepAliveInterval.ok THEN Fail ELSE
    LET username == ReadBytes(keepAliveInterval.rest, 12) IN IF ~username.ok THEN Fail ELSE
    LET password == ReadBytes(username.rest, 8) IN IF ~password.ok THEN Fail ELSE
    Ok([ sendingTime       |-> sendingTime.value,
         keepAliveInterval |-> keepAliveInterval.value,
         username          |-> username.value,
         password          |-> password.value ], password.rest)

ZeroEstablishMessage ==
    [ sendingTime       |-> [i \in 1 .. 8 |-> 0],
      keepAliveInterval |-> [i \in 1 .. 2 |-> 0],
      username          |-> [i \in 1 .. 12 |-> 0],
      password          |-> [i \in 1 .. 8 |-> 0] ]

(* Establish Message at zero, then each field in turn at the values it is checked at *)
CheckedEstablishMessage ==
    { ZeroEstablishMessage }
        \cup { [ZeroEstablishMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroEstablishMessage EXCEPT !.keepAliveInterval = one] : one \in Sample(2) }
        \cup { [ZeroEstablishMessage EXCEPT !.username = one] : one \in Sample(12) }
        \cup { [ZeroEstablishMessage EXCEPT !.password = one] : one \in Sample(8) }

(***************************************************************************)
(* Change Password Message: 24 bytes                                       *)
(***************************************************************************)

ChangePasswordMessage ==
    [ sendingTime : Sample(8),
      password    : Sample(8),
      newPassword : Sample(8) ]

EncodeChangePasswordMessage(message) ==
    message.sendingTime
        \o message.password
        \o message.newPassword

DecodeChangePasswordMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET password == ReadBytes(sendingTime.rest, 8) IN IF ~password.ok THEN Fail ELSE
    LET newPassword == ReadBytes(password.rest, 8) IN IF ~newPassword.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value,
         password    |-> password.value,
         newPassword |-> newPassword.value ], newPassword.rest)

ZeroChangePasswordMessage ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0],
      password    |-> [i \in 1 .. 8 |-> 0],
      newPassword |-> [i \in 1 .. 8 |-> 0] ]

(* Change Password Message at zero, then each field in turn at the values it is checked at *)
CheckedChangePasswordMessage ==
    { ZeroChangePasswordMessage }
        \cup { [ZeroChangePasswordMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordMessage EXCEPT !.password = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordMessage EXCEPT !.newPassword = one] : one \in Sample(8) }

(***************************************************************************)
(* New Order Single Message: 136 bytes                                     *)
(***************************************************************************)

NewOrderSingleMessage ==
    [ sendingTime              : Sample(8),
      clOrdId                  : Sample(8),
      effectiveTime            : Sample(8),
      price                    : Sample(8),
      orderQty                 : Sample(8),
      maxFloor                 : Sample(8),
      cashOrderQty             : Sample(8),
      side                     : Sample(1),
      ordType                  : Sample(1),
      maxPriceLevels           : Sample(1),
      timeInForceOptional      : Sample(1),
      orderRestrictionOptional : Sample(1),
      tradeThruTime            : Sample(1),
      liquidityType            : Sample(1),
      account                  : Sample(12),
      secondaryClOrdId         : Sample(12),
      clientCode               : Sample(12),
      board                    : Sample(4),
      symbol                   : Sample(12),
      brokerRef                : Sample(20),
      complianceId             : Sample(1) ]

EncodeNewOrderSingleMessage(message) ==
    message.sendingTime
        \o message.clOrdId
        \o message.effectiveTime
        \o message.price
        \o message.orderQty
        \o message.maxFloor
        \o message.cashOrderQty
        \o message.side
        \o message.ordType
        \o message.maxPriceLevels
        \o message.timeInForceOptional
        \o message.orderRestrictionOptional
        \o message.tradeThruTime
        \o message.liquidityType
        \o message.account
        \o message.secondaryClOrdId
        \o message.clientCode
        \o message.board
        \o message.symbol
        \o message.brokerRef
        \o message.complianceId

DecodeNewOrderSingleMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(sendingTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET effectiveTime == ReadBytes(clOrdId.rest, 8) IN IF ~effectiveTime.ok THEN Fail ELSE
    LET price == ReadBytes(effectiveTime.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(orderQty.rest, 8) IN IF ~maxFloor.ok THEN Fail ELSE
    LET cashOrderQty == ReadBytes(maxFloor.rest, 8) IN IF ~cashOrderQty.ok THEN Fail ELSE
    LET side == ReadBytes(cashOrderQty.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET maxPriceLevels == ReadBytes(ordType.rest, 1) IN IF ~maxPriceLevels.ok THEN Fail ELSE
    LET timeInForceOptional == ReadBytes(maxPriceLevels.rest, 1) IN IF ~timeInForceOptional.ok THEN Fail ELSE
    LET orderRestrictionOptional == ReadBytes(timeInForceOptional.rest, 1) IN IF ~orderRestrictionOptional.ok THEN Fail ELSE
    LET tradeThruTime == ReadBytes(orderRestrictionOptional.rest, 1) IN IF ~tradeThruTime.ok THEN Fail ELSE
    LET liquidityType == ReadBytes(tradeThruTime.rest, 1) IN IF ~liquidityType.ok THEN Fail ELSE
    LET account == ReadBytes(liquidityType.rest, 12) IN IF ~account.ok THEN Fail ELSE
    LET secondaryClOrdId == ReadBytes(account.rest, 12) IN IF ~secondaryClOrdId.ok THEN Fail ELSE
    LET clientCode == ReadBytes(secondaryClOrdId.rest, 12) IN IF ~clientCode.ok THEN Fail ELSE
    LET board == ReadBytes(clientCode.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerRef == ReadBytes(symbol.rest, 20) IN IF ~brokerRef.ok THEN Fail ELSE
    LET complianceId == ReadBytes(brokerRef.rest, 1) IN IF ~complianceId.ok THEN Fail ELSE
    Ok([ sendingTime              |-> sendingTime.value,
         clOrdId                  |-> clOrdId.value,
         effectiveTime            |-> effectiveTime.value,
         price                    |-> price.value,
         orderQty                 |-> orderQty.value,
         maxFloor                 |-> maxFloor.value,
         cashOrderQty             |-> cashOrderQty.value,
         side                     |-> side.value,
         ordType                  |-> ordType.value,
         maxPriceLevels           |-> maxPriceLevels.value,
         timeInForceOptional      |-> timeInForceOptional.value,
         orderRestrictionOptional |-> orderRestrictionOptional.value,
         tradeThruTime            |-> tradeThruTime.value,
         liquidityType            |-> liquidityType.value,
         account                  |-> account.value,
         secondaryClOrdId         |-> secondaryClOrdId.value,
         clientCode               |-> clientCode.value,
         board                    |-> board.value,
         symbol                   |-> symbol.value,
         brokerRef                |-> brokerRef.value,
         complianceId             |-> complianceId.value ], complianceId.rest)

ZeroNewOrderSingleMessage ==
    [ sendingTime              |-> [i \in 1 .. 8 |-> 0],
      clOrdId                  |-> [i \in 1 .. 8 |-> 0],
      effectiveTime            |-> [i \in 1 .. 8 |-> 0],
      price                    |-> [i \in 1 .. 8 |-> 0],
      orderQty                 |-> [i \in 1 .. 8 |-> 0],
      maxFloor                 |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty             |-> [i \in 1 .. 8 |-> 0],
      side                     |-> [i \in 1 .. 1 |-> 0],
      ordType                  |-> [i \in 1 .. 1 |-> 0],
      maxPriceLevels           |-> [i \in 1 .. 1 |-> 0],
      timeInForceOptional      |-> [i \in 1 .. 1 |-> 0],
      orderRestrictionOptional |-> [i \in 1 .. 1 |-> 0],
      tradeThruTime            |-> [i \in 1 .. 1 |-> 0],
      liquidityType            |-> [i \in 1 .. 1 |-> 0],
      account                  |-> [i \in 1 .. 12 |-> 0],
      secondaryClOrdId         |-> [i \in 1 .. 12 |-> 0],
      clientCode               |-> [i \in 1 .. 12 |-> 0],
      board                    |-> [i \in 1 .. 4 |-> 0],
      symbol                   |-> [i \in 1 .. 12 |-> 0],
      brokerRef                |-> [i \in 1 .. 20 |-> 0],
      complianceId             |-> [i \in 1 .. 1 |-> 0] ]

(* New Order Single Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderSingleMessage ==
    { ZeroNewOrderSingleMessage }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.effectiveTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.maxFloor = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.cashOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.maxPriceLevels = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.timeInForceOptional = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.orderRestrictionOptional = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.tradeThruTime = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.liquidityType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.account = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.secondaryClOrdId = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.clientCode = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.brokerRef = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderSingleMessage EXCEPT !.complianceId = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Cancel Request Message: 32 bytes                                  *)
(***************************************************************************)

OrderCancelRequestMessage ==
    [ sendingTime : Sample(8),
      clOrdId     : Sample(8),
      origClOrdId : Sample(8),
      orderId     : Sample(8) ]

EncodeOrderCancelRequestMessage(message) ==
    message.sendingTime
        \o message.clOrdId
        \o message.origClOrdId
        \o message.orderId

DecodeOrderCancelRequestMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(sendingTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(origClOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value,
         clOrdId     |-> clOrdId.value,
         origClOrdId |-> origClOrdId.value,
         orderId     |-> orderId.value ], orderId.rest)

ZeroOrderCancelRequestMessage ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0],
      clOrdId     |-> [i \in 1 .. 8 |-> 0],
      origClOrdId |-> [i \in 1 .. 8 |-> 0],
      orderId     |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRequestMessage ==
    { ZeroOrderCancelRequestMessage }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.orderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Mass Cancel Request Message: 69 bytes                             *)
(***************************************************************************)

OrderMassCancelRequestMessage ==
    [ sendingTime      : Sample(8),
      clOrdId          : Sample(8),
      sideOptional     : Sample(1),
      account          : Sample(12),
      secondaryClOrdId : Sample(12),
      clientCode       : Sample(12),
      board            : Sample(4),
      symbol           : Sample(12) ]

EncodeOrderMassCancelRequestMessage(message) ==
    message.sendingTime
        \o message.clOrdId
        \o message.sideOptional
        \o message.account
        \o message.secondaryClOrdId
        \o message.clientCode
        \o message.board
        \o message.symbol

DecodeOrderMassCancelRequestMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(sendingTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(clOrdId.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET account == ReadBytes(sideOptional.rest, 12) IN IF ~account.ok THEN Fail ELSE
    LET secondaryClOrdId == ReadBytes(account.rest, 12) IN IF ~secondaryClOrdId.ok THEN Fail ELSE
    LET clientCode == ReadBytes(secondaryClOrdId.rest, 12) IN IF ~clientCode.ok THEN Fail ELSE
    LET board == ReadBytes(clientCode.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ sendingTime      |-> sendingTime.value,
         clOrdId          |-> clOrdId.value,
         sideOptional     |-> sideOptional.value,
         account          |-> account.value,
         secondaryClOrdId |-> secondaryClOrdId.value,
         clientCode       |-> clientCode.value,
         board            |-> board.value,
         symbol           |-> symbol.value ], symbol.rest)

ZeroOrderMassCancelRequestMessage ==
    [ sendingTime      |-> [i \in 1 .. 8 |-> 0],
      clOrdId          |-> [i \in 1 .. 8 |-> 0],
      sideOptional     |-> [i \in 1 .. 1 |-> 0],
      account          |-> [i \in 1 .. 12 |-> 0],
      secondaryClOrdId |-> [i \in 1 .. 12 |-> 0],
      clientCode       |-> [i \in 1 .. 12 |-> 0],
      board            |-> [i \in 1 .. 4 |-> 0],
      symbol           |-> [i \in 1 .. 12 |-> 0] ]

(* Order Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelRequestMessage ==
    { ZeroOrderMassCancelRequestMessage }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.account = one] : one \in Sample(12) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.secondaryClOrdId = one] : one \in Sample(12) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.clientCode = one] : one \in Sample(12) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.symbol = one] : one \in Sample(12) }

(***************************************************************************)
(* Order Replace Request Message: 122 bytes                                *)
(***************************************************************************)

OrderReplaceRequestMessage ==
    [ sendingTime      : Sample(8),
      clOrdId          : Sample(8),
      orderId          : Sample(8),
      origClOrdId      : Sample(8),
      price            : Sample(8),
      orderQty         : Sample(8),
      side             : Sample(1),
      account          : Sample(12),
      secondaryClOrdId : Sample(12),
      clientCode       : Sample(12),
      board            : Sample(4),
      symbol           : Sample(12),
      brokerRef        : Sample(20),
      complianceId     : Sample(1) ]

EncodeOrderReplaceRequestMessage(message) ==
    message.sendingTime
        \o message.clOrdId
        \o message.orderId
        \o message.origClOrdId
        \o message.price
        \o message.orderQty
        \o message.side
        \o message.account
        \o message.secondaryClOrdId
        \o message.clientCode
        \o message.board
        \o message.symbol
        \o message.brokerRef
        \o message.complianceId

DecodeOrderReplaceRequestMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(sendingTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(orderId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET price == ReadBytes(origClOrdId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET side == ReadBytes(orderQty.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET account == ReadBytes(side.rest, 12) IN IF ~account.ok THEN Fail ELSE
    LET secondaryClOrdId == ReadBytes(account.rest, 12) IN IF ~secondaryClOrdId.ok THEN Fail ELSE
    LET clientCode == ReadBytes(secondaryClOrdId.rest, 12) IN IF ~clientCode.ok THEN Fail ELSE
    LET board == ReadBytes(clientCode.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerRef == ReadBytes(symbol.rest, 20) IN IF ~brokerRef.ok THEN Fail ELSE
    LET complianceId == ReadBytes(brokerRef.rest, 1) IN IF ~complianceId.ok THEN Fail ELSE
    Ok([ sendingTime      |-> sendingTime.value,
         clOrdId          |-> clOrdId.value,
         orderId          |-> orderId.value,
         origClOrdId      |-> origClOrdId.value,
         price            |-> price.value,
         orderQty         |-> orderQty.value,
         side             |-> side.value,
         account          |-> account.value,
         secondaryClOrdId |-> secondaryClOrdId.value,
         clientCode       |-> clientCode.value,
         board            |-> board.value,
         symbol           |-> symbol.value,
         brokerRef        |-> brokerRef.value,
         complianceId     |-> complianceId.value ], complianceId.rest)

ZeroOrderReplaceRequestMessage ==
    [ sendingTime      |-> [i \in 1 .. 8 |-> 0],
      clOrdId          |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      origClOrdId      |-> [i \in 1 .. 8 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      orderQty         |-> [i \in 1 .. 8 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0],
      account          |-> [i \in 1 .. 12 |-> 0],
      secondaryClOrdId |-> [i \in 1 .. 12 |-> 0],
      clientCode       |-> [i \in 1 .. 12 |-> 0],
      board            |-> [i \in 1 .. 4 |-> 0],
      symbol           |-> [i \in 1 .. 12 |-> 0],
      brokerRef        |-> [i \in 1 .. 20 |-> 0],
      complianceId     |-> [i \in 1 .. 1 |-> 0] ]

(* Order Replace Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceRequestMessage ==
    { ZeroOrderReplaceRequestMessage }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.account = one] : one \in Sample(12) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.secondaryClOrdId = one] : one \in Sample(12) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.clientCode = one] : one \in Sample(12) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.brokerRef = one] : one \in Sample(20) }
        \cup { [ZeroOrderReplaceRequestMessage EXCEPT !.complianceId = one] : one \in Sample(1) }

(***************************************************************************)
(* Client Payload, selected by Template Id                                 *)
(***************************************************************************)

SequenceMessageCode == 1  \* 0x01
RetransmitRequestMessageCode == 2  \* 0x02
TerminateMessageCode == 4  \* 0x04
EstablishMessageCode == 6  \* 0x06
ChangePasswordMessageCode == 9  \* 0x09
NewOrderSingleMessageCode == 13  \* 0x0d
OrderCancelRequestMessageCode == 14  \* 0x0e
OrderMassCancelRequestMessageCode == 15  \* 0x0f
OrderReplaceRequestMessageCode == 16  \* 0x10

ClientPayload ==
    [ tag : {SequenceMessageCode}, body : SequenceMessage ]
        \cup [ tag : {RetransmitRequestMessageCode}, body : RetransmitRequestMessage ]
        \cup [ tag : {TerminateMessageCode}, body : TerminateMessage ]
        \cup [ tag : {EstablishMessageCode}, body : EstablishMessage ]
        \cup [ tag : {ChangePasswordMessageCode}, body : ChangePasswordMessage ]
        \cup [ tag : {NewOrderSingleMessageCode}, body : NewOrderSingleMessage ]
        \cup [ tag : {OrderCancelRequestMessageCode}, body : OrderCancelRequestMessage ]
        \cup [ tag : {OrderMassCancelRequestMessageCode}, body : OrderMassCancelRequestMessage ]
        \cup [ tag : {OrderReplaceRequestMessageCode}, body : OrderReplaceRequestMessage ]

EncodeClientPayload(message) ==
    CASE message.tag = SequenceMessageCode -> EncodeSequenceMessage(message.body)
      [] message.tag = RetransmitRequestMessageCode -> EncodeRetransmitRequestMessage(message.body)
      [] message.tag = TerminateMessageCode -> EncodeTerminateMessage(message.body)
      [] message.tag = EstablishMessageCode -> EncodeEstablishMessage(message.body)
      [] message.tag = ChangePasswordMessageCode -> EncodeChangePasswordMessage(message.body)
      [] message.tag = NewOrderSingleMessageCode -> EncodeNewOrderSingleMessage(message.body)
      [] message.tag = OrderCancelRequestMessageCode -> EncodeOrderCancelRequestMessage(message.body)
      [] message.tag = OrderMassCancelRequestMessageCode -> EncodeOrderMassCancelRequestMessage(message.body)
      [] message.tag = OrderReplaceRequestMessageCode -> EncodeOrderReplaceRequestMessage(message.body)

DecodeClientPayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceMessageCode -> DecodeSequenceMessage(bytes)
              [] tag = RetransmitRequestMessageCode -> DecodeRetransmitRequestMessage(bytes)
              [] tag = TerminateMessageCode -> DecodeTerminateMessage(bytes)
              [] tag = EstablishMessageCode -> DecodeEstablishMessage(bytes)
              [] tag = ChangePasswordMessageCode -> DecodeChangePasswordMessage(bytes)
              [] tag = NewOrderSingleMessageCode -> DecodeNewOrderSingleMessage(bytes)
              [] tag = OrderCancelRequestMessageCode -> DecodeOrderCancelRequestMessage(bytes)
              [] tag = OrderMassCancelRequestMessageCode -> DecodeOrderMassCancelRequestMessage(bytes)
              [] tag = OrderReplaceRequestMessageCode -> DecodeOrderReplaceRequestMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> SequenceMessageCode, body |-> ZeroSequenceMessage]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> SequenceMessageCode, body |-> one] : one \in CheckedSequenceMessage }
        \cup { [tag |-> RetransmitRequestMessageCode, body |-> one] : one \in CheckedRetransmitRequestMessage }
        \cup { [tag |-> TerminateMessageCode, body |-> one] : one \in CheckedTerminateMessage }
        \cup { [tag |-> EstablishMessageCode, body |-> one] : one \in CheckedEstablishMessage }
        \cup { [tag |-> ChangePasswordMessageCode, body |-> one] : one \in CheckedChangePasswordMessage }
        \cup { [tag |-> NewOrderSingleMessageCode, body |-> one] : one \in CheckedNewOrderSingleMessage }
        \cup { [tag |-> OrderCancelRequestMessageCode, body |-> one] : one \in CheckedOrderCancelRequestMessage }
        \cup { [tag |-> OrderMassCancelRequestMessageCode, body |-> one] : one \in CheckedOrderMassCancelRequestMessage }
        \cup { [tag |-> OrderReplaceRequestMessageCode, body |-> one] : one \in CheckedOrderReplaceRequestMessage }

(***************************************************************************)
(* Client Message, framed by Block Length                                  *)
(***************************************************************************)

ClientMessage ==
    [ schemaId      : Sample(2),
      version       : Sample(2),
      clientPayload : ClientPayload ]

EncodeClientMessageBody(message) ==
    EncodeUIntLE(message.clientPayload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodeClientPayload(message.clientPayload)

(* Block Length counts the bytes it frames, so it is written from them *)
EncodeClientMessage(message) ==
    LET body == EncodeClientMessageBody(message)
    IN  EncodeUIntLE(Len(body) - 6, 2) \o body

DecodeClientMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(templateId.value, version.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    Ok([ schemaId      |-> schemaId.value,
         version       |-> version.value,
         clientPayload |-> clientPayload.value ], clientPayload.rest)

DecodeClientMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value + 6 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeClientMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroClientMessage ==
    [ schemaId      |-> [i \in 1 .. 2 |-> 0],
      version       |-> [i \in 1 .. 2 |-> 0],
      clientPayload |-> ZeroClientPayload ]

(* Client Message at zero, then each field in turn at the values it is checked at *)
CheckedClientMessage ==
    { ZeroClientMessage }
        \cup { [ZeroClientMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroClientMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroClientMessage EXCEPT !.clientPayload = one] : one \in CheckedClientPayload }

(* A run of Client Message, written one after another *)
RECURSIVE EncodeClientMessageList(_)
EncodeClientMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeClientMessage(Head(messages)) \o EncodeClientMessageList(Tail(messages))

(* As many Client Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadClientMessageAll(_)
ReadClientMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeClientMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadClientMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Client Message of each kind, for the lists that carry them *)
OneClientMessage ==
    { [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> SequenceMessageCode, body |-> ZeroSequenceMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> RetransmitRequestMessageCode, body |-> ZeroRetransmitRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> TerminateMessageCode, body |-> ZeroTerminateMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> EstablishMessageCode, body |-> ZeroEstablishMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> ChangePasswordMessageCode, body |-> ZeroChangePasswordMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> NewOrderSingleMessageCode, body |-> ZeroNewOrderSingleMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> OrderCancelRequestMessageCode, body |-> ZeroOrderCancelRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> OrderMassCancelRequestMessageCode, body |-> ZeroOrderMassCancelRequestMessage]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> OrderReplaceRequestMessageCode, body |-> ZeroOrderReplaceRequestMessage]] }

(***************************************************************************)
(* Client Packet                                                           *)
(***************************************************************************)

ClientPacket ==
    [ clientMessage : SampleLists(OneClientMessage) ]

EncodeClientPacket(message) ==
    EncodeClientMessageList(message.clientMessage)

DecodeClientPacket(bytes) ==
    LET clientMessage == ReadClientMessageAll(bytes) IN IF ~clientMessage.ok THEN Fail ELSE
    Ok([ clientMessage |-> clientMessage.value ], clientMessage.rest)

ZeroClientPacket ==
    [ clientMessage |-> << >> ]

(* Client Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientPacket ==
    { ZeroClientPacket }
        \cup { [ZeroClientPacket EXCEPT !.clientMessage = one] : one \in SampleLists(OneClientMessage) }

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

(* Every Sequence Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceMessage ==
    \A message \in CheckedSequenceMessage :
        LET read == DecodeSequenceMessage(EncodeSequenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitRequestMessage ==
    \A message \in CheckedRetransmitRequestMessage :
        LET read == DecodeRetransmitRequestMessage(EncodeRetransmitRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Terminate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTerminateMessage ==
    \A message \in CheckedTerminateMessage :
        LET read == DecodeTerminateMessage(EncodeTerminateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Establish Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEstablishMessage ==
    \A message \in CheckedEstablishMessage :
        LET read == DecodeEstablishMessage(EncodeEstablishMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Change Password Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChangePasswordMessage ==
    \A message \in CheckedChangePasswordMessage :
        LET read == DecodeChangePasswordMessage(EncodeChangePasswordMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Single Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderSingleMessage ==
    \A message \in CheckedNewOrderSingleMessage :
        LET read == DecodeNewOrderSingleMessage(EncodeNewOrderSingleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRequestMessage ==
    \A message \in CheckedOrderCancelRequestMessage :
        LET read == DecodeOrderCancelRequestMessage(EncodeOrderCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelRequestMessage ==
    \A message \in CheckedOrderMassCancelRequestMessage :
        LET read == DecodeOrderMassCancelRequestMessage(EncodeOrderMassCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Replace Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceRequestMessage ==
    \A message \in CheckedOrderReplaceRequestMessage :
        LET read == DecodeOrderReplaceRequestMessage(EncodeOrderReplaceRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientMessage ==
    \A message \in CheckedClientMessage :
        LET read == DecodeClientMessage(EncodeClientMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripClientPacket ==
    \A message \in CheckedClientPacket :
        LET read == DecodeClientPacket(EncodeClientPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Client Payload is selected by the Template Id it is written under *)
SelectsClientPayload ==
    \A message \in CheckedClientPayload :
        LET sent == EncodeClientPayload(message)
            read == DecodeClientPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Block Length is written from the bytes it frames *)
FramesClientMessage ==
    \A message \in CheckedClientMessage :
        LET bytes == EncodeClientMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 8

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

(* Sequence Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceMessage ==
    << [ value |-> [ sendingTime       |-> Placed(1, 8),
                     nextSeqNoOptional |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Sequence Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceMessage ==
    \A at \in DOMAIN LaidSequenceMessage :
        LET laid == LaidSequenceMessage[at]
            read == DecodeSequenceMessage(laid.sent)
        IN  /\ EncodeSequenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitRequestMessage ==
    << [ value |-> [ sendingTime |-> Placed(1, 8),
                     beginSeqNo  |-> Placed(9, 8),
                     count       |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Retransmit Request Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmitRequestMessage ==
    \A at \in DOMAIN LaidRetransmitRequestMessage :
        LET laid == LaidRetransmitRequestMessage[at]
            read == DecodeRetransmitRequestMessage(laid.sent)
        IN  /\ EncodeRetransmitRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Terminate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTerminateMessage ==
    << [ value |-> [ sendingTime     |-> Placed(1, 8),
                     terminationCode |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Terminate Message writes every byte where the model places it, and reads it from there *)
LayoutTerminateMessage ==
    \A at \in DOMAIN LaidTerminateMessage :
        LET laid == LaidTerminateMessage[at]
            read == DecodeTerminateMessage(laid.sent)
        IN  /\ EncodeTerminateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Establish Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEstablishMessage ==
    << [ value |-> [ sendingTime       |-> Placed(1, 8),
                     keepAliveInterval |-> Placed(9, 2),
                     username          |-> Placed(11, 12),
                     password          |-> Placed(23, 8) ],
         sent  |-> Placed(1, 30) ] >>

(* Establish Message writes every byte where the model places it, and reads it from there *)
LayoutEstablishMessage ==
    \A at \in DOMAIN LaidEstablishMessage :
        LET laid == LaidEstablishMessage[at]
            read == DecodeEstablishMessage(laid.sent)
        IN  /\ EncodeEstablishMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Change Password Message laid out: what each field holds, and the bytes the model sends it as *)
LaidChangePasswordMessage ==
    << [ value |-> [ sendingTime |-> Placed(1, 8),
                     password    |-> Placed(9, 8),
                     newPassword |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Change Password Message writes every byte where the model places it, and reads it from there *)
LayoutChangePasswordMessage ==
    \A at \in DOMAIN LaidChangePasswordMessage :
        LET laid == LaidChangePasswordMessage[at]
            read == DecodeChangePasswordMessage(laid.sent)
        IN  /\ EncodeChangePasswordMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Single Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderSingleMessage ==
    << [ value |-> [ sendingTime              |-> Placed(1, 8),
                     clOrdId                  |-> Placed(9, 8),
                     effectiveTime            |-> Placed(17, 8),
                     price                    |-> Placed(25, 8),
                     orderQty                 |-> Placed(33, 8),
                     maxFloor                 |-> Placed(41, 8),
                     cashOrderQty             |-> Placed(49, 8),
                     side                     |-> Placed(57, 1),
                     ordType                  |-> Placed(58, 1),
                     maxPriceLevels           |-> Placed(59, 1),
                     timeInForceOptional      |-> Placed(60, 1),
                     orderRestrictionOptional |-> Placed(61, 1),
                     tradeThruTime            |-> Placed(62, 1),
                     liquidityType            |-> Placed(63, 1),
                     account                  |-> Placed(64, 12),
                     secondaryClOrdId         |-> Placed(76, 12),
                     clientCode               |-> Placed(88, 12),
                     board                    |-> Placed(100, 4),
                     symbol                   |-> Placed(104, 12),
                     brokerRef                |-> Placed(116, 20),
                     complianceId             |-> Placed(136, 1) ],
         sent  |-> Placed(1, 136) ] >>

(* New Order Single Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderSingleMessage ==
    \A at \in DOMAIN LaidNewOrderSingleMessage :
        LET laid == LaidNewOrderSingleMessage[at]
            read == DecodeNewOrderSingleMessage(laid.sent)
        IN  /\ EncodeNewOrderSingleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRequestMessage ==
    << [ value |-> [ sendingTime |-> Placed(1, 8),
                     clOrdId     |-> Placed(9, 8),
                     origClOrdId |-> Placed(17, 8),
                     orderId     |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Order Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderCancelRequestMessage :
        LET laid == LaidOrderCancelRequestMessage[at]
            read == DecodeOrderCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelRequestMessage ==
    << [ value |-> [ sendingTime      |-> Placed(1, 8),
                     clOrdId          |-> Placed(9, 8),
                     sideOptional     |-> Placed(17, 1),
                     account          |-> Placed(18, 12),
                     secondaryClOrdId |-> Placed(30, 12),
                     clientCode       |-> Placed(42, 12),
                     board            |-> Placed(54, 4),
                     symbol           |-> Placed(58, 12) ],
         sent  |-> Placed(1, 69) ] >>

(* Order Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderMassCancelRequestMessage :
        LET laid == LaidOrderMassCancelRequestMessage[at]
            read == DecodeOrderMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceRequestMessage ==
    << [ value |-> [ sendingTime      |-> Placed(1, 8),
                     clOrdId          |-> Placed(9, 8),
                     orderId          |-> Placed(17, 8),
                     origClOrdId      |-> Placed(25, 8),
                     price            |-> Placed(33, 8),
                     orderQty         |-> Placed(41, 8),
                     side             |-> Placed(49, 1),
                     account          |-> Placed(50, 12),
                     secondaryClOrdId |-> Placed(62, 12),
                     clientCode       |-> Placed(74, 12),
                     board            |-> Placed(86, 4),
                     symbol           |-> Placed(90, 12),
                     brokerRef        |-> Placed(102, 20),
                     complianceId     |-> Placed(122, 1) ],
         sent  |-> Placed(1, 122) ] >>

(* Order Replace Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceRequestMessage ==
    \A at \in DOMAIN LaidOrderReplaceRequestMessage :
        LET laid == LaidOrderReplaceRequestMessage[at]
            read == DecodeOrderReplaceRequestMessage(laid.sent)
        IN  /\ EncodeOrderReplaceRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientMessage ==
    LET first ==
            [ schemaId      |-> Placed(5, 2),
              version       |-> Placed(7, 2),
              clientPayload |-> [tag |-> SequenceMessageCode, body |-> LaidSequenceMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<16, 0, 1, 0>> \o Placed(5, 4) \o LaidSequenceMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> RetransmitRequestMessageCode, body |-> LaidRetransmitRequestMessage[1].value]],
         sent  |-> <<20, 0, 2, 0>> \o Placed(5, 4) \o LaidRetransmitRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> TerminateMessageCode, body |-> LaidTerminateMessage[1].value]],
         sent  |-> <<9, 0, 4, 0>> \o Placed(5, 4) \o LaidTerminateMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> EstablishMessageCode, body |-> LaidEstablishMessage[1].value]],
         sent  |-> <<30, 0, 6, 0>> \o Placed(5, 4) \o LaidEstablishMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> ChangePasswordMessageCode, body |-> LaidChangePasswordMessage[1].value]],
         sent  |-> <<24, 0, 9, 0>> \o Placed(5, 4) \o LaidChangePasswordMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> NewOrderSingleMessageCode, body |-> LaidNewOrderSingleMessage[1].value]],
         sent  |-> <<136, 0, 13, 0>> \o Placed(5, 4) \o LaidNewOrderSingleMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> OrderCancelRequestMessageCode, body |-> LaidOrderCancelRequestMessage[1].value]],
         sent  |-> <<32, 0, 14, 0>> \o Placed(5, 4) \o LaidOrderCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> OrderMassCancelRequestMessageCode, body |-> LaidOrderMassCancelRequestMessage[1].value]],
         sent  |-> <<69, 0, 15, 0>> \o Placed(5, 4) \o LaidOrderMassCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.clientPayload = [tag |-> OrderReplaceRequestMessageCode, body |-> LaidOrderReplaceRequestMessage[1].value]],
         sent  |-> <<122, 0, 16, 0>> \o Placed(5, 4) \o LaidOrderReplaceRequestMessage[1].sent ] >>

(* Client Message writes every byte where the model places it, and reads it from there *)
LayoutClientMessage ==
    \A at \in DOMAIN LaidClientMessage :
        LET laid == LaidClientMessage[at]
            read == DecodeClientMessage(laid.sent)
        IN  /\ EncodeClientMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidClientPacket ==
    << [ value |-> [ clientMessage |-> <<LaidClientMessage[1].value, LaidClientMessage[2].value>> ],
         sent  |-> LaidClientMessage[1].sent \o LaidClientMessage[2].sent ] >>

(* Client Packet writes every byte where the model places it, and reads it from there *)
LayoutClientPacket ==
    \A at \in DOMAIN LaidClientPacket :
        LET laid == LaidClientPacket[at]
            read == DecodeClientPacket(laid.sent)
        IN  /\ EncodeClientPacket(laid.value) = laid.sent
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

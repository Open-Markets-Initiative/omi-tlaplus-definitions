----------------- MODULE Jse_Itac_BasicNativeTrading_v4_05 -----------------
(***************************************************************************)
(* JSE Limited Basic Native Trading Gateway v4.05                          *)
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
(* Note: Self Trade Prevention Key and what follows it are read only when  *)
(* the message runs on past what precedes them.                            *)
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
(* Logon Message: 60 bytes                                                 *)
(***************************************************************************)

LogonMessage ==
    [ compId          : Sample(6),
      password        : Sample(25),
      newPassword     : Sample(25),
      protocolVersion : Sample(4) ]

EncodeLogonMessage(message) ==
    message.compId
        \o message.password
        \o message.newPassword
        \o message.protocolVersion

DecodeLogonMessage(bytes) ==
    LET compId == ReadBytes(bytes, 6) IN IF ~compId.ok THEN Fail ELSE
    LET password == ReadBytes(compId.rest, 25) IN IF ~password.ok THEN Fail ELSE
    LET newPassword == ReadBytes(password.rest, 25) IN IF ~newPassword.ok THEN Fail ELSE
    LET protocolVersion == ReadBytes(newPassword.rest, 4) IN IF ~protocolVersion.ok THEN Fail ELSE
    Ok([ compId          |-> compId.value,
         password        |-> password.value,
         newPassword     |-> newPassword.value,
         protocolVersion |-> protocolVersion.value ], protocolVersion.rest)

ZeroLogonMessage ==
    [ compId          |-> [i \in 1 .. 6 |-> 0],
      password        |-> [i \in 1 .. 25 |-> 0],
      newPassword     |-> [i \in 1 .. 25 |-> 0],
      protocolVersion |-> [i \in 1 .. 4 |-> 0] ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.compId = one] : one \in Sample(6) }
        \cup { [ZeroLogonMessage EXCEPT !.password = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.newPassword = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.protocolVersion = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon Response Message: 8 bytes                                         *)
(***************************************************************************)

LogonResponseMessage ==
    [ rejectCode     : Sample(4),
      passwordExpiry : Sample(4) ]

EncodeLogonResponseMessage(message) ==
    message.rejectCode
        \o message.passwordExpiry

DecodeLogonResponseMessage(bytes) ==
    LET rejectCode == ReadBytes(bytes, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET passwordExpiry == ReadBytes(rejectCode.rest, 4) IN IF ~passwordExpiry.ok THEN Fail ELSE
    Ok([ rejectCode     |-> rejectCode.value,
         passwordExpiry |-> passwordExpiry.value ], passwordExpiry.rest)

ZeroLogonResponseMessage ==
    [ rejectCode     |-> [i \in 1 .. 4 |-> 0],
      passwordExpiry |-> [i \in 1 .. 4 |-> 0] ]

(* Logon Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonResponseMessage ==
    { ZeroLogonResponseMessage }
        \cup { [ZeroLogonResponseMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponseMessage EXCEPT !.passwordExpiry = one] : one \in Sample(4) }

(***************************************************************************)
(* Logout Message: 20 bytes                                                *)
(***************************************************************************)

LogoutMessage ==
    [ reason : Sample(20) ]

EncodeLogoutMessage(message) ==
    message.reason

DecodeLogoutMessage(bytes) ==
    LET reason == ReadBytes(bytes, 20) IN IF ~reason.ok THEN Fail ELSE
    Ok([ reason |-> reason.value ], reason.rest)

ZeroLogoutMessage ==
    [ reason |-> [i \in 1 .. 20 |-> 0] ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.reason = one] : one \in Sample(20) }

(***************************************************************************)
(* Reject Message: 55 bytes                                                *)
(***************************************************************************)

RejectMessage ==
    [ rejectCode    : Sample(4),
      rejectReason  : Sample(30),
      messageType   : Sample(1),
      clientOrderId : Sample(20) ]

EncodeRejectMessage(message) ==
    message.rejectCode
        \o message.rejectReason
        \o message.messageType
        \o message.clientOrderId

DecodeRejectMessage(bytes) ==
    LET rejectCode == ReadBytes(bytes, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(rejectCode.rest, 30) IN IF ~rejectReason.ok THEN Fail ELSE
    LET messageType == ReadBytes(rejectReason.rest, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(messageType.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    Ok([ rejectCode    |-> rejectCode.value,
         rejectReason  |-> rejectReason.value,
         messageType   |-> messageType.value,
         clientOrderId |-> clientOrderId.value ], clientOrderId.rest)

ZeroRejectMessage ==
    [ rejectCode    |-> [i \in 1 .. 4 |-> 0],
      rejectReason  |-> [i \in 1 .. 30 |-> 0],
      messageType   |-> [i \in 1 .. 1 |-> 0],
      clientOrderId |-> [i \in 1 .. 20 |-> 0] ]

(* Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectMessage ==
    { ZeroRejectMessage }
        \cup { [ZeroRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectReason = one] : one \in Sample(30) }
        \cup { [ZeroRejectMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }

(***************************************************************************)
(* Missed Message Request Message: 5 bytes                                 *)
(***************************************************************************)

MissedMessageRequestMessage ==
    [ partitionId    : Sample(1),
      sequenceNumber : Sample(4) ]

EncodeMissedMessageRequestMessage(message) ==
    message.partitionId
        \o message.sequenceNumber

DecodeMissedMessageRequestMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ partitionId    |-> partitionId.value,
         sequenceNumber |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroMissedMessageRequestMessage ==
    [ partitionId    |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0] ]

(* Missed Message Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMissedMessageRequestMessage ==
    { ZeroMissedMessageRequestMessage }
        \cup { [ZeroMissedMessageRequestMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroMissedMessageRequestMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Missed Message Request Ack Message: 1 bytes                             *)
(***************************************************************************)

MissedMessageRequestAckMessage ==
    [ missedMessageStatus : Sample(1) ]

EncodeMissedMessageRequestAckMessage(message) ==
    message.missedMessageStatus

DecodeMissedMessageRequestAckMessage(bytes) ==
    LET missedMessageStatus == ReadBytes(bytes, 1) IN IF ~missedMessageStatus.ok THEN Fail ELSE
    Ok([ missedMessageStatus |-> missedMessageStatus.value ], missedMessageStatus.rest)

ZeroMissedMessageRequestAckMessage ==
    [ missedMessageStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Missed Message Request Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedMissedMessageRequestAckMessage ==
    { ZeroMissedMessageRequestAckMessage }
        \cup { [ZeroMissedMessageRequestAckMessage EXCEPT !.missedMessageStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Transmission Complete Message: 1 bytes                                  *)
(***************************************************************************)

TransmissionCompleteMessage ==
    [ transmissionStatus : Sample(1) ]

EncodeTransmissionCompleteMessage(message) ==
    message.transmissionStatus

DecodeTransmissionCompleteMessage(bytes) ==
    LET transmissionStatus == ReadBytes(bytes, 1) IN IF ~transmissionStatus.ok THEN Fail ELSE
    Ok([ transmissionStatus |-> transmissionStatus.value ], transmissionStatus.rest)

ZeroTransmissionCompleteMessage ==
    [ transmissionStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Transmission Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedTransmissionCompleteMessage ==
    { ZeroTransmissionCompleteMessage }
        \cup { [ZeroTransmissionCompleteMessage EXCEPT !.transmissionStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* System Status Message: 2 bytes                                          *)
(***************************************************************************)

SystemStatusMessage ==
    [ partitionId  : Sample(1),
      systemStatus : Sample(1) ]

EncodeSystemStatusMessage(message) ==
    message.partitionId
        \o message.systemStatus

DecodeSystemStatusMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET systemStatus == ReadBytes(partitionId.rest, 1) IN IF ~systemStatus.ok THEN Fail ELSE
    Ok([ partitionId  |-> partitionId.value,
         systemStatus |-> systemStatus.value ], systemStatus.rest)

ZeroSystemStatusMessage ==
    [ partitionId  |-> [i \in 1 .. 1 |-> 0],
      systemStatus |-> [i \in 1 .. 1 |-> 0] ]

(* System Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemStatusMessage ==
    { ZeroSystemStatusMessage }
        \cup { [ZeroSystemStatusMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroSystemStatusMessage EXCEPT !.systemStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Message: 12 bytes                                             *)
(***************************************************************************)

NewOrderMessageTail ==
    [ selfTradePreventionKey : Sample(12) ]

EncodeNewOrderMessageTail(message) ==
    message.selfTradePreventionKey

DecodeNewOrderMessageTail(bytes) ==
    LET selfTradePreventionKey == ReadBytes(bytes, 12) IN IF ~selfTradePreventionKey.ok THEN Fail ELSE
    Ok([ selfTradePreventionKey |-> selfTradePreventionKey.value ], selfTradePreventionKey.rest)

ZeroNewOrderMessageTail ==
    [ selfTradePreventionKey |-> [i \in 1 .. 12 |-> 0] ]

(* New Order Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderMessageTail ==
    { ZeroNewOrderMessageTail }
        \cup { [ZeroNewOrderMessageTail EXCEPT !.selfTradePreventionKey = one] : one \in Sample(12) }

(* New Order Message runs on only when bytes remain, so it is there or it is not *)
WithoutNewOrderMessageTail == [there |-> FALSE, value |-> ZeroNewOrderMessageTail]

MaybeNewOrderMessageTail ==
    { WithoutNewOrderMessageTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedNewOrderMessageTail }

ReadNewOrderMessageTailMaybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutNewOrderMessageTail, << >>)
    ELSE LET one == DecodeNewOrderMessageTail(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* New Order Message                                                       *)
(***************************************************************************)

NewOrderMessage ==
    [ clientOrderId        : Sample(20),
      securityId           : Sample(4),
      traderMnemonic       : Sample(17),
      account              : Sample(10),
      orderType            : Sample(1),
      timeInForce          : Sample(1),
      expireTime           : Sample(17),
      side                 : Sample(1),
      orderQuantity        : Sample(4),
      displayQuantity      : Sample(4),
      minimumQuantity      : Sample(4),
      limitPrice           : Sample(8),
      stopPrice            : Sample(8),
      capacity             : Sample(1),
      cancelOnDisconnect   : Sample(1),
      orderBook            : Sample(1),
      executionInstruction : Sample(1),
      orderSubType         : Sample(1),
      newOrderMessageTail  : MaybeNewOrderMessageTail ]

EncodeNewOrderMessage(message) ==
    message.clientOrderId
        \o message.securityId
        \o message.traderMnemonic
        \o message.account
        \o message.orderType
        \o message.timeInForce
        \o message.expireTime
        \o message.side
        \o message.orderQuantity
        \o message.displayQuantity
        \o message.minimumQuantity
        \o message.limitPrice
        \o message.stopPrice
        \o message.capacity
        \o message.cancelOnDisconnect
        \o message.orderBook
        \o message.executionInstruction
        \o message.orderSubType
        \o IF message.newOrderMessageTail.there THEN EncodeNewOrderMessageTail(message.newOrderMessageTail.value) ELSE << >>

DecodeNewOrderMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET securityId == ReadBytes(clientOrderId.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET traderMnemonic == ReadBytes(securityId.rest, 17) IN IF ~traderMnemonic.ok THEN Fail ELSE
    LET account == ReadBytes(traderMnemonic.rest, 10) IN IF ~account.ok THEN Fail ELSE
    LET orderType == ReadBytes(account.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET expireTime == ReadBytes(timeInForce.rest, 17) IN IF ~expireTime.ok THEN Fail ELSE
    LET side == ReadBytes(expireTime.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(side.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET displayQuantity == ReadBytes(orderQuantity.rest, 4) IN IF ~displayQuantity.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(displayQuantity.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET limitPrice == ReadBytes(minimumQuantity.rest, 8) IN IF ~limitPrice.ok THEN Fail ELSE
    LET stopPrice == ReadBytes(limitPrice.rest, 8) IN IF ~stopPrice.ok THEN Fail ELSE
    LET capacity == ReadBytes(stopPrice.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET cancelOnDisconnect == ReadBytes(capacity.rest, 1) IN IF ~cancelOnDisconnect.ok THEN Fail ELSE
    LET orderBook == ReadBytes(cancelOnDisconnect.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    LET executionInstruction == ReadBytes(orderBook.rest, 1) IN IF ~executionInstruction.ok THEN Fail ELSE
    LET orderSubType == ReadBytes(executionInstruction.rest, 1) IN IF ~orderSubType.ok THEN Fail ELSE
    LET newOrderMessageTail == ReadNewOrderMessageTailMaybe(orderSubType.rest) IN IF ~newOrderMessageTail.ok THEN Fail ELSE
    Ok([ clientOrderId        |-> clientOrderId.value,
         securityId           |-> securityId.value,
         traderMnemonic       |-> traderMnemonic.value,
         account              |-> account.value,
         orderType            |-> orderType.value,
         timeInForce          |-> timeInForce.value,
         expireTime           |-> expireTime.value,
         side                 |-> side.value,
         orderQuantity        |-> orderQuantity.value,
         displayQuantity      |-> displayQuantity.value,
         minimumQuantity      |-> minimumQuantity.value,
         limitPrice           |-> limitPrice.value,
         stopPrice            |-> stopPrice.value,
         capacity             |-> capacity.value,
         cancelOnDisconnect   |-> cancelOnDisconnect.value,
         orderBook            |-> orderBook.value,
         executionInstruction |-> executionInstruction.value,
         orderSubType         |-> orderSubType.value,
         newOrderMessageTail  |-> newOrderMessageTail.value ], newOrderMessageTail.rest)

ZeroNewOrderMessage ==
    [ clientOrderId        |-> [i \in 1 .. 20 |-> 0],
      securityId           |-> [i \in 1 .. 4 |-> 0],
      traderMnemonic       |-> [i \in 1 .. 17 |-> 0],
      account              |-> [i \in 1 .. 10 |-> 0],
      orderType            |-> [i \in 1 .. 1 |-> 0],
      timeInForce          |-> [i \in 1 .. 1 |-> 0],
      expireTime           |-> [i \in 1 .. 17 |-> 0],
      side                 |-> [i \in 1 .. 1 |-> 0],
      orderQuantity        |-> [i \in 1 .. 4 |-> 0],
      displayQuantity      |-> [i \in 1 .. 4 |-> 0],
      minimumQuantity      |-> [i \in 1 .. 4 |-> 0],
      limitPrice           |-> [i \in 1 .. 8 |-> 0],
      stopPrice            |-> [i \in 1 .. 8 |-> 0],
      capacity             |-> [i \in 1 .. 1 |-> 0],
      cancelOnDisconnect   |-> [i \in 1 .. 1 |-> 0],
      orderBook            |-> [i \in 1 .. 1 |-> 0],
      executionInstruction |-> [i \in 1 .. 1 |-> 0],
      orderSubType         |-> [i \in 1 .. 1 |-> 0],
      newOrderMessageTail  |-> WithoutNewOrderMessageTail ]

(* New Order Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderMessage ==
    { ZeroNewOrderMessage }
        \cup { [ZeroNewOrderMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.traderMnemonic = one] : one \in Sample(17) }
        \cup { [ZeroNewOrderMessage EXCEPT !.account = one] : one \in Sample(10) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.expireTime = one] : one \in Sample(17) }
        \cup { [ZeroNewOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.displayQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.limitPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.stopPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.cancelOnDisconnect = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderBook = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.executionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderSubType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.newOrderMessageTail = one] : one \in MaybeNewOrderMessageTail }

(***************************************************************************)
(* Order Cancel Request Message: 75 bytes                                  *)
(***************************************************************************)

OrderCancelRequestMessage ==
    [ clientOrderId     : Sample(20),
      origClientOrderId : Sample(20),
      orderIdAlpha12    : Sample(12),
      securityId        : Sample(4),
      traderMnemonic    : Sample(17),
      side              : Sample(1),
      orderBook         : Sample(1) ]

EncodeOrderCancelRequestMessage(message) ==
    message.clientOrderId
        \o message.origClientOrderId
        \o message.orderIdAlpha12
        \o message.securityId
        \o message.traderMnemonic
        \o message.side
        \o message.orderBook

DecodeOrderCancelRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(clientOrderId.rest, 20) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET orderIdAlpha12 == ReadBytes(origClientOrderId.rest, 12) IN IF ~orderIdAlpha12.ok THEN Fail ELSE
    LET securityId == ReadBytes(orderIdAlpha12.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET traderMnemonic == ReadBytes(securityId.rest, 17) IN IF ~traderMnemonic.ok THEN Fail ELSE
    LET side == ReadBytes(traderMnemonic.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderBook == ReadBytes(side.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    Ok([ clientOrderId     |-> clientOrderId.value,
         origClientOrderId |-> origClientOrderId.value,
         orderIdAlpha12    |-> orderIdAlpha12.value,
         securityId        |-> securityId.value,
         traderMnemonic    |-> traderMnemonic.value,
         side              |-> side.value,
         orderBook         |-> orderBook.value ], orderBook.rest)

ZeroOrderCancelRequestMessage ==
    [ clientOrderId     |-> [i \in 1 .. 20 |-> 0],
      origClientOrderId |-> [i \in 1 .. 20 |-> 0],
      orderIdAlpha12    |-> [i \in 1 .. 12 |-> 0],
      securityId        |-> [i \in 1 .. 4 |-> 0],
      traderMnemonic    |-> [i \in 1 .. 17 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      orderBook         |-> [i \in 1 .. 1 |-> 0] ]

(* Order Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRequestMessage ==
    { ZeroOrderCancelRequestMessage }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.origClientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.orderIdAlpha12 = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.traderMnemonic = one] : one \in Sample(17) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRequestMessage EXCEPT !.orderBook = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Mass Cancel Request Message: 33 bytes                             *)
(***************************************************************************)

OrderMassCancelRequestMessage ==
    [ clientOrderId         : Sample(20),
      massCancelRequestType : Sample(1),
      securityId            : Sample(4),
      segment               : Sample(6),
      orderSubType          : Sample(1),
      orderBook             : Sample(1) ]

EncodeOrderMassCancelRequestMessage(message) ==
    message.clientOrderId
        \o message.massCancelRequestType
        \o message.securityId
        \o message.segment
        \o message.orderSubType
        \o message.orderBook

DecodeOrderMassCancelRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET massCancelRequestType == ReadBytes(clientOrderId.rest, 1) IN IF ~massCancelRequestType.ok THEN Fail ELSE
    LET securityId == ReadBytes(massCancelRequestType.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET segment == ReadBytes(securityId.rest, 6) IN IF ~segment.ok THEN Fail ELSE
    LET orderSubType == ReadBytes(segment.rest, 1) IN IF ~orderSubType.ok THEN Fail ELSE
    LET orderBook == ReadBytes(orderSubType.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    Ok([ clientOrderId         |-> clientOrderId.value,
         massCancelRequestType |-> massCancelRequestType.value,
         securityId            |-> securityId.value,
         segment               |-> segment.value,
         orderSubType          |-> orderSubType.value,
         orderBook             |-> orderBook.value ], orderBook.rest)

ZeroOrderMassCancelRequestMessage ==
    [ clientOrderId         |-> [i \in 1 .. 20 |-> 0],
      massCancelRequestType |-> [i \in 1 .. 1 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      segment               |-> [i \in 1 .. 6 |-> 0],
      orderSubType          |-> [i \in 1 .. 1 |-> 0],
      orderBook             |-> [i \in 1 .. 1 |-> 0] ]

(* Order Mass Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelRequestMessage ==
    { ZeroOrderMassCancelRequestMessage }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.massCancelRequestType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.segment = one] : one \in Sample(6) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.orderSubType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelRequestMessage EXCEPT !.orderBook = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Cancel Replace Request Message: 132 bytes                         *)
(***************************************************************************)

OrderCancelReplaceRequestMessage ==
    [ clientOrderId         : Sample(20),
      originalClientOrderId : Sample(20),
      orderIdString12       : Sample(12),
      securityId            : Sample(4),
      traderMnemonic        : Sample(17),
      account               : Sample(10),
      orderType             : Sample(1),
      timeInForce           : Sample(1),
      expireTime            : Sample(17),
      side                  : Sample(1),
      orderQuantity         : Sample(4),
      displayQuantity       : Sample(4),
      minimumQuantity       : Sample(4),
      limitPrice            : Sample(8),
      stopPrice             : Sample(8),
      orderBook             : Sample(1) ]

EncodeOrderCancelReplaceRequestMessage(message) ==
    message.clientOrderId
        \o message.originalClientOrderId
        \o message.orderIdString12
        \o message.securityId
        \o message.traderMnemonic
        \o message.account
        \o message.orderType
        \o message.timeInForce
        \o message.expireTime
        \o message.side
        \o message.orderQuantity
        \o message.displayQuantity
        \o message.minimumQuantity
        \o message.limitPrice
        \o message.stopPrice
        \o message.orderBook

DecodeOrderCancelReplaceRequestMessage(bytes) ==
    LET clientOrderId == ReadBytes(bytes, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET originalClientOrderId == ReadBytes(clientOrderId.rest, 20) IN IF ~originalClientOrderId.ok THEN Fail ELSE
    LET orderIdString12 == ReadBytes(originalClientOrderId.rest, 12) IN IF ~orderIdString12.ok THEN Fail ELSE
    LET securityId == ReadBytes(orderIdString12.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET traderMnemonic == ReadBytes(securityId.rest, 17) IN IF ~traderMnemonic.ok THEN Fail ELSE
    LET account == ReadBytes(traderMnemonic.rest, 10) IN IF ~account.ok THEN Fail ELSE
    LET orderType == ReadBytes(account.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET expireTime == ReadBytes(timeInForce.rest, 17) IN IF ~expireTime.ok THEN Fail ELSE
    LET side == ReadBytes(expireTime.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(side.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET displayQuantity == ReadBytes(orderQuantity.rest, 4) IN IF ~displayQuantity.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(displayQuantity.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET limitPrice == ReadBytes(minimumQuantity.rest, 8) IN IF ~limitPrice.ok THEN Fail ELSE
    LET stopPrice == ReadBytes(limitPrice.rest, 8) IN IF ~stopPrice.ok THEN Fail ELSE
    LET orderBook == ReadBytes(stopPrice.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    Ok([ clientOrderId         |-> clientOrderId.value,
         originalClientOrderId |-> originalClientOrderId.value,
         orderIdString12       |-> orderIdString12.value,
         securityId            |-> securityId.value,
         traderMnemonic        |-> traderMnemonic.value,
         account               |-> account.value,
         orderType             |-> orderType.value,
         timeInForce           |-> timeInForce.value,
         expireTime            |-> expireTime.value,
         side                  |-> side.value,
         orderQuantity         |-> orderQuantity.value,
         displayQuantity       |-> displayQuantity.value,
         minimumQuantity       |-> minimumQuantity.value,
         limitPrice            |-> limitPrice.value,
         stopPrice             |-> stopPrice.value,
         orderBook             |-> orderBook.value ], orderBook.rest)

ZeroOrderCancelReplaceRequestMessage ==
    [ clientOrderId         |-> [i \in 1 .. 20 |-> 0],
      originalClientOrderId |-> [i \in 1 .. 20 |-> 0],
      orderIdString12       |-> [i \in 1 .. 12 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      traderMnemonic        |-> [i \in 1 .. 17 |-> 0],
      account               |-> [i \in 1 .. 10 |-> 0],
      orderType             |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 1 |-> 0],
      expireTime            |-> [i \in 1 .. 17 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      orderQuantity         |-> [i \in 1 .. 4 |-> 0],
      displayQuantity       |-> [i \in 1 .. 4 |-> 0],
      minimumQuantity       |-> [i \in 1 .. 4 |-> 0],
      limitPrice            |-> [i \in 1 .. 8 |-> 0],
      stopPrice             |-> [i \in 1 .. 8 |-> 0],
      orderBook             |-> [i \in 1 .. 1 |-> 0] ]

(* Order Cancel Replace Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelReplaceRequestMessage ==
    { ZeroOrderCancelReplaceRequestMessage }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.originalClientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.orderIdString12 = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.traderMnemonic = one] : one \in Sample(17) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.account = one] : one \in Sample(10) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.expireTime = one] : one \in Sample(17) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.displayQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.limitPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.stopPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelReplaceRequestMessage EXCEPT !.orderBook = one] : one \in Sample(1) }

(***************************************************************************)
(* New Order Cross Message: 135 bytes                                      *)
(***************************************************************************)

NewOrderCrossMessage ==
    [ crossId                : Sample(20),
      crossType              : Sample(1),
      buySideClientOrderId   : Sample(20),
      buySideCapacity        : Sample(1),
      buySideTraderMnemonic  : Sample(17),
      buySideAccount         : Sample(10),
      sellSideClientOrderId  : Sample(20),
      sellSideCapacity       : Sample(1),
      sellSideTraderMnemonic : Sample(17),
      sellSideAccount        : Sample(10),
      securityId             : Sample(4),
      orderType              : Sample(1),
      timeInForce            : Sample(1),
      limitPrice             : Sample(8),
      orderQuantity          : Sample(4) ]

EncodeNewOrderCrossMessage(message) ==
    message.crossId
        \o message.crossType
        \o message.buySideClientOrderId
        \o message.buySideCapacity
        \o message.buySideTraderMnemonic
        \o message.buySideAccount
        \o message.sellSideClientOrderId
        \o message.sellSideCapacity
        \o message.sellSideTraderMnemonic
        \o message.sellSideAccount
        \o message.securityId
        \o message.orderType
        \o message.timeInForce
        \o message.limitPrice
        \o message.orderQuantity

DecodeNewOrderCrossMessage(bytes) ==
    LET crossId == ReadBytes(bytes, 20) IN IF ~crossId.ok THEN Fail ELSE
    LET crossType == ReadBytes(crossId.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET buySideClientOrderId == ReadBytes(crossType.rest, 20) IN IF ~buySideClientOrderId.ok THEN Fail ELSE
    LET buySideCapacity == ReadBytes(buySideClientOrderId.rest, 1) IN IF ~buySideCapacity.ok THEN Fail ELSE
    LET buySideTraderMnemonic == ReadBytes(buySideCapacity.rest, 17) IN IF ~buySideTraderMnemonic.ok THEN Fail ELSE
    LET buySideAccount == ReadBytes(buySideTraderMnemonic.rest, 10) IN IF ~buySideAccount.ok THEN Fail ELSE
    LET sellSideClientOrderId == ReadBytes(buySideAccount.rest, 20) IN IF ~sellSideClientOrderId.ok THEN Fail ELSE
    LET sellSideCapacity == ReadBytes(sellSideClientOrderId.rest, 1) IN IF ~sellSideCapacity.ok THEN Fail ELSE
    LET sellSideTraderMnemonic == ReadBytes(sellSideCapacity.rest, 17) IN IF ~sellSideTraderMnemonic.ok THEN Fail ELSE
    LET sellSideAccount == ReadBytes(sellSideTraderMnemonic.rest, 10) IN IF ~sellSideAccount.ok THEN Fail ELSE
    LET securityId == ReadBytes(sellSideAccount.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderType == ReadBytes(securityId.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET limitPrice == ReadBytes(timeInForce.rest, 8) IN IF ~limitPrice.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(limitPrice.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    Ok([ crossId                |-> crossId.value,
         crossType              |-> crossType.value,
         buySideClientOrderId   |-> buySideClientOrderId.value,
         buySideCapacity        |-> buySideCapacity.value,
         buySideTraderMnemonic  |-> buySideTraderMnemonic.value,
         buySideAccount         |-> buySideAccount.value,
         sellSideClientOrderId  |-> sellSideClientOrderId.value,
         sellSideCapacity       |-> sellSideCapacity.value,
         sellSideTraderMnemonic |-> sellSideTraderMnemonic.value,
         sellSideAccount        |-> sellSideAccount.value,
         securityId             |-> securityId.value,
         orderType              |-> orderType.value,
         timeInForce            |-> timeInForce.value,
         limitPrice             |-> limitPrice.value,
         orderQuantity          |-> orderQuantity.value ], orderQuantity.rest)

ZeroNewOrderCrossMessage ==
    [ crossId                |-> [i \in 1 .. 20 |-> 0],
      crossType              |-> [i \in 1 .. 1 |-> 0],
      buySideClientOrderId   |-> [i \in 1 .. 20 |-> 0],
      buySideCapacity        |-> [i \in 1 .. 1 |-> 0],
      buySideTraderMnemonic  |-> [i \in 1 .. 17 |-> 0],
      buySideAccount         |-> [i \in 1 .. 10 |-> 0],
      sellSideClientOrderId  |-> [i \in 1 .. 20 |-> 0],
      sellSideCapacity       |-> [i \in 1 .. 1 |-> 0],
      sellSideTraderMnemonic |-> [i \in 1 .. 17 |-> 0],
      sellSideAccount        |-> [i \in 1 .. 10 |-> 0],
      securityId             |-> [i \in 1 .. 4 |-> 0],
      orderType              |-> [i \in 1 .. 1 |-> 0],
      timeInForce            |-> [i \in 1 .. 1 |-> 0],
      limitPrice             |-> [i \in 1 .. 8 |-> 0],
      orderQuantity          |-> [i \in 1 .. 4 |-> 0] ]

(* New Order Cross Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderCrossMessage ==
    { ZeroNewOrderCrossMessage }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.crossId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.buySideClientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.buySideCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.buySideTraderMnemonic = one] : one \in Sample(17) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.buySideAccount = one] : one \in Sample(10) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.sellSideClientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.sellSideCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.sellSideTraderMnemonic = one] : one \in Sample(17) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.sellSideAccount = one] : one \in Sample(10) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.limitPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderCrossMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime ==
    [ transactTimeSeconds     : Sample(4),
      transactTimeNanoseconds : Sample(4) ]

EncodeTransactTime(message) ==
    message.transactTimeSeconds
        \o message.transactTimeNanoseconds

DecodeTransactTime(bytes) ==
    LET transactTimeSeconds == ReadBytes(bytes, 4) IN IF ~transactTimeSeconds.ok THEN Fail ELSE
    LET transactTimeNanoseconds == ReadBytes(transactTimeSeconds.rest, 4) IN IF ~transactTimeNanoseconds.ok THEN Fail ELSE
    Ok([ transactTimeSeconds     |-> transactTimeSeconds.value,
         transactTimeNanoseconds |-> transactTimeNanoseconds.value ], transactTimeNanoseconds.rest)

ZeroTransactTime ==
    [ transactTimeSeconds     |-> [i \in 1 .. 4 |-> 0],
      transactTimeNanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime ==
    { ZeroTransactTime }
        \cup { [ZeroTransactTime EXCEPT !.transactTimeSeconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime EXCEPT !.transactTimeNanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Execution Report Message: 12 bytes                                      *)
(***************************************************************************)

ExecutionReportMessageTail ==
    [ selfTradePreventionKey : Sample(12) ]

EncodeExecutionReportMessageTail(message) ==
    message.selfTradePreventionKey

DecodeExecutionReportMessageTail(bytes) ==
    LET selfTradePreventionKey == ReadBytes(bytes, 12) IN IF ~selfTradePreventionKey.ok THEN Fail ELSE
    Ok([ selfTradePreventionKey |-> selfTradePreventionKey.value ], selfTradePreventionKey.rest)

ZeroExecutionReportMessageTail ==
    [ selfTradePreventionKey |-> [i \in 1 .. 12 |-> 0] ]

(* Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessageTail ==
    { ZeroExecutionReportMessageTail }
        \cup { [ZeroExecutionReportMessageTail EXCEPT !.selfTradePreventionKey = one] : one \in Sample(12) }

(* Execution Report Message runs on only when bytes remain, so it is there or it is not *)
WithoutExecutionReportMessageTail == [there |-> FALSE, value |-> ZeroExecutionReportMessageTail]

MaybeExecutionReportMessageTail ==
    { WithoutExecutionReportMessageTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedExecutionReportMessageTail }

ReadExecutionReportMessageTailMaybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutExecutionReportMessageTail, << >>)
    ELSE LET one == DecodeExecutionReportMessageTail(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Execution Report Message                                                *)
(***************************************************************************)

ExecutionReportMessage ==
    [ partitionId                : Sample(1),
      sequenceNumber             : Sample(4),
      executionId                : Sample(21),
      clientOrderId              : Sample(20),
      orderIdAlpha12             : Sample(12),
      executionType              : Sample(1),
      orderStatus                : Sample(1),
      rejectCode                 : Sample(4),
      executedPrice              : Sample(8),
      executedQuantity           : Sample(4),
      leavesQuantity             : Sample(4),
      workingIndicator           : Sample(1),
      securityId                 : Sample(4),
      side                       : Sample(1),
      traderMnemonic             : Sample(17),
      account                    : Sample(10),
      isMarketOpsRequest         : Sample(1),
      transactTime               : TransactTime,
      orderBook                  : Sample(1),
      executionInstruction       : Sample(1),
      crossId                    : Sample(20),
      crossType                  : Sample(1),
      displayQuantity            : Sample(4),
      publicOrderId              : Sample(12),
      indicatorFlags             : Sample(1),
      liquidityIndicator         : Sample(1),
      typeOfTrade                : Sample(1),
      executionReportMessageTail : MaybeExecutionReportMessageTail ]

EncodeExecutionReportMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.executionId
        \o message.clientOrderId
        \o message.orderIdAlpha12
        \o message.executionType
        \o message.orderStatus
        \o message.rejectCode
        \o message.executedPrice
        \o message.executedQuantity
        \o message.leavesQuantity
        \o message.workingIndicator
        \o message.securityId
        \o message.side
        \o message.traderMnemonic
        \o message.account
        \o message.isMarketOpsRequest
        \o EncodeTransactTime(message.transactTime)
        \o message.orderBook
        \o message.executionInstruction
        \o message.crossId
        \o message.crossType
        \o message.displayQuantity
        \o message.publicOrderId
        \o message.indicatorFlags
        \o message.liquidityIndicator
        \o message.typeOfTrade
        \o IF message.executionReportMessageTail.there THEN EncodeExecutionReportMessageTail(message.executionReportMessageTail.value) ELSE << >>

DecodeExecutionReportMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET executionId == ReadBytes(sequenceNumber.rest, 21) IN IF ~executionId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(executionId.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdAlpha12 == ReadBytes(clientOrderId.rest, 12) IN IF ~orderIdAlpha12.ok THEN Fail ELSE
    LET executionType == ReadBytes(orderIdAlpha12.rest, 1) IN IF ~executionType.ok THEN Fail ELSE
    LET orderStatus == ReadBytes(executionType.rest, 1) IN IF ~orderStatus.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(orderStatus.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET executedPrice == ReadBytes(rejectCode.rest, 8) IN IF ~executedPrice.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(executedPrice.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET leavesQuantity == ReadBytes(executedQuantity.rest, 4) IN IF ~leavesQuantity.ok THEN Fail ELSE
    LET workingIndicator == ReadBytes(leavesQuantity.rest, 1) IN IF ~workingIndicator.ok THEN Fail ELSE
    LET securityId == ReadBytes(workingIndicator.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET traderMnemonic == ReadBytes(side.rest, 17) IN IF ~traderMnemonic.ok THEN Fail ELSE
    LET account == ReadBytes(traderMnemonic.rest, 10) IN IF ~account.ok THEN Fail ELSE
    LET isMarketOpsRequest == ReadBytes(account.rest, 1) IN IF ~isMarketOpsRequest.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime(isMarketOpsRequest.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET orderBook == ReadBytes(transactTime.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    LET executionInstruction == ReadBytes(orderBook.rest, 1) IN IF ~executionInstruction.ok THEN Fail ELSE
    LET crossId == ReadBytes(executionInstruction.rest, 20) IN IF ~crossId.ok THEN Fail ELSE
    LET crossType == ReadBytes(crossId.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET displayQuantity == ReadBytes(crossType.rest, 4) IN IF ~displayQuantity.ok THEN Fail ELSE
    LET publicOrderId == ReadBytes(displayQuantity.rest, 12) IN IF ~publicOrderId.ok THEN Fail ELSE
    LET indicatorFlags == ReadBytes(publicOrderId.rest, 1) IN IF ~indicatorFlags.ok THEN Fail ELSE
    LET liquidityIndicator == ReadBytes(indicatorFlags.rest, 1) IN IF ~liquidityIndicator.ok THEN Fail ELSE
    LET typeOfTrade == ReadBytes(liquidityIndicator.rest, 1) IN IF ~typeOfTrade.ok THEN Fail ELSE
    LET executionReportMessageTail == ReadExecutionReportMessageTailMaybe(typeOfTrade.rest) IN IF ~executionReportMessageTail.ok THEN Fail ELSE
    Ok([ partitionId                |-> partitionId.value,
         sequenceNumber             |-> sequenceNumber.value,
         executionId                |-> executionId.value,
         clientOrderId              |-> clientOrderId.value,
         orderIdAlpha12             |-> orderIdAlpha12.value,
         executionType              |-> executionType.value,
         orderStatus                |-> orderStatus.value,
         rejectCode                 |-> rejectCode.value,
         executedPrice              |-> executedPrice.value,
         executedQuantity           |-> executedQuantity.value,
         leavesQuantity             |-> leavesQuantity.value,
         workingIndicator           |-> workingIndicator.value,
         securityId                 |-> securityId.value,
         side                       |-> side.value,
         traderMnemonic             |-> traderMnemonic.value,
         account                    |-> account.value,
         isMarketOpsRequest         |-> isMarketOpsRequest.value,
         transactTime               |-> transactTime.value,
         orderBook                  |-> orderBook.value,
         executionInstruction       |-> executionInstruction.value,
         crossId                    |-> crossId.value,
         crossType                  |-> crossType.value,
         displayQuantity            |-> displayQuantity.value,
         publicOrderId              |-> publicOrderId.value,
         indicatorFlags             |-> indicatorFlags.value,
         liquidityIndicator         |-> liquidityIndicator.value,
         typeOfTrade                |-> typeOfTrade.value,
         executionReportMessageTail |-> executionReportMessageTail.value ], executionReportMessageTail.rest)

ZeroExecutionReportMessage ==
    [ partitionId                |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber             |-> [i \in 1 .. 4 |-> 0],
      executionId                |-> [i \in 1 .. 21 |-> 0],
      clientOrderId              |-> [i \in 1 .. 20 |-> 0],
      orderIdAlpha12             |-> [i \in 1 .. 12 |-> 0],
      executionType              |-> [i \in 1 .. 1 |-> 0],
      orderStatus                |-> [i \in 1 .. 1 |-> 0],
      rejectCode                 |-> [i \in 1 .. 4 |-> 0],
      executedPrice              |-> [i \in 1 .. 8 |-> 0],
      executedQuantity           |-> [i \in 1 .. 4 |-> 0],
      leavesQuantity             |-> [i \in 1 .. 4 |-> 0],
      workingIndicator           |-> [i \in 1 .. 1 |-> 0],
      securityId                 |-> [i \in 1 .. 4 |-> 0],
      side                       |-> [i \in 1 .. 1 |-> 0],
      traderMnemonic             |-> [i \in 1 .. 17 |-> 0],
      account                    |-> [i \in 1 .. 10 |-> 0],
      isMarketOpsRequest         |-> [i \in 1 .. 1 |-> 0],
      transactTime               |-> ZeroTransactTime,
      orderBook                  |-> [i \in 1 .. 1 |-> 0],
      executionInstruction       |-> [i \in 1 .. 1 |-> 0],
      crossId                    |-> [i \in 1 .. 20 |-> 0],
      crossType                  |-> [i \in 1 .. 1 |-> 0],
      displayQuantity            |-> [i \in 1 .. 4 |-> 0],
      publicOrderId              |-> [i \in 1 .. 12 |-> 0],
      indicatorFlags             |-> [i \in 1 .. 1 |-> 0],
      liquidityIndicator         |-> [i \in 1 .. 1 |-> 0],
      typeOfTrade                |-> [i \in 1 .. 1 |-> 0],
      executionReportMessageTail |-> WithoutExecutionReportMessageTail ]

(* Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessage ==
    { ZeroExecutionReportMessage }
        \cup { [ZeroExecutionReportMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionId = one] : one \in Sample(21) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderIdAlpha12 = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executedPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.leavesQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.workingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.traderMnemonic = one] : one \in Sample(17) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.account = one] : one \in Sample(10) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.isMarketOpsRequest = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderBook = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.crossId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.displayQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.publicOrderId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.indicatorFlags = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.liquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.typeOfTrade = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionReportMessageTail = one] : one \in MaybeExecutionReportMessageTail }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime2 ==
    [ transactTimeSeconds     : Sample(4),
      transactTimeNanoseconds : Sample(4) ]

EncodeTransactTime2(message) ==
    message.transactTimeSeconds
        \o message.transactTimeNanoseconds

DecodeTransactTime2(bytes) ==
    LET transactTimeSeconds == ReadBytes(bytes, 4) IN IF ~transactTimeSeconds.ok THEN Fail ELSE
    LET transactTimeNanoseconds == ReadBytes(transactTimeSeconds.rest, 4) IN IF ~transactTimeNanoseconds.ok THEN Fail ELSE
    Ok([ transactTimeSeconds     |-> transactTimeSeconds.value,
         transactTimeNanoseconds |-> transactTimeNanoseconds.value ], transactTimeNanoseconds.rest)

ZeroTransactTime2 ==
    [ transactTimeSeconds     |-> [i \in 1 .. 4 |-> 0],
      transactTimeNanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime2 ==
    { ZeroTransactTime2 }
        \cup { [ZeroTransactTime2 EXCEPT !.transactTimeSeconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime2 EXCEPT !.transactTimeNanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Reject Message: 50 bytes                                   *)
(***************************************************************************)

OrderCancelRejectMessage ==
    [ partitionId    : Sample(1),
      sequenceNumber : Sample(4),
      clientOrderId  : Sample(20),
      orderIdAlpha12 : Sample(12),
      transactTime   : TransactTime2,
      rejectCode     : Sample(4),
      orderBook      : Sample(1) ]

EncodeOrderCancelRejectMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.clientOrderId
        \o message.orderIdAlpha12
        \o EncodeTransactTime2(message.transactTime)
        \o message.rejectCode
        \o message.orderBook

DecodeOrderCancelRejectMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sequenceNumber.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdAlpha12 == ReadBytes(clientOrderId.rest, 12) IN IF ~orderIdAlpha12.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime2(orderIdAlpha12.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(transactTime.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET orderBook == ReadBytes(rejectCode.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    Ok([ partitionId    |-> partitionId.value,
         sequenceNumber |-> sequenceNumber.value,
         clientOrderId  |-> clientOrderId.value,
         orderIdAlpha12 |-> orderIdAlpha12.value,
         transactTime   |-> transactTime.value,
         rejectCode     |-> rejectCode.value,
         orderBook      |-> orderBook.value ], orderBook.rest)

ZeroOrderCancelRejectMessage ==
    [ partitionId    |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      clientOrderId  |-> [i \in 1 .. 20 |-> 0],
      orderIdAlpha12 |-> [i \in 1 .. 12 |-> 0],
      transactTime   |-> ZeroTransactTime2,
      rejectCode     |-> [i \in 1 .. 4 |-> 0],
      orderBook      |-> [i \in 1 .. 1 |-> 0] ]

(* Order Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRejectMessage ==
    { ZeroOrderCancelRejectMessage }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.orderIdAlpha12 = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime2 }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.orderBook = one] : one \in Sample(1) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime3 ==
    [ transactTimeSeconds     : Sample(4),
      transactTimeNanoseconds : Sample(4) ]

EncodeTransactTime3(message) ==
    message.transactTimeSeconds
        \o message.transactTimeNanoseconds

DecodeTransactTime3(bytes) ==
    LET transactTimeSeconds == ReadBytes(bytes, 4) IN IF ~transactTimeSeconds.ok THEN Fail ELSE
    LET transactTimeNanoseconds == ReadBytes(transactTimeSeconds.rest, 4) IN IF ~transactTimeNanoseconds.ok THEN Fail ELSE
    Ok([ transactTimeSeconds     |-> transactTimeSeconds.value,
         transactTimeNanoseconds |-> transactTimeNanoseconds.value ], transactTimeNanoseconds.rest)

ZeroTransactTime3 ==
    [ transactTimeSeconds     |-> [i \in 1 .. 4 |-> 0],
      transactTimeNanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime3 ==
    { ZeroTransactTime3 }
        \cup { [ZeroTransactTime3 EXCEPT !.transactTimeSeconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime3 EXCEPT !.transactTimeNanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Mass Cancel Report Message: 39 bytes                              *)
(***************************************************************************)

OrderMassCancelReportMessage ==
    [ partitionId      : Sample(1),
      sequenceNumber   : Sample(4),
      clientOrderId    : Sample(20),
      massCancelStatus : Sample(1),
      rejectCode       : Sample(4),
      transactTime     : TransactTime3,
      orderBook        : Sample(1) ]

EncodeOrderMassCancelReportMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.clientOrderId
        \o message.massCancelStatus
        \o message.rejectCode
        \o EncodeTransactTime3(message.transactTime)
        \o message.orderBook

DecodeOrderMassCancelReportMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sequenceNumber.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET massCancelStatus == ReadBytes(clientOrderId.rest, 1) IN IF ~massCancelStatus.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(massCancelStatus.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime3(rejectCode.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET orderBook == ReadBytes(transactTime.rest, 1) IN IF ~orderBook.ok THEN Fail ELSE
    Ok([ partitionId      |-> partitionId.value,
         sequenceNumber   |-> sequenceNumber.value,
         clientOrderId    |-> clientOrderId.value,
         massCancelStatus |-> massCancelStatus.value,
         rejectCode       |-> rejectCode.value,
         transactTime     |-> transactTime.value,
         orderBook        |-> orderBook.value ], orderBook.rest)

ZeroOrderMassCancelReportMessage ==
    [ partitionId      |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber   |-> [i \in 1 .. 4 |-> 0],
      clientOrderId    |-> [i \in 1 .. 20 |-> 0],
      massCancelStatus |-> [i \in 1 .. 1 |-> 0],
      rejectCode       |-> [i \in 1 .. 4 |-> 0],
      transactTime     |-> ZeroTransactTime3,
      orderBook        |-> [i \in 1 .. 1 |-> 0] ]

(* Order Mass Cancel Report Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelReportMessage ==
    { ZeroOrderMassCancelReportMessage }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime3 }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.orderBook = one] : one \in Sample(1) }

(***************************************************************************)
(* News Message: 1188 bytes                                                *)
(***************************************************************************)

NewsMessage ==
    [ partitionId    : Sample(1),
      sequenceNumber : Sample(4),
      origTime       : Sample(24),
      urgency        : Sample(1),
      headline       : Sample(100),
      text           : Sample(750),
      instruments    : Sample(100),
      underlyings    : Sample(100),
      firmList       : Sample(54),
      userList       : Sample(54) ]

EncodeNewsMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.origTime
        \o message.urgency
        \o message.headline
        \o message.text
        \o message.instruments
        \o message.underlyings
        \o message.firmList
        \o message.userList

DecodeNewsMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET origTime == ReadBytes(sequenceNumber.rest, 24) IN IF ~origTime.ok THEN Fail ELSE
    LET urgency == ReadBytes(origTime.rest, 1) IN IF ~urgency.ok THEN Fail ELSE
    LET headline == ReadBytes(urgency.rest, 100) IN IF ~headline.ok THEN Fail ELSE
    LET text == ReadBytes(headline.rest, 750) IN IF ~text.ok THEN Fail ELSE
    LET instruments == ReadBytes(text.rest, 100) IN IF ~instruments.ok THEN Fail ELSE
    LET underlyings == ReadBytes(instruments.rest, 100) IN IF ~underlyings.ok THEN Fail ELSE
    LET firmList == ReadBytes(underlyings.rest, 54) IN IF ~firmList.ok THEN Fail ELSE
    LET userList == ReadBytes(firmList.rest, 54) IN IF ~userList.ok THEN Fail ELSE
    Ok([ partitionId    |-> partitionId.value,
         sequenceNumber |-> sequenceNumber.value,
         origTime       |-> origTime.value,
         urgency        |-> urgency.value,
         headline       |-> headline.value,
         text           |-> text.value,
         instruments    |-> instruments.value,
         underlyings    |-> underlyings.value,
         firmList       |-> firmList.value,
         userList       |-> userList.value ], userList.rest)

ZeroNewsMessage ==
    [ partitionId    |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      origTime       |-> [i \in 1 .. 24 |-> 0],
      urgency        |-> [i \in 1 .. 1 |-> 0],
      headline       |-> [i \in 1 .. 100 |-> 0],
      text           |-> [i \in 1 .. 750 |-> 0],
      instruments    |-> [i \in 1 .. 100 |-> 0],
      underlyings    |-> [i \in 1 .. 100 |-> 0],
      firmList       |-> [i \in 1 .. 54 |-> 0],
      userList       |-> [i \in 1 .. 54 |-> 0] ]

(* News Message at zero, then each field in turn at the values it is checked at *)
CheckedNewsMessage ==
    { ZeroNewsMessage }
        \cup { [ZeroNewsMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroNewsMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroNewsMessage EXCEPT !.origTime = one] : one \in Sample(24) }
        \cup { [ZeroNewsMessage EXCEPT !.urgency = one] : one \in Sample(1) }
        \cup { [ZeroNewsMessage EXCEPT !.headline = one] : one \in Sample(100) }
        \cup { [ZeroNewsMessage EXCEPT !.text = one] : one \in Sample(750) }
        \cup { [ZeroNewsMessage EXCEPT !.instruments = one] : one \in Sample(100) }
        \cup { [ZeroNewsMessage EXCEPT !.underlyings = one] : one \in Sample(100) }
        \cup { [ZeroNewsMessage EXCEPT !.firmList = one] : one \in Sample(54) }
        \cup { [ZeroNewsMessage EXCEPT !.userList = one] : one \in Sample(54) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime4 ==
    [ transactTimeSeconds     : Sample(4),
      transactTimeNanoseconds : Sample(4) ]

EncodeTransactTime4(message) ==
    message.transactTimeSeconds
        \o message.transactTimeNanoseconds

DecodeTransactTime4(bytes) ==
    LET transactTimeSeconds == ReadBytes(bytes, 4) IN IF ~transactTimeSeconds.ok THEN Fail ELSE
    LET transactTimeNanoseconds == ReadBytes(transactTimeSeconds.rest, 4) IN IF ~transactTimeNanoseconds.ok THEN Fail ELSE
    Ok([ transactTimeSeconds     |-> transactTimeSeconds.value,
         transactTimeNanoseconds |-> transactTimeNanoseconds.value ], transactTimeNanoseconds.rest)

ZeroTransactTime4 ==
    [ transactTimeSeconds     |-> [i \in 1 .. 4 |-> 0],
      transactTimeNanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime4 ==
    { ZeroTransactTime4 }
        \cup { [ZeroTransactTime4 EXCEPT !.transactTimeSeconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime4 EXCEPT !.transactTimeNanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Business Reject Message: 49 bytes                                       *)
(***************************************************************************)

BusinessRejectMessage ==
    [ partitionId    : Sample(1),
      sequenceNumber : Sample(4),
      rejectCode     : Sample(4),
      clientOrderId  : Sample(20),
      orderIdAlpha12 : Sample(12),
      transactTime   : TransactTime4 ]

EncodeBusinessRejectMessage(message) ==
    message.partitionId
        \o message.sequenceNumber
        \o message.rejectCode
        \o message.clientOrderId
        \o message.orderIdAlpha12
        \o EncodeTransactTime4(message.transactTime)

DecodeBusinessRejectMessage(bytes) ==
    LET partitionId == ReadBytes(bytes, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(partitionId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(sequenceNumber.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(rejectCode.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdAlpha12 == ReadBytes(clientOrderId.rest, 12) IN IF ~orderIdAlpha12.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime4(orderIdAlpha12.rest) IN IF ~transactTime.ok THEN Fail ELSE
    Ok([ partitionId    |-> partitionId.value,
         sequenceNumber |-> sequenceNumber.value,
         rejectCode     |-> rejectCode.value,
         clientOrderId  |-> clientOrderId.value,
         orderIdAlpha12 |-> orderIdAlpha12.value,
         transactTime   |-> transactTime.value ], transactTime.rest)

ZeroBusinessRejectMessage ==
    [ partitionId    |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      rejectCode     |-> [i \in 1 .. 4 |-> 0],
      clientOrderId  |-> [i \in 1 .. 20 |-> 0],
      orderIdAlpha12 |-> [i \in 1 .. 12 |-> 0],
      transactTime   |-> ZeroTransactTime4 ]

(* Business Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedBusinessRejectMessage ==
    { ZeroBusinessRejectMessage }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.orderIdAlpha12 = one] : one \in Sample(12) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime4 }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LogonMessageCode == 65  \* "A"
LogonResponseMessageCode == 66  \* "B"
LogoutMessageCode == 53  \* "5"
HeartbeatMessageCode == 48  \* "0"
RejectMessageCode == 51  \* "3"
MissedMessageRequestMessageCode == 77  \* "M"
MissedMessageRequestAckMessageCode == 78  \* "N"
TransmissionCompleteMessageCode == 80  \* "P"
SystemStatusMessageCode == 110  \* "n"
NewOrderMessageCode == 68  \* "D"
OrderCancelRequestMessageCode == 70  \* "F"
OrderMassCancelRequestMessageCode == 113  \* "q"
OrderCancelReplaceRequestMessageCode == 71  \* "G"
NewOrderCrossMessageCode == 67  \* "C"
ExecutionReportMessageCode == 56  \* "8"
OrderCancelRejectMessageCode == 57  \* "9"
OrderMassCancelReportMessageCode == 114  \* "r"
NewsMessageCode == 90  \* "Z"
BusinessRejectMessageCode == 106  \* "j"

Payload ==
    [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogonResponseMessageCode}, body : LogonResponseMessage ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {RejectMessageCode}, body : RejectMessage ]
        \cup [ tag : {MissedMessageRequestMessageCode}, body : MissedMessageRequestMessage ]
        \cup [ tag : {MissedMessageRequestAckMessageCode}, body : MissedMessageRequestAckMessage ]
        \cup [ tag : {TransmissionCompleteMessageCode}, body : TransmissionCompleteMessage ]
        \cup [ tag : {SystemStatusMessageCode}, body : SystemStatusMessage ]
        \cup [ tag : {NewOrderMessageCode}, body : NewOrderMessage ]
        \cup [ tag : {OrderCancelRequestMessageCode}, body : OrderCancelRequestMessage ]
        \cup [ tag : {OrderMassCancelRequestMessageCode}, body : OrderMassCancelRequestMessage ]
        \cup [ tag : {OrderCancelReplaceRequestMessageCode}, body : OrderCancelReplaceRequestMessage ]
        \cup [ tag : {NewOrderCrossMessageCode}, body : NewOrderCrossMessage ]
        \cup [ tag : {ExecutionReportMessageCode}, body : ExecutionReportMessage ]
        \cup [ tag : {OrderCancelRejectMessageCode}, body : OrderCancelRejectMessage ]
        \cup [ tag : {OrderMassCancelReportMessageCode}, body : OrderMassCancelReportMessage ]
        \cup [ tag : {NewsMessageCode}, body : NewsMessage ]
        \cup [ tag : {BusinessRejectMessageCode}, body : BusinessRejectMessage ]

EncodePayload(message) ==
    CASE message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogonResponseMessageCode -> EncodeLogonResponseMessage(message.body)
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = RejectMessageCode -> EncodeRejectMessage(message.body)
      [] message.tag = MissedMessageRequestMessageCode -> EncodeMissedMessageRequestMessage(message.body)
      [] message.tag = MissedMessageRequestAckMessageCode -> EncodeMissedMessageRequestAckMessage(message.body)
      [] message.tag = TransmissionCompleteMessageCode -> EncodeTransmissionCompleteMessage(message.body)
      [] message.tag = SystemStatusMessageCode -> EncodeSystemStatusMessage(message.body)
      [] message.tag = NewOrderMessageCode -> EncodeNewOrderMessage(message.body)
      [] message.tag = OrderCancelRequestMessageCode -> EncodeOrderCancelRequestMessage(message.body)
      [] message.tag = OrderMassCancelRequestMessageCode -> EncodeOrderMassCancelRequestMessage(message.body)
      [] message.tag = OrderCancelReplaceRequestMessageCode -> EncodeOrderCancelReplaceRequestMessage(message.body)
      [] message.tag = NewOrderCrossMessageCode -> EncodeNewOrderCrossMessage(message.body)
      [] message.tag = ExecutionReportMessageCode -> EncodeExecutionReportMessage(message.body)
      [] message.tag = OrderCancelRejectMessageCode -> EncodeOrderCancelRejectMessage(message.body)
      [] message.tag = OrderMassCancelReportMessageCode -> EncodeOrderMassCancelReportMessage(message.body)
      [] message.tag = NewsMessageCode -> EncodeNewsMessage(message.body)
      [] message.tag = BusinessRejectMessageCode -> EncodeBusinessRejectMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogonResponseMessageCode -> DecodeLogonResponseMessage(bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = RejectMessageCode -> DecodeRejectMessage(bytes)
              [] tag = MissedMessageRequestMessageCode -> DecodeMissedMessageRequestMessage(bytes)
              [] tag = MissedMessageRequestAckMessageCode -> DecodeMissedMessageRequestAckMessage(bytes)
              [] tag = TransmissionCompleteMessageCode -> DecodeTransmissionCompleteMessage(bytes)
              [] tag = SystemStatusMessageCode -> DecodeSystemStatusMessage(bytes)
              [] tag = NewOrderMessageCode -> DecodeNewOrderMessage(bytes)
              [] tag = OrderCancelRequestMessageCode -> DecodeOrderCancelRequestMessage(bytes)
              [] tag = OrderMassCancelRequestMessageCode -> DecodeOrderMassCancelRequestMessage(bytes)
              [] tag = OrderCancelReplaceRequestMessageCode -> DecodeOrderCancelReplaceRequestMessage(bytes)
              [] tag = NewOrderCrossMessageCode -> DecodeNewOrderCrossMessage(bytes)
              [] tag = ExecutionReportMessageCode -> DecodeExecutionReportMessage(bytes)
              [] tag = OrderCancelRejectMessageCode -> DecodeOrderCancelRejectMessage(bytes)
              [] tag = OrderMassCancelReportMessageCode -> DecodeOrderMassCancelReportMessage(bytes)
              [] tag = NewsMessageCode -> DecodeNewsMessage(bytes)
              [] tag = BusinessRejectMessageCode -> DecodeBusinessRejectMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogonResponseMessageCode, body |-> one] : one \in CheckedLogonResponseMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> RejectMessageCode, body |-> one] : one \in CheckedRejectMessage }
        \cup { [tag |-> MissedMessageRequestMessageCode, body |-> one] : one \in CheckedMissedMessageRequestMessage }
        \cup { [tag |-> MissedMessageRequestAckMessageCode, body |-> one] : one \in CheckedMissedMessageRequestAckMessage }
        \cup { [tag |-> TransmissionCompleteMessageCode, body |-> one] : one \in CheckedTransmissionCompleteMessage }
        \cup { [tag |-> SystemStatusMessageCode, body |-> one] : one \in CheckedSystemStatusMessage }
        \cup { [tag |-> NewOrderMessageCode, body |-> one] : one \in CheckedNewOrderMessage }
        \cup { [tag |-> OrderCancelRequestMessageCode, body |-> one] : one \in CheckedOrderCancelRequestMessage }
        \cup { [tag |-> OrderMassCancelRequestMessageCode, body |-> one] : one \in CheckedOrderMassCancelRequestMessage }
        \cup { [tag |-> OrderCancelReplaceRequestMessageCode, body |-> one] : one \in CheckedOrderCancelReplaceRequestMessage }
        \cup { [tag |-> NewOrderCrossMessageCode, body |-> one] : one \in CheckedNewOrderCrossMessage }
        \cup { [tag |-> ExecutionReportMessageCode, body |-> one] : one \in CheckedExecutionReportMessage }
        \cup { [tag |-> OrderCancelRejectMessageCode, body |-> one] : one \in CheckedOrderCancelRejectMessage }
        \cup { [tag |-> OrderMassCancelReportMessageCode, body |-> one] : one \in CheckedOrderMassCancelReportMessage }
        \cup { [tag |-> NewsMessageCode, body |-> one] : one \in CheckedNewsMessage }
        \cup { [tag |-> BusinessRejectMessageCode, body |-> one] : one \in CheckedBusinessRejectMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ startOfMessage : Sample(1),
      payload        : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  message.startOfMessage \o EncodeUIntLE(Len(body), 2) \o body

DecodeMessage(bytes) ==
    LET startOfMessage == ReadBytes(bytes, 1) IN IF ~startOfMessage.ok THEN Fail ELSE
    LET length == ReadUIntLE(startOfMessage.rest, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
    IN
    LET messageType == ReadUIntBE(framed, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    IF payload.rest # << >> THEN Fail ELSE
    Ok([ startOfMessage |-> startOfMessage.value,
         payload        |-> payload.value ], beyond)

ZeroMessage ==
    [ startOfMessage |-> [i \in 1 .. 1 |-> 0],
      payload        |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.startOfMessage = one] : one \in Sample(1) }
        \cup { [ZeroMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMessageAll(_)
ReadMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonResponseMessageCode, body |-> ZeroLogonResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> ZeroLogoutMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> ZeroRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MissedMessageRequestMessageCode, body |-> ZeroMissedMessageRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MissedMessageRequestAckMessageCode, body |-> ZeroMissedMessageRequestAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TransmissionCompleteMessageCode, body |-> ZeroTransmissionCompleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemStatusMessageCode, body |-> ZeroSystemStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewOrderMessageCode, body |-> ZeroNewOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRequestMessageCode, body |-> ZeroOrderCancelRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> ZeroOrderMassCancelRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelReplaceRequestMessageCode, body |-> ZeroOrderCancelReplaceRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewOrderCrossMessageCode, body |-> ZeroNewOrderCrossMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> ZeroExecutionReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> ZeroOrderCancelRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> ZeroOrderMassCancelReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> ZeroNewsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BusinessRejectMessageCode, body |-> ZeroBusinessRejectMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ message : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET message == ReadMessageAll(bytes) IN IF ~message.ok THEN Fail ELSE
    Ok([ message |-> message.value ], message.rest)

ZeroPacket ==
    [ message |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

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

(* Every Logon Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonResponseMessage ==
    \A message \in CheckedLogonResponseMessage :
        LET read == DecodeLogonResponseMessage(EncodeLogonResponseMessage(message))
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

(* Every Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRejectMessage ==
    \A message \in CheckedRejectMessage :
        LET read == DecodeRejectMessage(EncodeRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Missed Message Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMissedMessageRequestMessage ==
    \A message \in CheckedMissedMessageRequestMessage :
        LET read == DecodeMissedMessageRequestMessage(EncodeMissedMessageRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Missed Message Request Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMissedMessageRequestAckMessage ==
    \A message \in CheckedMissedMessageRequestAckMessage :
        LET read == DecodeMissedMessageRequestAckMessage(EncodeMissedMessageRequestAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transmission Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTransmissionCompleteMessage ==
    \A message \in CheckedTransmissionCompleteMessage :
        LET read == DecodeTransmissionCompleteMessage(EncodeTransmissionCompleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemStatusMessage ==
    \A message \in CheckedSystemStatusMessage :
        LET read == DecodeSystemStatusMessage(EncodeSystemStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderMessageTail ==
    \A message \in CheckedNewOrderMessageTail :
        LET read == DecodeNewOrderMessageTail(EncodeNewOrderMessageTail(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderMessage ==
    \A message \in CheckedNewOrderMessage :
        LET read == DecodeNewOrderMessage(EncodeNewOrderMessage(message))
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

(* Every Order Cancel Replace Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelReplaceRequestMessage ==
    \A message \in CheckedOrderCancelReplaceRequestMessage :
        LET read == DecodeOrderCancelReplaceRequestMessage(EncodeOrderCancelReplaceRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Cross Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderCrossMessage ==
    \A message \in CheckedNewOrderCrossMessage :
        LET read == DecodeNewOrderCrossMessage(EncodeNewOrderCrossMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime ==
    \A message \in CheckedTransactTime :
        LET read == DecodeTransactTime(EncodeTransactTime(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportMessageTail ==
    \A message \in CheckedExecutionReportMessageTail :
        LET read == DecodeExecutionReportMessageTail(EncodeExecutionReportMessageTail(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportMessage ==
    \A message \in CheckedExecutionReportMessage :
        LET read == DecodeExecutionReportMessage(EncodeExecutionReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime2 ==
    \A message \in CheckedTransactTime2 :
        LET read == DecodeTransactTime2(EncodeTransactTime2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelRejectMessage ==
    \A message \in CheckedOrderCancelRejectMessage :
        LET read == DecodeOrderCancelRejectMessage(EncodeOrderCancelRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime3 ==
    \A message \in CheckedTransactTime3 :
        LET read == DecodeTransactTime3(EncodeTransactTime3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mass Cancel Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelReportMessage ==
    \A message \in CheckedOrderMassCancelReportMessage :
        LET read == DecodeOrderMassCancelReportMessage(EncodeOrderMassCancelReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every News Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewsMessage ==
    \A message \in CheckedNewsMessage :
        LET read == DecodeNewsMessage(EncodeNewsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transact Time decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactTime4 ==
    \A message \in CheckedTransactTime4 :
        LET read == DecodeTransactTime4(EncodeTransactTime4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Business Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBusinessRejectMessage ==
    \A message \in CheckedBusinessRejectMessage :
        LET read == DecodeBusinessRejectMessage(EncodeBusinessRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMessage ==
    \A message \in CheckedMessage :
        LET read == DecodeMessage(EncodeMessage(message))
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

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 2, 3)) = Len(bytes) - 3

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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ compId          |-> Placed(1, 6),
                     password        |-> Placed(7, 25),
                     newPassword     |-> Placed(32, 25),
                     protocolVersion |-> Placed(57, 4) ],
         sent  |-> Placed(1, 60) ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonResponseMessage ==
    << [ value |-> [ rejectCode     |-> Placed(1, 4),
                     passwordExpiry |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Logon Response Message writes every byte where the model places it, and reads it from there *)
LayoutLogonResponseMessage ==
    \A at \in DOMAIN LaidLogonResponseMessage :
        LET laid == LaidLogonResponseMessage[at]
            read == DecodeLogonResponseMessage(laid.sent)
        IN  /\ EncodeLogonResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ reason |-> Placed(1, 20) ],
         sent  |-> Placed(1, 20) ] >>

(* Logout Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutMessage ==
    \A at \in DOMAIN LaidLogoutMessage :
        LET laid == LaidLogoutMessage[at]
            read == DecodeLogoutMessage(laid.sent)
        IN  /\ EncodeLogoutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectMessage ==
    << [ value |-> [ rejectCode    |-> Placed(1, 4),
                     rejectReason  |-> Placed(5, 30),
                     messageType   |-> Placed(35, 1),
                     clientOrderId |-> Placed(36, 20) ],
         sent  |-> Placed(1, 55) ] >>

(* Reject Message writes every byte where the model places it, and reads it from there *)
LayoutRejectMessage ==
    \A at \in DOMAIN LaidRejectMessage :
        LET laid == LaidRejectMessage[at]
            read == DecodeRejectMessage(laid.sent)
        IN  /\ EncodeRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Missed Message Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMissedMessageRequestMessage ==
    << [ value |-> [ partitionId    |-> Placed(1, 1),
                     sequenceNumber |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Missed Message Request Message writes every byte where the model places it, and reads it from there *)
LayoutMissedMessageRequestMessage ==
    \A at \in DOMAIN LaidMissedMessageRequestMessage :
        LET laid == LaidMissedMessageRequestMessage[at]
            read == DecodeMissedMessageRequestMessage(laid.sent)
        IN  /\ EncodeMissedMessageRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Missed Message Request Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMissedMessageRequestAckMessage ==
    << [ value |-> [ missedMessageStatus |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Missed Message Request Ack Message writes every byte where the model places it, and reads it from there *)
LayoutMissedMessageRequestAckMessage ==
    \A at \in DOMAIN LaidMissedMessageRequestAckMessage :
        LET laid == LaidMissedMessageRequestAckMessage[at]
            read == DecodeMissedMessageRequestAckMessage(laid.sent)
        IN  /\ EncodeMissedMessageRequestAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transmission Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTransmissionCompleteMessage ==
    << [ value |-> [ transmissionStatus |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Transmission Complete Message writes every byte where the model places it, and reads it from there *)
LayoutTransmissionCompleteMessage ==
    \A at \in DOMAIN LaidTransmissionCompleteMessage :
        LET laid == LaidTransmissionCompleteMessage[at]
            read == DecodeTransmissionCompleteMessage(laid.sent)
        IN  /\ EncodeTransmissionCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemStatusMessage ==
    << [ value |-> [ partitionId  |-> Placed(1, 1),
                     systemStatus |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* System Status Message writes every byte where the model places it, and reads it from there *)
LayoutSystemStatusMessage ==
    \A at \in DOMAIN LaidSystemStatusMessage :
        LET laid == LaidSystemStatusMessage[at]
            read == DecodeSystemStatusMessage(laid.sent)
        IN  /\ EncodeSystemStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderMessageTail ==
    << [ value |-> [ selfTradePreventionKey |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* New Order Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderMessageTail ==
    \A at \in DOMAIN LaidNewOrderMessageTail :
        LET laid == LaidNewOrderMessageTail[at]
            read == DecodeNewOrderMessageTail(laid.sent)
        IN  /\ EncodeNewOrderMessageTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderMessage ==
    LET first ==
            [ clientOrderId        |-> Placed(1, 20),
              securityId           |-> Placed(21, 4),
              traderMnemonic       |-> Placed(25, 17),
              account              |-> Placed(42, 10),
              orderType            |-> Placed(52, 1),
              timeInForce          |-> Placed(53, 1),
              expireTime           |-> Placed(54, 17),
              side                 |-> Placed(71, 1),
              orderQuantity        |-> Placed(72, 4),
              displayQuantity      |-> Placed(76, 4),
              minimumQuantity      |-> Placed(80, 4),
              limitPrice           |-> Placed(84, 8),
              stopPrice            |-> Placed(92, 8),
              capacity             |-> Placed(100, 1),
              cancelOnDisconnect   |-> Placed(101, 1),
              orderBook            |-> Placed(102, 1),
              executionInstruction |-> Placed(103, 1),
              orderSubType         |-> Placed(104, 1),
              newOrderMessageTail  |-> [there |-> TRUE, value |-> LaidNewOrderMessageTail[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 104) \o LaidNewOrderMessageTail[1].sent ],
       [ value |-> [first EXCEPT !.newOrderMessageTail = WithoutNewOrderMessageTail],
         sent  |-> Placed(1, 104) ] >>

(* New Order Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderMessage ==
    \A at \in DOMAIN LaidNewOrderMessage :
        LET laid == LaidNewOrderMessage[at]
            read == DecodeNewOrderMessage(laid.sent)
        IN  /\ EncodeNewOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRequestMessage ==
    << [ value |-> [ clientOrderId     |-> Placed(1, 20),
                     origClientOrderId |-> Placed(21, 20),
                     orderIdAlpha12    |-> Placed(41, 12),
                     securityId        |-> Placed(53, 4),
                     traderMnemonic    |-> Placed(57, 17),
                     side              |-> Placed(74, 1),
                     orderBook         |-> Placed(75, 1) ],
         sent  |-> Placed(1, 75) ] >>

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
    << [ value |-> [ clientOrderId         |-> Placed(1, 20),
                     massCancelRequestType |-> Placed(21, 1),
                     securityId            |-> Placed(22, 4),
                     segment               |-> Placed(26, 6),
                     orderSubType          |-> Placed(32, 1),
                     orderBook             |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Order Mass Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelRequestMessage ==
    \A at \in DOMAIN LaidOrderMassCancelRequestMessage :
        LET laid == LaidOrderMassCancelRequestMessage[at]
            read == DecodeOrderMassCancelRequestMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Replace Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelReplaceRequestMessage ==
    << [ value |-> [ clientOrderId         |-> Placed(1, 20),
                     originalClientOrderId |-> Placed(21, 20),
                     orderIdString12       |-> Placed(41, 12),
                     securityId            |-> Placed(53, 4),
                     traderMnemonic        |-> Placed(57, 17),
                     account               |-> Placed(74, 10),
                     orderType             |-> Placed(84, 1),
                     timeInForce           |-> Placed(85, 1),
                     expireTime            |-> Placed(86, 17),
                     side                  |-> Placed(103, 1),
                     orderQuantity         |-> Placed(104, 4),
                     displayQuantity       |-> Placed(108, 4),
                     minimumQuantity       |-> Placed(112, 4),
                     limitPrice            |-> Placed(116, 8),
                     stopPrice             |-> Placed(124, 8),
                     orderBook             |-> Placed(132, 1) ],
         sent  |-> Placed(1, 132) ] >>

(* Order Cancel Replace Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelReplaceRequestMessage ==
    \A at \in DOMAIN LaidOrderCancelReplaceRequestMessage :
        LET laid == LaidOrderCancelReplaceRequestMessage[at]
            read == DecodeOrderCancelReplaceRequestMessage(laid.sent)
        IN  /\ EncodeOrderCancelReplaceRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Cross Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderCrossMessage ==
    << [ value |-> [ crossId                |-> Placed(1, 20),
                     crossType              |-> Placed(21, 1),
                     buySideClientOrderId   |-> Placed(22, 20),
                     buySideCapacity        |-> Placed(42, 1),
                     buySideTraderMnemonic  |-> Placed(43, 17),
                     buySideAccount         |-> Placed(60, 10),
                     sellSideClientOrderId  |-> Placed(70, 20),
                     sellSideCapacity       |-> Placed(90, 1),
                     sellSideTraderMnemonic |-> Placed(91, 17),
                     sellSideAccount        |-> Placed(108, 10),
                     securityId             |-> Placed(118, 4),
                     orderType              |-> Placed(122, 1),
                     timeInForce            |-> Placed(123, 1),
                     limitPrice             |-> Placed(124, 8),
                     orderQuantity          |-> Placed(132, 4) ],
         sent  |-> Placed(1, 135) ] >>

(* New Order Cross Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderCrossMessage ==
    \A at \in DOMAIN LaidNewOrderCrossMessage :
        LET laid == LaidNewOrderCrossMessage[at]
            read == DecodeNewOrderCrossMessage(laid.sent)
        IN  /\ EncodeNewOrderCrossMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime ==
    << [ value |-> [ transactTimeSeconds     |-> Placed(1, 4),
                     transactTimeNanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime ==
    \A at \in DOMAIN LaidTransactTime :
        LET laid == LaidTransactTime[at]
            read == DecodeTransactTime(laid.sent)
        IN  /\ EncodeTransactTime(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportMessageTail ==
    << [ value |-> [ selfTradePreventionKey |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Execution Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportMessageTail ==
    \A at \in DOMAIN LaidExecutionReportMessageTail :
        LET laid == LaidExecutionReportMessageTail[at]
            read == DecodeExecutionReportMessageTail(laid.sent)
        IN  /\ EncodeExecutionReportMessageTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportMessage ==
    LET first ==
            [ partitionId                |-> Placed(1, 1),
              sequenceNumber             |-> Placed(2, 4),
              executionId                |-> Placed(6, 21),
              clientOrderId              |-> Placed(27, 20),
              orderIdAlpha12             |-> Placed(47, 12),
              executionType              |-> Placed(59, 1),
              orderStatus                |-> Placed(60, 1),
              rejectCode                 |-> Placed(61, 4),
              executedPrice              |-> Placed(65, 8),
              executedQuantity           |-> Placed(73, 4),
              leavesQuantity             |-> Placed(77, 4),
              workingIndicator           |-> Placed(81, 1),
              securityId                 |-> Placed(82, 4),
              side                       |-> Placed(86, 1),
              traderMnemonic             |-> Placed(87, 17),
              account                    |-> Placed(104, 10),
              isMarketOpsRequest         |-> Placed(114, 1),
              transactTime               |-> LaidTransactTime[1].value,
              orderBook                  |-> Placed(123, 1),
              executionInstruction       |-> Placed(124, 1),
              crossId                    |-> Placed(125, 20),
              crossType                  |-> Placed(145, 1),
              displayQuantity            |-> Placed(146, 4),
              publicOrderId              |-> Placed(150, 12),
              indicatorFlags             |-> Placed(162, 1),
              liquidityIndicator         |-> Placed(163, 1),
              typeOfTrade                |-> Placed(164, 1),
              executionReportMessageTail |-> [there |-> TRUE, value |-> LaidExecutionReportMessageTail[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 114) \o LaidTransactTime[1].sent \o Placed(123, 42) \o LaidExecutionReportMessageTail[1].sent ],
       [ value |-> [first EXCEPT !.executionReportMessageTail = WithoutExecutionReportMessageTail],
         sent  |-> Placed(1, 114) \o LaidTransactTime[1].sent \o Placed(123, 42) ] >>

(* Execution Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportMessage ==
    \A at \in DOMAIN LaidExecutionReportMessage :
        LET laid == LaidExecutionReportMessage[at]
            read == DecodeExecutionReportMessage(laid.sent)
        IN  /\ EncodeExecutionReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime2 ==
    << [ value |-> [ transactTimeSeconds     |-> Placed(1, 4),
                     transactTimeNanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime2 ==
    \A at \in DOMAIN LaidTransactTime2 :
        LET laid == LaidTransactTime2[at]
            read == DecodeTransactTime2(laid.sent)
        IN  /\ EncodeTransactTime2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRejectMessage ==
    << [ value |-> [ partitionId    |-> Placed(1, 1),
                     sequenceNumber |-> Placed(2, 4),
                     clientOrderId  |-> Placed(6, 20),
                     orderIdAlpha12 |-> Placed(26, 12),
                     transactTime   |-> LaidTransactTime2[1].value,
                     rejectCode     |-> Placed(46, 4),
                     orderBook      |-> Placed(50, 1) ],
         sent  |-> Placed(1, 37) \o LaidTransactTime2[1].sent \o Placed(46, 5) ] >>

(* Order Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRejectMessage ==
    \A at \in DOMAIN LaidOrderCancelRejectMessage :
        LET laid == LaidOrderCancelRejectMessage[at]
            read == DecodeOrderCancelRejectMessage(laid.sent)
        IN  /\ EncodeOrderCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime3 ==
    << [ value |-> [ transactTimeSeconds     |-> Placed(1, 4),
                     transactTimeNanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime3 ==
    \A at \in DOMAIN LaidTransactTime3 :
        LET laid == LaidTransactTime3[at]
            read == DecodeTransactTime3(laid.sent)
        IN  /\ EncodeTransactTime3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelReportMessage ==
    << [ value |-> [ partitionId      |-> Placed(1, 1),
                     sequenceNumber   |-> Placed(2, 4),
                     clientOrderId    |-> Placed(6, 20),
                     massCancelStatus |-> Placed(26, 1),
                     rejectCode       |-> Placed(27, 4),
                     transactTime     |-> LaidTransactTime3[1].value,
                     orderBook        |-> Placed(39, 1) ],
         sent  |-> Placed(1, 30) \o LaidTransactTime3[1].sent \o Placed(39, 1) ] >>

(* Order Mass Cancel Report Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelReportMessage ==
    \A at \in DOMAIN LaidOrderMassCancelReportMessage :
        LET laid == LaidOrderMassCancelReportMessage[at]
            read == DecodeOrderMassCancelReportMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsMessage ==
    LET first ==
            [ partitionId    |-> Placed(1, 1),
              sequenceNumber |-> Placed(2, 4),
              origTime       |-> Placed(6, 24),
              urgency        |-> Placed(30, 1),
              headline       |-> Placed(31, 100),
              text           |-> Placed(131, 750),
              instruments    |-> Placed(881, 100),
              underlyings    |-> Placed(981, 100),
              firmList       |-> Placed(1081, 54),
              userList       |-> Placed(1135, 54) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1188) ],
       [ value |-> [first EXCEPT !.partitionId = Paged(1, 1), !.sequenceNumber = Paged(2, 4), !.origTime = Paged(6, 24), !.urgency = Paged(30, 1), !.headline = Paged(31, 100), !.text = Paged(131, 750), !.instruments = Paged(881, 100), !.underlyings = Paged(981, 100), !.firmList = Paged(1081, 54), !.userList = Paged(1135, 54)],
         sent  |-> Paged(1, 1188) ] >>

(* News Message writes every byte where the model places it, and reads it from there *)
LayoutNewsMessage ==
    \A at \in DOMAIN LaidNewsMessage :
        LET laid == LaidNewsMessage[at]
            read == DecodeNewsMessage(laid.sent)
        IN  /\ EncodeNewsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime4 ==
    << [ value |-> [ transactTimeSeconds     |-> Placed(1, 4),
                     transactTimeNanoseconds |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Transact Time writes every byte where the model places it, and reads it from there *)
LayoutTransactTime4 ==
    \A at \in DOMAIN LaidTransactTime4 :
        LET laid == LaidTransactTime4[at]
            read == DecodeTransactTime4(laid.sent)
        IN  /\ EncodeTransactTime4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Business Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBusinessRejectMessage ==
    << [ value |-> [ partitionId    |-> Placed(1, 1),
                     sequenceNumber |-> Placed(2, 4),
                     rejectCode     |-> Placed(6, 4),
                     clientOrderId  |-> Placed(10, 20),
                     orderIdAlpha12 |-> Placed(30, 12),
                     transactTime   |-> LaidTransactTime4[1].value ],
         sent  |-> Placed(1, 41) \o LaidTransactTime4[1].sent ] >>

(* Business Reject Message writes every byte where the model places it, and reads it from there *)
LayoutBusinessRejectMessage ==
    \A at \in DOMAIN LaidBusinessRejectMessage :
        LET laid == LaidBusinessRejectMessage[at]
            read == DecodeBusinessRejectMessage(laid.sent)
        IN  /\ EncodeBusinessRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ startOfMessage |-> Placed(1, 1),
              payload        |-> [tag |-> LogonMessageCode, body |-> LaidLogonMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o <<61, 0, 65>> \o LaidLogonMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonResponseMessageCode, body |-> LaidLogonResponseMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<9, 0, 66>> \o LaidLogonResponseMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<21, 0, 53>> \o LaidLogoutMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o <<1, 0, 48>> ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> LaidRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<56, 0, 51>> \o LaidRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MissedMessageRequestMessageCode, body |-> LaidMissedMessageRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<6, 0, 77>> \o LaidMissedMessageRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MissedMessageRequestAckMessageCode, body |-> LaidMissedMessageRequestAckMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<2, 0, 78>> \o LaidMissedMessageRequestAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TransmissionCompleteMessageCode, body |-> LaidTransmissionCompleteMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<2, 0, 80>> \o LaidTransmissionCompleteMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SystemStatusMessageCode, body |-> LaidSystemStatusMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<3, 0, 110>> \o LaidSystemStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderMessageCode, body |-> LaidNewOrderMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<117, 0, 68>> \o LaidNewOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRequestMessageCode, body |-> LaidOrderCancelRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<76, 0, 70>> \o LaidOrderCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelRequestMessageCode, body |-> LaidOrderMassCancelRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<34, 0, 113>> \o LaidOrderMassCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelReplaceRequestMessageCode, body |-> LaidOrderCancelReplaceRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<133, 0, 71>> \o LaidOrderCancelReplaceRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOrderCrossMessageCode, body |-> LaidNewOrderCrossMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<136, 0, 67>> \o LaidNewOrderCrossMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> LaidExecutionReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<177, 0, 56>> \o LaidExecutionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> LaidOrderCancelRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<51, 0, 57>> \o LaidOrderCancelRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> LaidOrderMassCancelReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<40, 0, 114>> \o LaidOrderMassCancelReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> LaidNewsMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<165, 4, 90>> \o LaidNewsMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BusinessRejectMessageCode, body |-> LaidBusinessRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<50, 0, 106>> \o LaidBusinessRejectMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ message |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

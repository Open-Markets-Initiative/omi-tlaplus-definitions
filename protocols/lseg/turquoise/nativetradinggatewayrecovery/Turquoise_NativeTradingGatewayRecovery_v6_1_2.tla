----------- MODULE Turquoise_NativeTradingGatewayRecovery_v6_1_2 -----------
(***************************************************************************)
(* London Stock Exchange Native Trading Gateway Recovery v6.1.2            *)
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
(* Logon Message: 76 bytes                                                 *)
(***************************************************************************)

LogonMessage ==
    [ compId         : Sample(25),
      password       : Sample(25),
      newPassword    : Sample(25),
      messageVersion : Sample(1) ]

EncodeLogonMessage(message) ==
    message.compId
        \o message.password
        \o message.newPassword
        \o message.messageVersion

DecodeLogonMessage(bytes) ==
    LET compId == ReadBytes(bytes, 25) IN IF ~compId.ok THEN Fail ELSE
    LET password == ReadBytes(compId.rest, 25) IN IF ~password.ok THEN Fail ELSE
    LET newPassword == ReadBytes(password.rest, 25) IN IF ~newPassword.ok THEN Fail ELSE
    LET messageVersion == ReadBytes(newPassword.rest, 1) IN IF ~messageVersion.ok THEN Fail ELSE
    Ok([ compId         |-> compId.value,
         password       |-> password.value,
         newPassword    |-> newPassword.value,
         messageVersion |-> messageVersion.value ], messageVersion.rest)

ZeroLogonMessage ==
    [ compId         |-> [i \in 1 .. 25 |-> 0],
      password       |-> [i \in 1 .. 25 |-> 0],
      newPassword    |-> [i \in 1 .. 25 |-> 0],
      messageVersion |-> [i \in 1 .. 1 |-> 0] ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.compId = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.password = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.newPassword = one] : one \in Sample(25) }
        \cup { [ZeroLogonMessage EXCEPT !.messageVersion = one] : one \in Sample(1) }

(***************************************************************************)
(* Logon Reply Message: 34 bytes                                           *)
(***************************************************************************)

LogonReplyMessage ==
    [ rejectCode             : Sample(4),
      passwordExpiryDayCount : Sample(30) ]

EncodeLogonReplyMessage(message) ==
    message.rejectCode
        \o message.passwordExpiryDayCount

DecodeLogonReplyMessage(bytes) ==
    LET rejectCode == ReadBytes(bytes, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET passwordExpiryDayCount == ReadBytes(rejectCode.rest, 30) IN IF ~passwordExpiryDayCount.ok THEN Fail ELSE
    Ok([ rejectCode             |-> rejectCode.value,
         passwordExpiryDayCount |-> passwordExpiryDayCount.value ], passwordExpiryDayCount.rest)

ZeroLogonReplyMessage ==
    [ rejectCode             |-> [i \in 1 .. 4 |-> 0],
      passwordExpiryDayCount |-> [i \in 1 .. 30 |-> 0] ]

(* Logon Reply Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonReplyMessage ==
    { ZeroLogonReplyMessage }
        \cup { [ZeroLogonReplyMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroLogonReplyMessage EXCEPT !.passwordExpiryDayCount = one] : one \in Sample(30) }

(***************************************************************************)
(* Logout Message: 20 bytes                                                *)
(***************************************************************************)

LogoutMessage ==
    [ logoutReason : Sample(20) ]

EncodeLogoutMessage(message) ==
    message.logoutReason

DecodeLogoutMessage(bytes) ==
    LET logoutReason == ReadBytes(bytes, 20) IN IF ~logoutReason.ok THEN Fail ELSE
    Ok([ logoutReason |-> logoutReason.value ], logoutReason.rest)

ZeroLogoutMessage ==
    [ logoutReason |-> [i \in 1 .. 20 |-> 0] ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.logoutReason = one] : one \in Sample(20) }

(***************************************************************************)
(* Missed Message Request Message: 5 bytes                                 *)
(***************************************************************************)

MissedMessageRequestMessage ==
    [ appId         : Sample(1),
      lastMsgSeqNum : Sample(4) ]

EncodeMissedMessageRequestMessage(message) ==
    message.appId
        \o message.lastMsgSeqNum

DecodeMissedMessageRequestMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET lastMsgSeqNum == ReadBytes(appId.rest, 4) IN IF ~lastMsgSeqNum.ok THEN Fail ELSE
    Ok([ appId         |-> appId.value,
         lastMsgSeqNum |-> lastMsgSeqNum.value ], lastMsgSeqNum.rest)

ZeroMissedMessageRequestMessage ==
    [ appId         |-> [i \in 1 .. 1 |-> 0],
      lastMsgSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Missed Message Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMissedMessageRequestMessage ==
    { ZeroMissedMessageRequestMessage }
        \cup { [ZeroMissedMessageRequestMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroMissedMessageRequestMessage EXCEPT !.lastMsgSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Missed Message Request Ack Message: 1 bytes                             *)
(***************************************************************************)

MissedMessageRequestAckMessage ==
    [ missedMessageRequestAckResponseType : Sample(1) ]

EncodeMissedMessageRequestAckMessage(message) ==
    message.missedMessageRequestAckResponseType

DecodeMissedMessageRequestAckMessage(bytes) ==
    LET missedMessageRequestAckResponseType == ReadBytes(bytes, 1) IN IF ~missedMessageRequestAckResponseType.ok THEN Fail ELSE
    Ok([ missedMessageRequestAckResponseType |-> missedMessageRequestAckResponseType.value ], missedMessageRequestAckResponseType.rest)

ZeroMissedMessageRequestAckMessage ==
    [ missedMessageRequestAckResponseType |-> [i \in 1 .. 1 |-> 0] ]

(* Missed Message Request Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedMissedMessageRequestAckMessage ==
    { ZeroMissedMessageRequestAckMessage }
        \cup { [ZeroMissedMessageRequestAckMessage EXCEPT !.missedMessageRequestAckResponseType = one] : one \in Sample(1) }

(***************************************************************************)
(* Missed Message Report Message: 1 bytes                                  *)
(***************************************************************************)

MissedMessageReportMessage ==
    [ missedMessageReportResponseType : Sample(1) ]

EncodeMissedMessageReportMessage(message) ==
    message.missedMessageReportResponseType

DecodeMissedMessageReportMessage(bytes) ==
    LET missedMessageReportResponseType == ReadBytes(bytes, 1) IN IF ~missedMessageReportResponseType.ok THEN Fail ELSE
    Ok([ missedMessageReportResponseType |-> missedMessageReportResponseType.value ], missedMessageReportResponseType.rest)

ZeroMissedMessageReportMessage ==
    [ missedMessageReportResponseType |-> [i \in 1 .. 1 |-> 0] ]

(* Missed Message Report Message at zero, then each field in turn at the values it is checked at *)
CheckedMissedMessageReportMessage ==
    { ZeroMissedMessageReportMessage }
        \cup { [ZeroMissedMessageReportMessage EXCEPT !.missedMessageReportResponseType = one] : one \in Sample(1) }

(***************************************************************************)
(* Reject Message: 55 bytes                                                *)
(***************************************************************************)

RejectMessage ==
    [ rejectCode          : Sample(4),
      rejectReason        : Sample(30),
      rejectedMessageType : Sample(1),
      clientOrderId       : Sample(20) ]

EncodeRejectMessage(message) ==
    message.rejectCode
        \o message.rejectReason
        \o message.rejectedMessageType
        \o message.clientOrderId

DecodeRejectMessage(bytes) ==
    LET rejectCode == ReadBytes(bytes, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(rejectCode.rest, 30) IN IF ~rejectReason.ok THEN Fail ELSE
    LET rejectedMessageType == ReadBytes(rejectReason.rest, 1) IN IF ~rejectedMessageType.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(rejectedMessageType.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    Ok([ rejectCode          |-> rejectCode.value,
         rejectReason        |-> rejectReason.value,
         rejectedMessageType |-> rejectedMessageType.value,
         clientOrderId       |-> clientOrderId.value ], clientOrderId.rest)

ZeroRejectMessage ==
    [ rejectCode          |-> [i \in 1 .. 4 |-> 0],
      rejectReason        |-> [i \in 1 .. 30 |-> 0],
      rejectedMessageType |-> [i \in 1 .. 1 |-> 0],
      clientOrderId       |-> [i \in 1 .. 20 |-> 0] ]

(* Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectMessage ==
    { ZeroRejectMessage }
        \cup { [ZeroRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectReason = one] : one \in Sample(30) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectedMessageType = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }

(***************************************************************************)
(* System Status Message: 2 bytes                                          *)
(***************************************************************************)

SystemStatusMessage ==
    [ appId     : Sample(1),
      appStatus : Sample(1) ]

EncodeSystemStatusMessage(message) ==
    message.appId
        \o message.appStatus

DecodeSystemStatusMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET appStatus == ReadBytes(appId.rest, 1) IN IF ~appStatus.ok THEN Fail ELSE
    Ok([ appId     |-> appId.value,
         appStatus |-> appStatus.value ], appStatus.rest)

ZeroSystemStatusMessage ==
    [ appId     |-> [i \in 1 .. 1 |-> 0],
      appStatus |-> [i \in 1 .. 1 |-> 0] ]

(* System Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemStatusMessage ==
    { ZeroSystemStatusMessage }
        \cup { [ZeroSystemStatusMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroSystemStatusMessage EXCEPT !.appStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime ==
    { ZeroTransactTime }
        \cup { [ZeroTransactTime EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Execution Report Message: 179 bytes                                     *)
(***************************************************************************)

ExecutionReportMessage ==
    [ appId                   : Sample(1),
      sequenceNo              : Sample(4),
      executionId             : Sample(12),
      clientOrderId           : Sample(20),
      orderId                 : Sample(12),
      execType                : Sample(1),
      executionReportRefId    : Sample(12),
      orderStatus             : Sample(1),
      orderRejectCode         : Sample(4),
      executedPrice           : Sample(8),
      executedQty             : Sample(4),
      leavesQty               : Sample(4),
      waiverFlags             : Sample(1),
      displayQty              : Sample(4),
      commonSymbol            : Sample(8),
      side                    : Sample(1),
      secondaryOrderId        : Sample(8),
      counterparty            : Sample(11),
      tradeLiquidityIndicator : Sample(1),
      tradeMatchId            : Sample(8),
      transactTime            : TransactTime,
      targetBook              : Sample(1),
      typeOfTrade             : Sample(1),
      capacity                : Sample(1),
      reserved1               : Sample(1),
      publicOrderId           : Sample(12),
      minimumQuantity         : Sample(4),
      reputationalScore       : Sample(1),
      lastMarket              : Sample(1),
      pegPriceType            : Sample(1),
      ownerType               : Sample(1),
      waiverFlags2            : Sample(1),
      reserved21              : Sample(21) ]

EncodeExecutionReportMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.executionId
        \o message.clientOrderId
        \o message.orderId
        \o message.execType
        \o message.executionReportRefId
        \o message.orderStatus
        \o message.orderRejectCode
        \o message.executedPrice
        \o message.executedQty
        \o message.leavesQty
        \o message.waiverFlags
        \o message.displayQty
        \o message.commonSymbol
        \o message.side
        \o message.secondaryOrderId
        \o message.counterparty
        \o message.tradeLiquidityIndicator
        \o message.tradeMatchId
        \o EncodeTransactTime(message.transactTime)
        \o message.targetBook
        \o message.typeOfTrade
        \o message.capacity
        \o message.reserved1
        \o message.publicOrderId
        \o message.minimumQuantity
        \o message.reputationalScore
        \o message.lastMarket
        \o message.pegPriceType
        \o message.ownerType
        \o message.waiverFlags2
        \o message.reserved21

DecodeExecutionReportMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET executionId == ReadBytes(sequenceNo.rest, 12) IN IF ~executionId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(executionId.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET execType == ReadBytes(orderId.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET executionReportRefId == ReadBytes(execType.rest, 12) IN IF ~executionReportRefId.ok THEN Fail ELSE
    LET orderStatus == ReadBytes(executionReportRefId.rest, 1) IN IF ~orderStatus.ok THEN Fail ELSE
    LET orderRejectCode == ReadBytes(orderStatus.rest, 4) IN IF ~orderRejectCode.ok THEN Fail ELSE
    LET executedPrice == ReadBytes(orderRejectCode.rest, 8) IN IF ~executedPrice.ok THEN Fail ELSE
    LET executedQty == ReadBytes(executedPrice.rest, 4) IN IF ~executedQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(executedQty.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET waiverFlags == ReadBytes(leavesQty.rest, 1) IN IF ~waiverFlags.ok THEN Fail ELSE
    LET displayQty == ReadBytes(waiverFlags.rest, 4) IN IF ~displayQty.ok THEN Fail ELSE
    LET commonSymbol == ReadBytes(displayQty.rest, 8) IN IF ~commonSymbol.ok THEN Fail ELSE
    LET side == ReadBytes(commonSymbol.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(side.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET counterparty == ReadBytes(secondaryOrderId.rest, 11) IN IF ~counterparty.ok THEN Fail ELSE
    LET tradeLiquidityIndicator == ReadBytes(counterparty.rest, 1) IN IF ~tradeLiquidityIndicator.ok THEN Fail ELSE
    LET tradeMatchId == ReadBytes(tradeLiquidityIndicator.rest, 8) IN IF ~tradeMatchId.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime(tradeMatchId.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET targetBook == ReadBytes(transactTime.rest, 1) IN IF ~targetBook.ok THEN Fail ELSE
    LET typeOfTrade == ReadBytes(targetBook.rest, 1) IN IF ~typeOfTrade.ok THEN Fail ELSE
    LET capacity == ReadBytes(typeOfTrade.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(capacity.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET publicOrderId == ReadBytes(reserved1.rest, 12) IN IF ~publicOrderId.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(publicOrderId.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET reputationalScore == ReadBytes(minimumQuantity.rest, 1) IN IF ~reputationalScore.ok THEN Fail ELSE
    LET lastMarket == ReadBytes(reputationalScore.rest, 1) IN IF ~lastMarket.ok THEN Fail ELSE
    LET pegPriceType == ReadBytes(lastMarket.rest, 1) IN IF ~pegPriceType.ok THEN Fail ELSE
    LET ownerType == ReadBytes(pegPriceType.rest, 1) IN IF ~ownerType.ok THEN Fail ELSE
    LET waiverFlags2 == ReadBytes(ownerType.rest, 1) IN IF ~waiverFlags2.ok THEN Fail ELSE
    LET reserved21 == ReadBytes(waiverFlags2.rest, 21) IN IF ~reserved21.ok THEN Fail ELSE
    Ok([ appId                   |-> appId.value,
         sequenceNo              |-> sequenceNo.value,
         executionId             |-> executionId.value,
         clientOrderId           |-> clientOrderId.value,
         orderId                 |-> orderId.value,
         execType                |-> execType.value,
         executionReportRefId    |-> executionReportRefId.value,
         orderStatus             |-> orderStatus.value,
         orderRejectCode         |-> orderRejectCode.value,
         executedPrice           |-> executedPrice.value,
         executedQty             |-> executedQty.value,
         leavesQty               |-> leavesQty.value,
         waiverFlags             |-> waiverFlags.value,
         displayQty              |-> displayQty.value,
         commonSymbol            |-> commonSymbol.value,
         side                    |-> side.value,
         secondaryOrderId        |-> secondaryOrderId.value,
         counterparty            |-> counterparty.value,
         tradeLiquidityIndicator |-> tradeLiquidityIndicator.value,
         tradeMatchId            |-> tradeMatchId.value,
         transactTime            |-> transactTime.value,
         targetBook              |-> targetBook.value,
         typeOfTrade             |-> typeOfTrade.value,
         capacity                |-> capacity.value,
         reserved1               |-> reserved1.value,
         publicOrderId           |-> publicOrderId.value,
         minimumQuantity         |-> minimumQuantity.value,
         reputationalScore       |-> reputationalScore.value,
         lastMarket              |-> lastMarket.value,
         pegPriceType            |-> pegPriceType.value,
         ownerType               |-> ownerType.value,
         waiverFlags2            |-> waiverFlags2.value,
         reserved21              |-> reserved21.value ], reserved21.rest)

ZeroExecutionReportMessage ==
    [ appId                   |-> [i \in 1 .. 1 |-> 0],
      sequenceNo              |-> [i \in 1 .. 4 |-> 0],
      executionId             |-> [i \in 1 .. 12 |-> 0],
      clientOrderId           |-> [i \in 1 .. 20 |-> 0],
      orderId                 |-> [i \in 1 .. 12 |-> 0],
      execType                |-> [i \in 1 .. 1 |-> 0],
      executionReportRefId    |-> [i \in 1 .. 12 |-> 0],
      orderStatus             |-> [i \in 1 .. 1 |-> 0],
      orderRejectCode         |-> [i \in 1 .. 4 |-> 0],
      executedPrice           |-> [i \in 1 .. 8 |-> 0],
      executedQty             |-> [i \in 1 .. 4 |-> 0],
      leavesQty               |-> [i \in 1 .. 4 |-> 0],
      waiverFlags             |-> [i \in 1 .. 1 |-> 0],
      displayQty              |-> [i \in 1 .. 4 |-> 0],
      commonSymbol            |-> [i \in 1 .. 8 |-> 0],
      side                    |-> [i \in 1 .. 1 |-> 0],
      secondaryOrderId        |-> [i \in 1 .. 8 |-> 0],
      counterparty            |-> [i \in 1 .. 11 |-> 0],
      tradeLiquidityIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeMatchId            |-> [i \in 1 .. 8 |-> 0],
      transactTime            |-> ZeroTransactTime,
      targetBook              |-> [i \in 1 .. 1 |-> 0],
      typeOfTrade             |-> [i \in 1 .. 1 |-> 0],
      capacity                |-> [i \in 1 .. 1 |-> 0],
      reserved1               |-> [i \in 1 .. 1 |-> 0],
      publicOrderId           |-> [i \in 1 .. 12 |-> 0],
      minimumQuantity         |-> [i \in 1 .. 4 |-> 0],
      reputationalScore       |-> [i \in 1 .. 1 |-> 0],
      lastMarket              |-> [i \in 1 .. 1 |-> 0],
      pegPriceType            |-> [i \in 1 .. 1 |-> 0],
      ownerType               |-> [i \in 1 .. 1 |-> 0],
      waiverFlags2            |-> [i \in 1 .. 1 |-> 0],
      reserved21              |-> [i \in 1 .. 21 |-> 0] ]

(* Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessage ==
    { ZeroExecutionReportMessage }
        \cup { [ZeroExecutionReportMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executionReportRefId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderRejectCode = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executedPrice = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.executedQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.waiverFlags = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.displayQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.commonSymbol = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.counterparty = one] : one \in Sample(11) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.tradeLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.tradeMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime }
        \cup { [ZeroExecutionReportMessage EXCEPT !.targetBook = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.typeOfTrade = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.publicOrderId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reputationalScore = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastMarket = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.pegPriceType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ownerType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.waiverFlags2 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reserved21 = one] : one \in Sample(21) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime2 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime2(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime2(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime2 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime2 ==
    { ZeroTransactTime2 }
        \cup { [ZeroTransactTime2 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime2 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Reject Message: 59 bytes                                   *)
(***************************************************************************)

OrderCancelRejectMessage ==
    [ appId              : Sample(1),
      sequenceNo         : Sample(4),
      clientOrderId      : Sample(20),
      orderId            : Sample(12),
      cancelRejectReason : Sample(4),
      transactTime       : TransactTime2,
      reserved10         : Sample(10) ]

EncodeOrderCancelRejectMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.clientOrderId
        \o message.orderId
        \o message.cancelRejectReason
        \o EncodeTransactTime2(message.transactTime)
        \o message.reserved10

DecodeOrderCancelRejectMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sequenceNo.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET cancelRejectReason == ReadBytes(orderId.rest, 4) IN IF ~cancelRejectReason.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime2(cancelRejectReason.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET reserved10 == ReadBytes(transactTime.rest, 10) IN IF ~reserved10.ok THEN Fail ELSE
    Ok([ appId              |-> appId.value,
         sequenceNo         |-> sequenceNo.value,
         clientOrderId      |-> clientOrderId.value,
         orderId            |-> orderId.value,
         cancelRejectReason |-> cancelRejectReason.value,
         transactTime       |-> transactTime.value,
         reserved10         |-> reserved10.value ], reserved10.rest)

ZeroOrderCancelRejectMessage ==
    [ appId              |-> [i \in 1 .. 1 |-> 0],
      sequenceNo         |-> [i \in 1 .. 4 |-> 0],
      clientOrderId      |-> [i \in 1 .. 20 |-> 0],
      orderId            |-> [i \in 1 .. 12 |-> 0],
      cancelRejectReason |-> [i \in 1 .. 4 |-> 0],
      transactTime       |-> ZeroTransactTime2,
      reserved10         |-> [i \in 1 .. 10 |-> 0] ]

(* Order Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRejectMessage ==
    { ZeroOrderCancelRejectMessage }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cancelRejectReason = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime2 }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.reserved10 = one] : one \in Sample(10) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime3 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime3(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime3(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime3 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime3 ==
    { ZeroTransactTime3 }
        \cup { [ZeroTransactTime3 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime3 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Mass Cancel Report Message: 52 bytes                              *)
(***************************************************************************)

OrderMassCancelReportMessage ==
    [ appId                  : Sample(1),
      sequenceNo             : Sample(4),
      clientOrderId          : Sample(20),
      massCancelResponse     : Sample(1),
      massCancelRejectReason : Sample(4),
      reserved4              : Sample(4),
      transactTime           : TransactTime3,
      reserved10             : Sample(10) ]

EncodeOrderMassCancelReportMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.clientOrderId
        \o message.massCancelResponse
        \o message.massCancelRejectReason
        \o message.reserved4
        \o EncodeTransactTime3(message.transactTime)
        \o message.reserved10

DecodeOrderMassCancelReportMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sequenceNo.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET massCancelResponse == ReadBytes(clientOrderId.rest, 1) IN IF ~massCancelResponse.ok THEN Fail ELSE
    LET massCancelRejectReason == ReadBytes(massCancelResponse.rest, 4) IN IF ~massCancelRejectReason.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(massCancelRejectReason.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime3(reserved4.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET reserved10 == ReadBytes(transactTime.rest, 10) IN IF ~reserved10.ok THEN Fail ELSE
    Ok([ appId                  |-> appId.value,
         sequenceNo             |-> sequenceNo.value,
         clientOrderId          |-> clientOrderId.value,
         massCancelResponse     |-> massCancelResponse.value,
         massCancelRejectReason |-> massCancelRejectReason.value,
         reserved4              |-> reserved4.value,
         transactTime           |-> transactTime.value,
         reserved10             |-> reserved10.value ], reserved10.rest)

ZeroOrderMassCancelReportMessage ==
    [ appId                  |-> [i \in 1 .. 1 |-> 0],
      sequenceNo             |-> [i \in 1 .. 4 |-> 0],
      clientOrderId          |-> [i \in 1 .. 20 |-> 0],
      massCancelResponse     |-> [i \in 1 .. 1 |-> 0],
      massCancelRejectReason |-> [i \in 1 .. 4 |-> 0],
      reserved4              |-> [i \in 1 .. 4 |-> 0],
      transactTime           |-> ZeroTransactTime3,
      reserved10             |-> [i \in 1 .. 10 |-> 0] ]

(* Order Mass Cancel Report Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelReportMessage ==
    { ZeroOrderMassCancelReportMessage }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelResponse = one] : one \in Sample(1) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.massCancelRejectReason = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime3 }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.reserved10 = one] : one \in Sample(10) }

(***************************************************************************)
(* Transact Time: 8 bytes                                                  *)
(***************************************************************************)

TransactTime4 ==
    [ seconds     : Sample(4),
      nanoseconds : Sample(4) ]

EncodeTransactTime4(message) ==
    message.seconds
        \o message.nanoseconds

DecodeTransactTime4(bytes) ==
    LET seconds == ReadBytes(bytes, 4) IN IF ~seconds.ok THEN Fail ELSE
    LET nanoseconds == ReadBytes(seconds.rest, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    Ok([ seconds     |-> seconds.value,
         nanoseconds |-> nanoseconds.value ], nanoseconds.rest)

ZeroTransactTime4 ==
    [ seconds     |-> [i \in 1 .. 4 |-> 0],
      nanoseconds |-> [i \in 1 .. 4 |-> 0] ]

(* Transact Time at zero, then each field in turn at the values it is checked at *)
CheckedTransactTime4 ==
    { ZeroTransactTime4 }
        \cup { [ZeroTransactTime4 EXCEPT !.seconds = one] : one \in Sample(4) }
        \cup { [ZeroTransactTime4 EXCEPT !.nanoseconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Business Reject Message: 59 bytes                                       *)
(***************************************************************************)

BusinessRejectMessage ==
    [ appId         : Sample(1),
      sequenceNo    : Sample(4),
      rejectCode    : Sample(4),
      clientOrderId : Sample(20),
      orderId       : Sample(12),
      transactTime  : TransactTime4,
      reserved10    : Sample(10) ]

EncodeBusinessRejectMessage(message) ==
    message.appId
        \o message.sequenceNo
        \o message.rejectCode
        \o message.clientOrderId
        \o message.orderId
        \o EncodeTransactTime4(message.transactTime)
        \o message.reserved10

DecodeBusinessRejectMessage(bytes) ==
    LET appId == ReadBytes(bytes, 1) IN IF ~appId.ok THEN Fail ELSE
    LET sequenceNo == ReadBytes(appId.rest, 4) IN IF ~sequenceNo.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(sequenceNo.rest, 4) IN IF ~rejectCode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(rejectCode.rest, 20) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clientOrderId.rest, 12) IN IF ~orderId.ok THEN Fail ELSE
    LET transactTime == DecodeTransactTime4(orderId.rest) IN IF ~transactTime.ok THEN Fail ELSE
    LET reserved10 == ReadBytes(transactTime.rest, 10) IN IF ~reserved10.ok THEN Fail ELSE
    Ok([ appId         |-> appId.value,
         sequenceNo    |-> sequenceNo.value,
         rejectCode    |-> rejectCode.value,
         clientOrderId |-> clientOrderId.value,
         orderId       |-> orderId.value,
         transactTime  |-> transactTime.value,
         reserved10    |-> reserved10.value ], reserved10.rest)

ZeroBusinessRejectMessage ==
    [ appId         |-> [i \in 1 .. 1 |-> 0],
      sequenceNo    |-> [i \in 1 .. 4 |-> 0],
      rejectCode    |-> [i \in 1 .. 4 |-> 0],
      clientOrderId |-> [i \in 1 .. 20 |-> 0],
      orderId       |-> [i \in 1 .. 12 |-> 0],
      transactTime  |-> ZeroTransactTime4,
      reserved10    |-> [i \in 1 .. 10 |-> 0] ]

(* Business Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedBusinessRejectMessage ==
    { ZeroBusinessRejectMessage }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.appId = one] : one \in Sample(1) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.sequenceNo = one] : one \in Sample(4) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(4) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(20) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.orderId = one] : one \in Sample(12) }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.transactTime = one] : one \in CheckedTransactTime4 }
        \cup { [ZeroBusinessRejectMessage EXCEPT !.reserved10 = one] : one \in Sample(10) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LogonMessageCode == 65  \* "A"
LogonReplyMessageCode == 66  \* "B"
LogoutMessageCode == 53  \* "5"
HeartbeatMessageCode == 48  \* "0"
MissedMessageRequestMessageCode == 77  \* "M"
MissedMessageRequestAckMessageCode == 78  \* "N"
MissedMessageReportMessageCode == 80  \* "P"
RejectMessageCode == 51  \* "3"
SystemStatusMessageCode == 110  \* "n"
ExecutionReportMessageCode == 56  \* "8"
OrderCancelRejectMessageCode == 57  \* "9"
OrderMassCancelReportMessageCode == 114  \* "r"
BusinessRejectMessageCode == 106  \* "j"

Payload ==
    [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogonReplyMessageCode}, body : LogonReplyMessage ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {MissedMessageRequestMessageCode}, body : MissedMessageRequestMessage ]
        \cup [ tag : {MissedMessageRequestAckMessageCode}, body : MissedMessageRequestAckMessage ]
        \cup [ tag : {MissedMessageReportMessageCode}, body : MissedMessageReportMessage ]
        \cup [ tag : {RejectMessageCode}, body : RejectMessage ]
        \cup [ tag : {SystemStatusMessageCode}, body : SystemStatusMessage ]
        \cup [ tag : {ExecutionReportMessageCode}, body : ExecutionReportMessage ]
        \cup [ tag : {OrderCancelRejectMessageCode}, body : OrderCancelRejectMessage ]
        \cup [ tag : {OrderMassCancelReportMessageCode}, body : OrderMassCancelReportMessage ]
        \cup [ tag : {BusinessRejectMessageCode}, body : BusinessRejectMessage ]

EncodePayload(message) ==
    CASE message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogonReplyMessageCode -> EncodeLogonReplyMessage(message.body)
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = MissedMessageRequestMessageCode -> EncodeMissedMessageRequestMessage(message.body)
      [] message.tag = MissedMessageRequestAckMessageCode -> EncodeMissedMessageRequestAckMessage(message.body)
      [] message.tag = MissedMessageReportMessageCode -> EncodeMissedMessageReportMessage(message.body)
      [] message.tag = RejectMessageCode -> EncodeRejectMessage(message.body)
      [] message.tag = SystemStatusMessageCode -> EncodeSystemStatusMessage(message.body)
      [] message.tag = ExecutionReportMessageCode -> EncodeExecutionReportMessage(message.body)
      [] message.tag = OrderCancelRejectMessageCode -> EncodeOrderCancelRejectMessage(message.body)
      [] message.tag = OrderMassCancelReportMessageCode -> EncodeOrderMassCancelReportMessage(message.body)
      [] message.tag = BusinessRejectMessageCode -> EncodeBusinessRejectMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogonReplyMessageCode -> DecodeLogonReplyMessage(bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = MissedMessageRequestMessageCode -> DecodeMissedMessageRequestMessage(bytes)
              [] tag = MissedMessageRequestAckMessageCode -> DecodeMissedMessageRequestAckMessage(bytes)
              [] tag = MissedMessageReportMessageCode -> DecodeMissedMessageReportMessage(bytes)
              [] tag = RejectMessageCode -> DecodeRejectMessage(bytes)
              [] tag = SystemStatusMessageCode -> DecodeSystemStatusMessage(bytes)
              [] tag = ExecutionReportMessageCode -> DecodeExecutionReportMessage(bytes)
              [] tag = OrderCancelRejectMessageCode -> DecodeOrderCancelRejectMessage(bytes)
              [] tag = OrderMassCancelReportMessageCode -> DecodeOrderMassCancelReportMessage(bytes)
              [] tag = BusinessRejectMessageCode -> DecodeBusinessRejectMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogonReplyMessageCode, body |-> one] : one \in CheckedLogonReplyMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> MissedMessageRequestMessageCode, body |-> one] : one \in CheckedMissedMessageRequestMessage }
        \cup { [tag |-> MissedMessageRequestAckMessageCode, body |-> one] : one \in CheckedMissedMessageRequestAckMessage }
        \cup { [tag |-> MissedMessageReportMessageCode, body |-> one] : one \in CheckedMissedMessageReportMessage }
        \cup { [tag |-> RejectMessageCode, body |-> one] : one \in CheckedRejectMessage }
        \cup { [tag |-> SystemStatusMessageCode, body |-> one] : one \in CheckedSystemStatusMessage }
        \cup { [tag |-> ExecutionReportMessageCode, body |-> one] : one \in CheckedExecutionReportMessage }
        \cup { [tag |-> OrderCancelRejectMessageCode, body |-> one] : one \in CheckedOrderCancelRejectMessage }
        \cup { [tag |-> OrderMassCancelReportMessageCode, body |-> one] : one \in CheckedOrderMassCancelReportMessage }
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
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonReplyMessageCode, body |-> ZeroLogonReplyMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> ZeroLogoutMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MissedMessageRequestMessageCode, body |-> ZeroMissedMessageRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MissedMessageRequestAckMessageCode, body |-> ZeroMissedMessageRequestAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MissedMessageReportMessageCode, body |-> ZeroMissedMessageReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> ZeroRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemStatusMessageCode, body |-> ZeroSystemStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> ZeroExecutionReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> ZeroOrderCancelRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> ZeroOrderMassCancelReportMessage]],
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

(* Every Logon Reply Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonReplyMessage ==
    \A message \in CheckedLogonReplyMessage :
        LET read == DecodeLogonReplyMessage(EncodeLogonReplyMessage(message))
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

(* Every Missed Message Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMissedMessageReportMessage ==
    \A message \in CheckedMissedMessageReportMessage :
        LET read == DecodeMissedMessageReportMessage(EncodeMissedMessageReportMessage(message))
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

(* Every System Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemStatusMessage ==
    \A message \in CheckedSystemStatusMessage :
        LET read == DecodeSystemStatusMessage(EncodeSystemStatusMessage(message))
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

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ compId         |-> Placed(1, 25),
                     password       |-> Placed(26, 25),
                     newPassword    |-> Placed(51, 25),
                     messageVersion |-> Placed(76, 1) ],
         sent  |-> Placed(1, 76) ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Reply Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonReplyMessage ==
    << [ value |-> [ rejectCode             |-> Placed(1, 4),
                     passwordExpiryDayCount |-> Placed(5, 30) ],
         sent  |-> Placed(1, 34) ] >>

(* Logon Reply Message writes every byte where the model places it, and reads it from there *)
LayoutLogonReplyMessage ==
    \A at \in DOMAIN LaidLogonReplyMessage :
        LET laid == LaidLogonReplyMessage[at]
            read == DecodeLogonReplyMessage(laid.sent)
        IN  /\ EncodeLogonReplyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ logoutReason |-> Placed(1, 20) ],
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

(* Missed Message Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMissedMessageRequestMessage ==
    << [ value |-> [ appId         |-> Placed(1, 1),
                     lastMsgSeqNum |-> Placed(2, 4) ],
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
    << [ value |-> [ missedMessageRequestAckResponseType |-> Placed(1, 1) ],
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

(* Missed Message Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMissedMessageReportMessage ==
    << [ value |-> [ missedMessageReportResponseType |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Missed Message Report Message writes every byte where the model places it, and reads it from there *)
LayoutMissedMessageReportMessage ==
    \A at \in DOMAIN LaidMissedMessageReportMessage :
        LET laid == LaidMissedMessageReportMessage[at]
            read == DecodeMissedMessageReportMessage(laid.sent)
        IN  /\ EncodeMissedMessageReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectMessage ==
    << [ value |-> [ rejectCode          |-> Placed(1, 4),
                     rejectReason        |-> Placed(5, 30),
                     rejectedMessageType |-> Placed(35, 1),
                     clientOrderId       |-> Placed(36, 20) ],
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

(* System Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemStatusMessage ==
    << [ value |-> [ appId     |-> Placed(1, 1),
                     appStatus |-> Placed(2, 1) ],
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

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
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
LaidExecutionReportMessage ==
    << [ value |-> [ appId                   |-> Placed(1, 1),
                     sequenceNo              |-> Placed(2, 4),
                     executionId             |-> Placed(6, 12),
                     clientOrderId           |-> Placed(18, 20),
                     orderId                 |-> Placed(38, 12),
                     execType                |-> Placed(50, 1),
                     executionReportRefId    |-> Placed(51, 12),
                     orderStatus             |-> Placed(63, 1),
                     orderRejectCode         |-> Placed(64, 4),
                     executedPrice           |-> Placed(68, 8),
                     executedQty             |-> Placed(76, 4),
                     leavesQty               |-> Placed(80, 4),
                     waiverFlags             |-> Placed(84, 1),
                     displayQty              |-> Placed(85, 4),
                     commonSymbol            |-> Placed(89, 8),
                     side                    |-> Placed(97, 1),
                     secondaryOrderId        |-> Placed(98, 8),
                     counterparty            |-> Placed(106, 11),
                     tradeLiquidityIndicator |-> Placed(117, 1),
                     tradeMatchId            |-> Placed(118, 8),
                     transactTime            |-> LaidTransactTime[1].value,
                     targetBook              |-> Placed(134, 1),
                     typeOfTrade             |-> Placed(135, 1),
                     capacity                |-> Placed(136, 1),
                     reserved1               |-> Placed(137, 1),
                     publicOrderId           |-> Placed(138, 12),
                     minimumQuantity         |-> Placed(150, 4),
                     reputationalScore       |-> Placed(154, 1),
                     lastMarket              |-> Placed(155, 1),
                     pegPriceType            |-> Placed(156, 1),
                     ownerType               |-> Placed(157, 1),
                     waiverFlags2            |-> Placed(158, 1),
                     reserved21              |-> Placed(159, 21) ],
         sent  |-> Placed(1, 125) \o LaidTransactTime[1].sent \o Placed(134, 46) ] >>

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
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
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
    << [ value |-> [ appId              |-> Placed(1, 1),
                     sequenceNo         |-> Placed(2, 4),
                     clientOrderId      |-> Placed(6, 20),
                     orderId            |-> Placed(26, 12),
                     cancelRejectReason |-> Placed(38, 4),
                     transactTime       |-> LaidTransactTime2[1].value,
                     reserved10         |-> Placed(50, 10) ],
         sent  |-> Placed(1, 41) \o LaidTransactTime2[1].sent \o Placed(50, 10) ] >>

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
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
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
    << [ value |-> [ appId                  |-> Placed(1, 1),
                     sequenceNo             |-> Placed(2, 4),
                     clientOrderId          |-> Placed(6, 20),
                     massCancelResponse     |-> Placed(26, 1),
                     massCancelRejectReason |-> Placed(27, 4),
                     reserved4              |-> Placed(31, 4),
                     transactTime           |-> LaidTransactTime3[1].value,
                     reserved10             |-> Placed(43, 10) ],
         sent  |-> Placed(1, 34) \o LaidTransactTime3[1].sent \o Placed(43, 10) ] >>

(* Order Mass Cancel Report Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelReportMessage ==
    \A at \in DOMAIN LaidOrderMassCancelReportMessage :
        LET laid == LaidOrderMassCancelReportMessage[at]
            read == DecodeOrderMassCancelReportMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transact Time laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactTime4 ==
    << [ value |-> [ seconds     |-> Placed(1, 4),
                     nanoseconds |-> Placed(5, 4) ],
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
    << [ value |-> [ appId         |-> Placed(1, 1),
                     sequenceNo    |-> Placed(2, 4),
                     rejectCode    |-> Placed(6, 4),
                     clientOrderId |-> Placed(10, 20),
                     orderId       |-> Placed(30, 12),
                     transactTime  |-> LaidTransactTime4[1].value,
                     reserved10    |-> Placed(50, 10) ],
         sent  |-> Placed(1, 41) \o LaidTransactTime4[1].sent \o Placed(50, 10) ] >>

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
         sent  |-> Placed(1, 1) \o <<77, 0, 65>> \o LaidLogonMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonReplyMessageCode, body |-> LaidLogonReplyMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<35, 0, 66>> \o LaidLogonReplyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<21, 0, 53>> \o LaidLogoutMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 1) \o <<1, 0, 48>> ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MissedMessageRequestMessageCode, body |-> LaidMissedMessageRequestMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<6, 0, 77>> \o LaidMissedMessageRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MissedMessageRequestAckMessageCode, body |-> LaidMissedMessageRequestAckMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<2, 0, 78>> \o LaidMissedMessageRequestAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MissedMessageReportMessageCode, body |-> LaidMissedMessageReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<2, 0, 80>> \o LaidMissedMessageReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> LaidRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<56, 0, 51>> \o LaidRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SystemStatusMessageCode, body |-> LaidSystemStatusMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<3, 0, 110>> \o LaidSystemStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ExecutionReportMessageCode, body |-> LaidExecutionReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<180, 0, 56>> \o LaidExecutionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderCancelRejectMessageCode, body |-> LaidOrderCancelRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<60, 0, 57>> \o LaidOrderCancelRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderMassCancelReportMessageCode, body |-> LaidOrderMassCancelReportMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<53, 0, 114>> \o LaidOrderMassCancelReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BusinessRejectMessageCode, body |-> LaidBusinessRejectMessage[1].value]],
         sent  |-> Placed(1, 1) \o <<60, 0, 106>> \o LaidBusinessRejectMessage[1].sent ] >>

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

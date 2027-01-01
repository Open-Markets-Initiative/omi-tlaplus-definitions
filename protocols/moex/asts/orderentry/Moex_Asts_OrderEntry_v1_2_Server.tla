----------------- MODULE Moex_Asts_OrderEntry_v1_2_Server ------------------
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
(* Retransmission Message: 28 bytes                                        *)
(***************************************************************************)

RetransmissionMessage ==
    [ sendingTime      : Sample(8),
      requestTimestamp : Sample(8),
      nextSeqNo        : Sample(8),
      count            : Sample(4) ]

EncodeRetransmissionMessage(message) ==
    message.sendingTime
        \o message.requestTimestamp
        \o message.nextSeqNo
        \o message.count

DecodeRetransmissionMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(sendingTime.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET nextSeqNo == ReadBytes(requestTimestamp.rest, 8) IN IF ~nextSeqNo.ok THEN Fail ELSE
    LET count == ReadBytes(nextSeqNo.rest, 4) IN IF ~count.ok THEN Fail ELSE
    Ok([ sendingTime      |-> sendingTime.value,
         requestTimestamp |-> requestTimestamp.value,
         nextSeqNo        |-> nextSeqNo.value,
         count            |-> count.value ], count.rest)

ZeroRetransmissionMessage ==
    [ sendingTime      |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      nextSeqNo        |-> [i \in 1 .. 8 |-> 0],
      count            |-> [i \in 1 .. 4 |-> 0] ]

(* Retransmission Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionMessage ==
    { ZeroRetransmissionMessage }
        \cup { [ZeroRetransmissionMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRetransmissionMessage EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRetransmissionMessage EXCEPT !.nextSeqNo = one] : one \in Sample(8) }
        \cup { [ZeroRetransmissionMessage EXCEPT !.count = one] : one \in Sample(4) }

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
(* Session Reject Message: 21 bytes                                        *)
(***************************************************************************)

SessionRejectMessage ==
    [ sendingTime         : Sample(8),
      clOrdId             : Sample(8),
      refTagId            : Sample(4),
      sessionRejectReason : Sample(1) ]

EncodeSessionRejectMessage(message) ==
    message.sendingTime
        \o message.clOrdId
        \o message.refTagId
        \o message.sessionRejectReason

DecodeSessionRejectMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(sendingTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET refTagId == ReadBytes(clOrdId.rest, 4) IN IF ~refTagId.ok THEN Fail ELSE
    LET sessionRejectReason == ReadBytes(refTagId.rest, 1) IN IF ~sessionRejectReason.ok THEN Fail ELSE
    Ok([ sendingTime         |-> sendingTime.value,
         clOrdId             |-> clOrdId.value,
         refTagId            |-> refTagId.value,
         sessionRejectReason |-> sessionRejectReason.value ], sessionRejectReason.rest)

ZeroSessionRejectMessage ==
    [ sendingTime         |-> [i \in 1 .. 8 |-> 0],
      clOrdId             |-> [i \in 1 .. 8 |-> 0],
      refTagId            |-> [i \in 1 .. 4 |-> 0],
      sessionRejectReason |-> [i \in 1 .. 1 |-> 0] ]

(* Session Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedSessionRejectMessage ==
    { ZeroSessionRejectMessage }
        \cup { [ZeroSessionRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.refTagId = one] : one \in Sample(4) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.sessionRejectReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Establishment Ack Message: 34 bytes                                     *)
(***************************************************************************)

EstablishmentAckMessage ==
    [ sendingTime       : Sample(8),
      timeStamp         : Sample(8),
      requestTime       : Sample(8),
      nextSeqNo         : Sample(8),
      keepAliveInterval : Sample(2) ]

EncodeEstablishmentAckMessage(message) ==
    message.sendingTime
        \o message.timeStamp
        \o message.requestTime
        \o message.nextSeqNo
        \o message.keepAliveInterval

DecodeEstablishmentAckMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET timeStamp == ReadBytes(sendingTime.rest, 8) IN IF ~timeStamp.ok THEN Fail ELSE
    LET requestTime == ReadBytes(timeStamp.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET nextSeqNo == ReadBytes(requestTime.rest, 8) IN IF ~nextSeqNo.ok THEN Fail ELSE
    LET keepAliveInterval == ReadBytes(nextSeqNo.rest, 2) IN IF ~keepAliveInterval.ok THEN Fail ELSE
    Ok([ sendingTime       |-> sendingTime.value,
         timeStamp         |-> timeStamp.value,
         requestTime       |-> requestTime.value,
         nextSeqNo         |-> nextSeqNo.value,
         keepAliveInterval |-> keepAliveInterval.value ], keepAliveInterval.rest)

ZeroEstablishmentAckMessage ==
    [ sendingTime       |-> [i \in 1 .. 8 |-> 0],
      timeStamp         |-> [i \in 1 .. 8 |-> 0],
      requestTime       |-> [i \in 1 .. 8 |-> 0],
      nextSeqNo         |-> [i \in 1 .. 8 |-> 0],
      keepAliveInterval |-> [i \in 1 .. 2 |-> 0] ]

(* Establishment Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedEstablishmentAckMessage ==
    { ZeroEstablishmentAckMessage }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.timeStamp = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.nextSeqNo = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentAckMessage EXCEPT !.keepAliveInterval = one] : one \in Sample(2) }

(***************************************************************************)
(* Establishment Reject Message: 26 bytes                                  *)
(***************************************************************************)

EstablishmentRejectMessage ==
    [ sendingTime             : Sample(8),
      timeStamp               : Sample(8),
      requestTime             : Sample(8),
      establishmentRejectCode : Sample(2) ]

EncodeEstablishmentRejectMessage(message) ==
    message.sendingTime
        \o message.timeStamp
        \o message.requestTime
        \o message.establishmentRejectCode

DecodeEstablishmentRejectMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET timeStamp == ReadBytes(sendingTime.rest, 8) IN IF ~timeStamp.ok THEN Fail ELSE
    LET requestTime == ReadBytes(timeStamp.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET establishmentRejectCode == ReadBytes(requestTime.rest, 2) IN IF ~establishmentRejectCode.ok THEN Fail ELSE
    Ok([ sendingTime             |-> sendingTime.value,
         timeStamp               |-> timeStamp.value,
         requestTime             |-> requestTime.value,
         establishmentRejectCode |-> establishmentRejectCode.value ], establishmentRejectCode.rest)

ZeroEstablishmentRejectMessage ==
    [ sendingTime             |-> [i \in 1 .. 8 |-> 0],
      timeStamp               |-> [i \in 1 .. 8 |-> 0],
      requestTime             |-> [i \in 1 .. 8 |-> 0],
      establishmentRejectCode |-> [i \in 1 .. 2 |-> 0] ]

(* Establishment Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedEstablishmentRejectMessage ==
    { ZeroEstablishmentRejectMessage }
        \cup { [ZeroEstablishmentRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentRejectMessage EXCEPT !.timeStamp = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentRejectMessage EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroEstablishmentRejectMessage EXCEPT !.establishmentRejectCode = one] : one \in Sample(2) }

(***************************************************************************)
(* Change Password Ack Message: 32 bytes                                   *)
(***************************************************************************)

ChangePasswordAckMessage ==
    [ sendingTime : Sample(8),
      timeStamp   : Sample(8),
      requestTime : Sample(8),
      password    : Sample(8) ]

EncodeChangePasswordAckMessage(message) ==
    message.sendingTime
        \o message.timeStamp
        \o message.requestTime
        \o message.password

DecodeChangePasswordAckMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET timeStamp == ReadBytes(sendingTime.rest, 8) IN IF ~timeStamp.ok THEN Fail ELSE
    LET requestTime == ReadBytes(timeStamp.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET password == ReadBytes(requestTime.rest, 8) IN IF ~password.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value,
         timeStamp   |-> timeStamp.value,
         requestTime |-> requestTime.value,
         password    |-> password.value ], password.rest)

ZeroChangePasswordAckMessage ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0],
      timeStamp   |-> [i \in 1 .. 8 |-> 0],
      requestTime |-> [i \in 1 .. 8 |-> 0],
      password    |-> [i \in 1 .. 8 |-> 0] ]

(* Change Password Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedChangePasswordAckMessage ==
    { ZeroChangePasswordAckMessage }
        \cup { [ZeroChangePasswordAckMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordAckMessage EXCEPT !.timeStamp = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordAckMessage EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordAckMessage EXCEPT !.password = one] : one \in Sample(8) }

(***************************************************************************)
(* Change Password Reject Message: 26 bytes                                *)
(***************************************************************************)

ChangePasswordRejectMessage ==
    [ sendingTime : Sample(8),
      timeStamp   : Sample(8),
      requestTime : Sample(8),
      rejReason   : Sample(2) ]

EncodeChangePasswordRejectMessage(message) ==
    message.sendingTime
        \o message.timeStamp
        \o message.requestTime
        \o message.rejReason

DecodeChangePasswordRejectMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET timeStamp == ReadBytes(sendingTime.rest, 8) IN IF ~timeStamp.ok THEN Fail ELSE
    LET requestTime == ReadBytes(timeStamp.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET rejReason == ReadBytes(requestTime.rest, 2) IN IF ~rejReason.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value,
         timeStamp   |-> timeStamp.value,
         requestTime |-> requestTime.value,
         rejReason   |-> rejReason.value ], rejReason.rest)

ZeroChangePasswordRejectMessage ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0],
      timeStamp   |-> [i \in 1 .. 8 |-> 0],
      requestTime |-> [i \in 1 .. 8 |-> 0],
      rejReason   |-> [i \in 1 .. 2 |-> 0] ]

(* Change Password Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedChangePasswordRejectMessage ==
    { ZeroChangePasswordRejectMessage }
        \cup { [ZeroChangePasswordRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordRejectMessage EXCEPT !.timeStamp = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordRejectMessage EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroChangePasswordRejectMessage EXCEPT !.rejReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Business Message Reject Message: 38 bytes                               *)
(***************************************************************************)

BusinessMessageRejectMessage ==
    [ sendingTime  : Sample(8),
      timeStamp    : Sample(8),
      requestTime  : Sample(8),
      clOrdId      : Sample(8),
      msgSeqNum    : Sample(4),
      ordRejReason : Sample(2) ]

EncodeBusinessMessageRejectMessage(message) ==
    message.sendingTime
        \o message.timeStamp
        \o message.requestTime
        \o message.clOrdId
        \o message.msgSeqNum
        \o message.ordRejReason

DecodeBusinessMessageRejectMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET timeStamp == ReadBytes(sendingTime.rest, 8) IN IF ~timeStamp.ok THEN Fail ELSE
    LET requestTime == ReadBytes(timeStamp.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(requestTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(clOrdId.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET ordRejReason == ReadBytes(msgSeqNum.rest, 2) IN IF ~ordRejReason.ok THEN Fail ELSE
    Ok([ sendingTime  |-> sendingTime.value,
         timeStamp    |-> timeStamp.value,
         requestTime  |-> requestTime.value,
         clOrdId      |-> clOrdId.value,
         msgSeqNum    |-> msgSeqNum.value,
         ordRejReason |-> ordRejReason.value ], ordRejReason.rest)

ZeroBusinessMessageRejectMessage ==
    [ sendingTime  |-> [i \in 1 .. 8 |-> 0],
      timeStamp    |-> [i \in 1 .. 8 |-> 0],
      requestTime  |-> [i \in 1 .. 8 |-> 0],
      clOrdId      |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      ordRejReason |-> [i \in 1 .. 2 |-> 0] ]

(* Business Message Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedBusinessMessageRejectMessage ==
    { ZeroBusinessMessageRejectMessage }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.timeStamp = one] : one \in Sample(8) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroBusinessMessageRejectMessage EXCEPT !.ordRejReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Execution Report Message: 241 bytes                                     *)
(***************************************************************************)

ExecutionReportMessage ==
    [ sendingTime      : Sample(8),
      timeStamp        : Sample(8),
      requestTime      : Sample(8),
      clOrdId          : Sample(8),
      effectiveTime    : Sample(8),
      orderId          : Sample(8),
      origOrderId      : Sample(8),
      mdEntryId        : Sample(8),
      origClOrdId      : Sample(8),
      trdMatchId       : Sample(8),
      price            : Sample(8),
      orderQty         : Sample(8),
      maxFloor         : Sample(8),
      cashOrderQty     : Sample(8),
      lastPx           : Sample(8),
      lastQty          : Sample(8),
      leavesQty        : Sample(8),
      cxlQty           : Sample(8),
      preMatchedCumQty : Sample(8),
      msgSeqNum        : Sample(4),
      ordCancelReason  : Sample(1),
      execType         : Sample(1),
      ordStatus        : Sample(1),
      stipulationValue : Sample(1),
      side             : Sample(1),
      ordType          : Sample(1),
      maxPriceLevels   : Sample(1),
      timeInForce      : Sample(1),
      orderRestriction : Sample(1),
      tradeThruTime    : Sample(1),
      liquidityType    : Sample(1),
      lastLiquidityInd : Sample(1),
      account          : Sample(12),
      secondaryClOrdId : Sample(12),
      clientCode       : Sample(12),
      board            : Sample(4),
      symbol           : Sample(12),
      brokerRef        : Sample(20),
      complianceId     : Sample(1) ]

EncodeExecutionReportMessage(message) ==
    message.sendingTime
        \o message.timeStamp
        \o message.requestTime
        \o message.clOrdId
        \o message.effectiveTime
        \o message.orderId
        \o message.origOrderId
        \o message.mdEntryId
        \o message.origClOrdId
        \o message.trdMatchId
        \o message.price
        \o message.orderQty
        \o message.maxFloor
        \o message.cashOrderQty
        \o message.lastPx
        \o message.lastQty
        \o message.leavesQty
        \o message.cxlQty
        \o message.preMatchedCumQty
        \o message.msgSeqNum
        \o message.ordCancelReason
        \o message.execType
        \o message.ordStatus
        \o message.stipulationValue
        \o message.side
        \o message.ordType
        \o message.maxPriceLevels
        \o message.timeInForce
        \o message.orderRestriction
        \o message.tradeThruTime
        \o message.liquidityType
        \o message.lastLiquidityInd
        \o message.account
        \o message.secondaryClOrdId
        \o message.clientCode
        \o message.board
        \o message.symbol
        \o message.brokerRef
        \o message.complianceId

DecodeExecutionReportMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET timeStamp == ReadBytes(sendingTime.rest, 8) IN IF ~timeStamp.ok THEN Fail ELSE
    LET requestTime == ReadBytes(timeStamp.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(requestTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET effectiveTime == ReadBytes(clOrdId.rest, 8) IN IF ~effectiveTime.ok THEN Fail ELSE
    LET orderId == ReadBytes(effectiveTime.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET origOrderId == ReadBytes(orderId.rest, 8) IN IF ~origOrderId.ok THEN Fail ELSE
    LET mdEntryId == ReadBytes(origOrderId.rest, 8) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(mdEntryId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(origClOrdId.rest, 8) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET price == ReadBytes(trdMatchId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(orderQty.rest, 8) IN IF ~maxFloor.ok THEN Fail ELSE
    LET cashOrderQty == ReadBytes(maxFloor.rest, 8) IN IF ~cashOrderQty.ok THEN Fail ELSE
    LET lastPx == ReadBytes(cashOrderQty.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 8) IN IF ~lastQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastQty.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(leavesQty.rest, 8) IN IF ~cxlQty.ok THEN Fail ELSE
    LET preMatchedCumQty == ReadBytes(cxlQty.rest, 8) IN IF ~preMatchedCumQty.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(preMatchedCumQty.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET ordCancelReason == ReadBytes(msgSeqNum.rest, 1) IN IF ~ordCancelReason.ok THEN Fail ELSE
    LET execType == ReadBytes(ordCancelReason.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execType.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET stipulationValue == ReadBytes(ordStatus.rest, 1) IN IF ~stipulationValue.ok THEN Fail ELSE
    LET side == ReadBytes(stipulationValue.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET maxPriceLevels == ReadBytes(ordType.rest, 1) IN IF ~maxPriceLevels.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(maxPriceLevels.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET orderRestriction == ReadBytes(timeInForce.rest, 1) IN IF ~orderRestriction.ok THEN Fail ELSE
    LET tradeThruTime == ReadBytes(orderRestriction.rest, 1) IN IF ~tradeThruTime.ok THEN Fail ELSE
    LET liquidityType == ReadBytes(tradeThruTime.rest, 1) IN IF ~liquidityType.ok THEN Fail ELSE
    LET lastLiquidityInd == ReadBytes(liquidityType.rest, 1) IN IF ~lastLiquidityInd.ok THEN Fail ELSE
    LET account == ReadBytes(lastLiquidityInd.rest, 12) IN IF ~account.ok THEN Fail ELSE
    LET secondaryClOrdId == ReadBytes(account.rest, 12) IN IF ~secondaryClOrdId.ok THEN Fail ELSE
    LET clientCode == ReadBytes(secondaryClOrdId.rest, 12) IN IF ~clientCode.ok THEN Fail ELSE
    LET board == ReadBytes(clientCode.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerRef == ReadBytes(symbol.rest, 20) IN IF ~brokerRef.ok THEN Fail ELSE
    LET complianceId == ReadBytes(brokerRef.rest, 1) IN IF ~complianceId.ok THEN Fail ELSE
    Ok([ sendingTime      |-> sendingTime.value,
         timeStamp        |-> timeStamp.value,
         requestTime      |-> requestTime.value,
         clOrdId          |-> clOrdId.value,
         effectiveTime    |-> effectiveTime.value,
         orderId          |-> orderId.value,
         origOrderId      |-> origOrderId.value,
         mdEntryId        |-> mdEntryId.value,
         origClOrdId      |-> origClOrdId.value,
         trdMatchId       |-> trdMatchId.value,
         price            |-> price.value,
         orderQty         |-> orderQty.value,
         maxFloor         |-> maxFloor.value,
         cashOrderQty     |-> cashOrderQty.value,
         lastPx           |-> lastPx.value,
         lastQty          |-> lastQty.value,
         leavesQty        |-> leavesQty.value,
         cxlQty           |-> cxlQty.value,
         preMatchedCumQty |-> preMatchedCumQty.value,
         msgSeqNum        |-> msgSeqNum.value,
         ordCancelReason  |-> ordCancelReason.value,
         execType         |-> execType.value,
         ordStatus        |-> ordStatus.value,
         stipulationValue |-> stipulationValue.value,
         side             |-> side.value,
         ordType          |-> ordType.value,
         maxPriceLevels   |-> maxPriceLevels.value,
         timeInForce      |-> timeInForce.value,
         orderRestriction |-> orderRestriction.value,
         tradeThruTime    |-> tradeThruTime.value,
         liquidityType    |-> liquidityType.value,
         lastLiquidityInd |-> lastLiquidityInd.value,
         account          |-> account.value,
         secondaryClOrdId |-> secondaryClOrdId.value,
         clientCode       |-> clientCode.value,
         board            |-> board.value,
         symbol           |-> symbol.value,
         brokerRef        |-> brokerRef.value,
         complianceId     |-> complianceId.value ], complianceId.rest)

ZeroExecutionReportMessage ==
    [ sendingTime      |-> [i \in 1 .. 8 |-> 0],
      timeStamp        |-> [i \in 1 .. 8 |-> 0],
      requestTime      |-> [i \in 1 .. 8 |-> 0],
      clOrdId          |-> [i \in 1 .. 8 |-> 0],
      effectiveTime    |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      origOrderId      |-> [i \in 1 .. 8 |-> 0],
      mdEntryId        |-> [i \in 1 .. 8 |-> 0],
      origClOrdId      |-> [i \in 1 .. 8 |-> 0],
      trdMatchId       |-> [i \in 1 .. 8 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      orderQty         |-> [i \in 1 .. 8 |-> 0],
      maxFloor         |-> [i \in 1 .. 8 |-> 0],
      cashOrderQty     |-> [i \in 1 .. 8 |-> 0],
      lastPx           |-> [i \in 1 .. 8 |-> 0],
      lastQty          |-> [i \in 1 .. 8 |-> 0],
      leavesQty        |-> [i \in 1 .. 8 |-> 0],
      cxlQty           |-> [i \in 1 .. 8 |-> 0],
      preMatchedCumQty |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum        |-> [i \in 1 .. 4 |-> 0],
      ordCancelReason  |-> [i \in 1 .. 1 |-> 0],
      execType         |-> [i \in 1 .. 1 |-> 0],
      ordStatus        |-> [i \in 1 .. 1 |-> 0],
      stipulationValue |-> [i \in 1 .. 1 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0],
      ordType          |-> [i \in 1 .. 1 |-> 0],
      maxPriceLevels   |-> [i \in 1 .. 1 |-> 0],
      timeInForce      |-> [i \in 1 .. 1 |-> 0],
      orderRestriction |-> [i \in 1 .. 1 |-> 0],
      tradeThruTime    |-> [i \in 1 .. 1 |-> 0],
      liquidityType    |-> [i \in 1 .. 1 |-> 0],
      lastLiquidityInd |-> [i \in 1 .. 1 |-> 0],
      account          |-> [i \in 1 .. 12 |-> 0],
      secondaryClOrdId |-> [i \in 1 .. 12 |-> 0],
      clientCode       |-> [i \in 1 .. 12 |-> 0],
      board            |-> [i \in 1 .. 4 |-> 0],
      symbol           |-> [i \in 1 .. 12 |-> 0],
      brokerRef        |-> [i \in 1 .. 20 |-> 0],
      complianceId     |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessage ==
    { ZeroExecutionReportMessage }
        \cup { [ZeroExecutionReportMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.timeStamp = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.effectiveTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.origOrderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.mdEntryId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.trdMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.maxFloor = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.cashOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.cxlQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.preMatchedCumQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ordCancelReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.stipulationValue = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.maxPriceLevels = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderRestriction = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.tradeThruTime = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.liquidityType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastLiquidityInd = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.account = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.secondaryClOrdId = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.clientCode = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.brokerRef = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.complianceId = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Mass Cancel Report Message: 44 bytes                              *)
(***************************************************************************)

OrderMassCancelReportMessage ==
    [ sendingTime         : Sample(8),
      timeStamp           : Sample(8),
      requestTime         : Sample(8),
      clOrdId             : Sample(8),
      totalAffectedOrders : Sample(8),
      msgSeqNum           : Sample(4) ]

EncodeOrderMassCancelReportMessage(message) ==
    message.sendingTime
        \o message.timeStamp
        \o message.requestTime
        \o message.clOrdId
        \o message.totalAffectedOrders
        \o message.msgSeqNum

DecodeOrderMassCancelReportMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET timeStamp == ReadBytes(sendingTime.rest, 8) IN IF ~timeStamp.ok THEN Fail ELSE
    LET requestTime == ReadBytes(timeStamp.rest, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(requestTime.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(clOrdId.rest, 8) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(totalAffectedOrders.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    Ok([ sendingTime         |-> sendingTime.value,
         timeStamp           |-> timeStamp.value,
         requestTime         |-> requestTime.value,
         clOrdId             |-> clOrdId.value,
         totalAffectedOrders |-> totalAffectedOrders.value,
         msgSeqNum           |-> msgSeqNum.value ], msgSeqNum.rest)

ZeroOrderMassCancelReportMessage ==
    [ sendingTime         |-> [i \in 1 .. 8 |-> 0],
      timeStamp           |-> [i \in 1 .. 8 |-> 0],
      requestTime         |-> [i \in 1 .. 8 |-> 0],
      clOrdId             |-> [i \in 1 .. 8 |-> 0],
      totalAffectedOrders |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum           |-> [i \in 1 .. 4 |-> 0] ]

(* Order Mass Cancel Report Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMassCancelReportMessage ==
    { ZeroOrderMassCancelReportMessage }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.timeStamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.totalAffectedOrders = one] : one \in Sample(8) }
        \cup { [ZeroOrderMassCancelReportMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Server Payload, selected by Template Id                                 *)
(***************************************************************************)

SequenceMessageCode == 1  \* 0x01
RetransmissionMessageCode == 3  \* 0x03
TerminateMessageCode == 4  \* 0x04
SessionRejectMessageCode == 5  \* 0x05
EstablishmentAckMessageCode == 7  \* 0x07
EstablishmentRejectMessageCode == 8  \* 0x08
ChangePasswordAckMessageCode == 10  \* 0x0a
ChangePasswordRejectMessageCode == 11  \* 0x0b
BusinessMessageRejectMessageCode == 12  \* 0x0c
ExecutionReportMessageCode == 17  \* 0x11
OrderMassCancelReportMessageCode == 18  \* 0x12

ServerPayload ==
    [ tag : {SequenceMessageCode}, body : SequenceMessage ]
        \cup [ tag : {RetransmissionMessageCode}, body : RetransmissionMessage ]
        \cup [ tag : {TerminateMessageCode}, body : TerminateMessage ]
        \cup [ tag : {SessionRejectMessageCode}, body : SessionRejectMessage ]
        \cup [ tag : {EstablishmentAckMessageCode}, body : EstablishmentAckMessage ]
        \cup [ tag : {EstablishmentRejectMessageCode}, body : EstablishmentRejectMessage ]
        \cup [ tag : {ChangePasswordAckMessageCode}, body : ChangePasswordAckMessage ]
        \cup [ tag : {ChangePasswordRejectMessageCode}, body : ChangePasswordRejectMessage ]
        \cup [ tag : {BusinessMessageRejectMessageCode}, body : BusinessMessageRejectMessage ]
        \cup [ tag : {ExecutionReportMessageCode}, body : ExecutionReportMessage ]
        \cup [ tag : {OrderMassCancelReportMessageCode}, body : OrderMassCancelReportMessage ]

EncodeServerPayload(message) ==
    CASE message.tag = SequenceMessageCode -> EncodeSequenceMessage(message.body)
      [] message.tag = RetransmissionMessageCode -> EncodeRetransmissionMessage(message.body)
      [] message.tag = TerminateMessageCode -> EncodeTerminateMessage(message.body)
      [] message.tag = SessionRejectMessageCode -> EncodeSessionRejectMessage(message.body)
      [] message.tag = EstablishmentAckMessageCode -> EncodeEstablishmentAckMessage(message.body)
      [] message.tag = EstablishmentRejectMessageCode -> EncodeEstablishmentRejectMessage(message.body)
      [] message.tag = ChangePasswordAckMessageCode -> EncodeChangePasswordAckMessage(message.body)
      [] message.tag = ChangePasswordRejectMessageCode -> EncodeChangePasswordRejectMessage(message.body)
      [] message.tag = BusinessMessageRejectMessageCode -> EncodeBusinessMessageRejectMessage(message.body)
      [] message.tag = ExecutionReportMessageCode -> EncodeExecutionReportMessage(message.body)
      [] message.tag = OrderMassCancelReportMessageCode -> EncodeOrderMassCancelReportMessage(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceMessageCode -> DecodeSequenceMessage(bytes)
              [] tag = RetransmissionMessageCode -> DecodeRetransmissionMessage(bytes)
              [] tag = TerminateMessageCode -> DecodeTerminateMessage(bytes)
              [] tag = SessionRejectMessageCode -> DecodeSessionRejectMessage(bytes)
              [] tag = EstablishmentAckMessageCode -> DecodeEstablishmentAckMessage(bytes)
              [] tag = EstablishmentRejectMessageCode -> DecodeEstablishmentRejectMessage(bytes)
              [] tag = ChangePasswordAckMessageCode -> DecodeChangePasswordAckMessage(bytes)
              [] tag = ChangePasswordRejectMessageCode -> DecodeChangePasswordRejectMessage(bytes)
              [] tag = BusinessMessageRejectMessageCode -> DecodeBusinessMessageRejectMessage(bytes)
              [] tag = ExecutionReportMessageCode -> DecodeExecutionReportMessage(bytes)
              [] tag = OrderMassCancelReportMessageCode -> DecodeOrderMassCancelReportMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> SequenceMessageCode, body |-> ZeroSequenceMessage]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> SequenceMessageCode, body |-> one] : one \in CheckedSequenceMessage }
        \cup { [tag |-> RetransmissionMessageCode, body |-> one] : one \in CheckedRetransmissionMessage }
        \cup { [tag |-> TerminateMessageCode, body |-> one] : one \in CheckedTerminateMessage }
        \cup { [tag |-> SessionRejectMessageCode, body |-> one] : one \in CheckedSessionRejectMessage }
        \cup { [tag |-> EstablishmentAckMessageCode, body |-> one] : one \in CheckedEstablishmentAckMessage }
        \cup { [tag |-> EstablishmentRejectMessageCode, body |-> one] : one \in CheckedEstablishmentRejectMessage }
        \cup { [tag |-> ChangePasswordAckMessageCode, body |-> one] : one \in CheckedChangePasswordAckMessage }
        \cup { [tag |-> ChangePasswordRejectMessageCode, body |-> one] : one \in CheckedChangePasswordRejectMessage }
        \cup { [tag |-> BusinessMessageRejectMessageCode, body |-> one] : one \in CheckedBusinessMessageRejectMessage }
        \cup { [tag |-> ExecutionReportMessageCode, body |-> one] : one \in CheckedExecutionReportMessage }
        \cup { [tag |-> OrderMassCancelReportMessageCode, body |-> one] : one \in CheckedOrderMassCancelReportMessage }

(***************************************************************************)
(* Server Message, framed by Block Length                                  *)
(***************************************************************************)

ServerMessage ==
    [ schemaId      : Sample(2),
      version       : Sample(2),
      serverPayload : ServerPayload ]

EncodeServerMessageBody(message) ==
    EncodeUIntLE(message.serverPayload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodeServerPayload(message.serverPayload)

(* Block Length counts the bytes it frames, so it is written from them *)
EncodeServerMessage(message) ==
    LET body == EncodeServerMessageBody(message)
    IN  EncodeUIntLE(Len(body) - 6, 2) \o body

DecodeServerMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(templateId.value, version.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ schemaId      |-> schemaId.value,
         version       |-> version.value,
         serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value + 6 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeServerMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerMessage ==
    [ schemaId      |-> [i \in 1 .. 2 |-> 0],
      version       |-> [i \in 1 .. 2 |-> 0],
      serverPayload |-> ZeroServerPayload ]

(* Server Message at zero, then each field in turn at the values it is checked at *)
CheckedServerMessage ==
    { ZeroServerMessage }
        \cup { [ZeroServerMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroServerMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroServerMessage EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

(* A run of Server Message, written one after another *)
RECURSIVE EncodeServerMessageList(_)
EncodeServerMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerMessage(Head(messages)) \o EncodeServerMessageList(Tail(messages))

(* As many Server Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadServerMessageAll(_)
ReadServerMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadServerMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Message of each kind, for the lists that carry them *)
OneServerMessage ==
    { [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SequenceMessageCode, body |-> ZeroSequenceMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RetransmissionMessageCode, body |-> ZeroRetransmissionMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TerminateMessageCode, body |-> ZeroTerminateMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SessionRejectMessageCode, body |-> ZeroSessionRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> EstablishmentAckMessageCode, body |-> ZeroEstablishmentAckMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> EstablishmentRejectMessageCode, body |-> ZeroEstablishmentRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ChangePasswordAckMessageCode, body |-> ZeroChangePasswordAckMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ChangePasswordRejectMessageCode, body |-> ZeroChangePasswordRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> BusinessMessageRejectMessageCode, body |-> ZeroBusinessMessageRejectMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ExecutionReportMessageCode, body |-> ZeroExecutionReportMessage]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderMassCancelReportMessageCode, body |-> ZeroOrderMassCancelReportMessage]] }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverMessage : SampleLists(OneServerMessage) ]

EncodeServerPacket(message) ==
    EncodeServerMessageList(message.serverMessage)

DecodeServerPacket(bytes) ==
    LET serverMessage == ReadServerMessageAll(bytes) IN IF ~serverMessage.ok THEN Fail ELSE
    Ok([ serverMessage |-> serverMessage.value ], serverMessage.rest)

ZeroServerPacket ==
    [ serverMessage |-> << >> ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverMessage = one] : one \in SampleLists(OneServerMessage) }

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

(* Every Retransmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionMessage ==
    \A message \in CheckedRetransmissionMessage :
        LET read == DecodeRetransmissionMessage(EncodeRetransmissionMessage(message))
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

(* Every Session Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionRejectMessage ==
    \A message \in CheckedSessionRejectMessage :
        LET read == DecodeSessionRejectMessage(EncodeSessionRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Establishment Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEstablishmentAckMessage ==
    \A message \in CheckedEstablishmentAckMessage :
        LET read == DecodeEstablishmentAckMessage(EncodeEstablishmentAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Establishment Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEstablishmentRejectMessage ==
    \A message \in CheckedEstablishmentRejectMessage :
        LET read == DecodeEstablishmentRejectMessage(EncodeEstablishmentRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Change Password Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChangePasswordAckMessage ==
    \A message \in CheckedChangePasswordAckMessage :
        LET read == DecodeChangePasswordAckMessage(EncodeChangePasswordAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Change Password Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChangePasswordRejectMessage ==
    \A message \in CheckedChangePasswordRejectMessage :
        LET read == DecodeChangePasswordRejectMessage(EncodeChangePasswordRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Business Message Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBusinessMessageRejectMessage ==
    \A message \in CheckedBusinessMessageRejectMessage :
        LET read == DecodeBusinessMessageRejectMessage(EncodeBusinessMessageRejectMessage(message))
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

(* Every Order Mass Cancel Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMassCancelReportMessage ==
    \A message \in CheckedOrderMassCancelReportMessage :
        LET read == DecodeOrderMassCancelReportMessage(EncodeOrderMassCancelReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerMessage ==
    \A message \in CheckedServerMessage :
        LET read == DecodeServerMessage(EncodeServerMessage(message))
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

(* A Server Payload is selected by the Template Id it is written under *)
SelectsServerPayload ==
    \A message \in CheckedServerPayload :
        LET sent == EncodeServerPayload(message)
            read == DecodeServerPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Block Length is written from the bytes it frames *)
FramesServerMessage ==
    \A message \in CheckedServerMessage :
        LET bytes == EncodeServerMessage(message)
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

(* Retransmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionMessage ==
    << [ value |-> [ sendingTime      |-> Placed(1, 8),
                     requestTimestamp |-> Placed(9, 8),
                     nextSeqNo        |-> Placed(17, 8),
                     count            |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

(* Retransmission Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionMessage ==
    \A at \in DOMAIN LaidRetransmissionMessage :
        LET laid == LaidRetransmissionMessage[at]
            read == DecodeRetransmissionMessage(laid.sent)
        IN  /\ EncodeRetransmissionMessage(laid.value) = laid.sent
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

(* Session Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionRejectMessage ==
    << [ value |-> [ sendingTime         |-> Placed(1, 8),
                     clOrdId             |-> Placed(9, 8),
                     refTagId            |-> Placed(17, 4),
                     sessionRejectReason |-> Placed(21, 1) ],
         sent  |-> Placed(1, 21) ] >>

(* Session Reject Message writes every byte where the model places it, and reads it from there *)
LayoutSessionRejectMessage ==
    \A at \in DOMAIN LaidSessionRejectMessage :
        LET laid == LaidSessionRejectMessage[at]
            read == DecodeSessionRejectMessage(laid.sent)
        IN  /\ EncodeSessionRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Establishment Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEstablishmentAckMessage ==
    << [ value |-> [ sendingTime       |-> Placed(1, 8),
                     timeStamp         |-> Placed(9, 8),
                     requestTime       |-> Placed(17, 8),
                     nextSeqNo         |-> Placed(25, 8),
                     keepAliveInterval |-> Placed(33, 2) ],
         sent  |-> Placed(1, 34) ] >>

(* Establishment Ack Message writes every byte where the model places it, and reads it from there *)
LayoutEstablishmentAckMessage ==
    \A at \in DOMAIN LaidEstablishmentAckMessage :
        LET laid == LaidEstablishmentAckMessage[at]
            read == DecodeEstablishmentAckMessage(laid.sent)
        IN  /\ EncodeEstablishmentAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Establishment Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEstablishmentRejectMessage ==
    << [ value |-> [ sendingTime             |-> Placed(1, 8),
                     timeStamp               |-> Placed(9, 8),
                     requestTime             |-> Placed(17, 8),
                     establishmentRejectCode |-> Placed(25, 2) ],
         sent  |-> Placed(1, 26) ] >>

(* Establishment Reject Message writes every byte where the model places it, and reads it from there *)
LayoutEstablishmentRejectMessage ==
    \A at \in DOMAIN LaidEstablishmentRejectMessage :
        LET laid == LaidEstablishmentRejectMessage[at]
            read == DecodeEstablishmentRejectMessage(laid.sent)
        IN  /\ EncodeEstablishmentRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Change Password Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidChangePasswordAckMessage ==
    << [ value |-> [ sendingTime |-> Placed(1, 8),
                     timeStamp   |-> Placed(9, 8),
                     requestTime |-> Placed(17, 8),
                     password    |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Change Password Ack Message writes every byte where the model places it, and reads it from there *)
LayoutChangePasswordAckMessage ==
    \A at \in DOMAIN LaidChangePasswordAckMessage :
        LET laid == LaidChangePasswordAckMessage[at]
            read == DecodeChangePasswordAckMessage(laid.sent)
        IN  /\ EncodeChangePasswordAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Change Password Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidChangePasswordRejectMessage ==
    << [ value |-> [ sendingTime |-> Placed(1, 8),
                     timeStamp   |-> Placed(9, 8),
                     requestTime |-> Placed(17, 8),
                     rejReason   |-> Placed(25, 2) ],
         sent  |-> Placed(1, 26) ] >>

(* Change Password Reject Message writes every byte where the model places it, and reads it from there *)
LayoutChangePasswordRejectMessage ==
    \A at \in DOMAIN LaidChangePasswordRejectMessage :
        LET laid == LaidChangePasswordRejectMessage[at]
            read == DecodeChangePasswordRejectMessage(laid.sent)
        IN  /\ EncodeChangePasswordRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Business Message Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBusinessMessageRejectMessage ==
    << [ value |-> [ sendingTime  |-> Placed(1, 8),
                     timeStamp    |-> Placed(9, 8),
                     requestTime  |-> Placed(17, 8),
                     clOrdId      |-> Placed(25, 8),
                     msgSeqNum    |-> Placed(33, 4),
                     ordRejReason |-> Placed(37, 2) ],
         sent  |-> Placed(1, 38) ] >>

(* Business Message Reject Message writes every byte where the model places it, and reads it from there *)
LayoutBusinessMessageRejectMessage ==
    \A at \in DOMAIN LaidBusinessMessageRejectMessage :
        LET laid == LaidBusinessMessageRejectMessage[at]
            read == DecodeBusinessMessageRejectMessage(laid.sent)
        IN  /\ EncodeBusinessMessageRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportMessage ==
    << [ value |-> [ sendingTime      |-> Placed(1, 8),
                     timeStamp        |-> Placed(9, 8),
                     requestTime      |-> Placed(17, 8),
                     clOrdId          |-> Placed(25, 8),
                     effectiveTime    |-> Placed(33, 8),
                     orderId          |-> Placed(41, 8),
                     origOrderId      |-> Placed(49, 8),
                     mdEntryId        |-> Placed(57, 8),
                     origClOrdId      |-> Placed(65, 8),
                     trdMatchId       |-> Placed(73, 8),
                     price            |-> Placed(81, 8),
                     orderQty         |-> Placed(89, 8),
                     maxFloor         |-> Placed(97, 8),
                     cashOrderQty     |-> Placed(105, 8),
                     lastPx           |-> Placed(113, 8),
                     lastQty          |-> Placed(121, 8),
                     leavesQty        |-> Placed(129, 8),
                     cxlQty           |-> Placed(137, 8),
                     preMatchedCumQty |-> Placed(145, 8),
                     msgSeqNum        |-> Placed(153, 4),
                     ordCancelReason  |-> Placed(157, 1),
                     execType         |-> Placed(158, 1),
                     ordStatus        |-> Placed(159, 1),
                     stipulationValue |-> Placed(160, 1),
                     side             |-> Placed(161, 1),
                     ordType          |-> Placed(162, 1),
                     maxPriceLevels   |-> Placed(163, 1),
                     timeInForce      |-> Placed(164, 1),
                     orderRestriction |-> Placed(165, 1),
                     tradeThruTime    |-> Placed(166, 1),
                     liquidityType    |-> Placed(167, 1),
                     lastLiquidityInd |-> Placed(168, 1),
                     account          |-> Placed(169, 12),
                     secondaryClOrdId |-> Placed(181, 12),
                     clientCode       |-> Placed(193, 12),
                     board            |-> Placed(205, 4),
                     symbol           |-> Placed(209, 12),
                     brokerRef        |-> Placed(221, 20),
                     complianceId     |-> Placed(241, 1) ],
         sent  |-> Placed(1, 241) ] >>

(* Execution Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportMessage ==
    \A at \in DOMAIN LaidExecutionReportMessage :
        LET laid == LaidExecutionReportMessage[at]
            read == DecodeExecutionReportMessage(laid.sent)
        IN  /\ EncodeExecutionReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Mass Cancel Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderMassCancelReportMessage ==
    << [ value |-> [ sendingTime         |-> Placed(1, 8),
                     timeStamp           |-> Placed(9, 8),
                     requestTime         |-> Placed(17, 8),
                     clOrdId             |-> Placed(25, 8),
                     totalAffectedOrders |-> Placed(33, 8),
                     msgSeqNum           |-> Placed(41, 4) ],
         sent  |-> Placed(1, 44) ] >>

(* Order Mass Cancel Report Message writes every byte where the model places it, and reads it from there *)
LayoutOrderMassCancelReportMessage ==
    \A at \in DOMAIN LaidOrderMassCancelReportMessage :
        LET laid == LaidOrderMassCancelReportMessage[at]
            read == DecodeOrderMassCancelReportMessage(laid.sent)
        IN  /\ EncodeOrderMassCancelReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerMessage ==
    LET first ==
            [ schemaId      |-> Placed(5, 2),
              version       |-> Placed(7, 2),
              serverPayload |-> [tag |-> SequenceMessageCode, body |-> LaidSequenceMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<16, 0, 1, 0>> \o Placed(5, 4) \o LaidSequenceMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RetransmissionMessageCode, body |-> LaidRetransmissionMessage[1].value]],
         sent  |-> <<28, 0, 3, 0>> \o Placed(5, 4) \o LaidRetransmissionMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> TerminateMessageCode, body |-> LaidTerminateMessage[1].value]],
         sent  |-> <<9, 0, 4, 0>> \o Placed(5, 4) \o LaidTerminateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SessionRejectMessageCode, body |-> LaidSessionRejectMessage[1].value]],
         sent  |-> <<21, 0, 5, 0>> \o Placed(5, 4) \o LaidSessionRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> EstablishmentAckMessageCode, body |-> LaidEstablishmentAckMessage[1].value]],
         sent  |-> <<34, 0, 7, 0>> \o Placed(5, 4) \o LaidEstablishmentAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> EstablishmentRejectMessageCode, body |-> LaidEstablishmentRejectMessage[1].value]],
         sent  |-> <<26, 0, 8, 0>> \o Placed(5, 4) \o LaidEstablishmentRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ChangePasswordAckMessageCode, body |-> LaidChangePasswordAckMessage[1].value]],
         sent  |-> <<32, 0, 10, 0>> \o Placed(5, 4) \o LaidChangePasswordAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ChangePasswordRejectMessageCode, body |-> LaidChangePasswordRejectMessage[1].value]],
         sent  |-> <<26, 0, 11, 0>> \o Placed(5, 4) \o LaidChangePasswordRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BusinessMessageRejectMessageCode, body |-> LaidBusinessMessageRejectMessage[1].value]],
         sent  |-> <<38, 0, 12, 0>> \o Placed(5, 4) \o LaidBusinessMessageRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportMessageCode, body |-> LaidExecutionReportMessage[1].value]],
         sent  |-> <<241, 0, 17, 0>> \o Placed(5, 4) \o LaidExecutionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderMassCancelReportMessageCode, body |-> LaidOrderMassCancelReportMessage[1].value]],
         sent  |-> <<44, 0, 18, 0>> \o Placed(5, 4) \o LaidOrderMassCancelReportMessage[1].sent ] >>

(* Server Message writes every byte where the model places it, and reads it from there *)
LayoutServerMessage ==
    \A at \in DOMAIN LaidServerMessage :
        LET laid == LaidServerMessage[at]
            read == DecodeServerMessage(laid.sent)
        IN  /\ EncodeServerMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverMessage |-> <<LaidServerMessage[1].value, LaidServerMessage[2].value>> ],
         sent  |-> LaidServerMessage[1].sent \o LaidServerMessage[2].sent ] >>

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

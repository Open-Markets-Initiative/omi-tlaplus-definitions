---------------- MODULE MemxOptions_RiskControl_v1_7_Server ----------------
(***************************************************************************)
(* The Members Exchange Risk Control v1.7                                  *)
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
(* Login Accepted Message: 1 bytes                                         *)
(***************************************************************************)

LoginAcceptedMessage ==
    [ supportedRequestMode : Sample(1) ]

EncodeLoginAcceptedMessage(message) ==
    message.supportedRequestMode

DecodeLoginAcceptedMessage(bytes) ==
    LET supportedRequestMode == ReadBytes(bytes, 1) IN IF ~supportedRequestMode.ok THEN Fail ELSE
    Ok([ supportedRequestMode |-> supportedRequestMode.value ], supportedRequestMode.rest)

ZeroLoginAcceptedMessage ==
    [ supportedRequestMode |-> [i \in 1 .. 1 |-> 0] ]

(* Login Accepted Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginAcceptedMessage ==
    { ZeroLoginAcceptedMessage }
        \cup { [ZeroLoginAcceptedMessage EXCEPT !.supportedRequestMode = one] : one \in Sample(1) }

(***************************************************************************)
(* Login Rejected Message: 1 bytes                                         *)
(***************************************************************************)

LoginRejectedMessage ==
    [ loginRejectCode : Sample(1) ]

EncodeLoginRejectedMessage(message) ==
    message.loginRejectCode

DecodeLoginRejectedMessage(bytes) ==
    LET loginRejectCode == ReadBytes(bytes, 1) IN IF ~loginRejectCode.ok THEN Fail ELSE
    Ok([ loginRejectCode |-> loginRejectCode.value ], loginRejectCode.rest)

ZeroLoginRejectedMessage ==
    [ loginRejectCode |-> [i \in 1 .. 1 |-> 0] ]

(* Login Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginRejectedMessage ==
    { ZeroLoginRejectedMessage }
        \cup { [ZeroLoginRejectedMessage EXCEPT !.loginRejectCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Start Of Session Message: 8 bytes                                       *)
(***************************************************************************)

StartOfSessionMessage ==
    [ sessionId : Sample(8) ]

EncodeStartOfSessionMessage(message) ==
    message.sessionId

DecodeStartOfSessionMessage(bytes) ==
    LET sessionId == ReadBytes(bytes, 8) IN IF ~sessionId.ok THEN Fail ELSE
    Ok([ sessionId |-> sessionId.value ], sessionId.rest)

ZeroStartOfSessionMessage ==
    [ sessionId |-> [i \in 1 .. 8 |-> 0] ]

(* Start Of Session Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfSessionMessage ==
    { ZeroStartOfSessionMessage }
        \cup { [ZeroStartOfSessionMessage EXCEPT !.sessionId = one] : one \in Sample(8) }

(***************************************************************************)
(* Replay Begin Message: 12 bytes                                          *)
(***************************************************************************)

ReplayBeginMessage ==
    [ nextSequenceNumber  : Sample(8),
      pendingMessageCount : Sample(4) ]

EncodeReplayBeginMessage(message) ==
    message.nextSequenceNumber
        \o message.pendingMessageCount

DecodeReplayBeginMessage(bytes) ==
    LET nextSequenceNumber == ReadBytes(bytes, 8) IN IF ~nextSequenceNumber.ok THEN Fail ELSE
    LET pendingMessageCount == ReadBytes(nextSequenceNumber.rest, 4) IN IF ~pendingMessageCount.ok THEN Fail ELSE
    Ok([ nextSequenceNumber  |-> nextSequenceNumber.value,
         pendingMessageCount |-> pendingMessageCount.value ], pendingMessageCount.rest)

ZeroReplayBeginMessage ==
    [ nextSequenceNumber  |-> [i \in 1 .. 8 |-> 0],
      pendingMessageCount |-> [i \in 1 .. 4 |-> 0] ]

(* Replay Begin Message at zero, then each field in turn at the values it is checked at *)
CheckedReplayBeginMessage ==
    { ZeroReplayBeginMessage }
        \cup { [ZeroReplayBeginMessage EXCEPT !.nextSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroReplayBeginMessage EXCEPT !.pendingMessageCount = one] : one \in Sample(4) }

(***************************************************************************)
(* Replay Rejected Message: 1 bytes                                        *)
(***************************************************************************)

ReplayRejectedMessage ==
    [ replayRejectCode : Sample(1) ]

EncodeReplayRejectedMessage(message) ==
    message.replayRejectCode

DecodeReplayRejectedMessage(bytes) ==
    LET replayRejectCode == ReadBytes(bytes, 1) IN IF ~replayRejectCode.ok THEN Fail ELSE
    Ok([ replayRejectCode |-> replayRejectCode.value ], replayRejectCode.rest)

ZeroReplayRejectedMessage ==
    [ replayRejectCode |-> [i \in 1 .. 1 |-> 0] ]

(* Replay Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedReplayRejectedMessage ==
    { ZeroReplayRejectedMessage }
        \cup { [ZeroReplayRejectedMessage EXCEPT !.replayRejectCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Replay Complete Message: 4 bytes                                        *)
(***************************************************************************)

ReplayCompleteMessage ==
    [ messageCount : Sample(4) ]

EncodeReplayCompleteMessage(message) ==
    message.messageCount

DecodeReplayCompleteMessage(bytes) ==
    LET messageCount == ReadBytes(bytes, 4) IN IF ~messageCount.ok THEN Fail ELSE
    Ok([ messageCount |-> messageCount.value ], messageCount.rest)

ZeroReplayCompleteMessage ==
    [ messageCount |-> [i \in 1 .. 4 |-> 0] ]

(* Replay Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedReplayCompleteMessage ==
    { ZeroReplayCompleteMessage }
        \cup { [ZeroReplayCompleteMessage EXCEPT !.messageCount = one] : one \in Sample(4) }

(***************************************************************************)
(* Stream Begin Message: 16 bytes                                          *)
(***************************************************************************)

StreamBeginMessage ==
    [ nextSequenceNumber : Sample(8),
      maxSequenceNumber  : Sample(8) ]

EncodeStreamBeginMessage(message) ==
    message.nextSequenceNumber
        \o message.maxSequenceNumber

DecodeStreamBeginMessage(bytes) ==
    LET nextSequenceNumber == ReadBytes(bytes, 8) IN IF ~nextSequenceNumber.ok THEN Fail ELSE
    LET maxSequenceNumber == ReadBytes(nextSequenceNumber.rest, 8) IN IF ~maxSequenceNumber.ok THEN Fail ELSE
    Ok([ nextSequenceNumber |-> nextSequenceNumber.value,
         maxSequenceNumber  |-> maxSequenceNumber.value ], maxSequenceNumber.rest)

ZeroStreamBeginMessage ==
    [ nextSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      maxSequenceNumber  |-> [i \in 1 .. 8 |-> 0] ]

(* Stream Begin Message at zero, then each field in turn at the values it is checked at *)
CheckedStreamBeginMessage ==
    { ZeroStreamBeginMessage }
        \cup { [ZeroStreamBeginMessage EXCEPT !.nextSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroStreamBeginMessage EXCEPT !.maxSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Stream Rejected Message: 1 bytes                                        *)
(***************************************************************************)

StreamRejectedMessage ==
    [ streamRejectCode : Sample(1) ]

EncodeStreamRejectedMessage(message) ==
    message.streamRejectCode

DecodeStreamRejectedMessage(bytes) ==
    LET streamRejectCode == ReadBytes(bytes, 1) IN IF ~streamRejectCode.ok THEN Fail ELSE
    Ok([ streamRejectCode |-> streamRejectCode.value ], streamRejectCode.rest)

ZeroStreamRejectedMessage ==
    [ streamRejectCode |-> [i \in 1 .. 1 |-> 0] ]

(* Stream Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedStreamRejectedMessage ==
    { ZeroStreamRejectedMessage }
        \cup { [ZeroStreamRejectedMessage EXCEPT !.streamRejectCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Stream Complete Message: 8 bytes                                        *)
(***************************************************************************)

StreamCompleteMessage ==
    [ totalSequenceCount : Sample(8) ]

EncodeStreamCompleteMessage(message) ==
    message.totalSequenceCount

DecodeStreamCompleteMessage(bytes) ==
    LET totalSequenceCount == ReadBytes(bytes, 8) IN IF ~totalSequenceCount.ok THEN Fail ELSE
    Ok([ totalSequenceCount |-> totalSequenceCount.value ], totalSequenceCount.rest)

ZeroStreamCompleteMessage ==
    [ totalSequenceCount |-> [i \in 1 .. 8 |-> 0] ]

(* Stream Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedStreamCompleteMessage ==
    { ZeroStreamCompleteMessage }
        \cup { [ZeroStreamCompleteMessage EXCEPT !.totalSequenceCount = one] : one \in Sample(8) }

(***************************************************************************)
(* Active Risk Threshold State Message: 38 bytes                           *)
(***************************************************************************)

ActiveRiskThresholdStateMessage ==
    [ clordidOptional   : Sample(20),
      underlier         : Sample(6),
      efid              : Sample(4),
      thresholdQuantity : Sample(4),
      unackedQuantity   : Sample(4) ]

EncodeActiveRiskThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlier
        \o message.efid
        \o message.thresholdQuantity
        \o message.unackedQuantity

DecodeActiveRiskThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlier == ReadBytes(clordidOptional.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET efid == ReadBytes(underlier.rest, 4) IN IF ~efid.ok THEN Fail ELSE
    LET thresholdQuantity == ReadBytes(efid.rest, 4) IN IF ~thresholdQuantity.ok THEN Fail ELSE
    LET unackedQuantity == ReadBytes(thresholdQuantity.rest, 4) IN IF ~unackedQuantity.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlier         |-> underlier.value,
         efid              |-> efid.value,
         thresholdQuantity |-> thresholdQuantity.value,
         unackedQuantity   |-> unackedQuantity.value ], unackedQuantity.rest)

ZeroActiveRiskThresholdStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlier         |-> [i \in 1 .. 6 |-> 0],
      efid              |-> [i \in 1 .. 4 |-> 0],
      thresholdQuantity |-> [i \in 1 .. 4 |-> 0],
      unackedQuantity   |-> [i \in 1 .. 4 |-> 0] ]

(* Active Risk Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedActiveRiskThresholdStateMessage ==
    { ZeroActiveRiskThresholdStateMessage }
        \cup { [ZeroActiveRiskThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroActiveRiskThresholdStateMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroActiveRiskThresholdStateMessage EXCEPT !.efid = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskThresholdStateMessage EXCEPT !.thresholdQuantity = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskThresholdStateMessage EXCEPT !.unackedQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Active Risk Threshold Change Rejected Message: 36 bytes                 *)
(***************************************************************************)

ActiveRiskThresholdChangeRejectedMessage ==
    [ clordid           : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      thresholdQuantity : Sample(4),
      rejectReason      : Sample(2) ]

EncodeActiveRiskThresholdChangeRejectedMessage(message) ==
    message.clordid
        \o message.underlierOptional
        \o message.efidOptional
        \o message.thresholdQuantity
        \o message.rejectReason

DecodeActiveRiskThresholdChangeRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordid.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET thresholdQuantity == ReadBytes(efidOptional.rest, 4) IN IF ~thresholdQuantity.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(thresholdQuantity.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid           |-> clordid.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         thresholdQuantity |-> thresholdQuantity.value,
         rejectReason      |-> rejectReason.value ], rejectReason.rest)

ZeroActiveRiskThresholdChangeRejectedMessage ==
    [ clordid           |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      thresholdQuantity |-> [i \in 1 .. 4 |-> 0],
      rejectReason      |-> [i \in 1 .. 2 |-> 0] ]

(* Active Risk Threshold Change Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedActiveRiskThresholdChangeRejectedMessage ==
    { ZeroActiveRiskThresholdChangeRejectedMessage }
        \cup { [ZeroActiveRiskThresholdChangeRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroActiveRiskThresholdChangeRejectedMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroActiveRiskThresholdChangeRejectedMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskThresholdChangeRejectedMessage EXCEPT !.thresholdQuantity = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskThresholdChangeRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Active Risk Acknowledged Message: 38 bytes                              *)
(***************************************************************************)

ActiveRiskAcknowledgedMessage ==
    [ clordid         : Sample(20),
      underlier       : Sample(6),
      efid            : Sample(4),
      quantity        : Sample(4),
      unackedQuantity : Sample(4) ]

EncodeActiveRiskAcknowledgedMessage(message) ==
    message.clordid
        \o message.underlier
        \o message.efid
        \o message.quantity
        \o message.unackedQuantity

DecodeActiveRiskAcknowledgedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlier == ReadBytes(clordid.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET efid == ReadBytes(underlier.rest, 4) IN IF ~efid.ok THEN Fail ELSE
    LET quantity == ReadBytes(efid.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET unackedQuantity == ReadBytes(quantity.rest, 4) IN IF ~unackedQuantity.ok THEN Fail ELSE
    Ok([ clordid         |-> clordid.value,
         underlier       |-> underlier.value,
         efid            |-> efid.value,
         quantity        |-> quantity.value,
         unackedQuantity |-> unackedQuantity.value ], unackedQuantity.rest)

ZeroActiveRiskAcknowledgedMessage ==
    [ clordid         |-> [i \in 1 .. 20 |-> 0],
      underlier       |-> [i \in 1 .. 6 |-> 0],
      efid            |-> [i \in 1 .. 4 |-> 0],
      quantity        |-> [i \in 1 .. 4 |-> 0],
      unackedQuantity |-> [i \in 1 .. 4 |-> 0] ]

(* Active Risk Acknowledged Message at zero, then each field in turn at the values it is checked at *)
CheckedActiveRiskAcknowledgedMessage ==
    { ZeroActiveRiskAcknowledgedMessage }
        \cup { [ZeroActiveRiskAcknowledgedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroActiveRiskAcknowledgedMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroActiveRiskAcknowledgedMessage EXCEPT !.efid = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskAcknowledgedMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskAcknowledgedMessage EXCEPT !.unackedQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Active Risk Acknowledge Rejected Message: 36 bytes                      *)
(***************************************************************************)

ActiveRiskAcknowledgeRejectedMessage ==
    [ clordid           : Sample(20),
      underlier         : Sample(6),
      efid              : Sample(4),
      thresholdQuantity : Sample(4),
      rejectReason      : Sample(2) ]

EncodeActiveRiskAcknowledgeRejectedMessage(message) ==
    message.clordid
        \o message.underlier
        \o message.efid
        \o message.thresholdQuantity
        \o message.rejectReason

DecodeActiveRiskAcknowledgeRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlier == ReadBytes(clordid.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET efid == ReadBytes(underlier.rest, 4) IN IF ~efid.ok THEN Fail ELSE
    LET thresholdQuantity == ReadBytes(efid.rest, 4) IN IF ~thresholdQuantity.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(thresholdQuantity.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid           |-> clordid.value,
         underlier         |-> underlier.value,
         efid              |-> efid.value,
         thresholdQuantity |-> thresholdQuantity.value,
         rejectReason      |-> rejectReason.value ], rejectReason.rest)

ZeroActiveRiskAcknowledgeRejectedMessage ==
    [ clordid           |-> [i \in 1 .. 20 |-> 0],
      underlier         |-> [i \in 1 .. 6 |-> 0],
      efid              |-> [i \in 1 .. 4 |-> 0],
      thresholdQuantity |-> [i \in 1 .. 4 |-> 0],
      rejectReason      |-> [i \in 1 .. 2 |-> 0] ]

(* Active Risk Acknowledge Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedActiveRiskAcknowledgeRejectedMessage ==
    { ZeroActiveRiskAcknowledgeRejectedMessage }
        \cup { [ZeroActiveRiskAcknowledgeRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroActiveRiskAcknowledgeRejectedMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroActiveRiskAcknowledgeRejectedMessage EXCEPT !.efid = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskAcknowledgeRejectedMessage EXCEPT !.thresholdQuantity = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskAcknowledgeRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Active Risk Quantity Update Notification Message: 67 bytes              *)
(***************************************************************************)

ActiveRiskQuantityUpdateNotificationMessage ==
    [ sendingTime      : Sample(8),
      transactTime     : Sample(8),
      orderId          : Sample(8),
      trdMatchId       : Sample(8),
      efid             : Sample(4),
      underlier        : Sample(6),
      optionSecurityId : Sample(8),
      side             : Sample(1),
      lastPx           : Sample(8),
      lastQty          : Sample(4),
      unackedQuantity  : Sample(4) ]

EncodeActiveRiskQuantityUpdateNotificationMessage(message) ==
    message.sendingTime
        \o message.transactTime
        \o message.orderId
        \o message.trdMatchId
        \o message.efid
        \o message.underlier
        \o message.optionSecurityId
        \o message.side
        \o message.lastPx
        \o message.lastQty
        \o message.unackedQuantity

DecodeActiveRiskQuantityUpdateNotificationMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET orderId == ReadBytes(transactTime.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(orderId.rest, 8) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET efid == ReadBytes(trdMatchId.rest, 4) IN IF ~efid.ok THEN Fail ELSE
    LET underlier == ReadBytes(efid.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET optionSecurityId == ReadBytes(underlier.rest, 8) IN IF ~optionSecurityId.ok THEN Fail ELSE
    LET side == ReadBytes(optionSecurityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET lastPx == ReadBytes(side.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET unackedQuantity == ReadBytes(lastQty.rest, 4) IN IF ~unackedQuantity.ok THEN Fail ELSE
    Ok([ sendingTime      |-> sendingTime.value,
         transactTime     |-> transactTime.value,
         orderId          |-> orderId.value,
         trdMatchId       |-> trdMatchId.value,
         efid             |-> efid.value,
         underlier        |-> underlier.value,
         optionSecurityId |-> optionSecurityId.value,
         side             |-> side.value,
         lastPx           |-> lastPx.value,
         lastQty          |-> lastQty.value,
         unackedQuantity  |-> unackedQuantity.value ], unackedQuantity.rest)

ZeroActiveRiskQuantityUpdateNotificationMessage ==
    [ sendingTime      |-> [i \in 1 .. 8 |-> 0],
      transactTime     |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      trdMatchId       |-> [i \in 1 .. 8 |-> 0],
      efid             |-> [i \in 1 .. 4 |-> 0],
      underlier        |-> [i \in 1 .. 6 |-> 0],
      optionSecurityId |-> [i \in 1 .. 8 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0],
      lastPx           |-> [i \in 1 .. 8 |-> 0],
      lastQty          |-> [i \in 1 .. 4 |-> 0],
      unackedQuantity  |-> [i \in 1 .. 4 |-> 0] ]

(* Active Risk Quantity Update Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedActiveRiskQuantityUpdateNotificationMessage ==
    { ZeroActiveRiskQuantityUpdateNotificationMessage }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.trdMatchId = one] : one \in Sample(8) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.efid = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.optionSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroActiveRiskQuantityUpdateNotificationMessage EXCEPT !.unackedQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Cp Volume Threshold State Message: 44 bytes                             *)
(***************************************************************************)

CpVolumeThresholdStateMessage ==
    [ clordidOptional      : Sample(20),
      underlierOptional    : Sample(6),
      efidOptional         : Sample(4),
      riskGroupId          : Sample(2),
      volume               : Sample(8),
      periodInMilliSeconds : Sample(4) ]

EncodeCpVolumeThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.volume
        \o message.periodInMilliSeconds

DecodeCpVolumeThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET volume == ReadBytes(riskGroupId.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET periodInMilliSeconds == ReadBytes(volume.rest, 4) IN IF ~periodInMilliSeconds.ok THEN Fail ELSE
    Ok([ clordidOptional      |-> clordidOptional.value,
         underlierOptional    |-> underlierOptional.value,
         efidOptional         |-> efidOptional.value,
         riskGroupId          |-> riskGroupId.value,
         volume               |-> volume.value,
         periodInMilliSeconds |-> periodInMilliSeconds.value ], periodInMilliSeconds.rest)

ZeroCpVolumeThresholdStateMessage ==
    [ clordidOptional      |-> [i \in 1 .. 20 |-> 0],
      underlierOptional    |-> [i \in 1 .. 6 |-> 0],
      efidOptional         |-> [i \in 1 .. 4 |-> 0],
      riskGroupId          |-> [i \in 1 .. 2 |-> 0],
      volume               |-> [i \in 1 .. 8 |-> 0],
      periodInMilliSeconds |-> [i \in 1 .. 4 |-> 0] ]

(* Cp Volume Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpVolumeThresholdStateMessage ==
    { ZeroCpVolumeThresholdStateMessage }
        \cup { [ZeroCpVolumeThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpVolumeThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpVolumeThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpVolumeThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpVolumeThresholdStateMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroCpVolumeThresholdStateMessage EXCEPT !.periodInMilliSeconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Cp Executed Notional Threshold State Message: 44 bytes                  *)
(***************************************************************************)

CpExecutedNotionalThresholdStateMessage ==
    [ clordidOptional      : Sample(20),
      underlierOptional    : Sample(6),
      efidOptional         : Sample(4),
      riskGroupId          : Sample(2),
      priceInDollars       : Sample(8),
      periodInMilliSeconds : Sample(4) ]

EncodeCpExecutedNotionalThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.priceInDollars
        \o message.periodInMilliSeconds

DecodeCpExecutedNotionalThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET priceInDollars == ReadBytes(riskGroupId.rest, 8) IN IF ~priceInDollars.ok THEN Fail ELSE
    LET periodInMilliSeconds == ReadBytes(priceInDollars.rest, 4) IN IF ~periodInMilliSeconds.ok THEN Fail ELSE
    Ok([ clordidOptional      |-> clordidOptional.value,
         underlierOptional    |-> underlierOptional.value,
         efidOptional         |-> efidOptional.value,
         riskGroupId          |-> riskGroupId.value,
         priceInDollars       |-> priceInDollars.value,
         periodInMilliSeconds |-> periodInMilliSeconds.value ], periodInMilliSeconds.rest)

ZeroCpExecutedNotionalThresholdStateMessage ==
    [ clordidOptional      |-> [i \in 1 .. 20 |-> 0],
      underlierOptional    |-> [i \in 1 .. 6 |-> 0],
      efidOptional         |-> [i \in 1 .. 4 |-> 0],
      riskGroupId          |-> [i \in 1 .. 2 |-> 0],
      priceInDollars       |-> [i \in 1 .. 8 |-> 0],
      periodInMilliSeconds |-> [i \in 1 .. 4 |-> 0] ]

(* Cp Executed Notional Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpExecutedNotionalThresholdStateMessage ==
    { ZeroCpExecutedNotionalThresholdStateMessage }
        \cup { [ZeroCpExecutedNotionalThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpExecutedNotionalThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpExecutedNotionalThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpExecutedNotionalThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpExecutedNotionalThresholdStateMessage EXCEPT !.priceInDollars = one] : one \in Sample(8) }
        \cup { [ZeroCpExecutedNotionalThresholdStateMessage EXCEPT !.periodInMilliSeconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Cp Total Executions Threshold State Message: 40 bytes                   *)
(***************************************************************************)

CpTotalExecutionsThresholdStateMessage ==
    [ clordidOptional      : Sample(20),
      underlierOptional    : Sample(6),
      efidOptional         : Sample(4),
      riskGroupId          : Sample(2),
      totalExecutions      : Sample(4),
      periodInMilliSeconds : Sample(4) ]

EncodeCpTotalExecutionsThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.totalExecutions
        \o message.periodInMilliSeconds

DecodeCpTotalExecutionsThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET totalExecutions == ReadBytes(riskGroupId.rest, 4) IN IF ~totalExecutions.ok THEN Fail ELSE
    LET periodInMilliSeconds == ReadBytes(totalExecutions.rest, 4) IN IF ~periodInMilliSeconds.ok THEN Fail ELSE
    Ok([ clordidOptional      |-> clordidOptional.value,
         underlierOptional    |-> underlierOptional.value,
         efidOptional         |-> efidOptional.value,
         riskGroupId          |-> riskGroupId.value,
         totalExecutions      |-> totalExecutions.value,
         periodInMilliSeconds |-> periodInMilliSeconds.value ], periodInMilliSeconds.rest)

ZeroCpTotalExecutionsThresholdStateMessage ==
    [ clordidOptional      |-> [i \in 1 .. 20 |-> 0],
      underlierOptional    |-> [i \in 1 .. 6 |-> 0],
      efidOptional         |-> [i \in 1 .. 4 |-> 0],
      riskGroupId          |-> [i \in 1 .. 2 |-> 0],
      totalExecutions      |-> [i \in 1 .. 4 |-> 0],
      periodInMilliSeconds |-> [i \in 1 .. 4 |-> 0] ]

(* Cp Total Executions Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpTotalExecutionsThresholdStateMessage ==
    { ZeroCpTotalExecutionsThresholdStateMessage }
        \cup { [ZeroCpTotalExecutionsThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpTotalExecutionsThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpTotalExecutionsThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpTotalExecutionsThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpTotalExecutionsThresholdStateMessage EXCEPT !.totalExecutions = one] : one \in Sample(4) }
        \cup { [ZeroCpTotalExecutionsThresholdStateMessage EXCEPT !.periodInMilliSeconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Cp Percent Outstanding Contracts Threshold State Message: 38 bytes      *)
(***************************************************************************)

CpPercentOutstandingContractsThresholdStateMessage ==
    [ clordidOptional      : Sample(20),
      underlierOptional    : Sample(6),
      efidOptional         : Sample(4),
      percent              : Sample(4),
      periodInMilliSeconds : Sample(4) ]

EncodeCpPercentOutstandingContractsThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.percent
        \o message.periodInMilliSeconds

DecodeCpPercentOutstandingContractsThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET percent == ReadBytes(efidOptional.rest, 4) IN IF ~percent.ok THEN Fail ELSE
    LET periodInMilliSeconds == ReadBytes(percent.rest, 4) IN IF ~periodInMilliSeconds.ok THEN Fail ELSE
    Ok([ clordidOptional      |-> clordidOptional.value,
         underlierOptional    |-> underlierOptional.value,
         efidOptional         |-> efidOptional.value,
         percent              |-> percent.value,
         periodInMilliSeconds |-> periodInMilliSeconds.value ], periodInMilliSeconds.rest)

ZeroCpPercentOutstandingContractsThresholdStateMessage ==
    [ clordidOptional      |-> [i \in 1 .. 20 |-> 0],
      underlierOptional    |-> [i \in 1 .. 6 |-> 0],
      efidOptional         |-> [i \in 1 .. 4 |-> 0],
      percent              |-> [i \in 1 .. 4 |-> 0],
      periodInMilliSeconds |-> [i \in 1 .. 4 |-> 0] ]

(* Cp Percent Outstanding Contracts Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpPercentOutstandingContractsThresholdStateMessage ==
    { ZeroCpPercentOutstandingContractsThresholdStateMessage }
        \cup { [ZeroCpPercentOutstandingContractsThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpPercentOutstandingContractsThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpPercentOutstandingContractsThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpPercentOutstandingContractsThresholdStateMessage EXCEPT !.percent = one] : one \in Sample(4) }
        \cup { [ZeroCpPercentOutstandingContractsThresholdStateMessage EXCEPT !.periodInMilliSeconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Cp Breach Count Threshold State Message: 40 bytes                       *)
(***************************************************************************)

CpBreachCountThresholdStateMessage ==
    [ clordidOptional      : Sample(20),
      underlierOptional    : Sample(6),
      efidOptional         : Sample(4),
      riskGroupId          : Sample(2),
      count                : Sample(4),
      periodInMilliSeconds : Sample(4) ]

EncodeCpBreachCountThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.count
        \o message.periodInMilliSeconds

DecodeCpBreachCountThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET count == ReadBytes(riskGroupId.rest, 4) IN IF ~count.ok THEN Fail ELSE
    LET periodInMilliSeconds == ReadBytes(count.rest, 4) IN IF ~periodInMilliSeconds.ok THEN Fail ELSE
    Ok([ clordidOptional      |-> clordidOptional.value,
         underlierOptional    |-> underlierOptional.value,
         efidOptional         |-> efidOptional.value,
         riskGroupId          |-> riskGroupId.value,
         count                |-> count.value,
         periodInMilliSeconds |-> periodInMilliSeconds.value ], periodInMilliSeconds.rest)

ZeroCpBreachCountThresholdStateMessage ==
    [ clordidOptional      |-> [i \in 1 .. 20 |-> 0],
      underlierOptional    |-> [i \in 1 .. 6 |-> 0],
      efidOptional         |-> [i \in 1 .. 4 |-> 0],
      riskGroupId          |-> [i \in 1 .. 2 |-> 0],
      count                |-> [i \in 1 .. 4 |-> 0],
      periodInMilliSeconds |-> [i \in 1 .. 4 |-> 0] ]

(* Cp Breach Count Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpBreachCountThresholdStateMessage ==
    { ZeroCpBreachCountThresholdStateMessage }
        \cup { [ZeroCpBreachCountThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpBreachCountThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpBreachCountThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpBreachCountThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpBreachCountThresholdStateMessage EXCEPT !.count = one] : one \in Sample(4) }
        \cup { [ZeroCpBreachCountThresholdStateMessage EXCEPT !.periodInMilliSeconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Manual Cp Breach Trigger Pending Message: 32 bytes                      *)
(***************************************************************************)

ManualCpBreachTriggerPendingMessage ==
    [ clordid           : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2) ]

EncodeManualCpBreachTriggerPendingMessage(message) ==
    message.clordid
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId

DecodeManualCpBreachTriggerPendingMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordid.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    Ok([ clordid           |-> clordid.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value ], riskGroupId.rest)

ZeroManualCpBreachTriggerPendingMessage ==
    [ clordid           |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0] ]

(* Manual Cp Breach Trigger Pending Message at zero, then each field in turn at the values it is checked at *)
CheckedManualCpBreachTriggerPendingMessage ==
    { ZeroManualCpBreachTriggerPendingMessage }
        \cup { [ZeroManualCpBreachTriggerPendingMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroManualCpBreachTriggerPendingMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroManualCpBreachTriggerPendingMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroManualCpBreachTriggerPendingMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }

(***************************************************************************)
(* Manual Cp Breach Trigger Done Message: 44 bytes                         *)
(***************************************************************************)

ManualCpBreachTriggerDoneMessage ==
    [ clordid             : Sample(20),
      underlierOptional   : Sample(6),
      efidOptional        : Sample(4),
      riskGroupId         : Sample(2),
      breachId            : Sample(8),
      totalAffectedOrders : Sample(4) ]

EncodeManualCpBreachTriggerDoneMessage(message) ==
    message.clordid
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.breachId
        \o message.totalAffectedOrders

DecodeManualCpBreachTriggerDoneMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordid.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET breachId == ReadBytes(riskGroupId.rest, 8) IN IF ~breachId.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(breachId.rest, 4) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    Ok([ clordid             |-> clordid.value,
         underlierOptional   |-> underlierOptional.value,
         efidOptional        |-> efidOptional.value,
         riskGroupId         |-> riskGroupId.value,
         breachId            |-> breachId.value,
         totalAffectedOrders |-> totalAffectedOrders.value ], totalAffectedOrders.rest)

ZeroManualCpBreachTriggerDoneMessage ==
    [ clordid             |-> [i \in 1 .. 20 |-> 0],
      underlierOptional   |-> [i \in 1 .. 6 |-> 0],
      efidOptional        |-> [i \in 1 .. 4 |-> 0],
      riskGroupId         |-> [i \in 1 .. 2 |-> 0],
      breachId            |-> [i \in 1 .. 8 |-> 0],
      totalAffectedOrders |-> [i \in 1 .. 4 |-> 0] ]

(* Manual Cp Breach Trigger Done Message at zero, then each field in turn at the values it is checked at *)
CheckedManualCpBreachTriggerDoneMessage ==
    { ZeroManualCpBreachTriggerDoneMessage }
        \cup { [ZeroManualCpBreachTriggerDoneMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroManualCpBreachTriggerDoneMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroManualCpBreachTriggerDoneMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroManualCpBreachTriggerDoneMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroManualCpBreachTriggerDoneMessage EXCEPT !.breachId = one] : one \in Sample(8) }
        \cup { [ZeroManualCpBreachTriggerDoneMessage EXCEPT !.totalAffectedOrders = one] : one \in Sample(4) }

(***************************************************************************)
(* Risk Threshold Update Rejected Message: 23 bytes                        *)
(***************************************************************************)

RiskThresholdUpdateRejectedMessage ==
    [ clordid      : Sample(20),
      riskType     : Sample(1),
      rejectReason : Sample(2) ]

EncodeRiskThresholdUpdateRejectedMessage(message) ==
    message.clordid
        \o message.riskType
        \o message.rejectReason

DecodeRiskThresholdUpdateRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET riskType == ReadBytes(clordid.rest, 1) IN IF ~riskType.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(riskType.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid      |-> clordid.value,
         riskType     |-> riskType.value,
         rejectReason |-> rejectReason.value ], rejectReason.rest)

ZeroRiskThresholdUpdateRejectedMessage ==
    [ clordid      |-> [i \in 1 .. 20 |-> 0],
      riskType     |-> [i \in 1 .. 1 |-> 0],
      rejectReason |-> [i \in 1 .. 2 |-> 0] ]

(* Risk Threshold Update Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedRiskThresholdUpdateRejectedMessage ==
    { ZeroRiskThresholdUpdateRejectedMessage }
        \cup { [ZeroRiskThresholdUpdateRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroRiskThresholdUpdateRejectedMessage EXCEPT !.riskType = one] : one \in Sample(1) }
        \cup { [ZeroRiskThresholdUpdateRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Passive Risk Threshold Notification Message: 30 bytes                   *)
(***************************************************************************)

PassiveRiskThresholdNotificationMessage ==
    [ underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      ruleType          : Sample(1),
      latestPercentage  : Sample(1),
      breachIdOptional  : Sample(8),
      transactTime      : Sample(8) ]

EncodePassiveRiskThresholdNotificationMessage(message) ==
    message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.ruleType
        \o message.latestPercentage
        \o message.breachIdOptional
        \o message.transactTime

DecodePassiveRiskThresholdNotificationMessage(bytes) ==
    LET underlierOptional == ReadBytes(bytes, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET ruleType == ReadBytes(riskGroupId.rest, 1) IN IF ~ruleType.ok THEN Fail ELSE
    LET latestPercentage == ReadBytes(ruleType.rest, 1) IN IF ~latestPercentage.ok THEN Fail ELSE
    LET breachIdOptional == ReadBytes(latestPercentage.rest, 8) IN IF ~breachIdOptional.ok THEN Fail ELSE
    LET transactTime == ReadBytes(breachIdOptional.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    Ok([ underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         ruleType          |-> ruleType.value,
         latestPercentage  |-> latestPercentage.value,
         breachIdOptional  |-> breachIdOptional.value,
         transactTime      |-> transactTime.value ], transactTime.rest)

ZeroPassiveRiskThresholdNotificationMessage ==
    [ underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      ruleType          |-> [i \in 1 .. 1 |-> 0],
      latestPercentage  |-> [i \in 1 .. 1 |-> 0],
      breachIdOptional  |-> [i \in 1 .. 8 |-> 0],
      transactTime      |-> [i \in 1 .. 8 |-> 0] ]

(* Passive Risk Threshold Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedPassiveRiskThresholdNotificationMessage ==
    { ZeroPassiveRiskThresholdNotificationMessage }
        \cup { [ZeroPassiveRiskThresholdNotificationMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroPassiveRiskThresholdNotificationMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroPassiveRiskThresholdNotificationMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroPassiveRiskThresholdNotificationMessage EXCEPT !.ruleType = one] : one \in Sample(1) }
        \cup { [ZeroPassiveRiskThresholdNotificationMessage EXCEPT !.latestPercentage = one] : one \in Sample(1) }
        \cup { [ZeroPassiveRiskThresholdNotificationMessage EXCEPT !.breachIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroPassiveRiskThresholdNotificationMessage EXCEPT !.transactTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Single Order Allow Iso Orders State Message: 33 bytes                   *)
(***************************************************************************)

SingleOrderAllowIsoOrdersStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      allowIsoOrders    : Sample(1) ]

EncodeSingleOrderAllowIsoOrdersStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.allowIsoOrders

DecodeSingleOrderAllowIsoOrdersStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET allowIsoOrders == ReadBytes(riskGroupId.rest, 1) IN IF ~allowIsoOrders.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         allowIsoOrders    |-> allowIsoOrders.value ], allowIsoOrders.rest)

ZeroSingleOrderAllowIsoOrdersStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      allowIsoOrders    |-> [i \in 1 .. 1 |-> 0] ]

(* Single Order Allow Iso Orders State Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleOrderAllowIsoOrdersStateMessage ==
    { ZeroSingleOrderAllowIsoOrdersStateMessage }
        \cup { [ZeroSingleOrderAllowIsoOrdersStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroSingleOrderAllowIsoOrdersStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroSingleOrderAllowIsoOrdersStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroSingleOrderAllowIsoOrdersStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroSingleOrderAllowIsoOrdersStateMessage EXCEPT !.allowIsoOrders = one] : one \in Sample(1) }

(***************************************************************************)
(* Single Order Allow Orders In Crossed Market State Message: 33 bytes     *)
(***************************************************************************)

SingleOrderAllowOrdersInCrossedMarketStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      allowOrders       : Sample(1) ]

EncodeSingleOrderAllowOrdersInCrossedMarketStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.allowOrders

DecodeSingleOrderAllowOrdersInCrossedMarketStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET allowOrders == ReadBytes(riskGroupId.rest, 1) IN IF ~allowOrders.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         allowOrders       |-> allowOrders.value ], allowOrders.rest)

ZeroSingleOrderAllowOrdersInCrossedMarketStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      allowOrders       |-> [i \in 1 .. 1 |-> 0] ]

(* Single Order Allow Orders In Crossed Market State Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleOrderAllowOrdersInCrossedMarketStateMessage ==
    { ZeroSingleOrderAllowOrdersInCrossedMarketStateMessage }
        \cup { [ZeroSingleOrderAllowOrdersInCrossedMarketStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroSingleOrderAllowOrdersInCrossedMarketStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroSingleOrderAllowOrdersInCrossedMarketStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroSingleOrderAllowOrdersInCrossedMarketStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroSingleOrderAllowOrdersInCrossedMarketStateMessage EXCEPT !.allowOrders = one] : one \in Sample(1) }

(***************************************************************************)
(* Single Order Max Notional Threshold State Message: 40 bytes             *)
(***************************************************************************)

SingleOrderMaxNotionalThresholdStateMessage ==
    [ clordidOptional      : Sample(20),
      underlierOptional    : Sample(6),
      efidOptional         : Sample(4),
      riskGroupId          : Sample(2),
      maxNotionalInDollars : Sample(8) ]

EncodeSingleOrderMaxNotionalThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.maxNotionalInDollars

DecodeSingleOrderMaxNotionalThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET maxNotionalInDollars == ReadBytes(riskGroupId.rest, 8) IN IF ~maxNotionalInDollars.ok THEN Fail ELSE
    Ok([ clordidOptional      |-> clordidOptional.value,
         underlierOptional    |-> underlierOptional.value,
         efidOptional         |-> efidOptional.value,
         riskGroupId          |-> riskGroupId.value,
         maxNotionalInDollars |-> maxNotionalInDollars.value ], maxNotionalInDollars.rest)

ZeroSingleOrderMaxNotionalThresholdStateMessage ==
    [ clordidOptional      |-> [i \in 1 .. 20 |-> 0],
      underlierOptional    |-> [i \in 1 .. 6 |-> 0],
      efidOptional         |-> [i \in 1 .. 4 |-> 0],
      riskGroupId          |-> [i \in 1 .. 2 |-> 0],
      maxNotionalInDollars |-> [i \in 1 .. 8 |-> 0] ]

(* Single Order Max Notional Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleOrderMaxNotionalThresholdStateMessage ==
    { ZeroSingleOrderMaxNotionalThresholdStateMessage }
        \cup { [ZeroSingleOrderMaxNotionalThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroSingleOrderMaxNotionalThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroSingleOrderMaxNotionalThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroSingleOrderMaxNotionalThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroSingleOrderMaxNotionalThresholdStateMessage EXCEPT !.maxNotionalInDollars = one] : one \in Sample(8) }

(***************************************************************************)
(* Single Order Max Contracts Threshold State Message: 36 bytes            *)
(***************************************************************************)

SingleOrderMaxContractsThresholdStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      maxContracts      : Sample(4) ]

EncodeSingleOrderMaxContractsThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.maxContracts

DecodeSingleOrderMaxContractsThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET maxContracts == ReadBytes(riskGroupId.rest, 4) IN IF ~maxContracts.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         maxContracts      |-> maxContracts.value ], maxContracts.rest)

ZeroSingleOrderMaxContractsThresholdStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      maxContracts      |-> [i \in 1 .. 4 |-> 0] ]

(* Single Order Max Contracts Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleOrderMaxContractsThresholdStateMessage ==
    { ZeroSingleOrderMaxContractsThresholdStateMessage }
        \cup { [ZeroSingleOrderMaxContractsThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroSingleOrderMaxContractsThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroSingleOrderMaxContractsThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroSingleOrderMaxContractsThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroSingleOrderMaxContractsThresholdStateMessage EXCEPT !.maxContracts = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Order Allow Market Orders State Message: 33 bytes                *)
(***************************************************************************)

SingleOrderAllowMarketOrdersStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      marketOrders      : Sample(1) ]

EncodeSingleOrderAllowMarketOrdersStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.marketOrders

DecodeSingleOrderAllowMarketOrdersStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET marketOrders == ReadBytes(riskGroupId.rest, 1) IN IF ~marketOrders.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         marketOrders      |-> marketOrders.value ], marketOrders.rest)

ZeroSingleOrderAllowMarketOrdersStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      marketOrders      |-> [i \in 1 .. 1 |-> 0] ]

(* Single Order Allow Market Orders State Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleOrderAllowMarketOrdersStateMessage ==
    { ZeroSingleOrderAllowMarketOrdersStateMessage }
        \cup { [ZeroSingleOrderAllowMarketOrdersStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroSingleOrderAllowMarketOrdersStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroSingleOrderAllowMarketOrdersStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroSingleOrderAllowMarketOrdersStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroSingleOrderAllowMarketOrdersStateMessage EXCEPT !.marketOrders = one] : one \in Sample(1) }

(***************************************************************************)
(* Single Order Restricted Underlier State Message: 33 bytes               *)
(***************************************************************************)

SingleOrderRestrictedUnderlierStateMessage ==
    [ clordidOptional : Sample(20),
      underlier       : Sample(6),
      efidOptional    : Sample(4),
      riskGroupId     : Sample(2),
      restricted      : Sample(1) ]

EncodeSingleOrderRestrictedUnderlierStateMessage(message) ==
    message.clordidOptional
        \o message.underlier
        \o message.efidOptional
        \o message.riskGroupId
        \o message.restricted

DecodeSingleOrderRestrictedUnderlierStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlier == ReadBytes(clordidOptional.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlier.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET restricted == ReadBytes(riskGroupId.rest, 1) IN IF ~restricted.ok THEN Fail ELSE
    Ok([ clordidOptional |-> clordidOptional.value,
         underlier       |-> underlier.value,
         efidOptional    |-> efidOptional.value,
         riskGroupId     |-> riskGroupId.value,
         restricted      |-> restricted.value ], restricted.rest)

ZeroSingleOrderRestrictedUnderlierStateMessage ==
    [ clordidOptional |-> [i \in 1 .. 20 |-> 0],
      underlier       |-> [i \in 1 .. 6 |-> 0],
      efidOptional    |-> [i \in 1 .. 4 |-> 0],
      riskGroupId     |-> [i \in 1 .. 2 |-> 0],
      restricted      |-> [i \in 1 .. 1 |-> 0] ]

(* Single Order Restricted Underlier State Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleOrderRestrictedUnderlierStateMessage ==
    { ZeroSingleOrderRestrictedUnderlierStateMessage }
        \cup { [ZeroSingleOrderRestrictedUnderlierStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroSingleOrderRestrictedUnderlierStateMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroSingleOrderRestrictedUnderlierStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroSingleOrderRestrictedUnderlierStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroSingleOrderRestrictedUnderlierStateMessage EXCEPT !.restricted = one] : one \in Sample(1) }

(***************************************************************************)
(* Risk Settings Query Done Message: 24 bytes                              *)
(***************************************************************************)

RiskSettingsQueryDoneMessage ==
    [ clordid        : Sample(20),
      numberMsgsSent : Sample(4) ]

EncodeRiskSettingsQueryDoneMessage(message) ==
    message.clordid
        \o message.numberMsgsSent

DecodeRiskSettingsQueryDoneMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET numberMsgsSent == ReadBytes(clordid.rest, 4) IN IF ~numberMsgsSent.ok THEN Fail ELSE
    Ok([ clordid        |-> clordid.value,
         numberMsgsSent |-> numberMsgsSent.value ], numberMsgsSent.rest)

ZeroRiskSettingsQueryDoneMessage ==
    [ clordid        |-> [i \in 1 .. 20 |-> 0],
      numberMsgsSent |-> [i \in 1 .. 4 |-> 0] ]

(* Risk Settings Query Done Message at zero, then each field in turn at the values it is checked at *)
CheckedRiskSettingsQueryDoneMessage ==
    { ZeroRiskSettingsQueryDoneMessage }
        \cup { [ZeroRiskSettingsQueryDoneMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroRiskSettingsQueryDoneMessage EXCEPT !.numberMsgsSent = one] : one \in Sample(4) }

(***************************************************************************)
(* Risk Settings Query Rejected Message: 22 bytes                          *)
(***************************************************************************)

RiskSettingsQueryRejectedMessage ==
    [ clordid      : Sample(20),
      rejectReason : Sample(2) ]

EncodeRiskSettingsQueryRejectedMessage(message) ==
    message.clordid
        \o message.rejectReason

DecodeRiskSettingsQueryRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(clordid.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid      |-> clordid.value,
         rejectReason |-> rejectReason.value ], rejectReason.rest)

ZeroRiskSettingsQueryRejectedMessage ==
    [ clordid      |-> [i \in 1 .. 20 |-> 0],
      rejectReason |-> [i \in 1 .. 2 |-> 0] ]

(* Risk Settings Query Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedRiskSettingsQueryRejectedMessage ==
    { ZeroRiskSettingsQueryRejectedMessage }
        \cup { [ZeroRiskSettingsQueryRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroRiskSettingsQueryRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Manual Cp Breach Trigger Rejected Message: 34 bytes                     *)
(***************************************************************************)

ManualCpBreachTriggerRejectedMessage ==
    [ clordid           : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      rejectReason      : Sample(2) ]

EncodeManualCpBreachTriggerRejectedMessage(message) ==
    message.clordid
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.rejectReason

DecodeManualCpBreachTriggerRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordid.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(riskGroupId.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid           |-> clordid.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         rejectReason      |-> rejectReason.value ], rejectReason.rest)

ZeroManualCpBreachTriggerRejectedMessage ==
    [ clordid           |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      rejectReason      |-> [i \in 1 .. 2 |-> 0] ]

(* Manual Cp Breach Trigger Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedManualCpBreachTriggerRejectedMessage ==
    { ZeroManualCpBreachTriggerRejectedMessage }
        \cup { [ZeroManualCpBreachTriggerRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroManualCpBreachTriggerRejectedMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroManualCpBreachTriggerRejectedMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroManualCpBreachTriggerRejectedMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroManualCpBreachTriggerRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Breach Clear Rejected Message: 30 bytes                                 *)
(***************************************************************************)

BreachClearRejectedMessage ==
    [ clordid          : Sample(20),
      breachIdOptional : Sample(8),
      rejectReason     : Sample(2) ]

EncodeBreachClearRejectedMessage(message) ==
    message.clordid
        \o message.breachIdOptional
        \o message.rejectReason

DecodeBreachClearRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET breachIdOptional == ReadBytes(clordid.rest, 8) IN IF ~breachIdOptional.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(breachIdOptional.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid          |-> clordid.value,
         breachIdOptional |-> breachIdOptional.value,
         rejectReason     |-> rejectReason.value ], rejectReason.rest)

ZeroBreachClearRejectedMessage ==
    [ clordid          |-> [i \in 1 .. 20 |-> 0],
      breachIdOptional |-> [i \in 1 .. 8 |-> 0],
      rejectReason     |-> [i \in 1 .. 2 |-> 0] ]

(* Breach Clear Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedBreachClearRejectedMessage ==
    { ZeroBreachClearRejectedMessage }
        \cup { [ZeroBreachClearRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroBreachClearRejectedMessage EXCEPT !.breachIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroBreachClearRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Breach Cleared Message: 28 bytes                                        *)
(***************************************************************************)

BreachClearedMessage ==
    [ clordidOptional  : Sample(20),
      breachIdOptional : Sample(8) ]

EncodeBreachClearedMessage(message) ==
    message.clordidOptional
        \o message.breachIdOptional

DecodeBreachClearedMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET breachIdOptional == ReadBytes(clordidOptional.rest, 8) IN IF ~breachIdOptional.ok THEN Fail ELSE
    Ok([ clordidOptional  |-> clordidOptional.value,
         breachIdOptional |-> breachIdOptional.value ], breachIdOptional.rest)

ZeroBreachClearedMessage ==
    [ clordidOptional  |-> [i \in 1 .. 20 |-> 0],
      breachIdOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Breach Cleared Message at zero, then each field in turn at the values it is checked at *)
CheckedBreachClearedMessage ==
    { ZeroBreachClearedMessage }
        \cup { [ZeroBreachClearedMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroBreachClearedMessage EXCEPT !.breachIdOptional = one] : one \in Sample(8) }

(***************************************************************************)
(* Breach Clear All Accepted Message: 20 bytes                             *)
(***************************************************************************)

BreachClearAllAcceptedMessage ==
    [ clordid : Sample(20) ]

EncodeBreachClearAllAcceptedMessage(message) ==
    message.clordid

DecodeBreachClearAllAcceptedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    Ok([ clordid |-> clordid.value ], clordid.rest)

ZeroBreachClearAllAcceptedMessage ==
    [ clordid |-> [i \in 1 .. 20 |-> 0] ]

(* Breach Clear All Accepted Message at zero, then each field in turn at the values it is checked at *)
CheckedBreachClearAllAcceptedMessage ==
    { ZeroBreachClearAllAcceptedMessage }
        \cup { [ZeroBreachClearAllAcceptedMessage EXCEPT !.clordid = one] : one \in Sample(20) }

(***************************************************************************)
(* Breach Clear All Rejected Message: 22 bytes                             *)
(***************************************************************************)

BreachClearAllRejectedMessage ==
    [ clordid      : Sample(20),
      rejectReason : Sample(2) ]

EncodeBreachClearAllRejectedMessage(message) ==
    message.clordid
        \o message.rejectReason

DecodeBreachClearAllRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(clordid.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid      |-> clordid.value,
         rejectReason |-> rejectReason.value ], rejectReason.rest)

ZeroBreachClearAllRejectedMessage ==
    [ clordid      |-> [i \in 1 .. 20 |-> 0],
      rejectReason |-> [i \in 1 .. 2 |-> 0] ]

(* Breach Clear All Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedBreachClearAllRejectedMessage ==
    { ZeroBreachClearAllRejectedMessage }
        \cup { [ZeroBreachClearAllRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroBreachClearAllRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Breach Clear All By Efid Or Underlier Accepted Message: 30 bytes        *)
(***************************************************************************)

BreachClearAllByEfidOrUnderlierAcceptedMessage ==
    [ clordid           : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4) ]

EncodeBreachClearAllByEfidOrUnderlierAcceptedMessage(message) ==
    message.clordid
        \o message.underlierOptional
        \o message.efidOptional

DecodeBreachClearAllByEfidOrUnderlierAcceptedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordid.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    Ok([ clordid           |-> clordid.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value ], efidOptional.rest)

ZeroBreachClearAllByEfidOrUnderlierAcceptedMessage ==
    [ clordid           |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0] ]

(* Breach Clear All By Efid Or Underlier Accepted Message at zero, then each field in turn at the values it is checked at *)
CheckedBreachClearAllByEfidOrUnderlierAcceptedMessage ==
    { ZeroBreachClearAllByEfidOrUnderlierAcceptedMessage }
        \cup { [ZeroBreachClearAllByEfidOrUnderlierAcceptedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroBreachClearAllByEfidOrUnderlierAcceptedMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroBreachClearAllByEfidOrUnderlierAcceptedMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }

(***************************************************************************)
(* Breach Clear All By Efid Or Underlier Rejected Message: 32 bytes        *)
(***************************************************************************)

BreachClearAllByEfidOrUnderlierRejectedMessage ==
    [ clordid           : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      rejectReason      : Sample(2) ]

EncodeBreachClearAllByEfidOrUnderlierRejectedMessage(message) ==
    message.clordid
        \o message.underlierOptional
        \o message.efidOptional
        \o message.rejectReason

DecodeBreachClearAllByEfidOrUnderlierRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordid.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(efidOptional.rest, 2) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ clordid           |-> clordid.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         rejectReason      |-> rejectReason.value ], rejectReason.rest)

ZeroBreachClearAllByEfidOrUnderlierRejectedMessage ==
    [ clordid           |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      rejectReason      |-> [i \in 1 .. 2 |-> 0] ]

(* Breach Clear All By Efid Or Underlier Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedBreachClearAllByEfidOrUnderlierRejectedMessage ==
    { ZeroBreachClearAllByEfidOrUnderlierRejectedMessage }
        \cup { [ZeroBreachClearAllByEfidOrUnderlierRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroBreachClearAllByEfidOrUnderlierRejectedMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroBreachClearAllByEfidOrUnderlierRejectedMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroBreachClearAllByEfidOrUnderlierRejectedMessage EXCEPT !.rejectReason = one] : one \in Sample(2) }

(***************************************************************************)
(* Cp Gross Notional Threshold State Message: 40 bytes                     *)
(***************************************************************************)

CpGrossNotionalThresholdStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      priceInDollars    : Sample(8) ]

EncodeCpGrossNotionalThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.priceInDollars

DecodeCpGrossNotionalThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET priceInDollars == ReadBytes(riskGroupId.rest, 8) IN IF ~priceInDollars.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         priceInDollars    |-> priceInDollars.value ], priceInDollars.rest)

ZeroCpGrossNotionalThresholdStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      priceInDollars    |-> [i \in 1 .. 8 |-> 0] ]

(* Cp Gross Notional Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpGrossNotionalThresholdStateMessage ==
    { ZeroCpGrossNotionalThresholdStateMessage }
        \cup { [ZeroCpGrossNotionalThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpGrossNotionalThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpGrossNotionalThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpGrossNotionalThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpGrossNotionalThresholdStateMessage EXCEPT !.priceInDollars = one] : one \in Sample(8) }

(***************************************************************************)
(* Cp Market Order Gross Notional Threshold State Message: 40 bytes        *)
(***************************************************************************)

CpMarketOrderGrossNotionalThresholdStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      priceInDollars    : Sample(8) ]

EncodeCpMarketOrderGrossNotionalThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.priceInDollars

DecodeCpMarketOrderGrossNotionalThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET priceInDollars == ReadBytes(riskGroupId.rest, 8) IN IF ~priceInDollars.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         priceInDollars    |-> priceInDollars.value ], priceInDollars.rest)

ZeroCpMarketOrderGrossNotionalThresholdStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      priceInDollars    |-> [i \in 1 .. 8 |-> 0] ]

(* Cp Market Order Gross Notional Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpMarketOrderGrossNotionalThresholdStateMessage ==
    { ZeroCpMarketOrderGrossNotionalThresholdStateMessage }
        \cup { [ZeroCpMarketOrderGrossNotionalThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpMarketOrderGrossNotionalThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpMarketOrderGrossNotionalThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpMarketOrderGrossNotionalThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpMarketOrderGrossNotionalThresholdStateMessage EXCEPT !.priceInDollars = one] : one \in Sample(8) }

(***************************************************************************)
(* Cp Net Notional Threshold State Message: 40 bytes                       *)
(***************************************************************************)

CpNetNotionalThresholdStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      priceInDollars    : Sample(8) ]

EncodeCpNetNotionalThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.priceInDollars

DecodeCpNetNotionalThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET priceInDollars == ReadBytes(riskGroupId.rest, 8) IN IF ~priceInDollars.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         priceInDollars    |-> priceInDollars.value ], priceInDollars.rest)

ZeroCpNetNotionalThresholdStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      priceInDollars    |-> [i \in 1 .. 8 |-> 0] ]

(* Cp Net Notional Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpNetNotionalThresholdStateMessage ==
    { ZeroCpNetNotionalThresholdStateMessage }
        \cup { [ZeroCpNetNotionalThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpNetNotionalThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpNetNotionalThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpNetNotionalThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpNetNotionalThresholdStateMessage EXCEPT !.priceInDollars = one] : one \in Sample(8) }

(***************************************************************************)
(* Cp Market Order Net Notional Threshold State Message: 40 bytes          *)
(***************************************************************************)

CpMarketOrderNetNotionalThresholdStateMessage ==
    [ clordidOptional   : Sample(20),
      underlierOptional : Sample(6),
      efidOptional      : Sample(4),
      riskGroupId       : Sample(2),
      priceInDollars    : Sample(8) ]

EncodeCpMarketOrderNetNotionalThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.priceInDollars

DecodeCpMarketOrderNetNotionalThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET priceInDollars == ReadBytes(riskGroupId.rest, 8) IN IF ~priceInDollars.ok THEN Fail ELSE
    Ok([ clordidOptional   |-> clordidOptional.value,
         underlierOptional |-> underlierOptional.value,
         efidOptional      |-> efidOptional.value,
         riskGroupId       |-> riskGroupId.value,
         priceInDollars    |-> priceInDollars.value ], priceInDollars.rest)

ZeroCpMarketOrderNetNotionalThresholdStateMessage ==
    [ clordidOptional   |-> [i \in 1 .. 20 |-> 0],
      underlierOptional |-> [i \in 1 .. 6 |-> 0],
      efidOptional      |-> [i \in 1 .. 4 |-> 0],
      riskGroupId       |-> [i \in 1 .. 2 |-> 0],
      priceInDollars    |-> [i \in 1 .. 8 |-> 0] ]

(* Cp Market Order Net Notional Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpMarketOrderNetNotionalThresholdStateMessage ==
    { ZeroCpMarketOrderNetNotionalThresholdStateMessage }
        \cup { [ZeroCpMarketOrderNetNotionalThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpMarketOrderNetNotionalThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpMarketOrderNetNotionalThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpMarketOrderNetNotionalThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpMarketOrderNetNotionalThresholdStateMessage EXCEPT !.priceInDollars = one] : one \in Sample(8) }

(***************************************************************************)
(* Cp Duplicate Order Threshold State Message: 41 bytes                    *)
(***************************************************************************)

CpDuplicateOrderThresholdStateMessage ==
    [ clordidOptional         : Sample(20),
      underlierOptional       : Sample(6),
      efidOptional            : Sample(4),
      riskGroupId             : Sample(2),
      maxDupOrders            : Sample(4),
      useOrderPriceInDupCheck : Sample(1),
      periodInMilliSeconds    : Sample(4) ]

EncodeCpDuplicateOrderThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.maxDupOrders
        \o message.useOrderPriceInDupCheck
        \o message.periodInMilliSeconds

DecodeCpDuplicateOrderThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET maxDupOrders == ReadBytes(riskGroupId.rest, 4) IN IF ~maxDupOrders.ok THEN Fail ELSE
    LET useOrderPriceInDupCheck == ReadBytes(maxDupOrders.rest, 1) IN IF ~useOrderPriceInDupCheck.ok THEN Fail ELSE
    LET periodInMilliSeconds == ReadBytes(useOrderPriceInDupCheck.rest, 4) IN IF ~periodInMilliSeconds.ok THEN Fail ELSE
    Ok([ clordidOptional         |-> clordidOptional.value,
         underlierOptional       |-> underlierOptional.value,
         efidOptional            |-> efidOptional.value,
         riskGroupId             |-> riskGroupId.value,
         maxDupOrders            |-> maxDupOrders.value,
         useOrderPriceInDupCheck |-> useOrderPriceInDupCheck.value,
         periodInMilliSeconds    |-> periodInMilliSeconds.value ], periodInMilliSeconds.rest)

ZeroCpDuplicateOrderThresholdStateMessage ==
    [ clordidOptional         |-> [i \in 1 .. 20 |-> 0],
      underlierOptional       |-> [i \in 1 .. 6 |-> 0],
      efidOptional            |-> [i \in 1 .. 4 |-> 0],
      riskGroupId             |-> [i \in 1 .. 2 |-> 0],
      maxDupOrders            |-> [i \in 1 .. 4 |-> 0],
      useOrderPriceInDupCheck |-> [i \in 1 .. 1 |-> 0],
      periodInMilliSeconds    |-> [i \in 1 .. 4 |-> 0] ]

(* Cp Duplicate Order Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpDuplicateOrderThresholdStateMessage ==
    { ZeroCpDuplicateOrderThresholdStateMessage }
        \cup { [ZeroCpDuplicateOrderThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpDuplicateOrderThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpDuplicateOrderThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpDuplicateOrderThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpDuplicateOrderThresholdStateMessage EXCEPT !.maxDupOrders = one] : one \in Sample(4) }
        \cup { [ZeroCpDuplicateOrderThresholdStateMessage EXCEPT !.useOrderPriceInDupCheck = one] : one \in Sample(1) }
        \cup { [ZeroCpDuplicateOrderThresholdStateMessage EXCEPT !.periodInMilliSeconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Cp Order Rate Threshold State Message: 40 bytes                         *)
(***************************************************************************)

CpOrderRateThresholdStateMessage ==
    [ clordidOptional      : Sample(20),
      underlierOptional    : Sample(6),
      efidOptional         : Sample(4),
      riskGroupId          : Sample(2),
      maxOrderMsgs         : Sample(4),
      periodInMilliSeconds : Sample(4) ]

EncodeCpOrderRateThresholdStateMessage(message) ==
    message.clordidOptional
        \o message.underlierOptional
        \o message.efidOptional
        \o message.riskGroupId
        \o message.maxOrderMsgs
        \o message.periodInMilliSeconds

DecodeCpOrderRateThresholdStateMessage(bytes) ==
    LET clordidOptional == ReadBytes(bytes, 20) IN IF ~clordidOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(clordidOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(underlierOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(efidOptional.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET maxOrderMsgs == ReadBytes(riskGroupId.rest, 4) IN IF ~maxOrderMsgs.ok THEN Fail ELSE
    LET periodInMilliSeconds == ReadBytes(maxOrderMsgs.rest, 4) IN IF ~periodInMilliSeconds.ok THEN Fail ELSE
    Ok([ clordidOptional      |-> clordidOptional.value,
         underlierOptional    |-> underlierOptional.value,
         efidOptional         |-> efidOptional.value,
         riskGroupId          |-> riskGroupId.value,
         maxOrderMsgs         |-> maxOrderMsgs.value,
         periodInMilliSeconds |-> periodInMilliSeconds.value ], periodInMilliSeconds.rest)

ZeroCpOrderRateThresholdStateMessage ==
    [ clordidOptional      |-> [i \in 1 .. 20 |-> 0],
      underlierOptional    |-> [i \in 1 .. 6 |-> 0],
      efidOptional         |-> [i \in 1 .. 4 |-> 0],
      riskGroupId          |-> [i \in 1 .. 2 |-> 0],
      maxOrderMsgs         |-> [i \in 1 .. 4 |-> 0],
      periodInMilliSeconds |-> [i \in 1 .. 4 |-> 0] ]

(* Cp Order Rate Threshold State Message at zero, then each field in turn at the values it is checked at *)
CheckedCpOrderRateThresholdStateMessage ==
    { ZeroCpOrderRateThresholdStateMessage }
        \cup { [ZeroCpOrderRateThresholdStateMessage EXCEPT !.clordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroCpOrderRateThresholdStateMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroCpOrderRateThresholdStateMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroCpOrderRateThresholdStateMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroCpOrderRateThresholdStateMessage EXCEPT !.maxOrderMsgs = one] : one \in Sample(4) }
        \cup { [ZeroCpOrderRateThresholdStateMessage EXCEPT !.periodInMilliSeconds = one] : one \in Sample(4) }

(***************************************************************************)
(* Server Payload, selected by Template Id                                 *)
(***************************************************************************)

ActiveRiskThresholdStateMessageCode == 30  \* 0x1e
ActiveRiskThresholdChangeRejectedMessageCode == 31  \* 0x1f
ActiveRiskAcknowledgedMessageCode == 32  \* 0x20
ActiveRiskAcknowledgeRejectedMessageCode == 33  \* 0x21
ActiveRiskQuantityUpdateNotificationMessageCode == 34  \* 0x22
CpVolumeThresholdStateMessageCode == 35  \* 0x23
CpExecutedNotionalThresholdStateMessageCode == 36  \* 0x24
CpTotalExecutionsThresholdStateMessageCode == 37  \* 0x25
CpPercentOutstandingContractsThresholdStateMessageCode == 38  \* 0x26
CpBreachCountThresholdStateMessageCode == 39  \* 0x27
ManualCpBreachTriggerPendingMessageCode == 40  \* 0x28
ManualCpBreachTriggerDoneMessageCode == 41  \* 0x29
RiskThresholdUpdateRejectedMessageCode == 42  \* 0x2a
PassiveRiskThresholdNotificationMessageCode == 43  \* 0x2b
SingleOrderAllowIsoOrdersStateMessageCode == 44  \* 0x2c
SingleOrderAllowOrdersInCrossedMarketStateMessageCode == 45  \* 0x2d
SingleOrderMaxNotionalThresholdStateMessageCode == 46  \* 0x2e
SingleOrderMaxContractsThresholdStateMessageCode == 47  \* 0x2f
SingleOrderAllowMarketOrdersStateMessageCode == 66  \* 0x42
SingleOrderRestrictedUnderlierStateMessageCode == 67  \* 0x43
RiskSettingsQueryDoneMessageCode == 48  \* 0x30
RiskSettingsQueryRejectedMessageCode == 49  \* 0x31
ManualCpBreachTriggerRejectedMessageCode == 50  \* 0x32
BreachClearRejectedMessageCode == 51  \* 0x33
BreachClearedMessageCode == 52  \* 0x34
BreachClearAllAcceptedMessageCode == 53  \* 0x35
BreachClearAllRejectedMessageCode == 69  \* 0x45
BreachClearAllByEfidOrUnderlierAcceptedMessageCode == 54  \* 0x36
BreachClearAllByEfidOrUnderlierRejectedMessageCode == 68  \* 0x44
CpGrossNotionalThresholdStateMessageCode == 60  \* 0x3c
CpMarketOrderGrossNotionalThresholdStateMessageCode == 61  \* 0x3d
CpNetNotionalThresholdStateMessageCode == 62  \* 0x3e
CpMarketOrderNetNotionalThresholdStateMessageCode == 63  \* 0x3f
CpDuplicateOrderThresholdStateMessageCode == 64  \* 0x40
CpOrderRateThresholdStateMessageCode == 65  \* 0x41

ServerPayload ==
    [ tag : {ActiveRiskThresholdStateMessageCode}, body : ActiveRiskThresholdStateMessage ]
        \cup [ tag : {ActiveRiskThresholdChangeRejectedMessageCode}, body : ActiveRiskThresholdChangeRejectedMessage ]
        \cup [ tag : {ActiveRiskAcknowledgedMessageCode}, body : ActiveRiskAcknowledgedMessage ]
        \cup [ tag : {ActiveRiskAcknowledgeRejectedMessageCode}, body : ActiveRiskAcknowledgeRejectedMessage ]
        \cup [ tag : {ActiveRiskQuantityUpdateNotificationMessageCode}, body : ActiveRiskQuantityUpdateNotificationMessage ]
        \cup [ tag : {CpVolumeThresholdStateMessageCode}, body : CpVolumeThresholdStateMessage ]
        \cup [ tag : {CpExecutedNotionalThresholdStateMessageCode}, body : CpExecutedNotionalThresholdStateMessage ]
        \cup [ tag : {CpTotalExecutionsThresholdStateMessageCode}, body : CpTotalExecutionsThresholdStateMessage ]
        \cup [ tag : {CpPercentOutstandingContractsThresholdStateMessageCode}, body : CpPercentOutstandingContractsThresholdStateMessage ]
        \cup [ tag : {CpBreachCountThresholdStateMessageCode}, body : CpBreachCountThresholdStateMessage ]
        \cup [ tag : {ManualCpBreachTriggerPendingMessageCode}, body : ManualCpBreachTriggerPendingMessage ]
        \cup [ tag : {ManualCpBreachTriggerDoneMessageCode}, body : ManualCpBreachTriggerDoneMessage ]
        \cup [ tag : {RiskThresholdUpdateRejectedMessageCode}, body : RiskThresholdUpdateRejectedMessage ]
        \cup [ tag : {PassiveRiskThresholdNotificationMessageCode}, body : PassiveRiskThresholdNotificationMessage ]
        \cup [ tag : {SingleOrderAllowIsoOrdersStateMessageCode}, body : SingleOrderAllowIsoOrdersStateMessage ]
        \cup [ tag : {SingleOrderAllowOrdersInCrossedMarketStateMessageCode}, body : SingleOrderAllowOrdersInCrossedMarketStateMessage ]
        \cup [ tag : {SingleOrderMaxNotionalThresholdStateMessageCode}, body : SingleOrderMaxNotionalThresholdStateMessage ]
        \cup [ tag : {SingleOrderMaxContractsThresholdStateMessageCode}, body : SingleOrderMaxContractsThresholdStateMessage ]
        \cup [ tag : {SingleOrderAllowMarketOrdersStateMessageCode}, body : SingleOrderAllowMarketOrdersStateMessage ]
        \cup [ tag : {SingleOrderRestrictedUnderlierStateMessageCode}, body : SingleOrderRestrictedUnderlierStateMessage ]
        \cup [ tag : {RiskSettingsQueryDoneMessageCode}, body : RiskSettingsQueryDoneMessage ]
        \cup [ tag : {RiskSettingsQueryRejectedMessageCode}, body : RiskSettingsQueryRejectedMessage ]
        \cup [ tag : {ManualCpBreachTriggerRejectedMessageCode}, body : ManualCpBreachTriggerRejectedMessage ]
        \cup [ tag : {BreachClearRejectedMessageCode}, body : BreachClearRejectedMessage ]
        \cup [ tag : {BreachClearedMessageCode}, body : BreachClearedMessage ]
        \cup [ tag : {BreachClearAllAcceptedMessageCode}, body : BreachClearAllAcceptedMessage ]
        \cup [ tag : {BreachClearAllRejectedMessageCode}, body : BreachClearAllRejectedMessage ]
        \cup [ tag : {BreachClearAllByEfidOrUnderlierAcceptedMessageCode}, body : BreachClearAllByEfidOrUnderlierAcceptedMessage ]
        \cup [ tag : {BreachClearAllByEfidOrUnderlierRejectedMessageCode}, body : BreachClearAllByEfidOrUnderlierRejectedMessage ]
        \cup [ tag : {CpGrossNotionalThresholdStateMessageCode}, body : CpGrossNotionalThresholdStateMessage ]
        \cup [ tag : {CpMarketOrderGrossNotionalThresholdStateMessageCode}, body : CpMarketOrderGrossNotionalThresholdStateMessage ]
        \cup [ tag : {CpNetNotionalThresholdStateMessageCode}, body : CpNetNotionalThresholdStateMessage ]
        \cup [ tag : {CpMarketOrderNetNotionalThresholdStateMessageCode}, body : CpMarketOrderNetNotionalThresholdStateMessage ]
        \cup [ tag : {CpDuplicateOrderThresholdStateMessageCode}, body : CpDuplicateOrderThresholdStateMessage ]
        \cup [ tag : {CpOrderRateThresholdStateMessageCode}, body : CpOrderRateThresholdStateMessage ]

EncodeServerPayload(message) ==
    CASE message.tag = ActiveRiskThresholdStateMessageCode -> EncodeActiveRiskThresholdStateMessage(message.body)
      [] message.tag = ActiveRiskThresholdChangeRejectedMessageCode -> EncodeActiveRiskThresholdChangeRejectedMessage(message.body)
      [] message.tag = ActiveRiskAcknowledgedMessageCode -> EncodeActiveRiskAcknowledgedMessage(message.body)
      [] message.tag = ActiveRiskAcknowledgeRejectedMessageCode -> EncodeActiveRiskAcknowledgeRejectedMessage(message.body)
      [] message.tag = ActiveRiskQuantityUpdateNotificationMessageCode -> EncodeActiveRiskQuantityUpdateNotificationMessage(message.body)
      [] message.tag = CpVolumeThresholdStateMessageCode -> EncodeCpVolumeThresholdStateMessage(message.body)
      [] message.tag = CpExecutedNotionalThresholdStateMessageCode -> EncodeCpExecutedNotionalThresholdStateMessage(message.body)
      [] message.tag = CpTotalExecutionsThresholdStateMessageCode -> EncodeCpTotalExecutionsThresholdStateMessage(message.body)
      [] message.tag = CpPercentOutstandingContractsThresholdStateMessageCode -> EncodeCpPercentOutstandingContractsThresholdStateMessage(message.body)
      [] message.tag = CpBreachCountThresholdStateMessageCode -> EncodeCpBreachCountThresholdStateMessage(message.body)
      [] message.tag = ManualCpBreachTriggerPendingMessageCode -> EncodeManualCpBreachTriggerPendingMessage(message.body)
      [] message.tag = ManualCpBreachTriggerDoneMessageCode -> EncodeManualCpBreachTriggerDoneMessage(message.body)
      [] message.tag = RiskThresholdUpdateRejectedMessageCode -> EncodeRiskThresholdUpdateRejectedMessage(message.body)
      [] message.tag = PassiveRiskThresholdNotificationMessageCode -> EncodePassiveRiskThresholdNotificationMessage(message.body)
      [] message.tag = SingleOrderAllowIsoOrdersStateMessageCode -> EncodeSingleOrderAllowIsoOrdersStateMessage(message.body)
      [] message.tag = SingleOrderAllowOrdersInCrossedMarketStateMessageCode -> EncodeSingleOrderAllowOrdersInCrossedMarketStateMessage(message.body)
      [] message.tag = SingleOrderMaxNotionalThresholdStateMessageCode -> EncodeSingleOrderMaxNotionalThresholdStateMessage(message.body)
      [] message.tag = SingleOrderMaxContractsThresholdStateMessageCode -> EncodeSingleOrderMaxContractsThresholdStateMessage(message.body)
      [] message.tag = SingleOrderAllowMarketOrdersStateMessageCode -> EncodeSingleOrderAllowMarketOrdersStateMessage(message.body)
      [] message.tag = SingleOrderRestrictedUnderlierStateMessageCode -> EncodeSingleOrderRestrictedUnderlierStateMessage(message.body)
      [] message.tag = RiskSettingsQueryDoneMessageCode -> EncodeRiskSettingsQueryDoneMessage(message.body)
      [] message.tag = RiskSettingsQueryRejectedMessageCode -> EncodeRiskSettingsQueryRejectedMessage(message.body)
      [] message.tag = ManualCpBreachTriggerRejectedMessageCode -> EncodeManualCpBreachTriggerRejectedMessage(message.body)
      [] message.tag = BreachClearRejectedMessageCode -> EncodeBreachClearRejectedMessage(message.body)
      [] message.tag = BreachClearedMessageCode -> EncodeBreachClearedMessage(message.body)
      [] message.tag = BreachClearAllAcceptedMessageCode -> EncodeBreachClearAllAcceptedMessage(message.body)
      [] message.tag = BreachClearAllRejectedMessageCode -> EncodeBreachClearAllRejectedMessage(message.body)
      [] message.tag = BreachClearAllByEfidOrUnderlierAcceptedMessageCode -> EncodeBreachClearAllByEfidOrUnderlierAcceptedMessage(message.body)
      [] message.tag = BreachClearAllByEfidOrUnderlierRejectedMessageCode -> EncodeBreachClearAllByEfidOrUnderlierRejectedMessage(message.body)
      [] message.tag = CpGrossNotionalThresholdStateMessageCode -> EncodeCpGrossNotionalThresholdStateMessage(message.body)
      [] message.tag = CpMarketOrderGrossNotionalThresholdStateMessageCode -> EncodeCpMarketOrderGrossNotionalThresholdStateMessage(message.body)
      [] message.tag = CpNetNotionalThresholdStateMessageCode -> EncodeCpNetNotionalThresholdStateMessage(message.body)
      [] message.tag = CpMarketOrderNetNotionalThresholdStateMessageCode -> EncodeCpMarketOrderNetNotionalThresholdStateMessage(message.body)
      [] message.tag = CpDuplicateOrderThresholdStateMessageCode -> EncodeCpDuplicateOrderThresholdStateMessage(message.body)
      [] message.tag = CpOrderRateThresholdStateMessageCode -> EncodeCpOrderRateThresholdStateMessage(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = ActiveRiskThresholdStateMessageCode -> DecodeActiveRiskThresholdStateMessage(bytes)
              [] tag = ActiveRiskThresholdChangeRejectedMessageCode -> DecodeActiveRiskThresholdChangeRejectedMessage(bytes)
              [] tag = ActiveRiskAcknowledgedMessageCode -> DecodeActiveRiskAcknowledgedMessage(bytes)
              [] tag = ActiveRiskAcknowledgeRejectedMessageCode -> DecodeActiveRiskAcknowledgeRejectedMessage(bytes)
              [] tag = ActiveRiskQuantityUpdateNotificationMessageCode -> DecodeActiveRiskQuantityUpdateNotificationMessage(bytes)
              [] tag = CpVolumeThresholdStateMessageCode -> DecodeCpVolumeThresholdStateMessage(bytes)
              [] tag = CpExecutedNotionalThresholdStateMessageCode -> DecodeCpExecutedNotionalThresholdStateMessage(bytes)
              [] tag = CpTotalExecutionsThresholdStateMessageCode -> DecodeCpTotalExecutionsThresholdStateMessage(bytes)
              [] tag = CpPercentOutstandingContractsThresholdStateMessageCode -> DecodeCpPercentOutstandingContractsThresholdStateMessage(bytes)
              [] tag = CpBreachCountThresholdStateMessageCode -> DecodeCpBreachCountThresholdStateMessage(bytes)
              [] tag = ManualCpBreachTriggerPendingMessageCode -> DecodeManualCpBreachTriggerPendingMessage(bytes)
              [] tag = ManualCpBreachTriggerDoneMessageCode -> DecodeManualCpBreachTriggerDoneMessage(bytes)
              [] tag = RiskThresholdUpdateRejectedMessageCode -> DecodeRiskThresholdUpdateRejectedMessage(bytes)
              [] tag = PassiveRiskThresholdNotificationMessageCode -> DecodePassiveRiskThresholdNotificationMessage(bytes)
              [] tag = SingleOrderAllowIsoOrdersStateMessageCode -> DecodeSingleOrderAllowIsoOrdersStateMessage(bytes)
              [] tag = SingleOrderAllowOrdersInCrossedMarketStateMessageCode -> DecodeSingleOrderAllowOrdersInCrossedMarketStateMessage(bytes)
              [] tag = SingleOrderMaxNotionalThresholdStateMessageCode -> DecodeSingleOrderMaxNotionalThresholdStateMessage(bytes)
              [] tag = SingleOrderMaxContractsThresholdStateMessageCode -> DecodeSingleOrderMaxContractsThresholdStateMessage(bytes)
              [] tag = SingleOrderAllowMarketOrdersStateMessageCode -> DecodeSingleOrderAllowMarketOrdersStateMessage(bytes)
              [] tag = SingleOrderRestrictedUnderlierStateMessageCode -> DecodeSingleOrderRestrictedUnderlierStateMessage(bytes)
              [] tag = RiskSettingsQueryDoneMessageCode -> DecodeRiskSettingsQueryDoneMessage(bytes)
              [] tag = RiskSettingsQueryRejectedMessageCode -> DecodeRiskSettingsQueryRejectedMessage(bytes)
              [] tag = ManualCpBreachTriggerRejectedMessageCode -> DecodeManualCpBreachTriggerRejectedMessage(bytes)
              [] tag = BreachClearRejectedMessageCode -> DecodeBreachClearRejectedMessage(bytes)
              [] tag = BreachClearedMessageCode -> DecodeBreachClearedMessage(bytes)
              [] tag = BreachClearAllAcceptedMessageCode -> DecodeBreachClearAllAcceptedMessage(bytes)
              [] tag = BreachClearAllRejectedMessageCode -> DecodeBreachClearAllRejectedMessage(bytes)
              [] tag = BreachClearAllByEfidOrUnderlierAcceptedMessageCode -> DecodeBreachClearAllByEfidOrUnderlierAcceptedMessage(bytes)
              [] tag = BreachClearAllByEfidOrUnderlierRejectedMessageCode -> DecodeBreachClearAllByEfidOrUnderlierRejectedMessage(bytes)
              [] tag = CpGrossNotionalThresholdStateMessageCode -> DecodeCpGrossNotionalThresholdStateMessage(bytes)
              [] tag = CpMarketOrderGrossNotionalThresholdStateMessageCode -> DecodeCpMarketOrderGrossNotionalThresholdStateMessage(bytes)
              [] tag = CpNetNotionalThresholdStateMessageCode -> DecodeCpNetNotionalThresholdStateMessage(bytes)
              [] tag = CpMarketOrderNetNotionalThresholdStateMessageCode -> DecodeCpMarketOrderNetNotionalThresholdStateMessage(bytes)
              [] tag = CpDuplicateOrderThresholdStateMessageCode -> DecodeCpDuplicateOrderThresholdStateMessage(bytes)
              [] tag = CpOrderRateThresholdStateMessageCode -> DecodeCpOrderRateThresholdStateMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> ActiveRiskThresholdStateMessageCode, body |-> ZeroActiveRiskThresholdStateMessage]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> ActiveRiskThresholdStateMessageCode, body |-> one] : one \in CheckedActiveRiskThresholdStateMessage }
        \cup { [tag |-> ActiveRiskThresholdChangeRejectedMessageCode, body |-> one] : one \in CheckedActiveRiskThresholdChangeRejectedMessage }
        \cup { [tag |-> ActiveRiskAcknowledgedMessageCode, body |-> one] : one \in CheckedActiveRiskAcknowledgedMessage }
        \cup { [tag |-> ActiveRiskAcknowledgeRejectedMessageCode, body |-> one] : one \in CheckedActiveRiskAcknowledgeRejectedMessage }
        \cup { [tag |-> ActiveRiskQuantityUpdateNotificationMessageCode, body |-> one] : one \in CheckedActiveRiskQuantityUpdateNotificationMessage }
        \cup { [tag |-> CpVolumeThresholdStateMessageCode, body |-> one] : one \in CheckedCpVolumeThresholdStateMessage }
        \cup { [tag |-> CpExecutedNotionalThresholdStateMessageCode, body |-> one] : one \in CheckedCpExecutedNotionalThresholdStateMessage }
        \cup { [tag |-> CpTotalExecutionsThresholdStateMessageCode, body |-> one] : one \in CheckedCpTotalExecutionsThresholdStateMessage }
        \cup { [tag |-> CpPercentOutstandingContractsThresholdStateMessageCode, body |-> one] : one \in CheckedCpPercentOutstandingContractsThresholdStateMessage }
        \cup { [tag |-> CpBreachCountThresholdStateMessageCode, body |-> one] : one \in CheckedCpBreachCountThresholdStateMessage }
        \cup { [tag |-> ManualCpBreachTriggerPendingMessageCode, body |-> one] : one \in CheckedManualCpBreachTriggerPendingMessage }
        \cup { [tag |-> ManualCpBreachTriggerDoneMessageCode, body |-> one] : one \in CheckedManualCpBreachTriggerDoneMessage }
        \cup { [tag |-> RiskThresholdUpdateRejectedMessageCode, body |-> one] : one \in CheckedRiskThresholdUpdateRejectedMessage }
        \cup { [tag |-> PassiveRiskThresholdNotificationMessageCode, body |-> one] : one \in CheckedPassiveRiskThresholdNotificationMessage }
        \cup { [tag |-> SingleOrderAllowIsoOrdersStateMessageCode, body |-> one] : one \in CheckedSingleOrderAllowIsoOrdersStateMessage }
        \cup { [tag |-> SingleOrderAllowOrdersInCrossedMarketStateMessageCode, body |-> one] : one \in CheckedSingleOrderAllowOrdersInCrossedMarketStateMessage }
        \cup { [tag |-> SingleOrderMaxNotionalThresholdStateMessageCode, body |-> one] : one \in CheckedSingleOrderMaxNotionalThresholdStateMessage }
        \cup { [tag |-> SingleOrderMaxContractsThresholdStateMessageCode, body |-> one] : one \in CheckedSingleOrderMaxContractsThresholdStateMessage }
        \cup { [tag |-> SingleOrderAllowMarketOrdersStateMessageCode, body |-> one] : one \in CheckedSingleOrderAllowMarketOrdersStateMessage }
        \cup { [tag |-> SingleOrderRestrictedUnderlierStateMessageCode, body |-> one] : one \in CheckedSingleOrderRestrictedUnderlierStateMessage }
        \cup { [tag |-> RiskSettingsQueryDoneMessageCode, body |-> one] : one \in CheckedRiskSettingsQueryDoneMessage }
        \cup { [tag |-> RiskSettingsQueryRejectedMessageCode, body |-> one] : one \in CheckedRiskSettingsQueryRejectedMessage }
        \cup { [tag |-> ManualCpBreachTriggerRejectedMessageCode, body |-> one] : one \in CheckedManualCpBreachTriggerRejectedMessage }
        \cup { [tag |-> BreachClearRejectedMessageCode, body |-> one] : one \in CheckedBreachClearRejectedMessage }
        \cup { [tag |-> BreachClearedMessageCode, body |-> one] : one \in CheckedBreachClearedMessage }
        \cup { [tag |-> BreachClearAllAcceptedMessageCode, body |-> one] : one \in CheckedBreachClearAllAcceptedMessage }
        \cup { [tag |-> BreachClearAllRejectedMessageCode, body |-> one] : one \in CheckedBreachClearAllRejectedMessage }
        \cup { [tag |-> BreachClearAllByEfidOrUnderlierAcceptedMessageCode, body |-> one] : one \in CheckedBreachClearAllByEfidOrUnderlierAcceptedMessage }
        \cup { [tag |-> BreachClearAllByEfidOrUnderlierRejectedMessageCode, body |-> one] : one \in CheckedBreachClearAllByEfidOrUnderlierRejectedMessage }
        \cup { [tag |-> CpGrossNotionalThresholdStateMessageCode, body |-> one] : one \in CheckedCpGrossNotionalThresholdStateMessage }
        \cup { [tag |-> CpMarketOrderGrossNotionalThresholdStateMessageCode, body |-> one] : one \in CheckedCpMarketOrderGrossNotionalThresholdStateMessage }
        \cup { [tag |-> CpNetNotionalThresholdStateMessageCode, body |-> one] : one \in CheckedCpNetNotionalThresholdStateMessage }
        \cup { [tag |-> CpMarketOrderNetNotionalThresholdStateMessageCode, body |-> one] : one \in CheckedCpMarketOrderNetNotionalThresholdStateMessage }
        \cup { [tag |-> CpDuplicateOrderThresholdStateMessageCode, body |-> one] : one \in CheckedCpDuplicateOrderThresholdStateMessage }
        \cup { [tag |-> CpOrderRateThresholdStateMessageCode, body |-> one] : one \in CheckedCpOrderRateThresholdStateMessage }

(***************************************************************************)
(* Server Sbe Message                                                      *)
(***************************************************************************)

ServerSbeMessage ==
    [ blockLength   : Sample(2),
      schemaId      : Sample(1),
      version       : Sample(2),
      serverPayload : ServerPayload ]

EncodeServerSbeMessage(message) ==
    message.blockLength
        \o EncodeUIntBE(message.serverPayload.tag, 1)
        \o message.schemaId
        \o message.version
        \o EncodeServerPayload(message.serverPayload)

DecodeServerSbeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntBE(blockLength.rest, 1) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 1) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(templateId.value, version.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ blockLength   |-> blockLength.value,
         schemaId      |-> schemaId.value,
         version       |-> version.value,
         serverPayload |-> serverPayload.value ], serverPayload.rest)

ZeroServerSbeMessage ==
    [ blockLength   |-> [i \in 1 .. 2 |-> 0],
      schemaId      |-> [i \in 1 .. 1 |-> 0],
      version       |-> [i \in 1 .. 2 |-> 0],
      serverPayload |-> ZeroServerPayload ]

(* Server Sbe Message at zero, then each field in turn at the values it is checked at *)
CheckedServerSbeMessage ==
    { ZeroServerSbeMessage }
        \cup { [ZeroServerSbeMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroServerSbeMessage EXCEPT !.schemaId = one] : one \in Sample(1) }
        \cup { [ZeroServerSbeMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroServerSbeMessage EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

(***************************************************************************)
(* Sequenced Message                                                       *)
(***************************************************************************)

SequencedMessage ==
    [ serverSbeMessage : ServerSbeMessage ]

EncodeSequencedMessage(message) ==
    EncodeServerSbeMessage(message.serverSbeMessage)

DecodeSequencedMessage(bytes) ==
    LET serverSbeMessage == DecodeServerSbeMessage(bytes) IN IF ~serverSbeMessage.ok THEN Fail ELSE
    Ok([ serverSbeMessage |-> serverSbeMessage.value ], serverSbeMessage.rest)

ZeroSequencedMessage ==
    [ serverSbeMessage |-> ZeroServerSbeMessage ]

(* Sequenced Message at zero, then each field in turn at the values it is checked at *)
CheckedSequencedMessage ==
    { ZeroSequencedMessage }
        \cup { [ZeroSequencedMessage EXCEPT !.serverSbeMessage = one] : one \in CheckedServerSbeMessage }

(***************************************************************************)
(* Server Data, selected by Message Type                                   *)
(***************************************************************************)

HeartbeatMessageCode == 0  \* 0x00
LoginAcceptedMessageCode == 1  \* 0x01
LoginRejectedMessageCode == 2  \* 0x02
StartOfSessionMessageCode == 3  \* 0x03
EndOfSessionMessageCode == 4  \* 0x04
ReplayBeginMessageCode == 5  \* 0x05
ReplayRejectedMessageCode == 6  \* 0x06
ReplayCompleteMessageCode == 7  \* 0x07
StreamBeginMessageCode == 8  \* 0x08
StreamRejectedMessageCode == 9  \* 0x09
StreamCompleteMessageCode == 10  \* 0x0a
SequencedMessageCode == 11  \* 0x0b

ServerData ==
    [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {LoginAcceptedMessageCode}, body : LoginAcceptedMessage ]
        \cup [ tag : {LoginRejectedMessageCode}, body : LoginRejectedMessage ]
        \cup [ tag : {StartOfSessionMessageCode}, body : StartOfSessionMessage ]
        \cup [ tag : {EndOfSessionMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {ReplayBeginMessageCode}, body : ReplayBeginMessage ]
        \cup [ tag : {ReplayRejectedMessageCode}, body : ReplayRejectedMessage ]
        \cup [ tag : {ReplayCompleteMessageCode}, body : ReplayCompleteMessage ]
        \cup [ tag : {StreamBeginMessageCode}, body : StreamBeginMessage ]
        \cup [ tag : {StreamRejectedMessageCode}, body : StreamRejectedMessage ]
        \cup [ tag : {StreamCompleteMessageCode}, body : StreamCompleteMessage ]
        \cup [ tag : {SequencedMessageCode}, body : SequencedMessage ]

EncodeServerData(message) ==
    CASE message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = LoginAcceptedMessageCode -> EncodeLoginAcceptedMessage(message.body)
      [] message.tag = LoginRejectedMessageCode -> EncodeLoginRejectedMessage(message.body)
      [] message.tag = StartOfSessionMessageCode -> EncodeStartOfSessionMessage(message.body)
      [] message.tag = EndOfSessionMessageCode -> << >>
      [] message.tag = ReplayBeginMessageCode -> EncodeReplayBeginMessage(message.body)
      [] message.tag = ReplayRejectedMessageCode -> EncodeReplayRejectedMessage(message.body)
      [] message.tag = ReplayCompleteMessageCode -> EncodeReplayCompleteMessage(message.body)
      [] message.tag = StreamBeginMessageCode -> EncodeStreamBeginMessage(message.body)
      [] message.tag = StreamRejectedMessageCode -> EncodeStreamRejectedMessage(message.body)
      [] message.tag = StreamCompleteMessageCode -> EncodeStreamCompleteMessage(message.body)
      [] message.tag = SequencedMessageCode -> EncodeSequencedMessage(message.body)

DecodeServerData(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = LoginAcceptedMessageCode -> DecodeLoginAcceptedMessage(bytes)
              [] tag = LoginRejectedMessageCode -> DecodeLoginRejectedMessage(bytes)
              [] tag = StartOfSessionMessageCode -> DecodeStartOfSessionMessage(bytes)
              [] tag = EndOfSessionMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = ReplayBeginMessageCode -> DecodeReplayBeginMessage(bytes)
              [] tag = ReplayRejectedMessageCode -> DecodeReplayRejectedMessage(bytes)
              [] tag = ReplayCompleteMessageCode -> DecodeReplayCompleteMessage(bytes)
              [] tag = StreamBeginMessageCode -> DecodeStreamBeginMessage(bytes)
              [] tag = StreamRejectedMessageCode -> DecodeStreamRejectedMessage(bytes)
              [] tag = StreamCompleteMessageCode -> DecodeStreamCompleteMessage(bytes)
              [] tag = SequencedMessageCode -> DecodeSequencedMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerData == [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]

(* Each Server Data in turn, at the values the message it names is checked at *)
CheckedServerData ==
    { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> LoginAcceptedMessageCode, body |-> one] : one \in CheckedLoginAcceptedMessage }
        \cup { [tag |-> LoginRejectedMessageCode, body |-> one] : one \in CheckedLoginRejectedMessage }
        \cup { [tag |-> StartOfSessionMessageCode, body |-> one] : one \in CheckedStartOfSessionMessage }
        \cup { [tag |-> EndOfSessionMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> ReplayBeginMessageCode, body |-> one] : one \in CheckedReplayBeginMessage }
        \cup { [tag |-> ReplayRejectedMessageCode, body |-> one] : one \in CheckedReplayRejectedMessage }
        \cup { [tag |-> ReplayCompleteMessageCode, body |-> one] : one \in CheckedReplayCompleteMessage }
        \cup { [tag |-> StreamBeginMessageCode, body |-> one] : one \in CheckedStreamBeginMessage }
        \cup { [tag |-> StreamRejectedMessageCode, body |-> one] : one \in CheckedStreamRejectedMessage }
        \cup { [tag |-> StreamCompleteMessageCode, body |-> one] : one \in CheckedStreamCompleteMessage }
        \cup { [tag |-> SequencedMessageCode, body |-> one] : one \in CheckedSequencedMessage }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ messageLength : 0 .. 255,
      serverData    : ServerData ]

EncodeServerPacket(message) ==
    EncodeUIntBE(message.serverData.tag, 1)
        \o EncodeUIntBE(message.messageLength, 2)
        \o EncodeServerData(message.serverData)

DecodeServerPacket(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET messageLength == ReadUIntBE(messageType.rest, 2) IN IF ~messageLength.ok THEN Fail ELSE
    LET serverData == DecodeServerData(messageType.value, messageLength.rest) IN IF ~serverData.ok THEN Fail ELSE
    Ok([ messageLength |-> messageLength.value,
         serverData    |-> serverData.value ], serverData.rest)

ZeroServerPacket ==
    [ messageLength |-> 0,
      serverData    |-> ZeroServerData ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.messageLength = one] : one \in {0, 1, 255} }
        \cup { [ZeroServerPacket EXCEPT !.serverData = one] : one \in CheckedServerData }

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

(* Every Login Accepted Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginAcceptedMessage ==
    \A message \in CheckedLoginAcceptedMessage :
        LET read == DecodeLoginAcceptedMessage(EncodeLoginAcceptedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRejectedMessage ==
    \A message \in CheckedLoginRejectedMessage :
        LET read == DecodeLoginRejectedMessage(EncodeLoginRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Start Of Session Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStartOfSessionMessage ==
    \A message \in CheckedStartOfSessionMessage :
        LET read == DecodeStartOfSessionMessage(EncodeStartOfSessionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replay Begin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplayBeginMessage ==
    \A message \in CheckedReplayBeginMessage :
        LET read == DecodeReplayBeginMessage(EncodeReplayBeginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replay Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplayRejectedMessage ==
    \A message \in CheckedReplayRejectedMessage :
        LET read == DecodeReplayRejectedMessage(EncodeReplayRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replay Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplayCompleteMessage ==
    \A message \in CheckedReplayCompleteMessage :
        LET read == DecodeReplayCompleteMessage(EncodeReplayCompleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Begin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamBeginMessage ==
    \A message \in CheckedStreamBeginMessage :
        LET read == DecodeStreamBeginMessage(EncodeStreamBeginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamRejectedMessage ==
    \A message \in CheckedStreamRejectedMessage :
        LET read == DecodeStreamRejectedMessage(EncodeStreamRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamCompleteMessage ==
    \A message \in CheckedStreamCompleteMessage :
        LET read == DecodeStreamCompleteMessage(EncodeStreamCompleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Active Risk Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripActiveRiskThresholdStateMessage ==
    \A message \in CheckedActiveRiskThresholdStateMessage :
        LET read == DecodeActiveRiskThresholdStateMessage(EncodeActiveRiskThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Active Risk Threshold Change Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripActiveRiskThresholdChangeRejectedMessage ==
    \A message \in CheckedActiveRiskThresholdChangeRejectedMessage :
        LET read == DecodeActiveRiskThresholdChangeRejectedMessage(EncodeActiveRiskThresholdChangeRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Active Risk Acknowledged Message decodes back to what was encoded, and leaves nothing over *)
RoundTripActiveRiskAcknowledgedMessage ==
    \A message \in CheckedActiveRiskAcknowledgedMessage :
        LET read == DecodeActiveRiskAcknowledgedMessage(EncodeActiveRiskAcknowledgedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Active Risk Acknowledge Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripActiveRiskAcknowledgeRejectedMessage ==
    \A message \in CheckedActiveRiskAcknowledgeRejectedMessage :
        LET read == DecodeActiveRiskAcknowledgeRejectedMessage(EncodeActiveRiskAcknowledgeRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Active Risk Quantity Update Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripActiveRiskQuantityUpdateNotificationMessage ==
    \A message \in CheckedActiveRiskQuantityUpdateNotificationMessage :
        LET read == DecodeActiveRiskQuantityUpdateNotificationMessage(EncodeActiveRiskQuantityUpdateNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Volume Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpVolumeThresholdStateMessage ==
    \A message \in CheckedCpVolumeThresholdStateMessage :
        LET read == DecodeCpVolumeThresholdStateMessage(EncodeCpVolumeThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Executed Notional Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpExecutedNotionalThresholdStateMessage ==
    \A message \in CheckedCpExecutedNotionalThresholdStateMessage :
        LET read == DecodeCpExecutedNotionalThresholdStateMessage(EncodeCpExecutedNotionalThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Total Executions Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpTotalExecutionsThresholdStateMessage ==
    \A message \in CheckedCpTotalExecutionsThresholdStateMessage :
        LET read == DecodeCpTotalExecutionsThresholdStateMessage(EncodeCpTotalExecutionsThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Percent Outstanding Contracts Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpPercentOutstandingContractsThresholdStateMessage ==
    \A message \in CheckedCpPercentOutstandingContractsThresholdStateMessage :
        LET read == DecodeCpPercentOutstandingContractsThresholdStateMessage(EncodeCpPercentOutstandingContractsThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Breach Count Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpBreachCountThresholdStateMessage ==
    \A message \in CheckedCpBreachCountThresholdStateMessage :
        LET read == DecodeCpBreachCountThresholdStateMessage(EncodeCpBreachCountThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Manual Cp Breach Trigger Pending Message decodes back to what was encoded, and leaves nothing over *)
RoundTripManualCpBreachTriggerPendingMessage ==
    \A message \in CheckedManualCpBreachTriggerPendingMessage :
        LET read == DecodeManualCpBreachTriggerPendingMessage(EncodeManualCpBreachTriggerPendingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Manual Cp Breach Trigger Done Message decodes back to what was encoded, and leaves nothing over *)
RoundTripManualCpBreachTriggerDoneMessage ==
    \A message \in CheckedManualCpBreachTriggerDoneMessage :
        LET read == DecodeManualCpBreachTriggerDoneMessage(EncodeManualCpBreachTriggerDoneMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Threshold Update Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskThresholdUpdateRejectedMessage ==
    \A message \in CheckedRiskThresholdUpdateRejectedMessage :
        LET read == DecodeRiskThresholdUpdateRejectedMessage(EncodeRiskThresholdUpdateRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Passive Risk Threshold Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPassiveRiskThresholdNotificationMessage ==
    \A message \in CheckedPassiveRiskThresholdNotificationMessage :
        LET read == DecodePassiveRiskThresholdNotificationMessage(EncodePassiveRiskThresholdNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Order Allow Iso Orders State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleOrderAllowIsoOrdersStateMessage ==
    \A message \in CheckedSingleOrderAllowIsoOrdersStateMessage :
        LET read == DecodeSingleOrderAllowIsoOrdersStateMessage(EncodeSingleOrderAllowIsoOrdersStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Order Allow Orders In Crossed Market State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleOrderAllowOrdersInCrossedMarketStateMessage ==
    \A message \in CheckedSingleOrderAllowOrdersInCrossedMarketStateMessage :
        LET read == DecodeSingleOrderAllowOrdersInCrossedMarketStateMessage(EncodeSingleOrderAllowOrdersInCrossedMarketStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Order Max Notional Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleOrderMaxNotionalThresholdStateMessage ==
    \A message \in CheckedSingleOrderMaxNotionalThresholdStateMessage :
        LET read == DecodeSingleOrderMaxNotionalThresholdStateMessage(EncodeSingleOrderMaxNotionalThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Order Max Contracts Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleOrderMaxContractsThresholdStateMessage ==
    \A message \in CheckedSingleOrderMaxContractsThresholdStateMessage :
        LET read == DecodeSingleOrderMaxContractsThresholdStateMessage(EncodeSingleOrderMaxContractsThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Order Allow Market Orders State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleOrderAllowMarketOrdersStateMessage ==
    \A message \in CheckedSingleOrderAllowMarketOrdersStateMessage :
        LET read == DecodeSingleOrderAllowMarketOrdersStateMessage(EncodeSingleOrderAllowMarketOrdersStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Order Restricted Underlier State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleOrderRestrictedUnderlierStateMessage ==
    \A message \in CheckedSingleOrderRestrictedUnderlierStateMessage :
        LET read == DecodeSingleOrderRestrictedUnderlierStateMessage(EncodeSingleOrderRestrictedUnderlierStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Settings Query Done Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskSettingsQueryDoneMessage ==
    \A message \in CheckedRiskSettingsQueryDoneMessage :
        LET read == DecodeRiskSettingsQueryDoneMessage(EncodeRiskSettingsQueryDoneMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Settings Query Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskSettingsQueryRejectedMessage ==
    \A message \in CheckedRiskSettingsQueryRejectedMessage :
        LET read == DecodeRiskSettingsQueryRejectedMessage(EncodeRiskSettingsQueryRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Manual Cp Breach Trigger Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripManualCpBreachTriggerRejectedMessage ==
    \A message \in CheckedManualCpBreachTriggerRejectedMessage :
        LET read == DecodeManualCpBreachTriggerRejectedMessage(EncodeManualCpBreachTriggerRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Breach Clear Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBreachClearRejectedMessage ==
    \A message \in CheckedBreachClearRejectedMessage :
        LET read == DecodeBreachClearRejectedMessage(EncodeBreachClearRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Breach Cleared Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBreachClearedMessage ==
    \A message \in CheckedBreachClearedMessage :
        LET read == DecodeBreachClearedMessage(EncodeBreachClearedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Breach Clear All Accepted Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBreachClearAllAcceptedMessage ==
    \A message \in CheckedBreachClearAllAcceptedMessage :
        LET read == DecodeBreachClearAllAcceptedMessage(EncodeBreachClearAllAcceptedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Breach Clear All Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBreachClearAllRejectedMessage ==
    \A message \in CheckedBreachClearAllRejectedMessage :
        LET read == DecodeBreachClearAllRejectedMessage(EncodeBreachClearAllRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Breach Clear All By Efid Or Underlier Accepted Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBreachClearAllByEfidOrUnderlierAcceptedMessage ==
    \A message \in CheckedBreachClearAllByEfidOrUnderlierAcceptedMessage :
        LET read == DecodeBreachClearAllByEfidOrUnderlierAcceptedMessage(EncodeBreachClearAllByEfidOrUnderlierAcceptedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Breach Clear All By Efid Or Underlier Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBreachClearAllByEfidOrUnderlierRejectedMessage ==
    \A message \in CheckedBreachClearAllByEfidOrUnderlierRejectedMessage :
        LET read == DecodeBreachClearAllByEfidOrUnderlierRejectedMessage(EncodeBreachClearAllByEfidOrUnderlierRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Gross Notional Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpGrossNotionalThresholdStateMessage ==
    \A message \in CheckedCpGrossNotionalThresholdStateMessage :
        LET read == DecodeCpGrossNotionalThresholdStateMessage(EncodeCpGrossNotionalThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Market Order Gross Notional Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpMarketOrderGrossNotionalThresholdStateMessage ==
    \A message \in CheckedCpMarketOrderGrossNotionalThresholdStateMessage :
        LET read == DecodeCpMarketOrderGrossNotionalThresholdStateMessage(EncodeCpMarketOrderGrossNotionalThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Net Notional Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpNetNotionalThresholdStateMessage ==
    \A message \in CheckedCpNetNotionalThresholdStateMessage :
        LET read == DecodeCpNetNotionalThresholdStateMessage(EncodeCpNetNotionalThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Market Order Net Notional Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpMarketOrderNetNotionalThresholdStateMessage ==
    \A message \in CheckedCpMarketOrderNetNotionalThresholdStateMessage :
        LET read == DecodeCpMarketOrderNetNotionalThresholdStateMessage(EncodeCpMarketOrderNetNotionalThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Duplicate Order Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpDuplicateOrderThresholdStateMessage ==
    \A message \in CheckedCpDuplicateOrderThresholdStateMessage :
        LET read == DecodeCpDuplicateOrderThresholdStateMessage(EncodeCpDuplicateOrderThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cp Order Rate Threshold State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCpOrderRateThresholdStateMessage ==
    \A message \in CheckedCpOrderRateThresholdStateMessage :
        LET read == DecodeCpOrderRateThresholdStateMessage(EncodeCpOrderRateThresholdStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Sbe Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerSbeMessage ==
    \A message \in CheckedServerSbeMessage :
        LET read == DecodeServerSbeMessage(EncodeServerSbeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequenced Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedMessage ==
    \A message \in CheckedSequencedMessage :
        LET read == DecodeSequencedMessage(EncodeSequencedMessage(message))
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

(* A Server Data is selected by the Message Type it is written under *)
SelectsServerData ==
    \A message \in CheckedServerData :
        LET sent == EncodeServerData(message)
            read == DecodeServerData(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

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

(* Login Accepted Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginAcceptedMessage ==
    << [ value |-> [ supportedRequestMode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Accepted Message writes every byte where the model places it, and reads it from there *)
LayoutLoginAcceptedMessage ==
    \A at \in DOMAIN LaidLoginAcceptedMessage :
        LET laid == LaidLoginAcceptedMessage[at]
            read == DecodeLoginAcceptedMessage(laid.sent)
        IN  /\ EncodeLoginAcceptedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRejectedMessage ==
    << [ value |-> [ loginRejectCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutLoginRejectedMessage ==
    \A at \in DOMAIN LaidLoginRejectedMessage :
        LET laid == LaidLoginRejectedMessage[at]
            read == DecodeLoginRejectedMessage(laid.sent)
        IN  /\ EncodeLoginRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Start Of Session Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStartOfSessionMessage ==
    << [ value |-> [ sessionId |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Start Of Session Message writes every byte where the model places it, and reads it from there *)
LayoutStartOfSessionMessage ==
    \A at \in DOMAIN LaidStartOfSessionMessage :
        LET laid == LaidStartOfSessionMessage[at]
            read == DecodeStartOfSessionMessage(laid.sent)
        IN  /\ EncodeStartOfSessionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replay Begin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplayBeginMessage ==
    << [ value |-> [ nextSequenceNumber  |-> Placed(1, 8),
                     pendingMessageCount |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Replay Begin Message writes every byte where the model places it, and reads it from there *)
LayoutReplayBeginMessage ==
    \A at \in DOMAIN LaidReplayBeginMessage :
        LET laid == LaidReplayBeginMessage[at]
            read == DecodeReplayBeginMessage(laid.sent)
        IN  /\ EncodeReplayBeginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replay Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplayRejectedMessage ==
    << [ value |-> [ replayRejectCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Replay Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutReplayRejectedMessage ==
    \A at \in DOMAIN LaidReplayRejectedMessage :
        LET laid == LaidReplayRejectedMessage[at]
            read == DecodeReplayRejectedMessage(laid.sent)
        IN  /\ EncodeReplayRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replay Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplayCompleteMessage ==
    << [ value |-> [ messageCount |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Replay Complete Message writes every byte where the model places it, and reads it from there *)
LayoutReplayCompleteMessage ==
    \A at \in DOMAIN LaidReplayCompleteMessage :
        LET laid == LaidReplayCompleteMessage[at]
            read == DecodeReplayCompleteMessage(laid.sent)
        IN  /\ EncodeReplayCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Begin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamBeginMessage ==
    << [ value |-> [ nextSequenceNumber |-> Placed(1, 8),
                     maxSequenceNumber  |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Stream Begin Message writes every byte where the model places it, and reads it from there *)
LayoutStreamBeginMessage ==
    \A at \in DOMAIN LaidStreamBeginMessage :
        LET laid == LaidStreamBeginMessage[at]
            read == DecodeStreamBeginMessage(laid.sent)
        IN  /\ EncodeStreamBeginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamRejectedMessage ==
    << [ value |-> [ streamRejectCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Stream Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutStreamRejectedMessage ==
    \A at \in DOMAIN LaidStreamRejectedMessage :
        LET laid == LaidStreamRejectedMessage[at]
            read == DecodeStreamRejectedMessage(laid.sent)
        IN  /\ EncodeStreamRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamCompleteMessage ==
    << [ value |-> [ totalSequenceCount |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Stream Complete Message writes every byte where the model places it, and reads it from there *)
LayoutStreamCompleteMessage ==
    \A at \in DOMAIN LaidStreamCompleteMessage :
        LET laid == LaidStreamCompleteMessage[at]
            read == DecodeStreamCompleteMessage(laid.sent)
        IN  /\ EncodeStreamCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Active Risk Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidActiveRiskThresholdStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlier         |-> Placed(21, 6),
                     efid              |-> Placed(27, 4),
                     thresholdQuantity |-> Placed(31, 4),
                     unackedQuantity   |-> Placed(35, 4) ],
         sent  |-> Placed(1, 38) ] >>

(* Active Risk Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutActiveRiskThresholdStateMessage ==
    \A at \in DOMAIN LaidActiveRiskThresholdStateMessage :
        LET laid == LaidActiveRiskThresholdStateMessage[at]
            read == DecodeActiveRiskThresholdStateMessage(laid.sent)
        IN  /\ EncodeActiveRiskThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Active Risk Threshold Change Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidActiveRiskThresholdChangeRejectedMessage ==
    << [ value |-> [ clordid           |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     thresholdQuantity |-> Placed(31, 4),
                     rejectReason      |-> Placed(35, 2) ],
         sent  |-> Placed(1, 36) ] >>

(* Active Risk Threshold Change Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutActiveRiskThresholdChangeRejectedMessage ==
    \A at \in DOMAIN LaidActiveRiskThresholdChangeRejectedMessage :
        LET laid == LaidActiveRiskThresholdChangeRejectedMessage[at]
            read == DecodeActiveRiskThresholdChangeRejectedMessage(laid.sent)
        IN  /\ EncodeActiveRiskThresholdChangeRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Active Risk Acknowledged Message laid out: what each field holds, and the bytes the model sends it as *)
LaidActiveRiskAcknowledgedMessage ==
    << [ value |-> [ clordid         |-> Placed(1, 20),
                     underlier       |-> Placed(21, 6),
                     efid            |-> Placed(27, 4),
                     quantity        |-> Placed(31, 4),
                     unackedQuantity |-> Placed(35, 4) ],
         sent  |-> Placed(1, 38) ] >>

(* Active Risk Acknowledged Message writes every byte where the model places it, and reads it from there *)
LayoutActiveRiskAcknowledgedMessage ==
    \A at \in DOMAIN LaidActiveRiskAcknowledgedMessage :
        LET laid == LaidActiveRiskAcknowledgedMessage[at]
            read == DecodeActiveRiskAcknowledgedMessage(laid.sent)
        IN  /\ EncodeActiveRiskAcknowledgedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Active Risk Acknowledge Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidActiveRiskAcknowledgeRejectedMessage ==
    << [ value |-> [ clordid           |-> Placed(1, 20),
                     underlier         |-> Placed(21, 6),
                     efid              |-> Placed(27, 4),
                     thresholdQuantity |-> Placed(31, 4),
                     rejectReason      |-> Placed(35, 2) ],
         sent  |-> Placed(1, 36) ] >>

(* Active Risk Acknowledge Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutActiveRiskAcknowledgeRejectedMessage ==
    \A at \in DOMAIN LaidActiveRiskAcknowledgeRejectedMessage :
        LET laid == LaidActiveRiskAcknowledgeRejectedMessage[at]
            read == DecodeActiveRiskAcknowledgeRejectedMessage(laid.sent)
        IN  /\ EncodeActiveRiskAcknowledgeRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Active Risk Quantity Update Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidActiveRiskQuantityUpdateNotificationMessage ==
    << [ value |-> [ sendingTime      |-> Placed(1, 8),
                     transactTime     |-> Placed(9, 8),
                     orderId          |-> Placed(17, 8),
                     trdMatchId       |-> Placed(25, 8),
                     efid             |-> Placed(33, 4),
                     underlier        |-> Placed(37, 6),
                     optionSecurityId |-> Placed(43, 8),
                     side             |-> Placed(51, 1),
                     lastPx           |-> Placed(52, 8),
                     lastQty          |-> Placed(60, 4),
                     unackedQuantity  |-> Placed(64, 4) ],
         sent  |-> Placed(1, 67) ] >>

(* Active Risk Quantity Update Notification Message writes every byte where the model places it, and reads it from there *)
LayoutActiveRiskQuantityUpdateNotificationMessage ==
    \A at \in DOMAIN LaidActiveRiskQuantityUpdateNotificationMessage :
        LET laid == LaidActiveRiskQuantityUpdateNotificationMessage[at]
            read == DecodeActiveRiskQuantityUpdateNotificationMessage(laid.sent)
        IN  /\ EncodeActiveRiskQuantityUpdateNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Volume Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpVolumeThresholdStateMessage ==
    << [ value |-> [ clordidOptional      |-> Placed(1, 20),
                     underlierOptional    |-> Placed(21, 6),
                     efidOptional         |-> Placed(27, 4),
                     riskGroupId          |-> Placed(31, 2),
                     volume               |-> Placed(33, 8),
                     periodInMilliSeconds |-> Placed(41, 4) ],
         sent  |-> Placed(1, 44) ] >>

(* Cp Volume Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpVolumeThresholdStateMessage ==
    \A at \in DOMAIN LaidCpVolumeThresholdStateMessage :
        LET laid == LaidCpVolumeThresholdStateMessage[at]
            read == DecodeCpVolumeThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpVolumeThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Executed Notional Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpExecutedNotionalThresholdStateMessage ==
    << [ value |-> [ clordidOptional      |-> Placed(1, 20),
                     underlierOptional    |-> Placed(21, 6),
                     efidOptional         |-> Placed(27, 4),
                     riskGroupId          |-> Placed(31, 2),
                     priceInDollars       |-> Placed(33, 8),
                     periodInMilliSeconds |-> Placed(41, 4) ],
         sent  |-> Placed(1, 44) ] >>

(* Cp Executed Notional Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpExecutedNotionalThresholdStateMessage ==
    \A at \in DOMAIN LaidCpExecutedNotionalThresholdStateMessage :
        LET laid == LaidCpExecutedNotionalThresholdStateMessage[at]
            read == DecodeCpExecutedNotionalThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpExecutedNotionalThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Total Executions Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpTotalExecutionsThresholdStateMessage ==
    << [ value |-> [ clordidOptional      |-> Placed(1, 20),
                     underlierOptional    |-> Placed(21, 6),
                     efidOptional         |-> Placed(27, 4),
                     riskGroupId          |-> Placed(31, 2),
                     totalExecutions      |-> Placed(33, 4),
                     periodInMilliSeconds |-> Placed(37, 4) ],
         sent  |-> Placed(1, 40) ] >>

(* Cp Total Executions Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpTotalExecutionsThresholdStateMessage ==
    \A at \in DOMAIN LaidCpTotalExecutionsThresholdStateMessage :
        LET laid == LaidCpTotalExecutionsThresholdStateMessage[at]
            read == DecodeCpTotalExecutionsThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpTotalExecutionsThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Percent Outstanding Contracts Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpPercentOutstandingContractsThresholdStateMessage ==
    << [ value |-> [ clordidOptional      |-> Placed(1, 20),
                     underlierOptional    |-> Placed(21, 6),
                     efidOptional         |-> Placed(27, 4),
                     percent              |-> Placed(31, 4),
                     periodInMilliSeconds |-> Placed(35, 4) ],
         sent  |-> Placed(1, 38) ] >>

(* Cp Percent Outstanding Contracts Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpPercentOutstandingContractsThresholdStateMessage ==
    \A at \in DOMAIN LaidCpPercentOutstandingContractsThresholdStateMessage :
        LET laid == LaidCpPercentOutstandingContractsThresholdStateMessage[at]
            read == DecodeCpPercentOutstandingContractsThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpPercentOutstandingContractsThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Breach Count Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpBreachCountThresholdStateMessage ==
    << [ value |-> [ clordidOptional      |-> Placed(1, 20),
                     underlierOptional    |-> Placed(21, 6),
                     efidOptional         |-> Placed(27, 4),
                     riskGroupId          |-> Placed(31, 2),
                     count                |-> Placed(33, 4),
                     periodInMilliSeconds |-> Placed(37, 4) ],
         sent  |-> Placed(1, 40) ] >>

(* Cp Breach Count Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpBreachCountThresholdStateMessage ==
    \A at \in DOMAIN LaidCpBreachCountThresholdStateMessage :
        LET laid == LaidCpBreachCountThresholdStateMessage[at]
            read == DecodeCpBreachCountThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpBreachCountThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Manual Cp Breach Trigger Pending Message laid out: what each field holds, and the bytes the model sends it as *)
LaidManualCpBreachTriggerPendingMessage ==
    << [ value |-> [ clordid           |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2) ],
         sent  |-> Placed(1, 32) ] >>

(* Manual Cp Breach Trigger Pending Message writes every byte where the model places it, and reads it from there *)
LayoutManualCpBreachTriggerPendingMessage ==
    \A at \in DOMAIN LaidManualCpBreachTriggerPendingMessage :
        LET laid == LaidManualCpBreachTriggerPendingMessage[at]
            read == DecodeManualCpBreachTriggerPendingMessage(laid.sent)
        IN  /\ EncodeManualCpBreachTriggerPendingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Manual Cp Breach Trigger Done Message laid out: what each field holds, and the bytes the model sends it as *)
LaidManualCpBreachTriggerDoneMessage ==
    << [ value |-> [ clordid             |-> Placed(1, 20),
                     underlierOptional   |-> Placed(21, 6),
                     efidOptional        |-> Placed(27, 4),
                     riskGroupId         |-> Placed(31, 2),
                     breachId            |-> Placed(33, 8),
                     totalAffectedOrders |-> Placed(41, 4) ],
         sent  |-> Placed(1, 44) ] >>

(* Manual Cp Breach Trigger Done Message writes every byte where the model places it, and reads it from there *)
LayoutManualCpBreachTriggerDoneMessage ==
    \A at \in DOMAIN LaidManualCpBreachTriggerDoneMessage :
        LET laid == LaidManualCpBreachTriggerDoneMessage[at]
            read == DecodeManualCpBreachTriggerDoneMessage(laid.sent)
        IN  /\ EncodeManualCpBreachTriggerDoneMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Threshold Update Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskThresholdUpdateRejectedMessage ==
    << [ value |-> [ clordid      |-> Placed(1, 20),
                     riskType     |-> Placed(21, 1),
                     rejectReason |-> Placed(22, 2) ],
         sent  |-> Placed(1, 23) ] >>

(* Risk Threshold Update Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutRiskThresholdUpdateRejectedMessage ==
    \A at \in DOMAIN LaidRiskThresholdUpdateRejectedMessage :
        LET laid == LaidRiskThresholdUpdateRejectedMessage[at]
            read == DecodeRiskThresholdUpdateRejectedMessage(laid.sent)
        IN  /\ EncodeRiskThresholdUpdateRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Passive Risk Threshold Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPassiveRiskThresholdNotificationMessage ==
    << [ value |-> [ underlierOptional |-> Placed(1, 6),
                     efidOptional      |-> Placed(7, 4),
                     riskGroupId       |-> Placed(11, 2),
                     ruleType          |-> Placed(13, 1),
                     latestPercentage  |-> Placed(14, 1),
                     breachIdOptional  |-> Placed(15, 8),
                     transactTime      |-> Placed(23, 8) ],
         sent  |-> Placed(1, 30) ] >>

(* Passive Risk Threshold Notification Message writes every byte where the model places it, and reads it from there *)
LayoutPassiveRiskThresholdNotificationMessage ==
    \A at \in DOMAIN LaidPassiveRiskThresholdNotificationMessage :
        LET laid == LaidPassiveRiskThresholdNotificationMessage[at]
            read == DecodePassiveRiskThresholdNotificationMessage(laid.sent)
        IN  /\ EncodePassiveRiskThresholdNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Order Allow Iso Orders State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleOrderAllowIsoOrdersStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     allowIsoOrders    |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Single Order Allow Iso Orders State Message writes every byte where the model places it, and reads it from there *)
LayoutSingleOrderAllowIsoOrdersStateMessage ==
    \A at \in DOMAIN LaidSingleOrderAllowIsoOrdersStateMessage :
        LET laid == LaidSingleOrderAllowIsoOrdersStateMessage[at]
            read == DecodeSingleOrderAllowIsoOrdersStateMessage(laid.sent)
        IN  /\ EncodeSingleOrderAllowIsoOrdersStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Order Allow Orders In Crossed Market State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleOrderAllowOrdersInCrossedMarketStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     allowOrders       |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Single Order Allow Orders In Crossed Market State Message writes every byte where the model places it, and reads it from there *)
LayoutSingleOrderAllowOrdersInCrossedMarketStateMessage ==
    \A at \in DOMAIN LaidSingleOrderAllowOrdersInCrossedMarketStateMessage :
        LET laid == LaidSingleOrderAllowOrdersInCrossedMarketStateMessage[at]
            read == DecodeSingleOrderAllowOrdersInCrossedMarketStateMessage(laid.sent)
        IN  /\ EncodeSingleOrderAllowOrdersInCrossedMarketStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Order Max Notional Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleOrderMaxNotionalThresholdStateMessage ==
    << [ value |-> [ clordidOptional      |-> Placed(1, 20),
                     underlierOptional    |-> Placed(21, 6),
                     efidOptional         |-> Placed(27, 4),
                     riskGroupId          |-> Placed(31, 2),
                     maxNotionalInDollars |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Single Order Max Notional Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutSingleOrderMaxNotionalThresholdStateMessage ==
    \A at \in DOMAIN LaidSingleOrderMaxNotionalThresholdStateMessage :
        LET laid == LaidSingleOrderMaxNotionalThresholdStateMessage[at]
            read == DecodeSingleOrderMaxNotionalThresholdStateMessage(laid.sent)
        IN  /\ EncodeSingleOrderMaxNotionalThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Order Max Contracts Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleOrderMaxContractsThresholdStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     maxContracts      |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Single Order Max Contracts Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutSingleOrderMaxContractsThresholdStateMessage ==
    \A at \in DOMAIN LaidSingleOrderMaxContractsThresholdStateMessage :
        LET laid == LaidSingleOrderMaxContractsThresholdStateMessage[at]
            read == DecodeSingleOrderMaxContractsThresholdStateMessage(laid.sent)
        IN  /\ EncodeSingleOrderMaxContractsThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Order Allow Market Orders State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleOrderAllowMarketOrdersStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     marketOrders      |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Single Order Allow Market Orders State Message writes every byte where the model places it, and reads it from there *)
LayoutSingleOrderAllowMarketOrdersStateMessage ==
    \A at \in DOMAIN LaidSingleOrderAllowMarketOrdersStateMessage :
        LET laid == LaidSingleOrderAllowMarketOrdersStateMessage[at]
            read == DecodeSingleOrderAllowMarketOrdersStateMessage(laid.sent)
        IN  /\ EncodeSingleOrderAllowMarketOrdersStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Order Restricted Underlier State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleOrderRestrictedUnderlierStateMessage ==
    << [ value |-> [ clordidOptional |-> Placed(1, 20),
                     underlier       |-> Placed(21, 6),
                     efidOptional    |-> Placed(27, 4),
                     riskGroupId     |-> Placed(31, 2),
                     restricted      |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Single Order Restricted Underlier State Message writes every byte where the model places it, and reads it from there *)
LayoutSingleOrderRestrictedUnderlierStateMessage ==
    \A at \in DOMAIN LaidSingleOrderRestrictedUnderlierStateMessage :
        LET laid == LaidSingleOrderRestrictedUnderlierStateMessage[at]
            read == DecodeSingleOrderRestrictedUnderlierStateMessage(laid.sent)
        IN  /\ EncodeSingleOrderRestrictedUnderlierStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Settings Query Done Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskSettingsQueryDoneMessage ==
    << [ value |-> [ clordid        |-> Placed(1, 20),
                     numberMsgsSent |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Risk Settings Query Done Message writes every byte where the model places it, and reads it from there *)
LayoutRiskSettingsQueryDoneMessage ==
    \A at \in DOMAIN LaidRiskSettingsQueryDoneMessage :
        LET laid == LaidRiskSettingsQueryDoneMessage[at]
            read == DecodeRiskSettingsQueryDoneMessage(laid.sent)
        IN  /\ EncodeRiskSettingsQueryDoneMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Settings Query Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskSettingsQueryRejectedMessage ==
    << [ value |-> [ clordid      |-> Placed(1, 20),
                     rejectReason |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Risk Settings Query Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutRiskSettingsQueryRejectedMessage ==
    \A at \in DOMAIN LaidRiskSettingsQueryRejectedMessage :
        LET laid == LaidRiskSettingsQueryRejectedMessage[at]
            read == DecodeRiskSettingsQueryRejectedMessage(laid.sent)
        IN  /\ EncodeRiskSettingsQueryRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Manual Cp Breach Trigger Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidManualCpBreachTriggerRejectedMessage ==
    << [ value |-> [ clordid           |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     rejectReason      |-> Placed(33, 2) ],
         sent  |-> Placed(1, 34) ] >>

(* Manual Cp Breach Trigger Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutManualCpBreachTriggerRejectedMessage ==
    \A at \in DOMAIN LaidManualCpBreachTriggerRejectedMessage :
        LET laid == LaidManualCpBreachTriggerRejectedMessage[at]
            read == DecodeManualCpBreachTriggerRejectedMessage(laid.sent)
        IN  /\ EncodeManualCpBreachTriggerRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Breach Clear Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBreachClearRejectedMessage ==
    << [ value |-> [ clordid          |-> Placed(1, 20),
                     breachIdOptional |-> Placed(21, 8),
                     rejectReason     |-> Placed(29, 2) ],
         sent  |-> Placed(1, 30) ] >>

(* Breach Clear Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutBreachClearRejectedMessage ==
    \A at \in DOMAIN LaidBreachClearRejectedMessage :
        LET laid == LaidBreachClearRejectedMessage[at]
            read == DecodeBreachClearRejectedMessage(laid.sent)
        IN  /\ EncodeBreachClearRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Breach Cleared Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBreachClearedMessage ==
    << [ value |-> [ clordidOptional  |-> Placed(1, 20),
                     breachIdOptional |-> Placed(21, 8) ],
         sent  |-> Placed(1, 28) ] >>

(* Breach Cleared Message writes every byte where the model places it, and reads it from there *)
LayoutBreachClearedMessage ==
    \A at \in DOMAIN LaidBreachClearedMessage :
        LET laid == LaidBreachClearedMessage[at]
            read == DecodeBreachClearedMessage(laid.sent)
        IN  /\ EncodeBreachClearedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Breach Clear All Accepted Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBreachClearAllAcceptedMessage ==
    << [ value |-> [ clordid |-> Placed(1, 20) ],
         sent  |-> Placed(1, 20) ] >>

(* Breach Clear All Accepted Message writes every byte where the model places it, and reads it from there *)
LayoutBreachClearAllAcceptedMessage ==
    \A at \in DOMAIN LaidBreachClearAllAcceptedMessage :
        LET laid == LaidBreachClearAllAcceptedMessage[at]
            read == DecodeBreachClearAllAcceptedMessage(laid.sent)
        IN  /\ EncodeBreachClearAllAcceptedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Breach Clear All Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBreachClearAllRejectedMessage ==
    << [ value |-> [ clordid      |-> Placed(1, 20),
                     rejectReason |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Breach Clear All Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutBreachClearAllRejectedMessage ==
    \A at \in DOMAIN LaidBreachClearAllRejectedMessage :
        LET laid == LaidBreachClearAllRejectedMessage[at]
            read == DecodeBreachClearAllRejectedMessage(laid.sent)
        IN  /\ EncodeBreachClearAllRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Breach Clear All By Efid Or Underlier Accepted Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBreachClearAllByEfidOrUnderlierAcceptedMessage ==
    << [ value |-> [ clordid           |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Breach Clear All By Efid Or Underlier Accepted Message writes every byte where the model places it, and reads it from there *)
LayoutBreachClearAllByEfidOrUnderlierAcceptedMessage ==
    \A at \in DOMAIN LaidBreachClearAllByEfidOrUnderlierAcceptedMessage :
        LET laid == LaidBreachClearAllByEfidOrUnderlierAcceptedMessage[at]
            read == DecodeBreachClearAllByEfidOrUnderlierAcceptedMessage(laid.sent)
        IN  /\ EncodeBreachClearAllByEfidOrUnderlierAcceptedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Breach Clear All By Efid Or Underlier Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBreachClearAllByEfidOrUnderlierRejectedMessage ==
    << [ value |-> [ clordid           |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     rejectReason      |-> Placed(31, 2) ],
         sent  |-> Placed(1, 32) ] >>

(* Breach Clear All By Efid Or Underlier Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutBreachClearAllByEfidOrUnderlierRejectedMessage ==
    \A at \in DOMAIN LaidBreachClearAllByEfidOrUnderlierRejectedMessage :
        LET laid == LaidBreachClearAllByEfidOrUnderlierRejectedMessage[at]
            read == DecodeBreachClearAllByEfidOrUnderlierRejectedMessage(laid.sent)
        IN  /\ EncodeBreachClearAllByEfidOrUnderlierRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Gross Notional Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpGrossNotionalThresholdStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     priceInDollars    |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Cp Gross Notional Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpGrossNotionalThresholdStateMessage ==
    \A at \in DOMAIN LaidCpGrossNotionalThresholdStateMessage :
        LET laid == LaidCpGrossNotionalThresholdStateMessage[at]
            read == DecodeCpGrossNotionalThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpGrossNotionalThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Market Order Gross Notional Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpMarketOrderGrossNotionalThresholdStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     priceInDollars    |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Cp Market Order Gross Notional Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpMarketOrderGrossNotionalThresholdStateMessage ==
    \A at \in DOMAIN LaidCpMarketOrderGrossNotionalThresholdStateMessage :
        LET laid == LaidCpMarketOrderGrossNotionalThresholdStateMessage[at]
            read == DecodeCpMarketOrderGrossNotionalThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpMarketOrderGrossNotionalThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Net Notional Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpNetNotionalThresholdStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     priceInDollars    |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Cp Net Notional Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpNetNotionalThresholdStateMessage ==
    \A at \in DOMAIN LaidCpNetNotionalThresholdStateMessage :
        LET laid == LaidCpNetNotionalThresholdStateMessage[at]
            read == DecodeCpNetNotionalThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpNetNotionalThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Market Order Net Notional Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpMarketOrderNetNotionalThresholdStateMessage ==
    << [ value |-> [ clordidOptional   |-> Placed(1, 20),
                     underlierOptional |-> Placed(21, 6),
                     efidOptional      |-> Placed(27, 4),
                     riskGroupId       |-> Placed(31, 2),
                     priceInDollars    |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Cp Market Order Net Notional Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpMarketOrderNetNotionalThresholdStateMessage ==
    \A at \in DOMAIN LaidCpMarketOrderNetNotionalThresholdStateMessage :
        LET laid == LaidCpMarketOrderNetNotionalThresholdStateMessage[at]
            read == DecodeCpMarketOrderNetNotionalThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpMarketOrderNetNotionalThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Duplicate Order Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpDuplicateOrderThresholdStateMessage ==
    << [ value |-> [ clordidOptional         |-> Placed(1, 20),
                     underlierOptional       |-> Placed(21, 6),
                     efidOptional            |-> Placed(27, 4),
                     riskGroupId             |-> Placed(31, 2),
                     maxDupOrders            |-> Placed(33, 4),
                     useOrderPriceInDupCheck |-> Placed(37, 1),
                     periodInMilliSeconds    |-> Placed(38, 4) ],
         sent  |-> Placed(1, 41) ] >>

(* Cp Duplicate Order Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpDuplicateOrderThresholdStateMessage ==
    \A at \in DOMAIN LaidCpDuplicateOrderThresholdStateMessage :
        LET laid == LaidCpDuplicateOrderThresholdStateMessage[at]
            read == DecodeCpDuplicateOrderThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpDuplicateOrderThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cp Order Rate Threshold State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCpOrderRateThresholdStateMessage ==
    << [ value |-> [ clordidOptional      |-> Placed(1, 20),
                     underlierOptional    |-> Placed(21, 6),
                     efidOptional         |-> Placed(27, 4),
                     riskGroupId          |-> Placed(31, 2),
                     maxOrderMsgs         |-> Placed(33, 4),
                     periodInMilliSeconds |-> Placed(37, 4) ],
         sent  |-> Placed(1, 40) ] >>

(* Cp Order Rate Threshold State Message writes every byte where the model places it, and reads it from there *)
LayoutCpOrderRateThresholdStateMessage ==
    \A at \in DOMAIN LaidCpOrderRateThresholdStateMessage :
        LET laid == LaidCpOrderRateThresholdStateMessage[at]
            read == DecodeCpOrderRateThresholdStateMessage(laid.sent)
        IN  /\ EncodeCpOrderRateThresholdStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Sbe Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerSbeMessage ==
    LET first ==
            [ blockLength   |-> Placed(1, 2),
              schemaId      |-> Placed(4, 1),
              version       |-> Placed(5, 2),
              serverPayload |-> [tag |-> ActiveRiskThresholdStateMessageCode, body |-> LaidActiveRiskThresholdStateMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<30>> \o Placed(4, 3) \o LaidActiveRiskThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ActiveRiskThresholdChangeRejectedMessageCode, body |-> LaidActiveRiskThresholdChangeRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<31>> \o Placed(4, 3) \o LaidActiveRiskThresholdChangeRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ActiveRiskAcknowledgedMessageCode, body |-> LaidActiveRiskAcknowledgedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<32>> \o Placed(4, 3) \o LaidActiveRiskAcknowledgedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ActiveRiskAcknowledgeRejectedMessageCode, body |-> LaidActiveRiskAcknowledgeRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<33>> \o Placed(4, 3) \o LaidActiveRiskAcknowledgeRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ActiveRiskQuantityUpdateNotificationMessageCode, body |-> LaidActiveRiskQuantityUpdateNotificationMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<34>> \o Placed(4, 3) \o LaidActiveRiskQuantityUpdateNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpVolumeThresholdStateMessageCode, body |-> LaidCpVolumeThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<35>> \o Placed(4, 3) \o LaidCpVolumeThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpExecutedNotionalThresholdStateMessageCode, body |-> LaidCpExecutedNotionalThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<36>> \o Placed(4, 3) \o LaidCpExecutedNotionalThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpTotalExecutionsThresholdStateMessageCode, body |-> LaidCpTotalExecutionsThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<37>> \o Placed(4, 3) \o LaidCpTotalExecutionsThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpPercentOutstandingContractsThresholdStateMessageCode, body |-> LaidCpPercentOutstandingContractsThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<38>> \o Placed(4, 3) \o LaidCpPercentOutstandingContractsThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpBreachCountThresholdStateMessageCode, body |-> LaidCpBreachCountThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<39>> \o Placed(4, 3) \o LaidCpBreachCountThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ManualCpBreachTriggerPendingMessageCode, body |-> LaidManualCpBreachTriggerPendingMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<40>> \o Placed(4, 3) \o LaidManualCpBreachTriggerPendingMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ManualCpBreachTriggerDoneMessageCode, body |-> LaidManualCpBreachTriggerDoneMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<41>> \o Placed(4, 3) \o LaidManualCpBreachTriggerDoneMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RiskThresholdUpdateRejectedMessageCode, body |-> LaidRiskThresholdUpdateRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<42>> \o Placed(4, 3) \o LaidRiskThresholdUpdateRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> PassiveRiskThresholdNotificationMessageCode, body |-> LaidPassiveRiskThresholdNotificationMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<43>> \o Placed(4, 3) \o LaidPassiveRiskThresholdNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SingleOrderAllowIsoOrdersStateMessageCode, body |-> LaidSingleOrderAllowIsoOrdersStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<44>> \o Placed(4, 3) \o LaidSingleOrderAllowIsoOrdersStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SingleOrderAllowOrdersInCrossedMarketStateMessageCode, body |-> LaidSingleOrderAllowOrdersInCrossedMarketStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<45>> \o Placed(4, 3) \o LaidSingleOrderAllowOrdersInCrossedMarketStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SingleOrderMaxNotionalThresholdStateMessageCode, body |-> LaidSingleOrderMaxNotionalThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<46>> \o Placed(4, 3) \o LaidSingleOrderMaxNotionalThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SingleOrderMaxContractsThresholdStateMessageCode, body |-> LaidSingleOrderMaxContractsThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<47>> \o Placed(4, 3) \o LaidSingleOrderMaxContractsThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SingleOrderAllowMarketOrdersStateMessageCode, body |-> LaidSingleOrderAllowMarketOrdersStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<66>> \o Placed(4, 3) \o LaidSingleOrderAllowMarketOrdersStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> SingleOrderRestrictedUnderlierStateMessageCode, body |-> LaidSingleOrderRestrictedUnderlierStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<67>> \o Placed(4, 3) \o LaidSingleOrderRestrictedUnderlierStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RiskSettingsQueryDoneMessageCode, body |-> LaidRiskSettingsQueryDoneMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<48>> \o Placed(4, 3) \o LaidRiskSettingsQueryDoneMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> RiskSettingsQueryRejectedMessageCode, body |-> LaidRiskSettingsQueryRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<49>> \o Placed(4, 3) \o LaidRiskSettingsQueryRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ManualCpBreachTriggerRejectedMessageCode, body |-> LaidManualCpBreachTriggerRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<50>> \o Placed(4, 3) \o LaidManualCpBreachTriggerRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BreachClearRejectedMessageCode, body |-> LaidBreachClearRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<51>> \o Placed(4, 3) \o LaidBreachClearRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BreachClearedMessageCode, body |-> LaidBreachClearedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<52>> \o Placed(4, 3) \o LaidBreachClearedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BreachClearAllAcceptedMessageCode, body |-> LaidBreachClearAllAcceptedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<53>> \o Placed(4, 3) \o LaidBreachClearAllAcceptedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BreachClearAllRejectedMessageCode, body |-> LaidBreachClearAllRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<69>> \o Placed(4, 3) \o LaidBreachClearAllRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BreachClearAllByEfidOrUnderlierAcceptedMessageCode, body |-> LaidBreachClearAllByEfidOrUnderlierAcceptedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<54>> \o Placed(4, 3) \o LaidBreachClearAllByEfidOrUnderlierAcceptedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> BreachClearAllByEfidOrUnderlierRejectedMessageCode, body |-> LaidBreachClearAllByEfidOrUnderlierRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<68>> \o Placed(4, 3) \o LaidBreachClearAllByEfidOrUnderlierRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpGrossNotionalThresholdStateMessageCode, body |-> LaidCpGrossNotionalThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<60>> \o Placed(4, 3) \o LaidCpGrossNotionalThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpMarketOrderGrossNotionalThresholdStateMessageCode, body |-> LaidCpMarketOrderGrossNotionalThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<61>> \o Placed(4, 3) \o LaidCpMarketOrderGrossNotionalThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpNetNotionalThresholdStateMessageCode, body |-> LaidCpNetNotionalThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<62>> \o Placed(4, 3) \o LaidCpNetNotionalThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpMarketOrderNetNotionalThresholdStateMessageCode, body |-> LaidCpMarketOrderNetNotionalThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<63>> \o Placed(4, 3) \o LaidCpMarketOrderNetNotionalThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpDuplicateOrderThresholdStateMessageCode, body |-> LaidCpDuplicateOrderThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<64>> \o Placed(4, 3) \o LaidCpDuplicateOrderThresholdStateMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> CpOrderRateThresholdStateMessageCode, body |-> LaidCpOrderRateThresholdStateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<65>> \o Placed(4, 3) \o LaidCpOrderRateThresholdStateMessage[1].sent ] >>

(* Server Sbe Message writes every byte where the model places it, and reads it from there *)
LayoutServerSbeMessage ==
    \A at \in DOMAIN LaidServerSbeMessage :
        LET laid == LaidServerSbeMessage[at]
            read == DecodeServerSbeMessage(laid.sent)
        IN  /\ EncodeServerSbeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedMessage ==
    << [ value |-> [ serverSbeMessage |-> LaidServerSbeMessage[1].value ],
         sent  |-> LaidServerSbeMessage[1].sent ] >>

(* Sequenced Message writes every byte where the model places it, and reads it from there *)
LayoutSequencedMessage ==
    \A at \in DOMAIN LaidSequencedMessage :
        LET laid == LaidSequencedMessage[at]
            read == DecodeSequencedMessage(laid.sent)
        IN  /\ EncodeSequencedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    LET first ==
            [ messageLength |-> 515,
              serverData    |-> [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> <<0, 2, 3>> ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> LoginAcceptedMessageCode, body |-> LaidLoginAcceptedMessage[1].value]],
         sent  |-> <<1, 2, 3>> \o LaidLoginAcceptedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> LoginRejectedMessageCode, body |-> LaidLoginRejectedMessage[1].value]],
         sent  |-> <<2, 2, 3>> \o LaidLoginRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> StartOfSessionMessageCode, body |-> LaidStartOfSessionMessage[1].value]],
         sent  |-> <<3, 2, 3>> \o LaidStartOfSessionMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> EndOfSessionMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<4, 2, 3>> ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> ReplayBeginMessageCode, body |-> LaidReplayBeginMessage[1].value]],
         sent  |-> <<5, 2, 3>> \o LaidReplayBeginMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> ReplayRejectedMessageCode, body |-> LaidReplayRejectedMessage[1].value]],
         sent  |-> <<6, 2, 3>> \o LaidReplayRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> ReplayCompleteMessageCode, body |-> LaidReplayCompleteMessage[1].value]],
         sent  |-> <<7, 2, 3>> \o LaidReplayCompleteMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> StreamBeginMessageCode, body |-> LaidStreamBeginMessage[1].value]],
         sent  |-> <<8, 2, 3>> \o LaidStreamBeginMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> StreamRejectedMessageCode, body |-> LaidStreamRejectedMessage[1].value]],
         sent  |-> <<9, 2, 3>> \o LaidStreamRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> StreamCompleteMessageCode, body |-> LaidStreamCompleteMessage[1].value]],
         sent  |-> <<10, 2, 3>> \o LaidStreamCompleteMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverData = [tag |-> SequencedMessageCode, body |-> LaidSequencedMessage[1].value]],
         sent  |-> <<11, 2, 3>> \o LaidSequencedMessage[1].sent ] >>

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

------------------- MODULE MemxOptions_Memo_v1_9_Server --------------------
(***************************************************************************)
(* The Members Exchange Members Orders v1.9                                *)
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
(* Parties Group: 18 bytes                                                 *)
(***************************************************************************)

PartiesGroup ==
    [ partyId       : Sample(16),
      partyIdSource : Sample(1),
      partyRole     : Sample(1) ]

EncodePartiesGroup(message) ==
    message.partyId
        \o message.partyIdSource
        \o message.partyRole

DecodePartiesGroup(bytes) ==
    LET partyId == ReadBytes(bytes, 16) IN IF ~partyId.ok THEN Fail ELSE
    LET partyIdSource == ReadBytes(partyId.rest, 1) IN IF ~partyIdSource.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyIdSource.rest, 1) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId       |-> partyId.value,
         partyIdSource |-> partyIdSource.value,
         partyRole     |-> partyRole.value ], partyRole.rest)

ZeroPartiesGroup ==
    [ partyId       |-> [i \in 1 .. 16 |-> 0],
      partyIdSource |-> [i \in 1 .. 1 |-> 0],
      partyRole     |-> [i \in 1 .. 1 |-> 0] ]

(* Parties Group at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroup ==
    { ZeroPartiesGroup }
        \cup { [ZeroPartiesGroup EXCEPT !.partyId = one] : one \in Sample(16) }
        \cup { [ZeroPartiesGroup EXCEPT !.partyIdSource = one] : one \in Sample(1) }
        \cup { [ZeroPartiesGroup EXCEPT !.partyRole = one] : one \in Sample(1) }

(* A run of Parties Group, written one after another *)
RECURSIVE EncodePartiesGroupList(_)
EncodePartiesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePartiesGroup(Head(messages)) \o EncodePartiesGroupList(Tail(messages))

(* As many Parties Group as the field that counts them says *)
RECURSIVE ReadPartiesGroupList(_, _)
ReadPartiesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePartiesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPartiesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Parties Group of each kind, for the lists that carry them *)
OnePartiesGroup == { ZeroPartiesGroup }

(***************************************************************************)
(* Parties Groups                                                          *)
(***************************************************************************)

PartiesGroups ==
    [ blockLengthShort : Sample(1),
      partiesGroup     : SampleLists(OnePartiesGroup) ]

EncodePartiesGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.partiesGroup), 1)
        \o EncodePartiesGroupList(message.partiesGroup)

DecodePartiesGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET partiesGroup == ReadPartiesGroupList(numInGroup.rest, numInGroup.value) IN IF ~partiesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         partiesGroup     |-> partiesGroup.value ], partiesGroup.rest)

ZeroPartiesGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      partiesGroup     |-> << >> ]

(* Parties Groups at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroups ==
    { ZeroPartiesGroups }
        \cup { [ZeroPartiesGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroPartiesGroups EXCEPT !.partiesGroup = one] : one \in SampleLists(OnePartiesGroup) }

(***************************************************************************)
(* Execution Report New Message                                            *)
(***************************************************************************)

ExecutionReportNewMessage ==
    [ orderId                : Sample(8),
      clordid                : Sample(20),
      listSeqNo              : Sample(1),
      execId                 : Sample(8),
      ordStatus              : Sample(1),
      securityId             : Sample(8),
      side                   : Sample(1),
      orderQty               : Sample(4),
      ordType                : Sample(1),
      priceOptional          : Sample(8),
      timeInForce            : Sample(1),
      positionEffectOptional : Sample(1),
      execInst               : Sample(2),
      tradingCapacity        : Sample(1),
      repriceFrequency       : Sample(1),
      repriceBehavior        : Sample(1),
      leavesQty              : Sample(4),
      cumQty                 : Sample(4),
      sendingTime            : Sample(8),
      transactTime           : Sample(8),
      mtpGroupId             : Sample(2),
      matchTradePrevention   : Sample(1),
      cancelGroupId          : Sample(2),
      riskGroupId            : Sample(2),
      partiesGroups          : PartiesGroups ]

EncodeExecutionReportNewMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.execId
        \o message.ordStatus
        \o message.securityId
        \o message.side
        \o message.orderQty
        \o message.ordType
        \o message.priceOptional
        \o message.timeInForce
        \o message.positionEffectOptional
        \o message.execInst
        \o message.tradingCapacity
        \o message.repriceFrequency
        \o message.repriceBehavior
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime
        \o message.transactTime
        \o message.mtpGroupId
        \o message.matchTradePrevention
        \o message.cancelGroupId
        \o message.riskGroupId
        \o EncodePartiesGroups(message.partiesGroups)

DecodeExecutionReportNewMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET execId == ReadBytes(listSeqNo.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQty == ReadBytes(side.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQty.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(ordType.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(priceOptional.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET positionEffectOptional == ReadBytes(timeInForce.rest, 1) IN IF ~positionEffectOptional.ok THEN Fail ELSE
    LET execInst == ReadBytes(positionEffectOptional.rest, 2) IN IF ~execInst.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(execInst.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET repriceFrequency == ReadBytes(tradingCapacity.rest, 1) IN IF ~repriceFrequency.ok THEN Fail ELSE
    LET repriceBehavior == ReadBytes(repriceFrequency.rest, 1) IN IF ~repriceBehavior.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(repriceBehavior.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET mtpGroupId == ReadBytes(transactTime.rest, 2) IN IF ~mtpGroupId.ok THEN Fail ELSE
    LET matchTradePrevention == ReadBytes(mtpGroupId.rest, 1) IN IF ~matchTradePrevention.ok THEN Fail ELSE
    LET cancelGroupId == ReadBytes(matchTradePrevention.rest, 2) IN IF ~cancelGroupId.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(cancelGroupId.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET partiesGroups == DecodePartiesGroups(riskGroupId.rest) IN IF ~partiesGroups.ok THEN Fail ELSE
    Ok([ orderId                |-> orderId.value,
         clordid                |-> clordid.value,
         listSeqNo              |-> listSeqNo.value,
         execId                 |-> execId.value,
         ordStatus              |-> ordStatus.value,
         securityId             |-> securityId.value,
         side                   |-> side.value,
         orderQty               |-> orderQty.value,
         ordType                |-> ordType.value,
         priceOptional          |-> priceOptional.value,
         timeInForce            |-> timeInForce.value,
         positionEffectOptional |-> positionEffectOptional.value,
         execInst               |-> execInst.value,
         tradingCapacity        |-> tradingCapacity.value,
         repriceFrequency       |-> repriceFrequency.value,
         repriceBehavior        |-> repriceBehavior.value,
         leavesQty              |-> leavesQty.value,
         cumQty                 |-> cumQty.value,
         sendingTime            |-> sendingTime.value,
         transactTime           |-> transactTime.value,
         mtpGroupId             |-> mtpGroupId.value,
         matchTradePrevention   |-> matchTradePrevention.value,
         cancelGroupId          |-> cancelGroupId.value,
         riskGroupId            |-> riskGroupId.value,
         partiesGroups          |-> partiesGroups.value ], partiesGroups.rest)

ZeroExecutionReportNewMessage ==
    [ orderId                |-> [i \in 1 .. 8 |-> 0],
      clordid                |-> [i \in 1 .. 20 |-> 0],
      listSeqNo              |-> [i \in 1 .. 1 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      ordType                |-> [i \in 1 .. 1 |-> 0],
      priceOptional          |-> [i \in 1 .. 8 |-> 0],
      timeInForce            |-> [i \in 1 .. 1 |-> 0],
      positionEffectOptional |-> [i \in 1 .. 1 |-> 0],
      execInst               |-> [i \in 1 .. 2 |-> 0],
      tradingCapacity        |-> [i \in 1 .. 1 |-> 0],
      repriceFrequency       |-> [i \in 1 .. 1 |-> 0],
      repriceBehavior        |-> [i \in 1 .. 1 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      cumQty                 |-> [i \in 1 .. 4 |-> 0],
      sendingTime            |-> [i \in 1 .. 8 |-> 0],
      transactTime           |-> [i \in 1 .. 8 |-> 0],
      mtpGroupId             |-> [i \in 1 .. 2 |-> 0],
      matchTradePrevention   |-> [i \in 1 .. 1 |-> 0],
      cancelGroupId          |-> [i \in 1 .. 2 |-> 0],
      riskGroupId            |-> [i \in 1 .. 2 |-> 0],
      partiesGroups          |-> ZeroPartiesGroups ]

(* Execution Report New Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportNewMessage ==
    { ZeroExecutionReportNewMessage }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.positionEffectOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.execInst = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.repriceFrequency = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.repriceBehavior = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.mtpGroupId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.matchTradePrevention = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.cancelGroupId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportNewMessage EXCEPT !.partiesGroups = one] : one \in CheckedPartiesGroups }

(***************************************************************************)
(* Parties Group: 18 bytes                                                 *)
(***************************************************************************)

PartiesGroup2 ==
    [ partyId       : Sample(16),
      partyIdSource : Sample(1),
      partyRole     : Sample(1) ]

EncodePartiesGroup2(message) ==
    message.partyId
        \o message.partyIdSource
        \o message.partyRole

DecodePartiesGroup2(bytes) ==
    LET partyId == ReadBytes(bytes, 16) IN IF ~partyId.ok THEN Fail ELSE
    LET partyIdSource == ReadBytes(partyId.rest, 1) IN IF ~partyIdSource.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyIdSource.rest, 1) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId       |-> partyId.value,
         partyIdSource |-> partyIdSource.value,
         partyRole     |-> partyRole.value ], partyRole.rest)

ZeroPartiesGroup2 ==
    [ partyId       |-> [i \in 1 .. 16 |-> 0],
      partyIdSource |-> [i \in 1 .. 1 |-> 0],
      partyRole     |-> [i \in 1 .. 1 |-> 0] ]

(* Parties Group at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroup2 ==
    { ZeroPartiesGroup2 }
        \cup { [ZeroPartiesGroup2 EXCEPT !.partyId = one] : one \in Sample(16) }
        \cup { [ZeroPartiesGroup2 EXCEPT !.partyIdSource = one] : one \in Sample(1) }
        \cup { [ZeroPartiesGroup2 EXCEPT !.partyRole = one] : one \in Sample(1) }

(* A run of Parties Group, written one after another *)
RECURSIVE EncodePartiesGroup2List(_)
EncodePartiesGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePartiesGroup2(Head(messages)) \o EncodePartiesGroup2List(Tail(messages))

(* As many Parties Group as the field that counts them says *)
RECURSIVE ReadPartiesGroup2List(_, _)
ReadPartiesGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePartiesGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPartiesGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Parties Group of each kind, for the lists that carry them *)
OnePartiesGroup2 == { ZeroPartiesGroup2 }

(***************************************************************************)
(* Parties Groups                                                          *)
(***************************************************************************)

PartiesGroups2 ==
    [ blockLengthShort : Sample(1),
      partiesGroup     : SampleLists(OnePartiesGroup2) ]

EncodePartiesGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.partiesGroup), 1)
        \o EncodePartiesGroup2List(message.partiesGroup)

DecodePartiesGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET partiesGroup == ReadPartiesGroup2List(numInGroup.rest, numInGroup.value) IN IF ~partiesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         partiesGroup     |-> partiesGroup.value ], partiesGroup.rest)

ZeroPartiesGroups2 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      partiesGroup     |-> << >> ]

(* Parties Groups at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroups2 ==
    { ZeroPartiesGroups2 }
        \cup { [ZeroPartiesGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroPartiesGroups2 EXCEPT !.partiesGroup = one] : one \in SampleLists(OnePartiesGroup2) }

(***************************************************************************)
(* Execution Report Bulk Quote Pending New Message                         *)
(***************************************************************************)

ExecutionReportBulkQuotePendingNewMessage ==
    [ clordid              : Sample(20),
      symbol               : Sample(6),
      timeInForce          : Sample(1),
      execInst             : Sample(2),
      tradingCapacity      : Sample(1),
      sendingTime          : Sample(8),
      transactTime         : Sample(8),
      mtpGroupId           : Sample(2),
      matchTradePrevention : Sample(1),
      cancelGroupId        : Sample(2),
      riskGroupId          : Sample(2),
      numberOfOrders       : Sample(1),
      partiesGroups        : PartiesGroups2 ]

EncodeExecutionReportBulkQuotePendingNewMessage(message) ==
    message.clordid
        \o message.symbol
        \o message.timeInForce
        \o message.execInst
        \o message.tradingCapacity
        \o message.sendingTime
        \o message.transactTime
        \o message.mtpGroupId
        \o message.matchTradePrevention
        \o message.cancelGroupId
        \o message.riskGroupId
        \o message.numberOfOrders
        \o EncodePartiesGroups2(message.partiesGroups)

DecodeExecutionReportBulkQuotePendingNewMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET symbol == ReadBytes(clordid.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(symbol.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET execInst == ReadBytes(timeInForce.rest, 2) IN IF ~execInst.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(execInst.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(tradingCapacity.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET mtpGroupId == ReadBytes(transactTime.rest, 2) IN IF ~mtpGroupId.ok THEN Fail ELSE
    LET matchTradePrevention == ReadBytes(mtpGroupId.rest, 1) IN IF ~matchTradePrevention.ok THEN Fail ELSE
    LET cancelGroupId == ReadBytes(matchTradePrevention.rest, 2) IN IF ~cancelGroupId.ok THEN Fail ELSE
    LET riskGroupId == ReadBytes(cancelGroupId.rest, 2) IN IF ~riskGroupId.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(riskGroupId.rest, 1) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET partiesGroups == DecodePartiesGroups2(numberOfOrders.rest) IN IF ~partiesGroups.ok THEN Fail ELSE
    Ok([ clordid              |-> clordid.value,
         symbol               |-> symbol.value,
         timeInForce          |-> timeInForce.value,
         execInst             |-> execInst.value,
         tradingCapacity      |-> tradingCapacity.value,
         sendingTime          |-> sendingTime.value,
         transactTime         |-> transactTime.value,
         mtpGroupId           |-> mtpGroupId.value,
         matchTradePrevention |-> matchTradePrevention.value,
         cancelGroupId        |-> cancelGroupId.value,
         riskGroupId          |-> riskGroupId.value,
         numberOfOrders       |-> numberOfOrders.value,
         partiesGroups        |-> partiesGroups.value ], partiesGroups.rest)

ZeroExecutionReportBulkQuotePendingNewMessage ==
    [ clordid              |-> [i \in 1 .. 20 |-> 0],
      symbol               |-> [i \in 1 .. 6 |-> 0],
      timeInForce          |-> [i \in 1 .. 1 |-> 0],
      execInst             |-> [i \in 1 .. 2 |-> 0],
      tradingCapacity      |-> [i \in 1 .. 1 |-> 0],
      sendingTime          |-> [i \in 1 .. 8 |-> 0],
      transactTime         |-> [i \in 1 .. 8 |-> 0],
      mtpGroupId           |-> [i \in 1 .. 2 |-> 0],
      matchTradePrevention |-> [i \in 1 .. 1 |-> 0],
      cancelGroupId        |-> [i \in 1 .. 2 |-> 0],
      riskGroupId          |-> [i \in 1 .. 2 |-> 0],
      numberOfOrders       |-> [i \in 1 .. 1 |-> 0],
      partiesGroups        |-> ZeroPartiesGroups2 ]

(* Execution Report Bulk Quote Pending New Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportBulkQuotePendingNewMessage ==
    { ZeroExecutionReportBulkQuotePendingNewMessage }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.execInst = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.mtpGroupId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.matchTradePrevention = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.cancelGroupId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.riskGroupId = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.numberOfOrders = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportBulkQuotePendingNewMessage EXCEPT !.partiesGroups = one] : one \in CheckedPartiesGroups2 }

(***************************************************************************)
(* Execution Report Bulk Quote Component New Message: 83 bytes             *)
(***************************************************************************)

ExecutionReportBulkQuoteComponentNewMessage ==
    [ orderId       : Sample(8),
      clordid       : Sample(20),
      listSeqNo     : Sample(1),
      execId        : Sample(8),
      ordStatus     : Sample(1),
      securityId    : Sample(8),
      side          : Sample(1),
      orderQty      : Sample(4),
      priceOptional : Sample(8),
      leavesQty     : Sample(4),
      cumQty        : Sample(4),
      sendingTime   : Sample(8),
      transactTime  : Sample(8) ]

EncodeExecutionReportBulkQuoteComponentNewMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.execId
        \o message.ordStatus
        \o message.securityId
        \o message.side
        \o message.orderQty
        \o message.priceOptional
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime
        \o message.transactTime

DecodeExecutionReportBulkQuoteComponentNewMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET execId == ReadBytes(listSeqNo.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQty == ReadBytes(side.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(orderQty.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(priceOptional.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    Ok([ orderId       |-> orderId.value,
         clordid       |-> clordid.value,
         listSeqNo     |-> listSeqNo.value,
         execId        |-> execId.value,
         ordStatus     |-> ordStatus.value,
         securityId    |-> securityId.value,
         side          |-> side.value,
         orderQty      |-> orderQty.value,
         priceOptional |-> priceOptional.value,
         leavesQty     |-> leavesQty.value,
         cumQty        |-> cumQty.value,
         sendingTime   |-> sendingTime.value,
         transactTime  |-> transactTime.value ], transactTime.rest)

ZeroExecutionReportBulkQuoteComponentNewMessage ==
    [ orderId       |-> [i \in 1 .. 8 |-> 0],
      clordid       |-> [i \in 1 .. 20 |-> 0],
      listSeqNo     |-> [i \in 1 .. 1 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      ordStatus     |-> [i \in 1 .. 1 |-> 0],
      securityId    |-> [i \in 1 .. 8 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      orderQty      |-> [i \in 1 .. 4 |-> 0],
      priceOptional |-> [i \in 1 .. 8 |-> 0],
      leavesQty     |-> [i \in 1 .. 4 |-> 0],
      cumQty        |-> [i \in 1 .. 4 |-> 0],
      sendingTime   |-> [i \in 1 .. 8 |-> 0],
      transactTime  |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Bulk Quote Component New Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportBulkQuoteComponentNewMessage ==
    { ZeroExecutionReportBulkQuoteComponentNewMessage }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportBulkQuoteComponentNewMessage EXCEPT !.transactTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Rejected Message: 57 bytes                             *)
(***************************************************************************)

ExecutionReportRejectedMessage ==
    [ clordid           : Sample(20),
      listSeqNo         : Sample(1),
      execId            : Sample(8),
      ordStatus         : Sample(1),
      orderRejectReason : Sample(2),
      securityId        : Sample(8),
      side              : Sample(1),
      leavesQty         : Sample(4),
      cumQty            : Sample(4),
      sendingTime       : Sample(8) ]

EncodeExecutionReportRejectedMessage(message) ==
    message.clordid
        \o message.listSeqNo
        \o message.execId
        \o message.ordStatus
        \o message.orderRejectReason
        \o message.securityId
        \o message.side
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime

DecodeExecutionReportRejectedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET execId == ReadBytes(listSeqNo.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET orderRejectReason == ReadBytes(ordStatus.rest, 2) IN IF ~orderRejectReason.ok THEN Fail ELSE
    LET securityId == ReadBytes(orderRejectReason.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(side.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ clordid           |-> clordid.value,
         listSeqNo         |-> listSeqNo.value,
         execId            |-> execId.value,
         ordStatus         |-> ordStatus.value,
         orderRejectReason |-> orderRejectReason.value,
         securityId        |-> securityId.value,
         side              |-> side.value,
         leavesQty         |-> leavesQty.value,
         cumQty            |-> cumQty.value,
         sendingTime       |-> sendingTime.value ], sendingTime.rest)

ZeroExecutionReportRejectedMessage ==
    [ clordid           |-> [i \in 1 .. 20 |-> 0],
      listSeqNo         |-> [i \in 1 .. 1 |-> 0],
      execId            |-> [i \in 1 .. 8 |-> 0],
      ordStatus         |-> [i \in 1 .. 1 |-> 0],
      orderRejectReason |-> [i \in 1 .. 2 |-> 0],
      securityId        |-> [i \in 1 .. 8 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      leavesQty         |-> [i \in 1 .. 4 |-> 0],
      cumQty            |-> [i \in 1 .. 4 |-> 0],
      sendingTime       |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Rejected Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportRejectedMessage ==
    { ZeroExecutionReportRejectedMessage }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.orderRejectReason = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportRejectedMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Parties Group: 18 bytes                                                 *)
(***************************************************************************)

PartiesGroup3 ==
    [ partyId       : Sample(16),
      partyIdSource : Sample(1),
      partyRole     : Sample(1) ]

EncodePartiesGroup3(message) ==
    message.partyId
        \o message.partyIdSource
        \o message.partyRole

DecodePartiesGroup3(bytes) ==
    LET partyId == ReadBytes(bytes, 16) IN IF ~partyId.ok THEN Fail ELSE
    LET partyIdSource == ReadBytes(partyId.rest, 1) IN IF ~partyIdSource.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyIdSource.rest, 1) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId       |-> partyId.value,
         partyIdSource |-> partyIdSource.value,
         partyRole     |-> partyRole.value ], partyRole.rest)

ZeroPartiesGroup3 ==
    [ partyId       |-> [i \in 1 .. 16 |-> 0],
      partyIdSource |-> [i \in 1 .. 1 |-> 0],
      partyRole     |-> [i \in 1 .. 1 |-> 0] ]

(* Parties Group at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroup3 ==
    { ZeroPartiesGroup3 }
        \cup { [ZeroPartiesGroup3 EXCEPT !.partyId = one] : one \in Sample(16) }
        \cup { [ZeroPartiesGroup3 EXCEPT !.partyIdSource = one] : one \in Sample(1) }
        \cup { [ZeroPartiesGroup3 EXCEPT !.partyRole = one] : one \in Sample(1) }

(* A run of Parties Group, written one after another *)
RECURSIVE EncodePartiesGroup3List(_)
EncodePartiesGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePartiesGroup3(Head(messages)) \o EncodePartiesGroup3List(Tail(messages))

(* As many Parties Group as the field that counts them says *)
RECURSIVE ReadPartiesGroup3List(_, _)
ReadPartiesGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePartiesGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPartiesGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Parties Group of each kind, for the lists that carry them *)
OnePartiesGroup3 == { ZeroPartiesGroup3 }

(***************************************************************************)
(* Parties Groups                                                          *)
(***************************************************************************)

PartiesGroups3 ==
    [ blockLengthShort : Sample(1),
      partiesGroup     : SampleLists(OnePartiesGroup3) ]

EncodePartiesGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.partiesGroup), 1)
        \o EncodePartiesGroup3List(message.partiesGroup)

DecodePartiesGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET partiesGroup == ReadPartiesGroup3List(numInGroup.rest, numInGroup.value) IN IF ~partiesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         partiesGroup     |-> partiesGroup.value ], partiesGroup.rest)

ZeroPartiesGroups3 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      partiesGroup     |-> << >> ]

(* Parties Groups at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroups3 ==
    { ZeroPartiesGroups3 }
        \cup { [ZeroPartiesGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroPartiesGroups3 EXCEPT !.partiesGroup = one] : one \in SampleLists(OnePartiesGroup3) }

(***************************************************************************)
(* Execution Report Trade Message                                          *)
(***************************************************************************)

ExecutionReportTradeMessage ==
    [ orderId               : Sample(8),
      clordid               : Sample(20),
      listSeqNo             : Sample(1),
      trdMatchId            : Sample(8),
      execId                : Sample(8),
      ordStatus             : Sample(1),
      securityId            : Sample(8),
      side                  : Sample(1),
      lastQty               : Sample(4),
      lastPx                : Sample(8),
      leavesQty             : Sample(4),
      cumQty                : Sample(4),
      sendingTime           : Sample(8),
      transactTime          : Sample(8),
      lastLiquidityInd      : Sample(1),
      lastMkt               : Sample(4),
      positionEffect        : Sample(1),
      tradingCapacity       : Sample(1),
      contraTradingCapacity : Sample(1),
      partiesGroups         : PartiesGroups3 ]

EncodeExecutionReportTradeMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.trdMatchId
        \o message.execId
        \o message.ordStatus
        \o message.securityId
        \o message.side
        \o message.lastQty
        \o message.lastPx
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime
        \o message.transactTime
        \o message.lastLiquidityInd
        \o message.lastMkt
        \o message.positionEffect
        \o message.tradingCapacity
        \o message.contraTradingCapacity
        \o EncodePartiesGroups3(message.partiesGroups)

DecodeExecutionReportTradeMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(listSeqNo.rest, 8) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET execId == ReadBytes(trdMatchId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET lastQty == ReadBytes(side.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET lastPx == ReadBytes(lastQty.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastPx.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET lastLiquidityInd == ReadBytes(transactTime.rest, 1) IN IF ~lastLiquidityInd.ok THEN Fail ELSE
    LET lastMkt == ReadBytes(lastLiquidityInd.rest, 4) IN IF ~lastMkt.ok THEN Fail ELSE
    LET positionEffect == ReadBytes(lastMkt.rest, 1) IN IF ~positionEffect.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(positionEffect.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET contraTradingCapacity == ReadBytes(tradingCapacity.rest, 1) IN IF ~contraTradingCapacity.ok THEN Fail ELSE
    LET partiesGroups == DecodePartiesGroups3(contraTradingCapacity.rest) IN IF ~partiesGroups.ok THEN Fail ELSE
    Ok([ orderId               |-> orderId.value,
         clordid               |-> clordid.value,
         listSeqNo             |-> listSeqNo.value,
         trdMatchId            |-> trdMatchId.value,
         execId                |-> execId.value,
         ordStatus             |-> ordStatus.value,
         securityId            |-> securityId.value,
         side                  |-> side.value,
         lastQty               |-> lastQty.value,
         lastPx                |-> lastPx.value,
         leavesQty             |-> leavesQty.value,
         cumQty                |-> cumQty.value,
         sendingTime           |-> sendingTime.value,
         transactTime          |-> transactTime.value,
         lastLiquidityInd      |-> lastLiquidityInd.value,
         lastMkt               |-> lastMkt.value,
         positionEffect        |-> positionEffect.value,
         tradingCapacity       |-> tradingCapacity.value,
         contraTradingCapacity |-> contraTradingCapacity.value,
         partiesGroups         |-> partiesGroups.value ], partiesGroups.rest)

ZeroExecutionReportTradeMessage ==
    [ orderId               |-> [i \in 1 .. 8 |-> 0],
      clordid               |-> [i \in 1 .. 20 |-> 0],
      listSeqNo             |-> [i \in 1 .. 1 |-> 0],
      trdMatchId            |-> [i \in 1 .. 8 |-> 0],
      execId                |-> [i \in 1 .. 8 |-> 0],
      ordStatus             |-> [i \in 1 .. 1 |-> 0],
      securityId            |-> [i \in 1 .. 8 |-> 0],
      side                  |-> [i \in 1 .. 1 |-> 0],
      lastQty               |-> [i \in 1 .. 4 |-> 0],
      lastPx                |-> [i \in 1 .. 8 |-> 0],
      leavesQty             |-> [i \in 1 .. 4 |-> 0],
      cumQty                |-> [i \in 1 .. 4 |-> 0],
      sendingTime           |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      lastLiquidityInd      |-> [i \in 1 .. 1 |-> 0],
      lastMkt               |-> [i \in 1 .. 4 |-> 0],
      positionEffect        |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity       |-> [i \in 1 .. 1 |-> 0],
      contraTradingCapacity |-> [i \in 1 .. 1 |-> 0],
      partiesGroups         |-> ZeroPartiesGroups3 ]

(* Execution Report Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeMessage ==
    { ZeroExecutionReportTradeMessage }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.trdMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.lastLiquidityInd = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.lastMkt = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.positionEffect = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.contraTradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeMessage EXCEPT !.partiesGroups = one] : one \in CheckedPartiesGroups3 }

(***************************************************************************)
(* Execution Report Pending Cancel Message: 75 bytes                       *)
(***************************************************************************)

ExecutionReportPendingCancelMessage ==
    [ orderId      : Sample(8),
      clordid      : Sample(20),
      listSeqNo    : Sample(1),
      origclordid  : Sample(20),
      ordStatus    : Sample(1),
      securityId   : Sample(8),
      sideOptional : Sample(1),
      leavesQty    : Sample(4),
      cumQty       : Sample(4),
      sendingTime  : Sample(8) ]

EncodeExecutionReportPendingCancelMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.origclordid
        \o message.ordStatus
        \o message.securityId
        \o message.sideOptional
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime

DecodeExecutionReportPendingCancelMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET origclordid == ReadBytes(listSeqNo.rest, 20) IN IF ~origclordid.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(origclordid.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(securityId.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(sideOptional.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ orderId      |-> orderId.value,
         clordid      |-> clordid.value,
         listSeqNo    |-> listSeqNo.value,
         origclordid  |-> origclordid.value,
         ordStatus    |-> ordStatus.value,
         securityId   |-> securityId.value,
         sideOptional |-> sideOptional.value,
         leavesQty    |-> leavesQty.value,
         cumQty       |-> cumQty.value,
         sendingTime  |-> sendingTime.value ], sendingTime.rest)

ZeroExecutionReportPendingCancelMessage ==
    [ orderId      |-> [i \in 1 .. 8 |-> 0],
      clordid      |-> [i \in 1 .. 20 |-> 0],
      listSeqNo    |-> [i \in 1 .. 1 |-> 0],
      origclordid  |-> [i \in 1 .. 20 |-> 0],
      ordStatus    |-> [i \in 1 .. 1 |-> 0],
      securityId   |-> [i \in 1 .. 8 |-> 0],
      sideOptional |-> [i \in 1 .. 1 |-> 0],
      leavesQty    |-> [i \in 1 .. 4 |-> 0],
      cumQty       |-> [i \in 1 .. 4 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Pending Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportPendingCancelMessage ==
    { ZeroExecutionReportPendingCancelMessage }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.origclordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportPendingCancelMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Canceled Message: 93 bytes                             *)
(***************************************************************************)

ExecutionReportCanceledMessage ==
    [ orderId             : Sample(8),
      clordid             : Sample(20),
      listSeqNo           : Sample(1),
      origclordidOptional : Sample(20),
      execId              : Sample(8),
      ordStatus           : Sample(1),
      cancelReason        : Sample(1),
      securityId          : Sample(8),
      sideOptional        : Sample(1),
      leavesQty           : Sample(4),
      cumQty              : Sample(4),
      sendingTime         : Sample(8),
      transactTime        : Sample(8),
      origListSeqNo       : Sample(1) ]

EncodeExecutionReportCanceledMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.origclordidOptional
        \o message.execId
        \o message.ordStatus
        \o message.cancelReason
        \o message.securityId
        \o message.sideOptional
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime
        \o message.transactTime
        \o message.origListSeqNo

DecodeExecutionReportCanceledMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET origclordidOptional == ReadBytes(listSeqNo.rest, 20) IN IF ~origclordidOptional.ok THEN Fail ELSE
    LET execId == ReadBytes(origclordidOptional.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(ordStatus.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET securityId == ReadBytes(cancelReason.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(securityId.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(sideOptional.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET origListSeqNo == ReadBytes(transactTime.rest, 1) IN IF ~origListSeqNo.ok THEN Fail ELSE
    Ok([ orderId             |-> orderId.value,
         clordid             |-> clordid.value,
         listSeqNo           |-> listSeqNo.value,
         origclordidOptional |-> origclordidOptional.value,
         execId              |-> execId.value,
         ordStatus           |-> ordStatus.value,
         cancelReason        |-> cancelReason.value,
         securityId          |-> securityId.value,
         sideOptional        |-> sideOptional.value,
         leavesQty           |-> leavesQty.value,
         cumQty              |-> cumQty.value,
         sendingTime         |-> sendingTime.value,
         transactTime        |-> transactTime.value,
         origListSeqNo       |-> origListSeqNo.value ], origListSeqNo.rest)

ZeroExecutionReportCanceledMessage ==
    [ orderId             |-> [i \in 1 .. 8 |-> 0],
      clordid             |-> [i \in 1 .. 20 |-> 0],
      listSeqNo           |-> [i \in 1 .. 1 |-> 0],
      origclordidOptional |-> [i \in 1 .. 20 |-> 0],
      execId              |-> [i \in 1 .. 8 |-> 0],
      ordStatus           |-> [i \in 1 .. 1 |-> 0],
      cancelReason        |-> [i \in 1 .. 1 |-> 0],
      securityId          |-> [i \in 1 .. 8 |-> 0],
      sideOptional        |-> [i \in 1 .. 1 |-> 0],
      leavesQty           |-> [i \in 1 .. 4 |-> 0],
      cumQty              |-> [i \in 1 .. 4 |-> 0],
      sendingTime         |-> [i \in 1 .. 8 |-> 0],
      transactTime        |-> [i \in 1 .. 8 |-> 0],
      origListSeqNo       |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Report Canceled Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportCanceledMessage ==
    { ZeroExecutionReportCanceledMessage }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.origclordidOptional = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportCanceledMessage EXCEPT !.origListSeqNo = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Report Pending Replace Message: 96 bytes                      *)
(***************************************************************************)

ExecutionReportPendingReplaceMessage ==
    [ orderId       : Sample(8),
      clordid       : Sample(20),
      listSeqNo     : Sample(1),
      origclordid   : Sample(20),
      execId        : Sample(8),
      ordStatus     : Sample(1),
      securityId    : Sample(8),
      side          : Sample(1),
      orderQty      : Sample(4),
      ordType       : Sample(1),
      priceOptional : Sample(8),
      leavesQty     : Sample(4),
      cumQty        : Sample(4),
      sendingTime   : Sample(8) ]

EncodeExecutionReportPendingReplaceMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.origclordid
        \o message.execId
        \o message.ordStatus
        \o message.securityId
        \o message.side
        \o message.orderQty
        \o message.ordType
        \o message.priceOptional
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime

DecodeExecutionReportPendingReplaceMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET origclordid == ReadBytes(listSeqNo.rest, 20) IN IF ~origclordid.ok THEN Fail ELSE
    LET execId == ReadBytes(origclordid.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQty == ReadBytes(side.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQty.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(ordType.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(priceOptional.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ orderId       |-> orderId.value,
         clordid       |-> clordid.value,
         listSeqNo     |-> listSeqNo.value,
         origclordid   |-> origclordid.value,
         execId        |-> execId.value,
         ordStatus     |-> ordStatus.value,
         securityId    |-> securityId.value,
         side          |-> side.value,
         orderQty      |-> orderQty.value,
         ordType       |-> ordType.value,
         priceOptional |-> priceOptional.value,
         leavesQty     |-> leavesQty.value,
         cumQty        |-> cumQty.value,
         sendingTime   |-> sendingTime.value ], sendingTime.rest)

ZeroExecutionReportPendingReplaceMessage ==
    [ orderId       |-> [i \in 1 .. 8 |-> 0],
      clordid       |-> [i \in 1 .. 20 |-> 0],
      listSeqNo     |-> [i \in 1 .. 1 |-> 0],
      origclordid   |-> [i \in 1 .. 20 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      ordStatus     |-> [i \in 1 .. 1 |-> 0],
      securityId    |-> [i \in 1 .. 8 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      orderQty      |-> [i \in 1 .. 4 |-> 0],
      ordType       |-> [i \in 1 .. 1 |-> 0],
      priceOptional |-> [i \in 1 .. 8 |-> 0],
      leavesQty     |-> [i \in 1 .. 4 |-> 0],
      cumQty        |-> [i \in 1 .. 4 |-> 0],
      sendingTime   |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Pending Replace Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportPendingReplaceMessage ==
    { ZeroExecutionReportPendingReplaceMessage }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.origclordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportPendingReplaceMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Replaced Message: 105 bytes                            *)
(***************************************************************************)

ExecutionReportReplacedMessage ==
    [ orderId       : Sample(8),
      clordid       : Sample(20),
      listSeqNo     : Sample(1),
      origclordid   : Sample(20),
      execId        : Sample(8),
      ordStatus     : Sample(1),
      securityId    : Sample(8),
      side          : Sample(1),
      orderQty      : Sample(4),
      ordType       : Sample(1),
      priceOptional : Sample(8),
      leavesQty     : Sample(4),
      cumQty        : Sample(4),
      sendingTime   : Sample(8),
      transactTime  : Sample(8),
      origListSeqNo : Sample(1) ]

EncodeExecutionReportReplacedMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.origclordid
        \o message.execId
        \o message.ordStatus
        \o message.securityId
        \o message.side
        \o message.orderQty
        \o message.ordType
        \o message.priceOptional
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime
        \o message.transactTime
        \o message.origListSeqNo

DecodeExecutionReportReplacedMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET origclordid == ReadBytes(listSeqNo.rest, 20) IN IF ~origclordid.ok THEN Fail ELSE
    LET execId == ReadBytes(origclordid.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderQty == ReadBytes(side.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET ordType == ReadBytes(orderQty.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(ordType.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(priceOptional.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET origListSeqNo == ReadBytes(transactTime.rest, 1) IN IF ~origListSeqNo.ok THEN Fail ELSE
    Ok([ orderId       |-> orderId.value,
         clordid       |-> clordid.value,
         listSeqNo     |-> listSeqNo.value,
         origclordid   |-> origclordid.value,
         execId        |-> execId.value,
         ordStatus     |-> ordStatus.value,
         securityId    |-> securityId.value,
         side          |-> side.value,
         orderQty      |-> orderQty.value,
         ordType       |-> ordType.value,
         priceOptional |-> priceOptional.value,
         leavesQty     |-> leavesQty.value,
         cumQty        |-> cumQty.value,
         sendingTime   |-> sendingTime.value,
         transactTime  |-> transactTime.value,
         origListSeqNo |-> origListSeqNo.value ], origListSeqNo.rest)

ZeroExecutionReportReplacedMessage ==
    [ orderId       |-> [i \in 1 .. 8 |-> 0],
      clordid       |-> [i \in 1 .. 20 |-> 0],
      listSeqNo     |-> [i \in 1 .. 1 |-> 0],
      origclordid   |-> [i \in 1 .. 20 |-> 0],
      execId        |-> [i \in 1 .. 8 |-> 0],
      ordStatus     |-> [i \in 1 .. 1 |-> 0],
      securityId    |-> [i \in 1 .. 8 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      orderQty      |-> [i \in 1 .. 4 |-> 0],
      ordType       |-> [i \in 1 .. 1 |-> 0],
      priceOptional |-> [i \in 1 .. 8 |-> 0],
      leavesQty     |-> [i \in 1 .. 4 |-> 0],
      cumQty        |-> [i \in 1 .. 4 |-> 0],
      sendingTime   |-> [i \in 1 .. 8 |-> 0],
      transactTime  |-> [i \in 1 .. 8 |-> 0],
      origListSeqNo |-> [i \in 1 .. 1 |-> 0] ]

(* Execution Report Replaced Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportReplacedMessage ==
    { ZeroExecutionReportReplacedMessage }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.origclordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportReplacedMessage EXCEPT !.origListSeqNo = one] : one \in Sample(1) }

(***************************************************************************)
(* Execution Report Trade Correction Message: 91 bytes                     *)
(***************************************************************************)

ExecutionReportTradeCorrectionMessage ==
    [ orderId     : Sample(8),
      clordid     : Sample(20),
      trdMatchId  : Sample(8),
      execId      : Sample(8),
      execRefId   : Sample(8),
      ordStatus   : Sample(1),
      listSeqNo   : Sample(1),
      securityId  : Sample(8),
      side        : Sample(1),
      lastQty     : Sample(4),
      lastPx      : Sample(8),
      leavesQty   : Sample(4),
      cumQty      : Sample(4),
      sendingTime : Sample(8) ]

EncodeExecutionReportTradeCorrectionMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.trdMatchId
        \o message.execId
        \o message.execRefId
        \o message.ordStatus
        \o message.listSeqNo
        \o message.securityId
        \o message.side
        \o message.lastQty
        \o message.lastPx
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime

DecodeExecutionReportTradeCorrectionMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(clordid.rest, 8) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET execId == ReadBytes(trdMatchId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET execRefId == ReadBytes(execId.rest, 8) IN IF ~execRefId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execRefId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(ordStatus.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET securityId == ReadBytes(listSeqNo.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET lastQty == ReadBytes(side.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET lastPx == ReadBytes(lastQty.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastPx.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ orderId     |-> orderId.value,
         clordid     |-> clordid.value,
         trdMatchId  |-> trdMatchId.value,
         execId      |-> execId.value,
         execRefId   |-> execRefId.value,
         ordStatus   |-> ordStatus.value,
         listSeqNo   |-> listSeqNo.value,
         securityId  |-> securityId.value,
         side        |-> side.value,
         lastQty     |-> lastQty.value,
         lastPx      |-> lastPx.value,
         leavesQty   |-> leavesQty.value,
         cumQty      |-> cumQty.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroExecutionReportTradeCorrectionMessage ==
    [ orderId     |-> [i \in 1 .. 8 |-> 0],
      clordid     |-> [i \in 1 .. 20 |-> 0],
      trdMatchId  |-> [i \in 1 .. 8 |-> 0],
      execId      |-> [i \in 1 .. 8 |-> 0],
      execRefId   |-> [i \in 1 .. 8 |-> 0],
      ordStatus   |-> [i \in 1 .. 1 |-> 0],
      listSeqNo   |-> [i \in 1 .. 1 |-> 0],
      securityId  |-> [i \in 1 .. 8 |-> 0],
      side        |-> [i \in 1 .. 1 |-> 0],
      lastQty     |-> [i \in 1 .. 4 |-> 0],
      lastPx      |-> [i \in 1 .. 8 |-> 0],
      leavesQty   |-> [i \in 1 .. 4 |-> 0],
      cumQty      |-> [i \in 1 .. 4 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeCorrectionMessage ==
    { ZeroExecutionReportTradeCorrectionMessage }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.trdMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.execRefId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeCorrectionMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Trade Break Message: 79 bytes                          *)
(***************************************************************************)

ExecutionReportTradeBreakMessage ==
    [ orderId     : Sample(8),
      clordid     : Sample(20),
      listSeqNo   : Sample(1),
      trdMatchId  : Sample(8),
      execId      : Sample(8),
      execRefId   : Sample(8),
      ordStatus   : Sample(1),
      securityId  : Sample(8),
      side        : Sample(1),
      leavesQty   : Sample(4),
      cumQty      : Sample(4),
      sendingTime : Sample(8) ]

EncodeExecutionReportTradeBreakMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.trdMatchId
        \o message.execId
        \o message.execRefId
        \o message.ordStatus
        \o message.securityId
        \o message.side
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime

DecodeExecutionReportTradeBreakMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET trdMatchId == ReadBytes(listSeqNo.rest, 8) IN IF ~trdMatchId.ok THEN Fail ELSE
    LET execId == ReadBytes(trdMatchId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET execRefId == ReadBytes(execId.rest, 8) IN IF ~execRefId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execRefId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(side.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ orderId     |-> orderId.value,
         clordid     |-> clordid.value,
         listSeqNo   |-> listSeqNo.value,
         trdMatchId  |-> trdMatchId.value,
         execId      |-> execId.value,
         execRefId   |-> execRefId.value,
         ordStatus   |-> ordStatus.value,
         securityId  |-> securityId.value,
         side        |-> side.value,
         leavesQty   |-> leavesQty.value,
         cumQty      |-> cumQty.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroExecutionReportTradeBreakMessage ==
    [ orderId     |-> [i \in 1 .. 8 |-> 0],
      clordid     |-> [i \in 1 .. 20 |-> 0],
      listSeqNo   |-> [i \in 1 .. 1 |-> 0],
      trdMatchId  |-> [i \in 1 .. 8 |-> 0],
      execId      |-> [i \in 1 .. 8 |-> 0],
      execRefId   |-> [i \in 1 .. 8 |-> 0],
      ordStatus   |-> [i \in 1 .. 1 |-> 0],
      securityId  |-> [i \in 1 .. 8 |-> 0],
      side        |-> [i \in 1 .. 1 |-> 0],
      leavesQty   |-> [i \in 1 .. 4 |-> 0],
      cumQty      |-> [i \in 1 .. 4 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Trade Break Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportTradeBreakMessage ==
    { ZeroExecutionReportTradeBreakMessage }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.trdMatchId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.execRefId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportTradeBreakMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Report Restatement Message: 85 bytes                          *)
(***************************************************************************)

ExecutionReportRestatementMessage ==
    [ orderId                   : Sample(8),
      clordid                   : Sample(20),
      listSeqNo                 : Sample(1),
      execId                    : Sample(8),
      ordStatus                 : Sample(1),
      securityId                : Sample(8),
      execRestatementReason     : Sample(1),
      extendedRestatementReason : Sample(1),
      side                      : Sample(1),
      lastPx                    : Sample(8),
      lastQtyOptional           : Sample(4),
      leavesQty                 : Sample(4),
      cumQty                    : Sample(4),
      sendingTime               : Sample(8),
      transactTime              : Sample(8) ]

EncodeExecutionReportRestatementMessage(message) ==
    message.orderId
        \o message.clordid
        \o message.listSeqNo
        \o message.execId
        \o message.ordStatus
        \o message.securityId
        \o message.execRestatementReason
        \o message.extendedRestatementReason
        \o message.side
        \o message.lastPx
        \o message.lastQtyOptional
        \o message.leavesQty
        \o message.cumQty
        \o message.sendingTime
        \o message.transactTime

DecodeExecutionReportRestatementMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clordid == ReadBytes(orderId.rest, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET execId == ReadBytes(listSeqNo.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(execId.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET securityId == ReadBytes(ordStatus.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execRestatementReason == ReadBytes(securityId.rest, 1) IN IF ~execRestatementReason.ok THEN Fail ELSE
    LET extendedRestatementReason == ReadBytes(execRestatementReason.rest, 1) IN IF ~extendedRestatementReason.ok THEN Fail ELSE
    LET side == ReadBytes(extendedRestatementReason.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET lastPx == ReadBytes(side.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQtyOptional == ReadBytes(lastPx.rest, 4) IN IF ~lastQtyOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastQtyOptional.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cumQty.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    Ok([ orderId                   |-> orderId.value,
         clordid                   |-> clordid.value,
         listSeqNo                 |-> listSeqNo.value,
         execId                    |-> execId.value,
         ordStatus                 |-> ordStatus.value,
         securityId                |-> securityId.value,
         execRestatementReason     |-> execRestatementReason.value,
         extendedRestatementReason |-> extendedRestatementReason.value,
         side                      |-> side.value,
         lastPx                    |-> lastPx.value,
         lastQtyOptional           |-> lastQtyOptional.value,
         leavesQty                 |-> leavesQty.value,
         cumQty                    |-> cumQty.value,
         sendingTime               |-> sendingTime.value,
         transactTime              |-> transactTime.value ], transactTime.rest)

ZeroExecutionReportRestatementMessage ==
    [ orderId                   |-> [i \in 1 .. 8 |-> 0],
      clordid                   |-> [i \in 1 .. 20 |-> 0],
      listSeqNo                 |-> [i \in 1 .. 1 |-> 0],
      execId                    |-> [i \in 1 .. 8 |-> 0],
      ordStatus                 |-> [i \in 1 .. 1 |-> 0],
      securityId                |-> [i \in 1 .. 8 |-> 0],
      execRestatementReason     |-> [i \in 1 .. 1 |-> 0],
      extendedRestatementReason |-> [i \in 1 .. 1 |-> 0],
      side                      |-> [i \in 1 .. 1 |-> 0],
      lastPx                    |-> [i \in 1 .. 8 |-> 0],
      lastQtyOptional           |-> [i \in 1 .. 4 |-> 0],
      leavesQty                 |-> [i \in 1 .. 4 |-> 0],
      cumQty                    |-> [i \in 1 .. 4 |-> 0],
      sendingTime               |-> [i \in 1 .. 8 |-> 0],
      transactTime              |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Report Restatement Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportRestatementMessage ==
    { ZeroExecutionReportRestatementMessage }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.execRestatementReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.extendedRestatementReason = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.lastQtyOptional = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportRestatementMessage EXCEPT !.transactTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Pending Mass Cancel Message: 58 bytes                                   *)
(***************************************************************************)

PendingMassCancelMessage ==
    [ clordid                   : Sample(20),
      massCancelInst            : Sample(1),
      lockoutIdOptional         : Sample(8),
      efidOptional              : Sample(4),
      underlyingOrSeries        : Sample(1),
      underlier                 : Sample(6),
      optionsSecurityIdOptional : Sample(8),
      cancelGroupId             : Sample(2),
      sendingTime               : Sample(8) ]

EncodePendingMassCancelMessage(message) ==
    message.clordid
        \o message.massCancelInst
        \o message.lockoutIdOptional
        \o message.efidOptional
        \o message.underlyingOrSeries
        \o message.underlier
        \o message.optionsSecurityIdOptional
        \o message.cancelGroupId
        \o message.sendingTime

DecodePendingMassCancelMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET massCancelInst == ReadBytes(clordid.rest, 1) IN IF ~massCancelInst.ok THEN Fail ELSE
    LET lockoutIdOptional == ReadBytes(massCancelInst.rest, 8) IN IF ~lockoutIdOptional.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(lockoutIdOptional.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET underlyingOrSeries == ReadBytes(efidOptional.rest, 1) IN IF ~underlyingOrSeries.ok THEN Fail ELSE
    LET underlier == ReadBytes(underlyingOrSeries.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET optionsSecurityIdOptional == ReadBytes(underlier.rest, 8) IN IF ~optionsSecurityIdOptional.ok THEN Fail ELSE
    LET cancelGroupId == ReadBytes(optionsSecurityIdOptional.rest, 2) IN IF ~cancelGroupId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(cancelGroupId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ clordid                   |-> clordid.value,
         massCancelInst            |-> massCancelInst.value,
         lockoutIdOptional         |-> lockoutIdOptional.value,
         efidOptional              |-> efidOptional.value,
         underlyingOrSeries        |-> underlyingOrSeries.value,
         underlier                 |-> underlier.value,
         optionsSecurityIdOptional |-> optionsSecurityIdOptional.value,
         cancelGroupId             |-> cancelGroupId.value,
         sendingTime               |-> sendingTime.value ], sendingTime.rest)

ZeroPendingMassCancelMessage ==
    [ clordid                   |-> [i \in 1 .. 20 |-> 0],
      massCancelInst            |-> [i \in 1 .. 1 |-> 0],
      lockoutIdOptional         |-> [i \in 1 .. 8 |-> 0],
      efidOptional              |-> [i \in 1 .. 4 |-> 0],
      underlyingOrSeries        |-> [i \in 1 .. 1 |-> 0],
      underlier                 |-> [i \in 1 .. 6 |-> 0],
      optionsSecurityIdOptional |-> [i \in 1 .. 8 |-> 0],
      cancelGroupId             |-> [i \in 1 .. 2 |-> 0],
      sendingTime               |-> [i \in 1 .. 8 |-> 0] ]

(* Pending Mass Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedPendingMassCancelMessage ==
    { ZeroPendingMassCancelMessage }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.massCancelInst = one] : one \in Sample(1) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.lockoutIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.underlyingOrSeries = one] : one \in Sample(1) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.optionsSecurityIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.cancelGroupId = one] : one \in Sample(2) }
        \cup { [ZeroPendingMassCancelMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Mass Cancel Reject Message: 52 bytes                                    *)
(***************************************************************************)

MassCancelRejectMessage ==
    [ clordid                    : Sample(20),
      massCancelRejectReason     : Sample(2),
      efidOptional               : Sample(4),
      underlyingOrSeriesOptional : Sample(1),
      underlierOptional          : Sample(6),
      optionsSecurityIdOptional  : Sample(8),
      cancelGroupId              : Sample(2),
      massCancelInst             : Sample(1),
      sendingTime                : Sample(8) ]

EncodeMassCancelRejectMessage(message) ==
    message.clordid
        \o message.massCancelRejectReason
        \o message.efidOptional
        \o message.underlyingOrSeriesOptional
        \o message.underlierOptional
        \o message.optionsSecurityIdOptional
        \o message.cancelGroupId
        \o message.massCancelInst
        \o message.sendingTime

DecodeMassCancelRejectMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET massCancelRejectReason == ReadBytes(clordid.rest, 2) IN IF ~massCancelRejectReason.ok THEN Fail ELSE
    LET efidOptional == ReadBytes(massCancelRejectReason.rest, 4) IN IF ~efidOptional.ok THEN Fail ELSE
    LET underlyingOrSeriesOptional == ReadBytes(efidOptional.rest, 1) IN IF ~underlyingOrSeriesOptional.ok THEN Fail ELSE
    LET underlierOptional == ReadBytes(underlyingOrSeriesOptional.rest, 6) IN IF ~underlierOptional.ok THEN Fail ELSE
    LET optionsSecurityIdOptional == ReadBytes(underlierOptional.rest, 8) IN IF ~optionsSecurityIdOptional.ok THEN Fail ELSE
    LET cancelGroupId == ReadBytes(optionsSecurityIdOptional.rest, 2) IN IF ~cancelGroupId.ok THEN Fail ELSE
    LET massCancelInst == ReadBytes(cancelGroupId.rest, 1) IN IF ~massCancelInst.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(massCancelInst.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ clordid                    |-> clordid.value,
         massCancelRejectReason     |-> massCancelRejectReason.value,
         efidOptional               |-> efidOptional.value,
         underlyingOrSeriesOptional |-> underlyingOrSeriesOptional.value,
         underlierOptional          |-> underlierOptional.value,
         optionsSecurityIdOptional  |-> optionsSecurityIdOptional.value,
         cancelGroupId              |-> cancelGroupId.value,
         massCancelInst             |-> massCancelInst.value,
         sendingTime                |-> sendingTime.value ], sendingTime.rest)

ZeroMassCancelRejectMessage ==
    [ clordid                    |-> [i \in 1 .. 20 |-> 0],
      massCancelRejectReason     |-> [i \in 1 .. 2 |-> 0],
      efidOptional               |-> [i \in 1 .. 4 |-> 0],
      underlyingOrSeriesOptional |-> [i \in 1 .. 1 |-> 0],
      underlierOptional          |-> [i \in 1 .. 6 |-> 0],
      optionsSecurityIdOptional  |-> [i \in 1 .. 8 |-> 0],
      cancelGroupId              |-> [i \in 1 .. 2 |-> 0],
      massCancelInst             |-> [i \in 1 .. 1 |-> 0],
      sendingTime                |-> [i \in 1 .. 8 |-> 0] ]

(* Mass Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelRejectMessage ==
    { ZeroMassCancelRejectMessage }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.massCancelRejectReason = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.efidOptional = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.underlyingOrSeriesOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.underlierOptional = one] : one \in Sample(6) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.optionsSecurityIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.cancelGroupId = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.massCancelInst = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Mass Cancel Done Message: 40 bytes                                      *)
(***************************************************************************)

MassCancelDoneMessage ==
    [ clordid             : Sample(20),
      totalAffectedOrders : Sample(4),
      sendingTime         : Sample(8),
      transactTime        : Sample(8) ]

EncodeMassCancelDoneMessage(message) ==
    message.clordid
        \o message.totalAffectedOrders
        \o message.sendingTime
        \o message.transactTime

DecodeMassCancelDoneMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(clordid.rest, 4) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(totalAffectedOrders.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    Ok([ clordid             |-> clordid.value,
         totalAffectedOrders |-> totalAffectedOrders.value,
         sendingTime         |-> sendingTime.value,
         transactTime        |-> transactTime.value ], transactTime.rest)

ZeroMassCancelDoneMessage ==
    [ clordid             |-> [i \in 1 .. 20 |-> 0],
      totalAffectedOrders |-> [i \in 1 .. 4 |-> 0],
      sendingTime         |-> [i \in 1 .. 8 |-> 0],
      transactTime        |-> [i \in 1 .. 8 |-> 0] ]

(* Mass Cancel Done Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelDoneMessage ==
    { ZeroMassCancelDoneMessage }
        \cup { [ZeroMassCancelDoneMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroMassCancelDoneMessage EXCEPT !.totalAffectedOrders = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelDoneMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelDoneMessage EXCEPT !.transactTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Cancel Reject Message: 41 bytes                                   *)
(***************************************************************************)

OrderCancelRejectMessage ==
    [ clordid                   : Sample(20),
      listSeqNo                 : Sample(1),
      cxlRejResponseTo          : Sample(1),
      cxlRejReason              : Sample(2),
      optionsSecurityIdOptional : Sample(8),
      sideOptional              : Sample(1),
      sendingTime               : Sample(8) ]

EncodeOrderCancelRejectMessage(message) ==
    message.clordid
        \o message.listSeqNo
        \o message.cxlRejResponseTo
        \o message.cxlRejReason
        \o message.optionsSecurityIdOptional
        \o message.sideOptional
        \o message.sendingTime

DecodeOrderCancelRejectMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET listSeqNo == ReadBytes(clordid.rest, 1) IN IF ~listSeqNo.ok THEN Fail ELSE
    LET cxlRejResponseTo == ReadBytes(listSeqNo.rest, 1) IN IF ~cxlRejResponseTo.ok THEN Fail ELSE
    LET cxlRejReason == ReadBytes(cxlRejResponseTo.rest, 2) IN IF ~cxlRejReason.ok THEN Fail ELSE
    LET optionsSecurityIdOptional == ReadBytes(cxlRejReason.rest, 8) IN IF ~optionsSecurityIdOptional.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(optionsSecurityIdOptional.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(sideOptional.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ clordid                   |-> clordid.value,
         listSeqNo                 |-> listSeqNo.value,
         cxlRejResponseTo          |-> cxlRejResponseTo.value,
         cxlRejReason              |-> cxlRejReason.value,
         optionsSecurityIdOptional |-> optionsSecurityIdOptional.value,
         sideOptional              |-> sideOptional.value,
         sendingTime               |-> sendingTime.value ], sendingTime.rest)

ZeroOrderCancelRejectMessage ==
    [ clordid                   |-> [i \in 1 .. 20 |-> 0],
      listSeqNo                 |-> [i \in 1 .. 1 |-> 0],
      cxlRejResponseTo          |-> [i \in 1 .. 1 |-> 0],
      cxlRejReason              |-> [i \in 1 .. 2 |-> 0],
      optionsSecurityIdOptional |-> [i \in 1 .. 8 |-> 0],
      sideOptional              |-> [i \in 1 .. 1 |-> 0],
      sendingTime               |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelRejectMessage ==
    { ZeroOrderCancelRejectMessage }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.listSeqNo = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cxlRejResponseTo = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.cxlRejReason = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.optionsSecurityIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Nested Parties Group: 18 bytes                                          *)
(***************************************************************************)

NestedPartiesGroup ==
    [ nestedPartyId       : Sample(16),
      nestedPartyIdSource : Sample(1),
      nestedPartyRole     : Sample(1) ]

EncodeNestedPartiesGroup(message) ==
    message.nestedPartyId
        \o message.nestedPartyIdSource
        \o message.nestedPartyRole

DecodeNestedPartiesGroup(bytes) ==
    LET nestedPartyId == ReadBytes(bytes, 16) IN IF ~nestedPartyId.ok THEN Fail ELSE
    LET nestedPartyIdSource == ReadBytes(nestedPartyId.rest, 1) IN IF ~nestedPartyIdSource.ok THEN Fail ELSE
    LET nestedPartyRole == ReadBytes(nestedPartyIdSource.rest, 1) IN IF ~nestedPartyRole.ok THEN Fail ELSE
    Ok([ nestedPartyId       |-> nestedPartyId.value,
         nestedPartyIdSource |-> nestedPartyIdSource.value,
         nestedPartyRole     |-> nestedPartyRole.value ], nestedPartyRole.rest)

ZeroNestedPartiesGroup ==
    [ nestedPartyId       |-> [i \in 1 .. 16 |-> 0],
      nestedPartyIdSource |-> [i \in 1 .. 1 |-> 0],
      nestedPartyRole     |-> [i \in 1 .. 1 |-> 0] ]

(* Nested Parties Group at zero, then each field in turn at the values it is checked at *)
CheckedNestedPartiesGroup ==
    { ZeroNestedPartiesGroup }
        \cup { [ZeroNestedPartiesGroup EXCEPT !.nestedPartyId = one] : one \in Sample(16) }
        \cup { [ZeroNestedPartiesGroup EXCEPT !.nestedPartyIdSource = one] : one \in Sample(1) }
        \cup { [ZeroNestedPartiesGroup EXCEPT !.nestedPartyRole = one] : one \in Sample(1) }

(* A run of Nested Parties Group, written one after another *)
RECURSIVE EncodeNestedPartiesGroupList(_)
EncodeNestedPartiesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNestedPartiesGroup(Head(messages)) \o EncodeNestedPartiesGroupList(Tail(messages))

(* As many Nested Parties Group as the field that counts them says *)
RECURSIVE ReadNestedPartiesGroupList(_, _)
ReadNestedPartiesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNestedPartiesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNestedPartiesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Nested Parties Group of each kind, for the lists that carry them *)
OneNestedPartiesGroup == { ZeroNestedPartiesGroup }

(***************************************************************************)
(* Nested Parties Groups                                                   *)
(***************************************************************************)

NestedPartiesGroups ==
    [ blockLengthShort   : Sample(1),
      nestedPartiesGroup : SampleLists(OneNestedPartiesGroup) ]

EncodeNestedPartiesGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.nestedPartiesGroup), 1)
        \o EncodeNestedPartiesGroupList(message.nestedPartiesGroup)

DecodeNestedPartiesGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET nestedPartiesGroup == ReadNestedPartiesGroupList(numInGroup.rest, numInGroup.value) IN IF ~nestedPartiesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort   |-> blockLengthShort.value,
         nestedPartiesGroup |-> nestedPartiesGroup.value ], nestedPartiesGroup.rest)

ZeroNestedPartiesGroups ==
    [ blockLengthShort   |-> [i \in 1 .. 1 |-> 0],
      nestedPartiesGroup |-> << >> ]

(* Nested Parties Groups at zero, then each field in turn at the values it is checked at *)
CheckedNestedPartiesGroups ==
    { ZeroNestedPartiesGroups }
        \cup { [ZeroNestedPartiesGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroNestedPartiesGroups EXCEPT !.nestedPartiesGroup = one] : one \in SampleLists(OneNestedPartiesGroup) }

(***************************************************************************)
(* Reported Allocations Group                                              *)
(***************************************************************************)

ReportedAllocationsGroup ==
    [ allocQty                : Sample(4),
      allocPositionEffect     : Sample(1),
      tradingCapacityOptional : Sample(1),
      allocId                 : Sample(20),
      nestedPartiesGroups     : NestedPartiesGroups ]

EncodeReportedAllocationsGroup(message) ==
    message.allocQty
        \o message.allocPositionEffect
        \o message.tradingCapacityOptional
        \o message.allocId
        \o EncodeNestedPartiesGroups(message.nestedPartiesGroups)

DecodeReportedAllocationsGroup(bytes) ==
    LET allocQty == ReadBytes(bytes, 4) IN IF ~allocQty.ok THEN Fail ELSE
    LET allocPositionEffect == ReadBytes(allocQty.rest, 1) IN IF ~allocPositionEffect.ok THEN Fail ELSE
    LET tradingCapacityOptional == ReadBytes(allocPositionEffect.rest, 1) IN IF ~tradingCapacityOptional.ok THEN Fail ELSE
    LET allocId == ReadBytes(tradingCapacityOptional.rest, 20) IN IF ~allocId.ok THEN Fail ELSE
    LET nestedPartiesGroups == DecodeNestedPartiesGroups(allocId.rest) IN IF ~nestedPartiesGroups.ok THEN Fail ELSE
    Ok([ allocQty                |-> allocQty.value,
         allocPositionEffect     |-> allocPositionEffect.value,
         tradingCapacityOptional |-> tradingCapacityOptional.value,
         allocId                 |-> allocId.value,
         nestedPartiesGroups     |-> nestedPartiesGroups.value ], nestedPartiesGroups.rest)

ZeroReportedAllocationsGroup ==
    [ allocQty                |-> [i \in 1 .. 4 |-> 0],
      allocPositionEffect     |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityOptional |-> [i \in 1 .. 1 |-> 0],
      allocId                 |-> [i \in 1 .. 20 |-> 0],
      nestedPartiesGroups     |-> ZeroNestedPartiesGroups ]

(* Reported Allocations Group at zero, then each field in turn at the values it is checked at *)
CheckedReportedAllocationsGroup ==
    { ZeroReportedAllocationsGroup }
        \cup { [ZeroReportedAllocationsGroup EXCEPT !.allocQty = one] : one \in Sample(4) }
        \cup { [ZeroReportedAllocationsGroup EXCEPT !.allocPositionEffect = one] : one \in Sample(1) }
        \cup { [ZeroReportedAllocationsGroup EXCEPT !.tradingCapacityOptional = one] : one \in Sample(1) }
        \cup { [ZeroReportedAllocationsGroup EXCEPT !.allocId = one] : one \in Sample(20) }
        \cup { [ZeroReportedAllocationsGroup EXCEPT !.nestedPartiesGroups = one] : one \in CheckedNestedPartiesGroups }

(* A run of Reported Allocations Group, written one after another *)
RECURSIVE EncodeReportedAllocationsGroupList(_)
EncodeReportedAllocationsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeReportedAllocationsGroup(Head(messages)) \o EncodeReportedAllocationsGroupList(Tail(messages))

(* As many Reported Allocations Group as the field that counts them says *)
RECURSIVE ReadReportedAllocationsGroupList(_, _)
ReadReportedAllocationsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeReportedAllocationsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadReportedAllocationsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Reported Allocations Group of each kind, for the lists that carry them *)
OneReportedAllocationsGroup == { ZeroReportedAllocationsGroup }

(***************************************************************************)
(* Reported Allocations Groups                                             *)
(***************************************************************************)

ReportedAllocationsGroups ==
    [ blockLengthShort         : Sample(1),
      reportedAllocationsGroup : SampleLists(OneReportedAllocationsGroup) ]

EncodeReportedAllocationsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.reportedAllocationsGroup), 1)
        \o EncodeReportedAllocationsGroupList(message.reportedAllocationsGroup)

DecodeReportedAllocationsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET reportedAllocationsGroup == ReadReportedAllocationsGroupList(numInGroup.rest, numInGroup.value) IN IF ~reportedAllocationsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort         |-> blockLengthShort.value,
         reportedAllocationsGroup |-> reportedAllocationsGroup.value ], reportedAllocationsGroup.rest)

ZeroReportedAllocationsGroups ==
    [ blockLengthShort         |-> [i \in 1 .. 1 |-> 0],
      reportedAllocationsGroup |-> << >> ]

(* Reported Allocations Groups at zero, then each field in turn at the values it is checked at *)
CheckedReportedAllocationsGroups ==
    { ZeroReportedAllocationsGroups }
        \cup { [ZeroReportedAllocationsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroReportedAllocationsGroups EXCEPT !.reportedAllocationsGroup = one] : one \in SampleLists(OneReportedAllocationsGroup) }

(***************************************************************************)
(* Allocation Instruction Ack Message                                      *)
(***************************************************************************)

AllocationInstructionAckMessage ==
    [ sendingTime               : Sample(8),
      allocId                   : Sample(20),
      allocType                 : Sample(1),
      allocTransType            : Sample(1),
      secondaryAllocId          : Sample(20),
      refAllocIdOptional        : Sample(20),
      allocStatus               : Sample(1),
      allocRejCode              : Sample(2),
      reportedAllocationsGroups : ReportedAllocationsGroups ]

EncodeAllocationInstructionAckMessage(message) ==
    message.sendingTime
        \o message.allocId
        \o message.allocType
        \o message.allocTransType
        \o message.secondaryAllocId
        \o message.refAllocIdOptional
        \o message.allocStatus
        \o message.allocRejCode
        \o EncodeReportedAllocationsGroups(message.reportedAllocationsGroups)

DecodeAllocationInstructionAckMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET allocId == ReadBytes(sendingTime.rest, 20) IN IF ~allocId.ok THEN Fail ELSE
    LET allocType == ReadBytes(allocId.rest, 1) IN IF ~allocType.ok THEN Fail ELSE
    LET allocTransType == ReadBytes(allocType.rest, 1) IN IF ~allocTransType.ok THEN Fail ELSE
    LET secondaryAllocId == ReadBytes(allocTransType.rest, 20) IN IF ~secondaryAllocId.ok THEN Fail ELSE
    LET refAllocIdOptional == ReadBytes(secondaryAllocId.rest, 20) IN IF ~refAllocIdOptional.ok THEN Fail ELSE
    LET allocStatus == ReadBytes(refAllocIdOptional.rest, 1) IN IF ~allocStatus.ok THEN Fail ELSE
    LET allocRejCode == ReadBytes(allocStatus.rest, 2) IN IF ~allocRejCode.ok THEN Fail ELSE
    LET reportedAllocationsGroups == DecodeReportedAllocationsGroups(allocRejCode.rest) IN IF ~reportedAllocationsGroups.ok THEN Fail ELSE
    Ok([ sendingTime               |-> sendingTime.value,
         allocId                   |-> allocId.value,
         allocType                 |-> allocType.value,
         allocTransType            |-> allocTransType.value,
         secondaryAllocId          |-> secondaryAllocId.value,
         refAllocIdOptional        |-> refAllocIdOptional.value,
         allocStatus               |-> allocStatus.value,
         allocRejCode              |-> allocRejCode.value,
         reportedAllocationsGroups |-> reportedAllocationsGroups.value ], reportedAllocationsGroups.rest)

ZeroAllocationInstructionAckMessage ==
    [ sendingTime               |-> [i \in 1 .. 8 |-> 0],
      allocId                   |-> [i \in 1 .. 20 |-> 0],
      allocType                 |-> [i \in 1 .. 1 |-> 0],
      allocTransType            |-> [i \in 1 .. 1 |-> 0],
      secondaryAllocId          |-> [i \in 1 .. 20 |-> 0],
      refAllocIdOptional        |-> [i \in 1 .. 20 |-> 0],
      allocStatus               |-> [i \in 1 .. 1 |-> 0],
      allocRejCode              |-> [i \in 1 .. 2 |-> 0],
      reportedAllocationsGroups |-> ZeroReportedAllocationsGroups ]

(* Allocation Instruction Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedAllocationInstructionAckMessage ==
    { ZeroAllocationInstructionAckMessage }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.allocId = one] : one \in Sample(20) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.allocType = one] : one \in Sample(1) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.allocTransType = one] : one \in Sample(1) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.secondaryAllocId = one] : one \in Sample(20) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.refAllocIdOptional = one] : one \in Sample(20) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.allocStatus = one] : one \in Sample(1) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.allocRejCode = one] : one \in Sample(2) }
        \cup { [ZeroAllocationInstructionAckMessage EXCEPT !.reportedAllocationsGroups = one] : one \in CheckedReportedAllocationsGroups }

(***************************************************************************)
(* Execution Allocations Group: 20 bytes                                   *)
(***************************************************************************)

ExecutionAllocationsGroup ==
    [ tradeId : Sample(8),
      lastQty : Sample(4),
      lastPx  : Sample(8) ]

EncodeExecutionAllocationsGroup(message) ==
    message.tradeId
        \o message.lastQty
        \o message.lastPx

DecodeExecutionAllocationsGroup(bytes) ==
    LET tradeId == ReadBytes(bytes, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(tradeId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET lastPx == ReadBytes(lastQty.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    Ok([ tradeId |-> tradeId.value,
         lastQty |-> lastQty.value,
         lastPx  |-> lastPx.value ], lastPx.rest)

ZeroExecutionAllocationsGroup ==
    [ tradeId |-> [i \in 1 .. 8 |-> 0],
      lastQty |-> [i \in 1 .. 4 |-> 0],
      lastPx  |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Allocations Group at zero, then each field in turn at the values it is checked at *)
CheckedExecutionAllocationsGroup ==
    { ZeroExecutionAllocationsGroup }
        \cup { [ZeroExecutionAllocationsGroup EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionAllocationsGroup EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionAllocationsGroup EXCEPT !.lastPx = one] : one \in Sample(8) }

(* A run of Execution Allocations Group, written one after another *)
RECURSIVE EncodeExecutionAllocationsGroupList(_)
EncodeExecutionAllocationsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeExecutionAllocationsGroup(Head(messages)) \o EncodeExecutionAllocationsGroupList(Tail(messages))

(* As many Execution Allocations Group as the field that counts them says *)
RECURSIVE ReadExecutionAllocationsGroupList(_, _)
ReadExecutionAllocationsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeExecutionAllocationsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadExecutionAllocationsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Execution Allocations Group of each kind, for the lists that carry them *)
OneExecutionAllocationsGroup == { ZeroExecutionAllocationsGroup }

(***************************************************************************)
(* Execution Allocations Groups                                            *)
(***************************************************************************)

ExecutionAllocationsGroups ==
    [ blockLengthShort          : Sample(1),
      executionAllocationsGroup : SampleLists(OneExecutionAllocationsGroup) ]

EncodeExecutionAllocationsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.executionAllocationsGroup), 1)
        \o EncodeExecutionAllocationsGroupList(message.executionAllocationsGroup)

DecodeExecutionAllocationsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET executionAllocationsGroup == ReadExecutionAllocationsGroupList(numInGroup.rest, numInGroup.value) IN IF ~executionAllocationsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort          |-> blockLengthShort.value,
         executionAllocationsGroup |-> executionAllocationsGroup.value ], executionAllocationsGroup.rest)

ZeroExecutionAllocationsGroups ==
    [ blockLengthShort          |-> [i \in 1 .. 1 |-> 0],
      executionAllocationsGroup |-> << >> ]

(* Execution Allocations Groups at zero, then each field in turn at the values it is checked at *)
CheckedExecutionAllocationsGroups ==
    { ZeroExecutionAllocationsGroups }
        \cup { [ZeroExecutionAllocationsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroExecutionAllocationsGroups EXCEPT !.executionAllocationsGroup = one] : one \in SampleLists(OneExecutionAllocationsGroup) }

(***************************************************************************)
(* Nested Parties Group: 18 bytes                                          *)
(***************************************************************************)

NestedPartiesGroup2 ==
    [ nestedPartyId       : Sample(16),
      nestedPartyIdSource : Sample(1),
      nestedPartyRole     : Sample(1) ]

EncodeNestedPartiesGroup2(message) ==
    message.nestedPartyId
        \o message.nestedPartyIdSource
        \o message.nestedPartyRole

DecodeNestedPartiesGroup2(bytes) ==
    LET nestedPartyId == ReadBytes(bytes, 16) IN IF ~nestedPartyId.ok THEN Fail ELSE
    LET nestedPartyIdSource == ReadBytes(nestedPartyId.rest, 1) IN IF ~nestedPartyIdSource.ok THEN Fail ELSE
    LET nestedPartyRole == ReadBytes(nestedPartyIdSource.rest, 1) IN IF ~nestedPartyRole.ok THEN Fail ELSE
    Ok([ nestedPartyId       |-> nestedPartyId.value,
         nestedPartyIdSource |-> nestedPartyIdSource.value,
         nestedPartyRole     |-> nestedPartyRole.value ], nestedPartyRole.rest)

ZeroNestedPartiesGroup2 ==
    [ nestedPartyId       |-> [i \in 1 .. 16 |-> 0],
      nestedPartyIdSource |-> [i \in 1 .. 1 |-> 0],
      nestedPartyRole     |-> [i \in 1 .. 1 |-> 0] ]

(* Nested Parties Group at zero, then each field in turn at the values it is checked at *)
CheckedNestedPartiesGroup2 ==
    { ZeroNestedPartiesGroup2 }
        \cup { [ZeroNestedPartiesGroup2 EXCEPT !.nestedPartyId = one] : one \in Sample(16) }
        \cup { [ZeroNestedPartiesGroup2 EXCEPT !.nestedPartyIdSource = one] : one \in Sample(1) }
        \cup { [ZeroNestedPartiesGroup2 EXCEPT !.nestedPartyRole = one] : one \in Sample(1) }

(* A run of Nested Parties Group, written one after another *)
RECURSIVE EncodeNestedPartiesGroup2List(_)
EncodeNestedPartiesGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNestedPartiesGroup2(Head(messages)) \o EncodeNestedPartiesGroup2List(Tail(messages))

(* As many Nested Parties Group as the field that counts them says *)
RECURSIVE ReadNestedPartiesGroup2List(_, _)
ReadNestedPartiesGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNestedPartiesGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNestedPartiesGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Nested Parties Group of each kind, for the lists that carry them *)
OneNestedPartiesGroup2 == { ZeroNestedPartiesGroup2 }

(***************************************************************************)
(* Nested Parties Groups                                                   *)
(***************************************************************************)

NestedPartiesGroups2 ==
    [ blockLengthShort   : Sample(1),
      nestedPartiesGroup : SampleLists(OneNestedPartiesGroup2) ]

EncodeNestedPartiesGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.nestedPartiesGroup), 1)
        \o EncodeNestedPartiesGroup2List(message.nestedPartiesGroup)

DecodeNestedPartiesGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET nestedPartiesGroup == ReadNestedPartiesGroup2List(numInGroup.rest, numInGroup.value) IN IF ~nestedPartiesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort   |-> blockLengthShort.value,
         nestedPartiesGroup |-> nestedPartiesGroup.value ], nestedPartiesGroup.rest)

ZeroNestedPartiesGroups2 ==
    [ blockLengthShort   |-> [i \in 1 .. 1 |-> 0],
      nestedPartiesGroup |-> << >> ]

(* Nested Parties Groups at zero, then each field in turn at the values it is checked at *)
CheckedNestedPartiesGroups2 ==
    { ZeroNestedPartiesGroups2 }
        \cup { [ZeroNestedPartiesGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroNestedPartiesGroups2 EXCEPT !.nestedPartiesGroup = one] : one \in SampleLists(OneNestedPartiesGroup2) }

(***************************************************************************)
(* Reported Allocations Group                                              *)
(***************************************************************************)

ReportedAllocationsGroup2 ==
    [ allocQty                : Sample(4),
      allocPositionEffect     : Sample(1),
      tradingCapacityOptional : Sample(1),
      allocId                 : Sample(20),
      nestedPartiesGroups     : NestedPartiesGroups2 ]

EncodeReportedAllocationsGroup2(message) ==
    message.allocQty
        \o message.allocPositionEffect
        \o message.tradingCapacityOptional
        \o message.allocId
        \o EncodeNestedPartiesGroups2(message.nestedPartiesGroups)

DecodeReportedAllocationsGroup2(bytes) ==
    LET allocQty == ReadBytes(bytes, 4) IN IF ~allocQty.ok THEN Fail ELSE
    LET allocPositionEffect == ReadBytes(allocQty.rest, 1) IN IF ~allocPositionEffect.ok THEN Fail ELSE
    LET tradingCapacityOptional == ReadBytes(allocPositionEffect.rest, 1) IN IF ~tradingCapacityOptional.ok THEN Fail ELSE
    LET allocId == ReadBytes(tradingCapacityOptional.rest, 20) IN IF ~allocId.ok THEN Fail ELSE
    LET nestedPartiesGroups == DecodeNestedPartiesGroups2(allocId.rest) IN IF ~nestedPartiesGroups.ok THEN Fail ELSE
    Ok([ allocQty                |-> allocQty.value,
         allocPositionEffect     |-> allocPositionEffect.value,
         tradingCapacityOptional |-> tradingCapacityOptional.value,
         allocId                 |-> allocId.value,
         nestedPartiesGroups     |-> nestedPartiesGroups.value ], nestedPartiesGroups.rest)

ZeroReportedAllocationsGroup2 ==
    [ allocQty                |-> [i \in 1 .. 4 |-> 0],
      allocPositionEffect     |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityOptional |-> [i \in 1 .. 1 |-> 0],
      allocId                 |-> [i \in 1 .. 20 |-> 0],
      nestedPartiesGroups     |-> ZeroNestedPartiesGroups2 ]

(* Reported Allocations Group at zero, then each field in turn at the values it is checked at *)
CheckedReportedAllocationsGroup2 ==
    { ZeroReportedAllocationsGroup2 }
        \cup { [ZeroReportedAllocationsGroup2 EXCEPT !.allocQty = one] : one \in Sample(4) }
        \cup { [ZeroReportedAllocationsGroup2 EXCEPT !.allocPositionEffect = one] : one \in Sample(1) }
        \cup { [ZeroReportedAllocationsGroup2 EXCEPT !.tradingCapacityOptional = one] : one \in Sample(1) }
        \cup { [ZeroReportedAllocationsGroup2 EXCEPT !.allocId = one] : one \in Sample(20) }
        \cup { [ZeroReportedAllocationsGroup2 EXCEPT !.nestedPartiesGroups = one] : one \in CheckedNestedPartiesGroups2 }

(* A run of Reported Allocations Group, written one after another *)
RECURSIVE EncodeReportedAllocationsGroup2List(_)
EncodeReportedAllocationsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeReportedAllocationsGroup2(Head(messages)) \o EncodeReportedAllocationsGroup2List(Tail(messages))

(* As many Reported Allocations Group as the field that counts them says *)
RECURSIVE ReadReportedAllocationsGroup2List(_, _)
ReadReportedAllocationsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeReportedAllocationsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadReportedAllocationsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Reported Allocations Group of each kind, for the lists that carry them *)
OneReportedAllocationsGroup2 == { ZeroReportedAllocationsGroup2 }

(***************************************************************************)
(* Reported Allocations Groups                                             *)
(***************************************************************************)

ReportedAllocationsGroups2 ==
    [ blockLengthShort         : Sample(1),
      reportedAllocationsGroup : SampleLists(OneReportedAllocationsGroup2) ]

EncodeReportedAllocationsGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.reportedAllocationsGroup), 1)
        \o EncodeReportedAllocationsGroup2List(message.reportedAllocationsGroup)

DecodeReportedAllocationsGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET reportedAllocationsGroup == ReadReportedAllocationsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~reportedAllocationsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort         |-> blockLengthShort.value,
         reportedAllocationsGroup |-> reportedAllocationsGroup.value ], reportedAllocationsGroup.rest)

ZeroReportedAllocationsGroups2 ==
    [ blockLengthShort         |-> [i \in 1 .. 1 |-> 0],
      reportedAllocationsGroup |-> << >> ]

(* Reported Allocations Groups at zero, then each field in turn at the values it is checked at *)
CheckedReportedAllocationsGroups2 ==
    { ZeroReportedAllocationsGroups2 }
        \cup { [ZeroReportedAllocationsGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroReportedAllocationsGroups2 EXCEPT !.reportedAllocationsGroup = one] : one \in SampleLists(OneReportedAllocationsGroup2) }

(***************************************************************************)
(* Allocation Instruction Alert Message                                    *)
(***************************************************************************)

AllocationInstructionAlertMessage ==
    [ sendingTime                : Sample(8),
      allocId                    : Sample(20),
      allocType                  : Sample(1),
      allocTransType             : Sample(1),
      refAllocIdOptional         : Sample(20),
      allocCancReplaceReason     : Sample(2),
      side                       : Sample(1),
      securityId                 : Sample(8),
      tradeDate                  : Sample(8),
      executionAllocationsGroups : ExecutionAllocationsGroups,
      reportedAllocationsGroups  : ReportedAllocationsGroups2 ]

EncodeAllocationInstructionAlertMessage(message) ==
    message.sendingTime
        \o message.allocId
        \o message.allocType
        \o message.allocTransType
        \o message.refAllocIdOptional
        \o message.allocCancReplaceReason
        \o message.side
        \o message.securityId
        \o message.tradeDate
        \o EncodeExecutionAllocationsGroups(message.executionAllocationsGroups)
        \o EncodeReportedAllocationsGroups2(message.reportedAllocationsGroups)

DecodeAllocationInstructionAlertMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET allocId == ReadBytes(sendingTime.rest, 20) IN IF ~allocId.ok THEN Fail ELSE
    LET allocType == ReadBytes(allocId.rest, 1) IN IF ~allocType.ok THEN Fail ELSE
    LET allocTransType == ReadBytes(allocType.rest, 1) IN IF ~allocTransType.ok THEN Fail ELSE
    LET refAllocIdOptional == ReadBytes(allocTransType.rest, 20) IN IF ~refAllocIdOptional.ok THEN Fail ELSE
    LET allocCancReplaceReason == ReadBytes(refAllocIdOptional.rest, 2) IN IF ~allocCancReplaceReason.ok THEN Fail ELSE
    LET side == ReadBytes(allocCancReplaceReason.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET securityId == ReadBytes(side.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(securityId.rest, 8) IN IF ~tradeDate.ok THEN Fail ELSE
    LET executionAllocationsGroups == DecodeExecutionAllocationsGroups(tradeDate.rest) IN IF ~executionAllocationsGroups.ok THEN Fail ELSE
    LET reportedAllocationsGroups == DecodeReportedAllocationsGroups2(executionAllocationsGroups.rest) IN IF ~reportedAllocationsGroups.ok THEN Fail ELSE
    Ok([ sendingTime                |-> sendingTime.value,
         allocId                    |-> allocId.value,
         allocType                  |-> allocType.value,
         allocTransType             |-> allocTransType.value,
         refAllocIdOptional         |-> refAllocIdOptional.value,
         allocCancReplaceReason     |-> allocCancReplaceReason.value,
         side                       |-> side.value,
         securityId                 |-> securityId.value,
         tradeDate                  |-> tradeDate.value,
         executionAllocationsGroups |-> executionAllocationsGroups.value,
         reportedAllocationsGroups  |-> reportedAllocationsGroups.value ], reportedAllocationsGroups.rest)

ZeroAllocationInstructionAlertMessage ==
    [ sendingTime                |-> [i \in 1 .. 8 |-> 0],
      allocId                    |-> [i \in 1 .. 20 |-> 0],
      allocType                  |-> [i \in 1 .. 1 |-> 0],
      allocTransType             |-> [i \in 1 .. 1 |-> 0],
      refAllocIdOptional         |-> [i \in 1 .. 20 |-> 0],
      allocCancReplaceReason     |-> [i \in 1 .. 2 |-> 0],
      side                       |-> [i \in 1 .. 1 |-> 0],
      securityId                 |-> [i \in 1 .. 8 |-> 0],
      tradeDate                  |-> [i \in 1 .. 8 |-> 0],
      executionAllocationsGroups |-> ZeroExecutionAllocationsGroups,
      reportedAllocationsGroups  |-> ZeroReportedAllocationsGroups2 ]

(* Allocation Instruction Alert Message at zero, then each field in turn at the values it is checked at *)
CheckedAllocationInstructionAlertMessage ==
    { ZeroAllocationInstructionAlertMessage }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.allocId = one] : one \in Sample(20) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.allocType = one] : one \in Sample(1) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.allocTransType = one] : one \in Sample(1) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.refAllocIdOptional = one] : one \in Sample(20) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.allocCancReplaceReason = one] : one \in Sample(2) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.tradeDate = one] : one \in Sample(8) }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.executionAllocationsGroups = one] : one \in CheckedExecutionAllocationsGroups }
        \cup { [ZeroAllocationInstructionAlertMessage EXCEPT !.reportedAllocationsGroups = one] : one \in CheckedReportedAllocationsGroups2 }

(***************************************************************************)
(* User Notification Message: 9 bytes                                      *)
(***************************************************************************)

UserNotificationMessage ==
    [ sendingTime : Sample(8),
      userStatus  : Sample(1) ]

EncodeUserNotificationMessage(message) ==
    message.sendingTime
        \o message.userStatus

DecodeUserNotificationMessage(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET userStatus == ReadBytes(sendingTime.rest, 1) IN IF ~userStatus.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value,
         userStatus  |-> userStatus.value ], userStatus.rest)

ZeroUserNotificationMessage ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0],
      userStatus  |-> [i \in 1 .. 1 |-> 0] ]

(* User Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedUserNotificationMessage ==
    { ZeroUserNotificationMessage }
        \cup { [ZeroUserNotificationMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.userStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Mass Cancel Clear Lockout Reject Message: 44 bytes                      *)
(***************************************************************************)

MassCancelClearLockoutRejectMessage ==
    [ clordid     : Sample(20),
      underlier   : Sample(6),
      lockoutId   : Sample(8),
      rejReason   : Sample(2),
      sendingTime : Sample(8) ]

EncodeMassCancelClearLockoutRejectMessage(message) ==
    message.clordid
        \o message.underlier
        \o message.lockoutId
        \o message.rejReason
        \o message.sendingTime

DecodeMassCancelClearLockoutRejectMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlier == ReadBytes(clordid.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET lockoutId == ReadBytes(underlier.rest, 8) IN IF ~lockoutId.ok THEN Fail ELSE
    LET rejReason == ReadBytes(lockoutId.rest, 2) IN IF ~rejReason.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(rejReason.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ clordid     |-> clordid.value,
         underlier   |-> underlier.value,
         lockoutId   |-> lockoutId.value,
         rejReason   |-> rejReason.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroMassCancelClearLockoutRejectMessage ==
    [ clordid     |-> [i \in 1 .. 20 |-> 0],
      underlier   |-> [i \in 1 .. 6 |-> 0],
      lockoutId   |-> [i \in 1 .. 8 |-> 0],
      rejReason   |-> [i \in 1 .. 2 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Mass Cancel Clear Lockout Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelClearLockoutRejectMessage ==
    { ZeroMassCancelClearLockoutRejectMessage }
        \cup { [ZeroMassCancelClearLockoutRejectMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroMassCancelClearLockoutRejectMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroMassCancelClearLockoutRejectMessage EXCEPT !.lockoutId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelClearLockoutRejectMessage EXCEPT !.rejReason = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelClearLockoutRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Mass Cancel Clear Lockout Done Message: 50 bytes                        *)
(***************************************************************************)

MassCancelClearLockoutDoneMessage ==
    [ clordid      : Sample(20),
      underlier    : Sample(6),
      lockoutId    : Sample(8),
      sendingTime  : Sample(8),
      transactTime : Sample(8) ]

EncodeMassCancelClearLockoutDoneMessage(message) ==
    message.clordid
        \o message.underlier
        \o message.lockoutId
        \o message.sendingTime
        \o message.transactTime

DecodeMassCancelClearLockoutDoneMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET underlier == ReadBytes(clordid.rest, 6) IN IF ~underlier.ok THEN Fail ELSE
    LET lockoutId == ReadBytes(underlier.rest, 8) IN IF ~lockoutId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(lockoutId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sendingTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    Ok([ clordid      |-> clordid.value,
         underlier    |-> underlier.value,
         lockoutId    |-> lockoutId.value,
         sendingTime  |-> sendingTime.value,
         transactTime |-> transactTime.value ], transactTime.rest)

ZeroMassCancelClearLockoutDoneMessage ==
    [ clordid      |-> [i \in 1 .. 20 |-> 0],
      underlier    |-> [i \in 1 .. 6 |-> 0],
      lockoutId    |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      transactTime |-> [i \in 1 .. 8 |-> 0] ]

(* Mass Cancel Clear Lockout Done Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelClearLockoutDoneMessage ==
    { ZeroMassCancelClearLockoutDoneMessage }
        \cup { [ZeroMassCancelClearLockoutDoneMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroMassCancelClearLockoutDoneMessage EXCEPT !.underlier = one] : one \in Sample(6) }
        \cup { [ZeroMassCancelClearLockoutDoneMessage EXCEPT !.lockoutId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelClearLockoutDoneMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelClearLockoutDoneMessage EXCEPT !.transactTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Mass Cancel Bulk Clear Lockout Reject Message: 30 bytes                 *)
(***************************************************************************)

MassCancelBulkClearLockoutRejectMessage ==
    [ clordid     : Sample(20),
      rejReason   : Sample(2),
      sendingTime : Sample(8) ]

EncodeMassCancelBulkClearLockoutRejectMessage(message) ==
    message.clordid
        \o message.rejReason
        \o message.sendingTime

DecodeMassCancelBulkClearLockoutRejectMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET rejReason == ReadBytes(clordid.rest, 2) IN IF ~rejReason.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(rejReason.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ clordid     |-> clordid.value,
         rejReason   |-> rejReason.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroMassCancelBulkClearLockoutRejectMessage ==
    [ clordid     |-> [i \in 1 .. 20 |-> 0],
      rejReason   |-> [i \in 1 .. 2 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Mass Cancel Bulk Clear Lockout Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelBulkClearLockoutRejectMessage ==
    { ZeroMassCancelBulkClearLockoutRejectMessage }
        \cup { [ZeroMassCancelBulkClearLockoutRejectMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroMassCancelBulkClearLockoutRejectMessage EXCEPT !.rejReason = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelBulkClearLockoutRejectMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Mass Cancel Bulk Clear Lockout Accepted Message: 28 bytes               *)
(***************************************************************************)

MassCancelBulkClearLockoutAcceptedMessage ==
    [ clordid     : Sample(20),
      sendingTime : Sample(8) ]

EncodeMassCancelBulkClearLockoutAcceptedMessage(message) ==
    message.clordid
        \o message.sendingTime

DecodeMassCancelBulkClearLockoutAcceptedMessage(bytes) ==
    LET clordid == ReadBytes(bytes, 20) IN IF ~clordid.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(clordid.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ clordid     |-> clordid.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroMassCancelBulkClearLockoutAcceptedMessage ==
    [ clordid     |-> [i \in 1 .. 20 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Mass Cancel Bulk Clear Lockout Accepted Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelBulkClearLockoutAcceptedMessage ==
    { ZeroMassCancelBulkClearLockoutAcceptedMessage }
        \cup { [ZeroMassCancelBulkClearLockoutAcceptedMessage EXCEPT !.clordid = one] : one \in Sample(20) }
        \cup { [ZeroMassCancelBulkClearLockoutAcceptedMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Server Payload, selected by Template Id                                 *)
(***************************************************************************)

ExecutionReportNewMessageCode == 11  \* 0x0b
ExecutionReportBulkQuotePendingNewMessageCode == 12  \* 0x0c
ExecutionReportBulkQuoteComponentNewMessageCode == 13  \* 0x0d
ExecutionReportRejectedMessageCode == 14  \* 0x0e
ExecutionReportTradeMessageCode == 15  \* 0x0f
ExecutionReportPendingCancelMessageCode == 16  \* 0x10
ExecutionReportCanceledMessageCode == 17  \* 0x11
ExecutionReportPendingReplaceMessageCode == 18  \* 0x12
ExecutionReportReplacedMessageCode == 19  \* 0x13
ExecutionReportTradeCorrectionMessageCode == 20  \* 0x14
ExecutionReportTradeBreakMessageCode == 21  \* 0x15
ExecutionReportRestatementMessageCode == 22  \* 0x16
PendingMassCancelMessageCode == 23  \* 0x17
MassCancelRejectMessageCode == 24  \* 0x18
MassCancelDoneMessageCode == 25  \* 0x19
OrderCancelRejectMessageCode == 26  \* 0x1a
AllocationInstructionAckMessageCode == 27  \* 0x1b
AllocationInstructionAlertMessageCode == 28  \* 0x1c
UserNotificationMessageCode == 29  \* 0x1d
MassCancelClearLockoutRejectMessageCode == 30  \* 0x1e
MassCancelClearLockoutDoneMessageCode == 31  \* 0x1f
MassCancelBulkClearLockoutRejectMessageCode == 35  \* 0x23
MassCancelBulkClearLockoutAcceptedMessageCode == 36  \* 0x24

ServerPayload ==
    [ tag : {ExecutionReportNewMessageCode}, body : ExecutionReportNewMessage ]
        \cup [ tag : {ExecutionReportBulkQuotePendingNewMessageCode}, body : ExecutionReportBulkQuotePendingNewMessage ]
        \cup [ tag : {ExecutionReportBulkQuoteComponentNewMessageCode}, body : ExecutionReportBulkQuoteComponentNewMessage ]
        \cup [ tag : {ExecutionReportRejectedMessageCode}, body : ExecutionReportRejectedMessage ]
        \cup [ tag : {ExecutionReportTradeMessageCode}, body : ExecutionReportTradeMessage ]
        \cup [ tag : {ExecutionReportPendingCancelMessageCode}, body : ExecutionReportPendingCancelMessage ]
        \cup [ tag : {ExecutionReportCanceledMessageCode}, body : ExecutionReportCanceledMessage ]
        \cup [ tag : {ExecutionReportPendingReplaceMessageCode}, body : ExecutionReportPendingReplaceMessage ]
        \cup [ tag : {ExecutionReportReplacedMessageCode}, body : ExecutionReportReplacedMessage ]
        \cup [ tag : {ExecutionReportTradeCorrectionMessageCode}, body : ExecutionReportTradeCorrectionMessage ]
        \cup [ tag : {ExecutionReportTradeBreakMessageCode}, body : ExecutionReportTradeBreakMessage ]
        \cup [ tag : {ExecutionReportRestatementMessageCode}, body : ExecutionReportRestatementMessage ]
        \cup [ tag : {PendingMassCancelMessageCode}, body : PendingMassCancelMessage ]
        \cup [ tag : {MassCancelRejectMessageCode}, body : MassCancelRejectMessage ]
        \cup [ tag : {MassCancelDoneMessageCode}, body : MassCancelDoneMessage ]
        \cup [ tag : {OrderCancelRejectMessageCode}, body : OrderCancelRejectMessage ]
        \cup [ tag : {AllocationInstructionAckMessageCode}, body : AllocationInstructionAckMessage ]
        \cup [ tag : {AllocationInstructionAlertMessageCode}, body : AllocationInstructionAlertMessage ]
        \cup [ tag : {UserNotificationMessageCode}, body : UserNotificationMessage ]
        \cup [ tag : {MassCancelClearLockoutRejectMessageCode}, body : MassCancelClearLockoutRejectMessage ]
        \cup [ tag : {MassCancelClearLockoutDoneMessageCode}, body : MassCancelClearLockoutDoneMessage ]
        \cup [ tag : {MassCancelBulkClearLockoutRejectMessageCode}, body : MassCancelBulkClearLockoutRejectMessage ]
        \cup [ tag : {MassCancelBulkClearLockoutAcceptedMessageCode}, body : MassCancelBulkClearLockoutAcceptedMessage ]

EncodeServerPayload(message) ==
    CASE message.tag = ExecutionReportNewMessageCode -> EncodeExecutionReportNewMessage(message.body)
      [] message.tag = ExecutionReportBulkQuotePendingNewMessageCode -> EncodeExecutionReportBulkQuotePendingNewMessage(message.body)
      [] message.tag = ExecutionReportBulkQuoteComponentNewMessageCode -> EncodeExecutionReportBulkQuoteComponentNewMessage(message.body)
      [] message.tag = ExecutionReportRejectedMessageCode -> EncodeExecutionReportRejectedMessage(message.body)
      [] message.tag = ExecutionReportTradeMessageCode -> EncodeExecutionReportTradeMessage(message.body)
      [] message.tag = ExecutionReportPendingCancelMessageCode -> EncodeExecutionReportPendingCancelMessage(message.body)
      [] message.tag = ExecutionReportCanceledMessageCode -> EncodeExecutionReportCanceledMessage(message.body)
      [] message.tag = ExecutionReportPendingReplaceMessageCode -> EncodeExecutionReportPendingReplaceMessage(message.body)
      [] message.tag = ExecutionReportReplacedMessageCode -> EncodeExecutionReportReplacedMessage(message.body)
      [] message.tag = ExecutionReportTradeCorrectionMessageCode -> EncodeExecutionReportTradeCorrectionMessage(message.body)
      [] message.tag = ExecutionReportTradeBreakMessageCode -> EncodeExecutionReportTradeBreakMessage(message.body)
      [] message.tag = ExecutionReportRestatementMessageCode -> EncodeExecutionReportRestatementMessage(message.body)
      [] message.tag = PendingMassCancelMessageCode -> EncodePendingMassCancelMessage(message.body)
      [] message.tag = MassCancelRejectMessageCode -> EncodeMassCancelRejectMessage(message.body)
      [] message.tag = MassCancelDoneMessageCode -> EncodeMassCancelDoneMessage(message.body)
      [] message.tag = OrderCancelRejectMessageCode -> EncodeOrderCancelRejectMessage(message.body)
      [] message.tag = AllocationInstructionAckMessageCode -> EncodeAllocationInstructionAckMessage(message.body)
      [] message.tag = AllocationInstructionAlertMessageCode -> EncodeAllocationInstructionAlertMessage(message.body)
      [] message.tag = UserNotificationMessageCode -> EncodeUserNotificationMessage(message.body)
      [] message.tag = MassCancelClearLockoutRejectMessageCode -> EncodeMassCancelClearLockoutRejectMessage(message.body)
      [] message.tag = MassCancelClearLockoutDoneMessageCode -> EncodeMassCancelClearLockoutDoneMessage(message.body)
      [] message.tag = MassCancelBulkClearLockoutRejectMessageCode -> EncodeMassCancelBulkClearLockoutRejectMessage(message.body)
      [] message.tag = MassCancelBulkClearLockoutAcceptedMessageCode -> EncodeMassCancelBulkClearLockoutAcceptedMessage(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = ExecutionReportNewMessageCode -> DecodeExecutionReportNewMessage(bytes)
              [] tag = ExecutionReportBulkQuotePendingNewMessageCode -> DecodeExecutionReportBulkQuotePendingNewMessage(bytes)
              [] tag = ExecutionReportBulkQuoteComponentNewMessageCode -> DecodeExecutionReportBulkQuoteComponentNewMessage(bytes)
              [] tag = ExecutionReportRejectedMessageCode -> DecodeExecutionReportRejectedMessage(bytes)
              [] tag = ExecutionReportTradeMessageCode -> DecodeExecutionReportTradeMessage(bytes)
              [] tag = ExecutionReportPendingCancelMessageCode -> DecodeExecutionReportPendingCancelMessage(bytes)
              [] tag = ExecutionReportCanceledMessageCode -> DecodeExecutionReportCanceledMessage(bytes)
              [] tag = ExecutionReportPendingReplaceMessageCode -> DecodeExecutionReportPendingReplaceMessage(bytes)
              [] tag = ExecutionReportReplacedMessageCode -> DecodeExecutionReportReplacedMessage(bytes)
              [] tag = ExecutionReportTradeCorrectionMessageCode -> DecodeExecutionReportTradeCorrectionMessage(bytes)
              [] tag = ExecutionReportTradeBreakMessageCode -> DecodeExecutionReportTradeBreakMessage(bytes)
              [] tag = ExecutionReportRestatementMessageCode -> DecodeExecutionReportRestatementMessage(bytes)
              [] tag = PendingMassCancelMessageCode -> DecodePendingMassCancelMessage(bytes)
              [] tag = MassCancelRejectMessageCode -> DecodeMassCancelRejectMessage(bytes)
              [] tag = MassCancelDoneMessageCode -> DecodeMassCancelDoneMessage(bytes)
              [] tag = OrderCancelRejectMessageCode -> DecodeOrderCancelRejectMessage(bytes)
              [] tag = AllocationInstructionAckMessageCode -> DecodeAllocationInstructionAckMessage(bytes)
              [] tag = AllocationInstructionAlertMessageCode -> DecodeAllocationInstructionAlertMessage(bytes)
              [] tag = UserNotificationMessageCode -> DecodeUserNotificationMessage(bytes)
              [] tag = MassCancelClearLockoutRejectMessageCode -> DecodeMassCancelClearLockoutRejectMessage(bytes)
              [] tag = MassCancelClearLockoutDoneMessageCode -> DecodeMassCancelClearLockoutDoneMessage(bytes)
              [] tag = MassCancelBulkClearLockoutRejectMessageCode -> DecodeMassCancelBulkClearLockoutRejectMessage(bytes)
              [] tag = MassCancelBulkClearLockoutAcceptedMessageCode -> DecodeMassCancelBulkClearLockoutAcceptedMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> ExecutionReportNewMessageCode, body |-> ZeroExecutionReportNewMessage]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> ExecutionReportNewMessageCode, body |-> one] : one \in CheckedExecutionReportNewMessage }
        \cup { [tag |-> ExecutionReportBulkQuotePendingNewMessageCode, body |-> one] : one \in CheckedExecutionReportBulkQuotePendingNewMessage }
        \cup { [tag |-> ExecutionReportBulkQuoteComponentNewMessageCode, body |-> one] : one \in CheckedExecutionReportBulkQuoteComponentNewMessage }
        \cup { [tag |-> ExecutionReportRejectedMessageCode, body |-> one] : one \in CheckedExecutionReportRejectedMessage }
        \cup { [tag |-> ExecutionReportTradeMessageCode, body |-> one] : one \in CheckedExecutionReportTradeMessage }
        \cup { [tag |-> ExecutionReportPendingCancelMessageCode, body |-> one] : one \in CheckedExecutionReportPendingCancelMessage }
        \cup { [tag |-> ExecutionReportCanceledMessageCode, body |-> one] : one \in CheckedExecutionReportCanceledMessage }
        \cup { [tag |-> ExecutionReportPendingReplaceMessageCode, body |-> one] : one \in CheckedExecutionReportPendingReplaceMessage }
        \cup { [tag |-> ExecutionReportReplacedMessageCode, body |-> one] : one \in CheckedExecutionReportReplacedMessage }
        \cup { [tag |-> ExecutionReportTradeCorrectionMessageCode, body |-> one] : one \in CheckedExecutionReportTradeCorrectionMessage }
        \cup { [tag |-> ExecutionReportTradeBreakMessageCode, body |-> one] : one \in CheckedExecutionReportTradeBreakMessage }
        \cup { [tag |-> ExecutionReportRestatementMessageCode, body |-> one] : one \in CheckedExecutionReportRestatementMessage }
        \cup { [tag |-> PendingMassCancelMessageCode, body |-> one] : one \in CheckedPendingMassCancelMessage }
        \cup { [tag |-> MassCancelRejectMessageCode, body |-> one] : one \in CheckedMassCancelRejectMessage }
        \cup { [tag |-> MassCancelDoneMessageCode, body |-> one] : one \in CheckedMassCancelDoneMessage }
        \cup { [tag |-> OrderCancelRejectMessageCode, body |-> one] : one \in CheckedOrderCancelRejectMessage }
        \cup { [tag |-> AllocationInstructionAckMessageCode, body |-> one] : one \in CheckedAllocationInstructionAckMessage }
        \cup { [tag |-> AllocationInstructionAlertMessageCode, body |-> one] : one \in CheckedAllocationInstructionAlertMessage }
        \cup { [tag |-> UserNotificationMessageCode, body |-> one] : one \in CheckedUserNotificationMessage }
        \cup { [tag |-> MassCancelClearLockoutRejectMessageCode, body |-> one] : one \in CheckedMassCancelClearLockoutRejectMessage }
        \cup { [tag |-> MassCancelClearLockoutDoneMessageCode, body |-> one] : one \in CheckedMassCancelClearLockoutDoneMessage }
        \cup { [tag |-> MassCancelBulkClearLockoutRejectMessageCode, body |-> one] : one \in CheckedMassCancelBulkClearLockoutRejectMessage }
        \cup { [tag |-> MassCancelBulkClearLockoutAcceptedMessageCode, body |-> one] : one \in CheckedMassCancelBulkClearLockoutAcceptedMessage }

(***************************************************************************)
(* Server Sbe Message                                                      *)
(***************************************************************************)

ServerSbeMessage ==
    [ blockLength   : Sample(2),
      schemaId      : Sample(1),
      version       : Sample(2),
      numGroups     : Sample(1),
      serverPayload : ServerPayload ]

EncodeServerSbeMessage(message) ==
    message.blockLength
        \o EncodeUIntBE(message.serverPayload.tag, 1)
        \o message.schemaId
        \o message.version
        \o message.numGroups
        \o EncodeServerPayload(message.serverPayload)

DecodeServerSbeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntBE(blockLength.rest, 1) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 1) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET numGroups == ReadBytes(version.rest, 1) IN IF ~numGroups.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(templateId.value, numGroups.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ blockLength   |-> blockLength.value,
         schemaId      |-> schemaId.value,
         version       |-> version.value,
         numGroups     |-> numGroups.value,
         serverPayload |-> serverPayload.value ], serverPayload.rest)

ZeroServerSbeMessage ==
    [ blockLength   |-> [i \in 1 .. 2 |-> 0],
      schemaId      |-> [i \in 1 .. 1 |-> 0],
      version       |-> [i \in 1 .. 2 |-> 0],
      numGroups     |-> [i \in 1 .. 1 |-> 0],
      serverPayload |-> ZeroServerPayload ]

(* Server Sbe Message at zero, then each field in turn at the values it is checked at *)
CheckedServerSbeMessage ==
    { ZeroServerSbeMessage }
        \cup { [ZeroServerSbeMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroServerSbeMessage EXCEPT !.schemaId = one] : one \in Sample(1) }
        \cup { [ZeroServerSbeMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroServerSbeMessage EXCEPT !.numGroups = one] : one \in Sample(1) }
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

(* Every Parties Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPartiesGroup ==
    \A message \in CheckedPartiesGroup :
        LET read == DecodePartiesGroup(EncodePartiesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Parties Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPartiesGroups ==
    \A message \in CheckedPartiesGroups :
        LET read == DecodePartiesGroups(EncodePartiesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report New Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportNewMessage ==
    \A message \in CheckedExecutionReportNewMessage :
        LET read == DecodeExecutionReportNewMessage(EncodeExecutionReportNewMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Parties Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPartiesGroup2 ==
    \A message \in CheckedPartiesGroup2 :
        LET read == DecodePartiesGroup2(EncodePartiesGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Parties Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPartiesGroups2 ==
    \A message \in CheckedPartiesGroups2 :
        LET read == DecodePartiesGroups2(EncodePartiesGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Bulk Quote Pending New Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportBulkQuotePendingNewMessage ==
    \A message \in CheckedExecutionReportBulkQuotePendingNewMessage :
        LET read == DecodeExecutionReportBulkQuotePendingNewMessage(EncodeExecutionReportBulkQuotePendingNewMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Bulk Quote Component New Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportBulkQuoteComponentNewMessage ==
    \A message \in CheckedExecutionReportBulkQuoteComponentNewMessage :
        LET read == DecodeExecutionReportBulkQuoteComponentNewMessage(EncodeExecutionReportBulkQuoteComponentNewMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Rejected Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportRejectedMessage ==
    \A message \in CheckedExecutionReportRejectedMessage :
        LET read == DecodeExecutionReportRejectedMessage(EncodeExecutionReportRejectedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Parties Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPartiesGroup3 ==
    \A message \in CheckedPartiesGroup3 :
        LET read == DecodePartiesGroup3(EncodePartiesGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Parties Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPartiesGroups3 ==
    \A message \in CheckedPartiesGroups3 :
        LET read == DecodePartiesGroups3(EncodePartiesGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeMessage ==
    \A message \in CheckedExecutionReportTradeMessage :
        LET read == DecodeExecutionReportTradeMessage(EncodeExecutionReportTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Pending Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportPendingCancelMessage ==
    \A message \in CheckedExecutionReportPendingCancelMessage :
        LET read == DecodeExecutionReportPendingCancelMessage(EncodeExecutionReportPendingCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Canceled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportCanceledMessage ==
    \A message \in CheckedExecutionReportCanceledMessage :
        LET read == DecodeExecutionReportCanceledMessage(EncodeExecutionReportCanceledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Pending Replace Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportPendingReplaceMessage ==
    \A message \in CheckedExecutionReportPendingReplaceMessage :
        LET read == DecodeExecutionReportPendingReplaceMessage(EncodeExecutionReportPendingReplaceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Replaced Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportReplacedMessage ==
    \A message \in CheckedExecutionReportReplacedMessage :
        LET read == DecodeExecutionReportReplacedMessage(EncodeExecutionReportReplacedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeCorrectionMessage ==
    \A message \in CheckedExecutionReportTradeCorrectionMessage :
        LET read == DecodeExecutionReportTradeCorrectionMessage(EncodeExecutionReportTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Trade Break Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportTradeBreakMessage ==
    \A message \in CheckedExecutionReportTradeBreakMessage :
        LET read == DecodeExecutionReportTradeBreakMessage(EncodeExecutionReportTradeBreakMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Restatement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportRestatementMessage ==
    \A message \in CheckedExecutionReportRestatementMessage :
        LET read == DecodeExecutionReportRestatementMessage(EncodeExecutionReportRestatementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Pending Mass Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPendingMassCancelMessage ==
    \A message \in CheckedPendingMassCancelMessage :
        LET read == DecodePendingMassCancelMessage(EncodePendingMassCancelMessage(message))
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

(* Every Mass Cancel Done Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelDoneMessage ==
    \A message \in CheckedMassCancelDoneMessage :
        LET read == DecodeMassCancelDoneMessage(EncodeMassCancelDoneMessage(message))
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

(* Every Nested Parties Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNestedPartiesGroup ==
    \A message \in CheckedNestedPartiesGroup :
        LET read == DecodeNestedPartiesGroup(EncodeNestedPartiesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nested Parties Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNestedPartiesGroups ==
    \A message \in CheckedNestedPartiesGroups :
        LET read == DecodeNestedPartiesGroups(EncodeNestedPartiesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reported Allocations Group decodes back to what was encoded, and leaves nothing over *)
RoundTripReportedAllocationsGroup ==
    \A message \in CheckedReportedAllocationsGroup :
        LET read == DecodeReportedAllocationsGroup(EncodeReportedAllocationsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reported Allocations Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripReportedAllocationsGroups ==
    \A message \in CheckedReportedAllocationsGroups :
        LET read == DecodeReportedAllocationsGroups(EncodeReportedAllocationsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Allocation Instruction Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAllocationInstructionAckMessage ==
    \A message \in CheckedAllocationInstructionAckMessage :
        LET read == DecodeAllocationInstructionAckMessage(EncodeAllocationInstructionAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Allocations Group decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionAllocationsGroup ==
    \A message \in CheckedExecutionAllocationsGroup :
        LET read == DecodeExecutionAllocationsGroup(EncodeExecutionAllocationsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Allocations Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionAllocationsGroups ==
    \A message \in CheckedExecutionAllocationsGroups :
        LET read == DecodeExecutionAllocationsGroups(EncodeExecutionAllocationsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nested Parties Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNestedPartiesGroup2 ==
    \A message \in CheckedNestedPartiesGroup2 :
        LET read == DecodeNestedPartiesGroup2(EncodeNestedPartiesGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nested Parties Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNestedPartiesGroups2 ==
    \A message \in CheckedNestedPartiesGroups2 :
        LET read == DecodeNestedPartiesGroups2(EncodeNestedPartiesGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reported Allocations Group decodes back to what was encoded, and leaves nothing over *)
RoundTripReportedAllocationsGroup2 ==
    \A message \in CheckedReportedAllocationsGroup2 :
        LET read == DecodeReportedAllocationsGroup2(EncodeReportedAllocationsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reported Allocations Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripReportedAllocationsGroups2 ==
    \A message \in CheckedReportedAllocationsGroups2 :
        LET read == DecodeReportedAllocationsGroups2(EncodeReportedAllocationsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Allocation Instruction Alert Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAllocationInstructionAlertMessage ==
    \A message \in CheckedAllocationInstructionAlertMessage :
        LET read == DecodeAllocationInstructionAlertMessage(EncodeAllocationInstructionAlertMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUserNotificationMessage ==
    \A message \in CheckedUserNotificationMessage :
        LET read == DecodeUserNotificationMessage(EncodeUserNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Clear Lockout Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelClearLockoutRejectMessage ==
    \A message \in CheckedMassCancelClearLockoutRejectMessage :
        LET read == DecodeMassCancelClearLockoutRejectMessage(EncodeMassCancelClearLockoutRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Clear Lockout Done Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelClearLockoutDoneMessage ==
    \A message \in CheckedMassCancelClearLockoutDoneMessage :
        LET read == DecodeMassCancelClearLockoutDoneMessage(EncodeMassCancelClearLockoutDoneMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Bulk Clear Lockout Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelBulkClearLockoutRejectMessage ==
    \A message \in CheckedMassCancelBulkClearLockoutRejectMessage :
        LET read == DecodeMassCancelBulkClearLockoutRejectMessage(EncodeMassCancelBulkClearLockoutRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Bulk Clear Lockout Accepted Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelBulkClearLockoutAcceptedMessage ==
    \A message \in CheckedMassCancelBulkClearLockoutAcceptedMessage :
        LET read == DecodeMassCancelBulkClearLockoutAcceptedMessage(EncodeMassCancelBulkClearLockoutAcceptedMessage(message))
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

(* Parties Group laid out: what each field holds, and the bytes the model sends it as *)
LaidPartiesGroup ==
    << [ value |-> [ partyId       |-> Placed(1, 16),
                     partyIdSource |-> Placed(17, 1),
                     partyRole     |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Parties Group writes every byte where the model places it, and reads it from there *)
LayoutPartiesGroup ==
    \A at \in DOMAIN LaidPartiesGroup :
        LET laid == LaidPartiesGroup[at]
            read == DecodePartiesGroup(laid.sent)
        IN  /\ EncodePartiesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Parties Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidPartiesGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     partiesGroup     |-> <<LaidPartiesGroup[1].value, LaidPartiesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidPartiesGroup[1].sent \o LaidPartiesGroup[1].sent ] >>

(* Parties Groups writes every byte where the model places it, and reads it from there *)
LayoutPartiesGroups ==
    \A at \in DOMAIN LaidPartiesGroups :
        LET laid == LaidPartiesGroups[at]
            read == DecodePartiesGroups(laid.sent)
        IN  /\ EncodePartiesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report New Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportNewMessage ==
    << [ value |-> [ orderId                |-> Placed(1, 8),
                     clordid                |-> Placed(9, 20),
                     listSeqNo              |-> Placed(29, 1),
                     execId                 |-> Placed(30, 8),
                     ordStatus              |-> Placed(38, 1),
                     securityId             |-> Placed(39, 8),
                     side                   |-> Placed(47, 1),
                     orderQty               |-> Placed(48, 4),
                     ordType                |-> Placed(52, 1),
                     priceOptional          |-> Placed(53, 8),
                     timeInForce            |-> Placed(61, 1),
                     positionEffectOptional |-> Placed(62, 1),
                     execInst               |-> Placed(63, 2),
                     tradingCapacity        |-> Placed(65, 1),
                     repriceFrequency       |-> Placed(66, 1),
                     repriceBehavior        |-> Placed(67, 1),
                     leavesQty              |-> Placed(68, 4),
                     cumQty                 |-> Placed(72, 4),
                     sendingTime            |-> Placed(76, 8),
                     transactTime           |-> Placed(84, 8),
                     mtpGroupId             |-> Placed(92, 2),
                     matchTradePrevention   |-> Placed(94, 1),
                     cancelGroupId          |-> Placed(95, 2),
                     riskGroupId            |-> Placed(97, 2),
                     partiesGroups          |-> LaidPartiesGroups[1].value ],
         sent  |-> Placed(1, 98) \o LaidPartiesGroups[1].sent ] >>

(* Execution Report New Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportNewMessage ==
    \A at \in DOMAIN LaidExecutionReportNewMessage :
        LET laid == LaidExecutionReportNewMessage[at]
            read == DecodeExecutionReportNewMessage(laid.sent)
        IN  /\ EncodeExecutionReportNewMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Parties Group laid out: what each field holds, and the bytes the model sends it as *)
LaidPartiesGroup2 ==
    << [ value |-> [ partyId       |-> Placed(1, 16),
                     partyIdSource |-> Placed(17, 1),
                     partyRole     |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Parties Group writes every byte where the model places it, and reads it from there *)
LayoutPartiesGroup2 ==
    \A at \in DOMAIN LaidPartiesGroup2 :
        LET laid == LaidPartiesGroup2[at]
            read == DecodePartiesGroup2(laid.sent)
        IN  /\ EncodePartiesGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Parties Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidPartiesGroups2 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     partiesGroup     |-> <<LaidPartiesGroup2[1].value, LaidPartiesGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidPartiesGroup2[1].sent \o LaidPartiesGroup2[1].sent ] >>

(* Parties Groups writes every byte where the model places it, and reads it from there *)
LayoutPartiesGroups2 ==
    \A at \in DOMAIN LaidPartiesGroups2 :
        LET laid == LaidPartiesGroups2[at]
            read == DecodePartiesGroups2(laid.sent)
        IN  /\ EncodePartiesGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Bulk Quote Pending New Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportBulkQuotePendingNewMessage ==
    << [ value |-> [ clordid              |-> Placed(1, 20),
                     symbol               |-> Placed(21, 6),
                     timeInForce          |-> Placed(27, 1),
                     execInst             |-> Placed(28, 2),
                     tradingCapacity      |-> Placed(30, 1),
                     sendingTime          |-> Placed(31, 8),
                     transactTime         |-> Placed(39, 8),
                     mtpGroupId           |-> Placed(47, 2),
                     matchTradePrevention |-> Placed(49, 1),
                     cancelGroupId        |-> Placed(50, 2),
                     riskGroupId          |-> Placed(52, 2),
                     numberOfOrders       |-> Placed(54, 1),
                     partiesGroups        |-> LaidPartiesGroups2[1].value ],
         sent  |-> Placed(1, 54) \o LaidPartiesGroups2[1].sent ] >>

(* Execution Report Bulk Quote Pending New Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportBulkQuotePendingNewMessage ==
    \A at \in DOMAIN LaidExecutionReportBulkQuotePendingNewMessage :
        LET laid == LaidExecutionReportBulkQuotePendingNewMessage[at]
            read == DecodeExecutionReportBulkQuotePendingNewMessage(laid.sent)
        IN  /\ EncodeExecutionReportBulkQuotePendingNewMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Bulk Quote Component New Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportBulkQuoteComponentNewMessage ==
    << [ value |-> [ orderId       |-> Placed(1, 8),
                     clordid       |-> Placed(9, 20),
                     listSeqNo     |-> Placed(29, 1),
                     execId        |-> Placed(30, 8),
                     ordStatus     |-> Placed(38, 1),
                     securityId    |-> Placed(39, 8),
                     side          |-> Placed(47, 1),
                     orderQty      |-> Placed(48, 4),
                     priceOptional |-> Placed(52, 8),
                     leavesQty     |-> Placed(60, 4),
                     cumQty        |-> Placed(64, 4),
                     sendingTime   |-> Placed(68, 8),
                     transactTime  |-> Placed(76, 8) ],
         sent  |-> Placed(1, 83) ] >>

(* Execution Report Bulk Quote Component New Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportBulkQuoteComponentNewMessage ==
    \A at \in DOMAIN LaidExecutionReportBulkQuoteComponentNewMessage :
        LET laid == LaidExecutionReportBulkQuoteComponentNewMessage[at]
            read == DecodeExecutionReportBulkQuoteComponentNewMessage(laid.sent)
        IN  /\ EncodeExecutionReportBulkQuoteComponentNewMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Rejected Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportRejectedMessage ==
    << [ value |-> [ clordid           |-> Placed(1, 20),
                     listSeqNo         |-> Placed(21, 1),
                     execId            |-> Placed(22, 8),
                     ordStatus         |-> Placed(30, 1),
                     orderRejectReason |-> Placed(31, 2),
                     securityId        |-> Placed(33, 8),
                     side              |-> Placed(41, 1),
                     leavesQty         |-> Placed(42, 4),
                     cumQty            |-> Placed(46, 4),
                     sendingTime       |-> Placed(50, 8) ],
         sent  |-> Placed(1, 57) ] >>

(* Execution Report Rejected Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportRejectedMessage ==
    \A at \in DOMAIN LaidExecutionReportRejectedMessage :
        LET laid == LaidExecutionReportRejectedMessage[at]
            read == DecodeExecutionReportRejectedMessage(laid.sent)
        IN  /\ EncodeExecutionReportRejectedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Parties Group laid out: what each field holds, and the bytes the model sends it as *)
LaidPartiesGroup3 ==
    << [ value |-> [ partyId       |-> Placed(1, 16),
                     partyIdSource |-> Placed(17, 1),
                     partyRole     |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Parties Group writes every byte where the model places it, and reads it from there *)
LayoutPartiesGroup3 ==
    \A at \in DOMAIN LaidPartiesGroup3 :
        LET laid == LaidPartiesGroup3[at]
            read == DecodePartiesGroup3(laid.sent)
        IN  /\ EncodePartiesGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Parties Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidPartiesGroups3 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     partiesGroup     |-> <<LaidPartiesGroup3[1].value, LaidPartiesGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidPartiesGroup3[1].sent \o LaidPartiesGroup3[1].sent ] >>

(* Parties Groups writes every byte where the model places it, and reads it from there *)
LayoutPartiesGroups3 ==
    \A at \in DOMAIN LaidPartiesGroups3 :
        LET laid == LaidPartiesGroups3[at]
            read == DecodePartiesGroups3(laid.sent)
        IN  /\ EncodePartiesGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeMessage ==
    << [ value |-> [ orderId               |-> Placed(1, 8),
                     clordid               |-> Placed(9, 20),
                     listSeqNo             |-> Placed(29, 1),
                     trdMatchId            |-> Placed(30, 8),
                     execId                |-> Placed(38, 8),
                     ordStatus             |-> Placed(46, 1),
                     securityId            |-> Placed(47, 8),
                     side                  |-> Placed(55, 1),
                     lastQty               |-> Placed(56, 4),
                     lastPx                |-> Placed(60, 8),
                     leavesQty             |-> Placed(68, 4),
                     cumQty                |-> Placed(72, 4),
                     sendingTime           |-> Placed(76, 8),
                     transactTime          |-> Placed(84, 8),
                     lastLiquidityInd      |-> Placed(92, 1),
                     lastMkt               |-> Placed(93, 4),
                     positionEffect        |-> Placed(97, 1),
                     tradingCapacity       |-> Placed(98, 1),
                     contraTradingCapacity |-> Placed(99, 1),
                     partiesGroups         |-> LaidPartiesGroups3[1].value ],
         sent  |-> Placed(1, 99) \o LaidPartiesGroups3[1].sent ] >>

(* Execution Report Trade Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeMessage ==
    \A at \in DOMAIN LaidExecutionReportTradeMessage :
        LET laid == LaidExecutionReportTradeMessage[at]
            read == DecodeExecutionReportTradeMessage(laid.sent)
        IN  /\ EncodeExecutionReportTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Pending Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportPendingCancelMessage ==
    << [ value |-> [ orderId      |-> Placed(1, 8),
                     clordid      |-> Placed(9, 20),
                     listSeqNo    |-> Placed(29, 1),
                     origclordid  |-> Placed(30, 20),
                     ordStatus    |-> Placed(50, 1),
                     securityId   |-> Placed(51, 8),
                     sideOptional |-> Placed(59, 1),
                     leavesQty    |-> Placed(60, 4),
                     cumQty       |-> Placed(64, 4),
                     sendingTime  |-> Placed(68, 8) ],
         sent  |-> Placed(1, 75) ] >>

(* Execution Report Pending Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportPendingCancelMessage ==
    \A at \in DOMAIN LaidExecutionReportPendingCancelMessage :
        LET laid == LaidExecutionReportPendingCancelMessage[at]
            read == DecodeExecutionReportPendingCancelMessage(laid.sent)
        IN  /\ EncodeExecutionReportPendingCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Canceled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportCanceledMessage ==
    << [ value |-> [ orderId             |-> Placed(1, 8),
                     clordid             |-> Placed(9, 20),
                     listSeqNo           |-> Placed(29, 1),
                     origclordidOptional |-> Placed(30, 20),
                     execId              |-> Placed(50, 8),
                     ordStatus           |-> Placed(58, 1),
                     cancelReason        |-> Placed(59, 1),
                     securityId          |-> Placed(60, 8),
                     sideOptional        |-> Placed(68, 1),
                     leavesQty           |-> Placed(69, 4),
                     cumQty              |-> Placed(73, 4),
                     sendingTime         |-> Placed(77, 8),
                     transactTime        |-> Placed(85, 8),
                     origListSeqNo       |-> Placed(93, 1) ],
         sent  |-> Placed(1, 93) ] >>

(* Execution Report Canceled Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportCanceledMessage ==
    \A at \in DOMAIN LaidExecutionReportCanceledMessage :
        LET laid == LaidExecutionReportCanceledMessage[at]
            read == DecodeExecutionReportCanceledMessage(laid.sent)
        IN  /\ EncodeExecutionReportCanceledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Pending Replace Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportPendingReplaceMessage ==
    << [ value |-> [ orderId       |-> Placed(1, 8),
                     clordid       |-> Placed(9, 20),
                     listSeqNo     |-> Placed(29, 1),
                     origclordid   |-> Placed(30, 20),
                     execId        |-> Placed(50, 8),
                     ordStatus     |-> Placed(58, 1),
                     securityId    |-> Placed(59, 8),
                     side          |-> Placed(67, 1),
                     orderQty      |-> Placed(68, 4),
                     ordType       |-> Placed(72, 1),
                     priceOptional |-> Placed(73, 8),
                     leavesQty     |-> Placed(81, 4),
                     cumQty        |-> Placed(85, 4),
                     sendingTime   |-> Placed(89, 8) ],
         sent  |-> Placed(1, 96) ] >>

(* Execution Report Pending Replace Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportPendingReplaceMessage ==
    \A at \in DOMAIN LaidExecutionReportPendingReplaceMessage :
        LET laid == LaidExecutionReportPendingReplaceMessage[at]
            read == DecodeExecutionReportPendingReplaceMessage(laid.sent)
        IN  /\ EncodeExecutionReportPendingReplaceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Replaced Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportReplacedMessage ==
    << [ value |-> [ orderId       |-> Placed(1, 8),
                     clordid       |-> Placed(9, 20),
                     listSeqNo     |-> Placed(29, 1),
                     origclordid   |-> Placed(30, 20),
                     execId        |-> Placed(50, 8),
                     ordStatus     |-> Placed(58, 1),
                     securityId    |-> Placed(59, 8),
                     side          |-> Placed(67, 1),
                     orderQty      |-> Placed(68, 4),
                     ordType       |-> Placed(72, 1),
                     priceOptional |-> Placed(73, 8),
                     leavesQty     |-> Placed(81, 4),
                     cumQty        |-> Placed(85, 4),
                     sendingTime   |-> Placed(89, 8),
                     transactTime  |-> Placed(97, 8),
                     origListSeqNo |-> Placed(105, 1) ],
         sent  |-> Placed(1, 105) ] >>

(* Execution Report Replaced Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportReplacedMessage ==
    \A at \in DOMAIN LaidExecutionReportReplacedMessage :
        LET laid == LaidExecutionReportReplacedMessage[at]
            read == DecodeExecutionReportReplacedMessage(laid.sent)
        IN  /\ EncodeExecutionReportReplacedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeCorrectionMessage ==
    << [ value |-> [ orderId     |-> Placed(1, 8),
                     clordid     |-> Placed(9, 20),
                     trdMatchId  |-> Placed(29, 8),
                     execId      |-> Placed(37, 8),
                     execRefId   |-> Placed(45, 8),
                     ordStatus   |-> Placed(53, 1),
                     listSeqNo   |-> Placed(54, 1),
                     securityId  |-> Placed(55, 8),
                     side        |-> Placed(63, 1),
                     lastQty     |-> Placed(64, 4),
                     lastPx      |-> Placed(68, 8),
                     leavesQty   |-> Placed(76, 4),
                     cumQty      |-> Placed(80, 4),
                     sendingTime |-> Placed(84, 8) ],
         sent  |-> Placed(1, 91) ] >>

(* Execution Report Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeCorrectionMessage ==
    \A at \in DOMAIN LaidExecutionReportTradeCorrectionMessage :
        LET laid == LaidExecutionReportTradeCorrectionMessage[at]
            read == DecodeExecutionReportTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeExecutionReportTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Trade Break Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportTradeBreakMessage ==
    << [ value |-> [ orderId     |-> Placed(1, 8),
                     clordid     |-> Placed(9, 20),
                     listSeqNo   |-> Placed(29, 1),
                     trdMatchId  |-> Placed(30, 8),
                     execId      |-> Placed(38, 8),
                     execRefId   |-> Placed(46, 8),
                     ordStatus   |-> Placed(54, 1),
                     securityId  |-> Placed(55, 8),
                     side        |-> Placed(63, 1),
                     leavesQty   |-> Placed(64, 4),
                     cumQty      |-> Placed(68, 4),
                     sendingTime |-> Placed(72, 8) ],
         sent  |-> Placed(1, 79) ] >>

(* Execution Report Trade Break Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportTradeBreakMessage ==
    \A at \in DOMAIN LaidExecutionReportTradeBreakMessage :
        LET laid == LaidExecutionReportTradeBreakMessage[at]
            read == DecodeExecutionReportTradeBreakMessage(laid.sent)
        IN  /\ EncodeExecutionReportTradeBreakMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Restatement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportRestatementMessage ==
    << [ value |-> [ orderId                   |-> Placed(1, 8),
                     clordid                   |-> Placed(9, 20),
                     listSeqNo                 |-> Placed(29, 1),
                     execId                    |-> Placed(30, 8),
                     ordStatus                 |-> Placed(38, 1),
                     securityId                |-> Placed(39, 8),
                     execRestatementReason     |-> Placed(47, 1),
                     extendedRestatementReason |-> Placed(48, 1),
                     side                      |-> Placed(49, 1),
                     lastPx                    |-> Placed(50, 8),
                     lastQtyOptional           |-> Placed(58, 4),
                     leavesQty                 |-> Placed(62, 4),
                     cumQty                    |-> Placed(66, 4),
                     sendingTime               |-> Placed(70, 8),
                     transactTime              |-> Placed(78, 8) ],
         sent  |-> Placed(1, 85) ] >>

(* Execution Report Restatement Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportRestatementMessage ==
    \A at \in DOMAIN LaidExecutionReportRestatementMessage :
        LET laid == LaidExecutionReportRestatementMessage[at]
            read == DecodeExecutionReportRestatementMessage(laid.sent)
        IN  /\ EncodeExecutionReportRestatementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Pending Mass Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPendingMassCancelMessage ==
    << [ value |-> [ clordid                   |-> Placed(1, 20),
                     massCancelInst            |-> Placed(21, 1),
                     lockoutIdOptional         |-> Placed(22, 8),
                     efidOptional              |-> Placed(30, 4),
                     underlyingOrSeries        |-> Placed(34, 1),
                     underlier                 |-> Placed(35, 6),
                     optionsSecurityIdOptional |-> Placed(41, 8),
                     cancelGroupId             |-> Placed(49, 2),
                     sendingTime               |-> Placed(51, 8) ],
         sent  |-> Placed(1, 58) ] >>

(* Pending Mass Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutPendingMassCancelMessage ==
    \A at \in DOMAIN LaidPendingMassCancelMessage :
        LET laid == LaidPendingMassCancelMessage[at]
            read == DecodePendingMassCancelMessage(laid.sent)
        IN  /\ EncodePendingMassCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelRejectMessage ==
    << [ value |-> [ clordid                    |-> Placed(1, 20),
                     massCancelRejectReason     |-> Placed(21, 2),
                     efidOptional               |-> Placed(23, 4),
                     underlyingOrSeriesOptional |-> Placed(27, 1),
                     underlierOptional          |-> Placed(28, 6),
                     optionsSecurityIdOptional  |-> Placed(34, 8),
                     cancelGroupId              |-> Placed(42, 2),
                     massCancelInst             |-> Placed(44, 1),
                     sendingTime                |-> Placed(45, 8) ],
         sent  |-> Placed(1, 52) ] >>

(* Mass Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelRejectMessage ==
    \A at \in DOMAIN LaidMassCancelRejectMessage :
        LET laid == LaidMassCancelRejectMessage[at]
            read == DecodeMassCancelRejectMessage(laid.sent)
        IN  /\ EncodeMassCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Done Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelDoneMessage ==
    << [ value |-> [ clordid             |-> Placed(1, 20),
                     totalAffectedOrders |-> Placed(21, 4),
                     sendingTime         |-> Placed(25, 8),
                     transactTime        |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Mass Cancel Done Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelDoneMessage ==
    \A at \in DOMAIN LaidMassCancelDoneMessage :
        LET laid == LaidMassCancelDoneMessage[at]
            read == DecodeMassCancelDoneMessage(laid.sent)
        IN  /\ EncodeMassCancelDoneMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelRejectMessage ==
    << [ value |-> [ clordid                   |-> Placed(1, 20),
                     listSeqNo                 |-> Placed(21, 1),
                     cxlRejResponseTo          |-> Placed(22, 1),
                     cxlRejReason              |-> Placed(23, 2),
                     optionsSecurityIdOptional |-> Placed(25, 8),
                     sideOptional              |-> Placed(33, 1),
                     sendingTime               |-> Placed(34, 8) ],
         sent  |-> Placed(1, 41) ] >>

(* Order Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelRejectMessage ==
    \A at \in DOMAIN LaidOrderCancelRejectMessage :
        LET laid == LaidOrderCancelRejectMessage[at]
            read == DecodeOrderCancelRejectMessage(laid.sent)
        IN  /\ EncodeOrderCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nested Parties Group laid out: what each field holds, and the bytes the model sends it as *)
LaidNestedPartiesGroup ==
    << [ value |-> [ nestedPartyId       |-> Placed(1, 16),
                     nestedPartyIdSource |-> Placed(17, 1),
                     nestedPartyRole     |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Nested Parties Group writes every byte where the model places it, and reads it from there *)
LayoutNestedPartiesGroup ==
    \A at \in DOMAIN LaidNestedPartiesGroup :
        LET laid == LaidNestedPartiesGroup[at]
            read == DecodeNestedPartiesGroup(laid.sent)
        IN  /\ EncodeNestedPartiesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nested Parties Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNestedPartiesGroups ==
    << [ value |-> [ blockLengthShort   |-> Placed(1, 1),
                     nestedPartiesGroup |-> <<LaidNestedPartiesGroup[1].value, LaidNestedPartiesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidNestedPartiesGroup[1].sent \o LaidNestedPartiesGroup[1].sent ] >>

(* Nested Parties Groups writes every byte where the model places it, and reads it from there *)
LayoutNestedPartiesGroups ==
    \A at \in DOMAIN LaidNestedPartiesGroups :
        LET laid == LaidNestedPartiesGroups[at]
            read == DecodeNestedPartiesGroups(laid.sent)
        IN  /\ EncodeNestedPartiesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reported Allocations Group laid out: what each field holds, and the bytes the model sends it as *)
LaidReportedAllocationsGroup ==
    << [ value |-> [ allocQty                |-> Placed(1, 4),
                     allocPositionEffect     |-> Placed(5, 1),
                     tradingCapacityOptional |-> Placed(6, 1),
                     allocId                 |-> Placed(7, 20),
                     nestedPartiesGroups     |-> LaidNestedPartiesGroups[1].value ],
         sent  |-> Placed(1, 26) \o LaidNestedPartiesGroups[1].sent ] >>

(* Reported Allocations Group writes every byte where the model places it, and reads it from there *)
LayoutReportedAllocationsGroup ==
    \A at \in DOMAIN LaidReportedAllocationsGroup :
        LET laid == LaidReportedAllocationsGroup[at]
            read == DecodeReportedAllocationsGroup(laid.sent)
        IN  /\ EncodeReportedAllocationsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reported Allocations Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidReportedAllocationsGroups ==
    << [ value |-> [ blockLengthShort         |-> Placed(1, 1),
                     reportedAllocationsGroup |-> <<LaidReportedAllocationsGroup[1].value, LaidReportedAllocationsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidReportedAllocationsGroup[1].sent \o LaidReportedAllocationsGroup[1].sent ] >>

(* Reported Allocations Groups writes every byte where the model places it, and reads it from there *)
LayoutReportedAllocationsGroups ==
    \A at \in DOMAIN LaidReportedAllocationsGroups :
        LET laid == LaidReportedAllocationsGroups[at]
            read == DecodeReportedAllocationsGroups(laid.sent)
        IN  /\ EncodeReportedAllocationsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Allocation Instruction Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAllocationInstructionAckMessage ==
    << [ value |-> [ sendingTime               |-> Placed(1, 8),
                     allocId                   |-> Placed(9, 20),
                     allocType                 |-> Placed(29, 1),
                     allocTransType            |-> Placed(30, 1),
                     secondaryAllocId          |-> Placed(31, 20),
                     refAllocIdOptional        |-> Placed(51, 20),
                     allocStatus               |-> Placed(71, 1),
                     allocRejCode              |-> Placed(72, 2),
                     reportedAllocationsGroups |-> LaidReportedAllocationsGroups[1].value ],
         sent  |-> Placed(1, 73) \o LaidReportedAllocationsGroups[1].sent ] >>

(* Allocation Instruction Ack Message writes every byte where the model places it, and reads it from there *)
LayoutAllocationInstructionAckMessage ==
    \A at \in DOMAIN LaidAllocationInstructionAckMessage :
        LET laid == LaidAllocationInstructionAckMessage[at]
            read == DecodeAllocationInstructionAckMessage(laid.sent)
        IN  /\ EncodeAllocationInstructionAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Allocations Group laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionAllocationsGroup ==
    << [ value |-> [ tradeId |-> Placed(1, 8),
                     lastQty |-> Placed(9, 4),
                     lastPx  |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Execution Allocations Group writes every byte where the model places it, and reads it from there *)
LayoutExecutionAllocationsGroup ==
    \A at \in DOMAIN LaidExecutionAllocationsGroup :
        LET laid == LaidExecutionAllocationsGroup[at]
            read == DecodeExecutionAllocationsGroup(laid.sent)
        IN  /\ EncodeExecutionAllocationsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Allocations Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionAllocationsGroups ==
    << [ value |-> [ blockLengthShort          |-> Placed(1, 1),
                     executionAllocationsGroup |-> <<LaidExecutionAllocationsGroup[1].value, LaidExecutionAllocationsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidExecutionAllocationsGroup[1].sent \o LaidExecutionAllocationsGroup[1].sent ] >>

(* Execution Allocations Groups writes every byte where the model places it, and reads it from there *)
LayoutExecutionAllocationsGroups ==
    \A at \in DOMAIN LaidExecutionAllocationsGroups :
        LET laid == LaidExecutionAllocationsGroups[at]
            read == DecodeExecutionAllocationsGroups(laid.sent)
        IN  /\ EncodeExecutionAllocationsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nested Parties Group laid out: what each field holds, and the bytes the model sends it as *)
LaidNestedPartiesGroup2 ==
    << [ value |-> [ nestedPartyId       |-> Placed(1, 16),
                     nestedPartyIdSource |-> Placed(17, 1),
                     nestedPartyRole     |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Nested Parties Group writes every byte where the model places it, and reads it from there *)
LayoutNestedPartiesGroup2 ==
    \A at \in DOMAIN LaidNestedPartiesGroup2 :
        LET laid == LaidNestedPartiesGroup2[at]
            read == DecodeNestedPartiesGroup2(laid.sent)
        IN  /\ EncodeNestedPartiesGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nested Parties Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNestedPartiesGroups2 ==
    << [ value |-> [ blockLengthShort   |-> Placed(1, 1),
                     nestedPartiesGroup |-> <<LaidNestedPartiesGroup2[1].value, LaidNestedPartiesGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidNestedPartiesGroup2[1].sent \o LaidNestedPartiesGroup2[1].sent ] >>

(* Nested Parties Groups writes every byte where the model places it, and reads it from there *)
LayoutNestedPartiesGroups2 ==
    \A at \in DOMAIN LaidNestedPartiesGroups2 :
        LET laid == LaidNestedPartiesGroups2[at]
            read == DecodeNestedPartiesGroups2(laid.sent)
        IN  /\ EncodeNestedPartiesGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reported Allocations Group laid out: what each field holds, and the bytes the model sends it as *)
LaidReportedAllocationsGroup2 ==
    << [ value |-> [ allocQty                |-> Placed(1, 4),
                     allocPositionEffect     |-> Placed(5, 1),
                     tradingCapacityOptional |-> Placed(6, 1),
                     allocId                 |-> Placed(7, 20),
                     nestedPartiesGroups     |-> LaidNestedPartiesGroups2[1].value ],
         sent  |-> Placed(1, 26) \o LaidNestedPartiesGroups2[1].sent ] >>

(* Reported Allocations Group writes every byte where the model places it, and reads it from there *)
LayoutReportedAllocationsGroup2 ==
    \A at \in DOMAIN LaidReportedAllocationsGroup2 :
        LET laid == LaidReportedAllocationsGroup2[at]
            read == DecodeReportedAllocationsGroup2(laid.sent)
        IN  /\ EncodeReportedAllocationsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reported Allocations Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidReportedAllocationsGroups2 ==
    << [ value |-> [ blockLengthShort         |-> Placed(1, 1),
                     reportedAllocationsGroup |-> <<LaidReportedAllocationsGroup2[1].value, LaidReportedAllocationsGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidReportedAllocationsGroup2[1].sent \o LaidReportedAllocationsGroup2[1].sent ] >>

(* Reported Allocations Groups writes every byte where the model places it, and reads it from there *)
LayoutReportedAllocationsGroups2 ==
    \A at \in DOMAIN LaidReportedAllocationsGroups2 :
        LET laid == LaidReportedAllocationsGroups2[at]
            read == DecodeReportedAllocationsGroups2(laid.sent)
        IN  /\ EncodeReportedAllocationsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Allocation Instruction Alert Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAllocationInstructionAlertMessage ==
    << [ value |-> [ sendingTime                |-> Placed(1, 8),
                     allocId                    |-> Placed(9, 20),
                     allocType                  |-> Placed(29, 1),
                     allocTransType             |-> Placed(30, 1),
                     refAllocIdOptional         |-> Placed(31, 20),
                     allocCancReplaceReason     |-> Placed(51, 2),
                     side                       |-> Placed(53, 1),
                     securityId                 |-> Placed(54, 8),
                     tradeDate                  |-> Placed(62, 8),
                     executionAllocationsGroups |-> LaidExecutionAllocationsGroups[1].value,
                     reportedAllocationsGroups  |-> LaidReportedAllocationsGroups2[1].value ],
         sent  |-> Placed(1, 69) \o LaidExecutionAllocationsGroups[1].sent \o LaidReportedAllocationsGroups2[1].sent ] >>

(* Allocation Instruction Alert Message writes every byte where the model places it, and reads it from there *)
LayoutAllocationInstructionAlertMessage ==
    \A at \in DOMAIN LaidAllocationInstructionAlertMessage :
        LET laid == LaidAllocationInstructionAlertMessage[at]
            read == DecodeAllocationInstructionAlertMessage(laid.sent)
        IN  /\ EncodeAllocationInstructionAlertMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUserNotificationMessage ==
    << [ value |-> [ sendingTime |-> Placed(1, 8),
                     userStatus  |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* User Notification Message writes every byte where the model places it, and reads it from there *)
LayoutUserNotificationMessage ==
    \A at \in DOMAIN LaidUserNotificationMessage :
        LET laid == LaidUserNotificationMessage[at]
            read == DecodeUserNotificationMessage(laid.sent)
        IN  /\ EncodeUserNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Clear Lockout Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelClearLockoutRejectMessage ==
    << [ value |-> [ clordid     |-> Placed(1, 20),
                     underlier   |-> Placed(21, 6),
                     lockoutId   |-> Placed(27, 8),
                     rejReason   |-> Placed(35, 2),
                     sendingTime |-> Placed(37, 8) ],
         sent  |-> Placed(1, 44) ] >>

(* Mass Cancel Clear Lockout Reject Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelClearLockoutRejectMessage ==
    \A at \in DOMAIN LaidMassCancelClearLockoutRejectMessage :
        LET laid == LaidMassCancelClearLockoutRejectMessage[at]
            read == DecodeMassCancelClearLockoutRejectMessage(laid.sent)
        IN  /\ EncodeMassCancelClearLockoutRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Clear Lockout Done Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelClearLockoutDoneMessage ==
    << [ value |-> [ clordid      |-> Placed(1, 20),
                     underlier    |-> Placed(21, 6),
                     lockoutId    |-> Placed(27, 8),
                     sendingTime  |-> Placed(35, 8),
                     transactTime |-> Placed(43, 8) ],
         sent  |-> Placed(1, 50) ] >>

(* Mass Cancel Clear Lockout Done Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelClearLockoutDoneMessage ==
    \A at \in DOMAIN LaidMassCancelClearLockoutDoneMessage :
        LET laid == LaidMassCancelClearLockoutDoneMessage[at]
            read == DecodeMassCancelClearLockoutDoneMessage(laid.sent)
        IN  /\ EncodeMassCancelClearLockoutDoneMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Bulk Clear Lockout Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelBulkClearLockoutRejectMessage ==
    << [ value |-> [ clordid     |-> Placed(1, 20),
                     rejReason   |-> Placed(21, 2),
                     sendingTime |-> Placed(23, 8) ],
         sent  |-> Placed(1, 30) ] >>

(* Mass Cancel Bulk Clear Lockout Reject Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelBulkClearLockoutRejectMessage ==
    \A at \in DOMAIN LaidMassCancelBulkClearLockoutRejectMessage :
        LET laid == LaidMassCancelBulkClearLockoutRejectMessage[at]
            read == DecodeMassCancelBulkClearLockoutRejectMessage(laid.sent)
        IN  /\ EncodeMassCancelBulkClearLockoutRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Bulk Clear Lockout Accepted Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelBulkClearLockoutAcceptedMessage ==
    << [ value |-> [ clordid     |-> Placed(1, 20),
                     sendingTime |-> Placed(21, 8) ],
         sent  |-> Placed(1, 28) ] >>

(* Mass Cancel Bulk Clear Lockout Accepted Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelBulkClearLockoutAcceptedMessage ==
    \A at \in DOMAIN LaidMassCancelBulkClearLockoutAcceptedMessage :
        LET laid == LaidMassCancelBulkClearLockoutAcceptedMessage[at]
            read == DecodeMassCancelBulkClearLockoutAcceptedMessage(laid.sent)
        IN  /\ EncodeMassCancelBulkClearLockoutAcceptedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Sbe Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerSbeMessage ==
    LET first ==
            [ blockLength   |-> Placed(1, 2),
              schemaId      |-> Placed(4, 1),
              version       |-> Placed(5, 2),
              numGroups     |-> Placed(7, 1),
              serverPayload |-> [tag |-> ExecutionReportNewMessageCode, body |-> LaidExecutionReportNewMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<11>> \o Placed(4, 4) \o LaidExecutionReportNewMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportBulkQuotePendingNewMessageCode, body |-> LaidExecutionReportBulkQuotePendingNewMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<12>> \o Placed(4, 4) \o LaidExecutionReportBulkQuotePendingNewMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportBulkQuoteComponentNewMessageCode, body |-> LaidExecutionReportBulkQuoteComponentNewMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<13>> \o Placed(4, 4) \o LaidExecutionReportBulkQuoteComponentNewMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportRejectedMessageCode, body |-> LaidExecutionReportRejectedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<14>> \o Placed(4, 4) \o LaidExecutionReportRejectedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeMessageCode, body |-> LaidExecutionReportTradeMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<15>> \o Placed(4, 4) \o LaidExecutionReportTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportPendingCancelMessageCode, body |-> LaidExecutionReportPendingCancelMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<16>> \o Placed(4, 4) \o LaidExecutionReportPendingCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportCanceledMessageCode, body |-> LaidExecutionReportCanceledMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<17>> \o Placed(4, 4) \o LaidExecutionReportCanceledMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportPendingReplaceMessageCode, body |-> LaidExecutionReportPendingReplaceMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<18>> \o Placed(4, 4) \o LaidExecutionReportPendingReplaceMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportReplacedMessageCode, body |-> LaidExecutionReportReplacedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<19>> \o Placed(4, 4) \o LaidExecutionReportReplacedMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeCorrectionMessageCode, body |-> LaidExecutionReportTradeCorrectionMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<20>> \o Placed(4, 4) \o LaidExecutionReportTradeCorrectionMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportTradeBreakMessageCode, body |-> LaidExecutionReportTradeBreakMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<21>> \o Placed(4, 4) \o LaidExecutionReportTradeBreakMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> ExecutionReportRestatementMessageCode, body |-> LaidExecutionReportRestatementMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<22>> \o Placed(4, 4) \o LaidExecutionReportRestatementMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> PendingMassCancelMessageCode, body |-> LaidPendingMassCancelMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<23>> \o Placed(4, 4) \o LaidPendingMassCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassCancelRejectMessageCode, body |-> LaidMassCancelRejectMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<24>> \o Placed(4, 4) \o LaidMassCancelRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassCancelDoneMessageCode, body |-> LaidMassCancelDoneMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<25>> \o Placed(4, 4) \o LaidMassCancelDoneMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> OrderCancelRejectMessageCode, body |-> LaidOrderCancelRejectMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<26>> \o Placed(4, 4) \o LaidOrderCancelRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> AllocationInstructionAckMessageCode, body |-> LaidAllocationInstructionAckMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<27>> \o Placed(4, 4) \o LaidAllocationInstructionAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> AllocationInstructionAlertMessageCode, body |-> LaidAllocationInstructionAlertMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<28>> \o Placed(4, 4) \o LaidAllocationInstructionAlertMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> UserNotificationMessageCode, body |-> LaidUserNotificationMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<29>> \o Placed(4, 4) \o LaidUserNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassCancelClearLockoutRejectMessageCode, body |-> LaidMassCancelClearLockoutRejectMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<30>> \o Placed(4, 4) \o LaidMassCancelClearLockoutRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassCancelClearLockoutDoneMessageCode, body |-> LaidMassCancelClearLockoutDoneMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<31>> \o Placed(4, 4) \o LaidMassCancelClearLockoutDoneMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassCancelBulkClearLockoutRejectMessageCode, body |-> LaidMassCancelBulkClearLockoutRejectMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<35>> \o Placed(4, 4) \o LaidMassCancelBulkClearLockoutRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverPayload = [tag |-> MassCancelBulkClearLockoutAcceptedMessageCode, body |-> LaidMassCancelBulkClearLockoutAcceptedMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<36>> \o Placed(4, 4) \o LaidMassCancelBulkClearLockoutAcceptedMessage[1].sent ] >>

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

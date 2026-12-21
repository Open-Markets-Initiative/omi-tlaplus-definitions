-------------------- MODULE NdfMatching_MarketData_v1_6 --------------------
(***************************************************************************)
(* London Stock Exchange Market Data v1.6                                  *)
(*                                                                         *)
(* Generated from the binary model. A field is the bytes it occupies; an   *)
(* integer is read only where a rule depends on one - a length, a count, a *)
(* message type - which are the dependencies the parse rules run on.       *)
(*                                                                         *)
(* TLC checks that every record decodes back to what was encoded, that a   *)
(* dispatch selects the message its type names, and that a derived length  *)
(* or count is written from what it describes.                             *)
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
(* Credentials: 41 bytes                                                   *)
(***************************************************************************)

Credentials ==
    [ userName    : Sample(11),
      password    : Sample(15),
      newPassword : Sample(15) ]

EncodeCredentials(message) ==
    message.userName
        \o message.password
        \o message.newPassword

DecodeCredentials(bytes) ==
    LET userName == ReadBytes(bytes, 11) IN IF ~userName.ok THEN Fail ELSE
    LET password == ReadBytes(userName.rest, 15) IN IF ~password.ok THEN Fail ELSE
    LET newPassword == ReadBytes(password.rest, 15) IN IF ~newPassword.ok THEN Fail ELSE
    Ok([ userName    |-> userName.value,
         password    |-> password.value,
         newPassword |-> newPassword.value ], newPassword.rest)

ZeroCredentials ==
    [ userName    |-> [i \in 1 .. 11 |-> 0],
      password    |-> [i \in 1 .. 15 |-> 0],
      newPassword |-> [i \in 1 .. 15 |-> 0] ]

(* Credentials at zero, then each field in turn at the values it is checked at *)
CheckedCredentials ==
    { ZeroCredentials }
        \cup { [ZeroCredentials EXCEPT !.userName = one] : one \in Sample(11) }
        \cup { [ZeroCredentials EXCEPT !.password = one] : one \in Sample(15) }
        \cup { [ZeroCredentials EXCEPT !.newPassword = one] : one \in Sample(15) }

(***************************************************************************)
(* Negotiate Message: 71 bytes                                             *)
(***************************************************************************)

NegotiateMessage ==
    [ messageType : Sample(1),
      sessionId   : Sample(20),
      timestamp   : Sample(8),
      flow        : Sample(1),
      credentials : Credentials ]

EncodeNegotiateMessage(message) ==
    message.messageType
        \o message.sessionId
        \o message.timestamp
        \o message.flow
        \o EncodeCredentials(message.credentials)

DecodeNegotiateMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sessionId == ReadBytes(messageType.rest, 20) IN IF ~sessionId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(sessionId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET flow == ReadBytes(timestamp.rest, 1) IN IF ~flow.ok THEN Fail ELSE
    LET credentials == DecodeCredentials(flow.rest) IN IF ~credentials.ok THEN Fail ELSE
    Ok([ messageType |-> messageType.value,
         sessionId   |-> sessionId.value,
         timestamp   |-> timestamp.value,
         flow        |-> flow.value,
         credentials |-> credentials.value ], credentials.rest)

ZeroNegotiateMessage ==
    [ messageType |-> [i \in 1 .. 1 |-> 0],
      sessionId   |-> [i \in 1 .. 20 |-> 0],
      timestamp   |-> [i \in 1 .. 8 |-> 0],
      flow        |-> [i \in 1 .. 1 |-> 0],
      credentials |-> ZeroCredentials ]

(* Negotiate Message at zero, then each field in turn at the values it is checked at *)
CheckedNegotiateMessage ==
    { ZeroNegotiateMessage }
        \cup { [ZeroNegotiateMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroNegotiateMessage EXCEPT !.sessionId = one] : one \in Sample(20) }
        \cup { [ZeroNegotiateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroNegotiateMessage EXCEPT !.flow = one] : one \in Sample(1) }
        \cup { [ZeroNegotiateMessage EXCEPT !.credentials = one] : one \in CheckedCredentials }

(***************************************************************************)
(* Establish Message: 33 bytes                                             *)
(***************************************************************************)

EstablishMessage ==
    [ messageType       : Sample(1),
      sessionId         : Sample(20),
      timestamp         : Sample(8),
      keepAliveInterval : Sample(4) ]

EncodeEstablishMessage(message) ==
    message.messageType
        \o message.sessionId
        \o message.timestamp
        \o message.keepAliveInterval

DecodeEstablishMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sessionId == ReadBytes(messageType.rest, 20) IN IF ~sessionId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(sessionId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET keepAliveInterval == ReadBytes(timestamp.rest, 4) IN IF ~keepAliveInterval.ok THEN Fail ELSE
    Ok([ messageType       |-> messageType.value,
         sessionId         |-> sessionId.value,
         timestamp         |-> timestamp.value,
         keepAliveInterval |-> keepAliveInterval.value ], keepAliveInterval.rest)

ZeroEstablishMessage ==
    [ messageType       |-> [i \in 1 .. 1 |-> 0],
      sessionId         |-> [i \in 1 .. 20 |-> 0],
      timestamp         |-> [i \in 1 .. 8 |-> 0],
      keepAliveInterval |-> [i \in 1 .. 4 |-> 0] ]

(* Establish Message at zero, then each field in turn at the values it is checked at *)
CheckedEstablishMessage ==
    { ZeroEstablishMessage }
        \cup { [ZeroEstablishMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroEstablishMessage EXCEPT !.sessionId = one] : one \in Sample(20) }
        \cup { [ZeroEstablishMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroEstablishMessage EXCEPT !.keepAliveInterval = one] : one \in Sample(4) }

(***************************************************************************)
(* Reason                                                                  *)
(***************************************************************************)

Reason ==
    [ reasonData : SampleBytes ]

EncodeReason(message) ==
    EncodeUIntBE(Len(message.reasonData), 2)
        \o message.reasonData

DecodeReason(bytes) ==
    LET reasonLength == ReadUIntBE(bytes, 2) IN IF ~reasonLength.ok THEN Fail ELSE
    LET reasonData == ReadBytes(reasonLength.rest, reasonLength.value) IN IF ~reasonData.ok THEN Fail ELSE
    Ok([ reasonData |-> reasonData.value ], reasonData.rest)

ZeroReason ==
    [ reasonData |-> << >> ]

(* Reason at zero, then each field in turn at the values it is checked at *)
CheckedReason ==
    { ZeroReason }
        \cup { [ZeroReason EXCEPT !.reasonData = one] : one \in SampleBytes }

(***************************************************************************)
(* Session Reject Message                                                  *)
(***************************************************************************)

SessionRejectMessage ==
    [ messageType : Sample(1),
      sessionId   : Sample(20),
      timestamp   : Sample(8),
      rejectCode  : Sample(1),
      reason      : Reason ]

EncodeSessionRejectMessage(message) ==
    message.messageType
        \o message.sessionId
        \o message.timestamp
        \o message.rejectCode
        \o EncodeReason(message.reason)

DecodeSessionRejectMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sessionId == ReadBytes(messageType.rest, 20) IN IF ~sessionId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(sessionId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(timestamp.rest, 1) IN IF ~rejectCode.ok THEN Fail ELSE
    LET reason == DecodeReason(rejectCode.rest) IN IF ~reason.ok THEN Fail ELSE
    Ok([ messageType |-> messageType.value,
         sessionId   |-> sessionId.value,
         timestamp   |-> timestamp.value,
         rejectCode  |-> rejectCode.value,
         reason      |-> reason.value ], reason.rest)

ZeroSessionRejectMessage ==
    [ messageType |-> [i \in 1 .. 1 |-> 0],
      sessionId   |-> [i \in 1 .. 20 |-> 0],
      timestamp   |-> [i \in 1 .. 8 |-> 0],
      rejectCode  |-> [i \in 1 .. 1 |-> 0],
      reason      |-> ZeroReason ]

(* Session Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedSessionRejectMessage ==
    { ZeroSessionRejectMessage }
        \cup { [ZeroSessionRejectMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.sessionId = one] : one \in Sample(20) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.rejectCode = one] : one \in Sample(1) }
        \cup { [ZeroSessionRejectMessage EXCEPT !.reason = one] : one \in CheckedReason }

(***************************************************************************)
(* Reason                                                                  *)
(***************************************************************************)

Reason2 ==
    [ reasonData : SampleBytes ]

EncodeReason2(message) ==
    EncodeUIntBE(Len(message.reasonData), 2)
        \o message.reasonData

DecodeReason2(bytes) ==
    LET reasonLength == ReadUIntBE(bytes, 2) IN IF ~reasonLength.ok THEN Fail ELSE
    LET reasonData == ReadBytes(reasonLength.rest, reasonLength.value) IN IF ~reasonData.ok THEN Fail ELSE
    Ok([ reasonData |-> reasonData.value ], reasonData.rest)

ZeroReason2 ==
    [ reasonData |-> << >> ]

(* Reason at zero, then each field in turn at the values it is checked at *)
CheckedReason2 ==
    { ZeroReason2 }
        \cup { [ZeroReason2 EXCEPT !.reasonData = one] : one \in SampleBytes }

(***************************************************************************)
(* Terminate Message                                                       *)
(***************************************************************************)

TerminateMessage ==
    [ messageType     : Sample(1),
      sessionId       : Sample(20),
      terminationCode : Sample(1),
      reason          : Reason2 ]

EncodeTerminateMessage(message) ==
    message.messageType
        \o message.sessionId
        \o message.terminationCode
        \o EncodeReason2(message.reason)

DecodeTerminateMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sessionId == ReadBytes(messageType.rest, 20) IN IF ~sessionId.ok THEN Fail ELSE
    LET terminationCode == ReadBytes(sessionId.rest, 1) IN IF ~terminationCode.ok THEN Fail ELSE
    LET reason == DecodeReason2(terminationCode.rest) IN IF ~reason.ok THEN Fail ELSE
    Ok([ messageType     |-> messageType.value,
         sessionId       |-> sessionId.value,
         terminationCode |-> terminationCode.value,
         reason          |-> reason.value ], reason.rest)

ZeroTerminateMessage ==
    [ messageType     |-> [i \in 1 .. 1 |-> 0],
      sessionId       |-> [i \in 1 .. 20 |-> 0],
      terminationCode |-> [i \in 1 .. 1 |-> 0],
      reason          |-> ZeroReason2 ]

(* Terminate Message at zero, then each field in turn at the values it is checked at *)
CheckedTerminateMessage ==
    { ZeroTerminateMessage }
        \cup { [ZeroTerminateMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroTerminateMessage EXCEPT !.sessionId = one] : one \in Sample(20) }
        \cup { [ZeroTerminateMessage EXCEPT !.terminationCode = one] : one \in Sample(1) }
        \cup { [ZeroTerminateMessage EXCEPT !.reason = one] : one \in CheckedReason2 }

(***************************************************************************)
(* Heartbeat Message: 1 bytes                                              *)
(***************************************************************************)

HeartbeatMessage ==
    [ messageType : Sample(1) ]

EncodeHeartbeatMessage(message) ==
    message.messageType

DecodeHeartbeatMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    Ok([ messageType |-> messageType.value ], messageType.rest)

ZeroHeartbeatMessage ==
    [ messageType |-> [i \in 1 .. 1 |-> 0] ]

(* Heartbeat Message at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatMessage ==
    { ZeroHeartbeatMessage }
        \cup { [ZeroHeartbeatMessage EXCEPT !.messageType = one] : one \in Sample(1) }

(***************************************************************************)
(* Classification: 2 bytes                                                 *)
(***************************************************************************)

Classification ==
    [ mdPartitionId : Sample(1),
      mdInstanceId  : Sample(1) ]

EncodeClassification(message) ==
    message.mdPartitionId
        \o message.mdInstanceId

DecodeClassification(bytes) ==
    LET mdPartitionId == ReadBytes(bytes, 1) IN IF ~mdPartitionId.ok THEN Fail ELSE
    LET mdInstanceId == ReadBytes(mdPartitionId.rest, 1) IN IF ~mdInstanceId.ok THEN Fail ELSE
    Ok([ mdPartitionId |-> mdPartitionId.value,
         mdInstanceId  |-> mdInstanceId.value ], mdInstanceId.rest)

ZeroClassification ==
    [ mdPartitionId |-> [i \in 1 .. 1 |-> 0],
      mdInstanceId  |-> [i \in 1 .. 1 |-> 0] ]

(* Classification at zero, then each field in turn at the values it is checked at *)
CheckedClassification ==
    { ZeroClassification }
        \cup { [ZeroClassification EXCEPT !.mdPartitionId = one] : one \in Sample(1) }
        \cup { [ZeroClassification EXCEPT !.mdInstanceId = one] : one \in Sample(1) }

(***************************************************************************)
(* Topic Message: 24 bytes                                                 *)
(***************************************************************************)

TopicMessage ==
    [ messageType    : Sample(1),
      sessionId      : Sample(20),
      flow           : Sample(1),
      classification : Classification ]

EncodeTopicMessage(message) ==
    message.messageType
        \o message.sessionId
        \o message.flow
        \o EncodeClassification(message.classification)

DecodeTopicMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sessionId == ReadBytes(messageType.rest, 20) IN IF ~sessionId.ok THEN Fail ELSE
    LET flow == ReadBytes(sessionId.rest, 1) IN IF ~flow.ok THEN Fail ELSE
    LET classification == DecodeClassification(flow.rest) IN IF ~classification.ok THEN Fail ELSE
    Ok([ messageType    |-> messageType.value,
         sessionId      |-> sessionId.value,
         flow           |-> flow.value,
         classification |-> classification.value ], classification.rest)

ZeroTopicMessage ==
    [ messageType    |-> [i \in 1 .. 1 |-> 0],
      sessionId      |-> [i \in 1 .. 20 |-> 0],
      flow           |-> [i \in 1 .. 1 |-> 0],
      classification |-> ZeroClassification ]

(* Topic Message at zero, then each field in turn at the values it is checked at *)
CheckedTopicMessage ==
    { ZeroTopicMessage }
        \cup { [ZeroTopicMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroTopicMessage EXCEPT !.sessionId = one] : one \in Sample(20) }
        \cup { [ZeroTopicMessage EXCEPT !.flow = one] : one \in Sample(1) }
        \cup { [ZeroTopicMessage EXCEPT !.classification = one] : one \in CheckedClassification }

(***************************************************************************)
(* Context Message: 29 bytes                                               *)
(***************************************************************************)

ContextMessage ==
    [ messageType : Sample(1),
      sessionId   : Sample(20),
      nextSeqNo   : Sample(8) ]

EncodeContextMessage(message) ==
    message.messageType
        \o message.sessionId
        \o message.nextSeqNo

DecodeContextMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sessionId == ReadBytes(messageType.rest, 20) IN IF ~sessionId.ok THEN Fail ELSE
    LET nextSeqNo == ReadBytes(sessionId.rest, 8) IN IF ~nextSeqNo.ok THEN Fail ELSE
    Ok([ messageType |-> messageType.value,
         sessionId   |-> sessionId.value,
         nextSeqNo   |-> nextSeqNo.value ], nextSeqNo.rest)

ZeroContextMessage ==
    [ messageType |-> [i \in 1 .. 1 |-> 0],
      sessionId   |-> [i \in 1 .. 20 |-> 0],
      nextSeqNo   |-> [i \in 1 .. 8 |-> 0] ]

(* Context Message at zero, then each field in turn at the values it is checked at *)
CheckedContextMessage ==
    { ZeroContextMessage }
        \cup { [ZeroContextMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroContextMessage EXCEPT !.sessionId = one] : one \in Sample(20) }
        \cup { [ZeroContextMessage EXCEPT !.nextSeqNo = one] : one \in Sample(8) }

(***************************************************************************)
(* Finished Sending Message: 29 bytes                                      *)
(***************************************************************************)

FinishedSendingMessage ==
    [ messageType : Sample(1),
      sessionId   : Sample(20),
      lastSeqNo   : Sample(8) ]

EncodeFinishedSendingMessage(message) ==
    message.messageType
        \o message.sessionId
        \o message.lastSeqNo

DecodeFinishedSendingMessage(bytes) ==
    LET messageType == ReadBytes(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sessionId == ReadBytes(messageType.rest, 20) IN IF ~sessionId.ok THEN Fail ELSE
    LET lastSeqNo == ReadBytes(sessionId.rest, 8) IN IF ~lastSeqNo.ok THEN Fail ELSE
    Ok([ messageType |-> messageType.value,
         sessionId   |-> sessionId.value,
         lastSeqNo   |-> lastSeqNo.value ], lastSeqNo.rest)

ZeroFinishedSendingMessage ==
    [ messageType |-> [i \in 1 .. 1 |-> 0],
      sessionId   |-> [i \in 1 .. 20 |-> 0],
      lastSeqNo   |-> [i \in 1 .. 8 |-> 0] ]

(* Finished Sending Message at zero, then each field in turn at the values it is checked at *)
CheckedFinishedSendingMessage ==
    { ZeroFinishedSendingMessage }
        \cup { [ZeroFinishedSendingMessage EXCEPT !.messageType = one] : one \in Sample(1) }
        \cup { [ZeroFinishedSendingMessage EXCEPT !.sessionId = one] : one \in Sample(20) }
        \cup { [ZeroFinishedSendingMessage EXCEPT !.lastSeqNo = one] : one \in Sample(8) }

(***************************************************************************)
(* Security Definition Request Message: 10 bytes                           *)
(***************************************************************************)

SecurityDefinitionRequestMessage ==
    [ securityReqId                                            : Sample(8),
      subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef : Sample(1),
      securityRequestType                                      : Sample(1) ]

EncodeSecurityDefinitionRequestMessage(message) ==
    message.securityReqId
        \o message.subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef
        \o message.securityRequestType

DecodeSecurityDefinitionRequestMessage(bytes) ==
    LET securityReqId == ReadBytes(bytes, 8) IN IF ~securityReqId.ok THEN Fail ELSE
    LET subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef == ReadBytes(securityReqId.rest, 1) IN IF ~subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef.ok THEN Fail ELSE
    LET securityRequestType == ReadBytes(subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef.rest, 1) IN IF ~securityRequestType.ok THEN Fail ELSE
    Ok([ securityReqId                                            |-> securityReqId.value,
         subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef |-> subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef.value,
         securityRequestType                                      |-> securityRequestType.value ], securityRequestType.rest)

ZeroSecurityDefinitionRequestMessage ==
    [ securityReqId                                            |-> [i \in 1 .. 8 |-> 0],
      subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef |-> [i \in 1 .. 1 |-> 0],
      securityRequestType                                      |-> [i \in 1 .. 1 |-> 0] ]

(* Security Definition Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionRequestMessage ==
    { ZeroSecurityDefinitionRequestMessage }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.securityReqId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.subscriptionRequestTypeSubscriptionRequestTypeEnumSecDef = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.securityRequestType = one] : one \in Sample(1) }

(***************************************************************************)
(* Md Entry Type Group: 1 bytes                                            *)
(***************************************************************************)

MdEntryTypeGroup ==
    [ mdEntryTypeOptional : Sample(1) ]

EncodeMdEntryTypeGroup(message) ==
    message.mdEntryTypeOptional

DecodeMdEntryTypeGroup(bytes) ==
    LET mdEntryTypeOptional == ReadBytes(bytes, 1) IN IF ~mdEntryTypeOptional.ok THEN Fail ELSE
    Ok([ mdEntryTypeOptional |-> mdEntryTypeOptional.value ], mdEntryTypeOptional.rest)

ZeroMdEntryTypeGroup ==
    [ mdEntryTypeOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Type Group at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryTypeGroup ==
    { ZeroMdEntryTypeGroup }
        \cup { [ZeroMdEntryTypeGroup EXCEPT !.mdEntryTypeOptional = one] : one \in Sample(1) }

(* A run of Md Entry Type Group, written one after another *)
RECURSIVE EncodeMdEntryTypeGroupList(_)
EncodeMdEntryTypeGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMdEntryTypeGroup(Head(messages)) \o EncodeMdEntryTypeGroupList(Tail(messages))

(* As many Md Entry Type Group as the field that counts them says *)
RECURSIVE ReadMdEntryTypeGroupList(_, _)
ReadMdEntryTypeGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMdEntryTypeGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMdEntryTypeGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Md Entry Type Group of each kind, for the lists that carry them *)
OneMdEntryTypeGroup == { ZeroMdEntryTypeGroup }

(***************************************************************************)
(* Md Entry Type Groups                                                    *)
(***************************************************************************)

MdEntryTypeGroups ==
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      mdEntryTypeGroup : SampleLists(OneMdEntryTypeGroup) ]

EncodeMdEntryTypeGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.mdEntryTypeGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeMdEntryTypeGroupList(message.mdEntryTypeGroup)

DecodeMdEntryTypeGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET mdEntryTypeGroup == ReadMdEntryTypeGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~mdEntryTypeGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         mdEntryTypeGroup |-> mdEntryTypeGroup.value ], mdEntryTypeGroup.rest)

ZeroMdEntryTypeGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      mdEntryTypeGroup |-> << >> ]

(* Md Entry Type Groups at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryTypeGroups ==
    { ZeroMdEntryTypeGroups }
        \cup { [ZeroMdEntryTypeGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMdEntryTypeGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroMdEntryTypeGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroMdEntryTypeGroups EXCEPT !.mdEntryTypeGroup = one] : one \in SampleLists(OneMdEntryTypeGroup) }

(***************************************************************************)
(* Related Sym Group: 11 bytes                                             *)
(***************************************************************************)

RelatedSymGroup ==
    [ securityIdOptional    : Sample(10),
      screenedMdRequestType : Sample(1) ]

EncodeRelatedSymGroup(message) ==
    message.securityIdOptional
        \o message.screenedMdRequestType

DecodeRelatedSymGroup(bytes) ==
    LET securityIdOptional == ReadBytes(bytes, 10) IN IF ~securityIdOptional.ok THEN Fail ELSE
    LET screenedMdRequestType == ReadBytes(securityIdOptional.rest, 1) IN IF ~screenedMdRequestType.ok THEN Fail ELSE
    Ok([ securityIdOptional    |-> securityIdOptional.value,
         screenedMdRequestType |-> screenedMdRequestType.value ], screenedMdRequestType.rest)

ZeroRelatedSymGroup ==
    [ securityIdOptional    |-> [i \in 1 .. 10 |-> 0],
      screenedMdRequestType |-> [i \in 1 .. 1 |-> 0] ]

(* Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymGroup ==
    { ZeroRelatedSymGroup }
        \cup { [ZeroRelatedSymGroup EXCEPT !.securityIdOptional = one] : one \in Sample(10) }
        \cup { [ZeroRelatedSymGroup EXCEPT !.screenedMdRequestType = one] : one \in Sample(1) }

(* A run of Related Sym Group, written one after another *)
RECURSIVE EncodeRelatedSymGroupList(_)
EncodeRelatedSymGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRelatedSymGroup(Head(messages)) \o EncodeRelatedSymGroupList(Tail(messages))

(* As many Related Sym Group as the field that counts them says *)
RECURSIVE ReadRelatedSymGroupList(_, _)
ReadRelatedSymGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRelatedSymGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRelatedSymGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Related Sym Group of each kind, for the lists that carry them *)
OneRelatedSymGroup == { ZeroRelatedSymGroup }

(***************************************************************************)
(* Related Sym Groups                                                      *)
(***************************************************************************)

RelatedSymGroups ==
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      relatedSymGroup  : SampleLists(OneRelatedSymGroup) ]

EncodeRelatedSymGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.relatedSymGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeRelatedSymGroupList(message.relatedSymGroup)

DecodeRelatedSymGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET relatedSymGroup == ReadRelatedSymGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~relatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         relatedSymGroup  |-> relatedSymGroup.value ], relatedSymGroup.rest)

ZeroRelatedSymGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      relatedSymGroup  |-> << >> ]

(* Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymGroups ==
    { ZeroRelatedSymGroups }
        \cup { [ZeroRelatedSymGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRelatedSymGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroRelatedSymGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroRelatedSymGroups EXCEPT !.relatedSymGroup = one] : one \in SampleLists(OneRelatedSymGroup) }

(***************************************************************************)
(* Market Data Request Message                                             *)
(***************************************************************************)

MarketDataRequestMessage ==
    [ mdReqId                                            : Sample(8),
      subscriptionRequestTypeSubscriptionRequestTypeEnum : Sample(1),
      mdEntryTypeGroups                                  : MdEntryTypeGroups,
      relatedSymGroups                                   : RelatedSymGroups ]

EncodeMarketDataRequestMessage(message) ==
    message.mdReqId
        \o message.subscriptionRequestTypeSubscriptionRequestTypeEnum
        \o EncodeMdEntryTypeGroups(message.mdEntryTypeGroups)
        \o EncodeRelatedSymGroups(message.relatedSymGroups)

DecodeMarketDataRequestMessage(bytes) ==
    LET mdReqId == ReadBytes(bytes, 8) IN IF ~mdReqId.ok THEN Fail ELSE
    LET subscriptionRequestTypeSubscriptionRequestTypeEnum == ReadBytes(mdReqId.rest, 1) IN IF ~subscriptionRequestTypeSubscriptionRequestTypeEnum.ok THEN Fail ELSE
    LET mdEntryTypeGroups == DecodeMdEntryTypeGroups(subscriptionRequestTypeSubscriptionRequestTypeEnum.rest) IN IF ~mdEntryTypeGroups.ok THEN Fail ELSE
    LET relatedSymGroups == DecodeRelatedSymGroups(mdEntryTypeGroups.rest) IN IF ~relatedSymGroups.ok THEN Fail ELSE
    Ok([ mdReqId                                            |-> mdReqId.value,
         subscriptionRequestTypeSubscriptionRequestTypeEnum |-> subscriptionRequestTypeSubscriptionRequestTypeEnum.value,
         mdEntryTypeGroups                                  |-> mdEntryTypeGroups.value,
         relatedSymGroups                                   |-> relatedSymGroups.value ], relatedSymGroups.rest)

ZeroMarketDataRequestMessage ==
    [ mdReqId                                            |-> [i \in 1 .. 8 |-> 0],
      subscriptionRequestTypeSubscriptionRequestTypeEnum |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypeGroups                                  |-> ZeroMdEntryTypeGroups,
      relatedSymGroups                                   |-> ZeroRelatedSymGroups ]

(* Market Data Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestMessage ==
    { ZeroMarketDataRequestMessage }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.mdReqId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.subscriptionRequestTypeSubscriptionRequestTypeEnum = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.mdEntryTypeGroups = one] : one \in CheckedMdEntryTypeGroups }
        \cup { [ZeroMarketDataRequestMessage EXCEPT !.relatedSymGroups = one] : one \in CheckedRelatedSymGroups }

(***************************************************************************)
(* Md Req Rej Reason                                                       *)
(***************************************************************************)

MdReqRejReason ==
    [ mdReqRejReasonData : SampleBytes ]

EncodeMdReqRejReason(message) ==
    EncodeUIntBE(Len(message.mdReqRejReasonData), 2)
        \o message.mdReqRejReasonData

DecodeMdReqRejReason(bytes) ==
    LET mdReqRejReasonLength == ReadUIntBE(bytes, 2) IN IF ~mdReqRejReasonLength.ok THEN Fail ELSE
    LET mdReqRejReasonData == ReadBytes(mdReqRejReasonLength.rest, mdReqRejReasonLength.value) IN IF ~mdReqRejReasonData.ok THEN Fail ELSE
    Ok([ mdReqRejReasonData |-> mdReqRejReasonData.value ], mdReqRejReasonData.rest)

ZeroMdReqRejReason ==
    [ mdReqRejReasonData |-> << >> ]

(* Md Req Rej Reason at zero, then each field in turn at the values it is checked at *)
CheckedMdReqRejReason ==
    { ZeroMdReqRejReason }
        \cup { [ZeroMdReqRejReason EXCEPT !.mdReqRejReasonData = one] : one \in SampleBytes }

(***************************************************************************)
(* Market Data Request Rejection Message                                   *)
(***************************************************************************)

MarketDataRequestRejectionMessage ==
    [ mdReqId        : Sample(8),
      mdReqRejReason : MdReqRejReason ]

EncodeMarketDataRequestRejectionMessage(message) ==
    message.mdReqId
        \o EncodeMdReqRejReason(message.mdReqRejReason)

DecodeMarketDataRequestRejectionMessage(bytes) ==
    LET mdReqId == ReadBytes(bytes, 8) IN IF ~mdReqId.ok THEN Fail ELSE
    LET mdReqRejReason == DecodeMdReqRejReason(mdReqId.rest) IN IF ~mdReqRejReason.ok THEN Fail ELSE
    Ok([ mdReqId        |-> mdReqId.value,
         mdReqRejReason |-> mdReqRejReason.value ], mdReqRejReason.rest)

ZeroMarketDataRequestRejectionMessage ==
    [ mdReqId        |-> [i \in 1 .. 8 |-> 0],
      mdReqRejReason |-> ZeroMdReqRejReason ]

(* Market Data Request Rejection Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequestRejectionMessage ==
    { ZeroMarketDataRequestRejectionMessage }
        \cup { [ZeroMarketDataRequestRejectionMessage EXCEPT !.mdReqId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataRequestRejectionMessage EXCEPT !.mdReqRejReason = one] : one \in CheckedMdReqRejReason }

(***************************************************************************)
(* Rate Precision Group: 25 bytes                                          *)
(***************************************************************************)

RatePrecisionGroup ==
    [ minimumValue  : Sample(8),
      maximumValue  : Sample(8),
      ratePrecision : Sample(8),
      rightDps      : Sample(1) ]

EncodeRatePrecisionGroup(message) ==
    message.minimumValue
        \o message.maximumValue
        \o message.ratePrecision
        \o message.rightDps

DecodeRatePrecisionGroup(bytes) ==
    LET minimumValue == ReadBytes(bytes, 8) IN IF ~minimumValue.ok THEN Fail ELSE
    LET maximumValue == ReadBytes(minimumValue.rest, 8) IN IF ~maximumValue.ok THEN Fail ELSE
    LET ratePrecision == ReadBytes(maximumValue.rest, 8) IN IF ~ratePrecision.ok THEN Fail ELSE
    LET rightDps == ReadBytes(ratePrecision.rest, 1) IN IF ~rightDps.ok THEN Fail ELSE
    Ok([ minimumValue  |-> minimumValue.value,
         maximumValue  |-> maximumValue.value,
         ratePrecision |-> ratePrecision.value,
         rightDps      |-> rightDps.value ], rightDps.rest)

ZeroRatePrecisionGroup ==
    [ minimumValue  |-> [i \in 1 .. 8 |-> 0],
      maximumValue  |-> [i \in 1 .. 8 |-> 0],
      ratePrecision |-> [i \in 1 .. 8 |-> 0],
      rightDps      |-> [i \in 1 .. 1 |-> 0] ]

(* Rate Precision Group at zero, then each field in turn at the values it is checked at *)
CheckedRatePrecisionGroup ==
    { ZeroRatePrecisionGroup }
        \cup { [ZeroRatePrecisionGroup EXCEPT !.minimumValue = one] : one \in Sample(8) }
        \cup { [ZeroRatePrecisionGroup EXCEPT !.maximumValue = one] : one \in Sample(8) }
        \cup { [ZeroRatePrecisionGroup EXCEPT !.ratePrecision = one] : one \in Sample(8) }
        \cup { [ZeroRatePrecisionGroup EXCEPT !.rightDps = one] : one \in Sample(1) }

(* A run of Rate Precision Group, written one after another *)
RECURSIVE EncodeRatePrecisionGroupList(_)
EncodeRatePrecisionGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRatePrecisionGroup(Head(messages)) \o EncodeRatePrecisionGroupList(Tail(messages))

(* As many Rate Precision Group as the field that counts them says *)
RECURSIVE ReadRatePrecisionGroupList(_, _)
ReadRatePrecisionGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRatePrecisionGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRatePrecisionGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Rate Precision Group of each kind, for the lists that carry them *)
OneRatePrecisionGroup == { ZeroRatePrecisionGroup }

(***************************************************************************)
(* Rate Precision Groups                                                   *)
(***************************************************************************)

RatePrecisionGroups ==
    [ blockLength        : Sample(2),
      numGroups          : Sample(2),
      numVarDataFields   : Sample(2),
      ratePrecisionGroup : SampleLists(OneRatePrecisionGroup) ]

EncodeRatePrecisionGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.ratePrecisionGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeRatePrecisionGroupList(message.ratePrecisionGroup)

DecodeRatePrecisionGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET ratePrecisionGroup == ReadRatePrecisionGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~ratePrecisionGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         numGroups          |-> numGroups.value,
         numVarDataFields   |-> numVarDataFields.value,
         ratePrecisionGroup |-> ratePrecisionGroup.value ], ratePrecisionGroup.rest)

ZeroRatePrecisionGroups ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      numGroups          |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields   |-> [i \in 1 .. 2 |-> 0],
      ratePrecisionGroup |-> << >> ]

(* Rate Precision Groups at zero, then each field in turn at the values it is checked at *)
CheckedRatePrecisionGroups ==
    { ZeroRatePrecisionGroups }
        \cup { [ZeroRatePrecisionGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRatePrecisionGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroRatePrecisionGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroRatePrecisionGroups EXCEPT !.ratePrecisionGroup = one] : one \in SampleLists(OneRatePrecisionGroup) }

(***************************************************************************)
(* Sec Alt Id Group: 13 bytes                                              *)
(***************************************************************************)

SecAltIdGroup ==
    [ securityAltId       : Sample(12),
      securityAltIdSource : Sample(1) ]

EncodeSecAltIdGroup(message) ==
    message.securityAltId
        \o message.securityAltIdSource

DecodeSecAltIdGroup(bytes) ==
    LET securityAltId == ReadBytes(bytes, 12) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId       |-> securityAltId.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroSecAltIdGroup ==
    [ securityAltId       |-> [i \in 1 .. 12 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Sec Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedSecAltIdGroup ==
    { ZeroSecAltIdGroup }
        \cup { [ZeroSecAltIdGroup EXCEPT !.securityAltId = one] : one \in Sample(12) }
        \cup { [ZeroSecAltIdGroup EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }

(* A run of Sec Alt Id Group, written one after another *)
RECURSIVE EncodeSecAltIdGroupList(_)
EncodeSecAltIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSecAltIdGroup(Head(messages)) \o EncodeSecAltIdGroupList(Tail(messages))

(* As many Sec Alt Id Group as the field that counts them says *)
RECURSIVE ReadSecAltIdGroupList(_, _)
ReadSecAltIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSecAltIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSecAltIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Sec Alt Id Group of each kind, for the lists that carry them *)
OneSecAltIdGroup == { ZeroSecAltIdGroup }

(***************************************************************************)
(* Sec Alt Id Groups                                                       *)
(***************************************************************************)

SecAltIdGroups ==
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      secAltIdGroup    : SampleLists(OneSecAltIdGroup) ]

EncodeSecAltIdGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.secAltIdGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeSecAltIdGroupList(message.secAltIdGroup)

DecodeSecAltIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET secAltIdGroup == ReadSecAltIdGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~secAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         secAltIdGroup    |-> secAltIdGroup.value ], secAltIdGroup.rest)

ZeroSecAltIdGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      secAltIdGroup    |-> << >> ]

(* Sec Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedSecAltIdGroups ==
    { ZeroSecAltIdGroups }
        \cup { [ZeroSecAltIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSecAltIdGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroSecAltIdGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroSecAltIdGroups EXCEPT !.secAltIdGroup = one] : one \in SampleLists(OneSecAltIdGroup) }

(***************************************************************************)
(* Legs Group: 20 bytes                                                    *)
(***************************************************************************)

LegsGroup ==
    [ legId               : Sample(1),
      legSettlType        : Sample(4),
      legSettlDate        : Sample(2),
      legSecurityId       : Sample(12),
      legSecurityIdSource : Sample(1) ]

EncodeLegsGroup(message) ==
    message.legId
        \o message.legSettlType
        \o message.legSettlDate
        \o message.legSecurityId
        \o message.legSecurityIdSource

DecodeLegsGroup(bytes) ==
    LET legId == ReadBytes(bytes, 1) IN IF ~legId.ok THEN Fail ELSE
    LET legSettlType == ReadBytes(legId.rest, 4) IN IF ~legSettlType.ok THEN Fail ELSE
    LET legSettlDate == ReadBytes(legSettlType.rest, 2) IN IF ~legSettlDate.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legSettlDate.rest, 12) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legSecurityIdSource == ReadBytes(legSecurityId.rest, 1) IN IF ~legSecurityIdSource.ok THEN Fail ELSE
    Ok([ legId               |-> legId.value,
         legSettlType        |-> legSettlType.value,
         legSettlDate        |-> legSettlDate.value,
         legSecurityId       |-> legSecurityId.value,
         legSecurityIdSource |-> legSecurityIdSource.value ], legSecurityIdSource.rest)

ZeroLegsGroup ==
    [ legId               |-> [i \in 1 .. 1 |-> 0],
      legSettlType        |-> [i \in 1 .. 4 |-> 0],
      legSettlDate        |-> [i \in 1 .. 2 |-> 0],
      legSecurityId       |-> [i \in 1 .. 12 |-> 0],
      legSecurityIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup ==
    { ZeroLegsGroup }
        \cup { [ZeroLegsGroup EXCEPT !.legId = one] : one \in Sample(1) }
        \cup { [ZeroLegsGroup EXCEPT !.legSettlType = one] : one \in Sample(4) }
        \cup { [ZeroLegsGroup EXCEPT !.legSettlDate = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(12) }
        \cup { [ZeroLegsGroup EXCEPT !.legSecurityIdSource = one] : one \in Sample(1) }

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
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      legsGroup        : SampleLists(OneLegsGroup) ]

EncodeLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.legsGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeLegsGroupList(message.legsGroup)

DecodeLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         legsGroup        |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      legsGroup        |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups ==
    { ZeroLegsGroups }
        \cup { [ZeroLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup) }

(***************************************************************************)
(* Iceberg Tip Delay Group: 18 bytes                                       *)
(***************************************************************************)

IcebergTipDelayGroup ==
    [ icebergTipDelayId : Sample(10),
      minReplenishDelay : Sample(4),
      maxReplenishDelay : Sample(4) ]

EncodeIcebergTipDelayGroup(message) ==
    message.icebergTipDelayId
        \o message.minReplenishDelay
        \o message.maxReplenishDelay

DecodeIcebergTipDelayGroup(bytes) ==
    LET icebergTipDelayId == ReadBytes(bytes, 10) IN IF ~icebergTipDelayId.ok THEN Fail ELSE
    LET minReplenishDelay == ReadBytes(icebergTipDelayId.rest, 4) IN IF ~minReplenishDelay.ok THEN Fail ELSE
    LET maxReplenishDelay == ReadBytes(minReplenishDelay.rest, 4) IN IF ~maxReplenishDelay.ok THEN Fail ELSE
    Ok([ icebergTipDelayId |-> icebergTipDelayId.value,
         minReplenishDelay |-> minReplenishDelay.value,
         maxReplenishDelay |-> maxReplenishDelay.value ], maxReplenishDelay.rest)

ZeroIcebergTipDelayGroup ==
    [ icebergTipDelayId |-> [i \in 1 .. 10 |-> 0],
      minReplenishDelay |-> [i \in 1 .. 4 |-> 0],
      maxReplenishDelay |-> [i \in 1 .. 4 |-> 0] ]

(* Iceberg Tip Delay Group at zero, then each field in turn at the values it is checked at *)
CheckedIcebergTipDelayGroup ==
    { ZeroIcebergTipDelayGroup }
        \cup { [ZeroIcebergTipDelayGroup EXCEPT !.icebergTipDelayId = one] : one \in Sample(10) }
        \cup { [ZeroIcebergTipDelayGroup EXCEPT !.minReplenishDelay = one] : one \in Sample(4) }
        \cup { [ZeroIcebergTipDelayGroup EXCEPT !.maxReplenishDelay = one] : one \in Sample(4) }

(* A run of Iceberg Tip Delay Group, written one after another *)
RECURSIVE EncodeIcebergTipDelayGroupList(_)
EncodeIcebergTipDelayGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIcebergTipDelayGroup(Head(messages)) \o EncodeIcebergTipDelayGroupList(Tail(messages))

(* As many Iceberg Tip Delay Group as the field that counts them says *)
RECURSIVE ReadIcebergTipDelayGroupList(_, _)
ReadIcebergTipDelayGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIcebergTipDelayGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIcebergTipDelayGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Iceberg Tip Delay Group of each kind, for the lists that carry them *)
OneIcebergTipDelayGroup == { ZeroIcebergTipDelayGroup }

(***************************************************************************)
(* Iceberg Tip Delay Groups                                                *)
(***************************************************************************)

IcebergTipDelayGroups ==
    [ blockLength          : Sample(2),
      numGroups            : Sample(2),
      numVarDataFields     : Sample(2),
      icebergTipDelayGroup : SampleLists(OneIcebergTipDelayGroup) ]

EncodeIcebergTipDelayGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.icebergTipDelayGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeIcebergTipDelayGroupList(message.icebergTipDelayGroup)

DecodeIcebergTipDelayGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET icebergTipDelayGroup == ReadIcebergTipDelayGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~icebergTipDelayGroup.ok THEN Fail ELSE
    Ok([ blockLength          |-> blockLength.value,
         numGroups            |-> numGroups.value,
         numVarDataFields     |-> numVarDataFields.value,
         icebergTipDelayGroup |-> icebergTipDelayGroup.value ], icebergTipDelayGroup.rest)

ZeroIcebergTipDelayGroups ==
    [ blockLength          |-> [i \in 1 .. 2 |-> 0],
      numGroups            |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields     |-> [i \in 1 .. 2 |-> 0],
      icebergTipDelayGroup |-> << >> ]

(* Iceberg Tip Delay Groups at zero, then each field in turn at the values it is checked at *)
CheckedIcebergTipDelayGroups ==
    { ZeroIcebergTipDelayGroups }
        \cup { [ZeroIcebergTipDelayGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIcebergTipDelayGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroIcebergTipDelayGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroIcebergTipDelayGroups EXCEPT !.icebergTipDelayGroup = one] : one \in SampleLists(OneIcebergTipDelayGroup) }

(***************************************************************************)
(* Security Definition Message                                             *)
(***************************************************************************)

SecurityDefinitionMessage ==
    [ applId                  : Sample(8),
      applSeqNo               : Sample(8),
      lastRptRequested        : Sample(1),
      securityStatus          : Sample(1),
      securityType            : Sample(8),
      settlType               : Sample(4),
      settlDate               : Sample(2),
      fixingDate              : Sample(2),
      currency1               : Sample(3),
      currency2               : Sample(3),
      symbol                  : Sample(7),
      bookDepthPriceThreshold : Sample(8),
      depthOfBook             : Sample(4),
      mdPrimaryPort           : Sample(2),
      mdSecondaryPort         : Sample(2),
      minQty                  : Sample(8),
      lotSize                 : Sample(8),
      exDestination           : Sample(1),
      marketSegmentId         : Sample(1),
      mdSubBookTypeOptional   : Sample(1),
      securityResponseType    : Sample(1),
      securityRejectReason    : Sample(1),
      timedOrderMinDuration   : Sample(4),
      timedOrderMaxDuration   : Sample(4),
      minimumQuoteLife        : Sample(4),
      minIcebergOrderTipSize  : Sample(8),
      maxIcebergOrderTipSize  : Sample(8),
      ratePrecisionGroups     : RatePrecisionGroups,
      secAltIdGroups          : SecAltIdGroups,
      legsGroups              : LegsGroups,
      icebergTipDelayGroups   : IcebergTipDelayGroups ]

EncodeSecurityDefinitionMessage(message) ==
    message.applId
        \o message.applSeqNo
        \o message.lastRptRequested
        \o message.securityStatus
        \o message.securityType
        \o message.settlType
        \o message.settlDate
        \o message.fixingDate
        \o message.currency1
        \o message.currency2
        \o message.symbol
        \o message.bookDepthPriceThreshold
        \o message.depthOfBook
        \o message.mdPrimaryPort
        \o message.mdSecondaryPort
        \o message.minQty
        \o message.lotSize
        \o message.exDestination
        \o message.marketSegmentId
        \o message.mdSubBookTypeOptional
        \o message.securityResponseType
        \o message.securityRejectReason
        \o message.timedOrderMinDuration
        \o message.timedOrderMaxDuration
        \o message.minimumQuoteLife
        \o message.minIcebergOrderTipSize
        \o message.maxIcebergOrderTipSize
        \o EncodeRatePrecisionGroups(message.ratePrecisionGroups)
        \o EncodeSecAltIdGroups(message.secAltIdGroups)
        \o EncodeLegsGroups(message.legsGroups)
        \o EncodeIcebergTipDelayGroups(message.icebergTipDelayGroups)

DecodeSecurityDefinitionMessage(bytes) ==
    LET applId == ReadBytes(bytes, 8) IN IF ~applId.ok THEN Fail ELSE
    LET applSeqNo == ReadBytes(applId.rest, 8) IN IF ~applSeqNo.ok THEN Fail ELSE
    LET lastRptRequested == ReadBytes(applSeqNo.rest, 1) IN IF ~lastRptRequested.ok THEN Fail ELSE
    LET securityStatus == ReadBytes(lastRptRequested.rest, 1) IN IF ~securityStatus.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityStatus.rest, 8) IN IF ~securityType.ok THEN Fail ELSE
    LET settlType == ReadBytes(securityType.rest, 4) IN IF ~settlType.ok THEN Fail ELSE
    LET settlDate == ReadBytes(settlType.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET fixingDate == ReadBytes(settlDate.rest, 2) IN IF ~fixingDate.ok THEN Fail ELSE
    LET currency1 == ReadBytes(fixingDate.rest, 3) IN IF ~currency1.ok THEN Fail ELSE
    LET currency2 == ReadBytes(currency1.rest, 3) IN IF ~currency2.ok THEN Fail ELSE
    LET symbol == ReadBytes(currency2.rest, 7) IN IF ~symbol.ok THEN Fail ELSE
    LET bookDepthPriceThreshold == ReadBytes(symbol.rest, 8) IN IF ~bookDepthPriceThreshold.ok THEN Fail ELSE
    LET depthOfBook == ReadBytes(bookDepthPriceThreshold.rest, 4) IN IF ~depthOfBook.ok THEN Fail ELSE
    LET mdPrimaryPort == ReadBytes(depthOfBook.rest, 2) IN IF ~mdPrimaryPort.ok THEN Fail ELSE
    LET mdSecondaryPort == ReadBytes(mdPrimaryPort.rest, 2) IN IF ~mdSecondaryPort.ok THEN Fail ELSE
    LET minQty == ReadBytes(mdSecondaryPort.rest, 8) IN IF ~minQty.ok THEN Fail ELSE
    LET lotSize == ReadBytes(minQty.rest, 8) IN IF ~lotSize.ok THEN Fail ELSE
    LET exDestination == ReadBytes(lotSize.rest, 1) IN IF ~exDestination.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(exDestination.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET mdSubBookTypeOptional == ReadBytes(marketSegmentId.rest, 1) IN IF ~mdSubBookTypeOptional.ok THEN Fail ELSE
    LET securityResponseType == ReadBytes(mdSubBookTypeOptional.rest, 1) IN IF ~securityResponseType.ok THEN Fail ELSE
    LET securityRejectReason == ReadBytes(securityResponseType.rest, 1) IN IF ~securityRejectReason.ok THEN Fail ELSE
    LET timedOrderMinDuration == ReadBytes(securityRejectReason.rest, 4) IN IF ~timedOrderMinDuration.ok THEN Fail ELSE
    LET timedOrderMaxDuration == ReadBytes(timedOrderMinDuration.rest, 4) IN IF ~timedOrderMaxDuration.ok THEN Fail ELSE
    LET minimumQuoteLife == ReadBytes(timedOrderMaxDuration.rest, 4) IN IF ~minimumQuoteLife.ok THEN Fail ELSE
    LET minIcebergOrderTipSize == ReadBytes(minimumQuoteLife.rest, 8) IN IF ~minIcebergOrderTipSize.ok THEN Fail ELSE
    LET maxIcebergOrderTipSize == ReadBytes(minIcebergOrderTipSize.rest, 8) IN IF ~maxIcebergOrderTipSize.ok THEN Fail ELSE
    LET ratePrecisionGroups == DecodeRatePrecisionGroups(maxIcebergOrderTipSize.rest) IN IF ~ratePrecisionGroups.ok THEN Fail ELSE
    LET secAltIdGroups == DecodeSecAltIdGroups(ratePrecisionGroups.rest) IN IF ~secAltIdGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups(secAltIdGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    LET icebergTipDelayGroups == DecodeIcebergTipDelayGroups(legsGroups.rest) IN IF ~icebergTipDelayGroups.ok THEN Fail ELSE
    Ok([ applId                  |-> applId.value,
         applSeqNo               |-> applSeqNo.value,
         lastRptRequested        |-> lastRptRequested.value,
         securityStatus          |-> securityStatus.value,
         securityType            |-> securityType.value,
         settlType               |-> settlType.value,
         settlDate               |-> settlDate.value,
         fixingDate              |-> fixingDate.value,
         currency1               |-> currency1.value,
         currency2               |-> currency2.value,
         symbol                  |-> symbol.value,
         bookDepthPriceThreshold |-> bookDepthPriceThreshold.value,
         depthOfBook             |-> depthOfBook.value,
         mdPrimaryPort           |-> mdPrimaryPort.value,
         mdSecondaryPort         |-> mdSecondaryPort.value,
         minQty                  |-> minQty.value,
         lotSize                 |-> lotSize.value,
         exDestination           |-> exDestination.value,
         marketSegmentId         |-> marketSegmentId.value,
         mdSubBookTypeOptional   |-> mdSubBookTypeOptional.value,
         securityResponseType    |-> securityResponseType.value,
         securityRejectReason    |-> securityRejectReason.value,
         timedOrderMinDuration   |-> timedOrderMinDuration.value,
         timedOrderMaxDuration   |-> timedOrderMaxDuration.value,
         minimumQuoteLife        |-> minimumQuoteLife.value,
         minIcebergOrderTipSize  |-> minIcebergOrderTipSize.value,
         maxIcebergOrderTipSize  |-> maxIcebergOrderTipSize.value,
         ratePrecisionGroups     |-> ratePrecisionGroups.value,
         secAltIdGroups          |-> secAltIdGroups.value,
         legsGroups              |-> legsGroups.value,
         icebergTipDelayGroups   |-> icebergTipDelayGroups.value ], icebergTipDelayGroups.rest)

ZeroSecurityDefinitionMessage ==
    [ applId                  |-> [i \in 1 .. 8 |-> 0],
      applSeqNo               |-> [i \in 1 .. 8 |-> 0],
      lastRptRequested        |-> [i \in 1 .. 1 |-> 0],
      securityStatus          |-> [i \in 1 .. 1 |-> 0],
      securityType            |-> [i \in 1 .. 8 |-> 0],
      settlType               |-> [i \in 1 .. 4 |-> 0],
      settlDate               |-> [i \in 1 .. 2 |-> 0],
      fixingDate              |-> [i \in 1 .. 2 |-> 0],
      currency1               |-> [i \in 1 .. 3 |-> 0],
      currency2               |-> [i \in 1 .. 3 |-> 0],
      symbol                  |-> [i \in 1 .. 7 |-> 0],
      bookDepthPriceThreshold |-> [i \in 1 .. 8 |-> 0],
      depthOfBook             |-> [i \in 1 .. 4 |-> 0],
      mdPrimaryPort           |-> [i \in 1 .. 2 |-> 0],
      mdSecondaryPort         |-> [i \in 1 .. 2 |-> 0],
      minQty                  |-> [i \in 1 .. 8 |-> 0],
      lotSize                 |-> [i \in 1 .. 8 |-> 0],
      exDestination           |-> [i \in 1 .. 1 |-> 0],
      marketSegmentId         |-> [i \in 1 .. 1 |-> 0],
      mdSubBookTypeOptional   |-> [i \in 1 .. 1 |-> 0],
      securityResponseType    |-> [i \in 1 .. 1 |-> 0],
      securityRejectReason    |-> [i \in 1 .. 1 |-> 0],
      timedOrderMinDuration   |-> [i \in 1 .. 4 |-> 0],
      timedOrderMaxDuration   |-> [i \in 1 .. 4 |-> 0],
      minimumQuoteLife        |-> [i \in 1 .. 4 |-> 0],
      minIcebergOrderTipSize  |-> [i \in 1 .. 8 |-> 0],
      maxIcebergOrderTipSize  |-> [i \in 1 .. 8 |-> 0],
      ratePrecisionGroups     |-> ZeroRatePrecisionGroups,
      secAltIdGroups          |-> ZeroSecAltIdGroups,
      legsGroups              |-> ZeroLegsGroups,
      icebergTipDelayGroups   |-> ZeroIcebergTipDelayGroups ]

(* Security Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionMessage ==
    { ZeroSecurityDefinitionMessage }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.applId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.applSeqNo = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lastRptRequested = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityType = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlType = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.fixingDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.currency1 = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.currency2 = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.symbol = one] : one \in Sample(7) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.bookDepthPriceThreshold = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.depthOfBook = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.mdPrimaryPort = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.mdSecondaryPort = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lotSize = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.exDestination = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.mdSubBookTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityResponseType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityRejectReason = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.timedOrderMinDuration = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.timedOrderMaxDuration = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minimumQuoteLife = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minIcebergOrderTipSize = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.maxIcebergOrderTipSize = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.ratePrecisionGroups = one] : one \in CheckedRatePrecisionGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.secAltIdGroups = one] : one \in CheckedSecAltIdGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.icebergTipDelayGroups = one] : one \in CheckedIcebergTipDelayGroups }

(***************************************************************************)
(* Parties Group: 10 bytes                                                 *)
(***************************************************************************)

PartiesGroup ==
    [ partyId       : Sample(8),
      partyIdSource : Sample(1),
      partyRole     : Sample(1) ]

EncodePartiesGroup(message) ==
    message.partyId
        \o message.partyIdSource
        \o message.partyRole

DecodePartiesGroup(bytes) ==
    LET partyId == ReadBytes(bytes, 8) IN IF ~partyId.ok THEN Fail ELSE
    LET partyIdSource == ReadBytes(partyId.rest, 1) IN IF ~partyIdSource.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyIdSource.rest, 1) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId       |-> partyId.value,
         partyIdSource |-> partyIdSource.value,
         partyRole     |-> partyRole.value ], partyRole.rest)

ZeroPartiesGroup ==
    [ partyId       |-> [i \in 1 .. 8 |-> 0],
      partyIdSource |-> [i \in 1 .. 1 |-> 0],
      partyRole     |-> [i \in 1 .. 1 |-> 0] ]

(* Parties Group at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroup ==
    { ZeroPartiesGroup }
        \cup { [ZeroPartiesGroup EXCEPT !.partyId = one] : one \in Sample(8) }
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
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      partiesGroup     : SampleLists(OnePartiesGroup) ]

EncodePartiesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.partiesGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodePartiesGroupList(message.partiesGroup)

DecodePartiesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET partiesGroup == ReadPartiesGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~partiesGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         partiesGroup     |-> partiesGroup.value ], partiesGroup.rest)

ZeroPartiesGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      partiesGroup     |-> << >> ]

(* Parties Groups at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroups ==
    { ZeroPartiesGroups }
        \cup { [ZeroPartiesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroPartiesGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroPartiesGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroPartiesGroups EXCEPT !.partiesGroup = one] : one \in SampleLists(OnePartiesGroup) }

(***************************************************************************)
(* Md Entries Group                                                        *)
(***************************************************************************)

MdEntriesGroup ==
    [ mdEntryType              : Sample(1),
      mdEntryId                : Sample(20),
      mdEntryPx                : Sample(8),
      mdEntrySize              : Sample(8),
      mdEntryTime              : Sample(8),
      numberOfOrders           : Sample(4),
      mdEntryPositionNo        : Sample(4),
      mdPriceLevel             : Sample(4),
      aggressorSide            : Sample(1),
      screenedMdType           : Sample(1),
      ordPFill                 : Sample(1),
      mdEntryCalculationPeriod : Sample(4),
      mdEntryClosingTime       : Sample(8),
      creditCode               : Sample(4),
      partiesGroups            : PartiesGroups ]

EncodeMdEntriesGroup(message) ==
    message.mdEntryType
        \o message.mdEntryId
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.mdEntryTime
        \o message.numberOfOrders
        \o message.mdEntryPositionNo
        \o message.mdPriceLevel
        \o message.aggressorSide
        \o message.screenedMdType
        \o message.ordPFill
        \o message.mdEntryCalculationPeriod
        \o message.mdEntryClosingTime
        \o message.creditCode
        \o EncodePartiesGroups(message.partiesGroups)

DecodeMdEntriesGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET mdEntryId == ReadBytes(mdEntryType.rest, 20) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(mdEntryId.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET mdEntryTime == ReadBytes(mdEntrySize.rest, 8) IN IF ~mdEntryTime.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(mdEntryTime.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(numberOfOrders.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET mdPriceLevel == ReadBytes(mdEntryPositionNo.rest, 4) IN IF ~mdPriceLevel.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(mdPriceLevel.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET screenedMdType == ReadBytes(aggressorSide.rest, 1) IN IF ~screenedMdType.ok THEN Fail ELSE
    LET ordPFill == ReadBytes(screenedMdType.rest, 1) IN IF ~ordPFill.ok THEN Fail ELSE
    LET mdEntryCalculationPeriod == ReadBytes(ordPFill.rest, 4) IN IF ~mdEntryCalculationPeriod.ok THEN Fail ELSE
    LET mdEntryClosingTime == ReadBytes(mdEntryCalculationPeriod.rest, 8) IN IF ~mdEntryClosingTime.ok THEN Fail ELSE
    LET creditCode == ReadBytes(mdEntryClosingTime.rest, 4) IN IF ~creditCode.ok THEN Fail ELSE
    LET partiesGroups == DecodePartiesGroups(creditCode.rest) IN IF ~partiesGroups.ok THEN Fail ELSE
    Ok([ mdEntryType              |-> mdEntryType.value,
         mdEntryId                |-> mdEntryId.value,
         mdEntryPx                |-> mdEntryPx.value,
         mdEntrySize              |-> mdEntrySize.value,
         mdEntryTime              |-> mdEntryTime.value,
         numberOfOrders           |-> numberOfOrders.value,
         mdEntryPositionNo        |-> mdEntryPositionNo.value,
         mdPriceLevel             |-> mdPriceLevel.value,
         aggressorSide            |-> aggressorSide.value,
         screenedMdType           |-> screenedMdType.value,
         ordPFill                 |-> ordPFill.value,
         mdEntryCalculationPeriod |-> mdEntryCalculationPeriod.value,
         mdEntryClosingTime       |-> mdEntryClosingTime.value,
         creditCode               |-> creditCode.value,
         partiesGroups            |-> partiesGroups.value ], partiesGroups.rest)

ZeroMdEntriesGroup ==
    [ mdEntryType              |-> [i \in 1 .. 1 |-> 0],
      mdEntryId                |-> [i \in 1 .. 20 |-> 0],
      mdEntryPx                |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize              |-> [i \in 1 .. 8 |-> 0],
      mdEntryTime              |-> [i \in 1 .. 8 |-> 0],
      numberOfOrders           |-> [i \in 1 .. 4 |-> 0],
      mdEntryPositionNo        |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevel             |-> [i \in 1 .. 4 |-> 0],
      aggressorSide            |-> [i \in 1 .. 1 |-> 0],
      screenedMdType           |-> [i \in 1 .. 1 |-> 0],
      ordPFill                 |-> [i \in 1 .. 1 |-> 0],
      mdEntryCalculationPeriod |-> [i \in 1 .. 4 |-> 0],
      mdEntryClosingTime       |-> [i \in 1 .. 8 |-> 0],
      creditCode               |-> [i \in 1 .. 4 |-> 0],
      partiesGroups            |-> ZeroPartiesGroups ]

(* Md Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMdEntriesGroup ==
    { ZeroMdEntriesGroup }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryId = one] : one \in Sample(20) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryTime = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdPriceLevel = one] : one \in Sample(4) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.screenedMdType = one] : one \in Sample(1) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.ordPFill = one] : one \in Sample(1) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryCalculationPeriod = one] : one \in Sample(4) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryClosingTime = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.creditCode = one] : one \in Sample(4) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.partiesGroups = one] : one \in CheckedPartiesGroups }

(* A run of Md Entries Group, written one after another *)
RECURSIVE EncodeMdEntriesGroupList(_)
EncodeMdEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMdEntriesGroup(Head(messages)) \o EncodeMdEntriesGroupList(Tail(messages))

(* As many Md Entries Group as the field that counts them says *)
RECURSIVE ReadMdEntriesGroupList(_, _)
ReadMdEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMdEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMdEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Md Entries Group of each kind, for the lists that carry them *)
OneMdEntriesGroup == { ZeroMdEntriesGroup }

(***************************************************************************)
(* Md Entries Groups                                                       *)
(***************************************************************************)

MdEntriesGroups ==
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      mdEntriesGroup   : SampleLists(OneMdEntriesGroup) ]

EncodeMdEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.mdEntriesGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeMdEntriesGroupList(message.mdEntriesGroup)

DecodeMdEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET mdEntriesGroup == ReadMdEntriesGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~mdEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         mdEntriesGroup   |-> mdEntriesGroup.value ], mdEntriesGroup.rest)

ZeroMdEntriesGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      mdEntriesGroup   |-> << >> ]

(* Md Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMdEntriesGroups ==
    { ZeroMdEntriesGroups }
        \cup { [ZeroMdEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMdEntriesGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroMdEntriesGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroMdEntriesGroups EXCEPT !.mdEntriesGroup = one] : one \in SampleLists(OneMdEntriesGroup) }

(***************************************************************************)
(* Market Data Snapshot Full Refresh Message                               *)
(***************************************************************************)

MarketDataSnapshotFullRefreshMessage ==
    [ applId                          : Sample(8),
      bookStateId                     : Sample(8),
      conflationIdOptional            : Sample(8),
      lastFragment                    : Sample(1),
      securityIdOptional              : Sample(10),
      mdSubBookTypeOptional           : Sample(1),
      securityType                    : Sample(8),
      mdSecurityTradingStatusOptional : Sample(1),
      mdHaltReason                    : Sample(1),
      creditStateId                   : Sample(8),
      messageEventSource              : Sample(1),
      mdEntriesGroups                 : MdEntriesGroups ]

EncodeMarketDataSnapshotFullRefreshMessage(message) ==
    message.applId
        \o message.bookStateId
        \o message.conflationIdOptional
        \o message.lastFragment
        \o message.securityIdOptional
        \o message.mdSubBookTypeOptional
        \o message.securityType
        \o message.mdSecurityTradingStatusOptional
        \o message.mdHaltReason
        \o message.creditStateId
        \o message.messageEventSource
        \o EncodeMdEntriesGroups(message.mdEntriesGroups)

DecodeMarketDataSnapshotFullRefreshMessage(bytes) ==
    LET applId == ReadBytes(bytes, 8) IN IF ~applId.ok THEN Fail ELSE
    LET bookStateId == ReadBytes(applId.rest, 8) IN IF ~bookStateId.ok THEN Fail ELSE
    LET conflationIdOptional == ReadBytes(bookStateId.rest, 8) IN IF ~conflationIdOptional.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(conflationIdOptional.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET securityIdOptional == ReadBytes(lastFragment.rest, 10) IN IF ~securityIdOptional.ok THEN Fail ELSE
    LET mdSubBookTypeOptional == ReadBytes(securityIdOptional.rest, 1) IN IF ~mdSubBookTypeOptional.ok THEN Fail ELSE
    LET securityType == ReadBytes(mdSubBookTypeOptional.rest, 8) IN IF ~securityType.ok THEN Fail ELSE
    LET mdSecurityTradingStatusOptional == ReadBytes(securityType.rest, 1) IN IF ~mdSecurityTradingStatusOptional.ok THEN Fail ELSE
    LET mdHaltReason == ReadBytes(mdSecurityTradingStatusOptional.rest, 1) IN IF ~mdHaltReason.ok THEN Fail ELSE
    LET creditStateId == ReadBytes(mdHaltReason.rest, 8) IN IF ~creditStateId.ok THEN Fail ELSE
    LET messageEventSource == ReadBytes(creditStateId.rest, 1) IN IF ~messageEventSource.ok THEN Fail ELSE
    LET mdEntriesGroups == DecodeMdEntriesGroups(messageEventSource.rest) IN IF ~mdEntriesGroups.ok THEN Fail ELSE
    Ok([ applId                          |-> applId.value,
         bookStateId                     |-> bookStateId.value,
         conflationIdOptional            |-> conflationIdOptional.value,
         lastFragment                    |-> lastFragment.value,
         securityIdOptional              |-> securityIdOptional.value,
         mdSubBookTypeOptional           |-> mdSubBookTypeOptional.value,
         securityType                    |-> securityType.value,
         mdSecurityTradingStatusOptional |-> mdSecurityTradingStatusOptional.value,
         mdHaltReason                    |-> mdHaltReason.value,
         creditStateId                   |-> creditStateId.value,
         messageEventSource              |-> messageEventSource.value,
         mdEntriesGroups                 |-> mdEntriesGroups.value ], mdEntriesGroups.rest)

ZeroMarketDataSnapshotFullRefreshMessage ==
    [ applId                          |-> [i \in 1 .. 8 |-> 0],
      bookStateId                     |-> [i \in 1 .. 8 |-> 0],
      conflationIdOptional            |-> [i \in 1 .. 8 |-> 0],
      lastFragment                    |-> [i \in 1 .. 1 |-> 0],
      securityIdOptional              |-> [i \in 1 .. 10 |-> 0],
      mdSubBookTypeOptional           |-> [i \in 1 .. 1 |-> 0],
      securityType                    |-> [i \in 1 .. 8 |-> 0],
      mdSecurityTradingStatusOptional |-> [i \in 1 .. 1 |-> 0],
      mdHaltReason                    |-> [i \in 1 .. 1 |-> 0],
      creditStateId                   |-> [i \in 1 .. 8 |-> 0],
      messageEventSource              |-> [i \in 1 .. 1 |-> 0],
      mdEntriesGroups                 |-> ZeroMdEntriesGroups ]

(* Market Data Snapshot Full Refresh Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataSnapshotFullRefreshMessage ==
    { ZeroMarketDataSnapshotFullRefreshMessage }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.applId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.bookStateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.conflationIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.securityIdOptional = one] : one \in Sample(10) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.mdSubBookTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.securityType = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.mdSecurityTradingStatusOptional = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.mdHaltReason = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.creditStateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.messageEventSource = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataSnapshotFullRefreshMessage EXCEPT !.mdEntriesGroups = one] : one \in CheckedMdEntriesGroups }

(***************************************************************************)
(* Parties Group: 10 bytes                                                 *)
(***************************************************************************)

PartiesGroup2 ==
    [ partyId       : Sample(8),
      partyIdSource : Sample(1),
      partyRole     : Sample(1) ]

EncodePartiesGroup2(message) ==
    message.partyId
        \o message.partyIdSource
        \o message.partyRole

DecodePartiesGroup2(bytes) ==
    LET partyId == ReadBytes(bytes, 8) IN IF ~partyId.ok THEN Fail ELSE
    LET partyIdSource == ReadBytes(partyId.rest, 1) IN IF ~partyIdSource.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyIdSource.rest, 1) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId       |-> partyId.value,
         partyIdSource |-> partyIdSource.value,
         partyRole     |-> partyRole.value ], partyRole.rest)

ZeroPartiesGroup2 ==
    [ partyId       |-> [i \in 1 .. 8 |-> 0],
      partyIdSource |-> [i \in 1 .. 1 |-> 0],
      partyRole     |-> [i \in 1 .. 1 |-> 0] ]

(* Parties Group at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroup2 ==
    { ZeroPartiesGroup2 }
        \cup { [ZeroPartiesGroup2 EXCEPT !.partyId = one] : one \in Sample(8) }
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
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      partiesGroup     : SampleLists(OnePartiesGroup2) ]

EncodePartiesGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.partiesGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodePartiesGroup2List(message.partiesGroup)

DecodePartiesGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET partiesGroup == ReadPartiesGroup2List(numVarDataFields.rest, numInGroup.value) IN IF ~partiesGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         partiesGroup     |-> partiesGroup.value ], partiesGroup.rest)

ZeroPartiesGroups2 ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      partiesGroup     |-> << >> ]

(* Parties Groups at zero, then each field in turn at the values it is checked at *)
CheckedPartiesGroups2 ==
    { ZeroPartiesGroups2 }
        \cup { [ZeroPartiesGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroPartiesGroups2 EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroPartiesGroups2 EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroPartiesGroups2 EXCEPT !.partiesGroup = one] : one \in SampleLists(OnePartiesGroup2) }

(***************************************************************************)
(* Md Inc Group                                                            *)
(***************************************************************************)

MdIncGroup ==
    [ mdUpdateAction           : Sample(1),
      mdSubBookTypeOptional    : Sample(1),
      mdEntryType              : Sample(1),
      mdEntryId                : Sample(20),
      securityId               : Sample(10),
      mdEntryPx                : Sample(8),
      mdEntrySize              : Sample(8),
      mdEntryTime              : Sample(8),
      numberOfOrders           : Sample(4),
      mdEntryPositionNo        : Sample(4),
      mdPriceLevel             : Sample(4),
      aggressorSide            : Sample(1),
      screenedMdType           : Sample(1),
      ordPFill                 : Sample(1),
      mdEntryCalculationPeriod : Sample(4),
      mdEntryClosingTime       : Sample(8),
      creditCode               : Sample(4),
      partiesGroups            : PartiesGroups2 ]

EncodeMdIncGroup(message) ==
    message.mdUpdateAction
        \o message.mdSubBookTypeOptional
        \o message.mdEntryType
        \o message.mdEntryId
        \o message.securityId
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.mdEntryTime
        \o message.numberOfOrders
        \o message.mdEntryPositionNo
        \o message.mdPriceLevel
        \o message.aggressorSide
        \o message.screenedMdType
        \o message.ordPFill
        \o message.mdEntryCalculationPeriod
        \o message.mdEntryClosingTime
        \o message.creditCode
        \o EncodePartiesGroups2(message.partiesGroups)

DecodeMdIncGroup(bytes) ==
    LET mdUpdateAction == ReadBytes(bytes, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdSubBookTypeOptional == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdSubBookTypeOptional.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdSubBookTypeOptional.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET mdEntryId == ReadBytes(mdEntryType.rest, 20) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntryId.rest, 10) IN IF ~securityId.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(securityId.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET mdEntryTime == ReadBytes(mdEntrySize.rest, 8) IN IF ~mdEntryTime.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(mdEntryTime.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(numberOfOrders.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET mdPriceLevel == ReadBytes(mdEntryPositionNo.rest, 4) IN IF ~mdPriceLevel.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(mdPriceLevel.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET screenedMdType == ReadBytes(aggressorSide.rest, 1) IN IF ~screenedMdType.ok THEN Fail ELSE
    LET ordPFill == ReadBytes(screenedMdType.rest, 1) IN IF ~ordPFill.ok THEN Fail ELSE
    LET mdEntryCalculationPeriod == ReadBytes(ordPFill.rest, 4) IN IF ~mdEntryCalculationPeriod.ok THEN Fail ELSE
    LET mdEntryClosingTime == ReadBytes(mdEntryCalculationPeriod.rest, 8) IN IF ~mdEntryClosingTime.ok THEN Fail ELSE
    LET creditCode == ReadBytes(mdEntryClosingTime.rest, 4) IN IF ~creditCode.ok THEN Fail ELSE
    LET partiesGroups == DecodePartiesGroups2(creditCode.rest) IN IF ~partiesGroups.ok THEN Fail ELSE
    Ok([ mdUpdateAction           |-> mdUpdateAction.value,
         mdSubBookTypeOptional    |-> mdSubBookTypeOptional.value,
         mdEntryType              |-> mdEntryType.value,
         mdEntryId                |-> mdEntryId.value,
         securityId               |-> securityId.value,
         mdEntryPx                |-> mdEntryPx.value,
         mdEntrySize              |-> mdEntrySize.value,
         mdEntryTime              |-> mdEntryTime.value,
         numberOfOrders           |-> numberOfOrders.value,
         mdEntryPositionNo        |-> mdEntryPositionNo.value,
         mdPriceLevel             |-> mdPriceLevel.value,
         aggressorSide            |-> aggressorSide.value,
         screenedMdType           |-> screenedMdType.value,
         ordPFill                 |-> ordPFill.value,
         mdEntryCalculationPeriod |-> mdEntryCalculationPeriod.value,
         mdEntryClosingTime       |-> mdEntryClosingTime.value,
         creditCode               |-> creditCode.value,
         partiesGroups            |-> partiesGroups.value ], partiesGroups.rest)

ZeroMdIncGroup ==
    [ mdUpdateAction           |-> [i \in 1 .. 1 |-> 0],
      mdSubBookTypeOptional    |-> [i \in 1 .. 1 |-> 0],
      mdEntryType              |-> [i \in 1 .. 1 |-> 0],
      mdEntryId                |-> [i \in 1 .. 20 |-> 0],
      securityId               |-> [i \in 1 .. 10 |-> 0],
      mdEntryPx                |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize              |-> [i \in 1 .. 8 |-> 0],
      mdEntryTime              |-> [i \in 1 .. 8 |-> 0],
      numberOfOrders           |-> [i \in 1 .. 4 |-> 0],
      mdEntryPositionNo        |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevel             |-> [i \in 1 .. 4 |-> 0],
      aggressorSide            |-> [i \in 1 .. 1 |-> 0],
      screenedMdType           |-> [i \in 1 .. 1 |-> 0],
      ordPFill                 |-> [i \in 1 .. 1 |-> 0],
      mdEntryCalculationPeriod |-> [i \in 1 .. 4 |-> 0],
      mdEntryClosingTime       |-> [i \in 1 .. 8 |-> 0],
      creditCode               |-> [i \in 1 .. 4 |-> 0],
      partiesGroups            |-> ZeroPartiesGroups2 ]

(* Md Inc Group at zero, then each field in turn at the values it is checked at *)
CheckedMdIncGroup ==
    { ZeroMdIncGroup }
        \cup { [ZeroMdIncGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdSubBookTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntryId = one] : one \in Sample(20) }
        \cup { [ZeroMdIncGroup EXCEPT !.securityId = one] : one \in Sample(10) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntryTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdPriceLevel = one] : one \in Sample(4) }
        \cup { [ZeroMdIncGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroMdIncGroup EXCEPT !.screenedMdType = one] : one \in Sample(1) }
        \cup { [ZeroMdIncGroup EXCEPT !.ordPFill = one] : one \in Sample(1) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntryCalculationPeriod = one] : one \in Sample(4) }
        \cup { [ZeroMdIncGroup EXCEPT !.mdEntryClosingTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncGroup EXCEPT !.creditCode = one] : one \in Sample(4) }
        \cup { [ZeroMdIncGroup EXCEPT !.partiesGroups = one] : one \in CheckedPartiesGroups2 }

(* A run of Md Inc Group, written one after another *)
RECURSIVE EncodeMdIncGroupList(_)
EncodeMdIncGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMdIncGroup(Head(messages)) \o EncodeMdIncGroupList(Tail(messages))

(* As many Md Inc Group as the field that counts them says *)
RECURSIVE ReadMdIncGroupList(_, _)
ReadMdIncGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMdIncGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMdIncGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Md Inc Group of each kind, for the lists that carry them *)
OneMdIncGroup == { ZeroMdIncGroup }

(***************************************************************************)
(* Md Inc Groups                                                           *)
(***************************************************************************)

MdIncGroups ==
    [ blockLength      : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      mdIncGroup       : SampleLists(OneMdIncGroup) ]

EncodeMdIncGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.mdIncGroup), 2)
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodeMdIncGroupList(message.mdIncGroup)

DecodeMdIncGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET numGroups == ReadBytes(numInGroup.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET mdIncGroup == ReadMdIncGroupList(numVarDataFields.rest, numInGroup.value) IN IF ~mdIncGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         mdIncGroup       |-> mdIncGroup.value ], mdIncGroup.rest)

ZeroMdIncGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      mdIncGroup       |-> << >> ]

(* Md Inc Groups at zero, then each field in turn at the values it is checked at *)
CheckedMdIncGroups ==
    { ZeroMdIncGroups }
        \cup { [ZeroMdIncGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMdIncGroups EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroMdIncGroups EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
        \cup { [ZeroMdIncGroups EXCEPT !.mdIncGroup = one] : one \in SampleLists(OneMdIncGroup) }

(***************************************************************************)
(* Market Data Incremental Refresh Message                                 *)
(***************************************************************************)

MarketDataIncrementalRefreshMessage ==
    [ applId               : Sample(8),
      bookStateId          : Sample(8),
      conflationIdOptional : Sample(8),
      creditStateId        : Sample(8),
      messageEventSource   : Sample(1),
      mdIncGroups          : MdIncGroups ]

EncodeMarketDataIncrementalRefreshMessage(message) ==
    message.applId
        \o message.bookStateId
        \o message.conflationIdOptional
        \o message.creditStateId
        \o message.messageEventSource
        \o EncodeMdIncGroups(message.mdIncGroups)

DecodeMarketDataIncrementalRefreshMessage(bytes) ==
    LET applId == ReadBytes(bytes, 8) IN IF ~applId.ok THEN Fail ELSE
    LET bookStateId == ReadBytes(applId.rest, 8) IN IF ~bookStateId.ok THEN Fail ELSE
    LET conflationIdOptional == ReadBytes(bookStateId.rest, 8) IN IF ~conflationIdOptional.ok THEN Fail ELSE
    LET creditStateId == ReadBytes(conflationIdOptional.rest, 8) IN IF ~creditStateId.ok THEN Fail ELSE
    LET messageEventSource == ReadBytes(creditStateId.rest, 1) IN IF ~messageEventSource.ok THEN Fail ELSE
    LET mdIncGroups == DecodeMdIncGroups(messageEventSource.rest) IN IF ~mdIncGroups.ok THEN Fail ELSE
    Ok([ applId               |-> applId.value,
         bookStateId          |-> bookStateId.value,
         conflationIdOptional |-> conflationIdOptional.value,
         creditStateId        |-> creditStateId.value,
         messageEventSource   |-> messageEventSource.value,
         mdIncGroups          |-> mdIncGroups.value ], mdIncGroups.rest)

ZeroMarketDataIncrementalRefreshMessage ==
    [ applId               |-> [i \in 1 .. 8 |-> 0],
      bookStateId          |-> [i \in 1 .. 8 |-> 0],
      conflationIdOptional |-> [i \in 1 .. 8 |-> 0],
      creditStateId        |-> [i \in 1 .. 8 |-> 0],
      messageEventSource   |-> [i \in 1 .. 1 |-> 0],
      mdIncGroups          |-> ZeroMdIncGroups ]

(* Market Data Incremental Refresh Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataIncrementalRefreshMessage ==
    { ZeroMarketDataIncrementalRefreshMessage }
        \cup { [ZeroMarketDataIncrementalRefreshMessage EXCEPT !.applId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalRefreshMessage EXCEPT !.bookStateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalRefreshMessage EXCEPT !.conflationIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalRefreshMessage EXCEPT !.creditStateId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataIncrementalRefreshMessage EXCEPT !.messageEventSource = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataIncrementalRefreshMessage EXCEPT !.mdIncGroups = one] : one \in CheckedMdIncGroups }

(***************************************************************************)
(* Security Status Message: 37 bytes                                       *)
(***************************************************************************)

SecurityStatusMessage ==
    [ transactTime            : Sample(8),
      applId                  : Sample(8),
      applSeqNo               : Sample(8),
      securityId              : Sample(10),
      mdSecurityTradingStatus : Sample(1),
      mdSubBookType           : Sample(1),
      mdHaltReason            : Sample(1) ]

EncodeSecurityStatusMessage(message) ==
    message.transactTime
        \o message.applId
        \o message.applSeqNo
        \o message.securityId
        \o message.mdSecurityTradingStatus
        \o message.mdSubBookType
        \o message.mdHaltReason

DecodeSecurityStatusMessage(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET applId == ReadBytes(transactTime.rest, 8) IN IF ~applId.ok THEN Fail ELSE
    LET applSeqNo == ReadBytes(applId.rest, 8) IN IF ~applSeqNo.ok THEN Fail ELSE
    LET securityId == ReadBytes(applSeqNo.rest, 10) IN IF ~securityId.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(securityId.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET mdSubBookType == ReadBytes(mdSecurityTradingStatus.rest, 1) IN IF ~mdSubBookType.ok THEN Fail ELSE
    LET mdHaltReason == ReadBytes(mdSubBookType.rest, 1) IN IF ~mdHaltReason.ok THEN Fail ELSE
    Ok([ transactTime            |-> transactTime.value,
         applId                  |-> applId.value,
         applSeqNo               |-> applSeqNo.value,
         securityId              |-> securityId.value,
         mdSecurityTradingStatus |-> mdSecurityTradingStatus.value,
         mdSubBookType           |-> mdSubBookType.value,
         mdHaltReason            |-> mdHaltReason.value ], mdHaltReason.rest)

ZeroSecurityStatusMessage ==
    [ transactTime            |-> [i \in 1 .. 8 |-> 0],
      applId                  |-> [i \in 1 .. 8 |-> 0],
      applSeqNo               |-> [i \in 1 .. 8 |-> 0],
      securityId              |-> [i \in 1 .. 10 |-> 0],
      mdSecurityTradingStatus |-> [i \in 1 .. 1 |-> 0],
      mdSubBookType           |-> [i \in 1 .. 1 |-> 0],
      mdHaltReason            |-> [i \in 1 .. 1 |-> 0] ]

(* Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusMessage ==
    { ZeroSecurityStatusMessage }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.applId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.applSeqNo = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityId = one] : one \in Sample(10) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.mdSubBookType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.mdHaltReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Decryption Key                                                          *)
(***************************************************************************)

DecryptionKey ==
    [ decryptionKeyData : SampleBytes ]

EncodeDecryptionKey(message) ==
    EncodeUIntBE(Len(message.decryptionKeyData), 2)
        \o message.decryptionKeyData

DecodeDecryptionKey(bytes) ==
    LET decryptionKeyLength == ReadUIntBE(bytes, 2) IN IF ~decryptionKeyLength.ok THEN Fail ELSE
    LET decryptionKeyData == ReadBytes(decryptionKeyLength.rest, decryptionKeyLength.value) IN IF ~decryptionKeyData.ok THEN Fail ELSE
    Ok([ decryptionKeyData |-> decryptionKeyData.value ], decryptionKeyData.rest)

ZeroDecryptionKey ==
    [ decryptionKeyData |-> << >> ]

(* Decryption Key at zero, then each field in turn at the values it is checked at *)
CheckedDecryptionKey ==
    { ZeroDecryptionKey }
        \cup { [ZeroDecryptionKey EXCEPT !.decryptionKeyData = one] : one \in SampleBytes }

(***************************************************************************)
(* End Of Conflation Message                                               *)
(***************************************************************************)

EndOfConflationMessage ==
    [ conflationId  : Sample(8),
      decryptionKey : DecryptionKey ]

EncodeEndOfConflationMessage(message) ==
    message.conflationId
        \o EncodeDecryptionKey(message.decryptionKey)

DecodeEndOfConflationMessage(bytes) ==
    LET conflationId == ReadBytes(bytes, 8) IN IF ~conflationId.ok THEN Fail ELSE
    LET decryptionKey == DecodeDecryptionKey(conflationId.rest) IN IF ~decryptionKey.ok THEN Fail ELSE
    Ok([ conflationId  |-> conflationId.value,
         decryptionKey |-> decryptionKey.value ], decryptionKey.rest)

ZeroEndOfConflationMessage ==
    [ conflationId  |-> [i \in 1 .. 8 |-> 0],
      decryptionKey |-> ZeroDecryptionKey ]

(* End Of Conflation Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfConflationMessage ==
    { ZeroEndOfConflationMessage }
        \cup { [ZeroEndOfConflationMessage EXCEPT !.conflationId = one] : one \in Sample(8) }
        \cup { [ZeroEndOfConflationMessage EXCEPT !.decryptionKey = one] : one \in CheckedDecryptionKey }

(***************************************************************************)
(* Encrypted Payload                                                       *)
(***************************************************************************)

EncryptedPayload ==
    [ encryptedPayloadData : SampleBytes ]

EncodeEncryptedPayload(message) ==
    EncodeUIntBE(Len(message.encryptedPayloadData), 2)
        \o message.encryptedPayloadData

DecodeEncryptedPayload(bytes) ==
    LET encryptedPayloadLength == ReadUIntBE(bytes, 2) IN IF ~encryptedPayloadLength.ok THEN Fail ELSE
    LET encryptedPayloadData == ReadBytes(encryptedPayloadLength.rest, encryptedPayloadLength.value) IN IF ~encryptedPayloadData.ok THEN Fail ELSE
    Ok([ encryptedPayloadData |-> encryptedPayloadData.value ], encryptedPayloadData.rest)

ZeroEncryptedPayload ==
    [ encryptedPayloadData |-> << >> ]

(* Encrypted Payload at zero, then each field in turn at the values it is checked at *)
CheckedEncryptedPayload ==
    { ZeroEncryptedPayload }
        \cup { [ZeroEncryptedPayload EXCEPT !.encryptedPayloadData = one] : one \in SampleBytes }

(***************************************************************************)
(* Encrypted Wrap Message                                                  *)
(***************************************************************************)

EncryptedWrapMessage ==
    [ nonce            : Sample(16),
      encryptionType   : Sample(1),
      conflationId     : Sample(8),
      encryptedPayload : EncryptedPayload ]

EncodeEncryptedWrapMessage(message) ==
    message.nonce
        \o message.encryptionType
        \o message.conflationId
        \o EncodeEncryptedPayload(message.encryptedPayload)

DecodeEncryptedWrapMessage(bytes) ==
    LET nonce == ReadBytes(bytes, 16) IN IF ~nonce.ok THEN Fail ELSE
    LET encryptionType == ReadBytes(nonce.rest, 1) IN IF ~encryptionType.ok THEN Fail ELSE
    LET conflationId == ReadBytes(encryptionType.rest, 8) IN IF ~conflationId.ok THEN Fail ELSE
    LET encryptedPayload == DecodeEncryptedPayload(conflationId.rest) IN IF ~encryptedPayload.ok THEN Fail ELSE
    Ok([ nonce            |-> nonce.value,
         encryptionType   |-> encryptionType.value,
         conflationId     |-> conflationId.value,
         encryptedPayload |-> encryptedPayload.value ], encryptedPayload.rest)

ZeroEncryptedWrapMessage ==
    [ nonce            |-> [i \in 1 .. 16 |-> 0],
      encryptionType   |-> [i \in 1 .. 1 |-> 0],
      conflationId     |-> [i \in 1 .. 8 |-> 0],
      encryptedPayload |-> ZeroEncryptedPayload ]

(* Encrypted Wrap Message at zero, then each field in turn at the values it is checked at *)
CheckedEncryptedWrapMessage ==
    { ZeroEncryptedWrapMessage }
        \cup { [ZeroEncryptedWrapMessage EXCEPT !.nonce = one] : one \in Sample(16) }
        \cup { [ZeroEncryptedWrapMessage EXCEPT !.encryptionType = one] : one \in Sample(1) }
        \cup { [ZeroEncryptedWrapMessage EXCEPT !.conflationId = one] : one \in Sample(8) }
        \cup { [ZeroEncryptedWrapMessage EXCEPT !.encryptedPayload = one] : one \in CheckedEncryptedPayload }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

NegotiateMessageCode == 500  \* 0x1f4
EstablishMessageCode == 501  \* 0x1f5
SessionRejectMessageCode == 502  \* 0x1f6
TerminateMessageCode == 503  \* 0x1f7
HeartbeatMessageCode == 504  \* 0x1f8
TopicMessageCode == 510  \* 0x1fe
ContextMessageCode == 511  \* 0x1ff
FinishedSendingMessageCode == 512  \* 0x200
SecurityDefinitionRequestMessageCode == 2  \* 0x02
MarketDataRequestMessageCode == 3  \* 0x03
MarketDataRequestRejectionMessageCode == 6  \* 0x06
SecurityDefinitionMessageCode == 7  \* 0x07
MarketDataSnapshotFullRefreshMessageCode == 8  \* 0x08
MarketDataIncrementalRefreshMessageCode == 9  \* 0x09
SecurityStatusMessageCode == 10  \* 0x0a
EndOfConflationMessageCode == 11  \* 0x0b
EncryptedWrapMessageCode == 12  \* 0x0c

Payload ==
    [ tag : {NegotiateMessageCode}, body : NegotiateMessage ]
        \cup [ tag : {EstablishMessageCode}, body : EstablishMessage ]
        \cup [ tag : {SessionRejectMessageCode}, body : SessionRejectMessage ]
        \cup [ tag : {TerminateMessageCode}, body : TerminateMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : HeartbeatMessage ]
        \cup [ tag : {TopicMessageCode}, body : TopicMessage ]
        \cup [ tag : {ContextMessageCode}, body : ContextMessage ]
        \cup [ tag : {FinishedSendingMessageCode}, body : FinishedSendingMessage ]
        \cup [ tag : {SecurityDefinitionRequestMessageCode}, body : SecurityDefinitionRequestMessage ]
        \cup [ tag : {MarketDataRequestMessageCode}, body : MarketDataRequestMessage ]
        \cup [ tag : {MarketDataRequestRejectionMessageCode}, body : MarketDataRequestRejectionMessage ]
        \cup [ tag : {SecurityDefinitionMessageCode}, body : SecurityDefinitionMessage ]
        \cup [ tag : {MarketDataSnapshotFullRefreshMessageCode}, body : MarketDataSnapshotFullRefreshMessage ]
        \cup [ tag : {MarketDataIncrementalRefreshMessageCode}, body : MarketDataIncrementalRefreshMessage ]
        \cup [ tag : {SecurityStatusMessageCode}, body : SecurityStatusMessage ]
        \cup [ tag : {EndOfConflationMessageCode}, body : EndOfConflationMessage ]
        \cup [ tag : {EncryptedWrapMessageCode}, body : EncryptedWrapMessage ]

EncodePayload(message) ==
    CASE message.tag = NegotiateMessageCode -> EncodeNegotiateMessage(message.body)
      [] message.tag = EstablishMessageCode -> EncodeEstablishMessage(message.body)
      [] message.tag = SessionRejectMessageCode -> EncodeSessionRejectMessage(message.body)
      [] message.tag = TerminateMessageCode -> EncodeTerminateMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> EncodeHeartbeatMessage(message.body)
      [] message.tag = TopicMessageCode -> EncodeTopicMessage(message.body)
      [] message.tag = ContextMessageCode -> EncodeContextMessage(message.body)
      [] message.tag = FinishedSendingMessageCode -> EncodeFinishedSendingMessage(message.body)
      [] message.tag = SecurityDefinitionRequestMessageCode -> EncodeSecurityDefinitionRequestMessage(message.body)
      [] message.tag = MarketDataRequestMessageCode -> EncodeMarketDataRequestMessage(message.body)
      [] message.tag = MarketDataRequestRejectionMessageCode -> EncodeMarketDataRequestRejectionMessage(message.body)
      [] message.tag = SecurityDefinitionMessageCode -> EncodeSecurityDefinitionMessage(message.body)
      [] message.tag = MarketDataSnapshotFullRefreshMessageCode -> EncodeMarketDataSnapshotFullRefreshMessage(message.body)
      [] message.tag = MarketDataIncrementalRefreshMessageCode -> EncodeMarketDataIncrementalRefreshMessage(message.body)
      [] message.tag = SecurityStatusMessageCode -> EncodeSecurityStatusMessage(message.body)
      [] message.tag = EndOfConflationMessageCode -> EncodeEndOfConflationMessage(message.body)
      [] message.tag = EncryptedWrapMessageCode -> EncodeEncryptedWrapMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = NegotiateMessageCode -> DecodeNegotiateMessage(bytes)
              [] tag = EstablishMessageCode -> DecodeEstablishMessage(bytes)
              [] tag = SessionRejectMessageCode -> DecodeSessionRejectMessage(bytes)
              [] tag = TerminateMessageCode -> DecodeTerminateMessage(bytes)
              [] tag = HeartbeatMessageCode -> DecodeHeartbeatMessage(bytes)
              [] tag = TopicMessageCode -> DecodeTopicMessage(bytes)
              [] tag = ContextMessageCode -> DecodeContextMessage(bytes)
              [] tag = FinishedSendingMessageCode -> DecodeFinishedSendingMessage(bytes)
              [] tag = SecurityDefinitionRequestMessageCode -> DecodeSecurityDefinitionRequestMessage(bytes)
              [] tag = MarketDataRequestMessageCode -> DecodeMarketDataRequestMessage(bytes)
              [] tag = MarketDataRequestRejectionMessageCode -> DecodeMarketDataRequestRejectionMessage(bytes)
              [] tag = SecurityDefinitionMessageCode -> DecodeSecurityDefinitionMessage(bytes)
              [] tag = MarketDataSnapshotFullRefreshMessageCode -> DecodeMarketDataSnapshotFullRefreshMessage(bytes)
              [] tag = MarketDataIncrementalRefreshMessageCode -> DecodeMarketDataIncrementalRefreshMessage(bytes)
              [] tag = SecurityStatusMessageCode -> DecodeSecurityStatusMessage(bytes)
              [] tag = EndOfConflationMessageCode -> DecodeEndOfConflationMessage(bytes)
              [] tag = EncryptedWrapMessageCode -> DecodeEncryptedWrapMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> NegotiateMessageCode, body |-> ZeroNegotiateMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> NegotiateMessageCode, body |-> one] : one \in CheckedNegotiateMessage }
        \cup { [tag |-> EstablishMessageCode, body |-> one] : one \in CheckedEstablishMessage }
        \cup { [tag |-> SessionRejectMessageCode, body |-> one] : one \in CheckedSessionRejectMessage }
        \cup { [tag |-> TerminateMessageCode, body |-> one] : one \in CheckedTerminateMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> one] : one \in CheckedHeartbeatMessage }
        \cup { [tag |-> TopicMessageCode, body |-> one] : one \in CheckedTopicMessage }
        \cup { [tag |-> ContextMessageCode, body |-> one] : one \in CheckedContextMessage }
        \cup { [tag |-> FinishedSendingMessageCode, body |-> one] : one \in CheckedFinishedSendingMessage }
        \cup { [tag |-> SecurityDefinitionRequestMessageCode, body |-> one] : one \in CheckedSecurityDefinitionRequestMessage }
        \cup { [tag |-> MarketDataRequestMessageCode, body |-> one] : one \in CheckedMarketDataRequestMessage }
        \cup { [tag |-> MarketDataRequestRejectionMessageCode, body |-> one] : one \in CheckedMarketDataRequestRejectionMessage }
        \cup { [tag |-> SecurityDefinitionMessageCode, body |-> one] : one \in CheckedSecurityDefinitionMessage }
        \cup { [tag |-> MarketDataSnapshotFullRefreshMessageCode, body |-> one] : one \in CheckedMarketDataSnapshotFullRefreshMessage }
        \cup { [tag |-> MarketDataIncrementalRefreshMessageCode, body |-> one] : one \in CheckedMarketDataIncrementalRefreshMessage }
        \cup { [tag |-> SecurityStatusMessageCode, body |-> one] : one \in CheckedSecurityStatusMessage }
        \cup { [tag |-> EndOfConflationMessageCode, body |-> one] : one \in CheckedEndOfConflationMessage }
        \cup { [tag |-> EncryptedWrapMessageCode, body |-> one] : one \in CheckedEncryptedWrapMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ encodingType     : Sample(2),
      blockLength      : Sample(2),
      schemaId         : Sample(2),
      version          : Sample(2),
      numGroups        : Sample(2),
      numVarDataFields : Sample(2),
      payload          : Payload ]

EncodeMessageBody(message) ==
    message.encodingType
        \o message.blockLength
        \o EncodeUIntBE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o message.numGroups
        \o message.numVarDataFields
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body) + 4, 4) \o body

DecodeMessageBody(bytes) ==
    LET encodingType == ReadBytes(bytes, 2) IN IF ~encodingType.ok THEN Fail ELSE
    LET blockLength == ReadBytes(encodingType.rest, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntBE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET numGroups == ReadBytes(version.rest, 2) IN IF ~numGroups.ok THEN Fail ELSE
    LET numVarDataFields == ReadBytes(numGroups.rest, 2) IN IF ~numVarDataFields.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, numVarDataFields.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ encodingType     |-> encodingType.value,
         blockLength      |-> blockLength.value,
         schemaId         |-> schemaId.value,
         version          |-> version.value,
         numGroups        |-> numGroups.value,
         numVarDataFields |-> numVarDataFields.value,
         payload          |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 4) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ encodingType     |-> [i \in 1 .. 2 |-> 0],
      blockLength      |-> [i \in 1 .. 2 |-> 0],
      schemaId         |-> [i \in 1 .. 2 |-> 0],
      version          |-> [i \in 1 .. 2 |-> 0],
      numGroups        |-> [i \in 1 .. 2 |-> 0],
      numVarDataFields |-> [i \in 1 .. 2 |-> 0],
      payload          |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.encodingType = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.numGroups = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.numVarDataFields = one] : one \in Sample(2) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> NegotiateMessageCode, body |-> ZeroNegotiateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EstablishMessageCode, body |-> ZeroEstablishMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SessionRejectMessageCode, body |-> ZeroSessionRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TerminateMessageCode, body |-> ZeroTerminateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> ZeroHeartbeatMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TopicMessageCode, body |-> ZeroTopicMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ContextMessageCode, body |-> ZeroContextMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FinishedSendingMessageCode, body |-> ZeroFinishedSendingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionRequestMessageCode, body |-> ZeroSecurityDefinitionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataRequestMessageCode, body |-> ZeroMarketDataRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataRequestRejectionMessageCode, body |-> ZeroMarketDataRequestRejectionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> ZeroSecurityDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataSnapshotFullRefreshMessageCode, body |-> ZeroMarketDataSnapshotFullRefreshMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataIncrementalRefreshMessageCode, body |-> ZeroMarketDataIncrementalRefreshMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> ZeroSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfConflationMessageCode, body |-> ZeroEndOfConflationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EncryptedWrapMessageCode, body |-> ZeroEncryptedWrapMessage]] }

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

(* Every Credentials decodes back to what was encoded, and leaves nothing over *)
RoundTripCredentials ==
    \A message \in CheckedCredentials :
        LET read == DecodeCredentials(EncodeCredentials(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Negotiate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNegotiateMessage ==
    \A message \in CheckedNegotiateMessage :
        LET read == DecodeNegotiateMessage(EncodeNegotiateMessage(message))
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

(* Every Reason decodes back to what was encoded, and leaves nothing over *)
RoundTripReason ==
    \A message \in CheckedReason :
        LET read == DecodeReason(EncodeReason(message))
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

(* Every Reason decodes back to what was encoded, and leaves nothing over *)
RoundTripReason2 ==
    \A message \in CheckedReason2 :
        LET read == DecodeReason2(EncodeReason2(message))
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

(* Every Heartbeat Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatMessage ==
    \A message \in CheckedHeartbeatMessage :
        LET read == DecodeHeartbeatMessage(EncodeHeartbeatMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Classification decodes back to what was encoded, and leaves nothing over *)
RoundTripClassification ==
    \A message \in CheckedClassification :
        LET read == DecodeClassification(EncodeClassification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Topic Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTopicMessage ==
    \A message \in CheckedTopicMessage :
        LET read == DecodeTopicMessage(EncodeTopicMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Context Message decodes back to what was encoded, and leaves nothing over *)
RoundTripContextMessage ==
    \A message \in CheckedContextMessage :
        LET read == DecodeContextMessage(EncodeContextMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Finished Sending Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFinishedSendingMessage ==
    \A message \in CheckedFinishedSendingMessage :
        LET read == DecodeFinishedSendingMessage(EncodeFinishedSendingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionRequestMessage ==
    \A message \in CheckedSecurityDefinitionRequestMessage :
        LET read == DecodeSecurityDefinitionRequestMessage(EncodeSecurityDefinitionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Type Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryTypeGroup ==
    \A message \in CheckedMdEntryTypeGroup :
        LET read == DecodeMdEntryTypeGroup(EncodeMdEntryTypeGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Type Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryTypeGroups ==
    \A message \in CheckedMdEntryTypeGroups :
        LET read == DecodeMdEntryTypeGroups(EncodeMdEntryTypeGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Sym Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymGroup ==
    \A message \in CheckedRelatedSymGroup :
        LET read == DecodeRelatedSymGroup(EncodeRelatedSymGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Sym Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymGroups ==
    \A message \in CheckedRelatedSymGroups :
        LET read == DecodeRelatedSymGroups(EncodeRelatedSymGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestMessage ==
    \A message \in CheckedMarketDataRequestMessage :
        LET read == DecodeMarketDataRequestMessage(EncodeMarketDataRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Req Rej Reason decodes back to what was encoded, and leaves nothing over *)
RoundTripMdReqRejReason ==
    \A message \in CheckedMdReqRejReason :
        LET read == DecodeMdReqRejReason(EncodeMdReqRejReason(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request Rejection Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequestRejectionMessage ==
    \A message \in CheckedMarketDataRequestRejectionMessage :
        LET read == DecodeMarketDataRequestRejectionMessage(EncodeMarketDataRequestRejectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rate Precision Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRatePrecisionGroup ==
    \A message \in CheckedRatePrecisionGroup :
        LET read == DecodeRatePrecisionGroup(EncodeRatePrecisionGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rate Precision Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRatePrecisionGroups ==
    \A message \in CheckedRatePrecisionGroups :
        LET read == DecodeRatePrecisionGroups(EncodeRatePrecisionGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sec Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSecAltIdGroup ==
    \A message \in CheckedSecAltIdGroup :
        LET read == DecodeSecAltIdGroup(EncodeSecAltIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sec Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSecAltIdGroups ==
    \A message \in CheckedSecAltIdGroups :
        LET read == DecodeSecAltIdGroups(EncodeSecAltIdGroups(message))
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

(* Every Iceberg Tip Delay Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIcebergTipDelayGroup ==
    \A message \in CheckedIcebergTipDelayGroup :
        LET read == DecodeIcebergTipDelayGroup(EncodeIcebergTipDelayGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Iceberg Tip Delay Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIcebergTipDelayGroups ==
    \A message \in CheckedIcebergTipDelayGroups :
        LET read == DecodeIcebergTipDelayGroups(EncodeIcebergTipDelayGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionMessage ==
    \A message \in CheckedSecurityDefinitionMessage :
        LET read == DecodeSecurityDefinitionMessage(EncodeSecurityDefinitionMessage(message))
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

(* Every Md Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntriesGroup ==
    \A message \in CheckedMdEntriesGroup :
        LET read == DecodeMdEntriesGroup(EncodeMdEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntriesGroups ==
    \A message \in CheckedMdEntriesGroups :
        LET read == DecodeMdEntriesGroups(EncodeMdEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Snapshot Full Refresh Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataSnapshotFullRefreshMessage ==
    \A message \in CheckedMarketDataSnapshotFullRefreshMessage :
        LET read == DecodeMarketDataSnapshotFullRefreshMessage(EncodeMarketDataSnapshotFullRefreshMessage(message))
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

(* Every Md Inc Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncGroup ==
    \A message \in CheckedMdIncGroup :
        LET read == DecodeMdIncGroup(EncodeMdIncGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Inc Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncGroups ==
    \A message \in CheckedMdIncGroups :
        LET read == DecodeMdIncGroups(EncodeMdIncGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Incremental Refresh Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataIncrementalRefreshMessage ==
    \A message \in CheckedMarketDataIncrementalRefreshMessage :
        LET read == DecodeMarketDataIncrementalRefreshMessage(EncodeMarketDataIncrementalRefreshMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusMessage ==
    \A message \in CheckedSecurityStatusMessage :
        LET read == DecodeSecurityStatusMessage(EncodeSecurityStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Decryption Key decodes back to what was encoded, and leaves nothing over *)
RoundTripDecryptionKey ==
    \A message \in CheckedDecryptionKey :
        LET read == DecodeDecryptionKey(EncodeDecryptionKey(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Conflation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfConflationMessage ==
    \A message \in CheckedEndOfConflationMessage :
        LET read == DecodeEndOfConflationMessage(EncodeEndOfConflationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Encrypted Payload decodes back to what was encoded, and leaves nothing over *)
RoundTripEncryptedPayload ==
    \A message \in CheckedEncryptedPayload :
        LET read == DecodeEncryptedPayload(EncodeEncryptedPayload(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Encrypted Wrap Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEncryptedWrapMessage ==
    \A message \in CheckedEncryptedWrapMessage :
        LET read == DecodeEncryptedWrapMessage(EncodeEncryptedWrapMessage(message))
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

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 4)) = Len(bytes) - 0

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

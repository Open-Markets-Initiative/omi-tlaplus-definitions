------------------ MODULE Cme_Globex_Mdp3_v1_9_ClientTcp -------------------
(***************************************************************************)
(* CME Group Market Data Platform 3 v1.9                                   *)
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
(* Client Technical Header: 14 bytes                                       *)
(***************************************************************************)

ClientTechnicalHeader ==
    [ encodingType          : Sample(2),
      messageSequenceNumber : Sample(4),
      tcpSendingTime        : Sample(8) ]

EncodeClientTechnicalHeader(message) ==
    message.encodingType
        \o message.messageSequenceNumber
        \o message.tcpSendingTime

DecodeClientTechnicalHeader(bytes) ==
    LET encodingType == ReadBytes(bytes, 2) IN IF ~encodingType.ok THEN Fail ELSE
    LET messageSequenceNumber == ReadBytes(encodingType.rest, 4) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET tcpSendingTime == ReadBytes(messageSequenceNumber.rest, 8) IN IF ~tcpSendingTime.ok THEN Fail ELSE
    Ok([ encodingType          |-> encodingType.value,
         messageSequenceNumber |-> messageSequenceNumber.value,
         tcpSendingTime        |-> tcpSendingTime.value ], tcpSendingTime.rest)

ZeroClientTechnicalHeader ==
    [ encodingType          |-> [i \in 1 .. 2 |-> 0],
      messageSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      tcpSendingTime        |-> [i \in 1 .. 8 |-> 0] ]

(* Client Technical Header at zero, then each field in turn at the values it is checked at *)
CheckedClientTechnicalHeader ==
    { ZeroClientTechnicalHeader }
        \cup { [ZeroClientTechnicalHeader EXCEPT !.encodingType = one] : one \in Sample(2) }
        \cup { [ZeroClientTechnicalHeader EXCEPT !.messageSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroClientTechnicalHeader EXCEPT !.tcpSendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Negotiate: 78 bytes                                                     *)
(***************************************************************************)

Negotiate ==
    [ hmacSignature    : Sample(32),
      accessKeyId      : Sample(20),
      uuid             : Sample(8),
      requestTimestamp : Sample(8),
      session          : Sample(5),
      firm             : Sample(5) ]

EncodeNegotiate(message) ==
    message.hmacSignature
        \o message.accessKeyId
        \o message.uuid
        \o message.requestTimestamp
        \o message.session
        \o message.firm

DecodeNegotiate(bytes) ==
    LET hmacSignature == ReadBytes(bytes, 32) IN IF ~hmacSignature.ok THEN Fail ELSE
    LET accessKeyId == ReadBytes(hmacSignature.rest, 20) IN IF ~accessKeyId.ok THEN Fail ELSE
    LET uuid == ReadBytes(accessKeyId.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET session == ReadBytes(requestTimestamp.rest, 5) IN IF ~session.ok THEN Fail ELSE
    LET firm == ReadBytes(session.rest, 5) IN IF ~firm.ok THEN Fail ELSE
    Ok([ hmacSignature    |-> hmacSignature.value,
         accessKeyId      |-> accessKeyId.value,
         uuid             |-> uuid.value,
         requestTimestamp |-> requestTimestamp.value,
         session          |-> session.value,
         firm             |-> firm.value ], firm.rest)

ZeroNegotiate ==
    [ hmacSignature    |-> [i \in 1 .. 32 |-> 0],
      accessKeyId      |-> [i \in 1 .. 20 |-> 0],
      uuid             |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      session          |-> [i \in 1 .. 5 |-> 0],
      firm             |-> [i \in 1 .. 5 |-> 0] ]

(* Negotiate at zero, then each field in turn at the values it is checked at *)
CheckedNegotiate ==
    { ZeroNegotiate }
        \cup { [ZeroNegotiate EXCEPT !.hmacSignature = one] : one \in Sample(32) }
        \cup { [ZeroNegotiate EXCEPT !.accessKeyId = one] : one \in Sample(20) }
        \cup { [ZeroNegotiate EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroNegotiate EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroNegotiate EXCEPT !.session = one] : one \in Sample(5) }
        \cup { [ZeroNegotiate EXCEPT !.firm = one] : one \in Sample(5) }

(***************************************************************************)
(* Terminate: 70 bytes                                                     *)
(***************************************************************************)

Terminate ==
    [ reason           : Sample(48),
      uuid             : Sample(8),
      requestTimestamp : Sample(8),
      errorCodes       : Sample(1),
      padding5         : Sample(5) ]

EncodeTerminate(message) ==
    message.reason
        \o message.uuid
        \o message.requestTimestamp
        \o message.errorCodes
        \o message.padding5

DecodeTerminate(bytes) ==
    LET reason == ReadBytes(bytes, 48) IN IF ~reason.ok THEN Fail ELSE
    LET uuid == ReadBytes(reason.rest, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET errorCodes == ReadBytes(requestTimestamp.rest, 1) IN IF ~errorCodes.ok THEN Fail ELSE
    LET padding5 == ReadBytes(errorCodes.rest, 5) IN IF ~padding5.ok THEN Fail ELSE
    Ok([ reason           |-> reason.value,
         uuid             |-> uuid.value,
         requestTimestamp |-> requestTimestamp.value,
         errorCodes       |-> errorCodes.value,
         padding5         |-> padding5.value ], padding5.rest)

ZeroTerminate ==
    [ reason           |-> [i \in 1 .. 48 |-> 0],
      uuid             |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      errorCodes       |-> [i \in 1 .. 1 |-> 0],
      padding5         |-> [i \in 1 .. 5 |-> 0] ]

(* Terminate at zero, then each field in turn at the values it is checked at *)
CheckedTerminate ==
    { ZeroTerminate }
        \cup { [ZeroTerminate EXCEPT !.reason = one] : one \in Sample(48) }
        \cup { [ZeroTerminate EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroTerminate EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTerminate EXCEPT !.errorCodes = one] : one \in Sample(1) }
        \cup { [ZeroTerminate EXCEPT !.padding5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Requested Security Group: 6 bytes                                       *)
(***************************************************************************)

RequestedSecurityGroup ==
    [ securityGroup : Sample(6) ]

EncodeRequestedSecurityGroup(message) ==
    message.securityGroup

DecodeRequestedSecurityGroup(bytes) ==
    LET securityGroup == ReadBytes(bytes, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    Ok([ securityGroup |-> securityGroup.value ], securityGroup.rest)

ZeroRequestedSecurityGroup ==
    [ securityGroup |-> [i \in 1 .. 6 |-> 0] ]

(* Requested Security Group at zero, then each field in turn at the values it is checked at *)
CheckedRequestedSecurityGroup ==
    { ZeroRequestedSecurityGroup }
        \cup { [ZeroRequestedSecurityGroup EXCEPT !.securityGroup = one] : one \in Sample(6) }

(* A run of Requested Security Group, written one after another *)
RECURSIVE EncodeRequestedSecurityGroupList(_)
EncodeRequestedSecurityGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestedSecurityGroup(Head(messages)) \o EncodeRequestedSecurityGroupList(Tail(messages))

(* As many Requested Security Group as the field that counts them says *)
RECURSIVE ReadRequestedSecurityGroupList(_, _)
ReadRequestedSecurityGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestedSecurityGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestedSecurityGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Requested Security Group of each kind, for the lists that carry them *)
OneRequestedSecurityGroup == { ZeroRequestedSecurityGroup }

(***************************************************************************)
(* Requested Security Groups                                               *)
(***************************************************************************)

RequestedSecurityGroups ==
    [ blockLength            : Sample(2),
      requestedSecurityGroup : SampleLists(OneRequestedSecurityGroup) ]

EncodeRequestedSecurityGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.requestedSecurityGroup), 1)
        \o EncodeRequestedSecurityGroupList(message.requestedSecurityGroup)

DecodeRequestedSecurityGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET requestedSecurityGroup == ReadRequestedSecurityGroupList(numInGroup.rest, numInGroup.value) IN IF ~requestedSecurityGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         requestedSecurityGroup |-> requestedSecurityGroup.value ], requestedSecurityGroup.rest)

ZeroRequestedSecurityGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      requestedSecurityGroup |-> << >> ]

(* Requested Security Groups at zero, then each field in turn at the values it is checked at *)
CheckedRequestedSecurityGroups ==
    { ZeroRequestedSecurityGroups }
        \cup { [ZeroRequestedSecurityGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRequestedSecurityGroups EXCEPT !.requestedSecurityGroup = one] : one \in SampleLists(OneRequestedSecurityGroup) }

(***************************************************************************)
(* Related Symbol Group: 4 bytes                                           *)
(***************************************************************************)

RelatedSymbolGroup ==
    [ securityId : Sample(4) ]

EncodeRelatedSymbolGroup(message) ==
    message.securityId

DecodeRelatedSymbolGroup(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    Ok([ securityId |-> securityId.value ], securityId.rest)

ZeroRelatedSymbolGroup ==
    [ securityId |-> [i \in 1 .. 4 |-> 0] ]

(* Related Symbol Group at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymbolGroup ==
    { ZeroRelatedSymbolGroup }
        \cup { [ZeroRelatedSymbolGroup EXCEPT !.securityId = one] : one \in Sample(4) }

(* A run of Related Symbol Group, written one after another *)
RECURSIVE EncodeRelatedSymbolGroupList(_)
EncodeRelatedSymbolGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRelatedSymbolGroup(Head(messages)) \o EncodeRelatedSymbolGroupList(Tail(messages))

(* As many Related Symbol Group as the field that counts them says *)
RECURSIVE ReadRelatedSymbolGroupList(_, _)
ReadRelatedSymbolGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRelatedSymbolGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRelatedSymbolGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Related Symbol Group of each kind, for the lists that carry them *)
OneRelatedSymbolGroup == { ZeroRelatedSymbolGroup }

(***************************************************************************)
(* Related Symbol Groups                                                   *)
(***************************************************************************)

RelatedSymbolGroups ==
    [ blockLength        : Sample(2),
      relatedSymbolGroup : SampleLists(OneRelatedSymbolGroup) ]

EncodeRelatedSymbolGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.relatedSymbolGroup), 1)
        \o EncodeRelatedSymbolGroupList(message.relatedSymbolGroup)

DecodeRelatedSymbolGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET relatedSymbolGroup == ReadRelatedSymbolGroupList(numInGroup.rest, numInGroup.value) IN IF ~relatedSymbolGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         relatedSymbolGroup |-> relatedSymbolGroup.value ], relatedSymbolGroup.rest)

ZeroRelatedSymbolGroups ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      relatedSymbolGroup |-> << >> ]

(* Related Symbol Groups at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymbolGroups ==
    { ZeroRelatedSymbolGroups }
        \cup { [ZeroRelatedSymbolGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRelatedSymbolGroups EXCEPT !.relatedSymbolGroup = one] : one \in SampleLists(OneRelatedSymbolGroup) }

(***************************************************************************)
(* Market Data Request                                                     *)
(***************************************************************************)

MarketDataRequest ==
    [ mdReqId                 : Sample(4),
      subscriptionReqType     : Sample(1),
      requestedSecurityGroups : RequestedSecurityGroups,
      relatedSymbolGroups     : RelatedSymbolGroups ]

EncodeMarketDataRequest(message) ==
    message.mdReqId
        \o message.subscriptionReqType
        \o EncodeRequestedSecurityGroups(message.requestedSecurityGroups)
        \o EncodeRelatedSymbolGroups(message.relatedSymbolGroups)

DecodeMarketDataRequest(bytes) ==
    LET mdReqId == ReadBytes(bytes, 4) IN IF ~mdReqId.ok THEN Fail ELSE
    LET subscriptionReqType == ReadBytes(mdReqId.rest, 1) IN IF ~subscriptionReqType.ok THEN Fail ELSE
    LET requestedSecurityGroups == DecodeRequestedSecurityGroups(subscriptionReqType.rest) IN IF ~requestedSecurityGroups.ok THEN Fail ELSE
    LET relatedSymbolGroups == DecodeRelatedSymbolGroups(requestedSecurityGroups.rest) IN IF ~relatedSymbolGroups.ok THEN Fail ELSE
    Ok([ mdReqId                 |-> mdReqId.value,
         subscriptionReqType     |-> subscriptionReqType.value,
         requestedSecurityGroups |-> requestedSecurityGroups.value,
         relatedSymbolGroups     |-> relatedSymbolGroups.value ], relatedSymbolGroups.rest)

ZeroMarketDataRequest ==
    [ mdReqId                 |-> [i \in 1 .. 4 |-> 0],
      subscriptionReqType     |-> [i \in 1 .. 1 |-> 0],
      requestedSecurityGroups |-> ZeroRequestedSecurityGroups,
      relatedSymbolGroups     |-> ZeroRelatedSymbolGroups ]

(* Market Data Request at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataRequest ==
    { ZeroMarketDataRequest }
        \cup { [ZeroMarketDataRequest EXCEPT !.mdReqId = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataRequest EXCEPT !.subscriptionReqType = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataRequest EXCEPT !.requestedSecurityGroups = one] : one \in CheckedRequestedSecurityGroups }
        \cup { [ZeroMarketDataRequest EXCEPT !.relatedSymbolGroups = one] : one \in CheckedRelatedSymbolGroups }

(***************************************************************************)
(* Requested Security Group: 6 bytes                                       *)
(***************************************************************************)

RequestedSecurityGroup2 ==
    [ securityGroup : Sample(6) ]

EncodeRequestedSecurityGroup2(message) ==
    message.securityGroup

DecodeRequestedSecurityGroup2(bytes) ==
    LET securityGroup == ReadBytes(bytes, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    Ok([ securityGroup |-> securityGroup.value ], securityGroup.rest)

ZeroRequestedSecurityGroup2 ==
    [ securityGroup |-> [i \in 1 .. 6 |-> 0] ]

(* Requested Security Group at zero, then each field in turn at the values it is checked at *)
CheckedRequestedSecurityGroup2 ==
    { ZeroRequestedSecurityGroup2 }
        \cup { [ZeroRequestedSecurityGroup2 EXCEPT !.securityGroup = one] : one \in Sample(6) }

(* A run of Requested Security Group, written one after another *)
RECURSIVE EncodeRequestedSecurityGroup2List(_)
EncodeRequestedSecurityGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestedSecurityGroup2(Head(messages)) \o EncodeRequestedSecurityGroup2List(Tail(messages))

(* As many Requested Security Group as the field that counts them says *)
RECURSIVE ReadRequestedSecurityGroup2List(_, _)
ReadRequestedSecurityGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestedSecurityGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestedSecurityGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Requested Security Group of each kind, for the lists that carry them *)
OneRequestedSecurityGroup2 == { ZeroRequestedSecurityGroup2 }

(***************************************************************************)
(* Requested Security Groups                                               *)
(***************************************************************************)

RequestedSecurityGroups2 ==
    [ blockLength            : Sample(2),
      requestedSecurityGroup : SampleLists(OneRequestedSecurityGroup2) ]

EncodeRequestedSecurityGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.requestedSecurityGroup), 1)
        \o EncodeRequestedSecurityGroup2List(message.requestedSecurityGroup)

DecodeRequestedSecurityGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET requestedSecurityGroup == ReadRequestedSecurityGroup2List(numInGroup.rest, numInGroup.value) IN IF ~requestedSecurityGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         requestedSecurityGroup |-> requestedSecurityGroup.value ], requestedSecurityGroup.rest)

ZeroRequestedSecurityGroups2 ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      requestedSecurityGroup |-> << >> ]

(* Requested Security Groups at zero, then each field in turn at the values it is checked at *)
CheckedRequestedSecurityGroups2 ==
    { ZeroRequestedSecurityGroups2 }
        \cup { [ZeroRequestedSecurityGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRequestedSecurityGroups2 EXCEPT !.requestedSecurityGroup = one] : one \in SampleLists(OneRequestedSecurityGroup2) }

(***************************************************************************)
(* Related Symbol Group: 4 bytes                                           *)
(***************************************************************************)

RelatedSymbolGroup2 ==
    [ securityId : Sample(4) ]

EncodeRelatedSymbolGroup2(message) ==
    message.securityId

DecodeRelatedSymbolGroup2(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    Ok([ securityId |-> securityId.value ], securityId.rest)

ZeroRelatedSymbolGroup2 ==
    [ securityId |-> [i \in 1 .. 4 |-> 0] ]

(* Related Symbol Group at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymbolGroup2 ==
    { ZeroRelatedSymbolGroup2 }
        \cup { [ZeroRelatedSymbolGroup2 EXCEPT !.securityId = one] : one \in Sample(4) }

(* A run of Related Symbol Group, written one after another *)
RECURSIVE EncodeRelatedSymbolGroup2List(_)
EncodeRelatedSymbolGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRelatedSymbolGroup2(Head(messages)) \o EncodeRelatedSymbolGroup2List(Tail(messages))

(* As many Related Symbol Group as the field that counts them says *)
RECURSIVE ReadRelatedSymbolGroup2List(_, _)
ReadRelatedSymbolGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRelatedSymbolGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRelatedSymbolGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Related Symbol Group of each kind, for the lists that carry them *)
OneRelatedSymbolGroup2 == { ZeroRelatedSymbolGroup2 }

(***************************************************************************)
(* Related Symbol Groups                                                   *)
(***************************************************************************)

RelatedSymbolGroups2 ==
    [ blockLength        : Sample(2),
      relatedSymbolGroup : SampleLists(OneRelatedSymbolGroup2) ]

EncodeRelatedSymbolGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.relatedSymbolGroup), 1)
        \o EncodeRelatedSymbolGroup2List(message.relatedSymbolGroup)

DecodeRelatedSymbolGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET relatedSymbolGroup == ReadRelatedSymbolGroup2List(numInGroup.rest, numInGroup.value) IN IF ~relatedSymbolGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         relatedSymbolGroup |-> relatedSymbolGroup.value ], relatedSymbolGroup.rest)

ZeroRelatedSymbolGroups2 ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      relatedSymbolGroup |-> << >> ]

(* Related Symbol Groups at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymbolGroups2 ==
    { ZeroRelatedSymbolGroups2 }
        \cup { [ZeroRelatedSymbolGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRelatedSymbolGroups2 EXCEPT !.relatedSymbolGroup = one] : one \in SampleLists(OneRelatedSymbolGroup2) }

(***************************************************************************)
(* Security List Request                                                   *)
(***************************************************************************)

SecurityListRequest ==
    [ mdReqId                 : Sample(4),
      subscriptionReqType     : Sample(1),
      requestedSecurityGroups : RequestedSecurityGroups2,
      relatedSymbolGroups     : RelatedSymbolGroups2 ]

EncodeSecurityListRequest(message) ==
    message.mdReqId
        \o message.subscriptionReqType
        \o EncodeRequestedSecurityGroups2(message.requestedSecurityGroups)
        \o EncodeRelatedSymbolGroups2(message.relatedSymbolGroups)

DecodeSecurityListRequest(bytes) ==
    LET mdReqId == ReadBytes(bytes, 4) IN IF ~mdReqId.ok THEN Fail ELSE
    LET subscriptionReqType == ReadBytes(mdReqId.rest, 1) IN IF ~subscriptionReqType.ok THEN Fail ELSE
    LET requestedSecurityGroups == DecodeRequestedSecurityGroups2(subscriptionReqType.rest) IN IF ~requestedSecurityGroups.ok THEN Fail ELSE
    LET relatedSymbolGroups == DecodeRelatedSymbolGroups2(requestedSecurityGroups.rest) IN IF ~relatedSymbolGroups.ok THEN Fail ELSE
    Ok([ mdReqId                 |-> mdReqId.value,
         subscriptionReqType     |-> subscriptionReqType.value,
         requestedSecurityGroups |-> requestedSecurityGroups.value,
         relatedSymbolGroups     |-> relatedSymbolGroups.value ], relatedSymbolGroups.rest)

ZeroSecurityListRequest ==
    [ mdReqId                 |-> [i \in 1 .. 4 |-> 0],
      subscriptionReqType     |-> [i \in 1 .. 1 |-> 0],
      requestedSecurityGroups |-> ZeroRequestedSecurityGroups2,
      relatedSymbolGroups     |-> ZeroRelatedSymbolGroups2 ]

(* Security List Request at zero, then each field in turn at the values it is checked at *)
CheckedSecurityListRequest ==
    { ZeroSecurityListRequest }
        \cup { [ZeroSecurityListRequest EXCEPT !.mdReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityListRequest EXCEPT !.subscriptionReqType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityListRequest EXCEPT !.requestedSecurityGroups = one] : one \in CheckedRequestedSecurityGroups2 }
        \cup { [ZeroSecurityListRequest EXCEPT !.relatedSymbolGroups = one] : one \in CheckedRelatedSymbolGroups2 }

(***************************************************************************)
(* Requested Security Group: 6 bytes                                       *)
(***************************************************************************)

RequestedSecurityGroup3 ==
    [ securityGroup : Sample(6) ]

EncodeRequestedSecurityGroup3(message) ==
    message.securityGroup

DecodeRequestedSecurityGroup3(bytes) ==
    LET securityGroup == ReadBytes(bytes, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    Ok([ securityGroup |-> securityGroup.value ], securityGroup.rest)

ZeroRequestedSecurityGroup3 ==
    [ securityGroup |-> [i \in 1 .. 6 |-> 0] ]

(* Requested Security Group at zero, then each field in turn at the values it is checked at *)
CheckedRequestedSecurityGroup3 ==
    { ZeroRequestedSecurityGroup3 }
        \cup { [ZeroRequestedSecurityGroup3 EXCEPT !.securityGroup = one] : one \in Sample(6) }

(* A run of Requested Security Group, written one after another *)
RECURSIVE EncodeRequestedSecurityGroup3List(_)
EncodeRequestedSecurityGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestedSecurityGroup3(Head(messages)) \o EncodeRequestedSecurityGroup3List(Tail(messages))

(* As many Requested Security Group as the field that counts them says *)
RECURSIVE ReadRequestedSecurityGroup3List(_, _)
ReadRequestedSecurityGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestedSecurityGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestedSecurityGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Requested Security Group of each kind, for the lists that carry them *)
OneRequestedSecurityGroup3 == { ZeroRequestedSecurityGroup3 }

(***************************************************************************)
(* Requested Security Groups                                               *)
(***************************************************************************)

RequestedSecurityGroups3 ==
    [ blockLength            : Sample(2),
      requestedSecurityGroup : SampleLists(OneRequestedSecurityGroup3) ]

EncodeRequestedSecurityGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.requestedSecurityGroup), 1)
        \o EncodeRequestedSecurityGroup3List(message.requestedSecurityGroup)

DecodeRequestedSecurityGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET requestedSecurityGroup == ReadRequestedSecurityGroup3List(numInGroup.rest, numInGroup.value) IN IF ~requestedSecurityGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         requestedSecurityGroup |-> requestedSecurityGroup.value ], requestedSecurityGroup.rest)

ZeroRequestedSecurityGroups3 ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      requestedSecurityGroup |-> << >> ]

(* Requested Security Groups at zero, then each field in turn at the values it is checked at *)
CheckedRequestedSecurityGroups3 ==
    { ZeroRequestedSecurityGroups3 }
        \cup { [ZeroRequestedSecurityGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRequestedSecurityGroups3 EXCEPT !.requestedSecurityGroup = one] : one \in SampleLists(OneRequestedSecurityGroup3) }

(***************************************************************************)
(* Related Symbol Group: 4 bytes                                           *)
(***************************************************************************)

RelatedSymbolGroup3 ==
    [ securityId : Sample(4) ]

EncodeRelatedSymbolGroup3(message) ==
    message.securityId

DecodeRelatedSymbolGroup3(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    Ok([ securityId |-> securityId.value ], securityId.rest)

ZeroRelatedSymbolGroup3 ==
    [ securityId |-> [i \in 1 .. 4 |-> 0] ]

(* Related Symbol Group at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymbolGroup3 ==
    { ZeroRelatedSymbolGroup3 }
        \cup { [ZeroRelatedSymbolGroup3 EXCEPT !.securityId = one] : one \in Sample(4) }

(* A run of Related Symbol Group, written one after another *)
RECURSIVE EncodeRelatedSymbolGroup3List(_)
EncodeRelatedSymbolGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRelatedSymbolGroup3(Head(messages)) \o EncodeRelatedSymbolGroup3List(Tail(messages))

(* As many Related Symbol Group as the field that counts them says *)
RECURSIVE ReadRelatedSymbolGroup3List(_, _)
ReadRelatedSymbolGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRelatedSymbolGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRelatedSymbolGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Related Symbol Group of each kind, for the lists that carry them *)
OneRelatedSymbolGroup3 == { ZeroRelatedSymbolGroup3 }

(***************************************************************************)
(* Related Symbol Groups                                                   *)
(***************************************************************************)

RelatedSymbolGroups3 ==
    [ blockLength        : Sample(2),
      relatedSymbolGroup : SampleLists(OneRelatedSymbolGroup3) ]

EncodeRelatedSymbolGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.relatedSymbolGroup), 1)
        \o EncodeRelatedSymbolGroup3List(message.relatedSymbolGroup)

DecodeRelatedSymbolGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET relatedSymbolGroup == ReadRelatedSymbolGroup3List(numInGroup.rest, numInGroup.value) IN IF ~relatedSymbolGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         relatedSymbolGroup |-> relatedSymbolGroup.value ], relatedSymbolGroup.rest)

ZeroRelatedSymbolGroups3 ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      relatedSymbolGroup |-> << >> ]

(* Related Symbol Groups at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymbolGroups3 ==
    { ZeroRelatedSymbolGroups3 }
        \cup { [ZeroRelatedSymbolGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRelatedSymbolGroups3 EXCEPT !.relatedSymbolGroup = one] : one \in SampleLists(OneRelatedSymbolGroup3) }

(***************************************************************************)
(* Security Status Request                                                 *)
(***************************************************************************)

SecurityStatusRequest ==
    [ mdReqId                 : Sample(4),
      subscriptionReqType     : Sample(1),
      requestedSecurityGroups : RequestedSecurityGroups3,
      relatedSymbolGroups     : RelatedSymbolGroups3 ]

EncodeSecurityStatusRequest(message) ==
    message.mdReqId
        \o message.subscriptionReqType
        \o EncodeRequestedSecurityGroups3(message.requestedSecurityGroups)
        \o EncodeRelatedSymbolGroups3(message.relatedSymbolGroups)

DecodeSecurityStatusRequest(bytes) ==
    LET mdReqId == ReadBytes(bytes, 4) IN IF ~mdReqId.ok THEN Fail ELSE
    LET subscriptionReqType == ReadBytes(mdReqId.rest, 1) IN IF ~subscriptionReqType.ok THEN Fail ELSE
    LET requestedSecurityGroups == DecodeRequestedSecurityGroups3(subscriptionReqType.rest) IN IF ~requestedSecurityGroups.ok THEN Fail ELSE
    LET relatedSymbolGroups == DecodeRelatedSymbolGroups3(requestedSecurityGroups.rest) IN IF ~relatedSymbolGroups.ok THEN Fail ELSE
    Ok([ mdReqId                 |-> mdReqId.value,
         subscriptionReqType     |-> subscriptionReqType.value,
         requestedSecurityGroups |-> requestedSecurityGroups.value,
         relatedSymbolGroups     |-> relatedSymbolGroups.value ], relatedSymbolGroups.rest)

ZeroSecurityStatusRequest ==
    [ mdReqId                 |-> [i \in 1 .. 4 |-> 0],
      subscriptionReqType     |-> [i \in 1 .. 1 |-> 0],
      requestedSecurityGroups |-> ZeroRequestedSecurityGroups3,
      relatedSymbolGroups     |-> ZeroRelatedSymbolGroups3 ]

(* Security Status Request at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusRequest ==
    { ZeroSecurityStatusRequest }
        \cup { [ZeroSecurityStatusRequest EXCEPT !.mdReqId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusRequest EXCEPT !.subscriptionReqType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusRequest EXCEPT !.requestedSecurityGroups = one] : one \in CheckedRequestedSecurityGroups3 }
        \cup { [ZeroSecurityStatusRequest EXCEPT !.relatedSymbolGroups = one] : one \in CheckedRelatedSymbolGroups3 }

(***************************************************************************)
(* Client Payload, selected by Template Id                                 *)
(***************************************************************************)

NegotiateCode == 200  \* 0xc8
TerminateCode == 203  \* 0xcb
MarketDataRequestCode == 205  \* 0xcd
SecurityListRequestCode == 208  \* 0xd0
SecurityStatusRequestCode == 209  \* 0xd1
SubscriberHeartbeatCode == 210  \* 0xd2

ClientPayload ==
    [ tag : {NegotiateCode}, body : Negotiate ]
        \cup [ tag : {TerminateCode}, body : Terminate ]
        \cup [ tag : {MarketDataRequestCode}, body : MarketDataRequest ]
        \cup [ tag : {SecurityListRequestCode}, body : SecurityListRequest ]
        \cup [ tag : {SecurityStatusRequestCode}, body : SecurityStatusRequest ]
        \cup [ tag : {SubscriberHeartbeatCode}, body : {[empty |-> 0]} ]

EncodeClientPayload(message) ==
    CASE message.tag = NegotiateCode -> EncodeNegotiate(message.body)
      [] message.tag = TerminateCode -> EncodeTerminate(message.body)
      [] message.tag = MarketDataRequestCode -> EncodeMarketDataRequest(message.body)
      [] message.tag = SecurityListRequestCode -> EncodeSecurityListRequest(message.body)
      [] message.tag = SecurityStatusRequestCode -> EncodeSecurityStatusRequest(message.body)
      [] message.tag = SubscriberHeartbeatCode -> << >>

DecodeClientPayload(tag, bytes) ==
    LET read ==
            CASE tag = NegotiateCode -> DecodeNegotiate(bytes)
              [] tag = TerminateCode -> DecodeTerminate(bytes)
              [] tag = MarketDataRequestCode -> DecodeMarketDataRequest(bytes)
              [] tag = SecurityListRequestCode -> DecodeSecurityListRequest(bytes)
              [] tag = SecurityStatusRequestCode -> DecodeSecurityStatusRequest(bytes)
              [] tag = SubscriberHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> NegotiateCode, body |-> ZeroNegotiate]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> NegotiateCode, body |-> one] : one \in CheckedNegotiate }
        \cup { [tag |-> TerminateCode, body |-> one] : one \in CheckedTerminate }
        \cup { [tag |-> MarketDataRequestCode, body |-> one] : one \in CheckedMarketDataRequest }
        \cup { [tag |-> SecurityListRequestCode, body |-> one] : one \in CheckedSecurityListRequest }
        \cup { [tag |-> SecurityStatusRequestCode, body |-> one] : one \in CheckedSecurityStatusRequest }
        \cup { [tag |-> SubscriberHeartbeatCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Client Tcp Frame, framed by Message Size                                *)
(***************************************************************************)

ClientTcpFrame ==
    [ clientTechnicalHeader : ClientTechnicalHeader,
      blockLength           : Sample(2),
      schemaId              : Sample(2),
      version               : Sample(2),
      clientPayload         : ClientPayload ]

EncodeClientTcpFrameBody(message) ==
    message.blockLength
        \o EncodeUIntLE(message.clientPayload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodeClientPayload(message.clientPayload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeClientTcpFrame(message) ==
    LET body == EncodeClientTcpFrameBody(message)
    IN  EncodeClientTechnicalHeader(message.clientTechnicalHeader) \o EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeClientTcpFrame(bytes) ==
    LET clientTechnicalHeader == DecodeClientTechnicalHeader(bytes) IN IF ~clientTechnicalHeader.ok THEN Fail ELSE
    LET length == ReadUIntLE(clientTechnicalHeader.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET blockLength == ReadBytes(framed, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(templateId.value, version.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    IF clientPayload.rest # << >> THEN Fail ELSE
    Ok([ clientTechnicalHeader |-> clientTechnicalHeader.value,
         blockLength           |-> blockLength.value,
         schemaId              |-> schemaId.value,
         version               |-> version.value,
         clientPayload         |-> clientPayload.value ], beyond)

ZeroClientTcpFrame ==
    [ clientTechnicalHeader |-> ZeroClientTechnicalHeader,
      blockLength           |-> [i \in 1 .. 2 |-> 0],
      schemaId              |-> [i \in 1 .. 2 |-> 0],
      version               |-> [i \in 1 .. 2 |-> 0],
      clientPayload         |-> ZeroClientPayload ]

(* Client Tcp Frame at zero, then each field in turn at the values it is checked at *)
CheckedClientTcpFrame ==
    { ZeroClientTcpFrame }
        \cup { [ZeroClientTcpFrame EXCEPT !.clientTechnicalHeader = one] : one \in CheckedClientTechnicalHeader }
        \cup { [ZeroClientTcpFrame EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroClientTcpFrame EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroClientTcpFrame EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroClientTcpFrame EXCEPT !.clientPayload = one] : one \in CheckedClientPayload }

(* A run of Client Tcp Frame, written one after another *)
RECURSIVE EncodeClientTcpFrameList(_)
EncodeClientTcpFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeClientTcpFrame(Head(messages)) \o EncodeClientTcpFrameList(Tail(messages))

(* As many Client Tcp Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadClientTcpFrameAll(_)
ReadClientTcpFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeClientTcpFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadClientTcpFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Client Tcp Frame of each kind, for the lists that carry them *)
OneClientTcpFrame ==
    { [ZeroClientTcpFrame EXCEPT !.clientPayload = [tag |-> NegotiateCode, body |-> ZeroNegotiate]],
      [ZeroClientTcpFrame EXCEPT !.clientPayload = [tag |-> TerminateCode, body |-> ZeroTerminate]],
      [ZeroClientTcpFrame EXCEPT !.clientPayload = [tag |-> MarketDataRequestCode, body |-> ZeroMarketDataRequest]],
      [ZeroClientTcpFrame EXCEPT !.clientPayload = [tag |-> SecurityListRequestCode, body |-> ZeroSecurityListRequest]],
      [ZeroClientTcpFrame EXCEPT !.clientPayload = [tag |-> SecurityStatusRequestCode, body |-> ZeroSecurityStatusRequest]],
      [ZeroClientTcpFrame EXCEPT !.clientPayload = [tag |-> SubscriberHeartbeatCode, body |-> [empty |-> 0]]] }

(***************************************************************************)
(* Client Tcp Packet                                                       *)
(***************************************************************************)

ClientTcpPacket ==
    [ clientTcpFrame : SampleLists(OneClientTcpFrame) ]

EncodeClientTcpPacket(message) ==
    EncodeClientTcpFrameList(message.clientTcpFrame)

DecodeClientTcpPacket(bytes) ==
    LET clientTcpFrame == ReadClientTcpFrameAll(bytes) IN IF ~clientTcpFrame.ok THEN Fail ELSE
    Ok([ clientTcpFrame |-> clientTcpFrame.value ], clientTcpFrame.rest)

ZeroClientTcpPacket ==
    [ clientTcpFrame |-> << >> ]

(* Client Tcp Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientTcpPacket ==
    { ZeroClientTcpPacket }
        \cup { [ZeroClientTcpPacket EXCEPT !.clientTcpFrame = one] : one \in SampleLists(OneClientTcpFrame) }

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

(* Every Client Technical Header decodes back to what was encoded, and leaves nothing over *)
RoundTripClientTechnicalHeader ==
    \A message \in CheckedClientTechnicalHeader :
        LET read == DecodeClientTechnicalHeader(EncodeClientTechnicalHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Negotiate decodes back to what was encoded, and leaves nothing over *)
RoundTripNegotiate ==
    \A message \in CheckedNegotiate :
        LET read == DecodeNegotiate(EncodeNegotiate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Terminate decodes back to what was encoded, and leaves nothing over *)
RoundTripTerminate ==
    \A message \in CheckedTerminate :
        LET read == DecodeTerminate(EncodeTerminate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Requested Security Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestedSecurityGroup ==
    \A message \in CheckedRequestedSecurityGroup :
        LET read == DecodeRequestedSecurityGroup(EncodeRequestedSecurityGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Requested Security Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestedSecurityGroups ==
    \A message \in CheckedRequestedSecurityGroups :
        LET read == DecodeRequestedSecurityGroups(EncodeRequestedSecurityGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Symbol Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymbolGroup ==
    \A message \in CheckedRelatedSymbolGroup :
        LET read == DecodeRelatedSymbolGroup(EncodeRelatedSymbolGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Symbol Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymbolGroups ==
    \A message \in CheckedRelatedSymbolGroups :
        LET read == DecodeRelatedSymbolGroups(EncodeRelatedSymbolGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Request decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataRequest ==
    \A message \in CheckedMarketDataRequest :
        LET read == DecodeMarketDataRequest(EncodeMarketDataRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Requested Security Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestedSecurityGroup2 ==
    \A message \in CheckedRequestedSecurityGroup2 :
        LET read == DecodeRequestedSecurityGroup2(EncodeRequestedSecurityGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Requested Security Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestedSecurityGroups2 ==
    \A message \in CheckedRequestedSecurityGroups2 :
        LET read == DecodeRequestedSecurityGroups2(EncodeRequestedSecurityGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Symbol Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymbolGroup2 ==
    \A message \in CheckedRelatedSymbolGroup2 :
        LET read == DecodeRelatedSymbolGroup2(EncodeRelatedSymbolGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Symbol Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymbolGroups2 ==
    \A message \in CheckedRelatedSymbolGroups2 :
        LET read == DecodeRelatedSymbolGroups2(EncodeRelatedSymbolGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security List Request decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityListRequest ==
    \A message \in CheckedSecurityListRequest :
        LET read == DecodeSecurityListRequest(EncodeSecurityListRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Requested Security Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestedSecurityGroup3 ==
    \A message \in CheckedRequestedSecurityGroup3 :
        LET read == DecodeRequestedSecurityGroup3(EncodeRequestedSecurityGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Requested Security Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestedSecurityGroups3 ==
    \A message \in CheckedRequestedSecurityGroups3 :
        LET read == DecodeRequestedSecurityGroups3(EncodeRequestedSecurityGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Symbol Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymbolGroup3 ==
    \A message \in CheckedRelatedSymbolGroup3 :
        LET read == DecodeRelatedSymbolGroup3(EncodeRelatedSymbolGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Related Symbol Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRelatedSymbolGroups3 ==
    \A message \in CheckedRelatedSymbolGroups3 :
        LET read == DecodeRelatedSymbolGroups3(EncodeRelatedSymbolGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Request decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusRequest ==
    \A message \in CheckedSecurityStatusRequest :
        LET read == DecodeSecurityStatusRequest(EncodeSecurityStatusRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Tcp Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripClientTcpFrame ==
    \A message \in CheckedClientTcpFrame :
        LET read == DecodeClientTcpFrame(EncodeClientTcpFrame(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Tcp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripClientTcpPacket ==
    \A message \in CheckedClientTcpPacket :
        LET read == DecodeClientTcpPacket(EncodeClientTcpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Client Payload is selected by the Template Id it is written under *)
SelectsClientPayload ==
    \A message \in CheckedClientPayload :
        LET sent == EncodeClientPayload(message)
            read == DecodeClientPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Size is written from the bytes it frames *)
FramesClientTcpFrame ==
    \A message \in CheckedClientTcpFrame :
        LET bytes == EncodeClientTcpFrame(message)
        IN  DecodeUIntLE(SubSeq(bytes, 15, 16)) = Len(bytes) - 14

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

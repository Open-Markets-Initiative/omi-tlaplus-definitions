-------------------- MODULE Eurex_T7_Edci_v15_0_Client ---------------------
(***************************************************************************)
(* Eurex Exchange Extended Derivatives Clearing Interface v15.0            *)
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
(* Note: Heartbeat fills what is left of the frame Body Len states, which  *)
(* is what it is read from.                                                *)
(*                                                                         *)
(* Note: Logon Request fills what is left of the frame Body Len states,    *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Logout Request fills what is left of the frame Body Len states,   *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Retransmit Request fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Trading Action Request fills what is left of the frame Body Len   *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Login Request fills what is left of the frame Body Len       *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Logout Request fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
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
(* Heartbeat: 2 bytes                                                      *)
(***************************************************************************)

Heartbeat ==
    [ pad2 : Sample(2) ]

EncodeHeartbeat(message) ==
    message.pad2

DecodeHeartbeat(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    Ok([ pad2 |-> pad2.value ], pad2.rest)

ZeroHeartbeat ==
    [ pad2 |-> [i \in 1 .. 2 |-> 0] ]

(* Heartbeat at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeat ==
    { ZeroHeartbeat }
        \cup { [ZeroHeartbeat EXCEPT !.pad2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp ==
    { ZeroRequestHeaderComp }
        \cup { [ZeroRequestHeaderComp EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon Request: 82 bytes                                                 *)
(***************************************************************************)

LogonRequest ==
    [ pad2                 : Sample(2),
      requestHeaderComp    : RequestHeaderComp,
      heartBtInt           : Sample(4),
      partyIdSessionId     : Sample(4),
      defaultCstmApplVerId : Sample(30),
      password             : Sample(32),
      pad2v2               : Sample(2) ]

EncodeLogonRequest(message) ==
    message.pad2
        \o EncodeRequestHeaderComp(message.requestHeaderComp)
        \o message.heartBtInt
        \o message.partyIdSessionId
        \o message.defaultCstmApplVerId
        \o message.password
        \o message.pad2v2

DecodeLogonRequest(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(requestHeaderComp.rest, 4) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(heartBtInt.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET defaultCstmApplVerId == ReadBytes(partyIdSessionId.rest, 30) IN IF ~defaultCstmApplVerId.ok THEN Fail ELSE
    LET password == ReadBytes(defaultCstmApplVerId.rest, 32) IN IF ~password.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(password.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    Ok([ pad2                 |-> pad2.value,
         requestHeaderComp    |-> requestHeaderComp.value,
         heartBtInt           |-> heartBtInt.value,
         partyIdSessionId     |-> partyIdSessionId.value,
         defaultCstmApplVerId |-> defaultCstmApplVerId.value,
         password             |-> password.value,
         pad2v2               |-> pad2v2.value ], pad2v2.rest)

ZeroLogonRequest ==
    [ pad2                 |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp    |-> ZeroRequestHeaderComp,
      heartBtInt           |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId     |-> [i \in 1 .. 4 |-> 0],
      defaultCstmApplVerId |-> [i \in 1 .. 30 |-> 0],
      password             |-> [i \in 1 .. 32 |-> 0],
      pad2v2               |-> [i \in 1 .. 2 |-> 0] ]

(* Logon Request at zero, then each field in turn at the values it is checked at *)
CheckedLogonRequest ==
    { ZeroLogonRequest }
        \cup { [ZeroLogonRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogonRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp }
        \cup { [ZeroLogonRequest EXCEPT !.heartBtInt = one] : one \in Sample(4) }
        \cup { [ZeroLogonRequest EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroLogonRequest EXCEPT !.defaultCstmApplVerId = one] : one \in Sample(30) }
        \cup { [ZeroLogonRequest EXCEPT !.password = one] : one \in Sample(32) }
        \cup { [ZeroLogonRequest EXCEPT !.pad2v2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp2 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp2(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp2(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp2 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp2 ==
    { ZeroRequestHeaderComp2 }
        \cup { [ZeroRequestHeaderComp2 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp2 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Logout Request: 10 bytes                                                *)
(***************************************************************************)

LogoutRequest ==
    [ pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp2 ]

EncodeLogoutRequest(message) ==
    message.pad2
        \o EncodeRequestHeaderComp2(message.requestHeaderComp)

DecodeLogoutRequest(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp2(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    Ok([ pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value ], requestHeaderComp.rest)

ZeroLogoutRequest ==
    [ pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp2 ]

(* Logout Request at zero, then each field in turn at the values it is checked at *)
CheckedLogoutRequest ==
    { ZeroLogoutRequest }
        \cup { [ZeroLogoutRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogoutRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp2 }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp3 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp3(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp3(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp3 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp3 ==
    { ZeroRequestHeaderComp3 }
        \cup { [ZeroRequestHeaderComp3 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp3 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmit Request: 34 bytes                                            *)
(***************************************************************************)

RetransmitRequest ==
    [ pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp3,
      applBegSeqNum     : Sample(8),
      applEndSeqNum     : Sample(8),
      partyIdGroup      : Sample(4),
      partitionId       : Sample(2),
      refApplId         : Sample(1),
      pad1              : Sample(1) ]

EncodeRetransmitRequest(message) ==
    message.pad2
        \o EncodeRequestHeaderComp3(message.requestHeaderComp)
        \o message.applBegSeqNum
        \o message.applEndSeqNum
        \o message.partyIdGroup
        \o message.partitionId
        \o message.refApplId
        \o message.pad1

DecodeRetransmitRequest(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp3(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET applBegSeqNum == ReadBytes(requestHeaderComp.rest, 8) IN IF ~applBegSeqNum.ok THEN Fail ELSE
    LET applEndSeqNum == ReadBytes(applBegSeqNum.rest, 8) IN IF ~applEndSeqNum.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(applEndSeqNum.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET refApplId == ReadBytes(partitionId.rest, 1) IN IF ~refApplId.ok THEN Fail ELSE
    LET pad1 == ReadBytes(refApplId.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         applBegSeqNum     |-> applBegSeqNum.value,
         applEndSeqNum     |-> applEndSeqNum.value,
         partyIdGroup      |-> partyIdGroup.value,
         partitionId       |-> partitionId.value,
         refApplId         |-> refApplId.value,
         pad1              |-> pad1.value ], pad1.rest)

ZeroRetransmitRequest ==
    [ pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp3,
      applBegSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applEndSeqNum     |-> [i \in 1 .. 8 |-> 0],
      partyIdGroup      |-> [i \in 1 .. 4 |-> 0],
      partitionId       |-> [i \in 1 .. 2 |-> 0],
      refApplId         |-> [i \in 1 .. 1 |-> 0],
      pad1              |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmit Request at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitRequest ==
    { ZeroRetransmitRequest }
        \cup { [ZeroRetransmitRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp3 }
        \cup { [ZeroRetransmitRequest EXCEPT !.applBegSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequest EXCEPT !.applEndSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequest EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRetransmitRequest EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitRequest EXCEPT !.refApplId = one] : one \in Sample(1) }
        \cup { [ZeroRetransmitRequest EXCEPT !.pad1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp4 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp4(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp4(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp4 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp4 ==
    { ZeroRequestHeaderComp4 }
        \cup { [ZeroRequestHeaderComp4 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp4 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* Trading Action Request: 26 bytes                                        *)
(***************************************************************************)

TradingActionRequest ==
    [ pad2                       : Sample(2),
      requestHeaderComp          : RequestHeaderComp4,
      riskLimitPlatform          : Sample(1),
      orderDeletionInstruction   : Sample(1),
      partyActionType            : Sample(1),
      pad1                       : Sample(1),
      partyIdExecutingUnit       : Sample(4),
      targetPartyIdExecutingUnit : Sample(4),
      pad4                       : Sample(4) ]

EncodeTradingActionRequest(message) ==
    message.pad2
        \o EncodeRequestHeaderComp4(message.requestHeaderComp)
        \o message.riskLimitPlatform
        \o message.orderDeletionInstruction
        \o message.partyActionType
        \o message.pad1
        \o message.partyIdExecutingUnit
        \o message.targetPartyIdExecutingUnit
        \o message.pad4

DecodeTradingActionRequest(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp4(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET riskLimitPlatform == ReadBytes(requestHeaderComp.rest, 1) IN IF ~riskLimitPlatform.ok THEN Fail ELSE
    LET orderDeletionInstruction == ReadBytes(riskLimitPlatform.rest, 1) IN IF ~orderDeletionInstruction.ok THEN Fail ELSE
    LET partyActionType == ReadBytes(orderDeletionInstruction.rest, 1) IN IF ~partyActionType.ok THEN Fail ELSE
    LET pad1 == ReadBytes(partyActionType.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(pad1.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET targetPartyIdExecutingUnit == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~targetPartyIdExecutingUnit.ok THEN Fail ELSE
    LET pad4 == ReadBytes(targetPartyIdExecutingUnit.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ pad2                       |-> pad2.value,
         requestHeaderComp          |-> requestHeaderComp.value,
         riskLimitPlatform          |-> riskLimitPlatform.value,
         orderDeletionInstruction   |-> orderDeletionInstruction.value,
         partyActionType            |-> partyActionType.value,
         pad1                       |-> pad1.value,
         partyIdExecutingUnit       |-> partyIdExecutingUnit.value,
         targetPartyIdExecutingUnit |-> targetPartyIdExecutingUnit.value,
         pad4                       |-> pad4.value ], pad4.rest)

ZeroTradingActionRequest ==
    [ pad2                       |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp          |-> ZeroRequestHeaderComp4,
      riskLimitPlatform          |-> [i \in 1 .. 1 |-> 0],
      orderDeletionInstruction   |-> [i \in 1 .. 1 |-> 0],
      partyActionType            |-> [i \in 1 .. 1 |-> 0],
      pad1                       |-> [i \in 1 .. 1 |-> 0],
      partyIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      pad4                       |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Action Request at zero, then each field in turn at the values it is checked at *)
CheckedTradingActionRequest ==
    { ZeroTradingActionRequest }
        \cup { [ZeroTradingActionRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTradingActionRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp4 }
        \cup { [ZeroTradingActionRequest EXCEPT !.riskLimitPlatform = one] : one \in Sample(1) }
        \cup { [ZeroTradingActionRequest EXCEPT !.orderDeletionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroTradingActionRequest EXCEPT !.partyActionType = one] : one \in Sample(1) }
        \cup { [ZeroTradingActionRequest EXCEPT !.pad1 = one] : one \in Sample(1) }
        \cup { [ZeroTradingActionRequest EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroTradingActionRequest EXCEPT !.targetPartyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroTradingActionRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp5 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp5(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp5(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp5 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp5 ==
    { ZeroRequestHeaderComp5 }
        \cup { [ZeroRequestHeaderComp5 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp5 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* User Login Request: 50 bytes                                            *)
(***************************************************************************)

UserLoginRequest ==
    [ pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp5,
      username          : Sample(4),
      password          : Sample(32),
      pad4              : Sample(4) ]

EncodeUserLoginRequest(message) ==
    message.pad2
        \o EncodeRequestHeaderComp5(message.requestHeaderComp)
        \o message.username
        \o message.password
        \o message.pad4

DecodeUserLoginRequest(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp5(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET username == ReadBytes(requestHeaderComp.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET password == ReadBytes(username.rest, 32) IN IF ~password.ok THEN Fail ELSE
    LET pad4 == ReadBytes(password.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         username          |-> username.value,
         password          |-> password.value,
         pad4              |-> pad4.value ], pad4.rest)

ZeroUserLoginRequest ==
    [ pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp5,
      username          |-> [i \in 1 .. 4 |-> 0],
      password          |-> [i \in 1 .. 32 |-> 0],
      pad4              |-> [i \in 1 .. 4 |-> 0] ]

(* User Login Request at zero, then each field in turn at the values it is checked at *)
CheckedUserLoginRequest ==
    { ZeroUserLoginRequest }
        \cup { [ZeroUserLoginRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLoginRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp5 }
        \cup { [ZeroUserLoginRequest EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroUserLoginRequest EXCEPT !.password = one] : one \in Sample(32) }
        \cup { [ZeroUserLoginRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Request Header Comp: 8 bytes                                            *)
(***************************************************************************)

RequestHeaderComp6 ==
    [ msgSeqNum   : Sample(4),
      senderSubId : Sample(4) ]

EncodeRequestHeaderComp6(message) ==
    message.msgSeqNum
        \o message.senderSubId

DecodeRequestHeaderComp6(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET senderSubId == ReadBytes(msgSeqNum.rest, 4) IN IF ~senderSubId.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         senderSubId |-> senderSubId.value ], senderSubId.rest)

ZeroRequestHeaderComp6 ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      senderSubId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRequestHeaderComp6 ==
    { ZeroRequestHeaderComp6 }
        \cup { [ZeroRequestHeaderComp6 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestHeaderComp6 EXCEPT !.senderSubId = one] : one \in Sample(4) }

(***************************************************************************)
(* User Logout Request: 18 bytes                                           *)
(***************************************************************************)

UserLogoutRequest ==
    [ pad2              : Sample(2),
      requestHeaderComp : RequestHeaderComp6,
      username          : Sample(4),
      pad4              : Sample(4) ]

EncodeUserLogoutRequest(message) ==
    message.pad2
        \o EncodeRequestHeaderComp6(message.requestHeaderComp)
        \o message.username
        \o message.pad4

DecodeUserLogoutRequest(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET requestHeaderComp == DecodeRequestHeaderComp6(pad2.rest) IN IF ~requestHeaderComp.ok THEN Fail ELSE
    LET username == ReadBytes(requestHeaderComp.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET pad4 == ReadBytes(username.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ pad2              |-> pad2.value,
         requestHeaderComp |-> requestHeaderComp.value,
         username          |-> username.value,
         pad4              |-> pad4.value ], pad4.rest)

ZeroUserLogoutRequest ==
    [ pad2              |-> [i \in 1 .. 2 |-> 0],
      requestHeaderComp |-> ZeroRequestHeaderComp6,
      username          |-> [i \in 1 .. 4 |-> 0],
      pad4              |-> [i \in 1 .. 4 |-> 0] ]

(* User Logout Request at zero, then each field in turn at the values it is checked at *)
CheckedUserLogoutRequest ==
    { ZeroUserLogoutRequest }
        \cup { [ZeroUserLogoutRequest EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLogoutRequest EXCEPT !.requestHeaderComp = one] : one \in CheckedRequestHeaderComp6 }
        \cup { [ZeroUserLogoutRequest EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroUserLogoutRequest EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Client Payload, selected by Template Id                                 *)
(***************************************************************************)

HeartbeatCode == 10011  \* 0x271b
LogonRequestCode == 10000  \* 0x2710
LogoutRequestCode == 10002  \* 0x2712
RetransmitRequestCode == 10008  \* 0x2718
TradingActionRequestCode == 10908  \* 0x2a9c
UserLoginRequestCode == 10018  \* 0x2722
UserLogoutRequestCode == 10029  \* 0x272d

ClientPayload ==
    [ tag : {HeartbeatCode}, body : Heartbeat ]
        \cup [ tag : {LogonRequestCode}, body : LogonRequest ]
        \cup [ tag : {LogoutRequestCode}, body : LogoutRequest ]
        \cup [ tag : {RetransmitRequestCode}, body : RetransmitRequest ]
        \cup [ tag : {TradingActionRequestCode}, body : TradingActionRequest ]
        \cup [ tag : {UserLoginRequestCode}, body : UserLoginRequest ]
        \cup [ tag : {UserLogoutRequestCode}, body : UserLogoutRequest ]

EncodeClientPayload(message) ==
    CASE message.tag = HeartbeatCode -> EncodeHeartbeat(message.body)
      [] message.tag = LogonRequestCode -> EncodeLogonRequest(message.body)
      [] message.tag = LogoutRequestCode -> EncodeLogoutRequest(message.body)
      [] message.tag = RetransmitRequestCode -> EncodeRetransmitRequest(message.body)
      [] message.tag = TradingActionRequestCode -> EncodeTradingActionRequest(message.body)
      [] message.tag = UserLoginRequestCode -> EncodeUserLoginRequest(message.body)
      [] message.tag = UserLogoutRequestCode -> EncodeUserLogoutRequest(message.body)

DecodeClientPayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatCode -> DecodeHeartbeat(bytes)
              [] tag = LogonRequestCode -> DecodeLogonRequest(bytes)
              [] tag = LogoutRequestCode -> DecodeLogoutRequest(bytes)
              [] tag = RetransmitRequestCode -> DecodeRetransmitRequest(bytes)
              [] tag = TradingActionRequestCode -> DecodeTradingActionRequest(bytes)
              [] tag = UserLoginRequestCode -> DecodeUserLoginRequest(bytes)
              [] tag = UserLogoutRequestCode -> DecodeUserLogoutRequest(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> HeartbeatCode, body |-> ZeroHeartbeat]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> HeartbeatCode, body |-> one] : one \in CheckedHeartbeat }
        \cup { [tag |-> LogonRequestCode, body |-> one] : one \in CheckedLogonRequest }
        \cup { [tag |-> LogoutRequestCode, body |-> one] : one \in CheckedLogoutRequest }
        \cup { [tag |-> RetransmitRequestCode, body |-> one] : one \in CheckedRetransmitRequest }
        \cup { [tag |-> TradingActionRequestCode, body |-> one] : one \in CheckedTradingActionRequest }
        \cup { [tag |-> UserLoginRequestCode, body |-> one] : one \in CheckedUserLoginRequest }
        \cup { [tag |-> UserLogoutRequestCode, body |-> one] : one \in CheckedUserLogoutRequest }

(***************************************************************************)
(* Client Message, framed by Body Len                                      *)
(***************************************************************************)

ClientMessage ==
    [ clientPayload : ClientPayload ]

EncodeClientMessageBody(message) ==
    EncodeUIntLE(message.clientPayload.tag, 2)
        \o EncodeClientPayload(message.clientPayload)

(* Body Len counts the bytes it frames, so it is written from them *)
EncodeClientMessage(message) ==
    LET body == EncodeClientMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 4, 4) \o body

DecodeClientMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(templateId.value, templateId.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    Ok([ clientPayload |-> clientPayload.value ], clientPayload.rest)

DecodeClientMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 4) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeClientMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroClientMessage ==
    [ clientPayload |-> ZeroClientPayload ]

(* Client Message at zero, then each field in turn at the values it is checked at *)
CheckedClientMessage ==
    { ZeroClientMessage }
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
    { [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> HeartbeatCode, body |-> ZeroHeartbeat]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> LogonRequestCode, body |-> ZeroLogonRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> LogoutRequestCode, body |-> ZeroLogoutRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> RetransmitRequestCode, body |-> ZeroRetransmitRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> TradingActionRequestCode, body |-> ZeroTradingActionRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> UserLoginRequestCode, body |-> ZeroUserLoginRequest]],
      [ZeroClientMessage EXCEPT !.clientPayload = [tag |-> UserLogoutRequestCode, body |-> ZeroUserLogoutRequest]] }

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

(* Every Heartbeat decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeat ==
    \A message \in CheckedHeartbeat :
        LET read == DecodeHeartbeat(EncodeHeartbeat(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp ==
    \A message \in CheckedRequestHeaderComp :
        LET read == DecodeRequestHeaderComp(EncodeRequestHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Request decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonRequest ==
    \A message \in CheckedLogonRequest :
        LET read == DecodeLogonRequest(EncodeLogonRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp2 ==
    \A message \in CheckedRequestHeaderComp2 :
        LET read == DecodeRequestHeaderComp2(EncodeRequestHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Request decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutRequest ==
    \A message \in CheckedLogoutRequest :
        LET read == DecodeLogoutRequest(EncodeLogoutRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp3 ==
    \A message \in CheckedRequestHeaderComp3 :
        LET read == DecodeRequestHeaderComp3(EncodeRequestHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Request decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitRequest ==
    \A message \in CheckedRetransmitRequest :
        LET read == DecodeRetransmitRequest(EncodeRetransmitRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp4 ==
    \A message \in CheckedRequestHeaderComp4 :
        LET read == DecodeRequestHeaderComp4(EncodeRequestHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Action Request decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingActionRequest ==
    \A message \in CheckedTradingActionRequest :
        LET read == DecodeTradingActionRequest(EncodeTradingActionRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp5 ==
    \A message \in CheckedRequestHeaderComp5 :
        LET read == DecodeRequestHeaderComp5(EncodeRequestHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Login Request decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLoginRequest ==
    \A message \in CheckedUserLoginRequest :
        LET read == DecodeUserLoginRequest(EncodeUserLoginRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestHeaderComp6 ==
    \A message \in CheckedRequestHeaderComp6 :
        LET read == DecodeRequestHeaderComp6(EncodeRequestHeaderComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Logout Request decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLogoutRequest ==
    \A message \in CheckedUserLogoutRequest :
        LET read == DecodeUserLogoutRequest(EncodeUserLogoutRequest(message))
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

(* Body Len is written from the bytes it frames *)
FramesClientMessage ==
    \A message \in CheckedClientMessage :
        LET bytes == EncodeClientMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 4)) = Len(bytes) - 0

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

(* Heartbeat laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeat ==
    << [ value |-> [ pad2 |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Heartbeat writes every byte where the model places it, and reads it from there *)
LayoutHeartbeat ==
    \A at \in DOMAIN LaidHeartbeat :
        LET laid == LaidHeartbeat[at]
            read == DecodeHeartbeat(laid.sent)
        IN  /\ EncodeHeartbeat(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp ==
    \A at \in DOMAIN LaidRequestHeaderComp :
        LET laid == LaidRequestHeaderComp[at]
            read == DecodeRequestHeaderComp(laid.sent)
        IN  /\ EncodeRequestHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Request laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonRequest ==
    << [ value |-> [ pad2                 |-> Placed(1, 2),
                     requestHeaderComp    |-> LaidRequestHeaderComp[1].value,
                     heartBtInt           |-> Placed(11, 4),
                     partyIdSessionId     |-> Placed(15, 4),
                     defaultCstmApplVerId |-> Placed(19, 30),
                     password             |-> Placed(49, 32),
                     pad2v2               |-> Placed(81, 2) ],
         sent  |-> Placed(1, 2) \o LaidRequestHeaderComp[1].sent \o Placed(11, 72) ] >>

(* Logon Request writes every byte where the model places it, and reads it from there *)
LayoutLogonRequest ==
    \A at \in DOMAIN LaidLogonRequest :
        LET laid == LaidLogonRequest[at]
            read == DecodeLogonRequest(laid.sent)
        IN  /\ EncodeLogonRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp2 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp2 ==
    \A at \in DOMAIN LaidRequestHeaderComp2 :
        LET laid == LaidRequestHeaderComp2[at]
            read == DecodeRequestHeaderComp2(laid.sent)
        IN  /\ EncodeRequestHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Request laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutRequest ==
    << [ value |-> [ pad2              |-> Placed(1, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp2[1].value ],
         sent  |-> Placed(1, 2) \o LaidRequestHeaderComp2[1].sent ] >>

(* Logout Request writes every byte where the model places it, and reads it from there *)
LayoutLogoutRequest ==
    \A at \in DOMAIN LaidLogoutRequest :
        LET laid == LaidLogoutRequest[at]
            read == DecodeLogoutRequest(laid.sent)
        IN  /\ EncodeLogoutRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp3 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp3 ==
    \A at \in DOMAIN LaidRequestHeaderComp3 :
        LET laid == LaidRequestHeaderComp3[at]
            read == DecodeRequestHeaderComp3(laid.sent)
        IN  /\ EncodeRequestHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Request laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitRequest ==
    << [ value |-> [ pad2              |-> Placed(1, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp3[1].value,
                     applBegSeqNum     |-> Placed(11, 8),
                     applEndSeqNum     |-> Placed(19, 8),
                     partyIdGroup      |-> Placed(27, 4),
                     partitionId       |-> Placed(31, 2),
                     refApplId         |-> Placed(33, 1),
                     pad1              |-> Placed(34, 1) ],
         sent  |-> Placed(1, 2) \o LaidRequestHeaderComp3[1].sent \o Placed(11, 24) ] >>

(* Retransmit Request writes every byte where the model places it, and reads it from there *)
LayoutRetransmitRequest ==
    \A at \in DOMAIN LaidRetransmitRequest :
        LET laid == LaidRetransmitRequest[at]
            read == DecodeRetransmitRequest(laid.sent)
        IN  /\ EncodeRetransmitRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp4 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp4 ==
    \A at \in DOMAIN LaidRequestHeaderComp4 :
        LET laid == LaidRequestHeaderComp4[at]
            read == DecodeRequestHeaderComp4(laid.sent)
        IN  /\ EncodeRequestHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Action Request laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingActionRequest ==
    << [ value |-> [ pad2                       |-> Placed(1, 2),
                     requestHeaderComp          |-> LaidRequestHeaderComp4[1].value,
                     riskLimitPlatform          |-> Placed(11, 1),
                     orderDeletionInstruction   |-> Placed(12, 1),
                     partyActionType            |-> Placed(13, 1),
                     pad1                       |-> Placed(14, 1),
                     partyIdExecutingUnit       |-> Placed(15, 4),
                     targetPartyIdExecutingUnit |-> Placed(19, 4),
                     pad4                       |-> Placed(23, 4) ],
         sent  |-> Placed(1, 2) \o LaidRequestHeaderComp4[1].sent \o Placed(11, 16) ] >>

(* Trading Action Request writes every byte where the model places it, and reads it from there *)
LayoutTradingActionRequest ==
    \A at \in DOMAIN LaidTradingActionRequest :
        LET laid == LaidTradingActionRequest[at]
            read == DecodeTradingActionRequest(laid.sent)
        IN  /\ EncodeTradingActionRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp5 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp5 ==
    \A at \in DOMAIN LaidRequestHeaderComp5 :
        LET laid == LaidRequestHeaderComp5[at]
            read == DecodeRequestHeaderComp5(laid.sent)
        IN  /\ EncodeRequestHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Login Request laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLoginRequest ==
    << [ value |-> [ pad2              |-> Placed(1, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp5[1].value,
                     username          |-> Placed(11, 4),
                     password          |-> Placed(15, 32),
                     pad4              |-> Placed(47, 4) ],
         sent  |-> Placed(1, 2) \o LaidRequestHeaderComp5[1].sent \o Placed(11, 40) ] >>

(* User Login Request writes every byte where the model places it, and reads it from there *)
LayoutUserLoginRequest ==
    \A at \in DOMAIN LaidUserLoginRequest :
        LET laid == LaidUserLoginRequest[at]
            read == DecodeUserLoginRequest(laid.sent)
        IN  /\ EncodeUserLoginRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestHeaderComp6 ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     senderSubId |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Request Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRequestHeaderComp6 ==
    \A at \in DOMAIN LaidRequestHeaderComp6 :
        LET laid == LaidRequestHeaderComp6[at]
            read == DecodeRequestHeaderComp6(laid.sent)
        IN  /\ EncodeRequestHeaderComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Logout Request laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLogoutRequest ==
    << [ value |-> [ pad2              |-> Placed(1, 2),
                     requestHeaderComp |-> LaidRequestHeaderComp6[1].value,
                     username          |-> Placed(11, 4),
                     pad4              |-> Placed(15, 4) ],
         sent  |-> Placed(1, 2) \o LaidRequestHeaderComp6[1].sent \o Placed(11, 8) ] >>

(* User Logout Request writes every byte where the model places it, and reads it from there *)
LayoutUserLogoutRequest ==
    \A at \in DOMAIN LaidUserLogoutRequest :
        LET laid == LaidUserLogoutRequest[at]
            read == DecodeUserLogoutRequest(laid.sent)
        IN  /\ EncodeUserLogoutRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientMessage ==
    << [ value |-> [ clientPayload |-> [tag |-> HeartbeatCode, body |-> LaidHeartbeat[1].value] ],
         sent  |-> <<8, 0, 0, 0, 27, 39>> \o LaidHeartbeat[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> LogonRequestCode, body |-> LaidLogonRequest[1].value] ],
         sent  |-> <<88, 0, 0, 0, 16, 39>> \o LaidLogonRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> LogoutRequestCode, body |-> LaidLogoutRequest[1].value] ],
         sent  |-> <<16, 0, 0, 0, 18, 39>> \o LaidLogoutRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> RetransmitRequestCode, body |-> LaidRetransmitRequest[1].value] ],
         sent  |-> <<40, 0, 0, 0, 24, 39>> \o LaidRetransmitRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> TradingActionRequestCode, body |-> LaidTradingActionRequest[1].value] ],
         sent  |-> <<32, 0, 0, 0, 156, 42>> \o LaidTradingActionRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> UserLoginRequestCode, body |-> LaidUserLoginRequest[1].value] ],
         sent  |-> <<56, 0, 0, 0, 34, 39>> \o LaidUserLoginRequest[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> UserLogoutRequestCode, body |-> LaidUserLogoutRequest[1].value] ],
         sent  |-> <<24, 0, 0, 0, 45, 39>> \o LaidUserLogoutRequest[1].sent ] >>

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

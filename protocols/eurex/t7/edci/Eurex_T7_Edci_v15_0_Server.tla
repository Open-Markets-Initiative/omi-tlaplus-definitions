-------------------- MODULE Eurex_T7_Edci_v15_0_Server ---------------------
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
(* Note: Cross Request Notification fills what is left of the frame Body   *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Delete Order Broadcast fills what is left of the frame Body Len   *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Enter Clip Request Notification fills what is left of the frame   *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Alignment Padding pads to a 8 byte boundary: it is read as the    *)
(* bytes left to the end of the frame, and the frame's length is trusted   *)
(* to keep that boundary.                                                  *)
(*                                                                         *)
(* Note: Forced Logout Notification fills what is left of the frame Body   *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Heartbeat Notification fills what is left of the frame Body Len   *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Legal Notification Broadcast fills what is left of the frame Body *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Logon Response fills what is left of the frame Body Len states,   *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Logout Response fills what is left of the frame Body Len states,  *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Order Exec Report Broadcast fills what is left of the frame Body  *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Order Reject Notification fills what is left of the frame Body    *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Partition List Notification fills what is left of the frame Body  *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Party Action Report fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Party Entitlements Update Report fills what is left of the frame  *)
(* Body Len states, which is what it is read from.                         *)
(*                                                                         *)
(* Note: Reject fills what is left of the frame Body Len states, which is  *)
(* what it is read from.                                                   *)
(*                                                                         *)
(* Note: Retransmit Response fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Rfq Notification fills what is left of the frame Body Len states, *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Risk Notification Broadcast fills what is left of the frame Body  *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Service Availability Market Broadcast fills what is left of the   *)
(* frame Body Len states, which is what it is read from.                   *)
(*                                                                         *)
(* Note: Session List Notification fills what is left of the frame Body    *)
(* Len states, which is what it is read from.                              *)
(*                                                                         *)
(* Note: Session Status Broadcast fills what is left of the frame Body Len *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: Status Broadcast fills what is left of the frame Body Len states, *)
(* which is what it is read from.                                          *)
(*                                                                         *)
(* Note: Trading Action Response fills what is left of the frame Body Len  *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Login Response fills what is left of the frame Body Len      *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: User Logout Response fills what is left of the frame Body Len     *)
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
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp ==
    { ZeroRbcHeaderComp }
        \cup { [ZeroRbcHeaderComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Cross Request Notification: 74 bytes                                    *)
(***************************************************************************)

CrossRequestNotification ==
    [ pad2                   : Sample(2),
      rbcHeaderComp          : RbcHeaderComp,
      securityId             : Sample(8),
      orderQty               : Sample(8),
      execId                 : Sample(8),
      marketSegmentId        : Sample(4),
      partyIdSessionId       : Sample(4),
      partyIdExecutingTrader : Sample(4),
      pad4                   : Sample(4) ]

EncodeCrossRequestNotification(message) ==
    message.pad2
        \o EncodeRbcHeaderComp(message.rbcHeaderComp)
        \o message.securityId
        \o message.orderQty
        \o message.execId
        \o message.marketSegmentId
        \o message.partyIdSessionId
        \o message.partyIdExecutingTrader
        \o message.pad4

DecodeCrossRequestNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET execId == ReadBytes(orderQty.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(execId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(partyIdSessionId.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET pad4 == ReadBytes(partyIdExecutingTrader.rest, 4) IN IF ~pad4.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         rbcHeaderComp          |-> rbcHeaderComp.value,
         securityId             |-> securityId.value,
         orderQty               |-> orderQty.value,
         execId                 |-> execId.value,
         marketSegmentId        |-> marketSegmentId.value,
         partyIdSessionId       |-> partyIdSessionId.value,
         partyIdExecutingTrader |-> partyIdExecutingTrader.value,
         pad4                   |-> pad4.value ], pad4.rest)

ZeroCrossRequestNotification ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp          |-> ZeroRbcHeaderComp,
      securityId             |-> [i \in 1 .. 8 |-> 0],
      orderQty               |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId       |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      pad4                   |-> [i \in 1 .. 4 |-> 0] ]

(* Cross Request Notification at zero, then each field in turn at the values it is checked at *)
CheckedCrossRequestNotification ==
    { ZeroCrossRequestNotification }
        \cup { [ZeroCrossRequestNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroCrossRequestNotification EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp }
        \cup { [ZeroCrossRequestNotification EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestNotification EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestNotification EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestNotification EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroCrossRequestNotification EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroCrossRequestNotification EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroCrossRequestNotification EXCEPT !.pad4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp2 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp2(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp2(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp2 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp2 ==
    { ZeroRbcHeaderComp2 }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp2 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Affected Ord Grp Comp: 88 bytes                                         *)
(***************************************************************************)

AffectedOrdGrpComp ==
    [ affectedOrderId        : Sample(8),
      affectedClOrdId        : Sample(8),
      affectedOrigClOrdId    : Sample(8),
      securityId             : Sample(8),
      partyIdSessionId       : Sample(4),
      partyIdExecutingTrader : Sample(4),
      ordStatus              : Sample(1),
      execType               : Sample(1),
      affectedFixClOrdId     : Sample(20),
      affectedFixOrigClOrdId : Sample(20),
      pad6                   : Sample(6) ]

EncodeAffectedOrdGrpComp(message) ==
    message.affectedOrderId
        \o message.affectedClOrdId
        \o message.affectedOrigClOrdId
        \o message.securityId
        \o message.partyIdSessionId
        \o message.partyIdExecutingTrader
        \o message.ordStatus
        \o message.execType
        \o message.affectedFixClOrdId
        \o message.affectedFixOrigClOrdId
        \o message.pad6

DecodeAffectedOrdGrpComp(bytes) ==
    LET affectedOrderId == ReadBytes(bytes, 8) IN IF ~affectedOrderId.ok THEN Fail ELSE
    LET affectedClOrdId == ReadBytes(affectedOrderId.rest, 8) IN IF ~affectedClOrdId.ok THEN Fail ELSE
    LET affectedOrigClOrdId == ReadBytes(affectedClOrdId.rest, 8) IN IF ~affectedOrigClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(affectedOrigClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(securityId.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(partyIdSessionId.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(partyIdExecutingTrader.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET affectedFixClOrdId == ReadBytes(execType.rest, 20) IN IF ~affectedFixClOrdId.ok THEN Fail ELSE
    LET affectedFixOrigClOrdId == ReadBytes(affectedFixClOrdId.rest, 20) IN IF ~affectedFixOrigClOrdId.ok THEN Fail ELSE
    LET pad6 == ReadBytes(affectedFixOrigClOrdId.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ affectedOrderId        |-> affectedOrderId.value,
         affectedClOrdId        |-> affectedClOrdId.value,
         affectedOrigClOrdId    |-> affectedOrigClOrdId.value,
         securityId             |-> securityId.value,
         partyIdSessionId       |-> partyIdSessionId.value,
         partyIdExecutingTrader |-> partyIdExecutingTrader.value,
         ordStatus              |-> ordStatus.value,
         execType               |-> execType.value,
         affectedFixClOrdId     |-> affectedFixClOrdId.value,
         affectedFixOrigClOrdId |-> affectedFixOrigClOrdId.value,
         pad6                   |-> pad6.value ], pad6.rest)

ZeroAffectedOrdGrpComp ==
    [ affectedOrderId        |-> [i \in 1 .. 8 |-> 0],
      affectedClOrdId        |-> [i \in 1 .. 8 |-> 0],
      affectedOrigClOrdId    |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 8 |-> 0],
      partyIdSessionId       |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      ordStatus              |-> [i \in 1 .. 1 |-> 0],
      execType               |-> [i \in 1 .. 1 |-> 0],
      affectedFixClOrdId     |-> [i \in 1 .. 20 |-> 0],
      affectedFixOrigClOrdId |-> [i \in 1 .. 20 |-> 0],
      pad6                   |-> [i \in 1 .. 6 |-> 0] ]

(* Affected Ord Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedAffectedOrdGrpComp ==
    { ZeroAffectedOrdGrpComp }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.affectedOrderId = one] : one \in Sample(8) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.affectedClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.affectedOrigClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.affectedFixClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.affectedFixOrigClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroAffectedOrdGrpComp EXCEPT !.pad6 = one] : one \in Sample(6) }

(* A run of Affected Ord Grp Comp, written one after another *)
RECURSIVE EncodeAffectedOrdGrpCompList(_)
EncodeAffectedOrdGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAffectedOrdGrpComp(Head(messages)) \o EncodeAffectedOrdGrpCompList(Tail(messages))

(* As many Affected Ord Grp Comp as the field that counts them says *)
RECURSIVE ReadAffectedOrdGrpCompList(_, _)
ReadAffectedOrdGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAffectedOrdGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAffectedOrdGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Affected Ord Grp Comp of each kind, for the lists that carry them *)
OneAffectedOrdGrpComp == { ZeroAffectedOrdGrpComp }

(***************************************************************************)
(* Delete Order Broadcast                                                  *)
(***************************************************************************)

DeleteOrderBroadcast ==
    [ pad2               : Sample(2),
      rbcHeaderComp      : RbcHeaderComp2,
      execId             : Sample(8),
      marketSegmentId    : Sample(4),
      pad2v2             : Sample(2),
      affectedOrdGrpComp : SampleLists(OneAffectedOrdGrpComp) ]

EncodeDeleteOrderBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp2(message.rbcHeaderComp)
        \o message.execId
        \o message.marketSegmentId
        \o EncodeUIntLE(Len(message.affectedOrdGrpComp), 2)
        \o message.pad2v2
        \o EncodeAffectedOrdGrpCompList(message.affectedOrdGrpComp)

DecodeDeleteOrderBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp2(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET execId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(execId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET noAffectedOrders == ReadUIntLE(marketSegmentId.rest, 2) IN IF ~noAffectedOrders.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(noAffectedOrders.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    LET affectedOrdGrpComp == ReadAffectedOrdGrpCompList(pad2v2.rest, noAffectedOrders.value) IN IF ~affectedOrdGrpComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         rbcHeaderComp      |-> rbcHeaderComp.value,
         execId             |-> execId.value,
         marketSegmentId    |-> marketSegmentId.value,
         pad2v2             |-> pad2v2.value,
         affectedOrdGrpComp |-> affectedOrdGrpComp.value ], affectedOrdGrpComp.rest)

ZeroDeleteOrderBroadcast ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp      |-> ZeroRbcHeaderComp2,
      execId             |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId    |-> [i \in 1 .. 4 |-> 0],
      pad2v2             |-> [i \in 1 .. 2 |-> 0],
      affectedOrdGrpComp |-> << >> ]

(* Delete Order Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderBroadcast ==
    { ZeroDeleteOrderBroadcast }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp2 }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.pad2v2 = one] : one \in Sample(2) }
        \cup { [ZeroDeleteOrderBroadcast EXCEPT !.affectedOrdGrpComp = one] : one \in SampleLists(OneAffectedOrdGrpComp) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp3 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp3(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp3(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp3 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp3 ==
    { ZeroRbcHeaderComp3 }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp3 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Cross Request Side Grp Comp: 88 bytes                                   *)
(***************************************************************************)

CrossRequestSideGrpComp ==
    [ clOrdId                                 : Sample(8),
      orderId                                 : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      maximumPrice                            : Sample(8),
      matchInstCrossId                        : Sample(4),
      inputSource                             : Sample(1),
      side                                    : Sample(1),
      selfMatchPreventionInstruction          : Sample(1),
      crossMatchInstruction                   : Sample(1),
      tradingCapacity                         : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      custOrderHandlingInst                   : Sample(1),
      partyEndClientIdentification            : Sample(20),
      orderOrigination                        : Sample(1),
      pad7                                    : Sample(7) ]

EncodeCrossRequestSideGrpComp(message) ==
    message.clOrdId
        \o message.orderId
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.maximumPrice
        \o message.matchInstCrossId
        \o message.inputSource
        \o message.side
        \o message.selfMatchPreventionInstruction
        \o message.crossMatchInstruction
        \o message.tradingCapacity
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o message.custOrderHandlingInst
        \o message.partyEndClientIdentification
        \o message.orderOrigination
        \o message.pad7

DecodeCrossRequestSideGrpComp(bytes) ==
    LET clOrdId == ReadBytes(bytes, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET orderId == ReadBytes(clOrdId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(orderId.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET maximumPrice == ReadBytes(executingTrader.rest, 8) IN IF ~maximumPrice.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(maximumPrice.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET inputSource == ReadBytes(matchInstCrossId.rest, 1) IN IF ~inputSource.ok THEN Fail ELSE
    LET side == ReadBytes(inputSource.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(side.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(tradingCapacity.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(executingTraderQualifier.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET partyEndClientIdentification == ReadBytes(custOrderHandlingInst.rest, 20) IN IF ~partyEndClientIdentification.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(partyEndClientIdentification.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET pad7 == ReadBytes(orderOrigination.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ clOrdId                                 |-> clOrdId.value,
         orderId                                 |-> orderId.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         maximumPrice                            |-> maximumPrice.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         inputSource                             |-> inputSource.value,
         side                                    |-> side.value,
         selfMatchPreventionInstruction          |-> selfMatchPreventionInstruction.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         tradingCapacity                         |-> tradingCapacity.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         custOrderHandlingInst                   |-> custOrderHandlingInst.value,
         partyEndClientIdentification            |-> partyEndClientIdentification.value,
         orderOrigination                        |-> orderOrigination.value,
         pad7                                    |-> pad7.value ], pad7.rest)

ZeroCrossRequestSideGrpComp ==
    [ clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      orderId                                 |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      maximumPrice                            |-> [i \in 1 .. 8 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      inputSource                             |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionInstruction          |-> [i \in 1 .. 1 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      custOrderHandlingInst                   |-> [i \in 1 .. 1 |-> 0],
      partyEndClientIdentification            |-> [i \in 1 .. 20 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      pad7                                    |-> [i \in 1 .. 7 |-> 0] ]

(* Cross Request Side Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedCrossRequestSideGrpComp ==
    { ZeroCrossRequestSideGrpComp }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.maximumPrice = one] : one \in Sample(8) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.inputSource = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.partyEndClientIdentification = one] : one \in Sample(20) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroCrossRequestSideGrpComp EXCEPT !.pad7 = one] : one \in Sample(7) }

(* A run of Cross Request Side Grp Comp, written one after another *)
RECURSIVE EncodeCrossRequestSideGrpCompList(_)
EncodeCrossRequestSideGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCrossRequestSideGrpComp(Head(messages)) \o EncodeCrossRequestSideGrpCompList(Tail(messages))

(* As many Cross Request Side Grp Comp as the field that counts them says *)
RECURSIVE ReadCrossRequestSideGrpCompList(_, _)
ReadCrossRequestSideGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCrossRequestSideGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCrossRequestSideGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cross Request Side Grp Comp of each kind, for the lists that carry them *)
OneCrossRequestSideGrpComp == { ZeroCrossRequestSideGrpComp }

(***************************************************************************)
(* Enter Clip Request Notification                                         *)
(***************************************************************************)

EnterClipRequestNotification ==
    [ pad2                    : Sample(2),
      rbcHeaderComp           : RbcHeaderComp3,
      securityId              : Sample(8),
      price                   : Sample(8),
      orderQty                : Sample(8),
      execId                  : Sample(8),
      marketSegmentId         : Sample(4),
      crossId                 : Sample(4),
      partyIdSessionId        : Sample(4),
      partyIdExecutingTrader  : Sample(4),
      productComplex          : Sample(1),
      crossRequestType        : Sample(1),
      rootPartyContraFirm     : Sample(5),
      rootPartyContraTrader   : Sample(6),
      pad2v2                  : Sample(2),
      crossRequestSideGrpComp : SampleLists(OneCrossRequestSideGrpComp) ]

EncodeEnterClipRequestNotification(message) ==
    message.pad2
        \o EncodeRbcHeaderComp3(message.rbcHeaderComp)
        \o message.securityId
        \o message.price
        \o message.orderQty
        \o message.execId
        \o message.marketSegmentId
        \o message.crossId
        \o message.partyIdSessionId
        \o message.partyIdExecutingTrader
        \o message.productComplex
        \o EncodeUIntBE(Len(message.crossRequestSideGrpComp), 1)
        \o message.crossRequestType
        \o message.rootPartyContraFirm
        \o message.rootPartyContraTrader
        \o message.pad2v2
        \o EncodeCrossRequestSideGrpCompList(message.crossRequestSideGrpComp)

DecodeEnterClipRequestNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp3(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET price == ReadBytes(securityId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET execId == ReadBytes(orderQty.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(execId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET crossId == ReadBytes(marketSegmentId.rest, 4) IN IF ~crossId.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(crossId.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(partyIdSessionId.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET productComplex == ReadBytes(partyIdExecutingTrader.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET noSides == ReadUIntBE(productComplex.rest, 1) IN IF ~noSides.ok THEN Fail ELSE
    LET crossRequestType == ReadBytes(noSides.rest, 1) IN IF ~crossRequestType.ok THEN Fail ELSE
    LET rootPartyContraFirm == ReadBytes(crossRequestType.rest, 5) IN IF ~rootPartyContraFirm.ok THEN Fail ELSE
    LET rootPartyContraTrader == ReadBytes(rootPartyContraFirm.rest, 6) IN IF ~rootPartyContraTrader.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(rootPartyContraTrader.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    LET crossRequestSideGrpComp == ReadCrossRequestSideGrpCompList(pad2v2.rest, noSides.value) IN IF ~crossRequestSideGrpComp.ok THEN Fail ELSE
    Ok([ pad2                    |-> pad2.value,
         rbcHeaderComp           |-> rbcHeaderComp.value,
         securityId              |-> securityId.value,
         price                   |-> price.value,
         orderQty                |-> orderQty.value,
         execId                  |-> execId.value,
         marketSegmentId         |-> marketSegmentId.value,
         crossId                 |-> crossId.value,
         partyIdSessionId        |-> partyIdSessionId.value,
         partyIdExecutingTrader  |-> partyIdExecutingTrader.value,
         productComplex          |-> productComplex.value,
         crossRequestType        |-> crossRequestType.value,
         rootPartyContraFirm     |-> rootPartyContraFirm.value,
         rootPartyContraTrader   |-> rootPartyContraTrader.value,
         pad2v2                  |-> pad2v2.value,
         crossRequestSideGrpComp |-> crossRequestSideGrpComp.value ], crossRequestSideGrpComp.rest)

ZeroEnterClipRequestNotification ==
    [ pad2                    |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp           |-> ZeroRbcHeaderComp3,
      securityId              |-> [i \in 1 .. 8 |-> 0],
      price                   |-> [i \in 1 .. 8 |-> 0],
      orderQty                |-> [i \in 1 .. 8 |-> 0],
      execId                  |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId         |-> [i \in 1 .. 4 |-> 0],
      crossId                 |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId        |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader  |-> [i \in 1 .. 4 |-> 0],
      productComplex          |-> [i \in 1 .. 1 |-> 0],
      crossRequestType        |-> [i \in 1 .. 1 |-> 0],
      rootPartyContraFirm     |-> [i \in 1 .. 5 |-> 0],
      rootPartyContraTrader   |-> [i \in 1 .. 6 |-> 0],
      pad2v2                  |-> [i \in 1 .. 2 |-> 0],
      crossRequestSideGrpComp |-> << >> ]

(* Enter Clip Request Notification at zero, then each field in turn at the values it is checked at *)
CheckedEnterClipRequestNotification ==
    { ZeroEnterClipRequestNotification }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp3 }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.crossId = one] : one \in Sample(4) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.crossRequestType = one] : one \in Sample(1) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.rootPartyContraFirm = one] : one \in Sample(5) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.rootPartyContraTrader = one] : one \in Sample(6) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.pad2v2 = one] : one \in Sample(2) }
        \cup { [ZeroEnterClipRequestNotification EXCEPT !.crossRequestSideGrpComp = one] : one \in SampleLists(OneCrossRequestSideGrpComp) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp(message) ==
    message.sendingTime

DecodeNotifHeaderComp(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp ==
    { ZeroNotifHeaderComp }
        \cup { [ZeroNotifHeaderComp EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Forced Logout Notification                                              *)
(***************************************************************************)

ForcedLogoutNotification ==
    [ pad2             : Sample(2),
      notifHeaderComp  : NotifHeaderComp,
      varText          : SampleBytes,
      alignmentPadding : SampleBytes ]

EncodeForcedLogoutNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp(message.notifHeaderComp)
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.varText
        \o message.alignmentPadding

DecodeForcedLogoutNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(notifHeaderComp.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET varText == ReadBytes(varTextLen.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         notifHeaderComp  |-> notifHeaderComp.value,
         varText          |-> varText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroForcedLogoutNotification ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp  |-> ZeroNotifHeaderComp,
      varText          |-> << >>,
      alignmentPadding |-> << >> ]

(* Forced Logout Notification at zero, then each field in turn at the values it is checked at *)
CheckedForcedLogoutNotification ==
    { ZeroForcedLogoutNotification }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroForcedLogoutNotification EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp2 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp2(message) ==
    message.sendingTime

DecodeNotifHeaderComp2(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp2 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp2 ==
    { ZeroNotifHeaderComp2 }
        \cup { [ZeroNotifHeaderComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Heartbeat Notification: 10 bytes                                        *)
(***************************************************************************)

HeartbeatNotification ==
    [ pad2            : Sample(2),
      notifHeaderComp : NotifHeaderComp2 ]

EncodeHeartbeatNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp2(message.notifHeaderComp)

DecodeHeartbeatNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp2(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    Ok([ pad2            |-> pad2.value,
         notifHeaderComp |-> notifHeaderComp.value ], notifHeaderComp.rest)

ZeroHeartbeatNotification ==
    [ pad2            |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp |-> ZeroNotifHeaderComp2 ]

(* Heartbeat Notification at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatNotification ==
    { ZeroHeartbeatNotification }
        \cup { [ZeroHeartbeatNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroHeartbeatNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp2 }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp4 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp4(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp4(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp4 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp4 ==
    { ZeroRbcHeaderComp4 }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp4 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Legal Notification Broadcast                                            *)
(***************************************************************************)

LegalNotificationBroadcast ==
    [ pad2             : Sample(2),
      rbcHeaderComp    : RbcHeaderComp4,
      transactTime     : Sample(8),
      userStatus       : Sample(1),
      varText          : SampleBytes,
      alignmentPadding : SampleBytes ]

EncodeLegalNotificationBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp4(message.rbcHeaderComp)
        \o message.transactTime
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.userStatus
        \o message.varText
        \o message.alignmentPadding

DecodeLegalNotificationBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp4(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(transactTime.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET userStatus == ReadBytes(varTextLen.rest, 1) IN IF ~userStatus.ok THEN Fail ELSE
    LET varText == ReadBytes(userStatus.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         rbcHeaderComp    |-> rbcHeaderComp.value,
         transactTime     |-> transactTime.value,
         userStatus       |-> userStatus.value,
         varText          |-> varText.value,
         alignmentPadding |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroLegalNotificationBroadcast ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp    |-> ZeroRbcHeaderComp4,
      transactTime     |-> [i \in 1 .. 8 |-> 0],
      userStatus       |-> [i \in 1 .. 1 |-> 0],
      varText          |-> << >>,
      alignmentPadding |-> << >> ]

(* Legal Notification Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedLegalNotificationBroadcast ==
    { ZeroLegalNotificationBroadcast }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp4 }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.userStatus = one] : one \in Sample(1) }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroLegalNotificationBroadcast EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp ==
    [ requestTime  : Sample(8),
      sendingTime  : Sample(8),
      msgSeqNum    : Sample(4),
      lastFragment : Sample(1),
      pad3         : Sample(3) ]

EncodeResponseHeaderComp(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeResponseHeaderComp(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime  |-> requestTime.value,
         sendingTime  |-> sendingTime.value,
         msgSeqNum    |-> msgSeqNum.value,
         lastFragment |-> lastFragment.value,
         pad3         |-> pad3.value ], pad3.rest)

ZeroResponseHeaderComp ==
    [ requestTime  |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad3         |-> [i \in 1 .. 3 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp ==
    { ZeroResponseHeaderComp }
        \cup { [ZeroResponseHeaderComp EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderComp EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Logon Response: 74 bytes                                                *)
(***************************************************************************)

LogonResponse ==
    [ pad2                    : Sample(2),
      responseHeaderComp      : ResponseHeaderComp,
      heartBtInt              : Sample(4),
      sessionInstanceId       : Sample(4),
      marketId                : Sample(2),
      tradSesMode             : Sample(1),
      defaultCstmApplVerId    : Sample(30),
      defaultCstmApplVerSubId : Sample(5),
      pad2v2                  : Sample(2) ]

EncodeLogonResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp(message.responseHeaderComp)
        \o message.heartBtInt
        \o message.sessionInstanceId
        \o message.marketId
        \o message.tradSesMode
        \o message.defaultCstmApplVerId
        \o message.defaultCstmApplVerSubId
        \o message.pad2v2

DecodeLogonResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET heartBtInt == ReadBytes(responseHeaderComp.rest, 4) IN IF ~heartBtInt.ok THEN Fail ELSE
    LET sessionInstanceId == ReadBytes(heartBtInt.rest, 4) IN IF ~sessionInstanceId.ok THEN Fail ELSE
    LET marketId == ReadBytes(sessionInstanceId.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET tradSesMode == ReadBytes(marketId.rest, 1) IN IF ~tradSesMode.ok THEN Fail ELSE
    LET defaultCstmApplVerId == ReadBytes(tradSesMode.rest, 30) IN IF ~defaultCstmApplVerId.ok THEN Fail ELSE
    LET defaultCstmApplVerSubId == ReadBytes(defaultCstmApplVerId.rest, 5) IN IF ~defaultCstmApplVerSubId.ok THEN Fail ELSE
    LET pad2v2 == ReadBytes(defaultCstmApplVerSubId.rest, 2) IN IF ~pad2v2.ok THEN Fail ELSE
    Ok([ pad2                    |-> pad2.value,
         responseHeaderComp      |-> responseHeaderComp.value,
         heartBtInt              |-> heartBtInt.value,
         sessionInstanceId       |-> sessionInstanceId.value,
         marketId                |-> marketId.value,
         tradSesMode             |-> tradSesMode.value,
         defaultCstmApplVerId    |-> defaultCstmApplVerId.value,
         defaultCstmApplVerSubId |-> defaultCstmApplVerSubId.value,
         pad2v2                  |-> pad2v2.value ], pad2v2.rest)

ZeroLogonResponse ==
    [ pad2                    |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp      |-> ZeroResponseHeaderComp,
      heartBtInt              |-> [i \in 1 .. 4 |-> 0],
      sessionInstanceId       |-> [i \in 1 .. 4 |-> 0],
      marketId                |-> [i \in 1 .. 2 |-> 0],
      tradSesMode             |-> [i \in 1 .. 1 |-> 0],
      defaultCstmApplVerId    |-> [i \in 1 .. 30 |-> 0],
      defaultCstmApplVerSubId |-> [i \in 1 .. 5 |-> 0],
      pad2v2                  |-> [i \in 1 .. 2 |-> 0] ]

(* Logon Response at zero, then each field in turn at the values it is checked at *)
CheckedLogonResponse ==
    { ZeroLogonResponse }
        \cup { [ZeroLogonResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogonResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp }
        \cup { [ZeroLogonResponse EXCEPT !.heartBtInt = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponse EXCEPT !.sessionInstanceId = one] : one \in Sample(4) }
        \cup { [ZeroLogonResponse EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroLogonResponse EXCEPT !.tradSesMode = one] : one \in Sample(1) }
        \cup { [ZeroLogonResponse EXCEPT !.defaultCstmApplVerId = one] : one \in Sample(30) }
        \cup { [ZeroLogonResponse EXCEPT !.defaultCstmApplVerSubId = one] : one \in Sample(5) }
        \cup { [ZeroLogonResponse EXCEPT !.pad2v2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp2 ==
    [ requestTime  : Sample(8),
      sendingTime  : Sample(8),
      msgSeqNum    : Sample(4),
      lastFragment : Sample(1),
      pad3         : Sample(3) ]

EncodeResponseHeaderComp2(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeResponseHeaderComp2(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime  |-> requestTime.value,
         sendingTime  |-> sendingTime.value,
         msgSeqNum    |-> msgSeqNum.value,
         lastFragment |-> lastFragment.value,
         pad3         |-> pad3.value ], pad3.rest)

ZeroResponseHeaderComp2 ==
    [ requestTime  |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad3         |-> [i \in 1 .. 3 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp2 ==
    { ZeroResponseHeaderComp2 }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderComp2 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Logout Response: 26 bytes                                               *)
(***************************************************************************)

LogoutResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp2 ]

EncodeLogoutResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp2(message.responseHeaderComp)

DecodeLogoutResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp2(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value ], responseHeaderComp.rest)

ZeroLogoutResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp2 ]

(* Logout Response at zero, then each field in turn at the values it is checked at *)
CheckedLogoutResponse ==
    { ZeroLogoutResponse }
        \cup { [ZeroLogoutResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroLogoutResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp2 }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp5 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp5(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp5(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp5 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp5 ==
    { ZeroRbcHeaderComp5 }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp5 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Fills Grp Comp: 24 bytes                                                *)
(***************************************************************************)

FillsGrpComp ==
    [ fillPx      : Sample(8),
      fillQty     : Sample(8),
      fillMatchId : Sample(4),
      fillExecId  : Sample(4) ]

EncodeFillsGrpComp(message) ==
    message.fillPx
        \o message.fillQty
        \o message.fillMatchId
        \o message.fillExecId

DecodeFillsGrpComp(bytes) ==
    LET fillPx == ReadBytes(bytes, 8) IN IF ~fillPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(fillPx.rest, 8) IN IF ~fillQty.ok THEN Fail ELSE
    LET fillMatchId == ReadBytes(fillQty.rest, 4) IN IF ~fillMatchId.ok THEN Fail ELSE
    LET fillExecId == ReadBytes(fillMatchId.rest, 4) IN IF ~fillExecId.ok THEN Fail ELSE
    Ok([ fillPx      |-> fillPx.value,
         fillQty     |-> fillQty.value,
         fillMatchId |-> fillMatchId.value,
         fillExecId  |-> fillExecId.value ], fillExecId.rest)

ZeroFillsGrpComp ==
    [ fillPx      |-> [i \in 1 .. 8 |-> 0],
      fillQty     |-> [i \in 1 .. 8 |-> 0],
      fillMatchId |-> [i \in 1 .. 4 |-> 0],
      fillExecId  |-> [i \in 1 .. 4 |-> 0] ]

(* Fills Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedFillsGrpComp ==
    { ZeroFillsGrpComp }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillPx = one] : one \in Sample(8) }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillQty = one] : one \in Sample(8) }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillMatchId = one] : one \in Sample(4) }
        \cup { [ZeroFillsGrpComp EXCEPT !.fillExecId = one] : one \in Sample(4) }

(* A run of Fills Grp Comp, written one after another *)
RECURSIVE EncodeFillsGrpCompList(_)
EncodeFillsGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillsGrpComp(Head(messages)) \o EncodeFillsGrpCompList(Tail(messages))

(* As many Fills Grp Comp as the field that counts them says *)
RECURSIVE ReadFillsGrpCompList(_, _)
ReadFillsGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillsGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillsGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fills Grp Comp of each kind, for the lists that carry them *)
OneFillsGrpComp == { ZeroFillsGrpComp }

(***************************************************************************)
(* Order Exec Report Broadcast                                             *)
(***************************************************************************)

OrderExecReportBroadcast ==
    [ pad2                                    : Sample(2),
      rbcHeaderComp                           : RbcHeaderComp5,
      orderId                                 : Sample(8),
      clOrdId                                 : Sample(8),
      origClOrdId                             : Sample(8),
      securityId                              : Sample(8),
      execId                                  : Sample(8),
      price                                   : Sample(8),
      stopPx                                  : Sample(8),
      leavesQty                               : Sample(8),
      cumQty                                  : Sample(8),
      cxlQty                                  : Sample(8),
      orderQty                                : Sample(8),
      partyIdClientId                         : Sample(8),
      partyIdInvestmentDecisionMaker          : Sample(8),
      executingTrader                         : Sample(8),
      marketSegmentId                         : Sample(4),
      matchInstCrossId                        : Sample(4),
      expireDate                              : Sample(4),
      partyIdSessionId                        : Sample(4),
      partyIdExecutingTrader                  : Sample(4),
      productComplex                          : Sample(1),
      ordStatus                               : Sample(1),
      execType                                : Sample(1),
      side                                    : Sample(1),
      ordType                                 : Sample(1),
      matchType                               : Sample(1),
      tradingCapacity                         : Sample(1),
      timeInForce                             : Sample(1),
      execInst                                : Sample(1),
      triggered                               : Sample(1),
      tradingSessionSubId                     : Sample(1),
      applSeqIndicator                        : Sample(1),
      selfMatchPreventionInstruction          : Sample(1),
      crossMatchInstruction                   : Sample(1),
      partyIdInvestmentDecisionMakerQualifier : Sample(1),
      executingTraderQualifier                : Sample(1),
      crossedIndicator                        : Sample(1),
      custOrderHandlingInst                   : Sample(1),
      orderOrigination                        : Sample(1),
      freeText1                               : Sample(12),
      freeText2                               : Sample(12),
      freeText3                               : Sample(12),
      fixClOrdId                              : Sample(20),
      fixOrigClOrdId                          : Sample(20),
      partyEndClientIdentification            : Sample(20),
      fillsGrpComp                            : SampleLists(OneFillsGrpComp) ]

EncodeOrderExecReportBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp5(message.rbcHeaderComp)
        \o message.orderId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.securityId
        \o message.execId
        \o message.price
        \o message.stopPx
        \o message.leavesQty
        \o message.cumQty
        \o message.cxlQty
        \o message.orderQty
        \o message.partyIdClientId
        \o message.partyIdInvestmentDecisionMaker
        \o message.executingTrader
        \o message.marketSegmentId
        \o message.matchInstCrossId
        \o message.expireDate
        \o message.partyIdSessionId
        \o message.partyIdExecutingTrader
        \o message.productComplex
        \o message.ordStatus
        \o message.execType
        \o message.side
        \o message.ordType
        \o message.matchType
        \o message.tradingCapacity
        \o message.timeInForce
        \o message.execInst
        \o message.triggered
        \o message.tradingSessionSubId
        \o message.applSeqIndicator
        \o message.selfMatchPreventionInstruction
        \o message.crossMatchInstruction
        \o message.partyIdInvestmentDecisionMakerQualifier
        \o message.executingTraderQualifier
        \o EncodeUIntBE(Len(message.fillsGrpComp), 1)
        \o message.crossedIndicator
        \o message.custOrderHandlingInst
        \o message.orderOrigination
        \o message.freeText1
        \o message.freeText2
        \o message.freeText3
        \o message.fixClOrdId
        \o message.fixOrigClOrdId
        \o message.partyEndClientIdentification
        \o EncodeFillsGrpCompList(message.fillsGrpComp)

DecodeOrderExecReportBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp5(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET orderId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET securityId == ReadBytes(origClOrdId.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET execId == ReadBytes(securityId.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET price == ReadBytes(execId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET stopPx == ReadBytes(price.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(stopPx.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 8) IN IF ~cumQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(cumQty.rest, 8) IN IF ~cxlQty.ok THEN Fail ELSE
    LET orderQty == ReadBytes(cxlQty.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET partyIdClientId == ReadBytes(orderQty.rest, 8) IN IF ~partyIdClientId.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMaker == ReadBytes(partyIdClientId.rest, 8) IN IF ~partyIdInvestmentDecisionMaker.ok THEN Fail ELSE
    LET executingTrader == ReadBytes(partyIdInvestmentDecisionMaker.rest, 8) IN IF ~executingTrader.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(executingTrader.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET matchInstCrossId == ReadBytes(marketSegmentId.rest, 4) IN IF ~matchInstCrossId.ok THEN Fail ELSE
    LET expireDate == ReadBytes(matchInstCrossId.rest, 4) IN IF ~expireDate.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(expireDate.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(partyIdSessionId.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET productComplex == ReadBytes(partyIdExecutingTrader.rest, 1) IN IF ~productComplex.ok THEN Fail ELSE
    LET ordStatus == ReadBytes(productComplex.rest, 1) IN IF ~ordStatus.ok THEN Fail ELSE
    LET execType == ReadBytes(ordStatus.rest, 1) IN IF ~execType.ok THEN Fail ELSE
    LET side == ReadBytes(execType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET matchType == ReadBytes(ordType.rest, 1) IN IF ~matchType.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(matchType.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(tradingCapacity.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET execInst == ReadBytes(timeInForce.rest, 1) IN IF ~execInst.ok THEN Fail ELSE
    LET triggered == ReadBytes(execInst.rest, 1) IN IF ~triggered.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(triggered.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET applSeqIndicator == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~applSeqIndicator.ok THEN Fail ELSE
    LET selfMatchPreventionInstruction == ReadBytes(applSeqIndicator.rest, 1) IN IF ~selfMatchPreventionInstruction.ok THEN Fail ELSE
    LET crossMatchInstruction == ReadBytes(selfMatchPreventionInstruction.rest, 1) IN IF ~crossMatchInstruction.ok THEN Fail ELSE
    LET partyIdInvestmentDecisionMakerQualifier == ReadBytes(crossMatchInstruction.rest, 1) IN IF ~partyIdInvestmentDecisionMakerQualifier.ok THEN Fail ELSE
    LET executingTraderQualifier == ReadBytes(partyIdInvestmentDecisionMakerQualifier.rest, 1) IN IF ~executingTraderQualifier.ok THEN Fail ELSE
    LET noFills == ReadUIntBE(executingTraderQualifier.rest, 1) IN IF ~noFills.ok THEN Fail ELSE
    LET crossedIndicator == ReadBytes(noFills.rest, 1) IN IF ~crossedIndicator.ok THEN Fail ELSE
    LET custOrderHandlingInst == ReadBytes(crossedIndicator.rest, 1) IN IF ~custOrderHandlingInst.ok THEN Fail ELSE
    LET orderOrigination == ReadBytes(custOrderHandlingInst.rest, 1) IN IF ~orderOrigination.ok THEN Fail ELSE
    LET freeText1 == ReadBytes(orderOrigination.rest, 12) IN IF ~freeText1.ok THEN Fail ELSE
    LET freeText2 == ReadBytes(freeText1.rest, 12) IN IF ~freeText2.ok THEN Fail ELSE
    LET freeText3 == ReadBytes(freeText2.rest, 12) IN IF ~freeText3.ok THEN Fail ELSE
    LET fixClOrdId == ReadBytes(freeText3.rest, 20) IN IF ~fixClOrdId.ok THEN Fail ELSE
    LET fixOrigClOrdId == ReadBytes(fixClOrdId.rest, 20) IN IF ~fixOrigClOrdId.ok THEN Fail ELSE
    LET partyEndClientIdentification == ReadBytes(fixOrigClOrdId.rest, 20) IN IF ~partyEndClientIdentification.ok THEN Fail ELSE
    LET fillsGrpComp == ReadFillsGrpCompList(partyEndClientIdentification.rest, noFills.value) IN IF ~fillsGrpComp.ok THEN Fail ELSE
    Ok([ pad2                                    |-> pad2.value,
         rbcHeaderComp                           |-> rbcHeaderComp.value,
         orderId                                 |-> orderId.value,
         clOrdId                                 |-> clOrdId.value,
         origClOrdId                             |-> origClOrdId.value,
         securityId                              |-> securityId.value,
         execId                                  |-> execId.value,
         price                                   |-> price.value,
         stopPx                                  |-> stopPx.value,
         leavesQty                               |-> leavesQty.value,
         cumQty                                  |-> cumQty.value,
         cxlQty                                  |-> cxlQty.value,
         orderQty                                |-> orderQty.value,
         partyIdClientId                         |-> partyIdClientId.value,
         partyIdInvestmentDecisionMaker          |-> partyIdInvestmentDecisionMaker.value,
         executingTrader                         |-> executingTrader.value,
         marketSegmentId                         |-> marketSegmentId.value,
         matchInstCrossId                        |-> matchInstCrossId.value,
         expireDate                              |-> expireDate.value,
         partyIdSessionId                        |-> partyIdSessionId.value,
         partyIdExecutingTrader                  |-> partyIdExecutingTrader.value,
         productComplex                          |-> productComplex.value,
         ordStatus                               |-> ordStatus.value,
         execType                                |-> execType.value,
         side                                    |-> side.value,
         ordType                                 |-> ordType.value,
         matchType                               |-> matchType.value,
         tradingCapacity                         |-> tradingCapacity.value,
         timeInForce                             |-> timeInForce.value,
         execInst                                |-> execInst.value,
         triggered                               |-> triggered.value,
         tradingSessionSubId                     |-> tradingSessionSubId.value,
         applSeqIndicator                        |-> applSeqIndicator.value,
         selfMatchPreventionInstruction          |-> selfMatchPreventionInstruction.value,
         crossMatchInstruction                   |-> crossMatchInstruction.value,
         partyIdInvestmentDecisionMakerQualifier |-> partyIdInvestmentDecisionMakerQualifier.value,
         executingTraderQualifier                |-> executingTraderQualifier.value,
         crossedIndicator                        |-> crossedIndicator.value,
         custOrderHandlingInst                   |-> custOrderHandlingInst.value,
         orderOrigination                        |-> orderOrigination.value,
         freeText1                               |-> freeText1.value,
         freeText2                               |-> freeText2.value,
         freeText3                               |-> freeText3.value,
         fixClOrdId                              |-> fixClOrdId.value,
         fixOrigClOrdId                          |-> fixOrigClOrdId.value,
         partyEndClientIdentification            |-> partyEndClientIdentification.value,
         fillsGrpComp                            |-> fillsGrpComp.value ], fillsGrpComp.rest)

ZeroOrderExecReportBroadcast ==
    [ pad2                                    |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                           |-> ZeroRbcHeaderComp5,
      orderId                                 |-> [i \in 1 .. 8 |-> 0],
      clOrdId                                 |-> [i \in 1 .. 8 |-> 0],
      origClOrdId                             |-> [i \in 1 .. 8 |-> 0],
      securityId                              |-> [i \in 1 .. 8 |-> 0],
      execId                                  |-> [i \in 1 .. 8 |-> 0],
      price                                   |-> [i \in 1 .. 8 |-> 0],
      stopPx                                  |-> [i \in 1 .. 8 |-> 0],
      leavesQty                               |-> [i \in 1 .. 8 |-> 0],
      cumQty                                  |-> [i \in 1 .. 8 |-> 0],
      cxlQty                                  |-> [i \in 1 .. 8 |-> 0],
      orderQty                                |-> [i \in 1 .. 8 |-> 0],
      partyIdClientId                         |-> [i \in 1 .. 8 |-> 0],
      partyIdInvestmentDecisionMaker          |-> [i \in 1 .. 8 |-> 0],
      executingTrader                         |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId                         |-> [i \in 1 .. 4 |-> 0],
      matchInstCrossId                        |-> [i \in 1 .. 4 |-> 0],
      expireDate                              |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId                        |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader                  |-> [i \in 1 .. 4 |-> 0],
      productComplex                          |-> [i \in 1 .. 1 |-> 0],
      ordStatus                               |-> [i \in 1 .. 1 |-> 0],
      execType                                |-> [i \in 1 .. 1 |-> 0],
      side                                    |-> [i \in 1 .. 1 |-> 0],
      ordType                                 |-> [i \in 1 .. 1 |-> 0],
      matchType                               |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                         |-> [i \in 1 .. 1 |-> 0],
      timeInForce                             |-> [i \in 1 .. 1 |-> 0],
      execInst                                |-> [i \in 1 .. 1 |-> 0],
      triggered                               |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId                     |-> [i \in 1 .. 1 |-> 0],
      applSeqIndicator                        |-> [i \in 1 .. 1 |-> 0],
      selfMatchPreventionInstruction          |-> [i \in 1 .. 1 |-> 0],
      crossMatchInstruction                   |-> [i \in 1 .. 1 |-> 0],
      partyIdInvestmentDecisionMakerQualifier |-> [i \in 1 .. 1 |-> 0],
      executingTraderQualifier                |-> [i \in 1 .. 1 |-> 0],
      crossedIndicator                        |-> [i \in 1 .. 1 |-> 0],
      custOrderHandlingInst                   |-> [i \in 1 .. 1 |-> 0],
      orderOrigination                        |-> [i \in 1 .. 1 |-> 0],
      freeText1                               |-> [i \in 1 .. 12 |-> 0],
      freeText2                               |-> [i \in 1 .. 12 |-> 0],
      freeText3                               |-> [i \in 1 .. 12 |-> 0],
      fixClOrdId                              |-> [i \in 1 .. 20 |-> 0],
      fixOrigClOrdId                          |-> [i \in 1 .. 20 |-> 0],
      partyEndClientIdentification            |-> [i \in 1 .. 20 |-> 0],
      fillsGrpComp                            |-> << >> ]

(* Order Exec Report Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecReportBroadcast ==
    { ZeroOrderExecReportBroadcast }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp5 }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.cumQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.cxlQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdClientId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdInvestmentDecisionMaker = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.executingTrader = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.matchInstCrossId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.expireDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.productComplex = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.ordStatus = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.execType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.matchType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.execInst = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.triggered = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.applSeqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.selfMatchPreventionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.crossMatchInstruction = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyIdInvestmentDecisionMakerQualifier = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.executingTraderQualifier = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.crossedIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.custOrderHandlingInst = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.orderOrigination = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.freeText1 = one] : one \in Sample(12) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.freeText2 = one] : one \in Sample(12) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.freeText3 = one] : one \in Sample(12) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.fixClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.fixOrigClOrdId = one] : one \in Sample(20) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.partyEndClientIdentification = one] : one \in Sample(20) }
        \cup { [ZeroOrderExecReportBroadcast EXCEPT !.fillsGrpComp = one] : one \in SampleLists(OneFillsGrpComp) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp6 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp6(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp6(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp6 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp6 ==
    { ZeroRbcHeaderComp6 }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp6 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Order Reject Notification: 58 bytes                                     *)
(***************************************************************************)

OrderRejectNotification ==
    [ pad2                  : Sample(2),
      rbcHeaderComp         : RbcHeaderComp6,
      securityId            : Sample(8),
      marketSegmentId       : Sample(4),
      partyIdEnteringTrader : Sample(4),
      partyIdEnteringUnit   : Sample(4),
      sessionRejectReason   : Sample(4) ]

EncodeOrderRejectNotification(message) ==
    message.pad2
        \o EncodeRbcHeaderComp6(message.rbcHeaderComp)
        \o message.securityId
        \o message.marketSegmentId
        \o message.partyIdEnteringTrader
        \o message.partyIdEnteringUnit
        \o message.sessionRejectReason

DecodeOrderRejectNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp6(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(securityId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET partyIdEnteringTrader == ReadBytes(marketSegmentId.rest, 4) IN IF ~partyIdEnteringTrader.ok THEN Fail ELSE
    LET partyIdEnteringUnit == ReadBytes(partyIdEnteringTrader.rest, 4) IN IF ~partyIdEnteringUnit.ok THEN Fail ELSE
    LET sessionRejectReason == ReadBytes(partyIdEnteringUnit.rest, 4) IN IF ~sessionRejectReason.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         rbcHeaderComp         |-> rbcHeaderComp.value,
         securityId            |-> securityId.value,
         marketSegmentId       |-> marketSegmentId.value,
         partyIdEnteringTrader |-> partyIdEnteringTrader.value,
         partyIdEnteringUnit   |-> partyIdEnteringUnit.value,
         sessionRejectReason   |-> sessionRejectReason.value ], sessionRejectReason.rest)

ZeroOrderRejectNotification ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp         |-> ZeroRbcHeaderComp6,
      securityId            |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId       |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringTrader |-> [i \in 1 .. 4 |-> 0],
      partyIdEnteringUnit   |-> [i \in 1 .. 4 |-> 0],
      sessionRejectReason   |-> [i \in 1 .. 4 |-> 0] ]

(* Order Reject Notification at zero, then each field in turn at the values it is checked at *)
CheckedOrderRejectNotification ==
    { ZeroOrderRejectNotification }
        \cup { [ZeroOrderRejectNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroOrderRejectNotification EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp6 }
        \cup { [ZeroOrderRejectNotification EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOrderRejectNotification EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderRejectNotification EXCEPT !.partyIdEnteringTrader = one] : one \in Sample(4) }
        \cup { [ZeroOrderRejectNotification EXCEPT !.partyIdEnteringUnit = one] : one \in Sample(4) }
        \cup { [ZeroOrderRejectNotification EXCEPT !.sessionRejectReason = one] : one \in Sample(4) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp3 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp3(message) ==
    message.sendingTime

DecodeNotifHeaderComp3(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp3 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp3 ==
    { ZeroNotifHeaderComp3 }
        \cup { [ZeroNotifHeaderComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Partition Grp Comp: 8 bytes                                             *)
(***************************************************************************)

PartitionGrpComp ==
    [ partitionId : Sample(2),
      pad6        : Sample(6) ]

EncodePartitionGrpComp(message) ==
    message.partitionId
        \o message.pad6

DecodePartitionGrpComp(bytes) ==
    LET partitionId == ReadBytes(bytes, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET pad6 == ReadBytes(partitionId.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ partitionId |-> partitionId.value,
         pad6        |-> pad6.value ], pad6.rest)

ZeroPartitionGrpComp ==
    [ partitionId |-> [i \in 1 .. 2 |-> 0],
      pad6        |-> [i \in 1 .. 6 |-> 0] ]

(* Partition Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedPartitionGrpComp ==
    { ZeroPartitionGrpComp }
        \cup { [ZeroPartitionGrpComp EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroPartitionGrpComp EXCEPT !.pad6 = one] : one \in Sample(6) }

(* A run of Partition Grp Comp, written one after another *)
RECURSIVE EncodePartitionGrpCompList(_)
EncodePartitionGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePartitionGrpComp(Head(messages)) \o EncodePartitionGrpCompList(Tail(messages))

(* As many Partition Grp Comp as the field that counts them says *)
RECURSIVE ReadPartitionGrpCompList(_, _)
ReadPartitionGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePartitionGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPartitionGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Partition Grp Comp of each kind, for the lists that carry them *)
OnePartitionGrpComp == { ZeroPartitionGrpComp }

(***************************************************************************)
(* Partition List Notification                                             *)
(***************************************************************************)

PartitionListNotification ==
    [ pad2             : Sample(2),
      notifHeaderComp  : NotifHeaderComp3,
      pad7             : Sample(7),
      partitionGrpComp : SampleLists(OnePartitionGrpComp) ]

EncodePartitionListNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp3(message.notifHeaderComp)
        \o EncodeUIntBE(Len(message.partitionGrpComp), 1)
        \o message.pad7
        \o EncodePartitionGrpCompList(message.partitionGrpComp)

DecodePartitionListNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp3(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET noPartitions == ReadUIntBE(notifHeaderComp.rest, 1) IN IF ~noPartitions.ok THEN Fail ELSE
    LET pad7 == ReadBytes(noPartitions.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    LET partitionGrpComp == ReadPartitionGrpCompList(pad7.rest, noPartitions.value) IN IF ~partitionGrpComp.ok THEN Fail ELSE
    Ok([ pad2             |-> pad2.value,
         notifHeaderComp  |-> notifHeaderComp.value,
         pad7             |-> pad7.value,
         partitionGrpComp |-> partitionGrpComp.value ], partitionGrpComp.rest)

ZeroPartitionListNotification ==
    [ pad2             |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp  |-> ZeroNotifHeaderComp3,
      pad7             |-> [i \in 1 .. 7 |-> 0],
      partitionGrpComp |-> << >> ]

(* Partition List Notification at zero, then each field in turn at the values it is checked at *)
CheckedPartitionListNotification ==
    { ZeroPartitionListNotification }
        \cup { [ZeroPartitionListNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroPartitionListNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp3 }
        \cup { [ZeroPartitionListNotification EXCEPT !.pad7 = one] : one \in Sample(7) }
        \cup { [ZeroPartitionListNotification EXCEPT !.partitionGrpComp = one] : one \in SampleLists(OnePartitionGrpComp) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp7 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp7(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp7(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp7 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp7 ==
    { ZeroRbcHeaderComp7 }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp7 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Party Action Report: 74 bytes                                           *)
(***************************************************************************)

PartyActionReport ==
    [ pad2                             : Sample(2),
      rbcHeaderComp                    : RbcHeaderComp7,
      transactTime                     : Sample(8),
      tradeDate                        : Sample(4),
      requestingPartyIdExecutingTrader : Sample(4),
      partyIdExecutingUnit             : Sample(4),
      targetPartyIdExecutingUnit       : Sample(4),
      partyIdExecutingTrader           : Sample(4),
      requestingPartyIdExecutingSystem : Sample(4),
      marketId                         : Sample(2),
      orderDeletionInstruction         : Sample(1),
      partyActionType                  : Sample(1),
      requestingPartyIdEnteringFirm    : Sample(1),
      pad3                             : Sample(3) ]

EncodePartyActionReport(message) ==
    message.pad2
        \o EncodeRbcHeaderComp7(message.rbcHeaderComp)
        \o message.transactTime
        \o message.tradeDate
        \o message.requestingPartyIdExecutingTrader
        \o message.partyIdExecutingUnit
        \o message.targetPartyIdExecutingUnit
        \o message.partyIdExecutingTrader
        \o message.requestingPartyIdExecutingSystem
        \o message.marketId
        \o message.orderDeletionInstruction
        \o message.partyActionType
        \o message.requestingPartyIdEnteringFirm
        \o message.pad3

DecodePartyActionReport(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp7(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET requestingPartyIdExecutingTrader == ReadBytes(tradeDate.rest, 4) IN IF ~requestingPartyIdExecutingTrader.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(requestingPartyIdExecutingTrader.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET targetPartyIdExecutingUnit == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~targetPartyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(targetPartyIdExecutingUnit.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET requestingPartyIdExecutingSystem == ReadBytes(partyIdExecutingTrader.rest, 4) IN IF ~requestingPartyIdExecutingSystem.ok THEN Fail ELSE
    LET marketId == ReadBytes(requestingPartyIdExecutingSystem.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET orderDeletionInstruction == ReadBytes(marketId.rest, 1) IN IF ~orderDeletionInstruction.ok THEN Fail ELSE
    LET partyActionType == ReadBytes(orderDeletionInstruction.rest, 1) IN IF ~partyActionType.ok THEN Fail ELSE
    LET requestingPartyIdEnteringFirm == ReadBytes(partyActionType.rest, 1) IN IF ~requestingPartyIdEnteringFirm.ok THEN Fail ELSE
    LET pad3 == ReadBytes(requestingPartyIdEnteringFirm.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2                             |-> pad2.value,
         rbcHeaderComp                    |-> rbcHeaderComp.value,
         transactTime                     |-> transactTime.value,
         tradeDate                        |-> tradeDate.value,
         requestingPartyIdExecutingTrader |-> requestingPartyIdExecutingTrader.value,
         partyIdExecutingUnit             |-> partyIdExecutingUnit.value,
         targetPartyIdExecutingUnit       |-> targetPartyIdExecutingUnit.value,
         partyIdExecutingTrader           |-> partyIdExecutingTrader.value,
         requestingPartyIdExecutingSystem |-> requestingPartyIdExecutingSystem.value,
         marketId                         |-> marketId.value,
         orderDeletionInstruction         |-> orderDeletionInstruction.value,
         partyActionType                  |-> partyActionType.value,
         requestingPartyIdEnteringFirm    |-> requestingPartyIdEnteringFirm.value,
         pad3                             |-> pad3.value ], pad3.rest)

ZeroPartyActionReport ==
    [ pad2                             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                    |-> ZeroRbcHeaderComp7,
      transactTime                     |-> [i \in 1 .. 8 |-> 0],
      tradeDate                        |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingUnit             |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader           |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingSystem |-> [i \in 1 .. 4 |-> 0],
      marketId                         |-> [i \in 1 .. 2 |-> 0],
      orderDeletionInstruction         |-> [i \in 1 .. 1 |-> 0],
      partyActionType                  |-> [i \in 1 .. 1 |-> 0],
      requestingPartyIdEnteringFirm    |-> [i \in 1 .. 1 |-> 0],
      pad3                             |-> [i \in 1 .. 3 |-> 0] ]

(* Party Action Report at zero, then each field in turn at the values it is checked at *)
CheckedPartyActionReport ==
    { ZeroPartyActionReport }
        \cup { [ZeroPartyActionReport EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroPartyActionReport EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp7 }
        \cup { [ZeroPartyActionReport EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroPartyActionReport EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.requestingPartyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.targetPartyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.requestingPartyIdExecutingSystem = one] : one \in Sample(4) }
        \cup { [ZeroPartyActionReport EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroPartyActionReport EXCEPT !.orderDeletionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroPartyActionReport EXCEPT !.partyActionType = one] : one \in Sample(1) }
        \cup { [ZeroPartyActionReport EXCEPT !.requestingPartyIdEnteringFirm = one] : one \in Sample(1) }
        \cup { [ZeroPartyActionReport EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp8 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp8(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp8(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp8 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp8 ==
    { ZeroRbcHeaderComp8 }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp8 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Party Entitlements Update Report: 82 bytes                              *)
(***************************************************************************)

PartyEntitlementsUpdateReport ==
    [ pad2                             : Sample(2),
      rbcHeaderComp                    : RbcHeaderComp8,
      transactTime                     : Sample(8),
      tradeDate                        : Sample(4),
      partyDetailIdExecutingUnit       : Sample(4),
      requestingPartyIdExecutingSystem : Sample(4),
      marketId                         : Sample(2),
      listUpdateAction                 : Sample(1),
      requestingPartyEnteringFirm      : Sample(9),
      requestingPartyClearingFirm      : Sample(9),
      partyDetailStatus                : Sample(1),
      pad6                             : Sample(6) ]

EncodePartyEntitlementsUpdateReport(message) ==
    message.pad2
        \o EncodeRbcHeaderComp8(message.rbcHeaderComp)
        \o message.transactTime
        \o message.tradeDate
        \o message.partyDetailIdExecutingUnit
        \o message.requestingPartyIdExecutingSystem
        \o message.marketId
        \o message.listUpdateAction
        \o message.requestingPartyEnteringFirm
        \o message.requestingPartyClearingFirm
        \o message.partyDetailStatus
        \o message.pad6

DecodePartyEntitlementsUpdateReport(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp8(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET partyDetailIdExecutingUnit == ReadBytes(tradeDate.rest, 4) IN IF ~partyDetailIdExecutingUnit.ok THEN Fail ELSE
    LET requestingPartyIdExecutingSystem == ReadBytes(partyDetailIdExecutingUnit.rest, 4) IN IF ~requestingPartyIdExecutingSystem.ok THEN Fail ELSE
    LET marketId == ReadBytes(requestingPartyIdExecutingSystem.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET listUpdateAction == ReadBytes(marketId.rest, 1) IN IF ~listUpdateAction.ok THEN Fail ELSE
    LET requestingPartyEnteringFirm == ReadBytes(listUpdateAction.rest, 9) IN IF ~requestingPartyEnteringFirm.ok THEN Fail ELSE
    LET requestingPartyClearingFirm == ReadBytes(requestingPartyEnteringFirm.rest, 9) IN IF ~requestingPartyClearingFirm.ok THEN Fail ELSE
    LET partyDetailStatus == ReadBytes(requestingPartyClearingFirm.rest, 1) IN IF ~partyDetailStatus.ok THEN Fail ELSE
    LET pad6 == ReadBytes(partyDetailStatus.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                             |-> pad2.value,
         rbcHeaderComp                    |-> rbcHeaderComp.value,
         transactTime                     |-> transactTime.value,
         tradeDate                        |-> tradeDate.value,
         partyDetailIdExecutingUnit       |-> partyDetailIdExecutingUnit.value,
         requestingPartyIdExecutingSystem |-> requestingPartyIdExecutingSystem.value,
         marketId                         |-> marketId.value,
         listUpdateAction                 |-> listUpdateAction.value,
         requestingPartyEnteringFirm      |-> requestingPartyEnteringFirm.value,
         requestingPartyClearingFirm      |-> requestingPartyClearingFirm.value,
         partyDetailStatus                |-> partyDetailStatus.value,
         pad6                             |-> pad6.value ], pad6.rest)

ZeroPartyEntitlementsUpdateReport ==
    [ pad2                             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                    |-> ZeroRbcHeaderComp8,
      transactTime                     |-> [i \in 1 .. 8 |-> 0],
      tradeDate                        |-> [i \in 1 .. 4 |-> 0],
      partyDetailIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingSystem |-> [i \in 1 .. 4 |-> 0],
      marketId                         |-> [i \in 1 .. 2 |-> 0],
      listUpdateAction                 |-> [i \in 1 .. 1 |-> 0],
      requestingPartyEnteringFirm      |-> [i \in 1 .. 9 |-> 0],
      requestingPartyClearingFirm      |-> [i \in 1 .. 9 |-> 0],
      partyDetailStatus                |-> [i \in 1 .. 1 |-> 0],
      pad6                             |-> [i \in 1 .. 6 |-> 0] ]

(* Party Entitlements Update Report at zero, then each field in turn at the values it is checked at *)
CheckedPartyEntitlementsUpdateReport ==
    { ZeroPartyEntitlementsUpdateReport }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp8 }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.partyDetailIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.requestingPartyIdExecutingSystem = one] : one \in Sample(4) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.listUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.requestingPartyEnteringFirm = one] : one \in Sample(9) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.requestingPartyClearingFirm = one] : one \in Sample(9) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.partyDetailStatus = one] : one \in Sample(1) }
        \cup { [ZeroPartyEntitlementsUpdateReport EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp3 ==
    [ requestTime  : Sample(8),
      sendingTime  : Sample(8),
      msgSeqNum    : Sample(4),
      lastFragment : Sample(1),
      pad3         : Sample(3) ]

EncodeResponseHeaderComp3(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeResponseHeaderComp3(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime  |-> requestTime.value,
         sendingTime  |-> sendingTime.value,
         msgSeqNum    |-> msgSeqNum.value,
         lastFragment |-> lastFragment.value,
         pad3         |-> pad3.value ], pad3.rest)

ZeroResponseHeaderComp3 ==
    [ requestTime  |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad3         |-> [i \in 1 .. 3 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp3 ==
    { ZeroResponseHeaderComp3 }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderComp3 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Reject                                                                  *)
(***************************************************************************)

Reject ==
    [ pad2                : Sample(2),
      responseHeaderComp  : ResponseHeaderComp3,
      sessionRejectReason : Sample(4),
      sessionStatus       : Sample(1),
      varText             : SampleBytes,
      alignmentPadding    : SampleBytes ]

EncodeReject(message) ==
    message.pad2
        \o EncodeResponseHeaderComp3(message.responseHeaderComp)
        \o message.sessionRejectReason
        \o EncodeUIntLE(Len(message.varText), 2)
        \o message.sessionStatus
        \o message.varText
        \o message.alignmentPadding

DecodeReject(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp3(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET sessionRejectReason == ReadBytes(responseHeaderComp.rest, 4) IN IF ~sessionRejectReason.ok THEN Fail ELSE
    LET varTextLen == ReadUIntLE(sessionRejectReason.rest, 2) IN IF ~varTextLen.ok THEN Fail ELSE
    LET sessionStatus == ReadBytes(varTextLen.rest, 1) IN IF ~sessionStatus.ok THEN Fail ELSE
    LET varText == ReadBytes(sessionStatus.rest, varTextLen.value) IN IF ~varText.ok THEN Fail ELSE
    LET alignmentPadding == Ok(varText.rest, << >>) IN IF ~alignmentPadding.ok THEN Fail ELSE
    Ok([ pad2                |-> pad2.value,
         responseHeaderComp  |-> responseHeaderComp.value,
         sessionRejectReason |-> sessionRejectReason.value,
         sessionStatus       |-> sessionStatus.value,
         varText             |-> varText.value,
         alignmentPadding    |-> alignmentPadding.value ], alignmentPadding.rest)

ZeroReject ==
    [ pad2                |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp  |-> ZeroResponseHeaderComp3,
      sessionRejectReason |-> [i \in 1 .. 4 |-> 0],
      sessionStatus       |-> [i \in 1 .. 1 |-> 0],
      varText             |-> << >>,
      alignmentPadding    |-> << >> ]

(* Reject at zero, then each field in turn at the values it is checked at *)
CheckedReject ==
    { ZeroReject }
        \cup { [ZeroReject EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroReject EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp3 }
        \cup { [ZeroReject EXCEPT !.sessionRejectReason = one] : one \in Sample(4) }
        \cup { [ZeroReject EXCEPT !.sessionStatus = one] : one \in Sample(1) }
        \cup { [ZeroReject EXCEPT !.varText = one] : one \in SampleBytes }
        \cup { [ZeroReject EXCEPT !.alignmentPadding = one] : one \in SampleBytes }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp4 ==
    [ requestTime  : Sample(8),
      sendingTime  : Sample(8),
      msgSeqNum    : Sample(4),
      lastFragment : Sample(1),
      pad3         : Sample(3) ]

EncodeResponseHeaderComp4(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeResponseHeaderComp4(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime  |-> requestTime.value,
         sendingTime  |-> sendingTime.value,
         msgSeqNum    |-> msgSeqNum.value,
         lastFragment |-> lastFragment.value,
         pad3         |-> pad3.value ], pad3.rest)

ZeroResponseHeaderComp4 ==
    [ requestTime  |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad3         |-> [i \in 1 .. 3 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp4 ==
    { ZeroResponseHeaderComp4 }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderComp4 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Retransmit Response: 50 bytes                                           *)
(***************************************************************************)

RetransmitResponse ==
    [ pad2                  : Sample(2),
      responseHeaderComp    : ResponseHeaderComp4,
      applEndSeqNum         : Sample(8),
      refApplLastSeqNum     : Sample(8),
      applTotalMessageCount : Sample(2),
      pad6                  : Sample(6) ]

EncodeRetransmitResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp4(message.responseHeaderComp)
        \o message.applEndSeqNum
        \o message.refApplLastSeqNum
        \o message.applTotalMessageCount
        \o message.pad6

DecodeRetransmitResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp4(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET applEndSeqNum == ReadBytes(responseHeaderComp.rest, 8) IN IF ~applEndSeqNum.ok THEN Fail ELSE
    LET refApplLastSeqNum == ReadBytes(applEndSeqNum.rest, 8) IN IF ~refApplLastSeqNum.ok THEN Fail ELSE
    LET applTotalMessageCount == ReadBytes(refApplLastSeqNum.rest, 2) IN IF ~applTotalMessageCount.ok THEN Fail ELSE
    LET pad6 == ReadBytes(applTotalMessageCount.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                  |-> pad2.value,
         responseHeaderComp    |-> responseHeaderComp.value,
         applEndSeqNum         |-> applEndSeqNum.value,
         refApplLastSeqNum     |-> refApplLastSeqNum.value,
         applTotalMessageCount |-> applTotalMessageCount.value,
         pad6                  |-> pad6.value ], pad6.rest)

ZeroRetransmitResponse ==
    [ pad2                  |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp    |-> ZeroResponseHeaderComp4,
      applEndSeqNum         |-> [i \in 1 .. 8 |-> 0],
      refApplLastSeqNum     |-> [i \in 1 .. 8 |-> 0],
      applTotalMessageCount |-> [i \in 1 .. 2 |-> 0],
      pad6                  |-> [i \in 1 .. 6 |-> 0] ]

(* Retransmit Response at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitResponse ==
    { ZeroRetransmitResponse }
        \cup { [ZeroRetransmitResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp4 }
        \cup { [ZeroRetransmitResponse EXCEPT !.applEndSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitResponse EXCEPT !.refApplLastSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitResponse EXCEPT !.applTotalMessageCount = one] : one \in Sample(2) }
        \cup { [ZeroRetransmitResponse EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp9 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp9(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp9(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp9 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp9 ==
    { ZeroRbcHeaderComp9 }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp9 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Rfq Notification: 74 bytes                                              *)
(***************************************************************************)

RfqNotification ==
    [ pad2                   : Sample(2),
      rbcHeaderComp          : RbcHeaderComp9,
      securityId             : Sample(8),
      orderQty               : Sample(8),
      execId                 : Sample(8),
      marketSegmentId        : Sample(4),
      partyIdSessionId       : Sample(4),
      partyIdExecutingTrader : Sample(4),
      side                   : Sample(1),
      pad3                   : Sample(3) ]

EncodeRfqNotification(message) ==
    message.pad2
        \o EncodeRbcHeaderComp9(message.rbcHeaderComp)
        \o message.securityId
        \o message.orderQty
        \o message.execId
        \o message.marketSegmentId
        \o message.partyIdSessionId
        \o message.partyIdExecutingTrader
        \o message.side
        \o message.pad3

DecodeRfqNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp9(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET securityId == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET execId == ReadBytes(orderQty.rest, 8) IN IF ~execId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(execId.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET partyIdSessionId == ReadBytes(marketSegmentId.rest, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET partyIdExecutingTrader == ReadBytes(partyIdSessionId.rest, 4) IN IF ~partyIdExecutingTrader.ok THEN Fail ELSE
    LET side == ReadBytes(partyIdExecutingTrader.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET pad3 == ReadBytes(side.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2                   |-> pad2.value,
         rbcHeaderComp          |-> rbcHeaderComp.value,
         securityId             |-> securityId.value,
         orderQty               |-> orderQty.value,
         execId                 |-> execId.value,
         marketSegmentId        |-> marketSegmentId.value,
         partyIdSessionId       |-> partyIdSessionId.value,
         partyIdExecutingTrader |-> partyIdExecutingTrader.value,
         side                   |-> side.value,
         pad3                   |-> pad3.value ], pad3.rest)

ZeroRfqNotification ==
    [ pad2                   |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp          |-> ZeroRbcHeaderComp9,
      securityId             |-> [i \in 1 .. 8 |-> 0],
      orderQty               |-> [i \in 1 .. 8 |-> 0],
      execId                 |-> [i \in 1 .. 8 |-> 0],
      marketSegmentId        |-> [i \in 1 .. 4 |-> 0],
      partyIdSessionId       |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingTrader |-> [i \in 1 .. 4 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      pad3                   |-> [i \in 1 .. 3 |-> 0] ]

(* Rfq Notification at zero, then each field in turn at the values it is checked at *)
CheckedRfqNotification ==
    { ZeroRfqNotification }
        \cup { [ZeroRfqNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRfqNotification EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp9 }
        \cup { [ZeroRfqNotification EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotification EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotification EXCEPT !.execId = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotification EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroRfqNotification EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroRfqNotification EXCEPT !.partyIdExecutingTrader = one] : one \in Sample(4) }
        \cup { [ZeroRfqNotification EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroRfqNotification EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp10 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp10(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp10(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp10 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp10 ==
    { ZeroRbcHeaderComp10 }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp10 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Risk Notification Broadcast: 82 bytes                                   *)
(***************************************************************************)

RiskNotificationBroadcast ==
    [ pad2                             : Sample(2),
      rbcHeaderComp                    : RbcHeaderComp10,
      transactTime                     : Sample(8),
      tradeDate                        : Sample(4),
      partyDetailIdExecutingUnit       : Sample(4),
      targetPartyIdExecutingUnit       : Sample(4),
      requestingPartyIdExecutingSystem : Sample(4),
      marketId                         : Sample(2),
      inventoryCheckType               : Sample(1),
      listUpdateAction                 : Sample(1),
      riskLimitAction                  : Sample(1),
      requestingPartyEnteringFirm      : Sample(9),
      requestingPartyClearingFirm      : Sample(9),
      pad1                             : Sample(1) ]

EncodeRiskNotificationBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp10(message.rbcHeaderComp)
        \o message.transactTime
        \o message.tradeDate
        \o message.partyDetailIdExecutingUnit
        \o message.targetPartyIdExecutingUnit
        \o message.requestingPartyIdExecutingSystem
        \o message.marketId
        \o message.inventoryCheckType
        \o message.listUpdateAction
        \o message.riskLimitAction
        \o message.requestingPartyEnteringFirm
        \o message.requestingPartyClearingFirm
        \o message.pad1

DecodeRiskNotificationBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp10(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET partyDetailIdExecutingUnit == ReadBytes(tradeDate.rest, 4) IN IF ~partyDetailIdExecutingUnit.ok THEN Fail ELSE
    LET targetPartyIdExecutingUnit == ReadBytes(partyDetailIdExecutingUnit.rest, 4) IN IF ~targetPartyIdExecutingUnit.ok THEN Fail ELSE
    LET requestingPartyIdExecutingSystem == ReadBytes(targetPartyIdExecutingUnit.rest, 4) IN IF ~requestingPartyIdExecutingSystem.ok THEN Fail ELSE
    LET marketId == ReadBytes(requestingPartyIdExecutingSystem.rest, 2) IN IF ~marketId.ok THEN Fail ELSE
    LET inventoryCheckType == ReadBytes(marketId.rest, 1) IN IF ~inventoryCheckType.ok THEN Fail ELSE
    LET listUpdateAction == ReadBytes(inventoryCheckType.rest, 1) IN IF ~listUpdateAction.ok THEN Fail ELSE
    LET riskLimitAction == ReadBytes(listUpdateAction.rest, 1) IN IF ~riskLimitAction.ok THEN Fail ELSE
    LET requestingPartyEnteringFirm == ReadBytes(riskLimitAction.rest, 9) IN IF ~requestingPartyEnteringFirm.ok THEN Fail ELSE
    LET requestingPartyClearingFirm == ReadBytes(requestingPartyEnteringFirm.rest, 9) IN IF ~requestingPartyClearingFirm.ok THEN Fail ELSE
    LET pad1 == ReadBytes(requestingPartyClearingFirm.rest, 1) IN IF ~pad1.ok THEN Fail ELSE
    Ok([ pad2                             |-> pad2.value,
         rbcHeaderComp                    |-> rbcHeaderComp.value,
         transactTime                     |-> transactTime.value,
         tradeDate                        |-> tradeDate.value,
         partyDetailIdExecutingUnit       |-> partyDetailIdExecutingUnit.value,
         targetPartyIdExecutingUnit       |-> targetPartyIdExecutingUnit.value,
         requestingPartyIdExecutingSystem |-> requestingPartyIdExecutingSystem.value,
         marketId                         |-> marketId.value,
         inventoryCheckType               |-> inventoryCheckType.value,
         listUpdateAction                 |-> listUpdateAction.value,
         riskLimitAction                  |-> riskLimitAction.value,
         requestingPartyEnteringFirm      |-> requestingPartyEnteringFirm.value,
         requestingPartyClearingFirm      |-> requestingPartyClearingFirm.value,
         pad1                             |-> pad1.value ], pad1.rest)

ZeroRiskNotificationBroadcast ==
    [ pad2                             |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp                    |-> ZeroRbcHeaderComp10,
      transactTime                     |-> [i \in 1 .. 8 |-> 0],
      tradeDate                        |-> [i \in 1 .. 4 |-> 0],
      partyDetailIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      targetPartyIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      requestingPartyIdExecutingSystem |-> [i \in 1 .. 4 |-> 0],
      marketId                         |-> [i \in 1 .. 2 |-> 0],
      inventoryCheckType               |-> [i \in 1 .. 1 |-> 0],
      listUpdateAction                 |-> [i \in 1 .. 1 |-> 0],
      riskLimitAction                  |-> [i \in 1 .. 1 |-> 0],
      requestingPartyEnteringFirm      |-> [i \in 1 .. 9 |-> 0],
      requestingPartyClearingFirm      |-> [i \in 1 .. 9 |-> 0],
      pad1                             |-> [i \in 1 .. 1 |-> 0] ]

(* Risk Notification Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedRiskNotificationBroadcast ==
    { ZeroRiskNotificationBroadcast }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp10 }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.partyDetailIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.targetPartyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.requestingPartyIdExecutingSystem = one] : one \in Sample(4) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.marketId = one] : one \in Sample(2) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.inventoryCheckType = one] : one \in Sample(1) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.listUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.riskLimitAction = one] : one \in Sample(1) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.requestingPartyEnteringFirm = one] : one \in Sample(9) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.requestingPartyClearingFirm = one] : one \in Sample(9) }
        \cup { [ZeroRiskNotificationBroadcast EXCEPT !.pad1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp4 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp4(message) ==
    message.sendingTime

DecodeNotifHeaderComp4(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp4 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp4 ==
    { ZeroNotifHeaderComp4 }
        \cup { [ZeroNotifHeaderComp4 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Service Availability Market Broadcast: 18 bytes                         *)
(***************************************************************************)

ServiceAvailabilityMarketBroadcast ==
    [ pad2                                    : Sample(2),
      notifHeaderComp                         : NotifHeaderComp4,
      riskControlRtmServiceStatus             : Sample(1),
      marketwideAnalyticsAndRiskServiceStatus : Sample(1),
      pad6                                    : Sample(6) ]

EncodeServiceAvailabilityMarketBroadcast(message) ==
    message.pad2
        \o EncodeNotifHeaderComp4(message.notifHeaderComp)
        \o message.riskControlRtmServiceStatus
        \o message.marketwideAnalyticsAndRiskServiceStatus
        \o message.pad6

DecodeServiceAvailabilityMarketBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp4(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET riskControlRtmServiceStatus == ReadBytes(notifHeaderComp.rest, 1) IN IF ~riskControlRtmServiceStatus.ok THEN Fail ELSE
    LET marketwideAnalyticsAndRiskServiceStatus == ReadBytes(riskControlRtmServiceStatus.rest, 1) IN IF ~marketwideAnalyticsAndRiskServiceStatus.ok THEN Fail ELSE
    LET pad6 == ReadBytes(marketwideAnalyticsAndRiskServiceStatus.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    Ok([ pad2                                    |-> pad2.value,
         notifHeaderComp                         |-> notifHeaderComp.value,
         riskControlRtmServiceStatus             |-> riskControlRtmServiceStatus.value,
         marketwideAnalyticsAndRiskServiceStatus |-> marketwideAnalyticsAndRiskServiceStatus.value,
         pad6                                    |-> pad6.value ], pad6.rest)

ZeroServiceAvailabilityMarketBroadcast ==
    [ pad2                                    |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp                         |-> ZeroNotifHeaderComp4,
      riskControlRtmServiceStatus             |-> [i \in 1 .. 1 |-> 0],
      marketwideAnalyticsAndRiskServiceStatus |-> [i \in 1 .. 1 |-> 0],
      pad6                                    |-> [i \in 1 .. 6 |-> 0] ]

(* Service Availability Market Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedServiceAvailabilityMarketBroadcast ==
    { ZeroServiceAvailabilityMarketBroadcast }
        \cup { [ZeroServiceAvailabilityMarketBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroServiceAvailabilityMarketBroadcast EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp4 }
        \cup { [ZeroServiceAvailabilityMarketBroadcast EXCEPT !.riskControlRtmServiceStatus = one] : one \in Sample(1) }
        \cup { [ZeroServiceAvailabilityMarketBroadcast EXCEPT !.marketwideAnalyticsAndRiskServiceStatus = one] : one \in Sample(1) }
        \cup { [ZeroServiceAvailabilityMarketBroadcast EXCEPT !.pad6 = one] : one \in Sample(6) }

(***************************************************************************)
(* Notif Header Comp: 8 bytes                                              *)
(***************************************************************************)

NotifHeaderComp5 ==
    [ sendingTime : Sample(8) ]

EncodeNotifHeaderComp5(message) ==
    message.sendingTime

DecodeNotifHeaderComp5(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroNotifHeaderComp5 ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Notif Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedNotifHeaderComp5 ==
    { ZeroNotifHeaderComp5 }
        \cup { [ZeroNotifHeaderComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Sessions Grp Comp: 48 bytes                                             *)
(***************************************************************************)

SessionsGrpComp ==
    [ partyIdSessionId           : Sample(4),
      partyIdExecutingUnit       : Sample(4),
      partyIdSponsoredAccessUnit : Sample(4),
      sessionMode                : Sample(1),
      partyExecutingFirm         : Sample(5),
      partySponsoredAccessUnit   : Sample(30) ]

EncodeSessionsGrpComp(message) ==
    message.partyIdSessionId
        \o message.partyIdExecutingUnit
        \o message.partyIdSponsoredAccessUnit
        \o message.sessionMode
        \o message.partyExecutingFirm
        \o message.partySponsoredAccessUnit

DecodeSessionsGrpComp(bytes) ==
    LET partyIdSessionId == ReadBytes(bytes, 4) IN IF ~partyIdSessionId.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(partyIdSessionId.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdSponsoredAccessUnit == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdSponsoredAccessUnit.ok THEN Fail ELSE
    LET sessionMode == ReadBytes(partyIdSponsoredAccessUnit.rest, 1) IN IF ~sessionMode.ok THEN Fail ELSE
    LET partyExecutingFirm == ReadBytes(sessionMode.rest, 5) IN IF ~partyExecutingFirm.ok THEN Fail ELSE
    LET partySponsoredAccessUnit == ReadBytes(partyExecutingFirm.rest, 30) IN IF ~partySponsoredAccessUnit.ok THEN Fail ELSE
    Ok([ partyIdSessionId           |-> partyIdSessionId.value,
         partyIdExecutingUnit       |-> partyIdExecutingUnit.value,
         partyIdSponsoredAccessUnit |-> partyIdSponsoredAccessUnit.value,
         sessionMode                |-> sessionMode.value,
         partyExecutingFirm         |-> partyExecutingFirm.value,
         partySponsoredAccessUnit   |-> partySponsoredAccessUnit.value ], partySponsoredAccessUnit.rest)

ZeroSessionsGrpComp ==
    [ partyIdSessionId           |-> [i \in 1 .. 4 |-> 0],
      partyIdExecutingUnit       |-> [i \in 1 .. 4 |-> 0],
      partyIdSponsoredAccessUnit |-> [i \in 1 .. 4 |-> 0],
      sessionMode                |-> [i \in 1 .. 1 |-> 0],
      partyExecutingFirm         |-> [i \in 1 .. 5 |-> 0],
      partySponsoredAccessUnit   |-> [i \in 1 .. 30 |-> 0] ]

(* Sessions Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedSessionsGrpComp ==
    { ZeroSessionsGrpComp }
        \cup { [ZeroSessionsGrpComp EXCEPT !.partyIdSessionId = one] : one \in Sample(4) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.partyIdSponsoredAccessUnit = one] : one \in Sample(4) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.sessionMode = one] : one \in Sample(1) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.partyExecutingFirm = one] : one \in Sample(5) }
        \cup { [ZeroSessionsGrpComp EXCEPT !.partySponsoredAccessUnit = one] : one \in Sample(30) }

(* A run of Sessions Grp Comp, written one after another *)
RECURSIVE EncodeSessionsGrpCompList(_)
EncodeSessionsGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSessionsGrpComp(Head(messages)) \o EncodeSessionsGrpCompList(Tail(messages))

(* As many Sessions Grp Comp as the field that counts them says *)
RECURSIVE ReadSessionsGrpCompList(_, _)
ReadSessionsGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSessionsGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSessionsGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Sessions Grp Comp of each kind, for the lists that carry them *)
OneSessionsGrpComp == { ZeroSessionsGrpComp }

(***************************************************************************)
(* Session List Notification                                               *)
(***************************************************************************)

SessionListNotification ==
    [ pad2            : Sample(2),
      notifHeaderComp : NotifHeaderComp5,
      pad6            : Sample(6),
      sessionsGrpComp : SampleLists(OneSessionsGrpComp) ]

EncodeSessionListNotification(message) ==
    message.pad2
        \o EncodeNotifHeaderComp5(message.notifHeaderComp)
        \o EncodeUIntLE(Len(message.sessionsGrpComp), 2)
        \o message.pad6
        \o EncodeSessionsGrpCompList(message.sessionsGrpComp)

DecodeSessionListNotification(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET notifHeaderComp == DecodeNotifHeaderComp5(pad2.rest) IN IF ~notifHeaderComp.ok THEN Fail ELSE
    LET noSessions == ReadUIntLE(notifHeaderComp.rest, 2) IN IF ~noSessions.ok THEN Fail ELSE
    LET pad6 == ReadBytes(noSessions.rest, 6) IN IF ~pad6.ok THEN Fail ELSE
    LET sessionsGrpComp == ReadSessionsGrpCompList(pad6.rest, noSessions.value) IN IF ~sessionsGrpComp.ok THEN Fail ELSE
    Ok([ pad2            |-> pad2.value,
         notifHeaderComp |-> notifHeaderComp.value,
         pad6            |-> pad6.value,
         sessionsGrpComp |-> sessionsGrpComp.value ], sessionsGrpComp.rest)

ZeroSessionListNotification ==
    [ pad2            |-> [i \in 1 .. 2 |-> 0],
      notifHeaderComp |-> ZeroNotifHeaderComp5,
      pad6            |-> [i \in 1 .. 6 |-> 0],
      sessionsGrpComp |-> << >> ]

(* Session List Notification at zero, then each field in turn at the values it is checked at *)
CheckedSessionListNotification ==
    { ZeroSessionListNotification }
        \cup { [ZeroSessionListNotification EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSessionListNotification EXCEPT !.notifHeaderComp = one] : one \in CheckedNotifHeaderComp5 }
        \cup { [ZeroSessionListNotification EXCEPT !.pad6 = one] : one \in Sample(6) }
        \cup { [ZeroSessionListNotification EXCEPT !.sessionsGrpComp = one] : one \in SampleLists(OneSessionsGrpComp) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp11 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp11(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp11(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp11 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp11 ==
    { ZeroRbcHeaderComp11 }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp11 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Session Status Broadcast: 58 bytes                                      *)
(***************************************************************************)

SessionStatusBroadcast ==
    [ pad2              : Sample(2),
      rbcHeaderComp     : RbcHeaderComp11,
      refApplLastSeqNum : Sample(8),
      tradeDate         : Sample(4),
      marketSegmentId   : Sample(4),
      tradSesEvent      : Sample(1),
      pad7              : Sample(7) ]

EncodeSessionStatusBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp11(message.rbcHeaderComp)
        \o message.refApplLastSeqNum
        \o message.tradeDate
        \o message.marketSegmentId
        \o message.tradSesEvent
        \o message.pad7

DecodeSessionStatusBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp11(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET refApplLastSeqNum == ReadBytes(rbcHeaderComp.rest, 8) IN IF ~refApplLastSeqNum.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(refApplLastSeqNum.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(tradeDate.rest, 4) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    LET pad7 == ReadBytes(tradSesEvent.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    Ok([ pad2              |-> pad2.value,
         rbcHeaderComp     |-> rbcHeaderComp.value,
         refApplLastSeqNum |-> refApplLastSeqNum.value,
         tradeDate         |-> tradeDate.value,
         marketSegmentId   |-> marketSegmentId.value,
         tradSesEvent      |-> tradSesEvent.value,
         pad7              |-> pad7.value ], pad7.rest)

ZeroSessionStatusBroadcast ==
    [ pad2              |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp     |-> ZeroRbcHeaderComp11,
      refApplLastSeqNum |-> [i \in 1 .. 8 |-> 0],
      tradeDate         |-> [i \in 1 .. 4 |-> 0],
      marketSegmentId   |-> [i \in 1 .. 4 |-> 0],
      tradSesEvent      |-> [i \in 1 .. 1 |-> 0],
      pad7              |-> [i \in 1 .. 7 |-> 0] ]

(* Session Status Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedSessionStatusBroadcast ==
    { ZeroSessionStatusBroadcast }
        \cup { [ZeroSessionStatusBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroSessionStatusBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp11 }
        \cup { [ZeroSessionStatusBroadcast EXCEPT !.refApplLastSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroSessionStatusBroadcast EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroSessionStatusBroadcast EXCEPT !.marketSegmentId = one] : one \in Sample(4) }
        \cup { [ZeroSessionStatusBroadcast EXCEPT !.tradSesEvent = one] : one \in Sample(1) }
        \cup { [ZeroSessionStatusBroadcast EXCEPT !.pad7 = one] : one \in Sample(7) }

(***************************************************************************)
(* Rbc Header Comp: 32 bytes                                               *)
(***************************************************************************)

RbcHeaderComp12 ==
    [ sendingTime          : Sample(8),
      applSeqNum           : Sample(8),
      partyIdExecutingUnit : Sample(4),
      partyIdGroup         : Sample(4),
      partitionId          : Sample(2),
      applResendFlag       : Sample(1),
      applId               : Sample(1),
      lastFragment         : Sample(1),
      pad3                 : Sample(3) ]

EncodeRbcHeaderComp12(message) ==
    message.sendingTime
        \o message.applSeqNum
        \o message.partyIdExecutingUnit
        \o message.partyIdGroup
        \o message.partitionId
        \o message.applResendFlag
        \o message.applId
        \o message.lastFragment
        \o message.pad3

DecodeRbcHeaderComp12(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET applSeqNum == ReadBytes(sendingTime.rest, 8) IN IF ~applSeqNum.ok THEN Fail ELSE
    LET partyIdExecutingUnit == ReadBytes(applSeqNum.rest, 4) IN IF ~partyIdExecutingUnit.ok THEN Fail ELSE
    LET partyIdGroup == ReadBytes(partyIdExecutingUnit.rest, 4) IN IF ~partyIdGroup.ok THEN Fail ELSE
    LET partitionId == ReadBytes(partyIdGroup.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET applResendFlag == ReadBytes(partitionId.rest, 1) IN IF ~applResendFlag.ok THEN Fail ELSE
    LET applId == ReadBytes(applResendFlag.rest, 1) IN IF ~applId.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(applId.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ sendingTime          |-> sendingTime.value,
         applSeqNum           |-> applSeqNum.value,
         partyIdExecutingUnit |-> partyIdExecutingUnit.value,
         partyIdGroup         |-> partyIdGroup.value,
         partitionId          |-> partitionId.value,
         applResendFlag       |-> applResendFlag.value,
         applId               |-> applId.value,
         lastFragment         |-> lastFragment.value,
         pad3                 |-> pad3.value ], pad3.rest)

ZeroRbcHeaderComp12 ==
    [ sendingTime          |-> [i \in 1 .. 8 |-> 0],
      applSeqNum           |-> [i \in 1 .. 8 |-> 0],
      partyIdExecutingUnit |-> [i \in 1 .. 4 |-> 0],
      partyIdGroup         |-> [i \in 1 .. 4 |-> 0],
      partitionId          |-> [i \in 1 .. 2 |-> 0],
      applResendFlag       |-> [i \in 1 .. 1 |-> 0],
      applId               |-> [i \in 1 .. 1 |-> 0],
      lastFragment         |-> [i \in 1 .. 1 |-> 0],
      pad3                 |-> [i \in 1 .. 3 |-> 0] ]

(* Rbc Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedRbcHeaderComp12 ==
    { ZeroRbcHeaderComp12 }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.applSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.partyIdExecutingUnit = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.partyIdGroup = one] : one \in Sample(4) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.applResendFlag = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.applId = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroRbcHeaderComp12 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Status Broadcast: 42 bytes                                              *)
(***************************************************************************)

StatusBroadcast ==
    [ pad2          : Sample(2),
      rbcHeaderComp : RbcHeaderComp12,
      tradeDate     : Sample(4),
      tradSesEvent  : Sample(1),
      pad3          : Sample(3) ]

EncodeStatusBroadcast(message) ==
    message.pad2
        \o EncodeRbcHeaderComp12(message.rbcHeaderComp)
        \o message.tradeDate
        \o message.tradSesEvent
        \o message.pad3

DecodeStatusBroadcast(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET rbcHeaderComp == DecodeRbcHeaderComp12(pad2.rest) IN IF ~rbcHeaderComp.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(rbcHeaderComp.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(tradeDate.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    LET pad3 == ReadBytes(tradSesEvent.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ pad2          |-> pad2.value,
         rbcHeaderComp |-> rbcHeaderComp.value,
         tradeDate     |-> tradeDate.value,
         tradSesEvent  |-> tradSesEvent.value,
         pad3          |-> pad3.value ], pad3.rest)

ZeroStatusBroadcast ==
    [ pad2          |-> [i \in 1 .. 2 |-> 0],
      rbcHeaderComp |-> ZeroRbcHeaderComp12,
      tradeDate     |-> [i \in 1 .. 4 |-> 0],
      tradSesEvent  |-> [i \in 1 .. 1 |-> 0],
      pad3          |-> [i \in 1 .. 3 |-> 0] ]

(* Status Broadcast at zero, then each field in turn at the values it is checked at *)
CheckedStatusBroadcast ==
    { ZeroStatusBroadcast }
        \cup { [ZeroStatusBroadcast EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroStatusBroadcast EXCEPT !.rbcHeaderComp = one] : one \in CheckedRbcHeaderComp12 }
        \cup { [ZeroStatusBroadcast EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroStatusBroadcast EXCEPT !.tradSesEvent = one] : one \in Sample(1) }
        \cup { [ZeroStatusBroadcast EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp5 ==
    [ requestTime  : Sample(8),
      sendingTime  : Sample(8),
      msgSeqNum    : Sample(4),
      lastFragment : Sample(1),
      pad3         : Sample(3) ]

EncodeResponseHeaderComp5(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeResponseHeaderComp5(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime  |-> requestTime.value,
         sendingTime  |-> sendingTime.value,
         msgSeqNum    |-> msgSeqNum.value,
         lastFragment |-> lastFragment.value,
         pad3         |-> pad3.value ], pad3.rest)

ZeroResponseHeaderComp5 ==
    [ requestTime  |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad3         |-> [i \in 1 .. 3 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp5 ==
    { ZeroResponseHeaderComp5 }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderComp5 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Matching Engine Status Grp Comp: 8 bytes                                *)
(***************************************************************************)

MatchingEngineStatusGrpComp ==
    [ partitionId          : Sample(2),
      matchingEngineStatus : Sample(1),
      pad5                 : Sample(5) ]

EncodeMatchingEngineStatusGrpComp(message) ==
    message.partitionId
        \o message.matchingEngineStatus
        \o message.pad5

DecodeMatchingEngineStatusGrpComp(bytes) ==
    LET partitionId == ReadBytes(bytes, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET matchingEngineStatus == ReadBytes(partitionId.rest, 1) IN IF ~matchingEngineStatus.ok THEN Fail ELSE
    LET pad5 == ReadBytes(matchingEngineStatus.rest, 5) IN IF ~pad5.ok THEN Fail ELSE
    Ok([ partitionId          |-> partitionId.value,
         matchingEngineStatus |-> matchingEngineStatus.value,
         pad5                 |-> pad5.value ], pad5.rest)

ZeroMatchingEngineStatusGrpComp ==
    [ partitionId          |-> [i \in 1 .. 2 |-> 0],
      matchingEngineStatus |-> [i \in 1 .. 1 |-> 0],
      pad5                 |-> [i \in 1 .. 5 |-> 0] ]

(* Matching Engine Status Grp Comp at zero, then each field in turn at the values it is checked at *)
CheckedMatchingEngineStatusGrpComp ==
    { ZeroMatchingEngineStatusGrpComp }
        \cup { [ZeroMatchingEngineStatusGrpComp EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroMatchingEngineStatusGrpComp EXCEPT !.matchingEngineStatus = one] : one \in Sample(1) }
        \cup { [ZeroMatchingEngineStatusGrpComp EXCEPT !.pad5 = one] : one \in Sample(5) }

(* A run of Matching Engine Status Grp Comp, written one after another *)
RECURSIVE EncodeMatchingEngineStatusGrpCompList(_)
EncodeMatchingEngineStatusGrpCompList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMatchingEngineStatusGrpComp(Head(messages)) \o EncodeMatchingEngineStatusGrpCompList(Tail(messages))

(* As many Matching Engine Status Grp Comp as the field that counts them says *)
RECURSIVE ReadMatchingEngineStatusGrpCompList(_, _)
ReadMatchingEngineStatusGrpCompList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMatchingEngineStatusGrpComp(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMatchingEngineStatusGrpCompList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Matching Engine Status Grp Comp of each kind, for the lists that carry them *)
OneMatchingEngineStatusGrpComp == { ZeroMatchingEngineStatusGrpComp }

(***************************************************************************)
(* Trading Action Response                                                 *)
(***************************************************************************)

TradingActionResponse ==
    [ pad2                        : Sample(2),
      responseHeaderComp          : ResponseHeaderComp5,
      pad7                        : Sample(7),
      matchingEngineStatusGrpComp : SampleLists(OneMatchingEngineStatusGrpComp) ]

EncodeTradingActionResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp5(message.responseHeaderComp)
        \o EncodeUIntBE(Len(message.matchingEngineStatusGrpComp), 1)
        \o message.pad7
        \o EncodeMatchingEngineStatusGrpCompList(message.matchingEngineStatusGrpComp)

DecodeTradingActionResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp5(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    LET noPartitionIDs == ReadUIntBE(responseHeaderComp.rest, 1) IN IF ~noPartitionIDs.ok THEN Fail ELSE
    LET pad7 == ReadBytes(noPartitionIDs.rest, 7) IN IF ~pad7.ok THEN Fail ELSE
    LET matchingEngineStatusGrpComp == ReadMatchingEngineStatusGrpCompList(pad7.rest, noPartitionIDs.value) IN IF ~matchingEngineStatusGrpComp.ok THEN Fail ELSE
    Ok([ pad2                        |-> pad2.value,
         responseHeaderComp          |-> responseHeaderComp.value,
         pad7                        |-> pad7.value,
         matchingEngineStatusGrpComp |-> matchingEngineStatusGrpComp.value ], matchingEngineStatusGrpComp.rest)

ZeroTradingActionResponse ==
    [ pad2                        |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp          |-> ZeroResponseHeaderComp5,
      pad7                        |-> [i \in 1 .. 7 |-> 0],
      matchingEngineStatusGrpComp |-> << >> ]

(* Trading Action Response at zero, then each field in turn at the values it is checked at *)
CheckedTradingActionResponse ==
    { ZeroTradingActionResponse }
        \cup { [ZeroTradingActionResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroTradingActionResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp5 }
        \cup { [ZeroTradingActionResponse EXCEPT !.pad7 = one] : one \in Sample(7) }
        \cup { [ZeroTradingActionResponse EXCEPT !.matchingEngineStatusGrpComp = one] : one \in SampleLists(OneMatchingEngineStatusGrpComp) }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp6 ==
    [ requestTime  : Sample(8),
      sendingTime  : Sample(8),
      msgSeqNum    : Sample(4),
      lastFragment : Sample(1),
      pad3         : Sample(3) ]

EncodeResponseHeaderComp6(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeResponseHeaderComp6(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime  |-> requestTime.value,
         sendingTime  |-> sendingTime.value,
         msgSeqNum    |-> msgSeqNum.value,
         lastFragment |-> lastFragment.value,
         pad3         |-> pad3.value ], pad3.rest)

ZeroResponseHeaderComp6 ==
    [ requestTime  |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad3         |-> [i \in 1 .. 3 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp6 ==
    { ZeroResponseHeaderComp6 }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderComp6 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* User Login Response: 26 bytes                                           *)
(***************************************************************************)

UserLoginResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp6 ]

EncodeUserLoginResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp6(message.responseHeaderComp)

DecodeUserLoginResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp6(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value ], responseHeaderComp.rest)

ZeroUserLoginResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp6 ]

(* User Login Response at zero, then each field in turn at the values it is checked at *)
CheckedUserLoginResponse ==
    { ZeroUserLoginResponse }
        \cup { [ZeroUserLoginResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLoginResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp6 }

(***************************************************************************)
(* Response Header Comp: 24 bytes                                          *)
(***************************************************************************)

ResponseHeaderComp7 ==
    [ requestTime  : Sample(8),
      sendingTime  : Sample(8),
      msgSeqNum    : Sample(4),
      lastFragment : Sample(1),
      pad3         : Sample(3) ]

EncodeResponseHeaderComp7(message) ==
    message.requestTime
        \o message.sendingTime
        \o message.msgSeqNum
        \o message.lastFragment
        \o message.pad3

DecodeResponseHeaderComp7(bytes) ==
    LET requestTime == ReadBytes(bytes, 8) IN IF ~requestTime.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(requestTime.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET msgSeqNum == ReadBytes(sendingTime.rest, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(msgSeqNum.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET pad3 == ReadBytes(lastFragment.rest, 3) IN IF ~pad3.ok THEN Fail ELSE
    Ok([ requestTime  |-> requestTime.value,
         sendingTime  |-> sendingTime.value,
         msgSeqNum    |-> msgSeqNum.value,
         lastFragment |-> lastFragment.value,
         pad3         |-> pad3.value ], pad3.rest)

ZeroResponseHeaderComp7 ==
    [ requestTime  |-> [i \in 1 .. 8 |-> 0],
      sendingTime  |-> [i \in 1 .. 8 |-> 0],
      msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      pad3         |-> [i \in 1 .. 3 |-> 0] ]

(* Response Header Comp at zero, then each field in turn at the values it is checked at *)
CheckedResponseHeaderComp7 ==
    { ZeroResponseHeaderComp7 }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.requestTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroResponseHeaderComp7 EXCEPT !.pad3 = one] : one \in Sample(3) }

(***************************************************************************)
(* User Logout Response: 26 bytes                                          *)
(***************************************************************************)

UserLogoutResponse ==
    [ pad2               : Sample(2),
      responseHeaderComp : ResponseHeaderComp7 ]

EncodeUserLogoutResponse(message) ==
    message.pad2
        \o EncodeResponseHeaderComp7(message.responseHeaderComp)

DecodeUserLogoutResponse(bytes) ==
    LET pad2 == ReadBytes(bytes, 2) IN IF ~pad2.ok THEN Fail ELSE
    LET responseHeaderComp == DecodeResponseHeaderComp7(pad2.rest) IN IF ~responseHeaderComp.ok THEN Fail ELSE
    Ok([ pad2               |-> pad2.value,
         responseHeaderComp |-> responseHeaderComp.value ], responseHeaderComp.rest)

ZeroUserLogoutResponse ==
    [ pad2               |-> [i \in 1 .. 2 |-> 0],
      responseHeaderComp |-> ZeroResponseHeaderComp7 ]

(* User Logout Response at zero, then each field in turn at the values it is checked at *)
CheckedUserLogoutResponse ==
    { ZeroUserLogoutResponse }
        \cup { [ZeroUserLogoutResponse EXCEPT !.pad2 = one] : one \in Sample(2) }
        \cup { [ZeroUserLogoutResponse EXCEPT !.responseHeaderComp = one] : one \in CheckedResponseHeaderComp7 }

(***************************************************************************)
(* Server Payload, selected by Template Id                                 *)
(***************************************************************************)

CrossRequestNotificationCode == 10907  \* 0x2a9b
DeleteOrderBroadcastCode == 10902  \* 0x2a96
EnterClipRequestNotificationCode == 10906  \* 0x2a9a
ForcedLogoutNotificationCode == 10012  \* 0x271c
HeartbeatNotificationCode == 10023  \* 0x2727
LegalNotificationBroadcastCode == 10035  \* 0x2733
LogonResponseCode == 10001  \* 0x2711
LogoutResponseCode == 10003  \* 0x2713
OrderExecReportBroadcastCode == 10901  \* 0x2a95
OrderRejectNotificationCode == 10014  \* 0x271e
PartitionListNotificationCode == 10037  \* 0x2735
PartyActionReportCode == 10038  \* 0x2736
PartyEntitlementsUpdateReportCode == 10034  \* 0x2732
RejectCode == 10010  \* 0x271a
RetransmitResponseCode == 10009  \* 0x2719
RfqNotificationCode == 10905  \* 0x2a99
RiskNotificationBroadcastCode == 10033  \* 0x2731
ServiceAvailabilityMarketBroadcastCode == 10044  \* 0x273c
SessionListNotificationCode == 10036  \* 0x2734
SessionStatusBroadcastCode == 10903  \* 0x2a97
StatusBroadcastCode == 10045  \* 0x273d
TradingActionResponseCode == 10909  \* 0x2a9d
UserLoginResponseCode == 10019  \* 0x2723
UserLogoutResponseCode == 10024  \* 0x2728

ServerPayload ==
    [ tag : {CrossRequestNotificationCode}, body : CrossRequestNotification ]
        \cup [ tag : {DeleteOrderBroadcastCode}, body : DeleteOrderBroadcast ]
        \cup [ tag : {EnterClipRequestNotificationCode}, body : EnterClipRequestNotification ]
        \cup [ tag : {ForcedLogoutNotificationCode}, body : ForcedLogoutNotification ]
        \cup [ tag : {HeartbeatNotificationCode}, body : HeartbeatNotification ]
        \cup [ tag : {LegalNotificationBroadcastCode}, body : LegalNotificationBroadcast ]
        \cup [ tag : {LogonResponseCode}, body : LogonResponse ]
        \cup [ tag : {LogoutResponseCode}, body : LogoutResponse ]
        \cup [ tag : {OrderExecReportBroadcastCode}, body : OrderExecReportBroadcast ]
        \cup [ tag : {OrderRejectNotificationCode}, body : OrderRejectNotification ]
        \cup [ tag : {PartitionListNotificationCode}, body : PartitionListNotification ]
        \cup [ tag : {PartyActionReportCode}, body : PartyActionReport ]
        \cup [ tag : {PartyEntitlementsUpdateReportCode}, body : PartyEntitlementsUpdateReport ]
        \cup [ tag : {RejectCode}, body : Reject ]
        \cup [ tag : {RetransmitResponseCode}, body : RetransmitResponse ]
        \cup [ tag : {RfqNotificationCode}, body : RfqNotification ]
        \cup [ tag : {RiskNotificationBroadcastCode}, body : RiskNotificationBroadcast ]
        \cup [ tag : {ServiceAvailabilityMarketBroadcastCode}, body : ServiceAvailabilityMarketBroadcast ]
        \cup [ tag : {SessionListNotificationCode}, body : SessionListNotification ]
        \cup [ tag : {SessionStatusBroadcastCode}, body : SessionStatusBroadcast ]
        \cup [ tag : {StatusBroadcastCode}, body : StatusBroadcast ]
        \cup [ tag : {TradingActionResponseCode}, body : TradingActionResponse ]
        \cup [ tag : {UserLoginResponseCode}, body : UserLoginResponse ]
        \cup [ tag : {UserLogoutResponseCode}, body : UserLogoutResponse ]

EncodeServerPayload(message) ==
    CASE message.tag = CrossRequestNotificationCode -> EncodeCrossRequestNotification(message.body)
      [] message.tag = DeleteOrderBroadcastCode -> EncodeDeleteOrderBroadcast(message.body)
      [] message.tag = EnterClipRequestNotificationCode -> EncodeEnterClipRequestNotification(message.body)
      [] message.tag = ForcedLogoutNotificationCode -> EncodeForcedLogoutNotification(message.body)
      [] message.tag = HeartbeatNotificationCode -> EncodeHeartbeatNotification(message.body)
      [] message.tag = LegalNotificationBroadcastCode -> EncodeLegalNotificationBroadcast(message.body)
      [] message.tag = LogonResponseCode -> EncodeLogonResponse(message.body)
      [] message.tag = LogoutResponseCode -> EncodeLogoutResponse(message.body)
      [] message.tag = OrderExecReportBroadcastCode -> EncodeOrderExecReportBroadcast(message.body)
      [] message.tag = OrderRejectNotificationCode -> EncodeOrderRejectNotification(message.body)
      [] message.tag = PartitionListNotificationCode -> EncodePartitionListNotification(message.body)
      [] message.tag = PartyActionReportCode -> EncodePartyActionReport(message.body)
      [] message.tag = PartyEntitlementsUpdateReportCode -> EncodePartyEntitlementsUpdateReport(message.body)
      [] message.tag = RejectCode -> EncodeReject(message.body)
      [] message.tag = RetransmitResponseCode -> EncodeRetransmitResponse(message.body)
      [] message.tag = RfqNotificationCode -> EncodeRfqNotification(message.body)
      [] message.tag = RiskNotificationBroadcastCode -> EncodeRiskNotificationBroadcast(message.body)
      [] message.tag = ServiceAvailabilityMarketBroadcastCode -> EncodeServiceAvailabilityMarketBroadcast(message.body)
      [] message.tag = SessionListNotificationCode -> EncodeSessionListNotification(message.body)
      [] message.tag = SessionStatusBroadcastCode -> EncodeSessionStatusBroadcast(message.body)
      [] message.tag = StatusBroadcastCode -> EncodeStatusBroadcast(message.body)
      [] message.tag = TradingActionResponseCode -> EncodeTradingActionResponse(message.body)
      [] message.tag = UserLoginResponseCode -> EncodeUserLoginResponse(message.body)
      [] message.tag = UserLogoutResponseCode -> EncodeUserLogoutResponse(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = CrossRequestNotificationCode -> DecodeCrossRequestNotification(bytes)
              [] tag = DeleteOrderBroadcastCode -> DecodeDeleteOrderBroadcast(bytes)
              [] tag = EnterClipRequestNotificationCode -> DecodeEnterClipRequestNotification(bytes)
              [] tag = ForcedLogoutNotificationCode -> DecodeForcedLogoutNotification(bytes)
              [] tag = HeartbeatNotificationCode -> DecodeHeartbeatNotification(bytes)
              [] tag = LegalNotificationBroadcastCode -> DecodeLegalNotificationBroadcast(bytes)
              [] tag = LogonResponseCode -> DecodeLogonResponse(bytes)
              [] tag = LogoutResponseCode -> DecodeLogoutResponse(bytes)
              [] tag = OrderExecReportBroadcastCode -> DecodeOrderExecReportBroadcast(bytes)
              [] tag = OrderRejectNotificationCode -> DecodeOrderRejectNotification(bytes)
              [] tag = PartitionListNotificationCode -> DecodePartitionListNotification(bytes)
              [] tag = PartyActionReportCode -> DecodePartyActionReport(bytes)
              [] tag = PartyEntitlementsUpdateReportCode -> DecodePartyEntitlementsUpdateReport(bytes)
              [] tag = RejectCode -> DecodeReject(bytes)
              [] tag = RetransmitResponseCode -> DecodeRetransmitResponse(bytes)
              [] tag = RfqNotificationCode -> DecodeRfqNotification(bytes)
              [] tag = RiskNotificationBroadcastCode -> DecodeRiskNotificationBroadcast(bytes)
              [] tag = ServiceAvailabilityMarketBroadcastCode -> DecodeServiceAvailabilityMarketBroadcast(bytes)
              [] tag = SessionListNotificationCode -> DecodeSessionListNotification(bytes)
              [] tag = SessionStatusBroadcastCode -> DecodeSessionStatusBroadcast(bytes)
              [] tag = StatusBroadcastCode -> DecodeStatusBroadcast(bytes)
              [] tag = TradingActionResponseCode -> DecodeTradingActionResponse(bytes)
              [] tag = UserLoginResponseCode -> DecodeUserLoginResponse(bytes)
              [] tag = UserLogoutResponseCode -> DecodeUserLogoutResponse(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> CrossRequestNotificationCode, body |-> ZeroCrossRequestNotification]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> CrossRequestNotificationCode, body |-> one] : one \in CheckedCrossRequestNotification }
        \cup { [tag |-> DeleteOrderBroadcastCode, body |-> one] : one \in CheckedDeleteOrderBroadcast }
        \cup { [tag |-> EnterClipRequestNotificationCode, body |-> one] : one \in CheckedEnterClipRequestNotification }
        \cup { [tag |-> ForcedLogoutNotificationCode, body |-> one] : one \in CheckedForcedLogoutNotification }
        \cup { [tag |-> HeartbeatNotificationCode, body |-> one] : one \in CheckedHeartbeatNotification }
        \cup { [tag |-> LegalNotificationBroadcastCode, body |-> one] : one \in CheckedLegalNotificationBroadcast }
        \cup { [tag |-> LogonResponseCode, body |-> one] : one \in CheckedLogonResponse }
        \cup { [tag |-> LogoutResponseCode, body |-> one] : one \in CheckedLogoutResponse }
        \cup { [tag |-> OrderExecReportBroadcastCode, body |-> one] : one \in CheckedOrderExecReportBroadcast }
        \cup { [tag |-> OrderRejectNotificationCode, body |-> one] : one \in CheckedOrderRejectNotification }
        \cup { [tag |-> PartitionListNotificationCode, body |-> one] : one \in CheckedPartitionListNotification }
        \cup { [tag |-> PartyActionReportCode, body |-> one] : one \in CheckedPartyActionReport }
        \cup { [tag |-> PartyEntitlementsUpdateReportCode, body |-> one] : one \in CheckedPartyEntitlementsUpdateReport }
        \cup { [tag |-> RejectCode, body |-> one] : one \in CheckedReject }
        \cup { [tag |-> RetransmitResponseCode, body |-> one] : one \in CheckedRetransmitResponse }
        \cup { [tag |-> RfqNotificationCode, body |-> one] : one \in CheckedRfqNotification }
        \cup { [tag |-> RiskNotificationBroadcastCode, body |-> one] : one \in CheckedRiskNotificationBroadcast }
        \cup { [tag |-> ServiceAvailabilityMarketBroadcastCode, body |-> one] : one \in CheckedServiceAvailabilityMarketBroadcast }
        \cup { [tag |-> SessionListNotificationCode, body |-> one] : one \in CheckedSessionListNotification }
        \cup { [tag |-> SessionStatusBroadcastCode, body |-> one] : one \in CheckedSessionStatusBroadcast }
        \cup { [tag |-> StatusBroadcastCode, body |-> one] : one \in CheckedStatusBroadcast }
        \cup { [tag |-> TradingActionResponseCode, body |-> one] : one \in CheckedTradingActionResponse }
        \cup { [tag |-> UserLoginResponseCode, body |-> one] : one \in CheckedUserLoginResponse }
        \cup { [tag |-> UserLogoutResponseCode, body |-> one] : one \in CheckedUserLogoutResponse }

(***************************************************************************)
(* Server Message, framed by Body Len                                      *)
(***************************************************************************)

ServerMessage ==
    [ serverPayload : ServerPayload ]

EncodeServerMessageBody(message) ==
    EncodeUIntLE(message.serverPayload.tag, 2)
        \o EncodeServerPayload(message.serverPayload)

(* Body Len counts the bytes it frames, so it is written from them *)
EncodeServerMessage(message) ==
    LET body == EncodeServerMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 4, 4) \o body

DecodeServerMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(templateId.value, templateId.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 4) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeServerMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerMessage ==
    [ serverPayload |-> ZeroServerPayload ]

(* Server Message at zero, then each field in turn at the values it is checked at *)
CheckedServerMessage ==
    { ZeroServerMessage }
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
    { [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> CrossRequestNotificationCode, body |-> ZeroCrossRequestNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> DeleteOrderBroadcastCode, body |-> ZeroDeleteOrderBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> EnterClipRequestNotificationCode, body |-> ZeroEnterClipRequestNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ForcedLogoutNotificationCode, body |-> ZeroForcedLogoutNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> HeartbeatNotificationCode, body |-> ZeroHeartbeatNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> LegalNotificationBroadcastCode, body |-> ZeroLegalNotificationBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> LogonResponseCode, body |-> ZeroLogonResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> LogoutResponseCode, body |-> ZeroLogoutResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderExecReportBroadcastCode, body |-> ZeroOrderExecReportBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> OrderRejectNotificationCode, body |-> ZeroOrderRejectNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> PartitionListNotificationCode, body |-> ZeroPartitionListNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> PartyActionReportCode, body |-> ZeroPartyActionReport]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> PartyEntitlementsUpdateReportCode, body |-> ZeroPartyEntitlementsUpdateReport]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RejectCode, body |-> ZeroReject]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RetransmitResponseCode, body |-> ZeroRetransmitResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RfqNotificationCode, body |-> ZeroRfqNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> RiskNotificationBroadcastCode, body |-> ZeroRiskNotificationBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> ServiceAvailabilityMarketBroadcastCode, body |-> ZeroServiceAvailabilityMarketBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SessionListNotificationCode, body |-> ZeroSessionListNotification]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> SessionStatusBroadcastCode, body |-> ZeroSessionStatusBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> StatusBroadcastCode, body |-> ZeroStatusBroadcast]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> TradingActionResponseCode, body |-> ZeroTradingActionResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> UserLoginResponseCode, body |-> ZeroUserLoginResponse]],
      [ZeroServerMessage EXCEPT !.serverPayload = [tag |-> UserLogoutResponseCode, body |-> ZeroUserLogoutResponse]] }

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

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp ==
    \A message \in CheckedRbcHeaderComp :
        LET read == DecodeRbcHeaderComp(EncodeRbcHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Request Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossRequestNotification ==
    \A message \in CheckedCrossRequestNotification :
        LET read == DecodeCrossRequestNotification(EncodeCrossRequestNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp2 ==
    \A message \in CheckedRbcHeaderComp2 :
        LET read == DecodeRbcHeaderComp2(EncodeRbcHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Affected Ord Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripAffectedOrdGrpComp ==
    \A message \in CheckedAffectedOrdGrpComp :
        LET read == DecodeAffectedOrdGrpComp(EncodeAffectedOrdGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderBroadcast ==
    \A message \in CheckedDeleteOrderBroadcast :
        LET read == DecodeDeleteOrderBroadcast(EncodeDeleteOrderBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp3 ==
    \A message \in CheckedRbcHeaderComp3 :
        LET read == DecodeRbcHeaderComp3(EncodeRbcHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Request Side Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossRequestSideGrpComp ==
    \A message \in CheckedCrossRequestSideGrpComp :
        LET read == DecodeCrossRequestSideGrpComp(EncodeCrossRequestSideGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enter Clip Request Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripEnterClipRequestNotification ==
    \A message \in CheckedEnterClipRequestNotification :
        LET read == DecodeEnterClipRequestNotification(EncodeEnterClipRequestNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp ==
    \A message \in CheckedNotifHeaderComp :
        LET read == DecodeNotifHeaderComp(EncodeNotifHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forced Logout Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripForcedLogoutNotification ==
    \A message \in CheckedForcedLogoutNotification :
        LET read == DecodeForcedLogoutNotification(EncodeForcedLogoutNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp2 ==
    \A message \in CheckedNotifHeaderComp2 :
        LET read == DecodeNotifHeaderComp2(EncodeNotifHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatNotification ==
    \A message \in CheckedHeartbeatNotification :
        LET read == DecodeHeartbeatNotification(EncodeHeartbeatNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp4 ==
    \A message \in CheckedRbcHeaderComp4 :
        LET read == DecodeRbcHeaderComp4(EncodeRbcHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legal Notification Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripLegalNotificationBroadcast ==
    \A message \in CheckedLegalNotificationBroadcast :
        LET read == DecodeLegalNotificationBroadcast(EncodeLegalNotificationBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp ==
    \A message \in CheckedResponseHeaderComp :
        LET read == DecodeResponseHeaderComp(EncodeResponseHeaderComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonResponse ==
    \A message \in CheckedLogonResponse :
        LET read == DecodeLogonResponse(EncodeLogonResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp2 ==
    \A message \in CheckedResponseHeaderComp2 :
        LET read == DecodeResponseHeaderComp2(EncodeResponseHeaderComp2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutResponse ==
    \A message \in CheckedLogoutResponse :
        LET read == DecodeLogoutResponse(EncodeLogoutResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp5 ==
    \A message \in CheckedRbcHeaderComp5 :
        LET read == DecodeRbcHeaderComp5(EncodeRbcHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fills Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripFillsGrpComp ==
    \A message \in CheckedFillsGrpComp :
        LET read == DecodeFillsGrpComp(EncodeFillsGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Exec Report Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecReportBroadcast ==
    \A message \in CheckedOrderExecReportBroadcast :
        LET read == DecodeOrderExecReportBroadcast(EncodeOrderExecReportBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp6 ==
    \A message \in CheckedRbcHeaderComp6 :
        LET read == DecodeRbcHeaderComp6(EncodeRbcHeaderComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Reject Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderRejectNotification ==
    \A message \in CheckedOrderRejectNotification :
        LET read == DecodeOrderRejectNotification(EncodeOrderRejectNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp3 ==
    \A message \in CheckedNotifHeaderComp3 :
        LET read == DecodeNotifHeaderComp3(EncodeNotifHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Partition Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripPartitionGrpComp ==
    \A message \in CheckedPartitionGrpComp :
        LET read == DecodePartitionGrpComp(EncodePartitionGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Partition List Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripPartitionListNotification ==
    \A message \in CheckedPartitionListNotification :
        LET read == DecodePartitionListNotification(EncodePartitionListNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp7 ==
    \A message \in CheckedRbcHeaderComp7 :
        LET read == DecodeRbcHeaderComp7(EncodeRbcHeaderComp7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Action Report decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyActionReport ==
    \A message \in CheckedPartyActionReport :
        LET read == DecodePartyActionReport(EncodePartyActionReport(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp8 ==
    \A message \in CheckedRbcHeaderComp8 :
        LET read == DecodeRbcHeaderComp8(EncodeRbcHeaderComp8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Party Entitlements Update Report decodes back to what was encoded, and leaves nothing over *)
RoundTripPartyEntitlementsUpdateReport ==
    \A message \in CheckedPartyEntitlementsUpdateReport :
        LET read == DecodePartyEntitlementsUpdateReport(EncodePartyEntitlementsUpdateReport(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp3 ==
    \A message \in CheckedResponseHeaderComp3 :
        LET read == DecodeResponseHeaderComp3(EncodeResponseHeaderComp3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripReject ==
    \A message \in CheckedReject :
        LET read == DecodeReject(EncodeReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp4 ==
    \A message \in CheckedResponseHeaderComp4 :
        LET read == DecodeResponseHeaderComp4(EncodeResponseHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Response decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitResponse ==
    \A message \in CheckedRetransmitResponse :
        LET read == DecodeRetransmitResponse(EncodeRetransmitResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp9 ==
    \A message \in CheckedRbcHeaderComp9 :
        LET read == DecodeRbcHeaderComp9(EncodeRbcHeaderComp9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqNotification ==
    \A message \in CheckedRfqNotification :
        LET read == DecodeRfqNotification(EncodeRfqNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp10 ==
    \A message \in CheckedRbcHeaderComp10 :
        LET read == DecodeRbcHeaderComp10(EncodeRbcHeaderComp10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Notification Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskNotificationBroadcast ==
    \A message \in CheckedRiskNotificationBroadcast :
        LET read == DecodeRiskNotificationBroadcast(EncodeRiskNotificationBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp4 ==
    \A message \in CheckedNotifHeaderComp4 :
        LET read == DecodeNotifHeaderComp4(EncodeNotifHeaderComp4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Service Availability Market Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripServiceAvailabilityMarketBroadcast ==
    \A message \in CheckedServiceAvailabilityMarketBroadcast :
        LET read == DecodeServiceAvailabilityMarketBroadcast(EncodeServiceAvailabilityMarketBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Notif Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripNotifHeaderComp5 ==
    \A message \in CheckedNotifHeaderComp5 :
        LET read == DecodeNotifHeaderComp5(EncodeNotifHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sessions Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionsGrpComp ==
    \A message \in CheckedSessionsGrpComp :
        LET read == DecodeSessionsGrpComp(EncodeSessionsGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Session List Notification decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionListNotification ==
    \A message \in CheckedSessionListNotification :
        LET read == DecodeSessionListNotification(EncodeSessionListNotification(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp11 ==
    \A message \in CheckedRbcHeaderComp11 :
        LET read == DecodeRbcHeaderComp11(EncodeRbcHeaderComp11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Session Status Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionStatusBroadcast ==
    \A message \in CheckedSessionStatusBroadcast :
        LET read == DecodeSessionStatusBroadcast(EncodeSessionStatusBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rbc Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripRbcHeaderComp12 ==
    \A message \in CheckedRbcHeaderComp12 :
        LET read == DecodeRbcHeaderComp12(EncodeRbcHeaderComp12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Status Broadcast decodes back to what was encoded, and leaves nothing over *)
RoundTripStatusBroadcast ==
    \A message \in CheckedStatusBroadcast :
        LET read == DecodeStatusBroadcast(EncodeStatusBroadcast(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp5 ==
    \A message \in CheckedResponseHeaderComp5 :
        LET read == DecodeResponseHeaderComp5(EncodeResponseHeaderComp5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Matching Engine Status Grp Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripMatchingEngineStatusGrpComp ==
    \A message \in CheckedMatchingEngineStatusGrpComp :
        LET read == DecodeMatchingEngineStatusGrpComp(EncodeMatchingEngineStatusGrpComp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Action Response decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingActionResponse ==
    \A message \in CheckedTradingActionResponse :
        LET read == DecodeTradingActionResponse(EncodeTradingActionResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp6 ==
    \A message \in CheckedResponseHeaderComp6 :
        LET read == DecodeResponseHeaderComp6(EncodeResponseHeaderComp6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Login Response decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLoginResponse ==
    \A message \in CheckedUserLoginResponse :
        LET read == DecodeUserLoginResponse(EncodeUserLoginResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Header Comp decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseHeaderComp7 ==
    \A message \in CheckedResponseHeaderComp7 :
        LET read == DecodeResponseHeaderComp7(EncodeResponseHeaderComp7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Logout Response decodes back to what was encoded, and leaves nothing over *)
RoundTripUserLogoutResponse ==
    \A message \in CheckedUserLogoutResponse :
        LET read == DecodeUserLogoutResponse(EncodeUserLogoutResponse(message))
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

(* Body Len is written from the bytes it frames *)
FramesServerMessage ==
    \A message \in CheckedServerMessage :
        LET bytes == EncodeServerMessage(message)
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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp ==
    \A at \in DOMAIN LaidRbcHeaderComp :
        LET laid == LaidRbcHeaderComp[at]
            read == DecodeRbcHeaderComp(laid.sent)
        IN  /\ EncodeRbcHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Request Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossRequestNotification ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     rbcHeaderComp          |-> LaidRbcHeaderComp[1].value,
                     securityId             |-> Placed(35, 8),
                     orderQty               |-> Placed(43, 8),
                     execId                 |-> Placed(51, 8),
                     marketSegmentId        |-> Placed(59, 4),
                     partyIdSessionId       |-> Placed(63, 4),
                     partyIdExecutingTrader |-> Placed(67, 4),
                     pad4                   |-> Placed(71, 4) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp[1].sent \o Placed(35, 40) ] >>

(* Cross Request Notification writes every byte where the model places it, and reads it from there *)
LayoutCrossRequestNotification ==
    \A at \in DOMAIN LaidCrossRequestNotification :
        LET laid == LaidCrossRequestNotification[at]
            read == DecodeCrossRequestNotification(laid.sent)
        IN  /\ EncodeCrossRequestNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp2 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp2 ==
    \A at \in DOMAIN LaidRbcHeaderComp2 :
        LET laid == LaidRbcHeaderComp2[at]
            read == DecodeRbcHeaderComp2(laid.sent)
        IN  /\ EncodeRbcHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Affected Ord Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidAffectedOrdGrpComp ==
    << [ value |-> [ affectedOrderId        |-> Placed(1, 8),
                     affectedClOrdId        |-> Placed(9, 8),
                     affectedOrigClOrdId    |-> Placed(17, 8),
                     securityId             |-> Placed(25, 8),
                     partyIdSessionId       |-> Placed(33, 4),
                     partyIdExecutingTrader |-> Placed(37, 4),
                     ordStatus              |-> Placed(41, 1),
                     execType               |-> Placed(42, 1),
                     affectedFixClOrdId     |-> Placed(43, 20),
                     affectedFixOrigClOrdId |-> Placed(63, 20),
                     pad6                   |-> Placed(83, 6) ],
         sent  |-> Placed(1, 88) ] >>

(* Affected Ord Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutAffectedOrdGrpComp ==
    \A at \in DOMAIN LaidAffectedOrdGrpComp :
        LET laid == LaidAffectedOrdGrpComp[at]
            read == DecodeAffectedOrdGrpComp(laid.sent)
        IN  /\ EncodeAffectedOrdGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderBroadcast ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     rbcHeaderComp      |-> LaidRbcHeaderComp2[1].value,
                     execId             |-> Placed(35, 8),
                     marketSegmentId    |-> Placed(43, 4),
                     pad2v2             |-> Placed(49, 2),
                     affectedOrdGrpComp |-> <<LaidAffectedOrdGrpComp[1].value, LaidAffectedOrdGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp2[1].sent \o Placed(35, 12) \o <<2, 0>> \o Placed(49, 2) \o LaidAffectedOrdGrpComp[1].sent \o LaidAffectedOrdGrpComp[1].sent ] >>

(* Delete Order Broadcast writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderBroadcast ==
    \A at \in DOMAIN LaidDeleteOrderBroadcast :
        LET laid == LaidDeleteOrderBroadcast[at]
            read == DecodeDeleteOrderBroadcast(laid.sent)
        IN  /\ EncodeDeleteOrderBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp3 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp3 ==
    \A at \in DOMAIN LaidRbcHeaderComp3 :
        LET laid == LaidRbcHeaderComp3[at]
            read == DecodeRbcHeaderComp3(laid.sent)
        IN  /\ EncodeRbcHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Request Side Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossRequestSideGrpComp ==
    << [ value |-> [ clOrdId                                 |-> Placed(1, 8),
                     orderId                                 |-> Placed(9, 8),
                     partyIdClientId                         |-> Placed(17, 8),
                     partyIdInvestmentDecisionMaker          |-> Placed(25, 8),
                     executingTrader                         |-> Placed(33, 8),
                     maximumPrice                            |-> Placed(41, 8),
                     matchInstCrossId                        |-> Placed(49, 4),
                     inputSource                             |-> Placed(53, 1),
                     side                                    |-> Placed(54, 1),
                     selfMatchPreventionInstruction          |-> Placed(55, 1),
                     crossMatchInstruction                   |-> Placed(56, 1),
                     tradingCapacity                         |-> Placed(57, 1),
                     partyIdInvestmentDecisionMakerQualifier |-> Placed(58, 1),
                     executingTraderQualifier                |-> Placed(59, 1),
                     custOrderHandlingInst                   |-> Placed(60, 1),
                     partyEndClientIdentification            |-> Placed(61, 20),
                     orderOrigination                        |-> Placed(81, 1),
                     pad7                                    |-> Placed(82, 7) ],
         sent  |-> Placed(1, 88) ] >>

(* Cross Request Side Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutCrossRequestSideGrpComp ==
    \A at \in DOMAIN LaidCrossRequestSideGrpComp :
        LET laid == LaidCrossRequestSideGrpComp[at]
            read == DecodeCrossRequestSideGrpComp(laid.sent)
        IN  /\ EncodeCrossRequestSideGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enter Clip Request Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidEnterClipRequestNotification ==
    << [ value |-> [ pad2                    |-> Placed(1, 2),
                     rbcHeaderComp           |-> LaidRbcHeaderComp3[1].value,
                     securityId              |-> Placed(35, 8),
                     price                   |-> Placed(43, 8),
                     orderQty                |-> Placed(51, 8),
                     execId                  |-> Placed(59, 8),
                     marketSegmentId         |-> Placed(67, 4),
                     crossId                 |-> Placed(71, 4),
                     partyIdSessionId        |-> Placed(75, 4),
                     partyIdExecutingTrader  |-> Placed(79, 4),
                     productComplex          |-> Placed(83, 1),
                     crossRequestType        |-> Placed(85, 1),
                     rootPartyContraFirm     |-> Placed(86, 5),
                     rootPartyContraTrader   |-> Placed(91, 6),
                     pad2v2                  |-> Placed(97, 2),
                     crossRequestSideGrpComp |-> <<LaidCrossRequestSideGrpComp[1].value, LaidCrossRequestSideGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp3[1].sent \o Placed(35, 49) \o <<2>> \o Placed(85, 14) \o LaidCrossRequestSideGrpComp[1].sent \o LaidCrossRequestSideGrpComp[1].sent ] >>

(* Enter Clip Request Notification writes every byte where the model places it, and reads it from there *)
LayoutEnterClipRequestNotification ==
    \A at \in DOMAIN LaidEnterClipRequestNotification :
        LET laid == LaidEnterClipRequestNotification[at]
            read == DecodeEnterClipRequestNotification(laid.sent)
        IN  /\ EncodeEnterClipRequestNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp ==
    \A at \in DOMAIN LaidNotifHeaderComp :
        LET laid == LaidNotifHeaderComp[at]
            read == DecodeNotifHeaderComp(laid.sent)
        IN  /\ EncodeNotifHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Forced Logout Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidForcedLogoutNotification ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     notifHeaderComp  |-> LaidNotifHeaderComp[1].value,
                     varText          |-> Placed(13, 3),
                     alignmentPadding |-> Placed(16, 3) ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp[1].sent \o <<3, 0>> \o Placed(13, 6) ] >>

(* Forced Logout Notification writes every byte where the model places it, and reads it from there *)
LayoutForcedLogoutNotification ==
    \A at \in DOMAIN LaidForcedLogoutNotification :
        LET laid == LaidForcedLogoutNotification[at]
            read == DecodeForcedLogoutNotification(laid.sent)
        IN  /\ EncodeForcedLogoutNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp2 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp2 ==
    \A at \in DOMAIN LaidNotifHeaderComp2 :
        LET laid == LaidNotifHeaderComp2[at]
            read == DecodeNotifHeaderComp2(laid.sent)
        IN  /\ EncodeNotifHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatNotification ==
    << [ value |-> [ pad2            |-> Placed(1, 2),
                     notifHeaderComp |-> LaidNotifHeaderComp2[1].value ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp2[1].sent ] >>

(* Heartbeat Notification writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatNotification ==
    \A at \in DOMAIN LaidHeartbeatNotification :
        LET laid == LaidHeartbeatNotification[at]
            read == DecodeHeartbeatNotification(laid.sent)
        IN  /\ EncodeHeartbeatNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp4 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp4 ==
    \A at \in DOMAIN LaidRbcHeaderComp4 :
        LET laid == LaidRbcHeaderComp4[at]
            read == DecodeRbcHeaderComp4(laid.sent)
        IN  /\ EncodeRbcHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legal Notification Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidLegalNotificationBroadcast ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     rbcHeaderComp    |-> LaidRbcHeaderComp4[1].value,
                     transactTime     |-> Placed(35, 8),
                     userStatus       |-> Placed(45, 1),
                     varText          |-> Placed(46, 3),
                     alignmentPadding |-> Placed(49, 3) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp4[1].sent \o Placed(35, 8) \o <<3, 0>> \o Placed(45, 7) ] >>

(* Legal Notification Broadcast writes every byte where the model places it, and reads it from there *)
LayoutLegalNotificationBroadcast ==
    \A at \in DOMAIN LaidLegalNotificationBroadcast :
        LET laid == LaidLegalNotificationBroadcast[at]
            read == DecodeLegalNotificationBroadcast(laid.sent)
        IN  /\ EncodeLegalNotificationBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp ==
    << [ value |-> [ requestTime  |-> Placed(1, 8),
                     sendingTime  |-> Placed(9, 8),
                     msgSeqNum    |-> Placed(17, 4),
                     lastFragment |-> Placed(21, 1),
                     pad3         |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp ==
    \A at \in DOMAIN LaidResponseHeaderComp :
        LET laid == LaidResponseHeaderComp[at]
            read == DecodeResponseHeaderComp(laid.sent)
        IN  /\ EncodeResponseHeaderComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonResponse ==
    << [ value |-> [ pad2                    |-> Placed(1, 2),
                     responseHeaderComp      |-> LaidResponseHeaderComp[1].value,
                     heartBtInt              |-> Placed(27, 4),
                     sessionInstanceId       |-> Placed(31, 4),
                     marketId                |-> Placed(35, 2),
                     tradSesMode             |-> Placed(37, 1),
                     defaultCstmApplVerId    |-> Placed(38, 30),
                     defaultCstmApplVerSubId |-> Placed(68, 5),
                     pad2v2                  |-> Placed(73, 2) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp[1].sent \o Placed(27, 48) ] >>

(* Logon Response writes every byte where the model places it, and reads it from there *)
LayoutLogonResponse ==
    \A at \in DOMAIN LaidLogonResponse :
        LET laid == LaidLogonResponse[at]
            read == DecodeLogonResponse(laid.sent)
        IN  /\ EncodeLogonResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp2 ==
    << [ value |-> [ requestTime  |-> Placed(1, 8),
                     sendingTime  |-> Placed(9, 8),
                     msgSeqNum    |-> Placed(17, 4),
                     lastFragment |-> Placed(21, 1),
                     pad3         |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp2 ==
    \A at \in DOMAIN LaidResponseHeaderComp2 :
        LET laid == LaidResponseHeaderComp2[at]
            read == DecodeResponseHeaderComp2(laid.sent)
        IN  /\ EncodeResponseHeaderComp2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp2[1].value ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp2[1].sent ] >>

(* Logout Response writes every byte where the model places it, and reads it from there *)
LayoutLogoutResponse ==
    \A at \in DOMAIN LaidLogoutResponse :
        LET laid == LaidLogoutResponse[at]
            read == DecodeLogoutResponse(laid.sent)
        IN  /\ EncodeLogoutResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp5 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp5 ==
    \A at \in DOMAIN LaidRbcHeaderComp5 :
        LET laid == LaidRbcHeaderComp5[at]
            read == DecodeRbcHeaderComp5(laid.sent)
        IN  /\ EncodeRbcHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fills Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidFillsGrpComp ==
    << [ value |-> [ fillPx      |-> Placed(1, 8),
                     fillQty     |-> Placed(9, 8),
                     fillMatchId |-> Placed(17, 4),
                     fillExecId  |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Fills Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutFillsGrpComp ==
    \A at \in DOMAIN LaidFillsGrpComp :
        LET laid == LaidFillsGrpComp[at]
            read == DecodeFillsGrpComp(laid.sent)
        IN  /\ EncodeFillsGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Exec Report Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecReportBroadcast ==
    LET first ==
            [ pad2                                    |-> Placed(1, 2),
              rbcHeaderComp                           |-> LaidRbcHeaderComp5[1].value,
              orderId                                 |-> Placed(35, 8),
              clOrdId                                 |-> Placed(43, 8),
              origClOrdId                             |-> Placed(51, 8),
              securityId                              |-> Placed(59, 8),
              execId                                  |-> Placed(67, 8),
              price                                   |-> Placed(75, 8),
              stopPx                                  |-> Placed(83, 8),
              leavesQty                               |-> Placed(91, 8),
              cumQty                                  |-> Placed(99, 8),
              cxlQty                                  |-> Placed(107, 8),
              orderQty                                |-> Placed(115, 8),
              partyIdClientId                         |-> Placed(123, 8),
              partyIdInvestmentDecisionMaker          |-> Placed(131, 8),
              executingTrader                         |-> Placed(139, 8),
              marketSegmentId                         |-> Placed(147, 4),
              matchInstCrossId                        |-> Placed(151, 4),
              expireDate                              |-> Placed(155, 4),
              partyIdSessionId                        |-> Placed(159, 4),
              partyIdExecutingTrader                  |-> Placed(163, 4),
              productComplex                          |-> Placed(167, 1),
              ordStatus                               |-> Placed(168, 1),
              execType                                |-> Placed(169, 1),
              side                                    |-> Placed(170, 1),
              ordType                                 |-> Placed(171, 1),
              matchType                               |-> Placed(172, 1),
              tradingCapacity                         |-> Placed(173, 1),
              timeInForce                             |-> Placed(174, 1),
              execInst                                |-> Placed(175, 1),
              triggered                               |-> Placed(176, 1),
              tradingSessionSubId                     |-> Placed(177, 1),
              applSeqIndicator                        |-> Placed(178, 1),
              selfMatchPreventionInstruction          |-> Placed(179, 1),
              crossMatchInstruction                   |-> Placed(180, 1),
              partyIdInvestmentDecisionMakerQualifier |-> Placed(181, 1),
              executingTraderQualifier                |-> Placed(182, 1),
              crossedIndicator                        |-> Placed(184, 1),
              custOrderHandlingInst                   |-> Placed(185, 1),
              orderOrigination                        |-> Placed(186, 1),
              freeText1                               |-> Placed(187, 12),
              freeText2                               |-> Placed(199, 12),
              freeText3                               |-> Placed(211, 12),
              fixClOrdId                              |-> Placed(223, 20),
              fixOrigClOrdId                          |-> Placed(243, 20),
              partyEndClientIdentification            |-> Placed(263, 20),
              fillsGrpComp                            |-> <<LaidFillsGrpComp[1].value, LaidFillsGrpComp[1].value>> ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp5[1].sent \o Placed(35, 148) \o <<2>> \o Placed(184, 99) \o LaidFillsGrpComp[1].sent \o LaidFillsGrpComp[1].sent ],
       [ value |-> [first EXCEPT !.pad2 = Paged(1, 2), !.orderId = Paged(35, 8), !.clOrdId = Paged(43, 8), !.origClOrdId = Paged(51, 8), !.securityId = Paged(59, 8), !.execId = Paged(67, 8), !.price = Paged(75, 8), !.stopPx = Paged(83, 8), !.leavesQty = Paged(91, 8), !.cumQty = Paged(99, 8), !.cxlQty = Paged(107, 8), !.orderQty = Paged(115, 8), !.partyIdClientId = Paged(123, 8), !.partyIdInvestmentDecisionMaker = Paged(131, 8), !.executingTrader = Paged(139, 8), !.marketSegmentId = Paged(147, 4), !.matchInstCrossId = Paged(151, 4), !.expireDate = Paged(155, 4), !.partyIdSessionId = Paged(159, 4), !.partyIdExecutingTrader = Paged(163, 4), !.productComplex = Paged(167, 1), !.ordStatus = Paged(168, 1), !.execType = Paged(169, 1), !.side = Paged(170, 1), !.ordType = Paged(171, 1), !.matchType = Paged(172, 1), !.tradingCapacity = Paged(173, 1), !.timeInForce = Paged(174, 1), !.execInst = Paged(175, 1), !.triggered = Paged(176, 1), !.tradingSessionSubId = Paged(177, 1), !.applSeqIndicator = Paged(178, 1), !.selfMatchPreventionInstruction = Paged(179, 1), !.crossMatchInstruction = Paged(180, 1), !.partyIdInvestmentDecisionMakerQualifier = Paged(181, 1), !.executingTraderQualifier = Paged(182, 1), !.crossedIndicator = Paged(184, 1), !.custOrderHandlingInst = Paged(185, 1), !.orderOrigination = Paged(186, 1), !.freeText1 = Paged(187, 12), !.freeText2 = Paged(199, 12), !.freeText3 = Paged(211, 12), !.fixClOrdId = Paged(223, 20), !.fixOrigClOrdId = Paged(243, 20), !.partyEndClientIdentification = Paged(263, 20)],
         sent  |-> Paged(1, 2) \o LaidRbcHeaderComp5[1].sent \o Paged(35, 148) \o <<2>> \o Paged(184, 99) \o LaidFillsGrpComp[1].sent \o LaidFillsGrpComp[1].sent ] >>

(* Order Exec Report Broadcast writes every byte where the model places it, and reads it from there *)
LayoutOrderExecReportBroadcast ==
    \A at \in DOMAIN LaidOrderExecReportBroadcast :
        LET laid == LaidOrderExecReportBroadcast[at]
            read == DecodeOrderExecReportBroadcast(laid.sent)
        IN  /\ EncodeOrderExecReportBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp6 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp6 ==
    \A at \in DOMAIN LaidRbcHeaderComp6 :
        LET laid == LaidRbcHeaderComp6[at]
            read == DecodeRbcHeaderComp6(laid.sent)
        IN  /\ EncodeRbcHeaderComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Reject Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderRejectNotification ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     rbcHeaderComp         |-> LaidRbcHeaderComp6[1].value,
                     securityId            |-> Placed(35, 8),
                     marketSegmentId       |-> Placed(43, 4),
                     partyIdEnteringTrader |-> Placed(47, 4),
                     partyIdEnteringUnit   |-> Placed(51, 4),
                     sessionRejectReason   |-> Placed(55, 4) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp6[1].sent \o Placed(35, 24) ] >>

(* Order Reject Notification writes every byte where the model places it, and reads it from there *)
LayoutOrderRejectNotification ==
    \A at \in DOMAIN LaidOrderRejectNotification :
        LET laid == LaidOrderRejectNotification[at]
            read == DecodeOrderRejectNotification(laid.sent)
        IN  /\ EncodeOrderRejectNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp3 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp3 ==
    \A at \in DOMAIN LaidNotifHeaderComp3 :
        LET laid == LaidNotifHeaderComp3[at]
            read == DecodeNotifHeaderComp3(laid.sent)
        IN  /\ EncodeNotifHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Partition Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidPartitionGrpComp ==
    << [ value |-> [ partitionId |-> Placed(1, 2),
                     pad6        |-> Placed(3, 6) ],
         sent  |-> Placed(1, 8) ] >>

(* Partition Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutPartitionGrpComp ==
    \A at \in DOMAIN LaidPartitionGrpComp :
        LET laid == LaidPartitionGrpComp[at]
            read == DecodePartitionGrpComp(laid.sent)
        IN  /\ EncodePartitionGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Partition List Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidPartitionListNotification ==
    << [ value |-> [ pad2             |-> Placed(1, 2),
                     notifHeaderComp  |-> LaidNotifHeaderComp3[1].value,
                     pad7             |-> Placed(12, 7),
                     partitionGrpComp |-> <<LaidPartitionGrpComp[1].value, LaidPartitionGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp3[1].sent \o <<2>> \o Placed(12, 7) \o LaidPartitionGrpComp[1].sent \o LaidPartitionGrpComp[1].sent ] >>

(* Partition List Notification writes every byte where the model places it, and reads it from there *)
LayoutPartitionListNotification ==
    \A at \in DOMAIN LaidPartitionListNotification :
        LET laid == LaidPartitionListNotification[at]
            read == DecodePartitionListNotification(laid.sent)
        IN  /\ EncodePartitionListNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp7 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp7 ==
    \A at \in DOMAIN LaidRbcHeaderComp7 :
        LET laid == LaidRbcHeaderComp7[at]
            read == DecodeRbcHeaderComp7(laid.sent)
        IN  /\ EncodeRbcHeaderComp7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Action Report laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyActionReport ==
    << [ value |-> [ pad2                             |-> Placed(1, 2),
                     rbcHeaderComp                    |-> LaidRbcHeaderComp7[1].value,
                     transactTime                     |-> Placed(35, 8),
                     tradeDate                        |-> Placed(43, 4),
                     requestingPartyIdExecutingTrader |-> Placed(47, 4),
                     partyIdExecutingUnit             |-> Placed(51, 4),
                     targetPartyIdExecutingUnit       |-> Placed(55, 4),
                     partyIdExecutingTrader           |-> Placed(59, 4),
                     requestingPartyIdExecutingSystem |-> Placed(63, 4),
                     marketId                         |-> Placed(67, 2),
                     orderDeletionInstruction         |-> Placed(69, 1),
                     partyActionType                  |-> Placed(70, 1),
                     requestingPartyIdEnteringFirm    |-> Placed(71, 1),
                     pad3                             |-> Placed(72, 3) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp7[1].sent \o Placed(35, 40) ] >>

(* Party Action Report writes every byte where the model places it, and reads it from there *)
LayoutPartyActionReport ==
    \A at \in DOMAIN LaidPartyActionReport :
        LET laid == LaidPartyActionReport[at]
            read == DecodePartyActionReport(laid.sent)
        IN  /\ EncodePartyActionReport(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp8 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp8 ==
    \A at \in DOMAIN LaidRbcHeaderComp8 :
        LET laid == LaidRbcHeaderComp8[at]
            read == DecodeRbcHeaderComp8(laid.sent)
        IN  /\ EncodeRbcHeaderComp8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Party Entitlements Update Report laid out: what each field holds, and the bytes the model sends it as *)
LaidPartyEntitlementsUpdateReport ==
    << [ value |-> [ pad2                             |-> Placed(1, 2),
                     rbcHeaderComp                    |-> LaidRbcHeaderComp8[1].value,
                     transactTime                     |-> Placed(35, 8),
                     tradeDate                        |-> Placed(43, 4),
                     partyDetailIdExecutingUnit       |-> Placed(47, 4),
                     requestingPartyIdExecutingSystem |-> Placed(51, 4),
                     marketId                         |-> Placed(55, 2),
                     listUpdateAction                 |-> Placed(57, 1),
                     requestingPartyEnteringFirm      |-> Placed(58, 9),
                     requestingPartyClearingFirm      |-> Placed(67, 9),
                     partyDetailStatus                |-> Placed(76, 1),
                     pad6                             |-> Placed(77, 6) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp8[1].sent \o Placed(35, 48) ] >>

(* Party Entitlements Update Report writes every byte where the model places it, and reads it from there *)
LayoutPartyEntitlementsUpdateReport ==
    \A at \in DOMAIN LaidPartyEntitlementsUpdateReport :
        LET laid == LaidPartyEntitlementsUpdateReport[at]
            read == DecodePartyEntitlementsUpdateReport(laid.sent)
        IN  /\ EncodePartyEntitlementsUpdateReport(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp3 ==
    << [ value |-> [ requestTime  |-> Placed(1, 8),
                     sendingTime  |-> Placed(9, 8),
                     msgSeqNum    |-> Placed(17, 4),
                     lastFragment |-> Placed(21, 1),
                     pad3         |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp3 ==
    \A at \in DOMAIN LaidResponseHeaderComp3 :
        LET laid == LaidResponseHeaderComp3[at]
            read == DecodeResponseHeaderComp3(laid.sent)
        IN  /\ EncodeResponseHeaderComp3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidReject ==
    << [ value |-> [ pad2                |-> Placed(1, 2),
                     responseHeaderComp  |-> LaidResponseHeaderComp3[1].value,
                     sessionRejectReason |-> Placed(27, 4),
                     sessionStatus       |-> Placed(33, 1),
                     varText             |-> Placed(34, 3),
                     alignmentPadding    |-> Placed(37, 3) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp3[1].sent \o Placed(27, 4) \o <<3, 0>> \o Placed(33, 7) ] >>

(* Reject writes every byte where the model places it, and reads it from there *)
LayoutReject ==
    \A at \in DOMAIN LaidReject :
        LET laid == LaidReject[at]
            read == DecodeReject(laid.sent)
        IN  /\ EncodeReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp4 ==
    << [ value |-> [ requestTime  |-> Placed(1, 8),
                     sendingTime  |-> Placed(9, 8),
                     msgSeqNum    |-> Placed(17, 4),
                     lastFragment |-> Placed(21, 1),
                     pad3         |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp4 ==
    \A at \in DOMAIN LaidResponseHeaderComp4 :
        LET laid == LaidResponseHeaderComp4[at]
            read == DecodeResponseHeaderComp4(laid.sent)
        IN  /\ EncodeResponseHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Response laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitResponse ==
    << [ value |-> [ pad2                  |-> Placed(1, 2),
                     responseHeaderComp    |-> LaidResponseHeaderComp4[1].value,
                     applEndSeqNum         |-> Placed(27, 8),
                     refApplLastSeqNum     |-> Placed(35, 8),
                     applTotalMessageCount |-> Placed(43, 2),
                     pad6                  |-> Placed(45, 6) ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp4[1].sent \o Placed(27, 24) ] >>

(* Retransmit Response writes every byte where the model places it, and reads it from there *)
LayoutRetransmitResponse ==
    \A at \in DOMAIN LaidRetransmitResponse :
        LET laid == LaidRetransmitResponse[at]
            read == DecodeRetransmitResponse(laid.sent)
        IN  /\ EncodeRetransmitResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp9 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp9 ==
    \A at \in DOMAIN LaidRbcHeaderComp9 :
        LET laid == LaidRbcHeaderComp9[at]
            read == DecodeRbcHeaderComp9(laid.sent)
        IN  /\ EncodeRbcHeaderComp9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqNotification ==
    << [ value |-> [ pad2                   |-> Placed(1, 2),
                     rbcHeaderComp          |-> LaidRbcHeaderComp9[1].value,
                     securityId             |-> Placed(35, 8),
                     orderQty               |-> Placed(43, 8),
                     execId                 |-> Placed(51, 8),
                     marketSegmentId        |-> Placed(59, 4),
                     partyIdSessionId       |-> Placed(63, 4),
                     partyIdExecutingTrader |-> Placed(67, 4),
                     side                   |-> Placed(71, 1),
                     pad3                   |-> Placed(72, 3) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp9[1].sent \o Placed(35, 40) ] >>

(* Rfq Notification writes every byte where the model places it, and reads it from there *)
LayoutRfqNotification ==
    \A at \in DOMAIN LaidRfqNotification :
        LET laid == LaidRfqNotification[at]
            read == DecodeRfqNotification(laid.sent)
        IN  /\ EncodeRfqNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp10 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp10 ==
    \A at \in DOMAIN LaidRbcHeaderComp10 :
        LET laid == LaidRbcHeaderComp10[at]
            read == DecodeRbcHeaderComp10(laid.sent)
        IN  /\ EncodeRbcHeaderComp10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Notification Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskNotificationBroadcast ==
    << [ value |-> [ pad2                             |-> Placed(1, 2),
                     rbcHeaderComp                    |-> LaidRbcHeaderComp10[1].value,
                     transactTime                     |-> Placed(35, 8),
                     tradeDate                        |-> Placed(43, 4),
                     partyDetailIdExecutingUnit       |-> Placed(47, 4),
                     targetPartyIdExecutingUnit       |-> Placed(51, 4),
                     requestingPartyIdExecutingSystem |-> Placed(55, 4),
                     marketId                         |-> Placed(59, 2),
                     inventoryCheckType               |-> Placed(61, 1),
                     listUpdateAction                 |-> Placed(62, 1),
                     riskLimitAction                  |-> Placed(63, 1),
                     requestingPartyEnteringFirm      |-> Placed(64, 9),
                     requestingPartyClearingFirm      |-> Placed(73, 9),
                     pad1                             |-> Placed(82, 1) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp10[1].sent \o Placed(35, 48) ] >>

(* Risk Notification Broadcast writes every byte where the model places it, and reads it from there *)
LayoutRiskNotificationBroadcast ==
    \A at \in DOMAIN LaidRiskNotificationBroadcast :
        LET laid == LaidRiskNotificationBroadcast[at]
            read == DecodeRiskNotificationBroadcast(laid.sent)
        IN  /\ EncodeRiskNotificationBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp4 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp4 ==
    \A at \in DOMAIN LaidNotifHeaderComp4 :
        LET laid == LaidNotifHeaderComp4[at]
            read == DecodeNotifHeaderComp4(laid.sent)
        IN  /\ EncodeNotifHeaderComp4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Service Availability Market Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidServiceAvailabilityMarketBroadcast ==
    << [ value |-> [ pad2                                    |-> Placed(1, 2),
                     notifHeaderComp                         |-> LaidNotifHeaderComp4[1].value,
                     riskControlRtmServiceStatus             |-> Placed(11, 1),
                     marketwideAnalyticsAndRiskServiceStatus |-> Placed(12, 1),
                     pad6                                    |-> Placed(13, 6) ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp4[1].sent \o Placed(11, 8) ] >>

(* Service Availability Market Broadcast writes every byte where the model places it, and reads it from there *)
LayoutServiceAvailabilityMarketBroadcast ==
    \A at \in DOMAIN LaidServiceAvailabilityMarketBroadcast :
        LET laid == LaidServiceAvailabilityMarketBroadcast[at]
            read == DecodeServiceAvailabilityMarketBroadcast(laid.sent)
        IN  /\ EncodeServiceAvailabilityMarketBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Notif Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidNotifHeaderComp5 ==
    << [ value |-> [ sendingTime |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Notif Header Comp writes every byte where the model places it, and reads it from there *)
LayoutNotifHeaderComp5 ==
    \A at \in DOMAIN LaidNotifHeaderComp5 :
        LET laid == LaidNotifHeaderComp5[at]
            read == DecodeNotifHeaderComp5(laid.sent)
        IN  /\ EncodeNotifHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sessions Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionsGrpComp ==
    << [ value |-> [ partyIdSessionId           |-> Placed(1, 4),
                     partyIdExecutingUnit       |-> Placed(5, 4),
                     partyIdSponsoredAccessUnit |-> Placed(9, 4),
                     sessionMode                |-> Placed(13, 1),
                     partyExecutingFirm         |-> Placed(14, 5),
                     partySponsoredAccessUnit   |-> Placed(19, 30) ],
         sent  |-> Placed(1, 48) ] >>

(* Sessions Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutSessionsGrpComp ==
    \A at \in DOMAIN LaidSessionsGrpComp :
        LET laid == LaidSessionsGrpComp[at]
            read == DecodeSessionsGrpComp(laid.sent)
        IN  /\ EncodeSessionsGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Session List Notification laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionListNotification ==
    << [ value |-> [ pad2            |-> Placed(1, 2),
                     notifHeaderComp |-> LaidNotifHeaderComp5[1].value,
                     pad6            |-> Placed(13, 6),
                     sessionsGrpComp |-> <<LaidSessionsGrpComp[1].value, LaidSessionsGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidNotifHeaderComp5[1].sent \o <<2, 0>> \o Placed(13, 6) \o LaidSessionsGrpComp[1].sent \o LaidSessionsGrpComp[1].sent ] >>

(* Session List Notification writes every byte where the model places it, and reads it from there *)
LayoutSessionListNotification ==
    \A at \in DOMAIN LaidSessionListNotification :
        LET laid == LaidSessionListNotification[at]
            read == DecodeSessionListNotification(laid.sent)
        IN  /\ EncodeSessionListNotification(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp11 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp11 ==
    \A at \in DOMAIN LaidRbcHeaderComp11 :
        LET laid == LaidRbcHeaderComp11[at]
            read == DecodeRbcHeaderComp11(laid.sent)
        IN  /\ EncodeRbcHeaderComp11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Session Status Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionStatusBroadcast ==
    << [ value |-> [ pad2              |-> Placed(1, 2),
                     rbcHeaderComp     |-> LaidRbcHeaderComp11[1].value,
                     refApplLastSeqNum |-> Placed(35, 8),
                     tradeDate         |-> Placed(43, 4),
                     marketSegmentId   |-> Placed(47, 4),
                     tradSesEvent      |-> Placed(51, 1),
                     pad7              |-> Placed(52, 7) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp11[1].sent \o Placed(35, 24) ] >>

(* Session Status Broadcast writes every byte where the model places it, and reads it from there *)
LayoutSessionStatusBroadcast ==
    \A at \in DOMAIN LaidSessionStatusBroadcast :
        LET laid == LaidSessionStatusBroadcast[at]
            read == DecodeSessionStatusBroadcast(laid.sent)
        IN  /\ EncodeSessionStatusBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rbc Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidRbcHeaderComp12 ==
    << [ value |-> [ sendingTime          |-> Placed(1, 8),
                     applSeqNum           |-> Placed(9, 8),
                     partyIdExecutingUnit |-> Placed(17, 4),
                     partyIdGroup         |-> Placed(21, 4),
                     partitionId          |-> Placed(25, 2),
                     applResendFlag       |-> Placed(27, 1),
                     applId               |-> Placed(28, 1),
                     lastFragment         |-> Placed(29, 1),
                     pad3                 |-> Placed(30, 3) ],
         sent  |-> Placed(1, 32) ] >>

(* Rbc Header Comp writes every byte where the model places it, and reads it from there *)
LayoutRbcHeaderComp12 ==
    \A at \in DOMAIN LaidRbcHeaderComp12 :
        LET laid == LaidRbcHeaderComp12[at]
            read == DecodeRbcHeaderComp12(laid.sent)
        IN  /\ EncodeRbcHeaderComp12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Status Broadcast laid out: what each field holds, and the bytes the model sends it as *)
LaidStatusBroadcast ==
    << [ value |-> [ pad2          |-> Placed(1, 2),
                     rbcHeaderComp |-> LaidRbcHeaderComp12[1].value,
                     tradeDate     |-> Placed(35, 4),
                     tradSesEvent  |-> Placed(39, 1),
                     pad3          |-> Placed(40, 3) ],
         sent  |-> Placed(1, 2) \o LaidRbcHeaderComp12[1].sent \o Placed(35, 8) ] >>

(* Status Broadcast writes every byte where the model places it, and reads it from there *)
LayoutStatusBroadcast ==
    \A at \in DOMAIN LaidStatusBroadcast :
        LET laid == LaidStatusBroadcast[at]
            read == DecodeStatusBroadcast(laid.sent)
        IN  /\ EncodeStatusBroadcast(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp5 ==
    << [ value |-> [ requestTime  |-> Placed(1, 8),
                     sendingTime  |-> Placed(9, 8),
                     msgSeqNum    |-> Placed(17, 4),
                     lastFragment |-> Placed(21, 1),
                     pad3         |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp5 ==
    \A at \in DOMAIN LaidResponseHeaderComp5 :
        LET laid == LaidResponseHeaderComp5[at]
            read == DecodeResponseHeaderComp5(laid.sent)
        IN  /\ EncodeResponseHeaderComp5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Matching Engine Status Grp Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidMatchingEngineStatusGrpComp ==
    << [ value |-> [ partitionId          |-> Placed(1, 2),
                     matchingEngineStatus |-> Placed(3, 1),
                     pad5                 |-> Placed(4, 5) ],
         sent  |-> Placed(1, 8) ] >>

(* Matching Engine Status Grp Comp writes every byte where the model places it, and reads it from there *)
LayoutMatchingEngineStatusGrpComp ==
    \A at \in DOMAIN LaidMatchingEngineStatusGrpComp :
        LET laid == LaidMatchingEngineStatusGrpComp[at]
            read == DecodeMatchingEngineStatusGrpComp(laid.sent)
        IN  /\ EncodeMatchingEngineStatusGrpComp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Action Response laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingActionResponse ==
    << [ value |-> [ pad2                        |-> Placed(1, 2),
                     responseHeaderComp          |-> LaidResponseHeaderComp5[1].value,
                     pad7                        |-> Placed(28, 7),
                     matchingEngineStatusGrpComp |-> <<LaidMatchingEngineStatusGrpComp[1].value, LaidMatchingEngineStatusGrpComp[1].value>> ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp5[1].sent \o <<2>> \o Placed(28, 7) \o LaidMatchingEngineStatusGrpComp[1].sent \o LaidMatchingEngineStatusGrpComp[1].sent ] >>

(* Trading Action Response writes every byte where the model places it, and reads it from there *)
LayoutTradingActionResponse ==
    \A at \in DOMAIN LaidTradingActionResponse :
        LET laid == LaidTradingActionResponse[at]
            read == DecodeTradingActionResponse(laid.sent)
        IN  /\ EncodeTradingActionResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp6 ==
    << [ value |-> [ requestTime  |-> Placed(1, 8),
                     sendingTime  |-> Placed(9, 8),
                     msgSeqNum    |-> Placed(17, 4),
                     lastFragment |-> Placed(21, 1),
                     pad3         |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp6 ==
    \A at \in DOMAIN LaidResponseHeaderComp6 :
        LET laid == LaidResponseHeaderComp6[at]
            read == DecodeResponseHeaderComp6(laid.sent)
        IN  /\ EncodeResponseHeaderComp6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Login Response laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLoginResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp6[1].value ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp6[1].sent ] >>

(* User Login Response writes every byte where the model places it, and reads it from there *)
LayoutUserLoginResponse ==
    \A at \in DOMAIN LaidUserLoginResponse :
        LET laid == LaidUserLoginResponse[at]
            read == DecodeUserLoginResponse(laid.sent)
        IN  /\ EncodeUserLoginResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Header Comp laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseHeaderComp7 ==
    << [ value |-> [ requestTime  |-> Placed(1, 8),
                     sendingTime  |-> Placed(9, 8),
                     msgSeqNum    |-> Placed(17, 4),
                     lastFragment |-> Placed(21, 1),
                     pad3         |-> Placed(22, 3) ],
         sent  |-> Placed(1, 24) ] >>

(* Response Header Comp writes every byte where the model places it, and reads it from there *)
LayoutResponseHeaderComp7 ==
    \A at \in DOMAIN LaidResponseHeaderComp7 :
        LET laid == LaidResponseHeaderComp7[at]
            read == DecodeResponseHeaderComp7(laid.sent)
        IN  /\ EncodeResponseHeaderComp7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Logout Response laid out: what each field holds, and the bytes the model sends it as *)
LaidUserLogoutResponse ==
    << [ value |-> [ pad2               |-> Placed(1, 2),
                     responseHeaderComp |-> LaidResponseHeaderComp7[1].value ],
         sent  |-> Placed(1, 2) \o LaidResponseHeaderComp7[1].sent ] >>

(* User Logout Response writes every byte where the model places it, and reads it from there *)
LayoutUserLogoutResponse ==
    \A at \in DOMAIN LaidUserLogoutResponse :
        LET laid == LaidUserLogoutResponse[at]
            read == DecodeUserLogoutResponse(laid.sent)
        IN  /\ EncodeUserLogoutResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerMessage ==
    << [ value |-> [ serverPayload |-> [tag |-> CrossRequestNotificationCode, body |-> LaidCrossRequestNotification[1].value] ],
         sent  |-> <<80, 0, 0, 0, 155, 42>> \o LaidCrossRequestNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> DeleteOrderBroadcastCode, body |-> LaidDeleteOrderBroadcast[1].value] ],
         sent  |-> <<232, 0, 0, 0, 150, 42>> \o LaidDeleteOrderBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> EnterClipRequestNotificationCode, body |-> LaidEnterClipRequestNotification[1].value] ],
         sent  |-> <<24, 1, 0, 0, 154, 42>> \o LaidEnterClipRequestNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ForcedLogoutNotificationCode, body |-> LaidForcedLogoutNotification[1].value] ],
         sent  |-> <<24, 0, 0, 0, 28, 39>> \o LaidForcedLogoutNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> HeartbeatNotificationCode, body |-> LaidHeartbeatNotification[1].value] ],
         sent  |-> <<16, 0, 0, 0, 39, 39>> \o LaidHeartbeatNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LegalNotificationBroadcastCode, body |-> LaidLegalNotificationBroadcast[1].value] ],
         sent  |-> <<57, 0, 0, 0, 51, 39>> \o LaidLegalNotificationBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LogonResponseCode, body |-> LaidLogonResponse[1].value] ],
         sent  |-> <<80, 0, 0, 0, 17, 39>> \o LaidLogonResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LogoutResponseCode, body |-> LaidLogoutResponse[1].value] ],
         sent  |-> <<32, 0, 0, 0, 19, 39>> \o LaidLogoutResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> OrderExecReportBroadcastCode, body |-> LaidOrderExecReportBroadcast[1].value] ],
         sent  |-> <<80, 1, 0, 0, 149, 42>> \o LaidOrderExecReportBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> OrderRejectNotificationCode, body |-> LaidOrderRejectNotification[1].value] ],
         sent  |-> <<64, 0, 0, 0, 30, 39>> \o LaidOrderRejectNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> PartitionListNotificationCode, body |-> LaidPartitionListNotification[1].value] ],
         sent  |-> <<40, 0, 0, 0, 53, 39>> \o LaidPartitionListNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> PartyActionReportCode, body |-> LaidPartyActionReport[1].value] ],
         sent  |-> <<80, 0, 0, 0, 54, 39>> \o LaidPartyActionReport[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> PartyEntitlementsUpdateReportCode, body |-> LaidPartyEntitlementsUpdateReport[1].value] ],
         sent  |-> <<88, 0, 0, 0, 50, 39>> \o LaidPartyEntitlementsUpdateReport[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RejectCode, body |-> LaidReject[1].value] ],
         sent  |-> <<45, 0, 0, 0, 26, 39>> \o LaidReject[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RetransmitResponseCode, body |-> LaidRetransmitResponse[1].value] ],
         sent  |-> <<56, 0, 0, 0, 25, 39>> \o LaidRetransmitResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RfqNotificationCode, body |-> LaidRfqNotification[1].value] ],
         sent  |-> <<80, 0, 0, 0, 153, 42>> \o LaidRfqNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> RiskNotificationBroadcastCode, body |-> LaidRiskNotificationBroadcast[1].value] ],
         sent  |-> <<88, 0, 0, 0, 49, 39>> \o LaidRiskNotificationBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServiceAvailabilityMarketBroadcastCode, body |-> LaidServiceAvailabilityMarketBroadcast[1].value] ],
         sent  |-> <<24, 0, 0, 0, 60, 39>> \o LaidServiceAvailabilityMarketBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> SessionListNotificationCode, body |-> LaidSessionListNotification[1].value] ],
         sent  |-> <<120, 0, 0, 0, 52, 39>> \o LaidSessionListNotification[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> SessionStatusBroadcastCode, body |-> LaidSessionStatusBroadcast[1].value] ],
         sent  |-> <<64, 0, 0, 0, 151, 42>> \o LaidSessionStatusBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> StatusBroadcastCode, body |-> LaidStatusBroadcast[1].value] ],
         sent  |-> <<48, 0, 0, 0, 61, 39>> \o LaidStatusBroadcast[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> TradingActionResponseCode, body |-> LaidTradingActionResponse[1].value] ],
         sent  |-> <<56, 0, 0, 0, 157, 42>> \o LaidTradingActionResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> UserLoginResponseCode, body |-> LaidUserLoginResponse[1].value] ],
         sent  |-> <<32, 0, 0, 0, 35, 39>> \o LaidUserLoginResponse[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> UserLogoutResponseCode, body |-> LaidUserLogoutResponse[1].value] ],
         sent  |-> <<32, 0, 0, 0, 40, 39>> \o LaidUserLogoutResponse[1].sent ] >>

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

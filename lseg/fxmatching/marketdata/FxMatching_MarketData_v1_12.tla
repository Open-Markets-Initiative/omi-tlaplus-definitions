-------------------- MODULE FxMatching_MarketData_v1_12 --------------------
(***************************************************************************)
(* London Stock Exchange Market Data v1.12                                 *)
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
(*                                                                         *)
(* Note: Message is of no one width: each is read by its own fields, and   *)
(* since every reading of it takes at least 8 bytes off the reader the run *)
(* ends where the data does.                                               *)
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
(* Binary Packet Header: 20 bytes                                          *)
(***************************************************************************)

BinaryPacketHeader ==
    [ msgSeqNum   : Sample(8),
      sendingTime : Sample(8),
      hdrLen      : Sample(1),
      hdrVer      : Sample(1),
      packetLen   : Sample(2) ]

EncodeBinaryPacketHeader(message) ==
    message.msgSeqNum
        \o message.sendingTime
        \o message.hdrLen
        \o message.hdrVer
        \o message.packetLen

DecodeBinaryPacketHeader(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 8) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET hdrLen == ReadBytes(sendingTime.rest, 1) IN IF ~hdrLen.ok THEN Fail ELSE
    LET hdrVer == ReadBytes(hdrLen.rest, 1) IN IF ~hdrVer.ok THEN Fail ELSE
    LET packetLen == ReadBytes(hdrVer.rest, 2) IN IF ~packetLen.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         sendingTime |-> sendingTime.value,
         hdrLen      |-> hdrLen.value,
         hdrVer      |-> hdrVer.value,
         packetLen   |-> packetLen.value ], packetLen.rest)

ZeroBinaryPacketHeader ==
    [ msgSeqNum   |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      hdrLen      |-> [i \in 1 .. 1 |-> 0],
      hdrVer      |-> [i \in 1 .. 1 |-> 0],
      packetLen   |-> [i \in 1 .. 2 |-> 0] ]

(* Binary Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedBinaryPacketHeader ==
    { ZeroBinaryPacketHeader }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.msgSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.hdrLen = one] : one \in Sample(1) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.hdrVer = one] : one \in Sample(1) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.packetLen = one] : one \in Sample(2) }

(***************************************************************************)
(* M D Full Refresh No M D Entries Group: 18 bytes                         *)
(***************************************************************************)

MDFullRefreshNoMDEntriesGroup ==
    [ mdEntryType    : Sample(1),
      mdEntryPx      : Sample(8),
      mdEntrySize    : Sample(8),
      numberofOrders : Sample(1) ]

EncodeMDFullRefreshNoMDEntriesGroup(message) ==
    message.mdEntryType
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.numberofOrders

DecodeMDFullRefreshNoMDEntriesGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(mdEntryType.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET numberofOrders == ReadBytes(mdEntrySize.rest, 1) IN IF ~numberofOrders.ok THEN Fail ELSE
    Ok([ mdEntryType    |-> mdEntryType.value,
         mdEntryPx      |-> mdEntryPx.value,
         mdEntrySize    |-> mdEntrySize.value,
         numberofOrders |-> numberofOrders.value ], numberofOrders.rest)

ZeroMDFullRefreshNoMDEntriesGroup ==
    [ mdEntryType    |-> [i \in 1 .. 1 |-> 0],
      mdEntryPx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      numberofOrders |-> [i \in 1 .. 1 |-> 0] ]

(* M D Full Refresh No M D Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMDFullRefreshNoMDEntriesGroup ==
    { ZeroMDFullRefreshNoMDEntriesGroup }
        \cup { [ZeroMDFullRefreshNoMDEntriesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroMDFullRefreshNoMDEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMDFullRefreshNoMDEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMDFullRefreshNoMDEntriesGroup EXCEPT !.numberofOrders = one] : one \in Sample(1) }

(* A run of M D Full Refresh No M D Entries Group, written one after another *)
RECURSIVE EncodeMDFullRefreshNoMDEntriesGroupList(_)
EncodeMDFullRefreshNoMDEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMDFullRefreshNoMDEntriesGroup(Head(messages)) \o EncodeMDFullRefreshNoMDEntriesGroupList(Tail(messages))

(* As many M D Full Refresh No M D Entries Group as the field that counts them says *)
RECURSIVE ReadMDFullRefreshNoMDEntriesGroupList(_, _)
ReadMDFullRefreshNoMDEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMDFullRefreshNoMDEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMDFullRefreshNoMDEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One M D Full Refresh No M D Entries Group of each kind, for the lists that carry them *)
OneMDFullRefreshNoMDEntriesGroup == { ZeroMDFullRefreshNoMDEntriesGroup }

(***************************************************************************)
(* M D Full Refresh No M D Entries Groups                                  *)
(***************************************************************************)

MDFullRefreshNoMDEntriesGroups ==
    [ blockLength                   : Sample(2),
      mDFullRefreshNoMDEntriesGroup : SampleLists(OneMDFullRefreshNoMDEntriesGroup) ]

EncodeMDFullRefreshNoMDEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.mDFullRefreshNoMDEntriesGroup), 2)
        \o EncodeMDFullRefreshNoMDEntriesGroupList(message.mDFullRefreshNoMDEntriesGroup)

DecodeMDFullRefreshNoMDEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mDFullRefreshNoMDEntriesGroup == ReadMDFullRefreshNoMDEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~mDFullRefreshNoMDEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength                   |-> blockLength.value,
         mDFullRefreshNoMDEntriesGroup |-> mDFullRefreshNoMDEntriesGroup.value ], mDFullRefreshNoMDEntriesGroup.rest)

ZeroMDFullRefreshNoMDEntriesGroups ==
    [ blockLength                   |-> [i \in 1 .. 2 |-> 0],
      mDFullRefreshNoMDEntriesGroup |-> << >> ]

(* M D Full Refresh No M D Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMDFullRefreshNoMDEntriesGroups ==
    { ZeroMDFullRefreshNoMDEntriesGroups }
        \cup { [ZeroMDFullRefreshNoMDEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMDFullRefreshNoMDEntriesGroups EXCEPT !.mDFullRefreshNoMDEntriesGroup = one] : one \in SampleLists(OneMDFullRefreshNoMDEntriesGroup) }

(***************************************************************************)
(* Md Full Refresh                                                         *)
(***************************************************************************)

MdFullRefresh ==
    [ lastMsgSeqNumProcessed         : Sample(8),
      securityId                     : Sample(4),
      sequenceNumber                 : Sample(8),
      transactTime                   : Sample(8),
      securityType                   : Sample(1),
      globalSeqNum                   : Sample(4),
      mDFullRefreshNoMDEntriesGroups : MDFullRefreshNoMDEntriesGroups ]

EncodeMdFullRefresh(message) ==
    message.lastMsgSeqNumProcessed
        \o message.securityId
        \o message.sequenceNumber
        \o message.transactTime
        \o message.securityType
        \o message.globalSeqNum
        \o EncodeMDFullRefreshNoMDEntriesGroups(message.mDFullRefreshNoMDEntriesGroups)

DecodeMdFullRefresh(bytes) ==
    LET lastMsgSeqNumProcessed == ReadBytes(bytes, 8) IN IF ~lastMsgSeqNumProcessed.ok THEN Fail ELSE
    LET securityId == ReadBytes(lastMsgSeqNumProcessed.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(securityId.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET securityType == ReadBytes(transactTime.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(securityType.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET mDFullRefreshNoMDEntriesGroups == DecodeMDFullRefreshNoMDEntriesGroups(globalSeqNum.rest) IN IF ~mDFullRefreshNoMDEntriesGroups.ok THEN Fail ELSE
    Ok([ lastMsgSeqNumProcessed         |-> lastMsgSeqNumProcessed.value,
         securityId                     |-> securityId.value,
         sequenceNumber                 |-> sequenceNumber.value,
         transactTime                   |-> transactTime.value,
         securityType                   |-> securityType.value,
         globalSeqNum                   |-> globalSeqNum.value,
         mDFullRefreshNoMDEntriesGroups |-> mDFullRefreshNoMDEntriesGroups.value ], mDFullRefreshNoMDEntriesGroups.rest)

ZeroMdFullRefresh ==
    [ lastMsgSeqNumProcessed         |-> [i \in 1 .. 8 |-> 0],
      securityId                     |-> [i \in 1 .. 4 |-> 0],
      sequenceNumber                 |-> [i \in 1 .. 8 |-> 0],
      transactTime                   |-> [i \in 1 .. 8 |-> 0],
      securityType                   |-> [i \in 1 .. 1 |-> 0],
      globalSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      mDFullRefreshNoMDEntriesGroups |-> ZeroMDFullRefreshNoMDEntriesGroups ]

(* Md Full Refresh at zero, then each field in turn at the values it is checked at *)
CheckedMdFullRefresh ==
    { ZeroMdFullRefresh }
        \cup { [ZeroMdFullRefresh EXCEPT !.lastMsgSeqNumProcessed = one] : one \in Sample(8) }
        \cup { [ZeroMdFullRefresh EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdFullRefresh EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMdFullRefresh EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdFullRefresh EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroMdFullRefresh EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdFullRefresh EXCEPT !.mDFullRefreshNoMDEntriesGroups = one] : one \in CheckedMDFullRefreshNoMDEntriesGroups }

(***************************************************************************)
(* M D Incremental Refresh No M D Entries Group: 19 bytes                  *)
(***************************************************************************)

MDIncrementalRefreshNoMDEntriesGroup ==
    [ mdUpdateAction : Sample(1),
      mdEntryType    : Sample(1),
      mdEntryPx      : Sample(8),
      mdEntrySize    : Sample(8),
      numberofOrders : Sample(1) ]

EncodeMDIncrementalRefreshNoMDEntriesGroup(message) ==
    message.mdUpdateAction
        \o message.mdEntryType
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.numberofOrders

DecodeMDIncrementalRefreshNoMDEntriesGroup(bytes) ==
    LET mdUpdateAction == ReadBytes(bytes, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(mdEntryType.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET numberofOrders == ReadBytes(mdEntrySize.rest, 1) IN IF ~numberofOrders.ok THEN Fail ELSE
    Ok([ mdUpdateAction |-> mdUpdateAction.value,
         mdEntryType    |-> mdEntryType.value,
         mdEntryPx      |-> mdEntryPx.value,
         mdEntrySize    |-> mdEntrySize.value,
         numberofOrders |-> numberofOrders.value ], numberofOrders.rest)

ZeroMDIncrementalRefreshNoMDEntriesGroup ==
    [ mdUpdateAction |-> [i \in 1 .. 1 |-> 0],
      mdEntryType    |-> [i \in 1 .. 1 |-> 0],
      mdEntryPx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      numberofOrders |-> [i \in 1 .. 1 |-> 0] ]

(* M D Incremental Refresh No M D Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMDIncrementalRefreshNoMDEntriesGroup ==
    { ZeroMDIncrementalRefreshNoMDEntriesGroup }
        \cup { [ZeroMDIncrementalRefreshNoMDEntriesGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMDIncrementalRefreshNoMDEntriesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroMDIncrementalRefreshNoMDEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMDIncrementalRefreshNoMDEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMDIncrementalRefreshNoMDEntriesGroup EXCEPT !.numberofOrders = one] : one \in Sample(1) }

(* A run of M D Incremental Refresh No M D Entries Group, written one after another *)
RECURSIVE EncodeMDIncrementalRefreshNoMDEntriesGroupList(_)
EncodeMDIncrementalRefreshNoMDEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMDIncrementalRefreshNoMDEntriesGroup(Head(messages)) \o EncodeMDIncrementalRefreshNoMDEntriesGroupList(Tail(messages))

(* As many M D Incremental Refresh No M D Entries Group as the field that counts them says *)
RECURSIVE ReadMDIncrementalRefreshNoMDEntriesGroupList(_, _)
ReadMDIncrementalRefreshNoMDEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMDIncrementalRefreshNoMDEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMDIncrementalRefreshNoMDEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One M D Incremental Refresh No M D Entries Group of each kind, for the lists that carry them *)
OneMDIncrementalRefreshNoMDEntriesGroup == { ZeroMDIncrementalRefreshNoMDEntriesGroup }

(***************************************************************************)
(* M D Incremental Refresh No M D Entries Groups                           *)
(***************************************************************************)

MDIncrementalRefreshNoMDEntriesGroups ==
    [ blockLength                          : Sample(2),
      mDIncrementalRefreshNoMDEntriesGroup : SampleLists(OneMDIncrementalRefreshNoMDEntriesGroup) ]

EncodeMDIncrementalRefreshNoMDEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.mDIncrementalRefreshNoMDEntriesGroup), 2)
        \o EncodeMDIncrementalRefreshNoMDEntriesGroupList(message.mDIncrementalRefreshNoMDEntriesGroup)

DecodeMDIncrementalRefreshNoMDEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mDIncrementalRefreshNoMDEntriesGroup == ReadMDIncrementalRefreshNoMDEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~mDIncrementalRefreshNoMDEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength                          |-> blockLength.value,
         mDIncrementalRefreshNoMDEntriesGroup |-> mDIncrementalRefreshNoMDEntriesGroup.value ], mDIncrementalRefreshNoMDEntriesGroup.rest)

ZeroMDIncrementalRefreshNoMDEntriesGroups ==
    [ blockLength                          |-> [i \in 1 .. 2 |-> 0],
      mDIncrementalRefreshNoMDEntriesGroup |-> << >> ]

(* M D Incremental Refresh No M D Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMDIncrementalRefreshNoMDEntriesGroups ==
    { ZeroMDIncrementalRefreshNoMDEntriesGroups }
        \cup { [ZeroMDIncrementalRefreshNoMDEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMDIncrementalRefreshNoMDEntriesGroups EXCEPT !.mDIncrementalRefreshNoMDEntriesGroup = one] : one \in SampleLists(OneMDIncrementalRefreshNoMDEntriesGroup) }

(***************************************************************************)
(* Md Incremental Refresh                                                  *)
(***************************************************************************)

MdIncrementalRefresh ==
    [ securityId                            : Sample(4),
      sequenceNumber                        : Sample(8),
      transactTime                          : Sample(8),
      globalSeqNum                          : Sample(4),
      mDIncrementalRefreshNoMDEntriesGroups : MDIncrementalRefreshNoMDEntriesGroups ]

EncodeMdIncrementalRefresh(message) ==
    message.securityId
        \o message.sequenceNumber
        \o message.transactTime
        \o message.globalSeqNum
        \o EncodeMDIncrementalRefreshNoMDEntriesGroups(message.mDIncrementalRefreshNoMDEntriesGroups)

DecodeMdIncrementalRefresh(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(securityId.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(transactTime.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET mDIncrementalRefreshNoMDEntriesGroups == DecodeMDIncrementalRefreshNoMDEntriesGroups(globalSeqNum.rest) IN IF ~mDIncrementalRefreshNoMDEntriesGroups.ok THEN Fail ELSE
    Ok([ securityId                            |-> securityId.value,
         sequenceNumber                        |-> sequenceNumber.value,
         transactTime                          |-> transactTime.value,
         globalSeqNum                          |-> globalSeqNum.value,
         mDIncrementalRefreshNoMDEntriesGroups |-> mDIncrementalRefreshNoMDEntriesGroups.value ], mDIncrementalRefreshNoMDEntriesGroups.rest)

ZeroMdIncrementalRefresh ==
    [ securityId                            |-> [i \in 1 .. 4 |-> 0],
      sequenceNumber                        |-> [i \in 1 .. 8 |-> 0],
      transactTime                          |-> [i \in 1 .. 8 |-> 0],
      globalSeqNum                          |-> [i \in 1 .. 4 |-> 0],
      mDIncrementalRefreshNoMDEntriesGroups |-> ZeroMDIncrementalRefreshNoMDEntriesGroups ]

(* Md Incremental Refresh at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefresh ==
    { ZeroMdIncrementalRefresh }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.mDIncrementalRefreshNoMDEntriesGroups = one] : one \in CheckedMDIncrementalRefreshNoMDEntriesGroups }

(***************************************************************************)
(* Trade Date: 4 bytes                                                     *)
(***************************************************************************)

TradeDate ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1) ]

EncodeTradeDate(message) ==
    message.year
        \o message.month
        \o message.day

DecodeTradeDate(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroTradeDate ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Date at zero, then each field in turn at the values it is checked at *)
CheckedTradeDate ==
    { ZeroTradeDate }
        \cup { [ZeroTradeDate EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroTradeDate EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroTradeDate EXCEPT !.day = one] : one \in Sample(1) }

(***************************************************************************)
(* Settl Date: 4 bytes                                                     *)
(***************************************************************************)

SettlDate ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1) ]

EncodeSettlDate(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlDate(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlDate ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0] ]

(* Settl Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlDate ==
    { ZeroSettlDate }
        \cup { [ZeroSettlDate EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroSettlDate EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroSettlDate EXCEPT !.day = one] : one \in Sample(1) }

(***************************************************************************)
(* M D Incremental Refresh Trades No M D Entries Group: 29 bytes           *)
(***************************************************************************)

MDIncrementalRefreshTradesNoMDEntriesGroup ==
    [ transactTime  : Sample(8),
      settlDate     : SettlDate,
      mdEntryPx     : Sample(8),
      mdEntrySize   : Sample(8),
      aggressorSide : Sample(1) ]

EncodeMDIncrementalRefreshTradesNoMDEntriesGroup(message) ==
    message.transactTime
        \o EncodeSettlDate(message.settlDate)
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.aggressorSide

DecodeMDIncrementalRefreshTradesNoMDEntriesGroup(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET settlDate == DecodeSettlDate(transactTime.rest) IN IF ~settlDate.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(settlDate.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(mdEntrySize.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    Ok([ transactTime  |-> transactTime.value,
         settlDate     |-> settlDate.value,
         mdEntryPx     |-> mdEntryPx.value,
         mdEntrySize   |-> mdEntrySize.value,
         aggressorSide |-> aggressorSide.value ], aggressorSide.rest)

ZeroMDIncrementalRefreshTradesNoMDEntriesGroup ==
    [ transactTime  |-> [i \in 1 .. 8 |-> 0],
      settlDate     |-> ZeroSettlDate,
      mdEntryPx     |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize   |-> [i \in 1 .. 8 |-> 0],
      aggressorSide |-> [i \in 1 .. 1 |-> 0] ]

(* M D Incremental Refresh Trades No M D Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMDIncrementalRefreshTradesNoMDEntriesGroup ==
    { ZeroMDIncrementalRefreshTradesNoMDEntriesGroup }
        \cup { [ZeroMDIncrementalRefreshTradesNoMDEntriesGroup EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMDIncrementalRefreshTradesNoMDEntriesGroup EXCEPT !.settlDate = one] : one \in CheckedSettlDate }
        \cup { [ZeroMDIncrementalRefreshTradesNoMDEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMDIncrementalRefreshTradesNoMDEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMDIncrementalRefreshTradesNoMDEntriesGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }

(* A run of M D Incremental Refresh Trades No M D Entries Group, written one after another *)
RECURSIVE EncodeMDIncrementalRefreshTradesNoMDEntriesGroupList(_)
EncodeMDIncrementalRefreshTradesNoMDEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMDIncrementalRefreshTradesNoMDEntriesGroup(Head(messages)) \o EncodeMDIncrementalRefreshTradesNoMDEntriesGroupList(Tail(messages))

(* As many M D Incremental Refresh Trades No M D Entries Group as the field that counts them says *)
RECURSIVE ReadMDIncrementalRefreshTradesNoMDEntriesGroupList(_, _)
ReadMDIncrementalRefreshTradesNoMDEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMDIncrementalRefreshTradesNoMDEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMDIncrementalRefreshTradesNoMDEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One M D Incremental Refresh Trades No M D Entries Group of each kind, for the lists that carry them *)
OneMDIncrementalRefreshTradesNoMDEntriesGroup == { ZeroMDIncrementalRefreshTradesNoMDEntriesGroup }

(***************************************************************************)
(* M D Incremental Refresh Trades No M D Entries Groups                    *)
(***************************************************************************)

MDIncrementalRefreshTradesNoMDEntriesGroups ==
    [ blockLength                                : Sample(2),
      mDIncrementalRefreshTradesNoMDEntriesGroup : SampleLists(OneMDIncrementalRefreshTradesNoMDEntriesGroup) ]

EncodeMDIncrementalRefreshTradesNoMDEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.mDIncrementalRefreshTradesNoMDEntriesGroup), 2)
        \o EncodeMDIncrementalRefreshTradesNoMDEntriesGroupList(message.mDIncrementalRefreshTradesNoMDEntriesGroup)

DecodeMDIncrementalRefreshTradesNoMDEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mDIncrementalRefreshTradesNoMDEntriesGroup == ReadMDIncrementalRefreshTradesNoMDEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~mDIncrementalRefreshTradesNoMDEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength                                |-> blockLength.value,
         mDIncrementalRefreshTradesNoMDEntriesGroup |-> mDIncrementalRefreshTradesNoMDEntriesGroup.value ], mDIncrementalRefreshTradesNoMDEntriesGroup.rest)

ZeroMDIncrementalRefreshTradesNoMDEntriesGroups ==
    [ blockLength                                |-> [i \in 1 .. 2 |-> 0],
      mDIncrementalRefreshTradesNoMDEntriesGroup |-> << >> ]

(* M D Incremental Refresh Trades No M D Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMDIncrementalRefreshTradesNoMDEntriesGroups ==
    { ZeroMDIncrementalRefreshTradesNoMDEntriesGroups }
        \cup { [ZeroMDIncrementalRefreshTradesNoMDEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMDIncrementalRefreshTradesNoMDEntriesGroups EXCEPT !.mDIncrementalRefreshTradesNoMDEntriesGroup = one] : one \in SampleLists(OneMDIncrementalRefreshTradesNoMDEntriesGroup) }

(***************************************************************************)
(* Md Incremental Refresh Trades                                           *)
(***************************************************************************)

MdIncrementalRefreshTrades ==
    [ securityId                                  : Sample(4),
      tradeDate                                   : TradeDate,
      globalSeqNum                                : Sample(4),
      mDIncrementalRefreshTradesNoMDEntriesGroups : MDIncrementalRefreshTradesNoMDEntriesGroups ]

EncodeMdIncrementalRefreshTrades(message) ==
    message.securityId
        \o EncodeTradeDate(message.tradeDate)
        \o message.globalSeqNum
        \o EncodeMDIncrementalRefreshTradesNoMDEntriesGroups(message.mDIncrementalRefreshTradesNoMDEntriesGroups)

DecodeMdIncrementalRefreshTrades(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET tradeDate == DecodeTradeDate(securityId.rest) IN IF ~tradeDate.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(tradeDate.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET mDIncrementalRefreshTradesNoMDEntriesGroups == DecodeMDIncrementalRefreshTradesNoMDEntriesGroups(globalSeqNum.rest) IN IF ~mDIncrementalRefreshTradesNoMDEntriesGroups.ok THEN Fail ELSE
    Ok([ securityId                                  |-> securityId.value,
         tradeDate                                   |-> tradeDate.value,
         globalSeqNum                                |-> globalSeqNum.value,
         mDIncrementalRefreshTradesNoMDEntriesGroups |-> mDIncrementalRefreshTradesNoMDEntriesGroups.value ], mDIncrementalRefreshTradesNoMDEntriesGroups.rest)

ZeroMdIncrementalRefreshTrades ==
    [ securityId                                  |-> [i \in 1 .. 4 |-> 0],
      tradeDate                                   |-> ZeroTradeDate,
      globalSeqNum                                |-> [i \in 1 .. 4 |-> 0],
      mDIncrementalRefreshTradesNoMDEntriesGroups |-> ZeroMDIncrementalRefreshTradesNoMDEntriesGroups ]

(* Md Incremental Refresh Trades at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshTrades ==
    { ZeroMdIncrementalRefreshTrades }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.tradeDate = one] : one \in CheckedTradeDate }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.mDIncrementalRefreshTradesNoMDEntriesGroups = one] : one \in CheckedMDIncrementalRefreshTradesNoMDEntriesGroups }

(***************************************************************************)
(* Settl Date: 4 bytes                                                     *)
(***************************************************************************)

SettlDate2 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1) ]

EncodeSettlDate2(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlDate2(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlDate2 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0] ]

(* Settl Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlDate2 ==
    { ZeroSettlDate2 }
        \cup { [ZeroSettlDate2 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroSettlDate2 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroSettlDate2 EXCEPT !.day = one] : one \in Sample(1) }

(***************************************************************************)
(* Snapshot Conflation Interval: 5 bytes                                   *)
(***************************************************************************)

SnapshotConflationInterval ==
    [ hour        : Sample(1),
      minute      : Sample(1),
      second      : Sample(1),
      millisecond : Sample(2) ]

EncodeSnapshotConflationInterval(message) ==
    message.hour
        \o message.minute
        \o message.second
        \o message.millisecond

DecodeSnapshotConflationInterval(bytes) ==
    LET hour == ReadBytes(bytes, 1) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 1) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 1) IN IF ~second.ok THEN Fail ELSE
    LET millisecond == ReadBytes(second.rest, 2) IN IF ~millisecond.ok THEN Fail ELSE
    Ok([ hour        |-> hour.value,
         minute      |-> minute.value,
         second      |-> second.value,
         millisecond |-> millisecond.value ], millisecond.rest)

ZeroSnapshotConflationInterval ==
    [ hour        |-> [i \in 1 .. 1 |-> 0],
      minute      |-> [i \in 1 .. 1 |-> 0],
      second      |-> [i \in 1 .. 1 |-> 0],
      millisecond |-> [i \in 1 .. 2 |-> 0] ]

(* Snapshot Conflation Interval at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotConflationInterval ==
    { ZeroSnapshotConflationInterval }
        \cup { [ZeroSnapshotConflationInterval EXCEPT !.hour = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotConflationInterval EXCEPT !.minute = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotConflationInterval EXCEPT !.second = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotConflationInterval EXCEPT !.millisecond = one] : one \in Sample(2) }

(***************************************************************************)
(* Inc Refresh Conflation Interval: 5 bytes                                *)
(***************************************************************************)

IncRefreshConflationInterval ==
    [ hour        : Sample(1),
      minute      : Sample(1),
      second      : Sample(1),
      millisecond : Sample(2) ]

EncodeIncRefreshConflationInterval(message) ==
    message.hour
        \o message.minute
        \o message.second
        \o message.millisecond

DecodeIncRefreshConflationInterval(bytes) ==
    LET hour == ReadBytes(bytes, 1) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 1) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 1) IN IF ~second.ok THEN Fail ELSE
    LET millisecond == ReadBytes(second.rest, 2) IN IF ~millisecond.ok THEN Fail ELSE
    Ok([ hour        |-> hour.value,
         minute      |-> minute.value,
         second      |-> second.value,
         millisecond |-> millisecond.value ], millisecond.rest)

ZeroIncRefreshConflationInterval ==
    [ hour        |-> [i \in 1 .. 1 |-> 0],
      minute      |-> [i \in 1 .. 1 |-> 0],
      second      |-> [i \in 1 .. 1 |-> 0],
      millisecond |-> [i \in 1 .. 2 |-> 0] ]

(* Inc Refresh Conflation Interval at zero, then each field in turn at the values it is checked at *)
CheckedIncRefreshConflationInterval ==
    { ZeroIncRefreshConflationInterval }
        \cup { [ZeroIncRefreshConflationInterval EXCEPT !.hour = one] : one \in Sample(1) }
        \cup { [ZeroIncRefreshConflationInterval EXCEPT !.minute = one] : one \in Sample(1) }
        \cup { [ZeroIncRefreshConflationInterval EXCEPT !.second = one] : one \in Sample(1) }
        \cup { [ZeroIncRefreshConflationInterval EXCEPT !.millisecond = one] : one \in Sample(2) }

(***************************************************************************)
(* Trades Feed Conflation Interval: 5 bytes                                *)
(***************************************************************************)

TradesFeedConflationInterval ==
    [ hour        : Sample(1),
      minute      : Sample(1),
      second      : Sample(1),
      millisecond : Sample(2) ]

EncodeTradesFeedConflationInterval(message) ==
    message.hour
        \o message.minute
        \o message.second
        \o message.millisecond

DecodeTradesFeedConflationInterval(bytes) ==
    LET hour == ReadBytes(bytes, 1) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 1) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 1) IN IF ~second.ok THEN Fail ELSE
    LET millisecond == ReadBytes(second.rest, 2) IN IF ~millisecond.ok THEN Fail ELSE
    Ok([ hour        |-> hour.value,
         minute      |-> minute.value,
         second      |-> second.value,
         millisecond |-> millisecond.value ], millisecond.rest)

ZeroTradesFeedConflationInterval ==
    [ hour        |-> [i \in 1 .. 1 |-> 0],
      minute      |-> [i \in 1 .. 1 |-> 0],
      second      |-> [i \in 1 .. 1 |-> 0],
      millisecond |-> [i \in 1 .. 2 |-> 0] ]

(* Trades Feed Conflation Interval at zero, then each field in turn at the values it is checked at *)
CheckedTradesFeedConflationInterval ==
    { ZeroTradesFeedConflationInterval }
        \cup { [ZeroTradesFeedConflationInterval EXCEPT !.hour = one] : one \in Sample(1) }
        \cup { [ZeroTradesFeedConflationInterval EXCEPT !.minute = one] : one \in Sample(1) }
        \cup { [ZeroTradesFeedConflationInterval EXCEPT !.second = one] : one \in Sample(1) }
        \cup { [ZeroTradesFeedConflationInterval EXCEPT !.millisecond = one] : one \in Sample(2) }

(***************************************************************************)
(* Security Definition Conflation Interval: 5 bytes                        *)
(***************************************************************************)

SecurityDefinitionConflationInterval ==
    [ hour        : Sample(1),
      minute      : Sample(1),
      second      : Sample(1),
      millisecond : Sample(2) ]

EncodeSecurityDefinitionConflationInterval(message) ==
    message.hour
        \o message.minute
        \o message.second
        \o message.millisecond

DecodeSecurityDefinitionConflationInterval(bytes) ==
    LET hour == ReadBytes(bytes, 1) IN IF ~hour.ok THEN Fail ELSE
    LET minute == ReadBytes(hour.rest, 1) IN IF ~minute.ok THEN Fail ELSE
    LET second == ReadBytes(minute.rest, 1) IN IF ~second.ok THEN Fail ELSE
    LET millisecond == ReadBytes(second.rest, 2) IN IF ~millisecond.ok THEN Fail ELSE
    Ok([ hour        |-> hour.value,
         minute      |-> minute.value,
         second      |-> second.value,
         millisecond |-> millisecond.value ], millisecond.rest)

ZeroSecurityDefinitionConflationInterval ==
    [ hour        |-> [i \in 1 .. 1 |-> 0],
      minute      |-> [i \in 1 .. 1 |-> 0],
      second      |-> [i \in 1 .. 1 |-> 0],
      millisecond |-> [i \in 1 .. 2 |-> 0] ]

(* Security Definition Conflation Interval at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionConflationInterval ==
    { ZeroSecurityDefinitionConflationInterval }
        \cup { [ZeroSecurityDefinitionConflationInterval EXCEPT !.hour = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionConflationInterval EXCEPT !.minute = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionConflationInterval EXCEPT !.second = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionConflationInterval EXCEPT !.millisecond = one] : one \in Sample(2) }

(***************************************************************************)
(* Security Definition: 74 bytes                                           *)
(***************************************************************************)

SecurityDefinition ==
    [ securityUpdateAction                 : Sample(1),
      lastUpdateTime                       : Sample(8),
      symbol                               : Sample(16),
      securityId                           : Sample(4),
      securityIdSource                     : Sample(1),
      securityType                         : Sample(1),
      settlDate                            : SettlDate2,
      currency1                            : Sample(3),
      currency2                            : Sample(3),
      ratePrecision                        : Sample(1),
      leftDps                              : Sample(1),
      rightDps                             : Sample(1),
      cls                                  : Sample(1),
      bookDepthPriceThreshold              : Sample(8),
      snapshotConflationInterval           : SnapshotConflationInterval,
      incRefreshConflationInterval         : IncRefreshConflationInterval,
      tradesFeedConflationInterval         : TradesFeedConflationInterval,
      securityDefinitionConflationInterval : SecurityDefinitionConflationInterval,
      depthOfBook                          : Sample(1) ]

EncodeSecurityDefinition(message) ==
    message.securityUpdateAction
        \o message.lastUpdateTime
        \o message.symbol
        \o message.securityId
        \o message.securityIdSource
        \o message.securityType
        \o EncodeSettlDate2(message.settlDate)
        \o message.currency1
        \o message.currency2
        \o message.ratePrecision
        \o message.leftDps
        \o message.rightDps
        \o message.cls
        \o message.bookDepthPriceThreshold
        \o EncodeSnapshotConflationInterval(message.snapshotConflationInterval)
        \o EncodeIncRefreshConflationInterval(message.incRefreshConflationInterval)
        \o EncodeTradesFeedConflationInterval(message.tradesFeedConflationInterval)
        \o EncodeSecurityDefinitionConflationInterval(message.securityDefinitionConflationInterval)
        \o message.depthOfBook

DecodeSecurityDefinition(bytes) ==
    LET securityUpdateAction == ReadBytes(bytes, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityUpdateAction.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET symbol == ReadBytes(lastUpdateTime.rest, 16) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityIdSource == ReadBytes(securityId.rest, 1) IN IF ~securityIdSource.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityIdSource.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET settlDate == DecodeSettlDate2(securityType.rest) IN IF ~settlDate.ok THEN Fail ELSE
    LET currency1 == ReadBytes(settlDate.rest, 3) IN IF ~currency1.ok THEN Fail ELSE
    LET currency2 == ReadBytes(currency1.rest, 3) IN IF ~currency2.ok THEN Fail ELSE
    LET ratePrecision == ReadBytes(currency2.rest, 1) IN IF ~ratePrecision.ok THEN Fail ELSE
    LET leftDps == ReadBytes(ratePrecision.rest, 1) IN IF ~leftDps.ok THEN Fail ELSE
    LET rightDps == ReadBytes(leftDps.rest, 1) IN IF ~rightDps.ok THEN Fail ELSE
    LET cls == ReadBytes(rightDps.rest, 1) IN IF ~cls.ok THEN Fail ELSE
    LET bookDepthPriceThreshold == ReadBytes(cls.rest, 8) IN IF ~bookDepthPriceThreshold.ok THEN Fail ELSE
    LET snapshotConflationInterval == DecodeSnapshotConflationInterval(bookDepthPriceThreshold.rest) IN IF ~snapshotConflationInterval.ok THEN Fail ELSE
    LET incRefreshConflationInterval == DecodeIncRefreshConflationInterval(snapshotConflationInterval.rest) IN IF ~incRefreshConflationInterval.ok THEN Fail ELSE
    LET tradesFeedConflationInterval == DecodeTradesFeedConflationInterval(incRefreshConflationInterval.rest) IN IF ~tradesFeedConflationInterval.ok THEN Fail ELSE
    LET securityDefinitionConflationInterval == DecodeSecurityDefinitionConflationInterval(tradesFeedConflationInterval.rest) IN IF ~securityDefinitionConflationInterval.ok THEN Fail ELSE
    LET depthOfBook == ReadBytes(securityDefinitionConflationInterval.rest, 1) IN IF ~depthOfBook.ok THEN Fail ELSE
    Ok([ securityUpdateAction                 |-> securityUpdateAction.value,
         lastUpdateTime                       |-> lastUpdateTime.value,
         symbol                               |-> symbol.value,
         securityId                           |-> securityId.value,
         securityIdSource                     |-> securityIdSource.value,
         securityType                         |-> securityType.value,
         settlDate                            |-> settlDate.value,
         currency1                            |-> currency1.value,
         currency2                            |-> currency2.value,
         ratePrecision                        |-> ratePrecision.value,
         leftDps                              |-> leftDps.value,
         rightDps                             |-> rightDps.value,
         cls                                  |-> cls.value,
         bookDepthPriceThreshold              |-> bookDepthPriceThreshold.value,
         snapshotConflationInterval           |-> snapshotConflationInterval.value,
         incRefreshConflationInterval         |-> incRefreshConflationInterval.value,
         tradesFeedConflationInterval         |-> tradesFeedConflationInterval.value,
         securityDefinitionConflationInterval |-> securityDefinitionConflationInterval.value,
         depthOfBook                          |-> depthOfBook.value ], depthOfBook.rest)

ZeroSecurityDefinition ==
    [ securityUpdateAction                 |-> [i \in 1 .. 1 |-> 0],
      lastUpdateTime                       |-> [i \in 1 .. 8 |-> 0],
      symbol                               |-> [i \in 1 .. 16 |-> 0],
      securityId                           |-> [i \in 1 .. 4 |-> 0],
      securityIdSource                     |-> [i \in 1 .. 1 |-> 0],
      securityType                         |-> [i \in 1 .. 1 |-> 0],
      settlDate                            |-> ZeroSettlDate2,
      currency1                            |-> [i \in 1 .. 3 |-> 0],
      currency2                            |-> [i \in 1 .. 3 |-> 0],
      ratePrecision                        |-> [i \in 1 .. 1 |-> 0],
      leftDps                              |-> [i \in 1 .. 1 |-> 0],
      rightDps                             |-> [i \in 1 .. 1 |-> 0],
      cls                                  |-> [i \in 1 .. 1 |-> 0],
      bookDepthPriceThreshold              |-> [i \in 1 .. 8 |-> 0],
      snapshotConflationInterval           |-> ZeroSnapshotConflationInterval,
      incRefreshConflationInterval         |-> ZeroIncRefreshConflationInterval,
      tradesFeedConflationInterval         |-> ZeroTradesFeedConflationInterval,
      securityDefinitionConflationInterval |-> ZeroSecurityDefinitionConflationInterval,
      depthOfBook                          |-> [i \in 1 .. 1 |-> 0] ]

(* Security Definition at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinition ==
    { ZeroSecurityDefinition }
        \cup { [ZeroSecurityDefinition EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinition EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinition EXCEPT !.symbol = one] : one \in Sample(16) }
        \cup { [ZeroSecurityDefinition EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinition EXCEPT !.securityIdSource = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinition EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinition EXCEPT !.settlDate = one] : one \in CheckedSettlDate2 }
        \cup { [ZeroSecurityDefinition EXCEPT !.currency1 = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinition EXCEPT !.currency2 = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinition EXCEPT !.ratePrecision = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinition EXCEPT !.leftDps = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinition EXCEPT !.rightDps = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinition EXCEPT !.cls = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinition EXCEPT !.bookDepthPriceThreshold = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinition EXCEPT !.snapshotConflationInterval = one] : one \in CheckedSnapshotConflationInterval }
        \cup { [ZeroSecurityDefinition EXCEPT !.incRefreshConflationInterval = one] : one \in CheckedIncRefreshConflationInterval }
        \cup { [ZeroSecurityDefinition EXCEPT !.tradesFeedConflationInterval = one] : one \in CheckedTradesFeedConflationInterval }
        \cup { [ZeroSecurityDefinition EXCEPT !.securityDefinitionConflationInterval = one] : one \in CheckedSecurityDefinitionConflationInterval }
        \cup { [ZeroSecurityDefinition EXCEPT !.depthOfBook = one] : one \in Sample(1) }

(***************************************************************************)
(* Settl Date: 4 bytes                                                     *)
(***************************************************************************)

SettlDate3 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1) ]

EncodeSettlDate3(message) ==
    message.year
        \o message.month
        \o message.day

DecodeSettlDate3(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value ], day.rest)

ZeroSettlDate3 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0] ]

(* Settl Date at zero, then each field in turn at the values it is checked at *)
CheckedSettlDate3 ==
    { ZeroSettlDate3 }
        \cup { [ZeroSettlDate3 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroSettlDate3 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroSettlDate3 EXCEPT !.day = one] : one \in Sample(1) }

(***************************************************************************)
(* M D Statistic No M D Entries Group: 29 bytes                            *)
(***************************************************************************)

MDStatisticNoMDEntriesGroup ==
    [ mdEntryType  : Sample(1),
      transactTime : Sample(8),
      mdEntryPx    : Sample(8),
      mdEntrySize  : Sample(8),
      noTrades     : Sample(4) ]

EncodeMDStatisticNoMDEntriesGroup(message) ==
    message.mdEntryType
        \o message.transactTime
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.noTrades

DecodeMDStatisticNoMDEntriesGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET transactTime == ReadBytes(mdEntryType.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(transactTime.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET noTrades == ReadBytes(mdEntrySize.rest, 4) IN IF ~noTrades.ok THEN Fail ELSE
    Ok([ mdEntryType  |-> mdEntryType.value,
         transactTime |-> transactTime.value,
         mdEntryPx    |-> mdEntryPx.value,
         mdEntrySize  |-> mdEntrySize.value,
         noTrades     |-> noTrades.value ], noTrades.rest)

ZeroMDStatisticNoMDEntriesGroup ==
    [ mdEntryType  |-> [i \in 1 .. 1 |-> 0],
      transactTime |-> [i \in 1 .. 8 |-> 0],
      mdEntryPx    |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize  |-> [i \in 1 .. 8 |-> 0],
      noTrades     |-> [i \in 1 .. 4 |-> 0] ]

(* M D Statistic No M D Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMDStatisticNoMDEntriesGroup ==
    { ZeroMDStatisticNoMDEntriesGroup }
        \cup { [ZeroMDStatisticNoMDEntriesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroMDStatisticNoMDEntriesGroup EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMDStatisticNoMDEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroMDStatisticNoMDEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMDStatisticNoMDEntriesGroup EXCEPT !.noTrades = one] : one \in Sample(4) }

(* A run of M D Statistic No M D Entries Group, written one after another *)
RECURSIVE EncodeMDStatisticNoMDEntriesGroupList(_)
EncodeMDStatisticNoMDEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMDStatisticNoMDEntriesGroup(Head(messages)) \o EncodeMDStatisticNoMDEntriesGroupList(Tail(messages))

(* As many M D Statistic No M D Entries Group as the field that counts them says *)
RECURSIVE ReadMDStatisticNoMDEntriesGroupList(_, _)
ReadMDStatisticNoMDEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMDStatisticNoMDEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMDStatisticNoMDEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One M D Statistic No M D Entries Group of each kind, for the lists that carry them *)
OneMDStatisticNoMDEntriesGroup == { ZeroMDStatisticNoMDEntriesGroup }

(***************************************************************************)
(* M D Statistic No M D Entries Groups                                     *)
(***************************************************************************)

MDStatisticNoMDEntriesGroups ==
    [ blockLength                 : Sample(2),
      mDStatisticNoMDEntriesGroup : SampleLists(OneMDStatisticNoMDEntriesGroup) ]

EncodeMDStatisticNoMDEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.mDStatisticNoMDEntriesGroup), 2)
        \o EncodeMDStatisticNoMDEntriesGroupList(message.mDStatisticNoMDEntriesGroup)

DecodeMDStatisticNoMDEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mDStatisticNoMDEntriesGroup == ReadMDStatisticNoMDEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~mDStatisticNoMDEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength                 |-> blockLength.value,
         mDStatisticNoMDEntriesGroup |-> mDStatisticNoMDEntriesGroup.value ], mDStatisticNoMDEntriesGroup.rest)

ZeroMDStatisticNoMDEntriesGroups ==
    [ blockLength                 |-> [i \in 1 .. 2 |-> 0],
      mDStatisticNoMDEntriesGroup |-> << >> ]

(* M D Statistic No M D Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMDStatisticNoMDEntriesGroups ==
    { ZeroMDStatisticNoMDEntriesGroups }
        \cup { [ZeroMDStatisticNoMDEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMDStatisticNoMDEntriesGroups EXCEPT !.mDStatisticNoMDEntriesGroup = one] : one \in SampleLists(OneMDStatisticNoMDEntriesGroup) }

(***************************************************************************)
(* Md Statistic                                                            *)
(***************************************************************************)

MdStatistic ==
    [ securityId                   : Sample(4),
      lastUpdateTime               : Sample(8),
      globalSeqNum                 : Sample(4),
      settlDate                    : SettlDate3,
      mdStatisticStartDate         : Sample(8),
      mdStatisticEndDate           : Sample(8),
      mDStatisticNoMDEntriesGroups : MDStatisticNoMDEntriesGroups ]

EncodeMdStatistic(message) ==
    message.securityId
        \o message.lastUpdateTime
        \o message.globalSeqNum
        \o EncodeSettlDate3(message.settlDate)
        \o message.mdStatisticStartDate
        \o message.mdStatisticEndDate
        \o EncodeMDStatisticNoMDEntriesGroups(message.mDStatisticNoMDEntriesGroups)

DecodeMdStatistic(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityId.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(lastUpdateTime.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET settlDate == DecodeSettlDate3(globalSeqNum.rest) IN IF ~settlDate.ok THEN Fail ELSE
    LET mdStatisticStartDate == ReadBytes(settlDate.rest, 8) IN IF ~mdStatisticStartDate.ok THEN Fail ELSE
    LET mdStatisticEndDate == ReadBytes(mdStatisticStartDate.rest, 8) IN IF ~mdStatisticEndDate.ok THEN Fail ELSE
    LET mDStatisticNoMDEntriesGroups == DecodeMDStatisticNoMDEntriesGroups(mdStatisticEndDate.rest) IN IF ~mDStatisticNoMDEntriesGroups.ok THEN Fail ELSE
    Ok([ securityId                   |-> securityId.value,
         lastUpdateTime               |-> lastUpdateTime.value,
         globalSeqNum                 |-> globalSeqNum.value,
         settlDate                    |-> settlDate.value,
         mdStatisticStartDate         |-> mdStatisticStartDate.value,
         mdStatisticEndDate           |-> mdStatisticEndDate.value,
         mDStatisticNoMDEntriesGroups |-> mDStatisticNoMDEntriesGroups.value ], mDStatisticNoMDEntriesGroups.rest)

ZeroMdStatistic ==
    [ securityId                   |-> [i \in 1 .. 4 |-> 0],
      lastUpdateTime               |-> [i \in 1 .. 8 |-> 0],
      globalSeqNum                 |-> [i \in 1 .. 4 |-> 0],
      settlDate                    |-> ZeroSettlDate3,
      mdStatisticStartDate         |-> [i \in 1 .. 8 |-> 0],
      mdStatisticEndDate           |-> [i \in 1 .. 8 |-> 0],
      mDStatisticNoMDEntriesGroups |-> ZeroMDStatisticNoMDEntriesGroups ]

(* Md Statistic at zero, then each field in turn at the values it is checked at *)
CheckedMdStatistic ==
    { ZeroMdStatistic }
        \cup { [ZeroMdStatistic EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdStatistic EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdStatistic EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdStatistic EXCEPT !.settlDate = one] : one \in CheckedSettlDate3 }
        \cup { [ZeroMdStatistic EXCEPT !.mdStatisticStartDate = one] : one \in Sample(8) }
        \cup { [ZeroMdStatistic EXCEPT !.mdStatisticEndDate = one] : one \in Sample(8) }
        \cup { [ZeroMdStatistic EXCEPT !.mDStatisticNoMDEntriesGroups = one] : one \in CheckedMDStatisticNoMDEntriesGroups }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

AdminHeartbeatCode == 10  \* 0x0a
EndMarkerCode == 110  \* 0x6e
MdFullRefreshCode == 20  \* 0x14
MdIncrementalRefreshCode == 21  \* 0x15
MdIncrementalRefreshTradesCode == 111  \* 0x6f
SecurityDefinitionCode == 18  \* 0x12
MdStatisticCode == 30  \* 0x1e

Payload ==
    [ tag : {AdminHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {EndMarkerCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {MdFullRefreshCode}, body : MdFullRefresh ]
        \cup [ tag : {MdIncrementalRefreshCode}, body : MdIncrementalRefresh ]
        \cup [ tag : {MdIncrementalRefreshTradesCode}, body : MdIncrementalRefreshTrades ]
        \cup [ tag : {SecurityDefinitionCode}, body : SecurityDefinition ]
        \cup [ tag : {MdStatisticCode}, body : MdStatistic ]

EncodePayload(message) ==
    CASE message.tag = AdminHeartbeatCode -> << >>
      [] message.tag = EndMarkerCode -> << >>
      [] message.tag = MdFullRefreshCode -> EncodeMdFullRefresh(message.body)
      [] message.tag = MdIncrementalRefreshCode -> EncodeMdIncrementalRefresh(message.body)
      [] message.tag = MdIncrementalRefreshTradesCode -> EncodeMdIncrementalRefreshTrades(message.body)
      [] message.tag = SecurityDefinitionCode -> EncodeSecurityDefinition(message.body)
      [] message.tag = MdStatisticCode -> EncodeMdStatistic(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = AdminHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = EndMarkerCode -> Ok([empty |-> 0], bytes)
              [] tag = MdFullRefreshCode -> DecodeMdFullRefresh(bytes)
              [] tag = MdIncrementalRefreshCode -> DecodeMdIncrementalRefresh(bytes)
              [] tag = MdIncrementalRefreshTradesCode -> DecodeMdIncrementalRefreshTrades(bytes)
              [] tag = SecurityDefinitionCode -> DecodeSecurityDefinition(bytes)
              [] tag = MdStatisticCode -> DecodeMdStatistic(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> EndMarkerCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> MdFullRefreshCode, body |-> one] : one \in CheckedMdFullRefresh }
        \cup { [tag |-> MdIncrementalRefreshCode, body |-> one] : one \in CheckedMdIncrementalRefresh }
        \cup { [tag |-> MdIncrementalRefreshTradesCode, body |-> one] : one \in CheckedMdIncrementalRefreshTrades }
        \cup { [tag |-> SecurityDefinitionCode, body |-> one] : one \in CheckedSecurityDefinition }
        \cup { [tag |-> MdStatisticCode, body |-> one] : one \in CheckedMdStatistic }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeMessage(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

DecodeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

ZeroMessage ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.version = one] : one \in Sample(2) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndMarkerCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MdFullRefreshCode, body |-> ZeroMdFullRefresh]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MdIncrementalRefreshCode, body |-> ZeroMdIncrementalRefresh]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradesCode, body |-> ZeroMdIncrementalRefreshTrades]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionCode, body |-> ZeroSecurityDefinition]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MdStatisticCode, body |-> ZeroMdStatistic]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ binaryPacketHeader : BinaryPacketHeader,
      message            : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeBinaryPacketHeader(message.binaryPacketHeader)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET binaryPacketHeader == DecodeBinaryPacketHeader(bytes) IN IF ~binaryPacketHeader.ok THEN Fail ELSE
    LET message == ReadMessageAll(binaryPacketHeader.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ binaryPacketHeader |-> binaryPacketHeader.value,
         message            |-> message.value ], message.rest)

ZeroPacket ==
    [ binaryPacketHeader |-> ZeroBinaryPacketHeader,
      message            |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.binaryPacketHeader = one] : one \in CheckedBinaryPacketHeader }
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

(* Every Binary Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripBinaryPacketHeader ==
    \A message \in CheckedBinaryPacketHeader :
        LET read == DecodeBinaryPacketHeader(EncodeBinaryPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Full Refresh No M D Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMDFullRefreshNoMDEntriesGroup ==
    \A message \in CheckedMDFullRefreshNoMDEntriesGroup :
        LET read == DecodeMDFullRefreshNoMDEntriesGroup(EncodeMDFullRefreshNoMDEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Full Refresh No M D Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMDFullRefreshNoMDEntriesGroups ==
    \A message \in CheckedMDFullRefreshNoMDEntriesGroups :
        LET read == DecodeMDFullRefreshNoMDEntriesGroups(EncodeMDFullRefreshNoMDEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Full Refresh decodes back to what was encoded, and leaves nothing over *)
RoundTripMdFullRefresh ==
    \A message \in CheckedMdFullRefresh :
        LET read == DecodeMdFullRefresh(EncodeMdFullRefresh(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Incremental Refresh No M D Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMDIncrementalRefreshNoMDEntriesGroup ==
    \A message \in CheckedMDIncrementalRefreshNoMDEntriesGroup :
        LET read == DecodeMDIncrementalRefreshNoMDEntriesGroup(EncodeMDIncrementalRefreshNoMDEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Incremental Refresh No M D Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMDIncrementalRefreshNoMDEntriesGroups ==
    \A message \in CheckedMDIncrementalRefreshNoMDEntriesGroups :
        LET read == DecodeMDIncrementalRefreshNoMDEntriesGroups(EncodeMDIncrementalRefreshNoMDEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefresh ==
    \A message \in CheckedMdIncrementalRefresh :
        LET read == DecodeMdIncrementalRefresh(EncodeMdIncrementalRefresh(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Date decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeDate ==
    \A message \in CheckedTradeDate :
        LET read == DecodeTradeDate(EncodeTradeDate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settl Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlDate ==
    \A message \in CheckedSettlDate :
        LET read == DecodeSettlDate(EncodeSettlDate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Incremental Refresh Trades No M D Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMDIncrementalRefreshTradesNoMDEntriesGroup ==
    \A message \in CheckedMDIncrementalRefreshTradesNoMDEntriesGroup :
        LET read == DecodeMDIncrementalRefreshTradesNoMDEntriesGroup(EncodeMDIncrementalRefreshTradesNoMDEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Incremental Refresh Trades No M D Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMDIncrementalRefreshTradesNoMDEntriesGroups ==
    \A message \in CheckedMDIncrementalRefreshTradesNoMDEntriesGroups :
        LET read == DecodeMDIncrementalRefreshTradesNoMDEntriesGroups(EncodeMDIncrementalRefreshTradesNoMDEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Trades decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshTrades ==
    \A message \in CheckedMdIncrementalRefreshTrades :
        LET read == DecodeMdIncrementalRefreshTrades(EncodeMdIncrementalRefreshTrades(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settl Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlDate2 ==
    \A message \in CheckedSettlDate2 :
        LET read == DecodeSettlDate2(EncodeSettlDate2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Conflation Interval decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotConflationInterval ==
    \A message \in CheckedSnapshotConflationInterval :
        LET read == DecodeSnapshotConflationInterval(EncodeSnapshotConflationInterval(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inc Refresh Conflation Interval decodes back to what was encoded, and leaves nothing over *)
RoundTripIncRefreshConflationInterval ==
    \A message \in CheckedIncRefreshConflationInterval :
        LET read == DecodeIncRefreshConflationInterval(EncodeIncRefreshConflationInterval(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trades Feed Conflation Interval decodes back to what was encoded, and leaves nothing over *)
RoundTripTradesFeedConflationInterval ==
    \A message \in CheckedTradesFeedConflationInterval :
        LET read == DecodeTradesFeedConflationInterval(EncodeTradesFeedConflationInterval(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Conflation Interval decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionConflationInterval ==
    \A message \in CheckedSecurityDefinitionConflationInterval :
        LET read == DecodeSecurityDefinitionConflationInterval(EncodeSecurityDefinitionConflationInterval(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinition ==
    \A message \in CheckedSecurityDefinition :
        LET read == DecodeSecurityDefinition(EncodeSecurityDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settl Date decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlDate3 ==
    \A message \in CheckedSettlDate3 :
        LET read == DecodeSettlDate3(EncodeSettlDate3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Statistic No M D Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMDStatisticNoMDEntriesGroup ==
    \A message \in CheckedMDStatisticNoMDEntriesGroup :
        LET read == DecodeMDStatisticNoMDEntriesGroup(EncodeMDStatisticNoMDEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every M D Statistic No M D Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMDStatisticNoMDEntriesGroups ==
    \A message \in CheckedMDStatisticNoMDEntriesGroups :
        LET read == DecodeMDStatisticNoMDEntriesGroups(EncodeMDStatisticNoMDEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Statistic decodes back to what was encoded, and leaves nothing over *)
RoundTripMdStatistic ==
    \A message \in CheckedMdStatistic :
        LET read == DecodeMdStatistic(EncodeMdStatistic(message))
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

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

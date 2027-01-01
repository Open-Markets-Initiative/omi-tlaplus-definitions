-------------------- MODULE FxMatching_MarketData_v1_12 --------------------
(***************************************************************************)
(* London Stock Exchange Market Data v1.12                                 *)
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
(* Full Refresh Group: 18 bytes                                            *)
(***************************************************************************)

FullRefreshGroup ==
    [ mdEntryType    : Sample(1),
      mdEntryPx      : Sample(8),
      mdEntrySize    : Sample(8),
      numberofOrders : Sample(1) ]

EncodeFullRefreshGroup(message) ==
    message.mdEntryType
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.numberofOrders

DecodeFullRefreshGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(mdEntryType.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET numberofOrders == ReadBytes(mdEntrySize.rest, 1) IN IF ~numberofOrders.ok THEN Fail ELSE
    Ok([ mdEntryType    |-> mdEntryType.value,
         mdEntryPx      |-> mdEntryPx.value,
         mdEntrySize    |-> mdEntrySize.value,
         numberofOrders |-> numberofOrders.value ], numberofOrders.rest)

ZeroFullRefreshGroup ==
    [ mdEntryType    |-> [i \in 1 .. 1 |-> 0],
      mdEntryPx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      numberofOrders |-> [i \in 1 .. 1 |-> 0] ]

(* Full Refresh Group at zero, then each field in turn at the values it is checked at *)
CheckedFullRefreshGroup ==
    { ZeroFullRefreshGroup }
        \cup { [ZeroFullRefreshGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroFullRefreshGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroFullRefreshGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroFullRefreshGroup EXCEPT !.numberofOrders = one] : one \in Sample(1) }

(* A run of Full Refresh Group, written one after another *)
RECURSIVE EncodeFullRefreshGroupList(_)
EncodeFullRefreshGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFullRefreshGroup(Head(messages)) \o EncodeFullRefreshGroupList(Tail(messages))

(* As many Full Refresh Group as the field that counts them says *)
RECURSIVE ReadFullRefreshGroupList(_, _)
ReadFullRefreshGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFullRefreshGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFullRefreshGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Full Refresh Group of each kind, for the lists that carry them *)
OneFullRefreshGroup == { ZeroFullRefreshGroup }

(***************************************************************************)
(* Full Refresh Groups                                                     *)
(***************************************************************************)

FullRefreshGroups ==
    [ blockLength      : Sample(2),
      fullRefreshGroup : SampleLists(OneFullRefreshGroup) ]

EncodeFullRefreshGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.fullRefreshGroup), 2)
        \o EncodeFullRefreshGroupList(message.fullRefreshGroup)

DecodeFullRefreshGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fullRefreshGroup == ReadFullRefreshGroupList(numInGroup.rest, numInGroup.value) IN IF ~fullRefreshGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         fullRefreshGroup |-> fullRefreshGroup.value ], fullRefreshGroup.rest)

ZeroFullRefreshGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      fullRefreshGroup |-> << >> ]

(* Full Refresh Groups at zero, then each field in turn at the values it is checked at *)
CheckedFullRefreshGroups ==
    { ZeroFullRefreshGroups }
        \cup { [ZeroFullRefreshGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFullRefreshGroups EXCEPT !.fullRefreshGroup = one] : one \in SampleLists(OneFullRefreshGroup) }

(***************************************************************************)
(* Md Full Refresh                                                         *)
(***************************************************************************)

MdFullRefresh ==
    [ lastMsgSeqNumProcessed : Sample(8),
      securityId             : Sample(4),
      sequenceNumber         : Sample(8),
      transactTime           : Sample(8),
      securityType           : Sample(1),
      globalSeqNum           : Sample(4),
      fullRefreshGroups      : FullRefreshGroups ]

EncodeMdFullRefresh(message) ==
    message.lastMsgSeqNumProcessed
        \o message.securityId
        \o message.sequenceNumber
        \o message.transactTime
        \o message.securityType
        \o message.globalSeqNum
        \o EncodeFullRefreshGroups(message.fullRefreshGroups)

DecodeMdFullRefresh(bytes) ==
    LET lastMsgSeqNumProcessed == ReadBytes(bytes, 8) IN IF ~lastMsgSeqNumProcessed.ok THEN Fail ELSE
    LET securityId == ReadBytes(lastMsgSeqNumProcessed.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(securityId.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET securityType == ReadBytes(transactTime.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(securityType.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET fullRefreshGroups == DecodeFullRefreshGroups(globalSeqNum.rest) IN IF ~fullRefreshGroups.ok THEN Fail ELSE
    Ok([ lastMsgSeqNumProcessed |-> lastMsgSeqNumProcessed.value,
         securityId             |-> securityId.value,
         sequenceNumber         |-> sequenceNumber.value,
         transactTime           |-> transactTime.value,
         securityType           |-> securityType.value,
         globalSeqNum           |-> globalSeqNum.value,
         fullRefreshGroups      |-> fullRefreshGroups.value ], fullRefreshGroups.rest)

ZeroMdFullRefresh ==
    [ lastMsgSeqNumProcessed |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 4 |-> 0],
      sequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      transactTime           |-> [i \in 1 .. 8 |-> 0],
      securityType           |-> [i \in 1 .. 1 |-> 0],
      globalSeqNum           |-> [i \in 1 .. 4 |-> 0],
      fullRefreshGroups      |-> ZeroFullRefreshGroups ]

(* Md Full Refresh at zero, then each field in turn at the values it is checked at *)
CheckedMdFullRefresh ==
    { ZeroMdFullRefresh }
        \cup { [ZeroMdFullRefresh EXCEPT !.lastMsgSeqNumProcessed = one] : one \in Sample(8) }
        \cup { [ZeroMdFullRefresh EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdFullRefresh EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMdFullRefresh EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdFullRefresh EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroMdFullRefresh EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdFullRefresh EXCEPT !.fullRefreshGroups = one] : one \in CheckedFullRefreshGroups }

(***************************************************************************)
(* Incremental Refresh Group: 19 bytes                                     *)
(***************************************************************************)

IncrementalRefreshGroup ==
    [ mdUpdateAction : Sample(1),
      mdEntryType    : Sample(1),
      mdEntryPx      : Sample(8),
      mdEntrySize    : Sample(8),
      numberofOrders : Sample(1) ]

EncodeIncrementalRefreshGroup(message) ==
    message.mdUpdateAction
        \o message.mdEntryType
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.numberofOrders

DecodeIncrementalRefreshGroup(bytes) ==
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

ZeroIncrementalRefreshGroup ==
    [ mdUpdateAction |-> [i \in 1 .. 1 |-> 0],
      mdEntryType    |-> [i \in 1 .. 1 |-> 0],
      mdEntryPx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      numberofOrders |-> [i \in 1 .. 1 |-> 0] ]

(* Incremental Refresh Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshGroup ==
    { ZeroIncrementalRefreshGroup }
        \cup { [ZeroIncrementalRefreshGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshGroup EXCEPT !.numberofOrders = one] : one \in Sample(1) }

(* A run of Incremental Refresh Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshGroupList(_)
EncodeIncrementalRefreshGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshGroup(Head(messages)) \o EncodeIncrementalRefreshGroupList(Tail(messages))

(* As many Incremental Refresh Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshGroupList(_, _)
ReadIncrementalRefreshGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Group of each kind, for the lists that carry them *)
OneIncrementalRefreshGroup == { ZeroIncrementalRefreshGroup }

(***************************************************************************)
(* Incremental Refresh Groups                                              *)
(***************************************************************************)

IncrementalRefreshGroups ==
    [ blockLength             : Sample(2),
      incrementalRefreshGroup : SampleLists(OneIncrementalRefreshGroup) ]

EncodeIncrementalRefreshGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.incrementalRefreshGroup), 2)
        \o EncodeIncrementalRefreshGroupList(message.incrementalRefreshGroup)

DecodeIncrementalRefreshGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshGroup == ReadIncrementalRefreshGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshGroup.ok THEN Fail ELSE
    Ok([ blockLength             |-> blockLength.value,
         incrementalRefreshGroup |-> incrementalRefreshGroup.value ], incrementalRefreshGroup.rest)

ZeroIncrementalRefreshGroups ==
    [ blockLength             |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshGroup |-> << >> ]

(* Incremental Refresh Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshGroups ==
    { ZeroIncrementalRefreshGroups }
        \cup { [ZeroIncrementalRefreshGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshGroups EXCEPT !.incrementalRefreshGroup = one] : one \in SampleLists(OneIncrementalRefreshGroup) }

(***************************************************************************)
(* Md Incremental Refresh                                                  *)
(***************************************************************************)

MdIncrementalRefresh ==
    [ securityId               : Sample(4),
      sequenceNumber           : Sample(8),
      transactTime             : Sample(8),
      globalSeqNum             : Sample(4),
      incrementalRefreshGroups : IncrementalRefreshGroups ]

EncodeMdIncrementalRefresh(message) ==
    message.securityId
        \o message.sequenceNumber
        \o message.transactTime
        \o message.globalSeqNum
        \o EncodeIncrementalRefreshGroups(message.incrementalRefreshGroups)

DecodeMdIncrementalRefresh(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(securityId.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET transactTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(transactTime.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET incrementalRefreshGroups == DecodeIncrementalRefreshGroups(globalSeqNum.rest) IN IF ~incrementalRefreshGroups.ok THEN Fail ELSE
    Ok([ securityId               |-> securityId.value,
         sequenceNumber           |-> sequenceNumber.value,
         transactTime             |-> transactTime.value,
         globalSeqNum             |-> globalSeqNum.value,
         incrementalRefreshGroups |-> incrementalRefreshGroups.value ], incrementalRefreshGroups.rest)

ZeroMdIncrementalRefresh ==
    [ securityId               |-> [i \in 1 .. 4 |-> 0],
      sequenceNumber           |-> [i \in 1 .. 8 |-> 0],
      transactTime             |-> [i \in 1 .. 8 |-> 0],
      globalSeqNum             |-> [i \in 1 .. 4 |-> 0],
      incrementalRefreshGroups |-> ZeroIncrementalRefreshGroups ]

(* Md Incremental Refresh at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefresh ==
    { ZeroMdIncrementalRefresh }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefresh EXCEPT !.incrementalRefreshGroups = one] : one \in CheckedIncrementalRefreshGroups }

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
(* Incremental Refresh Trades Group: 29 bytes                              *)
(***************************************************************************)

IncrementalRefreshTradesGroup ==
    [ transactTime  : Sample(8),
      settlDate     : SettlDate,
      mdEntryPx     : Sample(8),
      mdEntrySize   : Sample(8),
      aggressorSide : Sample(1) ]

EncodeIncrementalRefreshTradesGroup(message) ==
    message.transactTime
        \o EncodeSettlDate(message.settlDate)
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.aggressorSide

DecodeIncrementalRefreshTradesGroup(bytes) ==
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

ZeroIncrementalRefreshTradesGroup ==
    [ transactTime  |-> [i \in 1 .. 8 |-> 0],
      settlDate     |-> ZeroSettlDate,
      mdEntryPx     |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize   |-> [i \in 1 .. 8 |-> 0],
      aggressorSide |-> [i \in 1 .. 1 |-> 0] ]

(* Incremental Refresh Trades Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradesGroup ==
    { ZeroIncrementalRefreshTradesGroup }
        \cup { [ZeroIncrementalRefreshTradesGroup EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradesGroup EXCEPT !.settlDate = one] : one \in CheckedSettlDate }
        \cup { [ZeroIncrementalRefreshTradesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradesGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }

(* A run of Incremental Refresh Trades Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshTradesGroupList(_)
EncodeIncrementalRefreshTradesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshTradesGroup(Head(messages)) \o EncodeIncrementalRefreshTradesGroupList(Tail(messages))

(* As many Incremental Refresh Trades Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshTradesGroupList(_, _)
ReadIncrementalRefreshTradesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshTradesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshTradesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Trades Group of each kind, for the lists that carry them *)
OneIncrementalRefreshTradesGroup == { ZeroIncrementalRefreshTradesGroup }

(***************************************************************************)
(* Incremental Refresh Trades Groups                                       *)
(***************************************************************************)

IncrementalRefreshTradesGroups ==
    [ blockLength                   : Sample(2),
      incrementalRefreshTradesGroup : SampleLists(OneIncrementalRefreshTradesGroup) ]

EncodeIncrementalRefreshTradesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.incrementalRefreshTradesGroup), 2)
        \o EncodeIncrementalRefreshTradesGroupList(message.incrementalRefreshTradesGroup)

DecodeIncrementalRefreshTradesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshTradesGroup == ReadIncrementalRefreshTradesGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshTradesGroup.ok THEN Fail ELSE
    Ok([ blockLength                   |-> blockLength.value,
         incrementalRefreshTradesGroup |-> incrementalRefreshTradesGroup.value ], incrementalRefreshTradesGroup.rest)

ZeroIncrementalRefreshTradesGroups ==
    [ blockLength                   |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshTradesGroup |-> << >> ]

(* Incremental Refresh Trades Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradesGroups ==
    { ZeroIncrementalRefreshTradesGroups }
        \cup { [ZeroIncrementalRefreshTradesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshTradesGroups EXCEPT !.incrementalRefreshTradesGroup = one] : one \in SampleLists(OneIncrementalRefreshTradesGroup) }

(***************************************************************************)
(* Md Incremental Refresh Trades                                           *)
(***************************************************************************)

MdIncrementalRefreshTrades ==
    [ securityId                     : Sample(4),
      tradeDate                      : TradeDate,
      globalSeqNum                   : Sample(4),
      incrementalRefreshTradesGroups : IncrementalRefreshTradesGroups ]

EncodeMdIncrementalRefreshTrades(message) ==
    message.securityId
        \o EncodeTradeDate(message.tradeDate)
        \o message.globalSeqNum
        \o EncodeIncrementalRefreshTradesGroups(message.incrementalRefreshTradesGroups)

DecodeMdIncrementalRefreshTrades(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET tradeDate == DecodeTradeDate(securityId.rest) IN IF ~tradeDate.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(tradeDate.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET incrementalRefreshTradesGroups == DecodeIncrementalRefreshTradesGroups(globalSeqNum.rest) IN IF ~incrementalRefreshTradesGroups.ok THEN Fail ELSE
    Ok([ securityId                     |-> securityId.value,
         tradeDate                      |-> tradeDate.value,
         globalSeqNum                   |-> globalSeqNum.value,
         incrementalRefreshTradesGroups |-> incrementalRefreshTradesGroups.value ], incrementalRefreshTradesGroups.rest)

ZeroMdIncrementalRefreshTrades ==
    [ securityId                     |-> [i \in 1 .. 4 |-> 0],
      tradeDate                      |-> ZeroTradeDate,
      globalSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      incrementalRefreshTradesGroups |-> ZeroIncrementalRefreshTradesGroups ]

(* Md Incremental Refresh Trades at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshTrades ==
    { ZeroMdIncrementalRefreshTrades }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.tradeDate = one] : one \in CheckedTradeDate }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdIncrementalRefreshTrades EXCEPT !.incrementalRefreshTradesGroups = one] : one \in CheckedIncrementalRefreshTradesGroups }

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
(* Statistic Group: 29 bytes                                               *)
(***************************************************************************)

StatisticGroup ==
    [ mdEntryType  : Sample(1),
      transactTime : Sample(8),
      mdEntryPx    : Sample(8),
      mdEntrySize  : Sample(8),
      noTrades     : Sample(4) ]

EncodeStatisticGroup(message) ==
    message.mdEntryType
        \o message.transactTime
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.noTrades

DecodeStatisticGroup(bytes) ==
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

ZeroStatisticGroup ==
    [ mdEntryType  |-> [i \in 1 .. 1 |-> 0],
      transactTime |-> [i \in 1 .. 8 |-> 0],
      mdEntryPx    |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize  |-> [i \in 1 .. 8 |-> 0],
      noTrades     |-> [i \in 1 .. 4 |-> 0] ]

(* Statistic Group at zero, then each field in turn at the values it is checked at *)
CheckedStatisticGroup ==
    { ZeroStatisticGroup }
        \cup { [ZeroStatisticGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroStatisticGroup EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroStatisticGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroStatisticGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroStatisticGroup EXCEPT !.noTrades = one] : one \in Sample(4) }

(* A run of Statistic Group, written one after another *)
RECURSIVE EncodeStatisticGroupList(_)
EncodeStatisticGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStatisticGroup(Head(messages)) \o EncodeStatisticGroupList(Tail(messages))

(* As many Statistic Group as the field that counts them says *)
RECURSIVE ReadStatisticGroupList(_, _)
ReadStatisticGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStatisticGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStatisticGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Statistic Group of each kind, for the lists that carry them *)
OneStatisticGroup == { ZeroStatisticGroup }

(***************************************************************************)
(* Statistic Groups                                                        *)
(***************************************************************************)

StatisticGroups ==
    [ blockLength    : Sample(2),
      statisticGroup : SampleLists(OneStatisticGroup) ]

EncodeStatisticGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.statisticGroup), 2)
        \o EncodeStatisticGroupList(message.statisticGroup)

DecodeStatisticGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET statisticGroup == ReadStatisticGroupList(numInGroup.rest, numInGroup.value) IN IF ~statisticGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         statisticGroup |-> statisticGroup.value ], statisticGroup.rest)

ZeroStatisticGroups ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      statisticGroup |-> << >> ]

(* Statistic Groups at zero, then each field in turn at the values it is checked at *)
CheckedStatisticGroups ==
    { ZeroStatisticGroups }
        \cup { [ZeroStatisticGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroStatisticGroups EXCEPT !.statisticGroup = one] : one \in SampleLists(OneStatisticGroup) }

(***************************************************************************)
(* Md Statistic                                                            *)
(***************************************************************************)

MdStatistic ==
    [ securityId           : Sample(4),
      lastUpdateTime       : Sample(8),
      globalSeqNum         : Sample(4),
      settlDate            : SettlDate3,
      mdStatisticStartDate : Sample(8),
      mdStatisticEndDate   : Sample(8),
      statisticGroups      : StatisticGroups ]

EncodeMdStatistic(message) ==
    message.securityId
        \o message.lastUpdateTime
        \o message.globalSeqNum
        \o EncodeSettlDate3(message.settlDate)
        \o message.mdStatisticStartDate
        \o message.mdStatisticEndDate
        \o EncodeStatisticGroups(message.statisticGroups)

DecodeMdStatistic(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityId.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET globalSeqNum == ReadBytes(lastUpdateTime.rest, 4) IN IF ~globalSeqNum.ok THEN Fail ELSE
    LET settlDate == DecodeSettlDate3(globalSeqNum.rest) IN IF ~settlDate.ok THEN Fail ELSE
    LET mdStatisticStartDate == ReadBytes(settlDate.rest, 8) IN IF ~mdStatisticStartDate.ok THEN Fail ELSE
    LET mdStatisticEndDate == ReadBytes(mdStatisticStartDate.rest, 8) IN IF ~mdStatisticEndDate.ok THEN Fail ELSE
    LET statisticGroups == DecodeStatisticGroups(mdStatisticEndDate.rest) IN IF ~statisticGroups.ok THEN Fail ELSE
    Ok([ securityId           |-> securityId.value,
         lastUpdateTime       |-> lastUpdateTime.value,
         globalSeqNum         |-> globalSeqNum.value,
         settlDate            |-> settlDate.value,
         mdStatisticStartDate |-> mdStatisticStartDate.value,
         mdStatisticEndDate   |-> mdStatisticEndDate.value,
         statisticGroups      |-> statisticGroups.value ], statisticGroups.rest)

ZeroMdStatistic ==
    [ securityId           |-> [i \in 1 .. 4 |-> 0],
      lastUpdateTime       |-> [i \in 1 .. 8 |-> 0],
      globalSeqNum         |-> [i \in 1 .. 4 |-> 0],
      settlDate            |-> ZeroSettlDate3,
      mdStatisticStartDate |-> [i \in 1 .. 8 |-> 0],
      mdStatisticEndDate   |-> [i \in 1 .. 8 |-> 0],
      statisticGroups      |-> ZeroStatisticGroups ]

(* Md Statistic at zero, then each field in turn at the values it is checked at *)
CheckedMdStatistic ==
    { ZeroMdStatistic }
        \cup { [ZeroMdStatistic EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdStatistic EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdStatistic EXCEPT !.globalSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMdStatistic EXCEPT !.settlDate = one] : one \in CheckedSettlDate3 }
        \cup { [ZeroMdStatistic EXCEPT !.mdStatisticStartDate = one] : one \in Sample(8) }
        \cup { [ZeroMdStatistic EXCEPT !.mdStatisticEndDate = one] : one \in Sample(8) }
        \cup { [ZeroMdStatistic EXCEPT !.statisticGroups = one] : one \in CheckedStatisticGroups }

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

(* Every Full Refresh Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFullRefreshGroup ==
    \A message \in CheckedFullRefreshGroup :
        LET read == DecodeFullRefreshGroup(EncodeFullRefreshGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Full Refresh Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFullRefreshGroups ==
    \A message \in CheckedFullRefreshGroups :
        LET read == DecodeFullRefreshGroups(EncodeFullRefreshGroups(message))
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

(* Every Incremental Refresh Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshGroup ==
    \A message \in CheckedIncrementalRefreshGroup :
        LET read == DecodeIncrementalRefreshGroup(EncodeIncrementalRefreshGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshGroups ==
    \A message \in CheckedIncrementalRefreshGroups :
        LET read == DecodeIncrementalRefreshGroups(EncodeIncrementalRefreshGroups(message))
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

(* Every Incremental Refresh Trades Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradesGroup ==
    \A message \in CheckedIncrementalRefreshTradesGroup :
        LET read == DecodeIncrementalRefreshTradesGroup(EncodeIncrementalRefreshTradesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trades Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradesGroups ==
    \A message \in CheckedIncrementalRefreshTradesGroups :
        LET read == DecodeIncrementalRefreshTradesGroups(EncodeIncrementalRefreshTradesGroups(message))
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

(* Every Statistic Group decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticGroup ==
    \A message \in CheckedStatisticGroup :
        LET read == DecodeStatisticGroup(EncodeStatisticGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistic Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticGroups ==
    \A message \in CheckedStatisticGroups :
        LET read == DecodeStatisticGroups(EncodeStatisticGroups(message))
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

(* Binary Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidBinaryPacketHeader ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 8),
                     sendingTime |-> Placed(9, 8),
                     hdrLen      |-> Placed(17, 1),
                     hdrVer      |-> Placed(18, 1),
                     packetLen   |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Binary Packet Header writes every byte where the model places it, and reads it from there *)
LayoutBinaryPacketHeader ==
    \A at \in DOMAIN LaidBinaryPacketHeader :
        LET laid == LaidBinaryPacketHeader[at]
            read == DecodeBinaryPacketHeader(laid.sent)
        IN  /\ EncodeBinaryPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Full Refresh Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFullRefreshGroup ==
    << [ value |-> [ mdEntryType    |-> Placed(1, 1),
                     mdEntryPx      |-> Placed(2, 8),
                     mdEntrySize    |-> Placed(10, 8),
                     numberofOrders |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Full Refresh Group writes every byte where the model places it, and reads it from there *)
LayoutFullRefreshGroup ==
    \A at \in DOMAIN LaidFullRefreshGroup :
        LET laid == LaidFullRefreshGroup[at]
            read == DecodeFullRefreshGroup(laid.sent)
        IN  /\ EncodeFullRefreshGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Full Refresh Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFullRefreshGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     fullRefreshGroup |-> <<LaidFullRefreshGroup[1].value, LaidFullRefreshGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidFullRefreshGroup[1].sent \o LaidFullRefreshGroup[1].sent ] >>

(* Full Refresh Groups writes every byte where the model places it, and reads it from there *)
LayoutFullRefreshGroups ==
    \A at \in DOMAIN LaidFullRefreshGroups :
        LET laid == LaidFullRefreshGroups[at]
            read == DecodeFullRefreshGroups(laid.sent)
        IN  /\ EncodeFullRefreshGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Full Refresh laid out: what each field holds, and the bytes the model sends it as *)
LaidMdFullRefresh ==
    << [ value |-> [ lastMsgSeqNumProcessed |-> Placed(1, 8),
                     securityId             |-> Placed(9, 4),
                     sequenceNumber         |-> Placed(13, 8),
                     transactTime           |-> Placed(21, 8),
                     securityType           |-> Placed(29, 1),
                     globalSeqNum           |-> Placed(30, 4),
                     fullRefreshGroups      |-> LaidFullRefreshGroups[1].value ],
         sent  |-> Placed(1, 33) \o LaidFullRefreshGroups[1].sent ] >>

(* Md Full Refresh writes every byte where the model places it, and reads it from there *)
LayoutMdFullRefresh ==
    \A at \in DOMAIN LaidMdFullRefresh :
        LET laid == LaidMdFullRefresh[at]
            read == DecodeMdFullRefresh(laid.sent)
        IN  /\ EncodeMdFullRefresh(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshGroup ==
    << [ value |-> [ mdUpdateAction |-> Placed(1, 1),
                     mdEntryType    |-> Placed(2, 1),
                     mdEntryPx      |-> Placed(3, 8),
                     mdEntrySize    |-> Placed(11, 8),
                     numberofOrders |-> Placed(19, 1) ],
         sent  |-> Placed(1, 19) ] >>

(* Incremental Refresh Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshGroup :
        LET laid == LaidIncrementalRefreshGroup[at]
            read == DecodeIncrementalRefreshGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshGroups ==
    << [ value |-> [ blockLength             |-> Placed(1, 2),
                     incrementalRefreshGroup |-> <<LaidIncrementalRefreshGroup[1].value, LaidIncrementalRefreshGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidIncrementalRefreshGroup[1].sent \o LaidIncrementalRefreshGroup[1].sent ] >>

(* Incremental Refresh Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshGroups :
        LET laid == LaidIncrementalRefreshGroups[at]
            read == DecodeIncrementalRefreshGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefresh ==
    << [ value |-> [ securityId               |-> Placed(1, 4),
                     sequenceNumber           |-> Placed(5, 8),
                     transactTime             |-> Placed(13, 8),
                     globalSeqNum             |-> Placed(21, 4),
                     incrementalRefreshGroups |-> LaidIncrementalRefreshGroups[1].value ],
         sent  |-> Placed(1, 24) \o LaidIncrementalRefreshGroups[1].sent ] >>

(* Md Incremental Refresh writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefresh ==
    \A at \in DOMAIN LaidMdIncrementalRefresh :
        LET laid == LaidMdIncrementalRefresh[at]
            read == DecodeMdIncrementalRefresh(laid.sent)
        IN  /\ EncodeMdIncrementalRefresh(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Date laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeDate ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Trade Date writes every byte where the model places it, and reads it from there *)
LayoutTradeDate ==
    \A at \in DOMAIN LaidTradeDate :
        LET laid == LaidTradeDate[at]
            read == DecodeTradeDate(laid.sent)
        IN  /\ EncodeTradeDate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settl Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlDate ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Settl Date writes every byte where the model places it, and reads it from there *)
LayoutSettlDate ==
    \A at \in DOMAIN LaidSettlDate :
        LET laid == LaidSettlDate[at]
            read == DecodeSettlDate(laid.sent)
        IN  /\ EncodeSettlDate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trades Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradesGroup ==
    << [ value |-> [ transactTime  |-> Placed(1, 8),
                     settlDate     |-> LaidSettlDate[1].value,
                     mdEntryPx     |-> Placed(13, 8),
                     mdEntrySize   |-> Placed(21, 8),
                     aggressorSide |-> Placed(29, 1) ],
         sent  |-> Placed(1, 8) \o LaidSettlDate[1].sent \o Placed(13, 17) ] >>

(* Incremental Refresh Trades Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradesGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshTradesGroup :
        LET laid == LaidIncrementalRefreshTradesGroup[at]
            read == DecodeIncrementalRefreshTradesGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trades Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradesGroups ==
    << [ value |-> [ blockLength                   |-> Placed(1, 2),
                     incrementalRefreshTradesGroup |-> <<LaidIncrementalRefreshTradesGroup[1].value, LaidIncrementalRefreshTradesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidIncrementalRefreshTradesGroup[1].sent \o LaidIncrementalRefreshTradesGroup[1].sent ] >>

(* Incremental Refresh Trades Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradesGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshTradesGroups :
        LET laid == LaidIncrementalRefreshTradesGroups[at]
            read == DecodeIncrementalRefreshTradesGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Trades laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshTrades ==
    << [ value |-> [ securityId                     |-> Placed(1, 4),
                     tradeDate                      |-> LaidTradeDate[1].value,
                     globalSeqNum                   |-> Placed(9, 4),
                     incrementalRefreshTradesGroups |-> LaidIncrementalRefreshTradesGroups[1].value ],
         sent  |-> Placed(1, 4) \o LaidTradeDate[1].sent \o Placed(9, 4) \o LaidIncrementalRefreshTradesGroups[1].sent ] >>

(* Md Incremental Refresh Trades writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshTrades ==
    \A at \in DOMAIN LaidMdIncrementalRefreshTrades :
        LET laid == LaidMdIncrementalRefreshTrades[at]
            read == DecodeMdIncrementalRefreshTrades(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshTrades(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settl Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlDate2 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Settl Date writes every byte where the model places it, and reads it from there *)
LayoutSettlDate2 ==
    \A at \in DOMAIN LaidSettlDate2 :
        LET laid == LaidSettlDate2[at]
            read == DecodeSettlDate2(laid.sent)
        IN  /\ EncodeSettlDate2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Conflation Interval laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotConflationInterval ==
    << [ value |-> [ hour        |-> Placed(1, 1),
                     minute      |-> Placed(2, 1),
                     second      |-> Placed(3, 1),
                     millisecond |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* Snapshot Conflation Interval writes every byte where the model places it, and reads it from there *)
LayoutSnapshotConflationInterval ==
    \A at \in DOMAIN LaidSnapshotConflationInterval :
        LET laid == LaidSnapshotConflationInterval[at]
            read == DecodeSnapshotConflationInterval(laid.sent)
        IN  /\ EncodeSnapshotConflationInterval(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inc Refresh Conflation Interval laid out: what each field holds, and the bytes the model sends it as *)
LaidIncRefreshConflationInterval ==
    << [ value |-> [ hour        |-> Placed(1, 1),
                     minute      |-> Placed(2, 1),
                     second      |-> Placed(3, 1),
                     millisecond |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* Inc Refresh Conflation Interval writes every byte where the model places it, and reads it from there *)
LayoutIncRefreshConflationInterval ==
    \A at \in DOMAIN LaidIncRefreshConflationInterval :
        LET laid == LaidIncRefreshConflationInterval[at]
            read == DecodeIncRefreshConflationInterval(laid.sent)
        IN  /\ EncodeIncRefreshConflationInterval(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trades Feed Conflation Interval laid out: what each field holds, and the bytes the model sends it as *)
LaidTradesFeedConflationInterval ==
    << [ value |-> [ hour        |-> Placed(1, 1),
                     minute      |-> Placed(2, 1),
                     second      |-> Placed(3, 1),
                     millisecond |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* Trades Feed Conflation Interval writes every byte where the model places it, and reads it from there *)
LayoutTradesFeedConflationInterval ==
    \A at \in DOMAIN LaidTradesFeedConflationInterval :
        LET laid == LaidTradesFeedConflationInterval[at]
            read == DecodeTradesFeedConflationInterval(laid.sent)
        IN  /\ EncodeTradesFeedConflationInterval(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Conflation Interval laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionConflationInterval ==
    << [ value |-> [ hour        |-> Placed(1, 1),
                     minute      |-> Placed(2, 1),
                     second      |-> Placed(3, 1),
                     millisecond |-> Placed(4, 2) ],
         sent  |-> Placed(1, 5) ] >>

(* Security Definition Conflation Interval writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionConflationInterval ==
    \A at \in DOMAIN LaidSecurityDefinitionConflationInterval :
        LET laid == LaidSecurityDefinitionConflationInterval[at]
            read == DecodeSecurityDefinitionConflationInterval(laid.sent)
        IN  /\ EncodeSecurityDefinitionConflationInterval(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinition ==
    << [ value |-> [ securityUpdateAction                 |-> Placed(1, 1),
                     lastUpdateTime                       |-> Placed(2, 8),
                     symbol                               |-> Placed(10, 16),
                     securityId                           |-> Placed(26, 4),
                     securityIdSource                     |-> Placed(30, 1),
                     securityType                         |-> Placed(31, 1),
                     settlDate                            |-> LaidSettlDate2[1].value,
                     currency1                            |-> Placed(36, 3),
                     currency2                            |-> Placed(39, 3),
                     ratePrecision                        |-> Placed(42, 1),
                     leftDps                              |-> Placed(43, 1),
                     rightDps                             |-> Placed(44, 1),
                     cls                                  |-> Placed(45, 1),
                     bookDepthPriceThreshold              |-> Placed(46, 8),
                     snapshotConflationInterval           |-> LaidSnapshotConflationInterval[1].value,
                     incRefreshConflationInterval         |-> LaidIncRefreshConflationInterval[1].value,
                     tradesFeedConflationInterval         |-> LaidTradesFeedConflationInterval[1].value,
                     securityDefinitionConflationInterval |-> LaidSecurityDefinitionConflationInterval[1].value,
                     depthOfBook                          |-> Placed(74, 1) ],
         sent  |-> Placed(1, 31) \o LaidSettlDate2[1].sent \o Placed(36, 18) \o LaidSnapshotConflationInterval[1].sent \o LaidIncRefreshConflationInterval[1].sent \o LaidTradesFeedConflationInterval[1].sent \o LaidSecurityDefinitionConflationInterval[1].sent \o Placed(74, 1) ] >>

(* Security Definition writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinition ==
    \A at \in DOMAIN LaidSecurityDefinition :
        LET laid == LaidSecurityDefinition[at]
            read == DecodeSecurityDefinition(laid.sent)
        IN  /\ EncodeSecurityDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settl Date laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlDate3 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Settl Date writes every byte where the model places it, and reads it from there *)
LayoutSettlDate3 ==
    \A at \in DOMAIN LaidSettlDate3 :
        LET laid == LaidSettlDate3[at]
            read == DecodeSettlDate3(laid.sent)
        IN  /\ EncodeSettlDate3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Statistic Group laid out: what each field holds, and the bytes the model sends it as *)
LaidStatisticGroup ==
    << [ value |-> [ mdEntryType  |-> Placed(1, 1),
                     transactTime |-> Placed(2, 8),
                     mdEntryPx    |-> Placed(10, 8),
                     mdEntrySize  |-> Placed(18, 8),
                     noTrades     |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

(* Statistic Group writes every byte where the model places it, and reads it from there *)
LayoutStatisticGroup ==
    \A at \in DOMAIN LaidStatisticGroup :
        LET laid == LaidStatisticGroup[at]
            read == DecodeStatisticGroup(laid.sent)
        IN  /\ EncodeStatisticGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Statistic Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidStatisticGroups ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     statisticGroup |-> <<LaidStatisticGroup[1].value, LaidStatisticGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidStatisticGroup[1].sent \o LaidStatisticGroup[1].sent ] >>

(* Statistic Groups writes every byte where the model places it, and reads it from there *)
LayoutStatisticGroups ==
    \A at \in DOMAIN LaidStatisticGroups :
        LET laid == LaidStatisticGroups[at]
            read == DecodeStatisticGroups(laid.sent)
        IN  /\ EncodeStatisticGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Statistic laid out: what each field holds, and the bytes the model sends it as *)
LaidMdStatistic ==
    << [ value |-> [ securityId           |-> Placed(1, 4),
                     lastUpdateTime       |-> Placed(5, 8),
                     globalSeqNum         |-> Placed(13, 4),
                     settlDate            |-> LaidSettlDate3[1].value,
                     mdStatisticStartDate |-> Placed(21, 8),
                     mdStatisticEndDate   |-> Placed(29, 8),
                     statisticGroups      |-> LaidStatisticGroups[1].value ],
         sent  |-> Placed(1, 16) \o LaidSettlDate3[1].sent \o Placed(21, 16) \o LaidStatisticGroups[1].sent ] >>

(* Md Statistic writes every byte where the model places it, and reads it from there *)
LayoutMdStatistic ==
    \A at \in DOMAIN LaidMdStatistic :
        LET laid == LaidMdStatistic[at]
            read == DecodeMdStatistic(laid.sent)
        IN  /\ EncodeMdStatistic(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ blockLength |-> Placed(1, 2),
              schemaId    |-> Placed(5, 2),
              version     |-> Placed(7, 2),
              payload     |-> [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<10, 0>> \o Placed(5, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> EndMarkerCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 2) \o <<110, 0>> \o Placed(5, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdFullRefreshCode, body |-> LaidMdFullRefresh[1].value]],
         sent  |-> Placed(1, 2) \o <<20, 0>> \o Placed(5, 4) \o LaidMdFullRefresh[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshCode, body |-> LaidMdIncrementalRefresh[1].value]],
         sent  |-> Placed(1, 2) \o <<21, 0>> \o Placed(5, 4) \o LaidMdIncrementalRefresh[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradesCode, body |-> LaidMdIncrementalRefreshTrades[1].value]],
         sent  |-> Placed(1, 2) \o <<111, 0>> \o Placed(5, 4) \o LaidMdIncrementalRefreshTrades[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionCode, body |-> LaidSecurityDefinition[1].value]],
         sent  |-> Placed(1, 2) \o <<18, 0>> \o Placed(5, 4) \o LaidSecurityDefinition[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdStatisticCode, body |-> LaidMdStatistic[1].value]],
         sent  |-> Placed(1, 2) \o <<30, 0>> \o Placed(5, 4) \o LaidMdStatistic[1].sent ] >>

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
    << [ value |-> [ binaryPacketHeader |-> LaidBinaryPacketHeader[1].value,
                     message            |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidBinaryPacketHeader[1].sent \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

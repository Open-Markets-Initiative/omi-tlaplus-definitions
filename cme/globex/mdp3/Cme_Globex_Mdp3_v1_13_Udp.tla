--------------------- MODULE Cme_Globex_Mdp3_v1_13_Udp ---------------------
(***************************************************************************)
(* CME Group Market Data Platform 3 v1.13                                  *)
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
(* Binary Packet Header: 12 bytes                                          *)
(***************************************************************************)

BinaryPacketHeader ==
    [ packetSequenceNumber : Sample(4),
      sendingTime          : Sample(8) ]

EncodeBinaryPacketHeader(message) ==
    message.packetSequenceNumber
        \o message.sendingTime

DecodeBinaryPacketHeader(bytes) ==
    LET packetSequenceNumber == ReadBytes(bytes, 4) IN IF ~packetSequenceNumber.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(packetSequenceNumber.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ packetSequenceNumber |-> packetSequenceNumber.value,
         sendingTime          |-> sendingTime.value ], sendingTime.rest)

ZeroBinaryPacketHeader ==
    [ packetSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      sendingTime          |-> [i \in 1 .. 8 |-> 0] ]

(* Binary Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedBinaryPacketHeader ==
    { ZeroBinaryPacketHeader }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.packetSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Channel Reset Group: 2 bytes                                            *)
(***************************************************************************)

ChannelResetGroup ==
    [ applId : Sample(2) ]

EncodeChannelResetGroup(message) ==
    message.applId

DecodeChannelResetGroup(bytes) ==
    LET applId == ReadBytes(bytes, 2) IN IF ~applId.ok THEN Fail ELSE
    Ok([ applId |-> applId.value ], applId.rest)

ZeroChannelResetGroup ==
    [ applId |-> [i \in 1 .. 2 |-> 0] ]

(* Channel Reset Group at zero, then each field in turn at the values it is checked at *)
CheckedChannelResetGroup ==
    { ZeroChannelResetGroup }
        \cup { [ZeroChannelResetGroup EXCEPT !.applId = one] : one \in Sample(2) }

(* A run of Channel Reset Group, written one after another *)
RECURSIVE EncodeChannelResetGroupList(_)
EncodeChannelResetGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeChannelResetGroup(Head(messages)) \o EncodeChannelResetGroupList(Tail(messages))

(* As many Channel Reset Group as the field that counts them says *)
RECURSIVE ReadChannelResetGroupList(_, _)
ReadChannelResetGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeChannelResetGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadChannelResetGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Channel Reset Group of each kind, for the lists that carry them *)
OneChannelResetGroup == { ZeroChannelResetGroup }

(***************************************************************************)
(* Channel Reset Groups                                                    *)
(***************************************************************************)

ChannelResetGroups ==
    [ blockLength       : Sample(2),
      channelResetGroup : SampleLists(OneChannelResetGroup) ]

EncodeChannelResetGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.channelResetGroup), 1)
        \o EncodeChannelResetGroupList(message.channelResetGroup)

DecodeChannelResetGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET channelResetGroup == ReadChannelResetGroupList(numInGroup.rest, numInGroup.value) IN IF ~channelResetGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         channelResetGroup |-> channelResetGroup.value ], channelResetGroup.rest)

ZeroChannelResetGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      channelResetGroup |-> << >> ]

(* Channel Reset Groups at zero, then each field in turn at the values it is checked at *)
CheckedChannelResetGroups ==
    { ZeroChannelResetGroups }
        \cup { [ZeroChannelResetGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroChannelResetGroups EXCEPT !.channelResetGroup = one] : one \in SampleLists(OneChannelResetGroup) }

(***************************************************************************)
(* Channel Reset                                                           *)
(***************************************************************************)

ChannelReset ==
    [ transactTime        : Sample(8),
      matchEventIndicator : Sample(1),
      channelResetGroups  : ChannelResetGroups ]

EncodeChannelReset(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o EncodeChannelResetGroups(message.channelResetGroups)

DecodeChannelReset(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET channelResetGroups == DecodeChannelResetGroups(matchEventIndicator.rest) IN IF ~channelResetGroups.ok THEN Fail ELSE
    Ok([ transactTime        |-> transactTime.value,
         matchEventIndicator |-> matchEventIndicator.value,
         channelResetGroups  |-> channelResetGroups.value ], channelResetGroups.rest)

ZeroChannelReset ==
    [ transactTime        |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      channelResetGroups  |-> ZeroChannelResetGroups ]

(* Channel Reset at zero, then each field in turn at the values it is checked at *)
CheckedChannelReset ==
    { ZeroChannelReset }
        \cup { [ZeroChannelReset EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroChannelReset EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroChannelReset EXCEPT !.channelResetGroups = one] : one \in CheckedChannelResetGroups }

(***************************************************************************)
(* Admin Login: 1 bytes                                                    *)
(***************************************************************************)

AdminLogin ==
    [ heartBtInt : Sample(1) ]

EncodeAdminLogin(message) ==
    message.heartBtInt

DecodeAdminLogin(bytes) ==
    LET heartBtInt == ReadBytes(bytes, 1) IN IF ~heartBtInt.ok THEN Fail ELSE
    Ok([ heartBtInt |-> heartBtInt.value ], heartBtInt.rest)

ZeroAdminLogin ==
    [ heartBtInt |-> [i \in 1 .. 1 |-> 0] ]

(* Admin Login at zero, then each field in turn at the values it is checked at *)
CheckedAdminLogin ==
    { ZeroAdminLogin }
        \cup { [ZeroAdminLogin EXCEPT !.heartBtInt = one] : one \in Sample(1) }

(***************************************************************************)
(* Admin Logout: 180 bytes                                                 *)
(***************************************************************************)

AdminLogout ==
    [ logoutText : Sample(180) ]

EncodeAdminLogout(message) ==
    message.logoutText

DecodeAdminLogout(bytes) ==
    LET logoutText == ReadBytes(bytes, 180) IN IF ~logoutText.ok THEN Fail ELSE
    Ok([ logoutText |-> logoutText.value ], logoutText.rest)

ZeroAdminLogout ==
    [ logoutText |-> [i \in 1 .. 180 |-> 0] ]

(* Admin Logout at zero, then each field in turn at the values it is checked at *)
CheckedAdminLogout ==
    { ZeroAdminLogout }
        \cup { [ZeroAdminLogout EXCEPT !.logoutText = one] : one \in Sample(180) }

(***************************************************************************)
(* Security Status: 30 bytes                                               *)
(***************************************************************************)

SecurityStatus ==
    [ transactTime          : Sample(8),
      securityGroup         : Sample(6),
      asset                 : Sample(6),
      securityIdOptional    : Sample(4),
      tradeDate             : Sample(2),
      matchEventIndicator   : Sample(1),
      securityTradingStatus : Sample(1),
      haltReason            : Sample(1),
      securityTradingEvent  : Sample(1) ]

EncodeSecurityStatus(message) ==
    message.transactTime
        \o message.securityGroup
        \o message.asset
        \o message.securityIdOptional
        \o message.tradeDate
        \o message.matchEventIndicator
        \o message.securityTradingStatus
        \o message.haltReason
        \o message.securityTradingEvent

DecodeSecurityStatus(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(transactTime.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET asset == ReadBytes(securityGroup.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET securityIdOptional == ReadBytes(asset.rest, 4) IN IF ~securityIdOptional.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(securityIdOptional.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(tradeDate.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(matchEventIndicator.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET haltReason == ReadBytes(securityTradingStatus.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    LET securityTradingEvent == ReadBytes(haltReason.rest, 1) IN IF ~securityTradingEvent.ok THEN Fail ELSE
    Ok([ transactTime          |-> transactTime.value,
         securityGroup         |-> securityGroup.value,
         asset                 |-> asset.value,
         securityIdOptional    |-> securityIdOptional.value,
         tradeDate             |-> tradeDate.value,
         matchEventIndicator   |-> matchEventIndicator.value,
         securityTradingStatus |-> securityTradingStatus.value,
         haltReason            |-> haltReason.value,
         securityTradingEvent  |-> securityTradingEvent.value ], securityTradingEvent.rest)

ZeroSecurityStatus ==
    [ transactTime          |-> [i \in 1 .. 8 |-> 0],
      securityGroup         |-> [i \in 1 .. 6 |-> 0],
      asset                 |-> [i \in 1 .. 6 |-> 0],
      securityIdOptional    |-> [i \in 1 .. 4 |-> 0],
      tradeDate             |-> [i \in 1 .. 2 |-> 0],
      matchEventIndicator   |-> [i \in 1 .. 1 |-> 0],
      securityTradingStatus |-> [i \in 1 .. 1 |-> 0],
      haltReason            |-> [i \in 1 .. 1 |-> 0],
      securityTradingEvent  |-> [i \in 1 .. 1 |-> 0] ]

(* Security Status at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatus ==
    { ZeroSecurityStatus }
        \cup { [ZeroSecurityStatus EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatus EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroSecurityStatus EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroSecurityStatus EXCEPT !.securityIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatus EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityStatus EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatus EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatus EXCEPT !.haltReason = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatus EXCEPT !.securityTradingEvent = one] : one \in Sample(1) }

(***************************************************************************)
(* Incremental Refresh Volume Group: 16 bytes                              *)
(***************************************************************************)

IncrementalRefreshVolumeGroup ==
    [ mdEntrySizeShort : Sample(4),
      securityId       : Sample(4),
      rptSeq           : Sample(4),
      mdUpdateAction   : Sample(1),
      padding3         : Sample(3) ]

EncodeIncrementalRefreshVolumeGroup(message) ==
    message.mdEntrySizeShort
        \o message.securityId
        \o message.rptSeq
        \o message.mdUpdateAction
        \o message.padding3

DecodeIncrementalRefreshVolumeGroup(bytes) ==
    LET mdEntrySizeShort == ReadBytes(bytes, 4) IN IF ~mdEntrySizeShort.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySizeShort.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(rptSeq.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET padding3 == ReadBytes(mdUpdateAction.rest, 3) IN IF ~padding3.ok THEN Fail ELSE
    Ok([ mdEntrySizeShort |-> mdEntrySizeShort.value,
         securityId       |-> securityId.value,
         rptSeq           |-> rptSeq.value,
         mdUpdateAction   |-> mdUpdateAction.value,
         padding3         |-> padding3.value ], padding3.rest)

ZeroIncrementalRefreshVolumeGroup ==
    [ mdEntrySizeShort |-> [i \in 1 .. 4 |-> 0],
      securityId       |-> [i \in 1 .. 4 |-> 0],
      rptSeq           |-> [i \in 1 .. 4 |-> 0],
      mdUpdateAction   |-> [i \in 1 .. 1 |-> 0],
      padding3         |-> [i \in 1 .. 3 |-> 0] ]

(* Incremental Refresh Volume Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshVolumeGroup ==
    { ZeroIncrementalRefreshVolumeGroup }
        \cup { [ZeroIncrementalRefreshVolumeGroup EXCEPT !.mdEntrySizeShort = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshVolumeGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshVolumeGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshVolumeGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshVolumeGroup EXCEPT !.padding3 = one] : one \in Sample(3) }

(* A run of Incremental Refresh Volume Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshVolumeGroupList(_)
EncodeIncrementalRefreshVolumeGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshVolumeGroup(Head(messages)) \o EncodeIncrementalRefreshVolumeGroupList(Tail(messages))

(* As many Incremental Refresh Volume Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshVolumeGroupList(_, _)
ReadIncrementalRefreshVolumeGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshVolumeGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshVolumeGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Volume Group of each kind, for the lists that carry them *)
OneIncrementalRefreshVolumeGroup == { ZeroIncrementalRefreshVolumeGroup }

(***************************************************************************)
(* Incremental Refresh Volume Groups                                       *)
(***************************************************************************)

IncrementalRefreshVolumeGroups ==
    [ blockLength                   : Sample(2),
      incrementalRefreshVolumeGroup : SampleLists(OneIncrementalRefreshVolumeGroup) ]

EncodeIncrementalRefreshVolumeGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshVolumeGroup), 1)
        \o EncodeIncrementalRefreshVolumeGroupList(message.incrementalRefreshVolumeGroup)

DecodeIncrementalRefreshVolumeGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshVolumeGroup == ReadIncrementalRefreshVolumeGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshVolumeGroup.ok THEN Fail ELSE
    Ok([ blockLength                   |-> blockLength.value,
         incrementalRefreshVolumeGroup |-> incrementalRefreshVolumeGroup.value ], incrementalRefreshVolumeGroup.rest)

ZeroIncrementalRefreshVolumeGroups ==
    [ blockLength                   |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshVolumeGroup |-> << >> ]

(* Incremental Refresh Volume Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshVolumeGroups ==
    { ZeroIncrementalRefreshVolumeGroups }
        \cup { [ZeroIncrementalRefreshVolumeGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshVolumeGroups EXCEPT !.incrementalRefreshVolumeGroup = one] : one \in SampleLists(OneIncrementalRefreshVolumeGroup) }

(***************************************************************************)
(* Md Incremental Refresh Volume                                           *)
(***************************************************************************)

MdIncrementalRefreshVolume ==
    [ transactTime                   : Sample(8),
      matchEventIndicator            : Sample(1),
      padding2                       : Sample(2),
      incrementalRefreshVolumeGroups : IncrementalRefreshVolumeGroups ]

EncodeMdIncrementalRefreshVolume(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshVolumeGroups(message.incrementalRefreshVolumeGroups)

DecodeMdIncrementalRefreshVolume(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshVolumeGroups == DecodeIncrementalRefreshVolumeGroups(padding2.rest) IN IF ~incrementalRefreshVolumeGroups.ok THEN Fail ELSE
    Ok([ transactTime                   |-> transactTime.value,
         matchEventIndicator            |-> matchEventIndicator.value,
         padding2                       |-> padding2.value,
         incrementalRefreshVolumeGroups |-> incrementalRefreshVolumeGroups.value ], incrementalRefreshVolumeGroups.rest)

ZeroMdIncrementalRefreshVolume ==
    [ transactTime                   |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator            |-> [i \in 1 .. 1 |-> 0],
      padding2                       |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshVolumeGroups |-> ZeroIncrementalRefreshVolumeGroups ]

(* Md Incremental Refresh Volume at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshVolume ==
    { ZeroMdIncrementalRefreshVolume }
        \cup { [ZeroMdIncrementalRefreshVolume EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshVolume EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshVolume EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshVolume EXCEPT !.incrementalRefreshVolumeGroups = one] : one \in CheckedIncrementalRefreshVolumeGroups }

(***************************************************************************)
(* Related Sym Group: 32 bytes                                             *)
(***************************************************************************)

RelatedSymGroup ==
    [ symbol       : Sample(20),
      securityId   : Sample(4),
      orderQty     : Sample(4),
      quoteType    : Sample(1),
      sideOptional : Sample(1),
      padding2     : Sample(2) ]

EncodeRelatedSymGroup(message) ==
    message.symbol
        \o message.securityId
        \o message.orderQty
        \o message.quoteType
        \o message.sideOptional
        \o message.padding2

DecodeRelatedSymGroup(bytes) ==
    LET symbol == ReadBytes(bytes, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(securityId.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET quoteType == ReadBytes(orderQty.rest, 1) IN IF ~quoteType.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(quoteType.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET padding2 == ReadBytes(sideOptional.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    Ok([ symbol       |-> symbol.value,
         securityId   |-> securityId.value,
         orderQty     |-> orderQty.value,
         quoteType    |-> quoteType.value,
         sideOptional |-> sideOptional.value,
         padding2     |-> padding2.value ], padding2.rest)

ZeroRelatedSymGroup ==
    [ symbol       |-> [i \in 1 .. 20 |-> 0],
      securityId   |-> [i \in 1 .. 4 |-> 0],
      orderQty     |-> [i \in 1 .. 4 |-> 0],
      quoteType    |-> [i \in 1 .. 1 |-> 0],
      sideOptional |-> [i \in 1 .. 1 |-> 0],
      padding2     |-> [i \in 1 .. 2 |-> 0] ]

(* Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymGroup ==
    { ZeroRelatedSymGroup }
        \cup { [ZeroRelatedSymGroup EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroRelatedSymGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroRelatedSymGroup EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroRelatedSymGroup EXCEPT !.quoteType = one] : one \in Sample(1) }
        \cup { [ZeroRelatedSymGroup EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroRelatedSymGroup EXCEPT !.padding2 = one] : one \in Sample(2) }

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
    [ blockLength     : Sample(2),
      relatedSymGroup : SampleLists(OneRelatedSymGroup) ]

EncodeRelatedSymGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.relatedSymGroup), 1)
        \o EncodeRelatedSymGroupList(message.relatedSymGroup)

DecodeRelatedSymGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET relatedSymGroup == ReadRelatedSymGroupList(numInGroup.rest, numInGroup.value) IN IF ~relatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         relatedSymGroup |-> relatedSymGroup.value ], relatedSymGroup.rest)

ZeroRelatedSymGroups ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      relatedSymGroup |-> << >> ]

(* Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymGroups ==
    { ZeroRelatedSymGroups }
        \cup { [ZeroRelatedSymGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRelatedSymGroups EXCEPT !.relatedSymGroup = one] : one \in SampleLists(OneRelatedSymGroup) }

(***************************************************************************)
(* Quote Request                                                           *)
(***************************************************************************)

QuoteRequest ==
    [ transactTime        : Sample(8),
      quoteReqId          : Sample(23),
      matchEventIndicator : Sample(1),
      padding3            : Sample(3),
      relatedSymGroups    : RelatedSymGroups ]

EncodeQuoteRequest(message) ==
    message.transactTime
        \o message.quoteReqId
        \o message.matchEventIndicator
        \o message.padding3
        \o EncodeRelatedSymGroups(message.relatedSymGroups)

DecodeQuoteRequest(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(transactTime.rest, 23) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(quoteReqId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding3 == ReadBytes(matchEventIndicator.rest, 3) IN IF ~padding3.ok THEN Fail ELSE
    LET relatedSymGroups == DecodeRelatedSymGroups(padding3.rest) IN IF ~relatedSymGroups.ok THEN Fail ELSE
    Ok([ transactTime        |-> transactTime.value,
         quoteReqId          |-> quoteReqId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         padding3            |-> padding3.value,
         relatedSymGroups    |-> relatedSymGroups.value ], relatedSymGroups.rest)

ZeroQuoteRequest ==
    [ transactTime        |-> [i \in 1 .. 8 |-> 0],
      quoteReqId          |-> [i \in 1 .. 23 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      padding3            |-> [i \in 1 .. 3 |-> 0],
      relatedSymGroups    |-> ZeroRelatedSymGroups ]

(* Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequest ==
    { ZeroQuoteRequest }
        \cup { [ZeroQuoteRequest EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequest EXCEPT !.quoteReqId = one] : one \in Sample(23) }
        \cup { [ZeroQuoteRequest EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequest EXCEPT !.padding3 = one] : one \in Sample(3) }
        \cup { [ZeroQuoteRequest EXCEPT !.relatedSymGroups = one] : one \in CheckedRelatedSymGroups }

(***************************************************************************)
(* Incremental Refresh Book Group: 32 bytes                                *)
(***************************************************************************)

IncrementalRefreshBookGroup ==
    [ mdEntryPxOptionalEx      : Sample(8),
      mdEntrySizeShortOptional : Sample(4),
      securityId               : Sample(4),
      rptSeq                   : Sample(4),
      numberOfOrdersOptional   : Sample(4),
      mdPriceLevel             : Sample(1),
      mdUpdateAction           : Sample(1),
      mdEntryTypeBook          : Sample(1),
      tradeableSize            : Sample(4),
      padding1                 : Sample(1) ]

EncodeIncrementalRefreshBookGroup(message) ==
    message.mdEntryPxOptionalEx
        \o message.mdEntrySizeShortOptional
        \o message.securityId
        \o message.rptSeq
        \o message.numberOfOrdersOptional
        \o message.mdPriceLevel
        \o message.mdUpdateAction
        \o message.mdEntryTypeBook
        \o message.tradeableSize
        \o message.padding1

DecodeIncrementalRefreshBookGroup(bytes) ==
    LET mdEntryPxOptionalEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdEntrySizeShortOptional == ReadBytes(mdEntryPxOptionalEx.rest, 4) IN IF ~mdEntrySizeShortOptional.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySizeShortOptional.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET numberOfOrdersOptional == ReadBytes(rptSeq.rest, 4) IN IF ~numberOfOrdersOptional.ok THEN Fail ELSE
    LET mdPriceLevel == ReadBytes(numberOfOrdersOptional.rest, 1) IN IF ~mdPriceLevel.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(mdPriceLevel.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryTypeBook == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryTypeBook.ok THEN Fail ELSE
    LET tradeableSize == ReadBytes(mdEntryTypeBook.rest, 4) IN IF ~tradeableSize.ok THEN Fail ELSE
    LET padding1 == ReadBytes(tradeableSize.rest, 1) IN IF ~padding1.ok THEN Fail ELSE
    Ok([ mdEntryPxOptionalEx      |-> mdEntryPxOptionalEx.value,
         mdEntrySizeShortOptional |-> mdEntrySizeShortOptional.value,
         securityId               |-> securityId.value,
         rptSeq                   |-> rptSeq.value,
         numberOfOrdersOptional   |-> numberOfOrdersOptional.value,
         mdPriceLevel             |-> mdPriceLevel.value,
         mdUpdateAction           |-> mdUpdateAction.value,
         mdEntryTypeBook          |-> mdEntryTypeBook.value,
         tradeableSize            |-> tradeableSize.value,
         padding1                 |-> padding1.value ], padding1.rest)

ZeroIncrementalRefreshBookGroup ==
    [ mdEntryPxOptionalEx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeShortOptional |-> [i \in 1 .. 4 |-> 0],
      securityId               |-> [i \in 1 .. 4 |-> 0],
      rptSeq                   |-> [i \in 1 .. 4 |-> 0],
      numberOfOrdersOptional   |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevel             |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction           |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypeBook          |-> [i \in 1 .. 1 |-> 0],
      tradeableSize            |-> [i \in 1 .. 4 |-> 0],
      padding1                 |-> [i \in 1 .. 1 |-> 0] ]

(* Incremental Refresh Book Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookGroup ==
    { ZeroIncrementalRefreshBookGroup }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.mdEntrySizeShortOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.numberOfOrdersOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.mdPriceLevel = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.mdEntryTypeBook = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.tradeableSize = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookGroup EXCEPT !.padding1 = one] : one \in Sample(1) }

(* A run of Incremental Refresh Book Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshBookGroupList(_)
EncodeIncrementalRefreshBookGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshBookGroup(Head(messages)) \o EncodeIncrementalRefreshBookGroupList(Tail(messages))

(* As many Incremental Refresh Book Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshBookGroupList(_, _)
ReadIncrementalRefreshBookGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshBookGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshBookGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Book Group of each kind, for the lists that carry them *)
OneIncrementalRefreshBookGroup == { ZeroIncrementalRefreshBookGroup }

(***************************************************************************)
(* Incremental Refresh Book Groups                                         *)
(***************************************************************************)

IncrementalRefreshBookGroups ==
    [ blockLength                 : Sample(2),
      incrementalRefreshBookGroup : SampleLists(OneIncrementalRefreshBookGroup) ]

EncodeIncrementalRefreshBookGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshBookGroup), 1)
        \o EncodeIncrementalRefreshBookGroupList(message.incrementalRefreshBookGroup)

DecodeIncrementalRefreshBookGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshBookGroup == ReadIncrementalRefreshBookGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshBookGroup.ok THEN Fail ELSE
    Ok([ blockLength                 |-> blockLength.value,
         incrementalRefreshBookGroup |-> incrementalRefreshBookGroup.value ], incrementalRefreshBookGroup.rest)

ZeroIncrementalRefreshBookGroups ==
    [ blockLength                 |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshBookGroup |-> << >> ]

(* Incremental Refresh Book Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookGroups ==
    { ZeroIncrementalRefreshBookGroups }
        \cup { [ZeroIncrementalRefreshBookGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshBookGroups EXCEPT !.incrementalRefreshBookGroup = one] : one \in SampleLists(OneIncrementalRefreshBookGroup) }

(***************************************************************************)
(* Incremental Refresh Book Order Id Group: 24 bytes                       *)
(***************************************************************************)

IncrementalRefreshBookOrderIdGroup ==
    [ orderId                 : Sample(8),
      mdOrderPriorityOptional : Sample(8),
      mdDisplayQtyOptional    : Sample(4),
      referenceId             : Sample(1),
      orderUpdateAction       : Sample(1),
      padding2                : Sample(2) ]

EncodeIncrementalRefreshBookOrderIdGroup(message) ==
    message.orderId
        \o message.mdOrderPriorityOptional
        \o message.mdDisplayQtyOptional
        \o message.referenceId
        \o message.orderUpdateAction
        \o message.padding2

DecodeIncrementalRefreshBookOrderIdGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET mdOrderPriorityOptional == ReadBytes(orderId.rest, 8) IN IF ~mdOrderPriorityOptional.ok THEN Fail ELSE
    LET mdDisplayQtyOptional == ReadBytes(mdOrderPriorityOptional.rest, 4) IN IF ~mdDisplayQtyOptional.ok THEN Fail ELSE
    LET referenceId == ReadBytes(mdDisplayQtyOptional.rest, 1) IN IF ~referenceId.ok THEN Fail ELSE
    LET orderUpdateAction == ReadBytes(referenceId.rest, 1) IN IF ~orderUpdateAction.ok THEN Fail ELSE
    LET padding2 == ReadBytes(orderUpdateAction.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    Ok([ orderId                 |-> orderId.value,
         mdOrderPriorityOptional |-> mdOrderPriorityOptional.value,
         mdDisplayQtyOptional    |-> mdDisplayQtyOptional.value,
         referenceId             |-> referenceId.value,
         orderUpdateAction       |-> orderUpdateAction.value,
         padding2                |-> padding2.value ], padding2.rest)

ZeroIncrementalRefreshBookOrderIdGroup ==
    [ orderId                 |-> [i \in 1 .. 8 |-> 0],
      mdOrderPriorityOptional |-> [i \in 1 .. 8 |-> 0],
      mdDisplayQtyOptional    |-> [i \in 1 .. 4 |-> 0],
      referenceId             |-> [i \in 1 .. 1 |-> 0],
      orderUpdateAction       |-> [i \in 1 .. 1 |-> 0],
      padding2                |-> [i \in 1 .. 2 |-> 0] ]

(* Incremental Refresh Book Order Id Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookOrderIdGroup ==
    { ZeroIncrementalRefreshBookOrderIdGroup }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup EXCEPT !.mdOrderPriorityOptional = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup EXCEPT !.mdDisplayQtyOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup EXCEPT !.referenceId = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup EXCEPT !.orderUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup EXCEPT !.padding2 = one] : one \in Sample(2) }

(* A run of Incremental Refresh Book Order Id Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshBookOrderIdGroupList(_)
EncodeIncrementalRefreshBookOrderIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshBookOrderIdGroup(Head(messages)) \o EncodeIncrementalRefreshBookOrderIdGroupList(Tail(messages))

(* As many Incremental Refresh Book Order Id Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshBookOrderIdGroupList(_, _)
ReadIncrementalRefreshBookOrderIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshBookOrderIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshBookOrderIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Book Order Id Group of each kind, for the lists that carry them *)
OneIncrementalRefreshBookOrderIdGroup == { ZeroIncrementalRefreshBookOrderIdGroup }

(***************************************************************************)
(* Incremental Refresh Book Order Id Groups                                *)
(***************************************************************************)

IncrementalRefreshBookOrderIdGroups ==
    [ blockLength                        : Sample(2),
      padding5                           : Sample(5),
      incrementalRefreshBookOrderIdGroup : SampleLists(OneIncrementalRefreshBookOrderIdGroup) ]

EncodeIncrementalRefreshBookOrderIdGroups(message) ==
    message.blockLength
        \o message.padding5
        \o EncodeUIntBE(Len(message.incrementalRefreshBookOrderIdGroup), 1)
        \o EncodeIncrementalRefreshBookOrderIdGroupList(message.incrementalRefreshBookOrderIdGroup)

DecodeIncrementalRefreshBookOrderIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET padding5 == ReadBytes(blockLength.rest, 5) IN IF ~padding5.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(padding5.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshBookOrderIdGroup == ReadIncrementalRefreshBookOrderIdGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshBookOrderIdGroup.ok THEN Fail ELSE
    Ok([ blockLength                        |-> blockLength.value,
         padding5                           |-> padding5.value,
         incrementalRefreshBookOrderIdGroup |-> incrementalRefreshBookOrderIdGroup.value ], incrementalRefreshBookOrderIdGroup.rest)

ZeroIncrementalRefreshBookOrderIdGroups ==
    [ blockLength                        |-> [i \in 1 .. 2 |-> 0],
      padding5                           |-> [i \in 1 .. 5 |-> 0],
      incrementalRefreshBookOrderIdGroup |-> << >> ]

(* Incremental Refresh Book Order Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookOrderIdGroups ==
    { ZeroIncrementalRefreshBookOrderIdGroups }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroups EXCEPT !.padding5 = one] : one \in Sample(5) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroups EXCEPT !.incrementalRefreshBookOrderIdGroup = one] : one \in SampleLists(OneIncrementalRefreshBookOrderIdGroup) }

(***************************************************************************)
(* Md Incremental Refresh Book                                             *)
(***************************************************************************)

MdIncrementalRefreshBook ==
    [ transactTime                        : Sample(8),
      matchEventIndicator                 : Sample(1),
      padding2                            : Sample(2),
      incrementalRefreshBookGroups        : IncrementalRefreshBookGroups,
      incrementalRefreshBookOrderIdGroups : IncrementalRefreshBookOrderIdGroups ]

EncodeMdIncrementalRefreshBook(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshBookGroups(message.incrementalRefreshBookGroups)
        \o EncodeIncrementalRefreshBookOrderIdGroups(message.incrementalRefreshBookOrderIdGroups)

DecodeMdIncrementalRefreshBook(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshBookGroups == DecodeIncrementalRefreshBookGroups(padding2.rest) IN IF ~incrementalRefreshBookGroups.ok THEN Fail ELSE
    LET incrementalRefreshBookOrderIdGroups == DecodeIncrementalRefreshBookOrderIdGroups(incrementalRefreshBookGroups.rest) IN IF ~incrementalRefreshBookOrderIdGroups.ok THEN Fail ELSE
    Ok([ transactTime                        |-> transactTime.value,
         matchEventIndicator                 |-> matchEventIndicator.value,
         padding2                            |-> padding2.value,
         incrementalRefreshBookGroups        |-> incrementalRefreshBookGroups.value,
         incrementalRefreshBookOrderIdGroups |-> incrementalRefreshBookOrderIdGroups.value ], incrementalRefreshBookOrderIdGroups.rest)

ZeroMdIncrementalRefreshBook ==
    [ transactTime                        |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                 |-> [i \in 1 .. 1 |-> 0],
      padding2                            |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshBookGroups        |-> ZeroIncrementalRefreshBookGroups,
      incrementalRefreshBookOrderIdGroups |-> ZeroIncrementalRefreshBookOrderIdGroups ]

(* Md Incremental Refresh Book at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshBook ==
    { ZeroMdIncrementalRefreshBook }
        \cup { [ZeroMdIncrementalRefreshBook EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshBook EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshBook EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshBook EXCEPT !.incrementalRefreshBookGroups = one] : one \in CheckedIncrementalRefreshBookGroups }
        \cup { [ZeroMdIncrementalRefreshBook EXCEPT !.incrementalRefreshBookOrderIdGroups = one] : one \in CheckedIncrementalRefreshBookOrderIdGroups }

(***************************************************************************)
(* Incremental Refresh Order Book Group: 40 bytes                          *)
(***************************************************************************)

IncrementalRefreshOrderBookGroup ==
    [ orderIdOptional         : Sample(8),
      mdOrderPriorityOptional : Sample(8),
      mdEntryPxOptionalEx     : Sample(8),
      mdDisplayQtyOptional    : Sample(4),
      securityId              : Sample(4),
      mdUpdateAction          : Sample(1),
      mdEntryTypeBook         : Sample(1),
      padding6                : Sample(6) ]

EncodeIncrementalRefreshOrderBookGroup(message) ==
    message.orderIdOptional
        \o message.mdOrderPriorityOptional
        \o message.mdEntryPxOptionalEx
        \o message.mdDisplayQtyOptional
        \o message.securityId
        \o message.mdUpdateAction
        \o message.mdEntryTypeBook
        \o message.padding6

DecodeIncrementalRefreshOrderBookGroup(bytes) ==
    LET orderIdOptional == ReadBytes(bytes, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET mdOrderPriorityOptional == ReadBytes(orderIdOptional.rest, 8) IN IF ~mdOrderPriorityOptional.ok THEN Fail ELSE
    LET mdEntryPxOptionalEx == ReadBytes(mdOrderPriorityOptional.rest, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdDisplayQtyOptional == ReadBytes(mdEntryPxOptionalEx.rest, 4) IN IF ~mdDisplayQtyOptional.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdDisplayQtyOptional.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(securityId.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryTypeBook == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryTypeBook.ok THEN Fail ELSE
    LET padding6 == ReadBytes(mdEntryTypeBook.rest, 6) IN IF ~padding6.ok THEN Fail ELSE
    Ok([ orderIdOptional         |-> orderIdOptional.value,
         mdOrderPriorityOptional |-> mdOrderPriorityOptional.value,
         mdEntryPxOptionalEx     |-> mdEntryPxOptionalEx.value,
         mdDisplayQtyOptional    |-> mdDisplayQtyOptional.value,
         securityId              |-> securityId.value,
         mdUpdateAction          |-> mdUpdateAction.value,
         mdEntryTypeBook         |-> mdEntryTypeBook.value,
         padding6                |-> padding6.value ], padding6.rest)

ZeroIncrementalRefreshOrderBookGroup ==
    [ orderIdOptional         |-> [i \in 1 .. 8 |-> 0],
      mdOrderPriorityOptional |-> [i \in 1 .. 8 |-> 0],
      mdEntryPxOptionalEx     |-> [i \in 1 .. 8 |-> 0],
      mdDisplayQtyOptional    |-> [i \in 1 .. 4 |-> 0],
      securityId              |-> [i \in 1 .. 4 |-> 0],
      mdUpdateAction          |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypeBook         |-> [i \in 1 .. 1 |-> 0],
      padding6                |-> [i \in 1 .. 6 |-> 0] ]

(* Incremental Refresh Order Book Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshOrderBookGroup ==
    { ZeroIncrementalRefreshOrderBookGroup }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.mdOrderPriorityOptional = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.mdDisplayQtyOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.mdEntryTypeBook = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshOrderBookGroup EXCEPT !.padding6 = one] : one \in Sample(6) }

(* A run of Incremental Refresh Order Book Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshOrderBookGroupList(_)
EncodeIncrementalRefreshOrderBookGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshOrderBookGroup(Head(messages)) \o EncodeIncrementalRefreshOrderBookGroupList(Tail(messages))

(* As many Incremental Refresh Order Book Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshOrderBookGroupList(_, _)
ReadIncrementalRefreshOrderBookGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshOrderBookGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshOrderBookGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Order Book Group of each kind, for the lists that carry them *)
OneIncrementalRefreshOrderBookGroup == { ZeroIncrementalRefreshOrderBookGroup }

(***************************************************************************)
(* Incremental Refresh Order Book Groups                                   *)
(***************************************************************************)

IncrementalRefreshOrderBookGroups ==
    [ blockLength                      : Sample(2),
      incrementalRefreshOrderBookGroup : SampleLists(OneIncrementalRefreshOrderBookGroup) ]

EncodeIncrementalRefreshOrderBookGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshOrderBookGroup), 1)
        \o EncodeIncrementalRefreshOrderBookGroupList(message.incrementalRefreshOrderBookGroup)

DecodeIncrementalRefreshOrderBookGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshOrderBookGroup == ReadIncrementalRefreshOrderBookGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshOrderBookGroup.ok THEN Fail ELSE
    Ok([ blockLength                      |-> blockLength.value,
         incrementalRefreshOrderBookGroup |-> incrementalRefreshOrderBookGroup.value ], incrementalRefreshOrderBookGroup.rest)

ZeroIncrementalRefreshOrderBookGroups ==
    [ blockLength                      |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshOrderBookGroup |-> << >> ]

(* Incremental Refresh Order Book Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshOrderBookGroups ==
    { ZeroIncrementalRefreshOrderBookGroups }
        \cup { [ZeroIncrementalRefreshOrderBookGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshOrderBookGroups EXCEPT !.incrementalRefreshOrderBookGroup = one] : one \in SampleLists(OneIncrementalRefreshOrderBookGroup) }

(***************************************************************************)
(* Md Incremental Refresh Order Book                                       *)
(***************************************************************************)

MdIncrementalRefreshOrderBook ==
    [ transactTime                      : Sample(8),
      matchEventIndicator               : Sample(1),
      padding2                          : Sample(2),
      incrementalRefreshOrderBookGroups : IncrementalRefreshOrderBookGroups ]

EncodeMdIncrementalRefreshOrderBook(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshOrderBookGroups(message.incrementalRefreshOrderBookGroups)

DecodeMdIncrementalRefreshOrderBook(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshOrderBookGroups == DecodeIncrementalRefreshOrderBookGroups(padding2.rest) IN IF ~incrementalRefreshOrderBookGroups.ok THEN Fail ELSE
    Ok([ transactTime                      |-> transactTime.value,
         matchEventIndicator               |-> matchEventIndicator.value,
         padding2                          |-> padding2.value,
         incrementalRefreshOrderBookGroups |-> incrementalRefreshOrderBookGroups.value ], incrementalRefreshOrderBookGroups.rest)

ZeroMdIncrementalRefreshOrderBook ==
    [ transactTime                      |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator               |-> [i \in 1 .. 1 |-> 0],
      padding2                          |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshOrderBookGroups |-> ZeroIncrementalRefreshOrderBookGroups ]

(* Md Incremental Refresh Order Book at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshOrderBook ==
    { ZeroMdIncrementalRefreshOrderBook }
        \cup { [ZeroMdIncrementalRefreshOrderBook EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshOrderBook EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshOrderBook EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshOrderBook EXCEPT !.incrementalRefreshOrderBookGroups = one] : one \in CheckedIncrementalRefreshOrderBookGroups }

(***************************************************************************)
(* Incremental Refresh Trade Summary Group: 32 bytes                       *)
(***************************************************************************)

IncrementalRefreshTradeSummaryGroup ==
    [ mdEntryPxEx          : Sample(8),
      mdEntrySizeShort     : Sample(4),
      securityId           : Sample(4),
      rptSeq               : Sample(4),
      numberOfOrders       : Sample(4),
      aggressorSide        : Sample(1),
      mdUpdateAction       : Sample(1),
      mdTradeEntryOptional : Sample(4),
      padding2             : Sample(2) ]

EncodeIncrementalRefreshTradeSummaryGroup(message) ==
    message.mdEntryPxEx
        \o message.mdEntrySizeShort
        \o message.securityId
        \o message.rptSeq
        \o message.numberOfOrders
        \o message.aggressorSide
        \o message.mdUpdateAction
        \o message.mdTradeEntryOptional
        \o message.padding2

DecodeIncrementalRefreshTradeSummaryGroup(bytes) ==
    LET mdEntryPxEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxEx.ok THEN Fail ELSE
    LET mdEntrySizeShort == ReadBytes(mdEntryPxEx.rest, 4) IN IF ~mdEntrySizeShort.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySizeShort.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(rptSeq.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(numberOfOrders.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(aggressorSide.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdTradeEntryOptional == ReadBytes(mdUpdateAction.rest, 4) IN IF ~mdTradeEntryOptional.ok THEN Fail ELSE
    LET padding2 == ReadBytes(mdTradeEntryOptional.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    Ok([ mdEntryPxEx          |-> mdEntryPxEx.value,
         mdEntrySizeShort     |-> mdEntrySizeShort.value,
         securityId           |-> securityId.value,
         rptSeq               |-> rptSeq.value,
         numberOfOrders       |-> numberOfOrders.value,
         aggressorSide        |-> aggressorSide.value,
         mdUpdateAction       |-> mdUpdateAction.value,
         mdTradeEntryOptional |-> mdTradeEntryOptional.value,
         padding2             |-> padding2.value ], padding2.rest)

ZeroIncrementalRefreshTradeSummaryGroup ==
    [ mdEntryPxEx          |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeShort     |-> [i \in 1 .. 4 |-> 0],
      securityId           |-> [i \in 1 .. 4 |-> 0],
      rptSeq               |-> [i \in 1 .. 4 |-> 0],
      numberOfOrders       |-> [i \in 1 .. 4 |-> 0],
      aggressorSide        |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction       |-> [i \in 1 .. 1 |-> 0],
      mdTradeEntryOptional |-> [i \in 1 .. 4 |-> 0],
      padding2             |-> [i \in 1 .. 2 |-> 0] ]

(* Incremental Refresh Trade Summary Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryGroup ==
    { ZeroIncrementalRefreshTradeSummaryGroup }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.mdEntryPxEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.mdEntrySizeShort = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.mdTradeEntryOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroup EXCEPT !.padding2 = one] : one \in Sample(2) }

(* A run of Incremental Refresh Trade Summary Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshTradeSummaryGroupList(_)
EncodeIncrementalRefreshTradeSummaryGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshTradeSummaryGroup(Head(messages)) \o EncodeIncrementalRefreshTradeSummaryGroupList(Tail(messages))

(* As many Incremental Refresh Trade Summary Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshTradeSummaryGroupList(_, _)
ReadIncrementalRefreshTradeSummaryGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshTradeSummaryGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshTradeSummaryGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Trade Summary Group of each kind, for the lists that carry them *)
OneIncrementalRefreshTradeSummaryGroup == { ZeroIncrementalRefreshTradeSummaryGroup }

(***************************************************************************)
(* Incremental Refresh Trade Summary Groups                                *)
(***************************************************************************)

IncrementalRefreshTradeSummaryGroups ==
    [ blockLength                         : Sample(2),
      incrementalRefreshTradeSummaryGroup : SampleLists(OneIncrementalRefreshTradeSummaryGroup) ]

EncodeIncrementalRefreshTradeSummaryGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshTradeSummaryGroup), 1)
        \o EncodeIncrementalRefreshTradeSummaryGroupList(message.incrementalRefreshTradeSummaryGroup)

DecodeIncrementalRefreshTradeSummaryGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryGroup == ReadIncrementalRefreshTradeSummaryGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshTradeSummaryGroup.ok THEN Fail ELSE
    Ok([ blockLength                         |-> blockLength.value,
         incrementalRefreshTradeSummaryGroup |-> incrementalRefreshTradeSummaryGroup.value ], incrementalRefreshTradeSummaryGroup.rest)

ZeroIncrementalRefreshTradeSummaryGroups ==
    [ blockLength                         |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshTradeSummaryGroup |-> << >> ]

(* Incremental Refresh Trade Summary Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryGroups ==
    { ZeroIncrementalRefreshTradeSummaryGroups }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshTradeSummaryGroups EXCEPT !.incrementalRefreshTradeSummaryGroup = one] : one \in SampleLists(OneIncrementalRefreshTradeSummaryGroup) }

(***************************************************************************)
(* Incremental Refresh Trade Summary Order Id Group: 16 bytes              *)
(***************************************************************************)

IncrementalRefreshTradeSummaryOrderIdGroup ==
    [ orderId  : Sample(8),
      lastQty  : Sample(4),
      padding4 : Sample(4) ]

EncodeIncrementalRefreshTradeSummaryOrderIdGroup(message) ==
    message.orderId
        \o message.lastQty
        \o message.padding4

DecodeIncrementalRefreshTradeSummaryOrderIdGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(orderId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET padding4 == ReadBytes(lastQty.rest, 4) IN IF ~padding4.ok THEN Fail ELSE
    Ok([ orderId  |-> orderId.value,
         lastQty  |-> lastQty.value,
         padding4 |-> padding4.value ], padding4.rest)

ZeroIncrementalRefreshTradeSummaryOrderIdGroup ==
    [ orderId  |-> [i \in 1 .. 8 |-> 0],
      lastQty  |-> [i \in 1 .. 4 |-> 0],
      padding4 |-> [i \in 1 .. 4 |-> 0] ]

(* Incremental Refresh Trade Summary Order Id Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryOrderIdGroup ==
    { ZeroIncrementalRefreshTradeSummaryOrderIdGroup }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroup EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroup EXCEPT !.padding4 = one] : one \in Sample(4) }

(* A run of Incremental Refresh Trade Summary Order Id Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshTradeSummaryOrderIdGroupList(_)
EncodeIncrementalRefreshTradeSummaryOrderIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshTradeSummaryOrderIdGroup(Head(messages)) \o EncodeIncrementalRefreshTradeSummaryOrderIdGroupList(Tail(messages))

(* As many Incremental Refresh Trade Summary Order Id Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshTradeSummaryOrderIdGroupList(_, _)
ReadIncrementalRefreshTradeSummaryOrderIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshTradeSummaryOrderIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshTradeSummaryOrderIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Trade Summary Order Id Group of each kind, for the lists that carry them *)
OneIncrementalRefreshTradeSummaryOrderIdGroup == { ZeroIncrementalRefreshTradeSummaryOrderIdGroup }

(***************************************************************************)
(* Incremental Refresh Trade Summary Order Id Groups                       *)
(***************************************************************************)

IncrementalRefreshTradeSummaryOrderIdGroups ==
    [ blockLength                                : Sample(2),
      padding5                                   : Sample(5),
      incrementalRefreshTradeSummaryOrderIdGroup : SampleLists(OneIncrementalRefreshTradeSummaryOrderIdGroup) ]

EncodeIncrementalRefreshTradeSummaryOrderIdGroups(message) ==
    message.blockLength
        \o message.padding5
        \o EncodeUIntBE(Len(message.incrementalRefreshTradeSummaryOrderIdGroup), 1)
        \o EncodeIncrementalRefreshTradeSummaryOrderIdGroupList(message.incrementalRefreshTradeSummaryOrderIdGroup)

DecodeIncrementalRefreshTradeSummaryOrderIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET padding5 == ReadBytes(blockLength.rest, 5) IN IF ~padding5.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(padding5.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryOrderIdGroup == ReadIncrementalRefreshTradeSummaryOrderIdGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshTradeSummaryOrderIdGroup.ok THEN Fail ELSE
    Ok([ blockLength                                |-> blockLength.value,
         padding5                                   |-> padding5.value,
         incrementalRefreshTradeSummaryOrderIdGroup |-> incrementalRefreshTradeSummaryOrderIdGroup.value ], incrementalRefreshTradeSummaryOrderIdGroup.rest)

ZeroIncrementalRefreshTradeSummaryOrderIdGroups ==
    [ blockLength                                |-> [i \in 1 .. 2 |-> 0],
      padding5                                   |-> [i \in 1 .. 5 |-> 0],
      incrementalRefreshTradeSummaryOrderIdGroup |-> << >> ]

(* Incremental Refresh Trade Summary Order Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryOrderIdGroups ==
    { ZeroIncrementalRefreshTradeSummaryOrderIdGroups }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroups EXCEPT !.padding5 = one] : one \in Sample(5) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroups EXCEPT !.incrementalRefreshTradeSummaryOrderIdGroup = one] : one \in SampleLists(OneIncrementalRefreshTradeSummaryOrderIdGroup) }

(***************************************************************************)
(* Md Incremental Refresh Trade Summary                                    *)
(***************************************************************************)

MdIncrementalRefreshTradeSummary ==
    [ transactTime                                : Sample(8),
      matchEventIndicator                         : Sample(1),
      padding2                                    : Sample(2),
      incrementalRefreshTradeSummaryGroups        : IncrementalRefreshTradeSummaryGroups,
      incrementalRefreshTradeSummaryOrderIdGroups : IncrementalRefreshTradeSummaryOrderIdGroups ]

EncodeMdIncrementalRefreshTradeSummary(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshTradeSummaryGroups(message.incrementalRefreshTradeSummaryGroups)
        \o EncodeIncrementalRefreshTradeSummaryOrderIdGroups(message.incrementalRefreshTradeSummaryOrderIdGroups)

DecodeMdIncrementalRefreshTradeSummary(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryGroups == DecodeIncrementalRefreshTradeSummaryGroups(padding2.rest) IN IF ~incrementalRefreshTradeSummaryGroups.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryOrderIdGroups == DecodeIncrementalRefreshTradeSummaryOrderIdGroups(incrementalRefreshTradeSummaryGroups.rest) IN IF ~incrementalRefreshTradeSummaryOrderIdGroups.ok THEN Fail ELSE
    Ok([ transactTime                                |-> transactTime.value,
         matchEventIndicator                         |-> matchEventIndicator.value,
         padding2                                    |-> padding2.value,
         incrementalRefreshTradeSummaryGroups        |-> incrementalRefreshTradeSummaryGroups.value,
         incrementalRefreshTradeSummaryOrderIdGroups |-> incrementalRefreshTradeSummaryOrderIdGroups.value ], incrementalRefreshTradeSummaryOrderIdGroups.rest)

ZeroMdIncrementalRefreshTradeSummary ==
    [ transactTime                                |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                         |-> [i \in 1 .. 1 |-> 0],
      padding2                                    |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshTradeSummaryGroups        |-> ZeroIncrementalRefreshTradeSummaryGroups,
      incrementalRefreshTradeSummaryOrderIdGroups |-> ZeroIncrementalRefreshTradeSummaryOrderIdGroups ]

(* Md Incremental Refresh Trade Summary at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshTradeSummary ==
    { ZeroMdIncrementalRefreshTradeSummary }
        \cup { [ZeroMdIncrementalRefreshTradeSummary EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshTradeSummary EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshTradeSummary EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshTradeSummary EXCEPT !.incrementalRefreshTradeSummaryGroups = one] : one \in CheckedIncrementalRefreshTradeSummaryGroups }
        \cup { [ZeroMdIncrementalRefreshTradeSummary EXCEPT !.incrementalRefreshTradeSummaryOrderIdGroups = one] : one \in CheckedIncrementalRefreshTradeSummaryOrderIdGroups }

(***************************************************************************)
(* Incremental Refresh Daily Statistics Group: 32 bytes                    *)
(***************************************************************************)

IncrementalRefreshDailyStatisticsGroup ==
    [ mdEntryPxOptionalEx        : Sample(8),
      mdEntrySizeShortOptional   : Sample(4),
      securityId                 : Sample(4),
      rptSeq                     : Sample(4),
      tradingReferenceDate       : Sample(2),
      settlPriceType             : Sample(1),
      mdUpdateAction             : Sample(1),
      mdEntryTypeDailyStatistics : Sample(1),
      padding7                   : Sample(7) ]

EncodeIncrementalRefreshDailyStatisticsGroup(message) ==
    message.mdEntryPxOptionalEx
        \o message.mdEntrySizeShortOptional
        \o message.securityId
        \o message.rptSeq
        \o message.tradingReferenceDate
        \o message.settlPriceType
        \o message.mdUpdateAction
        \o message.mdEntryTypeDailyStatistics
        \o message.padding7

DecodeIncrementalRefreshDailyStatisticsGroup(bytes) ==
    LET mdEntryPxOptionalEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdEntrySizeShortOptional == ReadBytes(mdEntryPxOptionalEx.rest, 4) IN IF ~mdEntrySizeShortOptional.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySizeShortOptional.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(rptSeq.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(tradingReferenceDate.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(settlPriceType.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryTypeDailyStatistics == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryTypeDailyStatistics.ok THEN Fail ELSE
    LET padding7 == ReadBytes(mdEntryTypeDailyStatistics.rest, 7) IN IF ~padding7.ok THEN Fail ELSE
    Ok([ mdEntryPxOptionalEx        |-> mdEntryPxOptionalEx.value,
         mdEntrySizeShortOptional   |-> mdEntrySizeShortOptional.value,
         securityId                 |-> securityId.value,
         rptSeq                     |-> rptSeq.value,
         tradingReferenceDate       |-> tradingReferenceDate.value,
         settlPriceType             |-> settlPriceType.value,
         mdUpdateAction             |-> mdUpdateAction.value,
         mdEntryTypeDailyStatistics |-> mdEntryTypeDailyStatistics.value,
         padding7                   |-> padding7.value ], padding7.rest)

ZeroIncrementalRefreshDailyStatisticsGroup ==
    [ mdEntryPxOptionalEx        |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeShortOptional   |-> [i \in 1 .. 4 |-> 0],
      securityId                 |-> [i \in 1 .. 4 |-> 0],
      rptSeq                     |-> [i \in 1 .. 4 |-> 0],
      tradingReferenceDate       |-> [i \in 1 .. 2 |-> 0],
      settlPriceType             |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction             |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypeDailyStatistics |-> [i \in 1 .. 1 |-> 0],
      padding7                   |-> [i \in 1 .. 7 |-> 0] ]

(* Incremental Refresh Daily Statistics Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshDailyStatisticsGroup ==
    { ZeroIncrementalRefreshDailyStatisticsGroup }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.mdEntrySizeShortOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.settlPriceType = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.mdEntryTypeDailyStatistics = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroup EXCEPT !.padding7 = one] : one \in Sample(7) }

(* A run of Incremental Refresh Daily Statistics Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshDailyStatisticsGroupList(_)
EncodeIncrementalRefreshDailyStatisticsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshDailyStatisticsGroup(Head(messages)) \o EncodeIncrementalRefreshDailyStatisticsGroupList(Tail(messages))

(* As many Incremental Refresh Daily Statistics Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshDailyStatisticsGroupList(_, _)
ReadIncrementalRefreshDailyStatisticsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshDailyStatisticsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshDailyStatisticsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Daily Statistics Group of each kind, for the lists that carry them *)
OneIncrementalRefreshDailyStatisticsGroup == { ZeroIncrementalRefreshDailyStatisticsGroup }

(***************************************************************************)
(* Incremental Refresh Daily Statistics Groups                             *)
(***************************************************************************)

IncrementalRefreshDailyStatisticsGroups ==
    [ blockLength                            : Sample(2),
      incrementalRefreshDailyStatisticsGroup : SampleLists(OneIncrementalRefreshDailyStatisticsGroup) ]

EncodeIncrementalRefreshDailyStatisticsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshDailyStatisticsGroup), 1)
        \o EncodeIncrementalRefreshDailyStatisticsGroupList(message.incrementalRefreshDailyStatisticsGroup)

DecodeIncrementalRefreshDailyStatisticsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshDailyStatisticsGroup == ReadIncrementalRefreshDailyStatisticsGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshDailyStatisticsGroup.ok THEN Fail ELSE
    Ok([ blockLength                            |-> blockLength.value,
         incrementalRefreshDailyStatisticsGroup |-> incrementalRefreshDailyStatisticsGroup.value ], incrementalRefreshDailyStatisticsGroup.rest)

ZeroIncrementalRefreshDailyStatisticsGroups ==
    [ blockLength                            |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshDailyStatisticsGroup |-> << >> ]

(* Incremental Refresh Daily Statistics Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshDailyStatisticsGroups ==
    { ZeroIncrementalRefreshDailyStatisticsGroups }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshDailyStatisticsGroups EXCEPT !.incrementalRefreshDailyStatisticsGroup = one] : one \in SampleLists(OneIncrementalRefreshDailyStatisticsGroup) }

(***************************************************************************)
(* Md Incremental Refresh Daily Statistics                                 *)
(***************************************************************************)

MdIncrementalRefreshDailyStatistics ==
    [ transactTime                            : Sample(8),
      matchEventIndicator                     : Sample(1),
      padding2                                : Sample(2),
      incrementalRefreshDailyStatisticsGroups : IncrementalRefreshDailyStatisticsGroups ]

EncodeMdIncrementalRefreshDailyStatistics(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshDailyStatisticsGroups(message.incrementalRefreshDailyStatisticsGroups)

DecodeMdIncrementalRefreshDailyStatistics(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshDailyStatisticsGroups == DecodeIncrementalRefreshDailyStatisticsGroups(padding2.rest) IN IF ~incrementalRefreshDailyStatisticsGroups.ok THEN Fail ELSE
    Ok([ transactTime                            |-> transactTime.value,
         matchEventIndicator                     |-> matchEventIndicator.value,
         padding2                                |-> padding2.value,
         incrementalRefreshDailyStatisticsGroups |-> incrementalRefreshDailyStatisticsGroups.value ], incrementalRefreshDailyStatisticsGroups.rest)

ZeroMdIncrementalRefreshDailyStatistics ==
    [ transactTime                            |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                     |-> [i \in 1 .. 1 |-> 0],
      padding2                                |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshDailyStatisticsGroups |-> ZeroIncrementalRefreshDailyStatisticsGroups ]

(* Md Incremental Refresh Daily Statistics at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshDailyStatistics ==
    { ZeroMdIncrementalRefreshDailyStatistics }
        \cup { [ZeroMdIncrementalRefreshDailyStatistics EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshDailyStatistics EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshDailyStatistics EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshDailyStatistics EXCEPT !.incrementalRefreshDailyStatisticsGroups = one] : one \in CheckedIncrementalRefreshDailyStatisticsGroups }

(***************************************************************************)
(* Incremental Refresh Limits Banding Group: 32 bytes                      *)
(***************************************************************************)

IncrementalRefreshLimitsBandingGroup ==
    [ highLimitPrice    : Sample(8),
      lowLimitPrice     : Sample(8),
      maxPriceVariation : Sample(8),
      securityId        : Sample(4),
      rptSeq            : Sample(4) ]

EncodeIncrementalRefreshLimitsBandingGroup(message) ==
    message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o message.securityId
        \o message.rptSeq

DecodeIncrementalRefreshLimitsBandingGroup(bytes) ==
    LET highLimitPrice == ReadBytes(bytes, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET securityId == ReadBytes(maxPriceVariation.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ highLimitPrice    |-> highLimitPrice.value,
         lowLimitPrice     |-> lowLimitPrice.value,
         maxPriceVariation |-> maxPriceVariation.value,
         securityId        |-> securityId.value,
         rptSeq            |-> rptSeq.value ], rptSeq.rest)

ZeroIncrementalRefreshLimitsBandingGroup ==
    [ highLimitPrice    |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice     |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation |-> [i \in 1 .. 8 |-> 0],
      securityId        |-> [i \in 1 .. 4 |-> 0],
      rptSeq            |-> [i \in 1 .. 4 |-> 0] ]

(* Incremental Refresh Limits Banding Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshLimitsBandingGroup ==
    { ZeroIncrementalRefreshLimitsBandingGroup }
        \cup { [ZeroIncrementalRefreshLimitsBandingGroup EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshLimitsBandingGroup EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshLimitsBandingGroup EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshLimitsBandingGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshLimitsBandingGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }

(* A run of Incremental Refresh Limits Banding Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshLimitsBandingGroupList(_)
EncodeIncrementalRefreshLimitsBandingGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshLimitsBandingGroup(Head(messages)) \o EncodeIncrementalRefreshLimitsBandingGroupList(Tail(messages))

(* As many Incremental Refresh Limits Banding Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshLimitsBandingGroupList(_, _)
ReadIncrementalRefreshLimitsBandingGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshLimitsBandingGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshLimitsBandingGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Limits Banding Group of each kind, for the lists that carry them *)
OneIncrementalRefreshLimitsBandingGroup == { ZeroIncrementalRefreshLimitsBandingGroup }

(***************************************************************************)
(* Incremental Refresh Limits Banding Groups                               *)
(***************************************************************************)

IncrementalRefreshLimitsBandingGroups ==
    [ blockLength                          : Sample(2),
      incrementalRefreshLimitsBandingGroup : SampleLists(OneIncrementalRefreshLimitsBandingGroup) ]

EncodeIncrementalRefreshLimitsBandingGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshLimitsBandingGroup), 1)
        \o EncodeIncrementalRefreshLimitsBandingGroupList(message.incrementalRefreshLimitsBandingGroup)

DecodeIncrementalRefreshLimitsBandingGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshLimitsBandingGroup == ReadIncrementalRefreshLimitsBandingGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshLimitsBandingGroup.ok THEN Fail ELSE
    Ok([ blockLength                          |-> blockLength.value,
         incrementalRefreshLimitsBandingGroup |-> incrementalRefreshLimitsBandingGroup.value ], incrementalRefreshLimitsBandingGroup.rest)

ZeroIncrementalRefreshLimitsBandingGroups ==
    [ blockLength                          |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshLimitsBandingGroup |-> << >> ]

(* Incremental Refresh Limits Banding Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshLimitsBandingGroups ==
    { ZeroIncrementalRefreshLimitsBandingGroups }
        \cup { [ZeroIncrementalRefreshLimitsBandingGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshLimitsBandingGroups EXCEPT !.incrementalRefreshLimitsBandingGroup = one] : one \in SampleLists(OneIncrementalRefreshLimitsBandingGroup) }

(***************************************************************************)
(* Md Incremental Refresh Limits Banding                                   *)
(***************************************************************************)

MdIncrementalRefreshLimitsBanding ==
    [ transactTime                          : Sample(8),
      matchEventIndicator                   : Sample(1),
      padding2                              : Sample(2),
      incrementalRefreshLimitsBandingGroups : IncrementalRefreshLimitsBandingGroups ]

EncodeMdIncrementalRefreshLimitsBanding(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshLimitsBandingGroups(message.incrementalRefreshLimitsBandingGroups)

DecodeMdIncrementalRefreshLimitsBanding(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshLimitsBandingGroups == DecodeIncrementalRefreshLimitsBandingGroups(padding2.rest) IN IF ~incrementalRefreshLimitsBandingGroups.ok THEN Fail ELSE
    Ok([ transactTime                          |-> transactTime.value,
         matchEventIndicator                   |-> matchEventIndicator.value,
         padding2                              |-> padding2.value,
         incrementalRefreshLimitsBandingGroups |-> incrementalRefreshLimitsBandingGroups.value ], incrementalRefreshLimitsBandingGroups.rest)

ZeroMdIncrementalRefreshLimitsBanding ==
    [ transactTime                          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                   |-> [i \in 1 .. 1 |-> 0],
      padding2                              |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshLimitsBandingGroups |-> ZeroIncrementalRefreshLimitsBandingGroups ]

(* Md Incremental Refresh Limits Banding at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshLimitsBanding ==
    { ZeroMdIncrementalRefreshLimitsBanding }
        \cup { [ZeroMdIncrementalRefreshLimitsBanding EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshLimitsBanding EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshLimitsBanding EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshLimitsBanding EXCEPT !.incrementalRefreshLimitsBandingGroups = one] : one \in CheckedIncrementalRefreshLimitsBandingGroups }

(***************************************************************************)
(* Incremental Refresh Session Statistics Group: 24 bytes                  *)
(***************************************************************************)

IncrementalRefreshSessionStatisticsGroup ==
    [ mdEntryPxEx              : Sample(8),
      securityId               : Sample(4),
      rptSeq                   : Sample(4),
      openCloseSettlFlag       : Sample(1),
      mdUpdateAction           : Sample(1),
      mdEntryTypeStatistics    : Sample(1),
      mdEntrySizeShortOptional : Sample(4),
      padding1                 : Sample(1) ]

EncodeIncrementalRefreshSessionStatisticsGroup(message) ==
    message.mdEntryPxEx
        \o message.securityId
        \o message.rptSeq
        \o message.openCloseSettlFlag
        \o message.mdUpdateAction
        \o message.mdEntryTypeStatistics
        \o message.mdEntrySizeShortOptional
        \o message.padding1

DecodeIncrementalRefreshSessionStatisticsGroup(bytes) ==
    LET mdEntryPxEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxEx.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntryPxEx.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(rptSeq.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryTypeStatistics == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryTypeStatistics.ok THEN Fail ELSE
    LET mdEntrySizeShortOptional == ReadBytes(mdEntryTypeStatistics.rest, 4) IN IF ~mdEntrySizeShortOptional.ok THEN Fail ELSE
    LET padding1 == ReadBytes(mdEntrySizeShortOptional.rest, 1) IN IF ~padding1.ok THEN Fail ELSE
    Ok([ mdEntryPxEx              |-> mdEntryPxEx.value,
         securityId               |-> securityId.value,
         rptSeq                   |-> rptSeq.value,
         openCloseSettlFlag       |-> openCloseSettlFlag.value,
         mdUpdateAction           |-> mdUpdateAction.value,
         mdEntryTypeStatistics    |-> mdEntryTypeStatistics.value,
         mdEntrySizeShortOptional |-> mdEntrySizeShortOptional.value,
         padding1                 |-> padding1.value ], padding1.rest)

ZeroIncrementalRefreshSessionStatisticsGroup ==
    [ mdEntryPxEx              |-> [i \in 1 .. 8 |-> 0],
      securityId               |-> [i \in 1 .. 4 |-> 0],
      rptSeq                   |-> [i \in 1 .. 4 |-> 0],
      openCloseSettlFlag       |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction           |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypeStatistics    |-> [i \in 1 .. 1 |-> 0],
      mdEntrySizeShortOptional |-> [i \in 1 .. 4 |-> 0],
      padding1                 |-> [i \in 1 .. 1 |-> 0] ]

(* Incremental Refresh Session Statistics Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshSessionStatisticsGroup ==
    { ZeroIncrementalRefreshSessionStatisticsGroup }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.mdEntryPxEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.mdEntryTypeStatistics = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.mdEntrySizeShortOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroup EXCEPT !.padding1 = one] : one \in Sample(1) }

(* A run of Incremental Refresh Session Statistics Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshSessionStatisticsGroupList(_)
EncodeIncrementalRefreshSessionStatisticsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshSessionStatisticsGroup(Head(messages)) \o EncodeIncrementalRefreshSessionStatisticsGroupList(Tail(messages))

(* As many Incremental Refresh Session Statistics Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshSessionStatisticsGroupList(_, _)
ReadIncrementalRefreshSessionStatisticsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshSessionStatisticsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshSessionStatisticsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Session Statistics Group of each kind, for the lists that carry them *)
OneIncrementalRefreshSessionStatisticsGroup == { ZeroIncrementalRefreshSessionStatisticsGroup }

(***************************************************************************)
(* Incremental Refresh Session Statistics Groups                           *)
(***************************************************************************)

IncrementalRefreshSessionStatisticsGroups ==
    [ blockLength                              : Sample(2),
      incrementalRefreshSessionStatisticsGroup : SampleLists(OneIncrementalRefreshSessionStatisticsGroup) ]

EncodeIncrementalRefreshSessionStatisticsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshSessionStatisticsGroup), 1)
        \o EncodeIncrementalRefreshSessionStatisticsGroupList(message.incrementalRefreshSessionStatisticsGroup)

DecodeIncrementalRefreshSessionStatisticsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshSessionStatisticsGroup == ReadIncrementalRefreshSessionStatisticsGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshSessionStatisticsGroup.ok THEN Fail ELSE
    Ok([ blockLength                              |-> blockLength.value,
         incrementalRefreshSessionStatisticsGroup |-> incrementalRefreshSessionStatisticsGroup.value ], incrementalRefreshSessionStatisticsGroup.rest)

ZeroIncrementalRefreshSessionStatisticsGroups ==
    [ blockLength                              |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshSessionStatisticsGroup |-> << >> ]

(* Incremental Refresh Session Statistics Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshSessionStatisticsGroups ==
    { ZeroIncrementalRefreshSessionStatisticsGroups }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsGroups EXCEPT !.incrementalRefreshSessionStatisticsGroup = one] : one \in SampleLists(OneIncrementalRefreshSessionStatisticsGroup) }

(***************************************************************************)
(* Md Incremental Refresh Session Statistics                               *)
(***************************************************************************)

MdIncrementalRefreshSessionStatistics ==
    [ transactTime                              : Sample(8),
      matchEventIndicator                       : Sample(1),
      padding2                                  : Sample(2),
      incrementalRefreshSessionStatisticsGroups : IncrementalRefreshSessionStatisticsGroups ]

EncodeMdIncrementalRefreshSessionStatistics(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshSessionStatisticsGroups(message.incrementalRefreshSessionStatisticsGroups)

DecodeMdIncrementalRefreshSessionStatistics(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshSessionStatisticsGroups == DecodeIncrementalRefreshSessionStatisticsGroups(padding2.rest) IN IF ~incrementalRefreshSessionStatisticsGroups.ok THEN Fail ELSE
    Ok([ transactTime                              |-> transactTime.value,
         matchEventIndicator                       |-> matchEventIndicator.value,
         padding2                                  |-> padding2.value,
         incrementalRefreshSessionStatisticsGroups |-> incrementalRefreshSessionStatisticsGroups.value ], incrementalRefreshSessionStatisticsGroups.rest)

ZeroMdIncrementalRefreshSessionStatistics ==
    [ transactTime                              |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                       |-> [i \in 1 .. 1 |-> 0],
      padding2                                  |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshSessionStatisticsGroups |-> ZeroIncrementalRefreshSessionStatisticsGroups ]

(* Md Incremental Refresh Session Statistics at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshSessionStatistics ==
    { ZeroMdIncrementalRefreshSessionStatistics }
        \cup { [ZeroMdIncrementalRefreshSessionStatistics EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshSessionStatistics EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshSessionStatistics EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshSessionStatistics EXCEPT !.incrementalRefreshSessionStatisticsGroups = one] : one \in CheckedIncrementalRefreshSessionStatisticsGroups }

(***************************************************************************)
(* Snapshot Full Refresh Group: 22 bytes                                   *)
(***************************************************************************)

SnapshotFullRefreshGroup ==
    [ mdEntryPxOptionalEx      : Sample(8),
      mdEntrySizeShortOptional : Sample(4),
      numberOfOrdersOptional   : Sample(4),
      mdPriceLevelOptional     : Sample(1),
      tradingReferenceDate     : Sample(2),
      openCloseSettlFlag       : Sample(1),
      settlPriceType           : Sample(1),
      mdEntryType              : Sample(1) ]

EncodeSnapshotFullRefreshGroup(message) ==
    message.mdEntryPxOptionalEx
        \o message.mdEntrySizeShortOptional
        \o message.numberOfOrdersOptional
        \o message.mdPriceLevelOptional
        \o message.tradingReferenceDate
        \o message.openCloseSettlFlag
        \o message.settlPriceType
        \o message.mdEntryType

DecodeSnapshotFullRefreshGroup(bytes) ==
    LET mdEntryPxOptionalEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdEntrySizeShortOptional == ReadBytes(mdEntryPxOptionalEx.rest, 4) IN IF ~mdEntrySizeShortOptional.ok THEN Fail ELSE
    LET numberOfOrdersOptional == ReadBytes(mdEntrySizeShortOptional.rest, 4) IN IF ~numberOfOrdersOptional.ok THEN Fail ELSE
    LET mdPriceLevelOptional == ReadBytes(numberOfOrdersOptional.rest, 1) IN IF ~mdPriceLevelOptional.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(mdPriceLevelOptional.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(tradingReferenceDate.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(settlPriceType.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    Ok([ mdEntryPxOptionalEx      |-> mdEntryPxOptionalEx.value,
         mdEntrySizeShortOptional |-> mdEntrySizeShortOptional.value,
         numberOfOrdersOptional   |-> numberOfOrdersOptional.value,
         mdPriceLevelOptional     |-> mdPriceLevelOptional.value,
         tradingReferenceDate     |-> tradingReferenceDate.value,
         openCloseSettlFlag       |-> openCloseSettlFlag.value,
         settlPriceType           |-> settlPriceType.value,
         mdEntryType              |-> mdEntryType.value ], mdEntryType.rest)

ZeroSnapshotFullRefreshGroup ==
    [ mdEntryPxOptionalEx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeShortOptional |-> [i \in 1 .. 4 |-> 0],
      numberOfOrdersOptional   |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevelOptional     |-> [i \in 1 .. 1 |-> 0],
      tradingReferenceDate     |-> [i \in 1 .. 2 |-> 0],
      openCloseSettlFlag       |-> [i \in 1 .. 1 |-> 0],
      settlPriceType           |-> [i \in 1 .. 1 |-> 0],
      mdEntryType              |-> [i \in 1 .. 1 |-> 0] ]

(* Snapshot Full Refresh Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshGroup ==
    { ZeroSnapshotFullRefreshGroup }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.mdEntrySizeShortOptional = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.numberOfOrdersOptional = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.mdPriceLevelOptional = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.settlPriceType = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }

(* A run of Snapshot Full Refresh Group, written one after another *)
RECURSIVE EncodeSnapshotFullRefreshGroupList(_)
EncodeSnapshotFullRefreshGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotFullRefreshGroup(Head(messages)) \o EncodeSnapshotFullRefreshGroupList(Tail(messages))

(* As many Snapshot Full Refresh Group as the field that counts them says *)
RECURSIVE ReadSnapshotFullRefreshGroupList(_, _)
ReadSnapshotFullRefreshGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotFullRefreshGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotFullRefreshGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Full Refresh Group of each kind, for the lists that carry them *)
OneSnapshotFullRefreshGroup == { ZeroSnapshotFullRefreshGroup }

(***************************************************************************)
(* Snapshot Full Refresh Groups                                            *)
(***************************************************************************)

SnapshotFullRefreshGroups ==
    [ blockLength              : Sample(2),
      snapshotFullRefreshGroup : SampleLists(OneSnapshotFullRefreshGroup) ]

EncodeSnapshotFullRefreshGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.snapshotFullRefreshGroup), 1)
        \o EncodeSnapshotFullRefreshGroupList(message.snapshotFullRefreshGroup)

DecodeSnapshotFullRefreshGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET snapshotFullRefreshGroup == ReadSnapshotFullRefreshGroupList(numInGroup.rest, numInGroup.value) IN IF ~snapshotFullRefreshGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         snapshotFullRefreshGroup |-> snapshotFullRefreshGroup.value ], snapshotFullRefreshGroup.rest)

ZeroSnapshotFullRefreshGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      snapshotFullRefreshGroup |-> << >> ]

(* Snapshot Full Refresh Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshGroups ==
    { ZeroSnapshotFullRefreshGroups }
        \cup { [ZeroSnapshotFullRefreshGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshGroups EXCEPT !.snapshotFullRefreshGroup = one] : one \in SampleLists(OneSnapshotFullRefreshGroup) }

(***************************************************************************)
(* Snapshot Full Refresh                                                   *)
(***************************************************************************)

SnapshotFullRefresh ==
    [ lastMsgSeqNumProcessed    : Sample(4),
      totNumReports             : Sample(4),
      securityId                : Sample(4),
      rptSeq                    : Sample(4),
      transactTime              : Sample(8),
      lastUpdateTime            : Sample(8),
      tradeDate                 : Sample(2),
      mdSecurityTradingStatus   : Sample(1),
      highLimitPrice            : Sample(8),
      lowLimitPrice             : Sample(8),
      maxPriceVariation         : Sample(8),
      snapshotFullRefreshGroups : SnapshotFullRefreshGroups ]

EncodeSnapshotFullRefresh(message) ==
    message.lastMsgSeqNumProcessed
        \o message.totNumReports
        \o message.securityId
        \o message.rptSeq
        \o message.transactTime
        \o message.lastUpdateTime
        \o message.tradeDate
        \o message.mdSecurityTradingStatus
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o EncodeSnapshotFullRefreshGroups(message.snapshotFullRefreshGroups)

DecodeSnapshotFullRefresh(bytes) ==
    LET lastMsgSeqNumProcessed == ReadBytes(bytes, 4) IN IF ~lastMsgSeqNumProcessed.ok THEN Fail ELSE
    LET totNumReports == ReadBytes(lastMsgSeqNumProcessed.rest, 4) IN IF ~totNumReports.ok THEN Fail ELSE
    LET securityId == ReadBytes(totNumReports.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rptSeq.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(transactTime.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(lastUpdateTime.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(tradeDate.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(mdSecurityTradingStatus.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET snapshotFullRefreshGroups == DecodeSnapshotFullRefreshGroups(maxPriceVariation.rest) IN IF ~snapshotFullRefreshGroups.ok THEN Fail ELSE
    Ok([ lastMsgSeqNumProcessed    |-> lastMsgSeqNumProcessed.value,
         totNumReports             |-> totNumReports.value,
         securityId                |-> securityId.value,
         rptSeq                    |-> rptSeq.value,
         transactTime              |-> transactTime.value,
         lastUpdateTime            |-> lastUpdateTime.value,
         tradeDate                 |-> tradeDate.value,
         mdSecurityTradingStatus   |-> mdSecurityTradingStatus.value,
         highLimitPrice            |-> highLimitPrice.value,
         lowLimitPrice             |-> lowLimitPrice.value,
         maxPriceVariation         |-> maxPriceVariation.value,
         snapshotFullRefreshGroups |-> snapshotFullRefreshGroups.value ], snapshotFullRefreshGroups.rest)

ZeroSnapshotFullRefresh ==
    [ lastMsgSeqNumProcessed    |-> [i \in 1 .. 4 |-> 0],
      totNumReports             |-> [i \in 1 .. 4 |-> 0],
      securityId                |-> [i \in 1 .. 4 |-> 0],
      rptSeq                    |-> [i \in 1 .. 4 |-> 0],
      transactTime              |-> [i \in 1 .. 8 |-> 0],
      lastUpdateTime            |-> [i \in 1 .. 8 |-> 0],
      tradeDate                 |-> [i \in 1 .. 2 |-> 0],
      mdSecurityTradingStatus   |-> [i \in 1 .. 1 |-> 0],
      highLimitPrice            |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice             |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation         |-> [i \in 1 .. 8 |-> 0],
      snapshotFullRefreshGroups |-> ZeroSnapshotFullRefreshGroups ]

(* Snapshot Full Refresh at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefresh ==
    { ZeroSnapshotFullRefresh }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.lastMsgSeqNumProcessed = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.totNumReports = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefresh EXCEPT !.snapshotFullRefreshGroups = one] : one \in CheckedSnapshotFullRefreshGroups }

(***************************************************************************)
(* Snapshot Full Refresh Order Book Group: 29 bytes                        *)
(***************************************************************************)

SnapshotFullRefreshOrderBookGroup ==
    [ orderId                 : Sample(8),
      mdOrderPriorityOptional : Sample(8),
      mdEntryPxEx             : Sample(8),
      mdDisplayQty            : Sample(4),
      mdEntryTypeBook         : Sample(1) ]

EncodeSnapshotFullRefreshOrderBookGroup(message) ==
    message.orderId
        \o message.mdOrderPriorityOptional
        \o message.mdEntryPxEx
        \o message.mdDisplayQty
        \o message.mdEntryTypeBook

DecodeSnapshotFullRefreshOrderBookGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET mdOrderPriorityOptional == ReadBytes(orderId.rest, 8) IN IF ~mdOrderPriorityOptional.ok THEN Fail ELSE
    LET mdEntryPxEx == ReadBytes(mdOrderPriorityOptional.rest, 8) IN IF ~mdEntryPxEx.ok THEN Fail ELSE
    LET mdDisplayQty == ReadBytes(mdEntryPxEx.rest, 4) IN IF ~mdDisplayQty.ok THEN Fail ELSE
    LET mdEntryTypeBook == ReadBytes(mdDisplayQty.rest, 1) IN IF ~mdEntryTypeBook.ok THEN Fail ELSE
    Ok([ orderId                 |-> orderId.value,
         mdOrderPriorityOptional |-> mdOrderPriorityOptional.value,
         mdEntryPxEx             |-> mdEntryPxEx.value,
         mdDisplayQty            |-> mdDisplayQty.value,
         mdEntryTypeBook         |-> mdEntryTypeBook.value ], mdEntryTypeBook.rest)

ZeroSnapshotFullRefreshOrderBookGroup ==
    [ orderId                 |-> [i \in 1 .. 8 |-> 0],
      mdOrderPriorityOptional |-> [i \in 1 .. 8 |-> 0],
      mdEntryPxEx             |-> [i \in 1 .. 8 |-> 0],
      mdDisplayQty            |-> [i \in 1 .. 4 |-> 0],
      mdEntryTypeBook         |-> [i \in 1 .. 1 |-> 0] ]

(* Snapshot Full Refresh Order Book Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshOrderBookGroup ==
    { ZeroSnapshotFullRefreshOrderBookGroup }
        \cup { [ZeroSnapshotFullRefreshOrderBookGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshOrderBookGroup EXCEPT !.mdOrderPriorityOptional = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshOrderBookGroup EXCEPT !.mdEntryPxEx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshOrderBookGroup EXCEPT !.mdDisplayQty = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshOrderBookGroup EXCEPT !.mdEntryTypeBook = one] : one \in Sample(1) }

(* A run of Snapshot Full Refresh Order Book Group, written one after another *)
RECURSIVE EncodeSnapshotFullRefreshOrderBookGroupList(_)
EncodeSnapshotFullRefreshOrderBookGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotFullRefreshOrderBookGroup(Head(messages)) \o EncodeSnapshotFullRefreshOrderBookGroupList(Tail(messages))

(* As many Snapshot Full Refresh Order Book Group as the field that counts them says *)
RECURSIVE ReadSnapshotFullRefreshOrderBookGroupList(_, _)
ReadSnapshotFullRefreshOrderBookGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotFullRefreshOrderBookGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotFullRefreshOrderBookGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Full Refresh Order Book Group of each kind, for the lists that carry them *)
OneSnapshotFullRefreshOrderBookGroup == { ZeroSnapshotFullRefreshOrderBookGroup }

(***************************************************************************)
(* Snapshot Full Refresh Order Book Groups                                 *)
(***************************************************************************)

SnapshotFullRefreshOrderBookGroups ==
    [ blockLength                       : Sample(2),
      snapshotFullRefreshOrderBookGroup : SampleLists(OneSnapshotFullRefreshOrderBookGroup) ]

EncodeSnapshotFullRefreshOrderBookGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.snapshotFullRefreshOrderBookGroup), 1)
        \o EncodeSnapshotFullRefreshOrderBookGroupList(message.snapshotFullRefreshOrderBookGroup)

DecodeSnapshotFullRefreshOrderBookGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET snapshotFullRefreshOrderBookGroup == ReadSnapshotFullRefreshOrderBookGroupList(numInGroup.rest, numInGroup.value) IN IF ~snapshotFullRefreshOrderBookGroup.ok THEN Fail ELSE
    Ok([ blockLength                       |-> blockLength.value,
         snapshotFullRefreshOrderBookGroup |-> snapshotFullRefreshOrderBookGroup.value ], snapshotFullRefreshOrderBookGroup.rest)

ZeroSnapshotFullRefreshOrderBookGroups ==
    [ blockLength                       |-> [i \in 1 .. 2 |-> 0],
      snapshotFullRefreshOrderBookGroup |-> << >> ]

(* Snapshot Full Refresh Order Book Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshOrderBookGroups ==
    { ZeroSnapshotFullRefreshOrderBookGroups }
        \cup { [ZeroSnapshotFullRefreshOrderBookGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshOrderBookGroups EXCEPT !.snapshotFullRefreshOrderBookGroup = one] : one \in SampleLists(OneSnapshotFullRefreshOrderBookGroup) }

(***************************************************************************)
(* Snapshot Full Refresh Order Book                                        *)
(***************************************************************************)

SnapshotFullRefreshOrderBook ==
    [ lastMsgSeqNumProcessed             : Sample(4),
      totNumReports                      : Sample(4),
      securityId                         : Sample(4),
      noChunks                           : Sample(4),
      currentChunk                       : Sample(4),
      transactTime                       : Sample(8),
      snapshotFullRefreshOrderBookGroups : SnapshotFullRefreshOrderBookGroups ]

EncodeSnapshotFullRefreshOrderBook(message) ==
    message.lastMsgSeqNumProcessed
        \o message.totNumReports
        \o message.securityId
        \o message.noChunks
        \o message.currentChunk
        \o message.transactTime
        \o EncodeSnapshotFullRefreshOrderBookGroups(message.snapshotFullRefreshOrderBookGroups)

DecodeSnapshotFullRefreshOrderBook(bytes) ==
    LET lastMsgSeqNumProcessed == ReadBytes(bytes, 4) IN IF ~lastMsgSeqNumProcessed.ok THEN Fail ELSE
    LET totNumReports == ReadBytes(lastMsgSeqNumProcessed.rest, 4) IN IF ~totNumReports.ok THEN Fail ELSE
    LET securityId == ReadBytes(totNumReports.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET noChunks == ReadBytes(securityId.rest, 4) IN IF ~noChunks.ok THEN Fail ELSE
    LET currentChunk == ReadBytes(noChunks.rest, 4) IN IF ~currentChunk.ok THEN Fail ELSE
    LET transactTime == ReadBytes(currentChunk.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET snapshotFullRefreshOrderBookGroups == DecodeSnapshotFullRefreshOrderBookGroups(transactTime.rest) IN IF ~snapshotFullRefreshOrderBookGroups.ok THEN Fail ELSE
    Ok([ lastMsgSeqNumProcessed             |-> lastMsgSeqNumProcessed.value,
         totNumReports                      |-> totNumReports.value,
         securityId                         |-> securityId.value,
         noChunks                           |-> noChunks.value,
         currentChunk                       |-> currentChunk.value,
         transactTime                       |-> transactTime.value,
         snapshotFullRefreshOrderBookGroups |-> snapshotFullRefreshOrderBookGroups.value ], snapshotFullRefreshOrderBookGroups.rest)

ZeroSnapshotFullRefreshOrderBook ==
    [ lastMsgSeqNumProcessed             |-> [i \in 1 .. 4 |-> 0],
      totNumReports                      |-> [i \in 1 .. 4 |-> 0],
      securityId                         |-> [i \in 1 .. 4 |-> 0],
      noChunks                           |-> [i \in 1 .. 4 |-> 0],
      currentChunk                       |-> [i \in 1 .. 4 |-> 0],
      transactTime                       |-> [i \in 1 .. 8 |-> 0],
      snapshotFullRefreshOrderBookGroups |-> ZeroSnapshotFullRefreshOrderBookGroups ]

(* Snapshot Full Refresh Order Book at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshOrderBook ==
    { ZeroSnapshotFullRefreshOrderBook }
        \cup { [ZeroSnapshotFullRefreshOrderBook EXCEPT !.lastMsgSeqNumProcessed = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshOrderBook EXCEPT !.totNumReports = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshOrderBook EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshOrderBook EXCEPT !.noChunks = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshOrderBook EXCEPT !.currentChunk = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshOrderBook EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshOrderBook EXCEPT !.snapshotFullRefreshOrderBookGroups = one] : one \in CheckedSnapshotFullRefreshOrderBookGroups }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear ==
    { ZeroMaturityMonthYear }
        \cup { [ZeroMaturityMonthYear EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup ==
    [ eventType : Sample(1),
      eventTime : Sample(8) ]

EncodeEventsGroup(message) ==
    message.eventType
        \o message.eventTime

DecodeEventsGroup(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventType.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventType |-> eventType.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroEventsGroup ==
    [ eventType |-> [i \in 1 .. 1 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup ==
    { ZeroEventsGroup }
        \cup { [ZeroEventsGroup EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroupList(_)
EncodeEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup(Head(messages)) \o EncodeEventsGroupList(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroupList(_, _)
ReadEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup == { ZeroEventsGroup }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup) ]

EncodeEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroupList(message.eventsGroup)

DecodeEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups ==
    { ZeroEventsGroups }
        \cup { [ZeroEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup) }

(***************************************************************************)
(* Feed Types Group: 4 bytes                                               *)
(***************************************************************************)

FeedTypesGroup ==
    [ mdFeedType  : Sample(3),
      marketDepth : Sample(1) ]

EncodeFeedTypesGroup(message) ==
    message.mdFeedType
        \o message.marketDepth

DecodeFeedTypesGroup(bytes) ==
    LET mdFeedType == ReadBytes(bytes, 3) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType.rest, 1) IN IF ~marketDepth.ok THEN Fail ELSE
    Ok([ mdFeedType  |-> mdFeedType.value,
         marketDepth |-> marketDepth.value ], marketDepth.rest)

ZeroFeedTypesGroup ==
    [ mdFeedType  |-> [i \in 1 .. 3 |-> 0],
      marketDepth |-> [i \in 1 .. 1 |-> 0] ]

(* Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroup ==
    { ZeroFeedTypesGroup }
        \cup { [ZeroFeedTypesGroup EXCEPT !.mdFeedType = one] : one \in Sample(3) }
        \cup { [ZeroFeedTypesGroup EXCEPT !.marketDepth = one] : one \in Sample(1) }

(* A run of Feed Types Group, written one after another *)
RECURSIVE EncodeFeedTypesGroupList(_)
EncodeFeedTypesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFeedTypesGroup(Head(messages)) \o EncodeFeedTypesGroupList(Tail(messages))

(* As many Feed Types Group as the field that counts them says *)
RECURSIVE ReadFeedTypesGroupList(_, _)
ReadFeedTypesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFeedTypesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFeedTypesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Feed Types Group of each kind, for the lists that carry them *)
OneFeedTypesGroup == { ZeroFeedTypesGroup }

(***************************************************************************)
(* Feed Types Groups                                                       *)
(***************************************************************************)

FeedTypesGroups ==
    [ blockLength    : Sample(2),
      feedTypesGroup : SampleLists(OneFeedTypesGroup) ]

EncodeFeedTypesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.feedTypesGroup), 1)
        \o EncodeFeedTypesGroupList(message.feedTypesGroup)

DecodeFeedTypesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET feedTypesGroup == ReadFeedTypesGroupList(numInGroup.rest, numInGroup.value) IN IF ~feedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         feedTypesGroup |-> feedTypesGroup.value ], feedTypesGroup.rest)

ZeroFeedTypesGroups ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      feedTypesGroup |-> << >> ]

(* Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroups ==
    { ZeroFeedTypesGroups }
        \cup { [ZeroFeedTypesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFeedTypesGroups EXCEPT !.feedTypesGroup = one] : one \in SampleLists(OneFeedTypesGroup) }

(***************************************************************************)
(* Inst Attrib Group: 4 bytes                                              *)
(***************************************************************************)

InstAttribGroup ==
    [ instAttribValue : Sample(4) ]

EncodeInstAttribGroup(message) ==
    message.instAttribValue

DecodeInstAttribGroup(bytes) ==
    LET instAttribValue == ReadBytes(bytes, 4) IN IF ~instAttribValue.ok THEN Fail ELSE
    Ok([ instAttribValue |-> instAttribValue.value ], instAttribValue.rest)

ZeroInstAttribGroup ==
    [ instAttribValue |-> [i \in 1 .. 4 |-> 0] ]

(* Inst Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroup ==
    { ZeroInstAttribGroup }
        \cup { [ZeroInstAttribGroup EXCEPT !.instAttribValue = one] : one \in Sample(4) }

(* A run of Inst Attrib Group, written one after another *)
RECURSIVE EncodeInstAttribGroupList(_)
EncodeInstAttribGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstAttribGroup(Head(messages)) \o EncodeInstAttribGroupList(Tail(messages))

(* As many Inst Attrib Group as the field that counts them says *)
RECURSIVE ReadInstAttribGroupList(_, _)
ReadInstAttribGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstAttribGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstAttribGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Inst Attrib Group of each kind, for the lists that carry them *)
OneInstAttribGroup == { ZeroInstAttribGroup }

(***************************************************************************)
(* Inst Attrib Groups                                                      *)
(***************************************************************************)

InstAttribGroups ==
    [ blockLength     : Sample(2),
      instAttribGroup : SampleLists(OneInstAttribGroup) ]

EncodeInstAttribGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instAttribGroup), 1)
        \o EncodeInstAttribGroupList(message.instAttribGroup)

DecodeInstAttribGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instAttribGroup == ReadInstAttribGroupList(numInGroup.rest, numInGroup.value) IN IF ~instAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         instAttribGroup |-> instAttribGroup.value ], instAttribGroup.rest)

ZeroInstAttribGroups ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      instAttribGroup |-> << >> ]

(* Inst Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroups ==
    { ZeroInstAttribGroups }
        \cup { [ZeroInstAttribGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstAttribGroups EXCEPT !.instAttribGroup = one] : one \in SampleLists(OneInstAttribGroup) }

(***************************************************************************)
(* Lot Type Rules Group: 5 bytes                                           *)
(***************************************************************************)

LotTypeRulesGroup ==
    [ lotType    : Sample(1),
      minLotSize : Sample(4) ]

EncodeLotTypeRulesGroup(message) ==
    message.lotType
        \o message.minLotSize

DecodeLotTypeRulesGroup(bytes) ==
    LET lotType == ReadBytes(bytes, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET minLotSize == ReadBytes(lotType.rest, 4) IN IF ~minLotSize.ok THEN Fail ELSE
    Ok([ lotType    |-> lotType.value,
         minLotSize |-> minLotSize.value ], minLotSize.rest)

ZeroLotTypeRulesGroup ==
    [ lotType    |-> [i \in 1 .. 1 |-> 0],
      minLotSize |-> [i \in 1 .. 4 |-> 0] ]

(* Lot Type Rules Group at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroup ==
    { ZeroLotTypeRulesGroup }
        \cup { [ZeroLotTypeRulesGroup EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroLotTypeRulesGroup EXCEPT !.minLotSize = one] : one \in Sample(4) }

(* A run of Lot Type Rules Group, written one after another *)
RECURSIVE EncodeLotTypeRulesGroupList(_)
EncodeLotTypeRulesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLotTypeRulesGroup(Head(messages)) \o EncodeLotTypeRulesGroupList(Tail(messages))

(* As many Lot Type Rules Group as the field that counts them says *)
RECURSIVE ReadLotTypeRulesGroupList(_, _)
ReadLotTypeRulesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLotTypeRulesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLotTypeRulesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Lot Type Rules Group of each kind, for the lists that carry them *)
OneLotTypeRulesGroup == { ZeroLotTypeRulesGroup }

(***************************************************************************)
(* Lot Type Rules Groups                                                   *)
(***************************************************************************)

LotTypeRulesGroups ==
    [ blockLength       : Sample(2),
      lotTypeRulesGroup : SampleLists(OneLotTypeRulesGroup) ]

EncodeLotTypeRulesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.lotTypeRulesGroup), 1)
        \o EncodeLotTypeRulesGroupList(message.lotTypeRulesGroup)

DecodeLotTypeRulesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET lotTypeRulesGroup == ReadLotTypeRulesGroupList(numInGroup.rest, numInGroup.value) IN IF ~lotTypeRulesGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         lotTypeRulesGroup |-> lotTypeRulesGroup.value ], lotTypeRulesGroup.rest)

ZeroLotTypeRulesGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      lotTypeRulesGroup |-> << >> ]

(* Lot Type Rules Groups at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroups ==
    { ZeroLotTypeRulesGroups }
        \cup { [ZeroLotTypeRulesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLotTypeRulesGroups EXCEPT !.lotTypeRulesGroup = one] : one \in SampleLists(OneLotTypeRulesGroup) }

(***************************************************************************)
(* Md Instrument Definition Future                                         *)
(***************************************************************************)

MdInstrumentDefinitionFuture ==
    [ matchEventIndicator     : Sample(1),
      totNumReportsOptional   : Sample(4),
      securityUpdateAction    : Sample(1),
      lastUpdateTime          : Sample(8),
      mdSecurityTradingStatus : Sample(1),
      applId                  : Sample(2),
      marketSegmentId         : Sample(1),
      underlyingProduct       : Sample(1),
      securityExchange        : Sample(4),
      securityGroup           : Sample(6),
      asset                   : Sample(6),
      symbol                  : Sample(20),
      securityId              : Sample(4),
      securityType            : Sample(6),
      cfiCode                 : Sample(6),
      maturityMonthYear       : MaturityMonthYear,
      currency                : Sample(3),
      settlCurrency           : Sample(3),
      matchAlgorithm          : Sample(1),
      minTradeVol             : Sample(4),
      maxTradeVol             : Sample(4),
      minPriceIncrementEx     : Sample(8),
      displayFactor           : Sample(8),
      mainFraction            : Sample(1),
      subFraction             : Sample(1),
      priceDisplayFormat      : Sample(1),
      unitOfMeasure           : Sample(30),
      unitOfMeasureQty        : Sample(8),
      tradingReferencePrice   : Sample(8),
      settlPriceType          : Sample(1),
      openInterestQty         : Sample(4),
      clearedVolume           : Sample(4),
      highLimitPrice          : Sample(8),
      lowLimitPrice           : Sample(8),
      maxPriceVariation       : Sample(8),
      decayQuantity           : Sample(4),
      decayStartDate          : Sample(2),
      originalContractSize    : Sample(4),
      contractMultiplier      : Sample(4),
      contractMultiplierUnit  : Sample(1),
      flowScheduleType        : Sample(1),
      minPriceIncrementAmount : Sample(8),
      userDefinedInstrument   : Sample(1),
      tradingReferenceDate    : Sample(2),
      instrumentGuid          : Sample(8),
      eventsGroups            : EventsGroups,
      feedTypesGroups         : FeedTypesGroups,
      instAttribGroups        : InstAttribGroups,
      lotTypeRulesGroups      : LotTypeRulesGroups ]

EncodeMdInstrumentDefinitionFuture(message) ==
    message.matchEventIndicator
        \o message.totNumReportsOptional
        \o message.securityUpdateAction
        \o message.lastUpdateTime
        \o message.mdSecurityTradingStatus
        \o message.applId
        \o message.marketSegmentId
        \o message.underlyingProduct
        \o message.securityExchange
        \o message.securityGroup
        \o message.asset
        \o message.symbol
        \o message.securityId
        \o message.securityType
        \o message.cfiCode
        \o EncodeMaturityMonthYear(message.maturityMonthYear)
        \o message.currency
        \o message.settlCurrency
        \o message.matchAlgorithm
        \o message.minTradeVol
        \o message.maxTradeVol
        \o message.minPriceIncrementEx
        \o message.displayFactor
        \o message.mainFraction
        \o message.subFraction
        \o message.priceDisplayFormat
        \o message.unitOfMeasure
        \o message.unitOfMeasureQty
        \o message.tradingReferencePrice
        \o message.settlPriceType
        \o message.openInterestQty
        \o message.clearedVolume
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o message.decayQuantity
        \o message.decayStartDate
        \o message.originalContractSize
        \o message.contractMultiplier
        \o message.contractMultiplierUnit
        \o message.flowScheduleType
        \o message.minPriceIncrementAmount
        \o message.userDefinedInstrument
        \o message.tradingReferenceDate
        \o message.instrumentGuid
        \o EncodeEventsGroups(message.eventsGroups)
        \o EncodeFeedTypesGroups(message.feedTypesGroups)
        \o EncodeInstAttribGroups(message.instAttribGroups)
        \o EncodeLotTypeRulesGroups(message.lotTypeRulesGroups)

DecodeMdInstrumentDefinitionFuture(bytes) ==
    LET matchEventIndicator == ReadBytes(bytes, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET totNumReportsOptional == ReadBytes(matchEventIndicator.rest, 4) IN IF ~totNumReportsOptional.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(totNumReportsOptional.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityUpdateAction.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(lastUpdateTime.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET applId == ReadBytes(mdSecurityTradingStatus.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(applId.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET underlyingProduct == ReadBytes(marketSegmentId.rest, 1) IN IF ~underlyingProduct.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(underlyingProduct.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityExchange.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET asset == ReadBytes(securityGroup.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET symbol == ReadBytes(asset.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityId.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(securityType.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear(cfiCode.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET currency == ReadBytes(maturityMonthYear.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(currency.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(settlCurrency.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(minTradeVol.rest, 4) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET minPriceIncrementEx == ReadBytes(maxTradeVol.rest, 8) IN IF ~minPriceIncrementEx.ok THEN Fail ELSE
    LET displayFactor == ReadBytes(minPriceIncrementEx.rest, 8) IN IF ~displayFactor.ok THEN Fail ELSE
    LET mainFraction == ReadBytes(displayFactor.rest, 1) IN IF ~mainFraction.ok THEN Fail ELSE
    LET subFraction == ReadBytes(mainFraction.rest, 1) IN IF ~subFraction.ok THEN Fail ELSE
    LET priceDisplayFormat == ReadBytes(subFraction.rest, 1) IN IF ~priceDisplayFormat.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(priceDisplayFormat.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQty == ReadBytes(unitOfMeasure.rest, 8) IN IF ~unitOfMeasureQty.ok THEN Fail ELSE
    LET tradingReferencePrice == ReadBytes(unitOfMeasureQty.rest, 8) IN IF ~tradingReferencePrice.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(tradingReferencePrice.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    LET openInterestQty == ReadBytes(settlPriceType.rest, 4) IN IF ~openInterestQty.ok THEN Fail ELSE
    LET clearedVolume == ReadBytes(openInterestQty.rest, 4) IN IF ~clearedVolume.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(clearedVolume.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET decayQuantity == ReadBytes(maxPriceVariation.rest, 4) IN IF ~decayQuantity.ok THEN Fail ELSE
    LET decayStartDate == ReadBytes(decayQuantity.rest, 2) IN IF ~decayStartDate.ok THEN Fail ELSE
    LET originalContractSize == ReadBytes(decayStartDate.rest, 4) IN IF ~originalContractSize.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(originalContractSize.rest, 4) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET contractMultiplierUnit == ReadBytes(contractMultiplier.rest, 1) IN IF ~contractMultiplierUnit.ok THEN Fail ELSE
    LET flowScheduleType == ReadBytes(contractMultiplierUnit.rest, 1) IN IF ~flowScheduleType.ok THEN Fail ELSE
    LET minPriceIncrementAmount == ReadBytes(flowScheduleType.rest, 8) IN IF ~minPriceIncrementAmount.ok THEN Fail ELSE
    LET userDefinedInstrument == ReadBytes(minPriceIncrementAmount.rest, 1) IN IF ~userDefinedInstrument.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(userDefinedInstrument.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET instrumentGuid == ReadBytes(tradingReferenceDate.rest, 8) IN IF ~instrumentGuid.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups(instrumentGuid.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET feedTypesGroups == DecodeFeedTypesGroups(eventsGroups.rest) IN IF ~feedTypesGroups.ok THEN Fail ELSE
    LET instAttribGroups == DecodeInstAttribGroups(feedTypesGroups.rest) IN IF ~instAttribGroups.ok THEN Fail ELSE
    LET lotTypeRulesGroups == DecodeLotTypeRulesGroups(instAttribGroups.rest) IN IF ~lotTypeRulesGroups.ok THEN Fail ELSE
    Ok([ matchEventIndicator     |-> matchEventIndicator.value,
         totNumReportsOptional   |-> totNumReportsOptional.value,
         securityUpdateAction    |-> securityUpdateAction.value,
         lastUpdateTime          |-> lastUpdateTime.value,
         mdSecurityTradingStatus |-> mdSecurityTradingStatus.value,
         applId                  |-> applId.value,
         marketSegmentId         |-> marketSegmentId.value,
         underlyingProduct       |-> underlyingProduct.value,
         securityExchange        |-> securityExchange.value,
         securityGroup           |-> securityGroup.value,
         asset                   |-> asset.value,
         symbol                  |-> symbol.value,
         securityId              |-> securityId.value,
         securityType            |-> securityType.value,
         cfiCode                 |-> cfiCode.value,
         maturityMonthYear       |-> maturityMonthYear.value,
         currency                |-> currency.value,
         settlCurrency           |-> settlCurrency.value,
         matchAlgorithm          |-> matchAlgorithm.value,
         minTradeVol             |-> minTradeVol.value,
         maxTradeVol             |-> maxTradeVol.value,
         minPriceIncrementEx     |-> minPriceIncrementEx.value,
         displayFactor           |-> displayFactor.value,
         mainFraction            |-> mainFraction.value,
         subFraction             |-> subFraction.value,
         priceDisplayFormat      |-> priceDisplayFormat.value,
         unitOfMeasure           |-> unitOfMeasure.value,
         unitOfMeasureQty        |-> unitOfMeasureQty.value,
         tradingReferencePrice   |-> tradingReferencePrice.value,
         settlPriceType          |-> settlPriceType.value,
         openInterestQty         |-> openInterestQty.value,
         clearedVolume           |-> clearedVolume.value,
         highLimitPrice          |-> highLimitPrice.value,
         lowLimitPrice           |-> lowLimitPrice.value,
         maxPriceVariation       |-> maxPriceVariation.value,
         decayQuantity           |-> decayQuantity.value,
         decayStartDate          |-> decayStartDate.value,
         originalContractSize    |-> originalContractSize.value,
         contractMultiplier      |-> contractMultiplier.value,
         contractMultiplierUnit  |-> contractMultiplierUnit.value,
         flowScheduleType        |-> flowScheduleType.value,
         minPriceIncrementAmount |-> minPriceIncrementAmount.value,
         userDefinedInstrument   |-> userDefinedInstrument.value,
         tradingReferenceDate    |-> tradingReferenceDate.value,
         instrumentGuid          |-> instrumentGuid.value,
         eventsGroups            |-> eventsGroups.value,
         feedTypesGroups         |-> feedTypesGroups.value,
         instAttribGroups        |-> instAttribGroups.value,
         lotTypeRulesGroups      |-> lotTypeRulesGroups.value ], lotTypeRulesGroups.rest)

ZeroMdInstrumentDefinitionFuture ==
    [ matchEventIndicator     |-> [i \in 1 .. 1 |-> 0],
      totNumReportsOptional   |-> [i \in 1 .. 4 |-> 0],
      securityUpdateAction    |-> [i \in 1 .. 1 |-> 0],
      lastUpdateTime          |-> [i \in 1 .. 8 |-> 0],
      mdSecurityTradingStatus |-> [i \in 1 .. 1 |-> 0],
      applId                  |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId         |-> [i \in 1 .. 1 |-> 0],
      underlyingProduct       |-> [i \in 1 .. 1 |-> 0],
      securityExchange        |-> [i \in 1 .. 4 |-> 0],
      securityGroup           |-> [i \in 1 .. 6 |-> 0],
      asset                   |-> [i \in 1 .. 6 |-> 0],
      symbol                  |-> [i \in 1 .. 20 |-> 0],
      securityId              |-> [i \in 1 .. 4 |-> 0],
      securityType            |-> [i \in 1 .. 6 |-> 0],
      cfiCode                 |-> [i \in 1 .. 6 |-> 0],
      maturityMonthYear       |-> ZeroMaturityMonthYear,
      currency                |-> [i \in 1 .. 3 |-> 0],
      settlCurrency           |-> [i \in 1 .. 3 |-> 0],
      matchAlgorithm          |-> [i \in 1 .. 1 |-> 0],
      minTradeVol             |-> [i \in 1 .. 4 |-> 0],
      maxTradeVol             |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementEx     |-> [i \in 1 .. 8 |-> 0],
      displayFactor           |-> [i \in 1 .. 8 |-> 0],
      mainFraction            |-> [i \in 1 .. 1 |-> 0],
      subFraction             |-> [i \in 1 .. 1 |-> 0],
      priceDisplayFormat      |-> [i \in 1 .. 1 |-> 0],
      unitOfMeasure           |-> [i \in 1 .. 30 |-> 0],
      unitOfMeasureQty        |-> [i \in 1 .. 8 |-> 0],
      tradingReferencePrice   |-> [i \in 1 .. 8 |-> 0],
      settlPriceType          |-> [i \in 1 .. 1 |-> 0],
      openInterestQty         |-> [i \in 1 .. 4 |-> 0],
      clearedVolume           |-> [i \in 1 .. 4 |-> 0],
      highLimitPrice          |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice           |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation       |-> [i \in 1 .. 8 |-> 0],
      decayQuantity           |-> [i \in 1 .. 4 |-> 0],
      decayStartDate          |-> [i \in 1 .. 2 |-> 0],
      originalContractSize    |-> [i \in 1 .. 4 |-> 0],
      contractMultiplier      |-> [i \in 1 .. 4 |-> 0],
      contractMultiplierUnit  |-> [i \in 1 .. 1 |-> 0],
      flowScheduleType        |-> [i \in 1 .. 1 |-> 0],
      minPriceIncrementAmount |-> [i \in 1 .. 8 |-> 0],
      userDefinedInstrument   |-> [i \in 1 .. 1 |-> 0],
      tradingReferenceDate    |-> [i \in 1 .. 2 |-> 0],
      instrumentGuid          |-> [i \in 1 .. 8 |-> 0],
      eventsGroups            |-> ZeroEventsGroups,
      feedTypesGroups         |-> ZeroFeedTypesGroups,
      instAttribGroups        |-> ZeroInstAttribGroups,
      lotTypeRulesGroups      |-> ZeroLotTypeRulesGroups ]

(* Md Instrument Definition Future at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionFuture ==
    { ZeroMdInstrumentDefinitionFuture }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.totNumReportsOptional = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.underlyingProduct = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.maxTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.minPriceIncrementEx = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.displayFactor = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.mainFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.subFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.priceDisplayFormat = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.unitOfMeasureQty = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.tradingReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.settlPriceType = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.openInterestQty = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.clearedVolume = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.decayQuantity = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.decayStartDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.originalContractSize = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.contractMultiplier = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.contractMultiplierUnit = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.flowScheduleType = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.minPriceIncrementAmount = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.userDefinedInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.instrumentGuid = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.feedTypesGroups = one] : one \in CheckedFeedTypesGroups }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.instAttribGroups = one] : one \in CheckedInstAttribGroups }
        \cup { [ZeroMdInstrumentDefinitionFuture EXCEPT !.lotTypeRulesGroups = one] : one \in CheckedLotTypeRulesGroups }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear2 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear2(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear2(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear2 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear2 ==
    { ZeroMaturityMonthYear2 }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup2 ==
    [ eventType : Sample(1),
      eventTime : Sample(8) ]

EncodeEventsGroup2(message) ==
    message.eventType
        \o message.eventTime

DecodeEventsGroup2(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventType.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventType |-> eventType.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroEventsGroup2 ==
    [ eventType |-> [i \in 1 .. 1 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup2 ==
    { ZeroEventsGroup2 }
        \cup { [ZeroEventsGroup2 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup2 EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroup2List(_)
EncodeEventsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup2(Head(messages)) \o EncodeEventsGroup2List(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroup2List(_, _)
ReadEventsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup2 == { ZeroEventsGroup2 }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups2 ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup2) ]

EncodeEventsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroup2List(message.eventsGroup)

DecodeEventsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups2 ==
    { ZeroEventsGroups2 }
        \cup { [ZeroEventsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups2 EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup2) }

(***************************************************************************)
(* Feed Types Group: 4 bytes                                               *)
(***************************************************************************)

FeedTypesGroup2 ==
    [ mdFeedType  : Sample(3),
      marketDepth : Sample(1) ]

EncodeFeedTypesGroup2(message) ==
    message.mdFeedType
        \o message.marketDepth

DecodeFeedTypesGroup2(bytes) ==
    LET mdFeedType == ReadBytes(bytes, 3) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType.rest, 1) IN IF ~marketDepth.ok THEN Fail ELSE
    Ok([ mdFeedType  |-> mdFeedType.value,
         marketDepth |-> marketDepth.value ], marketDepth.rest)

ZeroFeedTypesGroup2 ==
    [ mdFeedType  |-> [i \in 1 .. 3 |-> 0],
      marketDepth |-> [i \in 1 .. 1 |-> 0] ]

(* Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroup2 ==
    { ZeroFeedTypesGroup2 }
        \cup { [ZeroFeedTypesGroup2 EXCEPT !.mdFeedType = one] : one \in Sample(3) }
        \cup { [ZeroFeedTypesGroup2 EXCEPT !.marketDepth = one] : one \in Sample(1) }

(* A run of Feed Types Group, written one after another *)
RECURSIVE EncodeFeedTypesGroup2List(_)
EncodeFeedTypesGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFeedTypesGroup2(Head(messages)) \o EncodeFeedTypesGroup2List(Tail(messages))

(* As many Feed Types Group as the field that counts them says *)
RECURSIVE ReadFeedTypesGroup2List(_, _)
ReadFeedTypesGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFeedTypesGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFeedTypesGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Feed Types Group of each kind, for the lists that carry them *)
OneFeedTypesGroup2 == { ZeroFeedTypesGroup2 }

(***************************************************************************)
(* Feed Types Groups                                                       *)
(***************************************************************************)

FeedTypesGroups2 ==
    [ blockLength    : Sample(2),
      feedTypesGroup : SampleLists(OneFeedTypesGroup2) ]

EncodeFeedTypesGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.feedTypesGroup), 1)
        \o EncodeFeedTypesGroup2List(message.feedTypesGroup)

DecodeFeedTypesGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET feedTypesGroup == ReadFeedTypesGroup2List(numInGroup.rest, numInGroup.value) IN IF ~feedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         feedTypesGroup |-> feedTypesGroup.value ], feedTypesGroup.rest)

ZeroFeedTypesGroups2 ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      feedTypesGroup |-> << >> ]

(* Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroups2 ==
    { ZeroFeedTypesGroups2 }
        \cup { [ZeroFeedTypesGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFeedTypesGroups2 EXCEPT !.feedTypesGroup = one] : one \in SampleLists(OneFeedTypesGroup2) }

(***************************************************************************)
(* Inst Attrib Group: 4 bytes                                              *)
(***************************************************************************)

InstAttribGroup2 ==
    [ instAttribValue : Sample(4) ]

EncodeInstAttribGroup2(message) ==
    message.instAttribValue

DecodeInstAttribGroup2(bytes) ==
    LET instAttribValue == ReadBytes(bytes, 4) IN IF ~instAttribValue.ok THEN Fail ELSE
    Ok([ instAttribValue |-> instAttribValue.value ], instAttribValue.rest)

ZeroInstAttribGroup2 ==
    [ instAttribValue |-> [i \in 1 .. 4 |-> 0] ]

(* Inst Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroup2 ==
    { ZeroInstAttribGroup2 }
        \cup { [ZeroInstAttribGroup2 EXCEPT !.instAttribValue = one] : one \in Sample(4) }

(* A run of Inst Attrib Group, written one after another *)
RECURSIVE EncodeInstAttribGroup2List(_)
EncodeInstAttribGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstAttribGroup2(Head(messages)) \o EncodeInstAttribGroup2List(Tail(messages))

(* As many Inst Attrib Group as the field that counts them says *)
RECURSIVE ReadInstAttribGroup2List(_, _)
ReadInstAttribGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstAttribGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstAttribGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Inst Attrib Group of each kind, for the lists that carry them *)
OneInstAttribGroup2 == { ZeroInstAttribGroup2 }

(***************************************************************************)
(* Inst Attrib Groups                                                      *)
(***************************************************************************)

InstAttribGroups2 ==
    [ blockLength     : Sample(2),
      instAttribGroup : SampleLists(OneInstAttribGroup2) ]

EncodeInstAttribGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instAttribGroup), 1)
        \o EncodeInstAttribGroup2List(message.instAttribGroup)

DecodeInstAttribGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instAttribGroup == ReadInstAttribGroup2List(numInGroup.rest, numInGroup.value) IN IF ~instAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         instAttribGroup |-> instAttribGroup.value ], instAttribGroup.rest)

ZeroInstAttribGroups2 ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      instAttribGroup |-> << >> ]

(* Inst Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroups2 ==
    { ZeroInstAttribGroups2 }
        \cup { [ZeroInstAttribGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstAttribGroups2 EXCEPT !.instAttribGroup = one] : one \in SampleLists(OneInstAttribGroup2) }

(***************************************************************************)
(* Lot Type Rules Group: 5 bytes                                           *)
(***************************************************************************)

LotTypeRulesGroup2 ==
    [ lotType    : Sample(1),
      minLotSize : Sample(4) ]

EncodeLotTypeRulesGroup2(message) ==
    message.lotType
        \o message.minLotSize

DecodeLotTypeRulesGroup2(bytes) ==
    LET lotType == ReadBytes(bytes, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET minLotSize == ReadBytes(lotType.rest, 4) IN IF ~minLotSize.ok THEN Fail ELSE
    Ok([ lotType    |-> lotType.value,
         minLotSize |-> minLotSize.value ], minLotSize.rest)

ZeroLotTypeRulesGroup2 ==
    [ lotType    |-> [i \in 1 .. 1 |-> 0],
      minLotSize |-> [i \in 1 .. 4 |-> 0] ]

(* Lot Type Rules Group at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroup2 ==
    { ZeroLotTypeRulesGroup2 }
        \cup { [ZeroLotTypeRulesGroup2 EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroLotTypeRulesGroup2 EXCEPT !.minLotSize = one] : one \in Sample(4) }

(* A run of Lot Type Rules Group, written one after another *)
RECURSIVE EncodeLotTypeRulesGroup2List(_)
EncodeLotTypeRulesGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLotTypeRulesGroup2(Head(messages)) \o EncodeLotTypeRulesGroup2List(Tail(messages))

(* As many Lot Type Rules Group as the field that counts them says *)
RECURSIVE ReadLotTypeRulesGroup2List(_, _)
ReadLotTypeRulesGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLotTypeRulesGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLotTypeRulesGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Lot Type Rules Group of each kind, for the lists that carry them *)
OneLotTypeRulesGroup2 == { ZeroLotTypeRulesGroup2 }

(***************************************************************************)
(* Lot Type Rules Groups                                                   *)
(***************************************************************************)

LotTypeRulesGroups2 ==
    [ blockLength       : Sample(2),
      lotTypeRulesGroup : SampleLists(OneLotTypeRulesGroup2) ]

EncodeLotTypeRulesGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.lotTypeRulesGroup), 1)
        \o EncodeLotTypeRulesGroup2List(message.lotTypeRulesGroup)

DecodeLotTypeRulesGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET lotTypeRulesGroup == ReadLotTypeRulesGroup2List(numInGroup.rest, numInGroup.value) IN IF ~lotTypeRulesGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         lotTypeRulesGroup |-> lotTypeRulesGroup.value ], lotTypeRulesGroup.rest)

ZeroLotTypeRulesGroups2 ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      lotTypeRulesGroup |-> << >> ]

(* Lot Type Rules Groups at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroups2 ==
    { ZeroLotTypeRulesGroups2 }
        \cup { [ZeroLotTypeRulesGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLotTypeRulesGroups2 EXCEPT !.lotTypeRulesGroup = one] : one \in SampleLists(OneLotTypeRulesGroup2) }

(***************************************************************************)
(* Option Underlyings Group: 24 bytes                                      *)
(***************************************************************************)

OptionUnderlyingsGroup ==
    [ underlyingSecurityId : Sample(4),
      underlyingSymbol     : Sample(20) ]

EncodeOptionUnderlyingsGroup(message) ==
    message.underlyingSecurityId
        \o message.underlyingSymbol

DecodeOptionUnderlyingsGroup(bytes) ==
    LET underlyingSecurityId == ReadBytes(bytes, 4) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(underlyingSecurityId.rest, 20) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    Ok([ underlyingSecurityId |-> underlyingSecurityId.value,
         underlyingSymbol     |-> underlyingSymbol.value ], underlyingSymbol.rest)

ZeroOptionUnderlyingsGroup ==
    [ underlyingSecurityId |-> [i \in 1 .. 4 |-> 0],
      underlyingSymbol     |-> [i \in 1 .. 20 |-> 0] ]

(* Option Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedOptionUnderlyingsGroup ==
    { ZeroOptionUnderlyingsGroup }
        \cup { [ZeroOptionUnderlyingsGroup EXCEPT !.underlyingSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroOptionUnderlyingsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(20) }

(* A run of Option Underlyings Group, written one after another *)
RECURSIVE EncodeOptionUnderlyingsGroupList(_)
EncodeOptionUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOptionUnderlyingsGroup(Head(messages)) \o EncodeOptionUnderlyingsGroupList(Tail(messages))

(* As many Option Underlyings Group as the field that counts them says *)
RECURSIVE ReadOptionUnderlyingsGroupList(_, _)
ReadOptionUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOptionUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOptionUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Option Underlyings Group of each kind, for the lists that carry them *)
OneOptionUnderlyingsGroup == { ZeroOptionUnderlyingsGroup }

(***************************************************************************)
(* Option Underlyings Groups                                               *)
(***************************************************************************)

OptionUnderlyingsGroups ==
    [ blockLength            : Sample(2),
      optionUnderlyingsGroup : SampleLists(OneOptionUnderlyingsGroup) ]

EncodeOptionUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.optionUnderlyingsGroup), 1)
        \o EncodeOptionUnderlyingsGroupList(message.optionUnderlyingsGroup)

DecodeOptionUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET optionUnderlyingsGroup == ReadOptionUnderlyingsGroupList(numInGroup.rest, numInGroup.value) IN IF ~optionUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         optionUnderlyingsGroup |-> optionUnderlyingsGroup.value ], optionUnderlyingsGroup.rest)

ZeroOptionUnderlyingsGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      optionUnderlyingsGroup |-> << >> ]

(* Option Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedOptionUnderlyingsGroups ==
    { ZeroOptionUnderlyingsGroups }
        \cup { [ZeroOptionUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOptionUnderlyingsGroups EXCEPT !.optionUnderlyingsGroup = one] : one \in SampleLists(OneOptionUnderlyingsGroup) }

(***************************************************************************)
(* Option Related Instruments Group: 24 bytes                              *)
(***************************************************************************)

OptionRelatedInstrumentsGroup ==
    [ relatedSecurityId : Sample(4),
      relatedSymbol     : Sample(20) ]

EncodeOptionRelatedInstrumentsGroup(message) ==
    message.relatedSecurityId
        \o message.relatedSymbol

DecodeOptionRelatedInstrumentsGroup(bytes) ==
    LET relatedSecurityId == ReadBytes(bytes, 4) IN IF ~relatedSecurityId.ok THEN Fail ELSE
    LET relatedSymbol == ReadBytes(relatedSecurityId.rest, 20) IN IF ~relatedSymbol.ok THEN Fail ELSE
    Ok([ relatedSecurityId |-> relatedSecurityId.value,
         relatedSymbol     |-> relatedSymbol.value ], relatedSymbol.rest)

ZeroOptionRelatedInstrumentsGroup ==
    [ relatedSecurityId |-> [i \in 1 .. 4 |-> 0],
      relatedSymbol     |-> [i \in 1 .. 20 |-> 0] ]

(* Option Related Instruments Group at zero, then each field in turn at the values it is checked at *)
CheckedOptionRelatedInstrumentsGroup ==
    { ZeroOptionRelatedInstrumentsGroup }
        \cup { [ZeroOptionRelatedInstrumentsGroup EXCEPT !.relatedSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroOptionRelatedInstrumentsGroup EXCEPT !.relatedSymbol = one] : one \in Sample(20) }

(* A run of Option Related Instruments Group, written one after another *)
RECURSIVE EncodeOptionRelatedInstrumentsGroupList(_)
EncodeOptionRelatedInstrumentsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOptionRelatedInstrumentsGroup(Head(messages)) \o EncodeOptionRelatedInstrumentsGroupList(Tail(messages))

(* As many Option Related Instruments Group as the field that counts them says *)
RECURSIVE ReadOptionRelatedInstrumentsGroupList(_, _)
ReadOptionRelatedInstrumentsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOptionRelatedInstrumentsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOptionRelatedInstrumentsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Option Related Instruments Group of each kind, for the lists that carry them *)
OneOptionRelatedInstrumentsGroup == { ZeroOptionRelatedInstrumentsGroup }

(***************************************************************************)
(* Option Related Instruments Groups                                       *)
(***************************************************************************)

OptionRelatedInstrumentsGroups ==
    [ blockLength                   : Sample(2),
      optionRelatedInstrumentsGroup : SampleLists(OneOptionRelatedInstrumentsGroup) ]

EncodeOptionRelatedInstrumentsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.optionRelatedInstrumentsGroup), 1)
        \o EncodeOptionRelatedInstrumentsGroupList(message.optionRelatedInstrumentsGroup)

DecodeOptionRelatedInstrumentsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET optionRelatedInstrumentsGroup == ReadOptionRelatedInstrumentsGroupList(numInGroup.rest, numInGroup.value) IN IF ~optionRelatedInstrumentsGroup.ok THEN Fail ELSE
    Ok([ blockLength                   |-> blockLength.value,
         optionRelatedInstrumentsGroup |-> optionRelatedInstrumentsGroup.value ], optionRelatedInstrumentsGroup.rest)

ZeroOptionRelatedInstrumentsGroups ==
    [ blockLength                   |-> [i \in 1 .. 2 |-> 0],
      optionRelatedInstrumentsGroup |-> << >> ]

(* Option Related Instruments Groups at zero, then each field in turn at the values it is checked at *)
CheckedOptionRelatedInstrumentsGroups ==
    { ZeroOptionRelatedInstrumentsGroups }
        \cup { [ZeroOptionRelatedInstrumentsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOptionRelatedInstrumentsGroups EXCEPT !.optionRelatedInstrumentsGroup = one] : one \in SampleLists(OneOptionRelatedInstrumentsGroup) }

(***************************************************************************)
(* Md Instrument Definition Option                                         *)
(***************************************************************************)

MdInstrumentDefinitionOption ==
    [ matchEventIndicator            : Sample(1),
      totNumReportsOptional          : Sample(4),
      securityUpdateAction           : Sample(1),
      lastUpdateTime                 : Sample(8),
      mdSecurityTradingStatus        : Sample(1),
      applId                         : Sample(2),
      marketSegmentId                : Sample(1),
      underlyingProduct              : Sample(1),
      securityExchange               : Sample(4),
      securityGroup                  : Sample(6),
      asset                          : Sample(6),
      symbol                         : Sample(20),
      securityId                     : Sample(4),
      securityType                   : Sample(6),
      cfiCode                        : Sample(6),
      putOrCall                      : Sample(1),
      maturityMonthYear              : MaturityMonthYear2,
      currency                       : Sample(3),
      strikePrice                    : Sample(8),
      strikeCurrency                 : Sample(3),
      settlCurrency                  : Sample(3),
      minCabPrice                    : Sample(8),
      matchAlgorithm                 : Sample(1),
      minTradeVol                    : Sample(4),
      maxTradeVol                    : Sample(4),
      minPriceIncrementOptionalEx    : Sample(8),
      minPriceIncrementAmount        : Sample(8),
      displayFactor                  : Sample(8),
      tickRule                       : Sample(1),
      mainFraction                   : Sample(1),
      subFraction                    : Sample(1),
      priceDisplayFormat             : Sample(1),
      unitOfMeasure                  : Sample(30),
      unitOfMeasureQty               : Sample(8),
      tradingReferencePrice          : Sample(8),
      settlPriceType                 : Sample(1),
      clearedVolume                  : Sample(4),
      openInterestQty                : Sample(4),
      lowLimitPrice                  : Sample(8),
      highLimitPrice                 : Sample(8),
      userDefinedInstrument          : Sample(1),
      tradingReferenceDate           : Sample(2),
      instrumentGuid                 : Sample(8),
      eventsGroups                   : EventsGroups2,
      feedTypesGroups                : FeedTypesGroups2,
      instAttribGroups               : InstAttribGroups2,
      lotTypeRulesGroups             : LotTypeRulesGroups2,
      optionUnderlyingsGroups        : OptionUnderlyingsGroups,
      optionRelatedInstrumentsGroups : OptionRelatedInstrumentsGroups ]

EncodeMdInstrumentDefinitionOption(message) ==
    message.matchEventIndicator
        \o message.totNumReportsOptional
        \o message.securityUpdateAction
        \o message.lastUpdateTime
        \o message.mdSecurityTradingStatus
        \o message.applId
        \o message.marketSegmentId
        \o message.underlyingProduct
        \o message.securityExchange
        \o message.securityGroup
        \o message.asset
        \o message.symbol
        \o message.securityId
        \o message.securityType
        \o message.cfiCode
        \o message.putOrCall
        \o EncodeMaturityMonthYear2(message.maturityMonthYear)
        \o message.currency
        \o message.strikePrice
        \o message.strikeCurrency
        \o message.settlCurrency
        \o message.minCabPrice
        \o message.matchAlgorithm
        \o message.minTradeVol
        \o message.maxTradeVol
        \o message.minPriceIncrementOptionalEx
        \o message.minPriceIncrementAmount
        \o message.displayFactor
        \o message.tickRule
        \o message.mainFraction
        \o message.subFraction
        \o message.priceDisplayFormat
        \o message.unitOfMeasure
        \o message.unitOfMeasureQty
        \o message.tradingReferencePrice
        \o message.settlPriceType
        \o message.clearedVolume
        \o message.openInterestQty
        \o message.lowLimitPrice
        \o message.highLimitPrice
        \o message.userDefinedInstrument
        \o message.tradingReferenceDate
        \o message.instrumentGuid
        \o EncodeEventsGroups2(message.eventsGroups)
        \o EncodeFeedTypesGroups2(message.feedTypesGroups)
        \o EncodeInstAttribGroups2(message.instAttribGroups)
        \o EncodeLotTypeRulesGroups2(message.lotTypeRulesGroups)
        \o EncodeOptionUnderlyingsGroups(message.optionUnderlyingsGroups)
        \o EncodeOptionRelatedInstrumentsGroups(message.optionRelatedInstrumentsGroups)

DecodeMdInstrumentDefinitionOption(bytes) ==
    LET matchEventIndicator == ReadBytes(bytes, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET totNumReportsOptional == ReadBytes(matchEventIndicator.rest, 4) IN IF ~totNumReportsOptional.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(totNumReportsOptional.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityUpdateAction.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(lastUpdateTime.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET applId == ReadBytes(mdSecurityTradingStatus.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(applId.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET underlyingProduct == ReadBytes(marketSegmentId.rest, 1) IN IF ~underlyingProduct.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(underlyingProduct.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityExchange.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET asset == ReadBytes(securityGroup.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET symbol == ReadBytes(asset.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityId.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(securityType.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(cfiCode.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear2(putOrCall.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET currency == ReadBytes(maturityMonthYear.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(currency.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikeCurrency == ReadBytes(strikePrice.rest, 3) IN IF ~strikeCurrency.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(strikeCurrency.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET minCabPrice == ReadBytes(settlCurrency.rest, 8) IN IF ~minCabPrice.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(minCabPrice.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(minTradeVol.rest, 4) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET minPriceIncrementOptionalEx == ReadBytes(maxTradeVol.rest, 8) IN IF ~minPriceIncrementOptionalEx.ok THEN Fail ELSE
    LET minPriceIncrementAmount == ReadBytes(minPriceIncrementOptionalEx.rest, 8) IN IF ~minPriceIncrementAmount.ok THEN Fail ELSE
    LET displayFactor == ReadBytes(minPriceIncrementAmount.rest, 8) IN IF ~displayFactor.ok THEN Fail ELSE
    LET tickRule == ReadBytes(displayFactor.rest, 1) IN IF ~tickRule.ok THEN Fail ELSE
    LET mainFraction == ReadBytes(tickRule.rest, 1) IN IF ~mainFraction.ok THEN Fail ELSE
    LET subFraction == ReadBytes(mainFraction.rest, 1) IN IF ~subFraction.ok THEN Fail ELSE
    LET priceDisplayFormat == ReadBytes(subFraction.rest, 1) IN IF ~priceDisplayFormat.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(priceDisplayFormat.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQty == ReadBytes(unitOfMeasure.rest, 8) IN IF ~unitOfMeasureQty.ok THEN Fail ELSE
    LET tradingReferencePrice == ReadBytes(unitOfMeasureQty.rest, 8) IN IF ~tradingReferencePrice.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(tradingReferencePrice.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    LET clearedVolume == ReadBytes(settlPriceType.rest, 4) IN IF ~clearedVolume.ok THEN Fail ELSE
    LET openInterestQty == ReadBytes(clearedVolume.rest, 4) IN IF ~openInterestQty.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(openInterestQty.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(lowLimitPrice.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET userDefinedInstrument == ReadBytes(highLimitPrice.rest, 1) IN IF ~userDefinedInstrument.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(userDefinedInstrument.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET instrumentGuid == ReadBytes(tradingReferenceDate.rest, 8) IN IF ~instrumentGuid.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups2(instrumentGuid.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET feedTypesGroups == DecodeFeedTypesGroups2(eventsGroups.rest) IN IF ~feedTypesGroups.ok THEN Fail ELSE
    LET instAttribGroups == DecodeInstAttribGroups2(feedTypesGroups.rest) IN IF ~instAttribGroups.ok THEN Fail ELSE
    LET lotTypeRulesGroups == DecodeLotTypeRulesGroups2(instAttribGroups.rest) IN IF ~lotTypeRulesGroups.ok THEN Fail ELSE
    LET optionUnderlyingsGroups == DecodeOptionUnderlyingsGroups(lotTypeRulesGroups.rest) IN IF ~optionUnderlyingsGroups.ok THEN Fail ELSE
    LET optionRelatedInstrumentsGroups == DecodeOptionRelatedInstrumentsGroups(optionUnderlyingsGroups.rest) IN IF ~optionRelatedInstrumentsGroups.ok THEN Fail ELSE
    Ok([ matchEventIndicator            |-> matchEventIndicator.value,
         totNumReportsOptional          |-> totNumReportsOptional.value,
         securityUpdateAction           |-> securityUpdateAction.value,
         lastUpdateTime                 |-> lastUpdateTime.value,
         mdSecurityTradingStatus        |-> mdSecurityTradingStatus.value,
         applId                         |-> applId.value,
         marketSegmentId                |-> marketSegmentId.value,
         underlyingProduct              |-> underlyingProduct.value,
         securityExchange               |-> securityExchange.value,
         securityGroup                  |-> securityGroup.value,
         asset                          |-> asset.value,
         symbol                         |-> symbol.value,
         securityId                     |-> securityId.value,
         securityType                   |-> securityType.value,
         cfiCode                        |-> cfiCode.value,
         putOrCall                      |-> putOrCall.value,
         maturityMonthYear              |-> maturityMonthYear.value,
         currency                       |-> currency.value,
         strikePrice                    |-> strikePrice.value,
         strikeCurrency                 |-> strikeCurrency.value,
         settlCurrency                  |-> settlCurrency.value,
         minCabPrice                    |-> minCabPrice.value,
         matchAlgorithm                 |-> matchAlgorithm.value,
         minTradeVol                    |-> minTradeVol.value,
         maxTradeVol                    |-> maxTradeVol.value,
         minPriceIncrementOptionalEx    |-> minPriceIncrementOptionalEx.value,
         minPriceIncrementAmount        |-> minPriceIncrementAmount.value,
         displayFactor                  |-> displayFactor.value,
         tickRule                       |-> tickRule.value,
         mainFraction                   |-> mainFraction.value,
         subFraction                    |-> subFraction.value,
         priceDisplayFormat             |-> priceDisplayFormat.value,
         unitOfMeasure                  |-> unitOfMeasure.value,
         unitOfMeasureQty               |-> unitOfMeasureQty.value,
         tradingReferencePrice          |-> tradingReferencePrice.value,
         settlPriceType                 |-> settlPriceType.value,
         clearedVolume                  |-> clearedVolume.value,
         openInterestQty                |-> openInterestQty.value,
         lowLimitPrice                  |-> lowLimitPrice.value,
         highLimitPrice                 |-> highLimitPrice.value,
         userDefinedInstrument          |-> userDefinedInstrument.value,
         tradingReferenceDate           |-> tradingReferenceDate.value,
         instrumentGuid                 |-> instrumentGuid.value,
         eventsGroups                   |-> eventsGroups.value,
         feedTypesGroups                |-> feedTypesGroups.value,
         instAttribGroups               |-> instAttribGroups.value,
         lotTypeRulesGroups             |-> lotTypeRulesGroups.value,
         optionUnderlyingsGroups        |-> optionUnderlyingsGroups.value,
         optionRelatedInstrumentsGroups |-> optionRelatedInstrumentsGroups.value ], optionRelatedInstrumentsGroups.rest)

ZeroMdInstrumentDefinitionOption ==
    [ matchEventIndicator            |-> [i \in 1 .. 1 |-> 0],
      totNumReportsOptional          |-> [i \in 1 .. 4 |-> 0],
      securityUpdateAction           |-> [i \in 1 .. 1 |-> 0],
      lastUpdateTime                 |-> [i \in 1 .. 8 |-> 0],
      mdSecurityTradingStatus        |-> [i \in 1 .. 1 |-> 0],
      applId                         |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId                |-> [i \in 1 .. 1 |-> 0],
      underlyingProduct              |-> [i \in 1 .. 1 |-> 0],
      securityExchange               |-> [i \in 1 .. 4 |-> 0],
      securityGroup                  |-> [i \in 1 .. 6 |-> 0],
      asset                          |-> [i \in 1 .. 6 |-> 0],
      symbol                         |-> [i \in 1 .. 20 |-> 0],
      securityId                     |-> [i \in 1 .. 4 |-> 0],
      securityType                   |-> [i \in 1 .. 6 |-> 0],
      cfiCode                        |-> [i \in 1 .. 6 |-> 0],
      putOrCall                      |-> [i \in 1 .. 1 |-> 0],
      maturityMonthYear              |-> ZeroMaturityMonthYear2,
      currency                       |-> [i \in 1 .. 3 |-> 0],
      strikePrice                    |-> [i \in 1 .. 8 |-> 0],
      strikeCurrency                 |-> [i \in 1 .. 3 |-> 0],
      settlCurrency                  |-> [i \in 1 .. 3 |-> 0],
      minCabPrice                    |-> [i \in 1 .. 8 |-> 0],
      matchAlgorithm                 |-> [i \in 1 .. 1 |-> 0],
      minTradeVol                    |-> [i \in 1 .. 4 |-> 0],
      maxTradeVol                    |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementOptionalEx    |-> [i \in 1 .. 8 |-> 0],
      minPriceIncrementAmount        |-> [i \in 1 .. 8 |-> 0],
      displayFactor                  |-> [i \in 1 .. 8 |-> 0],
      tickRule                       |-> [i \in 1 .. 1 |-> 0],
      mainFraction                   |-> [i \in 1 .. 1 |-> 0],
      subFraction                    |-> [i \in 1 .. 1 |-> 0],
      priceDisplayFormat             |-> [i \in 1 .. 1 |-> 0],
      unitOfMeasure                  |-> [i \in 1 .. 30 |-> 0],
      unitOfMeasureQty               |-> [i \in 1 .. 8 |-> 0],
      tradingReferencePrice          |-> [i \in 1 .. 8 |-> 0],
      settlPriceType                 |-> [i \in 1 .. 1 |-> 0],
      clearedVolume                  |-> [i \in 1 .. 4 |-> 0],
      openInterestQty                |-> [i \in 1 .. 4 |-> 0],
      lowLimitPrice                  |-> [i \in 1 .. 8 |-> 0],
      highLimitPrice                 |-> [i \in 1 .. 8 |-> 0],
      userDefinedInstrument          |-> [i \in 1 .. 1 |-> 0],
      tradingReferenceDate           |-> [i \in 1 .. 2 |-> 0],
      instrumentGuid                 |-> [i \in 1 .. 8 |-> 0],
      eventsGroups                   |-> ZeroEventsGroups2,
      feedTypesGroups                |-> ZeroFeedTypesGroups2,
      instAttribGroups               |-> ZeroInstAttribGroups2,
      lotTypeRulesGroups             |-> ZeroLotTypeRulesGroups2,
      optionUnderlyingsGroups        |-> ZeroOptionUnderlyingsGroups,
      optionRelatedInstrumentsGroups |-> ZeroOptionRelatedInstrumentsGroups ]

(* Md Instrument Definition Option at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionOption ==
    { ZeroMdInstrumentDefinitionOption }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.totNumReportsOptional = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.underlyingProduct = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear2 }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.strikeCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.minCabPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.maxTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.minPriceIncrementOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.minPriceIncrementAmount = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.displayFactor = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.tickRule = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.mainFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.subFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.priceDisplayFormat = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.unitOfMeasureQty = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.tradingReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.settlPriceType = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.clearedVolume = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.openInterestQty = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.userDefinedInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.instrumentGuid = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups2 }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.feedTypesGroups = one] : one \in CheckedFeedTypesGroups2 }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.instAttribGroups = one] : one \in CheckedInstAttribGroups2 }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.lotTypeRulesGroups = one] : one \in CheckedLotTypeRulesGroups2 }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.optionUnderlyingsGroups = one] : one \in CheckedOptionUnderlyingsGroups }
        \cup { [ZeroMdInstrumentDefinitionOption EXCEPT !.optionRelatedInstrumentsGroups = one] : one \in CheckedOptionRelatedInstrumentsGroups }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear3 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear3(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear3(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear3 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear3 ==
    { ZeroMaturityMonthYear3 }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup3 ==
    [ eventType : Sample(1),
      eventTime : Sample(8) ]

EncodeEventsGroup3(message) ==
    message.eventType
        \o message.eventTime

DecodeEventsGroup3(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventType.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventType |-> eventType.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroEventsGroup3 ==
    [ eventType |-> [i \in 1 .. 1 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup3 ==
    { ZeroEventsGroup3 }
        \cup { [ZeroEventsGroup3 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup3 EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroup3List(_)
EncodeEventsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup3(Head(messages)) \o EncodeEventsGroup3List(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroup3List(_, _)
ReadEventsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup3 == { ZeroEventsGroup3 }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups3 ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup3) ]

EncodeEventsGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroup3List(message.eventsGroup)

DecodeEventsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroup3List(numInGroup.rest, numInGroup.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups3 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups3 ==
    { ZeroEventsGroups3 }
        \cup { [ZeroEventsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups3 EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup3) }

(***************************************************************************)
(* Feed Types Group: 4 bytes                                               *)
(***************************************************************************)

FeedTypesGroup3 ==
    [ mdFeedType  : Sample(3),
      marketDepth : Sample(1) ]

EncodeFeedTypesGroup3(message) ==
    message.mdFeedType
        \o message.marketDepth

DecodeFeedTypesGroup3(bytes) ==
    LET mdFeedType == ReadBytes(bytes, 3) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType.rest, 1) IN IF ~marketDepth.ok THEN Fail ELSE
    Ok([ mdFeedType  |-> mdFeedType.value,
         marketDepth |-> marketDepth.value ], marketDepth.rest)

ZeroFeedTypesGroup3 ==
    [ mdFeedType  |-> [i \in 1 .. 3 |-> 0],
      marketDepth |-> [i \in 1 .. 1 |-> 0] ]

(* Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroup3 ==
    { ZeroFeedTypesGroup3 }
        \cup { [ZeroFeedTypesGroup3 EXCEPT !.mdFeedType = one] : one \in Sample(3) }
        \cup { [ZeroFeedTypesGroup3 EXCEPT !.marketDepth = one] : one \in Sample(1) }

(* A run of Feed Types Group, written one after another *)
RECURSIVE EncodeFeedTypesGroup3List(_)
EncodeFeedTypesGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFeedTypesGroup3(Head(messages)) \o EncodeFeedTypesGroup3List(Tail(messages))

(* As many Feed Types Group as the field that counts them says *)
RECURSIVE ReadFeedTypesGroup3List(_, _)
ReadFeedTypesGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFeedTypesGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFeedTypesGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Feed Types Group of each kind, for the lists that carry them *)
OneFeedTypesGroup3 == { ZeroFeedTypesGroup3 }

(***************************************************************************)
(* Feed Types Groups                                                       *)
(***************************************************************************)

FeedTypesGroups3 ==
    [ blockLength    : Sample(2),
      feedTypesGroup : SampleLists(OneFeedTypesGroup3) ]

EncodeFeedTypesGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.feedTypesGroup), 1)
        \o EncodeFeedTypesGroup3List(message.feedTypesGroup)

DecodeFeedTypesGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET feedTypesGroup == ReadFeedTypesGroup3List(numInGroup.rest, numInGroup.value) IN IF ~feedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         feedTypesGroup |-> feedTypesGroup.value ], feedTypesGroup.rest)

ZeroFeedTypesGroups3 ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      feedTypesGroup |-> << >> ]

(* Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroups3 ==
    { ZeroFeedTypesGroups3 }
        \cup { [ZeroFeedTypesGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFeedTypesGroups3 EXCEPT !.feedTypesGroup = one] : one \in SampleLists(OneFeedTypesGroup3) }

(***************************************************************************)
(* Inst Attrib Group: 4 bytes                                              *)
(***************************************************************************)

InstAttribGroup3 ==
    [ instAttribValue : Sample(4) ]

EncodeInstAttribGroup3(message) ==
    message.instAttribValue

DecodeInstAttribGroup3(bytes) ==
    LET instAttribValue == ReadBytes(bytes, 4) IN IF ~instAttribValue.ok THEN Fail ELSE
    Ok([ instAttribValue |-> instAttribValue.value ], instAttribValue.rest)

ZeroInstAttribGroup3 ==
    [ instAttribValue |-> [i \in 1 .. 4 |-> 0] ]

(* Inst Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroup3 ==
    { ZeroInstAttribGroup3 }
        \cup { [ZeroInstAttribGroup3 EXCEPT !.instAttribValue = one] : one \in Sample(4) }

(* A run of Inst Attrib Group, written one after another *)
RECURSIVE EncodeInstAttribGroup3List(_)
EncodeInstAttribGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstAttribGroup3(Head(messages)) \o EncodeInstAttribGroup3List(Tail(messages))

(* As many Inst Attrib Group as the field that counts them says *)
RECURSIVE ReadInstAttribGroup3List(_, _)
ReadInstAttribGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstAttribGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstAttribGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Inst Attrib Group of each kind, for the lists that carry them *)
OneInstAttribGroup3 == { ZeroInstAttribGroup3 }

(***************************************************************************)
(* Inst Attrib Groups                                                      *)
(***************************************************************************)

InstAttribGroups3 ==
    [ blockLength     : Sample(2),
      instAttribGroup : SampleLists(OneInstAttribGroup3) ]

EncodeInstAttribGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instAttribGroup), 1)
        \o EncodeInstAttribGroup3List(message.instAttribGroup)

DecodeInstAttribGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instAttribGroup == ReadInstAttribGroup3List(numInGroup.rest, numInGroup.value) IN IF ~instAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         instAttribGroup |-> instAttribGroup.value ], instAttribGroup.rest)

ZeroInstAttribGroups3 ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      instAttribGroup |-> << >> ]

(* Inst Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroups3 ==
    { ZeroInstAttribGroups3 }
        \cup { [ZeroInstAttribGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstAttribGroups3 EXCEPT !.instAttribGroup = one] : one \in SampleLists(OneInstAttribGroup3) }

(***************************************************************************)
(* Lot Type Rules Group: 5 bytes                                           *)
(***************************************************************************)

LotTypeRulesGroup3 ==
    [ lotType    : Sample(1),
      minLotSize : Sample(4) ]

EncodeLotTypeRulesGroup3(message) ==
    message.lotType
        \o message.minLotSize

DecodeLotTypeRulesGroup3(bytes) ==
    LET lotType == ReadBytes(bytes, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET minLotSize == ReadBytes(lotType.rest, 4) IN IF ~minLotSize.ok THEN Fail ELSE
    Ok([ lotType    |-> lotType.value,
         minLotSize |-> minLotSize.value ], minLotSize.rest)

ZeroLotTypeRulesGroup3 ==
    [ lotType    |-> [i \in 1 .. 1 |-> 0],
      minLotSize |-> [i \in 1 .. 4 |-> 0] ]

(* Lot Type Rules Group at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroup3 ==
    { ZeroLotTypeRulesGroup3 }
        \cup { [ZeroLotTypeRulesGroup3 EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroLotTypeRulesGroup3 EXCEPT !.minLotSize = one] : one \in Sample(4) }

(* A run of Lot Type Rules Group, written one after another *)
RECURSIVE EncodeLotTypeRulesGroup3List(_)
EncodeLotTypeRulesGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLotTypeRulesGroup3(Head(messages)) \o EncodeLotTypeRulesGroup3List(Tail(messages))

(* As many Lot Type Rules Group as the field that counts them says *)
RECURSIVE ReadLotTypeRulesGroup3List(_, _)
ReadLotTypeRulesGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLotTypeRulesGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLotTypeRulesGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Lot Type Rules Group of each kind, for the lists that carry them *)
OneLotTypeRulesGroup3 == { ZeroLotTypeRulesGroup3 }

(***************************************************************************)
(* Lot Type Rules Groups                                                   *)
(***************************************************************************)

LotTypeRulesGroups3 ==
    [ blockLength       : Sample(2),
      lotTypeRulesGroup : SampleLists(OneLotTypeRulesGroup3) ]

EncodeLotTypeRulesGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.lotTypeRulesGroup), 1)
        \o EncodeLotTypeRulesGroup3List(message.lotTypeRulesGroup)

DecodeLotTypeRulesGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET lotTypeRulesGroup == ReadLotTypeRulesGroup3List(numInGroup.rest, numInGroup.value) IN IF ~lotTypeRulesGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         lotTypeRulesGroup |-> lotTypeRulesGroup.value ], lotTypeRulesGroup.rest)

ZeroLotTypeRulesGroups3 ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      lotTypeRulesGroup |-> << >> ]

(* Lot Type Rules Groups at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroups3 ==
    { ZeroLotTypeRulesGroups3 }
        \cup { [ZeroLotTypeRulesGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLotTypeRulesGroups3 EXCEPT !.lotTypeRulesGroup = one] : one \in SampleLists(OneLotTypeRulesGroup3) }

(***************************************************************************)
(* Legs Group: 18 bytes                                                    *)
(***************************************************************************)

LegsGroup ==
    [ legSecurityId  : Sample(4),
      legSide        : Sample(1),
      legRatioQty    : Sample(1),
      legPrice       : Sample(8),
      legOptionDelta : Sample(4) ]

EncodeLegsGroup(message) ==
    message.legSecurityId
        \o message.legSide
        \o message.legRatioQty
        \o message.legPrice
        \o message.legOptionDelta

DecodeLegsGroup(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 4) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legSide == ReadBytes(legSecurityId.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSide.rest, 1) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legRatioQty.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legOptionDelta == ReadBytes(legPrice.rest, 4) IN IF ~legOptionDelta.ok THEN Fail ELSE
    Ok([ legSecurityId  |-> legSecurityId.value,
         legSide        |-> legSide.value,
         legRatioQty    |-> legRatioQty.value,
         legPrice       |-> legPrice.value,
         legOptionDelta |-> legOptionDelta.value ], legOptionDelta.rest)

ZeroLegsGroup ==
    [ legSecurityId  |-> [i \in 1 .. 4 |-> 0],
      legSide        |-> [i \in 1 .. 1 |-> 0],
      legRatioQty    |-> [i \in 1 .. 1 |-> 0],
      legPrice       |-> [i \in 1 .. 8 |-> 0],
      legOptionDelta |-> [i \in 1 .. 4 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup ==
    { ZeroLegsGroup }
        \cup { [ZeroLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroLegsGroup EXCEPT !.legRatioQty = one] : one \in Sample(1) }
        \cup { [ZeroLegsGroup EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup EXCEPT !.legOptionDelta = one] : one \in Sample(4) }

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
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup) ]

EncodeLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.legsGroup), 1)
        \o EncodeLegsGroupList(message.legsGroup)

DecodeLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups ==
    { ZeroLegsGroups }
        \cup { [ZeroLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup) }

(***************************************************************************)
(* Md Instrument Definition Spread                                         *)
(***************************************************************************)

MdInstrumentDefinitionSpread ==
    [ matchEventIndicator         : Sample(1),
      totNumReportsOptional       : Sample(4),
      securityUpdateAction        : Sample(1),
      lastUpdateTime              : Sample(8),
      mdSecurityTradingStatus     : Sample(1),
      applId                      : Sample(2),
      marketSegmentId             : Sample(1),
      underlyingProductOptional   : Sample(1),
      securityExchange            : Sample(4),
      securityGroup               : Sample(6),
      asset                       : Sample(6),
      symbol                      : Sample(20),
      securityId                  : Sample(4),
      securityType                : Sample(6),
      cfiCode                     : Sample(6),
      maturityMonthYear           : MaturityMonthYear3,
      currency                    : Sample(3),
      securitySubType             : Sample(5),
      userDefinedInstrument       : Sample(1),
      matchAlgorithm              : Sample(1),
      minTradeVol                 : Sample(4),
      maxTradeVol                 : Sample(4),
      minPriceIncrementOptionalEx : Sample(8),
      displayFactor               : Sample(8),
      priceDisplayFormat          : Sample(1),
      priceRatio                  : Sample(8),
      tickRule                    : Sample(1),
      unitOfMeasure               : Sample(30),
      tradingReferencePrice       : Sample(8),
      settlPriceType              : Sample(1),
      openInterestQty             : Sample(4),
      clearedVolume               : Sample(4),
      highLimitPrice              : Sample(8),
      lowLimitPrice               : Sample(8),
      maxPriceVariation           : Sample(8),
      mainFraction                : Sample(1),
      subFraction                 : Sample(1),
      tradingReferenceDate        : Sample(2),
      priceQuoteMethod            : Sample(5),
      riskSet                     : Sample(6),
      marketSet                   : Sample(6),
      instrumentGuid              : Sample(8),
      financialInstrumentFullName : Sample(35),
      eventsGroups                : EventsGroups3,
      feedTypesGroups             : FeedTypesGroups3,
      instAttribGroups            : InstAttribGroups3,
      lotTypeRulesGroups          : LotTypeRulesGroups3,
      legsGroups                  : LegsGroups ]

EncodeMdInstrumentDefinitionSpread(message) ==
    message.matchEventIndicator
        \o message.totNumReportsOptional
        \o message.securityUpdateAction
        \o message.lastUpdateTime
        \o message.mdSecurityTradingStatus
        \o message.applId
        \o message.marketSegmentId
        \o message.underlyingProductOptional
        \o message.securityExchange
        \o message.securityGroup
        \o message.asset
        \o message.symbol
        \o message.securityId
        \o message.securityType
        \o message.cfiCode
        \o EncodeMaturityMonthYear3(message.maturityMonthYear)
        \o message.currency
        \o message.securitySubType
        \o message.userDefinedInstrument
        \o message.matchAlgorithm
        \o message.minTradeVol
        \o message.maxTradeVol
        \o message.minPriceIncrementOptionalEx
        \o message.displayFactor
        \o message.priceDisplayFormat
        \o message.priceRatio
        \o message.tickRule
        \o message.unitOfMeasure
        \o message.tradingReferencePrice
        \o message.settlPriceType
        \o message.openInterestQty
        \o message.clearedVolume
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o message.mainFraction
        \o message.subFraction
        \o message.tradingReferenceDate
        \o message.priceQuoteMethod
        \o message.riskSet
        \o message.marketSet
        \o message.instrumentGuid
        \o message.financialInstrumentFullName
        \o EncodeEventsGroups3(message.eventsGroups)
        \o EncodeFeedTypesGroups3(message.feedTypesGroups)
        \o EncodeInstAttribGroups3(message.instAttribGroups)
        \o EncodeLotTypeRulesGroups3(message.lotTypeRulesGroups)
        \o EncodeLegsGroups(message.legsGroups)

DecodeMdInstrumentDefinitionSpread(bytes) ==
    LET matchEventIndicator == ReadBytes(bytes, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET totNumReportsOptional == ReadBytes(matchEventIndicator.rest, 4) IN IF ~totNumReportsOptional.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(totNumReportsOptional.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityUpdateAction.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(lastUpdateTime.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET applId == ReadBytes(mdSecurityTradingStatus.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(applId.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET underlyingProductOptional == ReadBytes(marketSegmentId.rest, 1) IN IF ~underlyingProductOptional.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(underlyingProductOptional.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityExchange.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET asset == ReadBytes(securityGroup.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET symbol == ReadBytes(asset.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityId.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(securityType.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear3(cfiCode.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET currency == ReadBytes(maturityMonthYear.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(currency.rest, 5) IN IF ~securitySubType.ok THEN Fail ELSE
    LET userDefinedInstrument == ReadBytes(securitySubType.rest, 1) IN IF ~userDefinedInstrument.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(userDefinedInstrument.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(minTradeVol.rest, 4) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET minPriceIncrementOptionalEx == ReadBytes(maxTradeVol.rest, 8) IN IF ~minPriceIncrementOptionalEx.ok THEN Fail ELSE
    LET displayFactor == ReadBytes(minPriceIncrementOptionalEx.rest, 8) IN IF ~displayFactor.ok THEN Fail ELSE
    LET priceDisplayFormat == ReadBytes(displayFactor.rest, 1) IN IF ~priceDisplayFormat.ok THEN Fail ELSE
    LET priceRatio == ReadBytes(priceDisplayFormat.rest, 8) IN IF ~priceRatio.ok THEN Fail ELSE
    LET tickRule == ReadBytes(priceRatio.rest, 1) IN IF ~tickRule.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(tickRule.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET tradingReferencePrice == ReadBytes(unitOfMeasure.rest, 8) IN IF ~tradingReferencePrice.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(tradingReferencePrice.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    LET openInterestQty == ReadBytes(settlPriceType.rest, 4) IN IF ~openInterestQty.ok THEN Fail ELSE
    LET clearedVolume == ReadBytes(openInterestQty.rest, 4) IN IF ~clearedVolume.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(clearedVolume.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET mainFraction == ReadBytes(maxPriceVariation.rest, 1) IN IF ~mainFraction.ok THEN Fail ELSE
    LET subFraction == ReadBytes(mainFraction.rest, 1) IN IF ~subFraction.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(subFraction.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET priceQuoteMethod == ReadBytes(tradingReferenceDate.rest, 5) IN IF ~priceQuoteMethod.ok THEN Fail ELSE
    LET riskSet == ReadBytes(priceQuoteMethod.rest, 6) IN IF ~riskSet.ok THEN Fail ELSE
    LET marketSet == ReadBytes(riskSet.rest, 6) IN IF ~marketSet.ok THEN Fail ELSE
    LET instrumentGuid == ReadBytes(marketSet.rest, 8) IN IF ~instrumentGuid.ok THEN Fail ELSE
    LET financialInstrumentFullName == ReadBytes(instrumentGuid.rest, 35) IN IF ~financialInstrumentFullName.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups3(financialInstrumentFullName.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET feedTypesGroups == DecodeFeedTypesGroups3(eventsGroups.rest) IN IF ~feedTypesGroups.ok THEN Fail ELSE
    LET instAttribGroups == DecodeInstAttribGroups3(feedTypesGroups.rest) IN IF ~instAttribGroups.ok THEN Fail ELSE
    LET lotTypeRulesGroups == DecodeLotTypeRulesGroups3(instAttribGroups.rest) IN IF ~lotTypeRulesGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups(lotTypeRulesGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    Ok([ matchEventIndicator         |-> matchEventIndicator.value,
         totNumReportsOptional       |-> totNumReportsOptional.value,
         securityUpdateAction        |-> securityUpdateAction.value,
         lastUpdateTime              |-> lastUpdateTime.value,
         mdSecurityTradingStatus     |-> mdSecurityTradingStatus.value,
         applId                      |-> applId.value,
         marketSegmentId             |-> marketSegmentId.value,
         underlyingProductOptional   |-> underlyingProductOptional.value,
         securityExchange            |-> securityExchange.value,
         securityGroup               |-> securityGroup.value,
         asset                       |-> asset.value,
         symbol                      |-> symbol.value,
         securityId                  |-> securityId.value,
         securityType                |-> securityType.value,
         cfiCode                     |-> cfiCode.value,
         maturityMonthYear           |-> maturityMonthYear.value,
         currency                    |-> currency.value,
         securitySubType             |-> securitySubType.value,
         userDefinedInstrument       |-> userDefinedInstrument.value,
         matchAlgorithm              |-> matchAlgorithm.value,
         minTradeVol                 |-> minTradeVol.value,
         maxTradeVol                 |-> maxTradeVol.value,
         minPriceIncrementOptionalEx |-> minPriceIncrementOptionalEx.value,
         displayFactor               |-> displayFactor.value,
         priceDisplayFormat          |-> priceDisplayFormat.value,
         priceRatio                  |-> priceRatio.value,
         tickRule                    |-> tickRule.value,
         unitOfMeasure               |-> unitOfMeasure.value,
         tradingReferencePrice       |-> tradingReferencePrice.value,
         settlPriceType              |-> settlPriceType.value,
         openInterestQty             |-> openInterestQty.value,
         clearedVolume               |-> clearedVolume.value,
         highLimitPrice              |-> highLimitPrice.value,
         lowLimitPrice               |-> lowLimitPrice.value,
         maxPriceVariation           |-> maxPriceVariation.value,
         mainFraction                |-> mainFraction.value,
         subFraction                 |-> subFraction.value,
         tradingReferenceDate        |-> tradingReferenceDate.value,
         priceQuoteMethod            |-> priceQuoteMethod.value,
         riskSet                     |-> riskSet.value,
         marketSet                   |-> marketSet.value,
         instrumentGuid              |-> instrumentGuid.value,
         financialInstrumentFullName |-> financialInstrumentFullName.value,
         eventsGroups                |-> eventsGroups.value,
         feedTypesGroups             |-> feedTypesGroups.value,
         instAttribGroups            |-> instAttribGroups.value,
         lotTypeRulesGroups          |-> lotTypeRulesGroups.value,
         legsGroups                  |-> legsGroups.value ], legsGroups.rest)

ZeroMdInstrumentDefinitionSpread ==
    [ matchEventIndicator         |-> [i \in 1 .. 1 |-> 0],
      totNumReportsOptional       |-> [i \in 1 .. 4 |-> 0],
      securityUpdateAction        |-> [i \in 1 .. 1 |-> 0],
      lastUpdateTime              |-> [i \in 1 .. 8 |-> 0],
      mdSecurityTradingStatus     |-> [i \in 1 .. 1 |-> 0],
      applId                      |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 1 |-> 0],
      underlyingProductOptional   |-> [i \in 1 .. 1 |-> 0],
      securityExchange            |-> [i \in 1 .. 4 |-> 0],
      securityGroup               |-> [i \in 1 .. 6 |-> 0],
      asset                       |-> [i \in 1 .. 6 |-> 0],
      symbol                      |-> [i \in 1 .. 20 |-> 0],
      securityId                  |-> [i \in 1 .. 4 |-> 0],
      securityType                |-> [i \in 1 .. 6 |-> 0],
      cfiCode                     |-> [i \in 1 .. 6 |-> 0],
      maturityMonthYear           |-> ZeroMaturityMonthYear3,
      currency                    |-> [i \in 1 .. 3 |-> 0],
      securitySubType             |-> [i \in 1 .. 5 |-> 0],
      userDefinedInstrument       |-> [i \in 1 .. 1 |-> 0],
      matchAlgorithm              |-> [i \in 1 .. 1 |-> 0],
      minTradeVol                 |-> [i \in 1 .. 4 |-> 0],
      maxTradeVol                 |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementOptionalEx |-> [i \in 1 .. 8 |-> 0],
      displayFactor               |-> [i \in 1 .. 8 |-> 0],
      priceDisplayFormat          |-> [i \in 1 .. 1 |-> 0],
      priceRatio                  |-> [i \in 1 .. 8 |-> 0],
      tickRule                    |-> [i \in 1 .. 1 |-> 0],
      unitOfMeasure               |-> [i \in 1 .. 30 |-> 0],
      tradingReferencePrice       |-> [i \in 1 .. 8 |-> 0],
      settlPriceType              |-> [i \in 1 .. 1 |-> 0],
      openInterestQty             |-> [i \in 1 .. 4 |-> 0],
      clearedVolume               |-> [i \in 1 .. 4 |-> 0],
      highLimitPrice              |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice               |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation           |-> [i \in 1 .. 8 |-> 0],
      mainFraction                |-> [i \in 1 .. 1 |-> 0],
      subFraction                 |-> [i \in 1 .. 1 |-> 0],
      tradingReferenceDate        |-> [i \in 1 .. 2 |-> 0],
      priceQuoteMethod            |-> [i \in 1 .. 5 |-> 0],
      riskSet                     |-> [i \in 1 .. 6 |-> 0],
      marketSet                   |-> [i \in 1 .. 6 |-> 0],
      instrumentGuid              |-> [i \in 1 .. 8 |-> 0],
      financialInstrumentFullName |-> [i \in 1 .. 35 |-> 0],
      eventsGroups                |-> ZeroEventsGroups3,
      feedTypesGroups             |-> ZeroFeedTypesGroups3,
      instAttribGroups            |-> ZeroInstAttribGroups3,
      lotTypeRulesGroups          |-> ZeroLotTypeRulesGroups3,
      legsGroups                  |-> ZeroLegsGroups ]

(* Md Instrument Definition Spread at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionSpread ==
    { ZeroMdInstrumentDefinitionSpread }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.totNumReportsOptional = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.underlyingProductOptional = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear3 }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.securitySubType = one] : one \in Sample(5) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.userDefinedInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.maxTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.minPriceIncrementOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.displayFactor = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.priceDisplayFormat = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.priceRatio = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.tickRule = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.tradingReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.settlPriceType = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.openInterestQty = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.clearedVolume = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.mainFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.subFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.priceQuoteMethod = one] : one \in Sample(5) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.riskSet = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.marketSet = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.instrumentGuid = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.financialInstrumentFullName = one] : one \in Sample(35) }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups3 }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.feedTypesGroups = one] : one \in CheckedFeedTypesGroups3 }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.instAttribGroups = one] : one \in CheckedInstAttribGroups3 }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.lotTypeRulesGroups = one] : one \in CheckedLotTypeRulesGroups3 }
        \cup { [ZeroMdInstrumentDefinitionSpread EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup4 ==
    [ eventType : Sample(1),
      eventTime : Sample(8) ]

EncodeEventsGroup4(message) ==
    message.eventType
        \o message.eventTime

DecodeEventsGroup4(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventType.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventType |-> eventType.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroEventsGroup4 ==
    [ eventType |-> [i \in 1 .. 1 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup4 ==
    { ZeroEventsGroup4 }
        \cup { [ZeroEventsGroup4 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup4 EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroup4List(_)
EncodeEventsGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup4(Head(messages)) \o EncodeEventsGroup4List(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroup4List(_, _)
ReadEventsGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup4 == { ZeroEventsGroup4 }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups4 ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup4) ]

EncodeEventsGroups4(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroup4List(message.eventsGroup)

DecodeEventsGroups4(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroup4List(numInGroup.rest, numInGroup.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups4 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups4 ==
    { ZeroEventsGroups4 }
        \cup { [ZeroEventsGroups4 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups4 EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup4) }

(***************************************************************************)
(* Feed Types Group: 4 bytes                                               *)
(***************************************************************************)

FeedTypesGroup4 ==
    [ mdFeedType  : Sample(3),
      marketDepth : Sample(1) ]

EncodeFeedTypesGroup4(message) ==
    message.mdFeedType
        \o message.marketDepth

DecodeFeedTypesGroup4(bytes) ==
    LET mdFeedType == ReadBytes(bytes, 3) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType.rest, 1) IN IF ~marketDepth.ok THEN Fail ELSE
    Ok([ mdFeedType  |-> mdFeedType.value,
         marketDepth |-> marketDepth.value ], marketDepth.rest)

ZeroFeedTypesGroup4 ==
    [ mdFeedType  |-> [i \in 1 .. 3 |-> 0],
      marketDepth |-> [i \in 1 .. 1 |-> 0] ]

(* Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroup4 ==
    { ZeroFeedTypesGroup4 }
        \cup { [ZeroFeedTypesGroup4 EXCEPT !.mdFeedType = one] : one \in Sample(3) }
        \cup { [ZeroFeedTypesGroup4 EXCEPT !.marketDepth = one] : one \in Sample(1) }

(* A run of Feed Types Group, written one after another *)
RECURSIVE EncodeFeedTypesGroup4List(_)
EncodeFeedTypesGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFeedTypesGroup4(Head(messages)) \o EncodeFeedTypesGroup4List(Tail(messages))

(* As many Feed Types Group as the field that counts them says *)
RECURSIVE ReadFeedTypesGroup4List(_, _)
ReadFeedTypesGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFeedTypesGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFeedTypesGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Feed Types Group of each kind, for the lists that carry them *)
OneFeedTypesGroup4 == { ZeroFeedTypesGroup4 }

(***************************************************************************)
(* Feed Types Groups                                                       *)
(***************************************************************************)

FeedTypesGroups4 ==
    [ blockLength    : Sample(2),
      feedTypesGroup : SampleLists(OneFeedTypesGroup4) ]

EncodeFeedTypesGroups4(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.feedTypesGroup), 1)
        \o EncodeFeedTypesGroup4List(message.feedTypesGroup)

DecodeFeedTypesGroups4(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET feedTypesGroup == ReadFeedTypesGroup4List(numInGroup.rest, numInGroup.value) IN IF ~feedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         feedTypesGroup |-> feedTypesGroup.value ], feedTypesGroup.rest)

ZeroFeedTypesGroups4 ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      feedTypesGroup |-> << >> ]

(* Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroups4 ==
    { ZeroFeedTypesGroups4 }
        \cup { [ZeroFeedTypesGroups4 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFeedTypesGroups4 EXCEPT !.feedTypesGroup = one] : one \in SampleLists(OneFeedTypesGroup4) }

(***************************************************************************)
(* Inst Attrib Group: 4 bytes                                              *)
(***************************************************************************)

InstAttribGroup4 ==
    [ instAttribValue : Sample(4) ]

EncodeInstAttribGroup4(message) ==
    message.instAttribValue

DecodeInstAttribGroup4(bytes) ==
    LET instAttribValue == ReadBytes(bytes, 4) IN IF ~instAttribValue.ok THEN Fail ELSE
    Ok([ instAttribValue |-> instAttribValue.value ], instAttribValue.rest)

ZeroInstAttribGroup4 ==
    [ instAttribValue |-> [i \in 1 .. 4 |-> 0] ]

(* Inst Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroup4 ==
    { ZeroInstAttribGroup4 }
        \cup { [ZeroInstAttribGroup4 EXCEPT !.instAttribValue = one] : one \in Sample(4) }

(* A run of Inst Attrib Group, written one after another *)
RECURSIVE EncodeInstAttribGroup4List(_)
EncodeInstAttribGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstAttribGroup4(Head(messages)) \o EncodeInstAttribGroup4List(Tail(messages))

(* As many Inst Attrib Group as the field that counts them says *)
RECURSIVE ReadInstAttribGroup4List(_, _)
ReadInstAttribGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstAttribGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstAttribGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Inst Attrib Group of each kind, for the lists that carry them *)
OneInstAttribGroup4 == { ZeroInstAttribGroup4 }

(***************************************************************************)
(* Inst Attrib Groups                                                      *)
(***************************************************************************)

InstAttribGroups4 ==
    [ blockLength     : Sample(2),
      instAttribGroup : SampleLists(OneInstAttribGroup4) ]

EncodeInstAttribGroups4(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instAttribGroup), 1)
        \o EncodeInstAttribGroup4List(message.instAttribGroup)

DecodeInstAttribGroups4(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instAttribGroup == ReadInstAttribGroup4List(numInGroup.rest, numInGroup.value) IN IF ~instAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         instAttribGroup |-> instAttribGroup.value ], instAttribGroup.rest)

ZeroInstAttribGroups4 ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      instAttribGroup |-> << >> ]

(* Inst Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroups4 ==
    { ZeroInstAttribGroups4 }
        \cup { [ZeroInstAttribGroups4 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstAttribGroups4 EXCEPT !.instAttribGroup = one] : one \in SampleLists(OneInstAttribGroup4) }

(***************************************************************************)
(* Lot Type Rules Group: 5 bytes                                           *)
(***************************************************************************)

LotTypeRulesGroup4 ==
    [ lotType    : Sample(1),
      minLotSize : Sample(4) ]

EncodeLotTypeRulesGroup4(message) ==
    message.lotType
        \o message.minLotSize

DecodeLotTypeRulesGroup4(bytes) ==
    LET lotType == ReadBytes(bytes, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET minLotSize == ReadBytes(lotType.rest, 4) IN IF ~minLotSize.ok THEN Fail ELSE
    Ok([ lotType    |-> lotType.value,
         minLotSize |-> minLotSize.value ], minLotSize.rest)

ZeroLotTypeRulesGroup4 ==
    [ lotType    |-> [i \in 1 .. 1 |-> 0],
      minLotSize |-> [i \in 1 .. 4 |-> 0] ]

(* Lot Type Rules Group at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroup4 ==
    { ZeroLotTypeRulesGroup4 }
        \cup { [ZeroLotTypeRulesGroup4 EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroLotTypeRulesGroup4 EXCEPT !.minLotSize = one] : one \in Sample(4) }

(* A run of Lot Type Rules Group, written one after another *)
RECURSIVE EncodeLotTypeRulesGroup4List(_)
EncodeLotTypeRulesGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLotTypeRulesGroup4(Head(messages)) \o EncodeLotTypeRulesGroup4List(Tail(messages))

(* As many Lot Type Rules Group as the field that counts them says *)
RECURSIVE ReadLotTypeRulesGroup4List(_, _)
ReadLotTypeRulesGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLotTypeRulesGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLotTypeRulesGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Lot Type Rules Group of each kind, for the lists that carry them *)
OneLotTypeRulesGroup4 == { ZeroLotTypeRulesGroup4 }

(***************************************************************************)
(* Lot Type Rules Groups                                                   *)
(***************************************************************************)

LotTypeRulesGroups4 ==
    [ blockLength       : Sample(2),
      lotTypeRulesGroup : SampleLists(OneLotTypeRulesGroup4) ]

EncodeLotTypeRulesGroups4(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.lotTypeRulesGroup), 1)
        \o EncodeLotTypeRulesGroup4List(message.lotTypeRulesGroup)

DecodeLotTypeRulesGroups4(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET lotTypeRulesGroup == ReadLotTypeRulesGroup4List(numInGroup.rest, numInGroup.value) IN IF ~lotTypeRulesGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         lotTypeRulesGroup |-> lotTypeRulesGroup.value ], lotTypeRulesGroup.rest)

ZeroLotTypeRulesGroups4 ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      lotTypeRulesGroup |-> << >> ]

(* Lot Type Rules Groups at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroups4 ==
    { ZeroLotTypeRulesGroups4 }
        \cup { [ZeroLotTypeRulesGroups4 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLotTypeRulesGroups4 EXCEPT !.lotTypeRulesGroup = one] : one \in SampleLists(OneLotTypeRulesGroup4) }

(***************************************************************************)
(* Md Instrument Definition Fixed Income                                   *)
(***************************************************************************)

MdInstrumentDefinitionFixedIncome ==
    [ matchEventIndicator         : Sample(1),
      totNumReportsOptional       : Sample(4),
      securityUpdateAction        : Sample(1),
      lastUpdateTime              : Sample(8),
      mdSecurityTradingStatus     : Sample(1),
      applId                      : Sample(2),
      marketSegmentId             : Sample(1),
      underlyingProduct           : Sample(1),
      securityExchange            : Sample(4),
      securityGroup               : Sample(6),
      asset                       : Sample(6),
      symbol                      : Sample(20),
      securityId                  : Sample(4),
      securityType                : Sample(6),
      cfiCode                     : Sample(6),
      currency                    : Sample(3),
      settlCurrency               : Sample(3),
      matchAlgorithm              : Sample(1),
      minTradeVol                 : Sample(4),
      maxTradeVol                 : Sample(4),
      minPriceIncrementOptionalEx : Sample(8),
      displayFactor               : Sample(8),
      mainFraction                : Sample(1),
      subFraction                 : Sample(1),
      priceDisplayFormat          : Sample(1),
      unitOfMeasure               : Sample(30),
      unitOfMeasureQty            : Sample(8),
      tradingReferencePrice       : Sample(8),
      tradingReferenceDate        : Sample(2),
      highLimitPrice              : Sample(8),
      lowLimitPrice               : Sample(8),
      maxPriceVariation           : Sample(8),
      minPriceIncrementAmount     : Sample(8),
      issueDate                   : Sample(2),
      datedDate                   : Sample(2),
      maturityDate                : Sample(2),
      couponRate                  : Sample(8),
      parValue                    : Sample(8),
      couponFrequencyUnit         : Sample(3),
      couponFrequencyPeriod       : Sample(2),
      couponDayCount              : Sample(20),
      countryOfIssue              : Sample(2),
      issuer                      : Sample(25),
      financialInstrumentFullName : Sample(35),
      securityAltId               : Sample(12),
      securityAltIdSource         : Sample(1),
      priceQuoteMethod            : Sample(5),
      partyRoleClearingOrg        : Sample(5),
      userDefinedInstrument       : Sample(1),
      riskSet                     : Sample(6),
      marketSet                   : Sample(6),
      instrumentGuid              : Sample(8),
      eventsGroups                : EventsGroups4,
      feedTypesGroups             : FeedTypesGroups4,
      instAttribGroups            : InstAttribGroups4,
      lotTypeRulesGroups          : LotTypeRulesGroups4 ]

EncodeMdInstrumentDefinitionFixedIncome(message) ==
    message.matchEventIndicator
        \o message.totNumReportsOptional
        \o message.securityUpdateAction
        \o message.lastUpdateTime
        \o message.mdSecurityTradingStatus
        \o message.applId
        \o message.marketSegmentId
        \o message.underlyingProduct
        \o message.securityExchange
        \o message.securityGroup
        \o message.asset
        \o message.symbol
        \o message.securityId
        \o message.securityType
        \o message.cfiCode
        \o message.currency
        \o message.settlCurrency
        \o message.matchAlgorithm
        \o message.minTradeVol
        \o message.maxTradeVol
        \o message.minPriceIncrementOptionalEx
        \o message.displayFactor
        \o message.mainFraction
        \o message.subFraction
        \o message.priceDisplayFormat
        \o message.unitOfMeasure
        \o message.unitOfMeasureQty
        \o message.tradingReferencePrice
        \o message.tradingReferenceDate
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o message.minPriceIncrementAmount
        \o message.issueDate
        \o message.datedDate
        \o message.maturityDate
        \o message.couponRate
        \o message.parValue
        \o message.couponFrequencyUnit
        \o message.couponFrequencyPeriod
        \o message.couponDayCount
        \o message.countryOfIssue
        \o message.issuer
        \o message.financialInstrumentFullName
        \o message.securityAltId
        \o message.securityAltIdSource
        \o message.priceQuoteMethod
        \o message.partyRoleClearingOrg
        \o message.userDefinedInstrument
        \o message.riskSet
        \o message.marketSet
        \o message.instrumentGuid
        \o EncodeEventsGroups4(message.eventsGroups)
        \o EncodeFeedTypesGroups4(message.feedTypesGroups)
        \o EncodeInstAttribGroups4(message.instAttribGroups)
        \o EncodeLotTypeRulesGroups4(message.lotTypeRulesGroups)

DecodeMdInstrumentDefinitionFixedIncome(bytes) ==
    LET matchEventIndicator == ReadBytes(bytes, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET totNumReportsOptional == ReadBytes(matchEventIndicator.rest, 4) IN IF ~totNumReportsOptional.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(totNumReportsOptional.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityUpdateAction.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(lastUpdateTime.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET applId == ReadBytes(mdSecurityTradingStatus.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(applId.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET underlyingProduct == ReadBytes(marketSegmentId.rest, 1) IN IF ~underlyingProduct.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(underlyingProduct.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityExchange.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET asset == ReadBytes(securityGroup.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET symbol == ReadBytes(asset.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityId.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(securityType.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET currency == ReadBytes(cfiCode.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(currency.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(settlCurrency.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(minTradeVol.rest, 4) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET minPriceIncrementOptionalEx == ReadBytes(maxTradeVol.rest, 8) IN IF ~minPriceIncrementOptionalEx.ok THEN Fail ELSE
    LET displayFactor == ReadBytes(minPriceIncrementOptionalEx.rest, 8) IN IF ~displayFactor.ok THEN Fail ELSE
    LET mainFraction == ReadBytes(displayFactor.rest, 1) IN IF ~mainFraction.ok THEN Fail ELSE
    LET subFraction == ReadBytes(mainFraction.rest, 1) IN IF ~subFraction.ok THEN Fail ELSE
    LET priceDisplayFormat == ReadBytes(subFraction.rest, 1) IN IF ~priceDisplayFormat.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(priceDisplayFormat.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQty == ReadBytes(unitOfMeasure.rest, 8) IN IF ~unitOfMeasureQty.ok THEN Fail ELSE
    LET tradingReferencePrice == ReadBytes(unitOfMeasureQty.rest, 8) IN IF ~tradingReferencePrice.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(tradingReferencePrice.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(tradingReferenceDate.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET minPriceIncrementAmount == ReadBytes(maxPriceVariation.rest, 8) IN IF ~minPriceIncrementAmount.ok THEN Fail ELSE
    LET issueDate == ReadBytes(minPriceIncrementAmount.rest, 2) IN IF ~issueDate.ok THEN Fail ELSE
    LET datedDate == ReadBytes(issueDate.rest, 2) IN IF ~datedDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(datedDate.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET couponRate == ReadBytes(maturityDate.rest, 8) IN IF ~couponRate.ok THEN Fail ELSE
    LET parValue == ReadBytes(couponRate.rest, 8) IN IF ~parValue.ok THEN Fail ELSE
    LET couponFrequencyUnit == ReadBytes(parValue.rest, 3) IN IF ~couponFrequencyUnit.ok THEN Fail ELSE
    LET couponFrequencyPeriod == ReadBytes(couponFrequencyUnit.rest, 2) IN IF ~couponFrequencyPeriod.ok THEN Fail ELSE
    LET couponDayCount == ReadBytes(couponFrequencyPeriod.rest, 20) IN IF ~couponDayCount.ok THEN Fail ELSE
    LET countryOfIssue == ReadBytes(couponDayCount.rest, 2) IN IF ~countryOfIssue.ok THEN Fail ELSE
    LET issuer == ReadBytes(countryOfIssue.rest, 25) IN IF ~issuer.ok THEN Fail ELSE
    LET financialInstrumentFullName == ReadBytes(issuer.rest, 35) IN IF ~financialInstrumentFullName.ok THEN Fail ELSE
    LET securityAltId == ReadBytes(financialInstrumentFullName.rest, 12) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    LET priceQuoteMethod == ReadBytes(securityAltIdSource.rest, 5) IN IF ~priceQuoteMethod.ok THEN Fail ELSE
    LET partyRoleClearingOrg == ReadBytes(priceQuoteMethod.rest, 5) IN IF ~partyRoleClearingOrg.ok THEN Fail ELSE
    LET userDefinedInstrument == ReadBytes(partyRoleClearingOrg.rest, 1) IN IF ~userDefinedInstrument.ok THEN Fail ELSE
    LET riskSet == ReadBytes(userDefinedInstrument.rest, 6) IN IF ~riskSet.ok THEN Fail ELSE
    LET marketSet == ReadBytes(riskSet.rest, 6) IN IF ~marketSet.ok THEN Fail ELSE
    LET instrumentGuid == ReadBytes(marketSet.rest, 8) IN IF ~instrumentGuid.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups4(instrumentGuid.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET feedTypesGroups == DecodeFeedTypesGroups4(eventsGroups.rest) IN IF ~feedTypesGroups.ok THEN Fail ELSE
    LET instAttribGroups == DecodeInstAttribGroups4(feedTypesGroups.rest) IN IF ~instAttribGroups.ok THEN Fail ELSE
    LET lotTypeRulesGroups == DecodeLotTypeRulesGroups4(instAttribGroups.rest) IN IF ~lotTypeRulesGroups.ok THEN Fail ELSE
    Ok([ matchEventIndicator         |-> matchEventIndicator.value,
         totNumReportsOptional       |-> totNumReportsOptional.value,
         securityUpdateAction        |-> securityUpdateAction.value,
         lastUpdateTime              |-> lastUpdateTime.value,
         mdSecurityTradingStatus     |-> mdSecurityTradingStatus.value,
         applId                      |-> applId.value,
         marketSegmentId             |-> marketSegmentId.value,
         underlyingProduct           |-> underlyingProduct.value,
         securityExchange            |-> securityExchange.value,
         securityGroup               |-> securityGroup.value,
         asset                       |-> asset.value,
         symbol                      |-> symbol.value,
         securityId                  |-> securityId.value,
         securityType                |-> securityType.value,
         cfiCode                     |-> cfiCode.value,
         currency                    |-> currency.value,
         settlCurrency               |-> settlCurrency.value,
         matchAlgorithm              |-> matchAlgorithm.value,
         minTradeVol                 |-> minTradeVol.value,
         maxTradeVol                 |-> maxTradeVol.value,
         minPriceIncrementOptionalEx |-> minPriceIncrementOptionalEx.value,
         displayFactor               |-> displayFactor.value,
         mainFraction                |-> mainFraction.value,
         subFraction                 |-> subFraction.value,
         priceDisplayFormat          |-> priceDisplayFormat.value,
         unitOfMeasure               |-> unitOfMeasure.value,
         unitOfMeasureQty            |-> unitOfMeasureQty.value,
         tradingReferencePrice       |-> tradingReferencePrice.value,
         tradingReferenceDate        |-> tradingReferenceDate.value,
         highLimitPrice              |-> highLimitPrice.value,
         lowLimitPrice               |-> lowLimitPrice.value,
         maxPriceVariation           |-> maxPriceVariation.value,
         minPriceIncrementAmount     |-> minPriceIncrementAmount.value,
         issueDate                   |-> issueDate.value,
         datedDate                   |-> datedDate.value,
         maturityDate                |-> maturityDate.value,
         couponRate                  |-> couponRate.value,
         parValue                    |-> parValue.value,
         couponFrequencyUnit         |-> couponFrequencyUnit.value,
         couponFrequencyPeriod       |-> couponFrequencyPeriod.value,
         couponDayCount              |-> couponDayCount.value,
         countryOfIssue              |-> countryOfIssue.value,
         issuer                      |-> issuer.value,
         financialInstrumentFullName |-> financialInstrumentFullName.value,
         securityAltId               |-> securityAltId.value,
         securityAltIdSource         |-> securityAltIdSource.value,
         priceQuoteMethod            |-> priceQuoteMethod.value,
         partyRoleClearingOrg        |-> partyRoleClearingOrg.value,
         userDefinedInstrument       |-> userDefinedInstrument.value,
         riskSet                     |-> riskSet.value,
         marketSet                   |-> marketSet.value,
         instrumentGuid              |-> instrumentGuid.value,
         eventsGroups                |-> eventsGroups.value,
         feedTypesGroups             |-> feedTypesGroups.value,
         instAttribGroups            |-> instAttribGroups.value,
         lotTypeRulesGroups          |-> lotTypeRulesGroups.value ], lotTypeRulesGroups.rest)

ZeroMdInstrumentDefinitionFixedIncome ==
    [ matchEventIndicator         |-> [i \in 1 .. 1 |-> 0],
      totNumReportsOptional       |-> [i \in 1 .. 4 |-> 0],
      securityUpdateAction        |-> [i \in 1 .. 1 |-> 0],
      lastUpdateTime              |-> [i \in 1 .. 8 |-> 0],
      mdSecurityTradingStatus     |-> [i \in 1 .. 1 |-> 0],
      applId                      |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 1 |-> 0],
      underlyingProduct           |-> [i \in 1 .. 1 |-> 0],
      securityExchange            |-> [i \in 1 .. 4 |-> 0],
      securityGroup               |-> [i \in 1 .. 6 |-> 0],
      asset                       |-> [i \in 1 .. 6 |-> 0],
      symbol                      |-> [i \in 1 .. 20 |-> 0],
      securityId                  |-> [i \in 1 .. 4 |-> 0],
      securityType                |-> [i \in 1 .. 6 |-> 0],
      cfiCode                     |-> [i \in 1 .. 6 |-> 0],
      currency                    |-> [i \in 1 .. 3 |-> 0],
      settlCurrency               |-> [i \in 1 .. 3 |-> 0],
      matchAlgorithm              |-> [i \in 1 .. 1 |-> 0],
      minTradeVol                 |-> [i \in 1 .. 4 |-> 0],
      maxTradeVol                 |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementOptionalEx |-> [i \in 1 .. 8 |-> 0],
      displayFactor               |-> [i \in 1 .. 8 |-> 0],
      mainFraction                |-> [i \in 1 .. 1 |-> 0],
      subFraction                 |-> [i \in 1 .. 1 |-> 0],
      priceDisplayFormat          |-> [i \in 1 .. 1 |-> 0],
      unitOfMeasure               |-> [i \in 1 .. 30 |-> 0],
      unitOfMeasureQty            |-> [i \in 1 .. 8 |-> 0],
      tradingReferencePrice       |-> [i \in 1 .. 8 |-> 0],
      tradingReferenceDate        |-> [i \in 1 .. 2 |-> 0],
      highLimitPrice              |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice               |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation           |-> [i \in 1 .. 8 |-> 0],
      minPriceIncrementAmount     |-> [i \in 1 .. 8 |-> 0],
      issueDate                   |-> [i \in 1 .. 2 |-> 0],
      datedDate                   |-> [i \in 1 .. 2 |-> 0],
      maturityDate                |-> [i \in 1 .. 2 |-> 0],
      couponRate                  |-> [i \in 1 .. 8 |-> 0],
      parValue                    |-> [i \in 1 .. 8 |-> 0],
      couponFrequencyUnit         |-> [i \in 1 .. 3 |-> 0],
      couponFrequencyPeriod       |-> [i \in 1 .. 2 |-> 0],
      couponDayCount              |-> [i \in 1 .. 20 |-> 0],
      countryOfIssue              |-> [i \in 1 .. 2 |-> 0],
      issuer                      |-> [i \in 1 .. 25 |-> 0],
      financialInstrumentFullName |-> [i \in 1 .. 35 |-> 0],
      securityAltId               |-> [i \in 1 .. 12 |-> 0],
      securityAltIdSource         |-> [i \in 1 .. 1 |-> 0],
      priceQuoteMethod            |-> [i \in 1 .. 5 |-> 0],
      partyRoleClearingOrg        |-> [i \in 1 .. 5 |-> 0],
      userDefinedInstrument       |-> [i \in 1 .. 1 |-> 0],
      riskSet                     |-> [i \in 1 .. 6 |-> 0],
      marketSet                   |-> [i \in 1 .. 6 |-> 0],
      instrumentGuid              |-> [i \in 1 .. 8 |-> 0],
      eventsGroups                |-> ZeroEventsGroups4,
      feedTypesGroups             |-> ZeroFeedTypesGroups4,
      instAttribGroups            |-> ZeroInstAttribGroups4,
      lotTypeRulesGroups          |-> ZeroLotTypeRulesGroups4 ]

(* Md Instrument Definition Fixed Income at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionFixedIncome ==
    { ZeroMdInstrumentDefinitionFixedIncome }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.totNumReportsOptional = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.underlyingProduct = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.maxTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.minPriceIncrementOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.displayFactor = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.mainFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.subFraction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.priceDisplayFormat = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.unitOfMeasureQty = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.tradingReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.minPriceIncrementAmount = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.issueDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.datedDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.couponRate = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.parValue = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.couponFrequencyUnit = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.couponFrequencyPeriod = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.couponDayCount = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.countryOfIssue = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.issuer = one] : one \in Sample(25) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.financialInstrumentFullName = one] : one \in Sample(35) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.securityAltId = one] : one \in Sample(12) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.priceQuoteMethod = one] : one \in Sample(5) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.partyRoleClearingOrg = one] : one \in Sample(5) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.userDefinedInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.riskSet = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.marketSet = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.instrumentGuid = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups4 }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.feedTypesGroups = one] : one \in CheckedFeedTypesGroups4 }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.instAttribGroups = one] : one \in CheckedInstAttribGroups4 }
        \cup { [ZeroMdInstrumentDefinitionFixedIncome EXCEPT !.lotTypeRulesGroups = one] : one \in CheckedLotTypeRulesGroups4 }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup5 ==
    [ eventType : Sample(1),
      eventTime : Sample(8) ]

EncodeEventsGroup5(message) ==
    message.eventType
        \o message.eventTime

DecodeEventsGroup5(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventType.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventType |-> eventType.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroEventsGroup5 ==
    [ eventType |-> [i \in 1 .. 1 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup5 ==
    { ZeroEventsGroup5 }
        \cup { [ZeroEventsGroup5 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup5 EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroup5List(_)
EncodeEventsGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup5(Head(messages)) \o EncodeEventsGroup5List(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroup5List(_, _)
ReadEventsGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup5 == { ZeroEventsGroup5 }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups5 ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup5) ]

EncodeEventsGroups5(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroup5List(message.eventsGroup)

DecodeEventsGroups5(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroup5List(numInGroup.rest, numInGroup.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups5 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups5 ==
    { ZeroEventsGroups5 }
        \cup { [ZeroEventsGroups5 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups5 EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup5) }

(***************************************************************************)
(* Feed Types Group: 4 bytes                                               *)
(***************************************************************************)

FeedTypesGroup5 ==
    [ mdFeedType  : Sample(3),
      marketDepth : Sample(1) ]

EncodeFeedTypesGroup5(message) ==
    message.mdFeedType
        \o message.marketDepth

DecodeFeedTypesGroup5(bytes) ==
    LET mdFeedType == ReadBytes(bytes, 3) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType.rest, 1) IN IF ~marketDepth.ok THEN Fail ELSE
    Ok([ mdFeedType  |-> mdFeedType.value,
         marketDepth |-> marketDepth.value ], marketDepth.rest)

ZeroFeedTypesGroup5 ==
    [ mdFeedType  |-> [i \in 1 .. 3 |-> 0],
      marketDepth |-> [i \in 1 .. 1 |-> 0] ]

(* Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroup5 ==
    { ZeroFeedTypesGroup5 }
        \cup { [ZeroFeedTypesGroup5 EXCEPT !.mdFeedType = one] : one \in Sample(3) }
        \cup { [ZeroFeedTypesGroup5 EXCEPT !.marketDepth = one] : one \in Sample(1) }

(* A run of Feed Types Group, written one after another *)
RECURSIVE EncodeFeedTypesGroup5List(_)
EncodeFeedTypesGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFeedTypesGroup5(Head(messages)) \o EncodeFeedTypesGroup5List(Tail(messages))

(* As many Feed Types Group as the field that counts them says *)
RECURSIVE ReadFeedTypesGroup5List(_, _)
ReadFeedTypesGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFeedTypesGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFeedTypesGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Feed Types Group of each kind, for the lists that carry them *)
OneFeedTypesGroup5 == { ZeroFeedTypesGroup5 }

(***************************************************************************)
(* Feed Types Groups                                                       *)
(***************************************************************************)

FeedTypesGroups5 ==
    [ blockLength    : Sample(2),
      feedTypesGroup : SampleLists(OneFeedTypesGroup5) ]

EncodeFeedTypesGroups5(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.feedTypesGroup), 1)
        \o EncodeFeedTypesGroup5List(message.feedTypesGroup)

DecodeFeedTypesGroups5(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET feedTypesGroup == ReadFeedTypesGroup5List(numInGroup.rest, numInGroup.value) IN IF ~feedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         feedTypesGroup |-> feedTypesGroup.value ], feedTypesGroup.rest)

ZeroFeedTypesGroups5 ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      feedTypesGroup |-> << >> ]

(* Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroups5 ==
    { ZeroFeedTypesGroups5 }
        \cup { [ZeroFeedTypesGroups5 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFeedTypesGroups5 EXCEPT !.feedTypesGroup = one] : one \in SampleLists(OneFeedTypesGroup5) }

(***************************************************************************)
(* Inst Attrib Group: 4 bytes                                              *)
(***************************************************************************)

InstAttribGroup5 ==
    [ instAttribValue : Sample(4) ]

EncodeInstAttribGroup5(message) ==
    message.instAttribValue

DecodeInstAttribGroup5(bytes) ==
    LET instAttribValue == ReadBytes(bytes, 4) IN IF ~instAttribValue.ok THEN Fail ELSE
    Ok([ instAttribValue |-> instAttribValue.value ], instAttribValue.rest)

ZeroInstAttribGroup5 ==
    [ instAttribValue |-> [i \in 1 .. 4 |-> 0] ]

(* Inst Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroup5 ==
    { ZeroInstAttribGroup5 }
        \cup { [ZeroInstAttribGroup5 EXCEPT !.instAttribValue = one] : one \in Sample(4) }

(* A run of Inst Attrib Group, written one after another *)
RECURSIVE EncodeInstAttribGroup5List(_)
EncodeInstAttribGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstAttribGroup5(Head(messages)) \o EncodeInstAttribGroup5List(Tail(messages))

(* As many Inst Attrib Group as the field that counts them says *)
RECURSIVE ReadInstAttribGroup5List(_, _)
ReadInstAttribGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstAttribGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstAttribGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Inst Attrib Group of each kind, for the lists that carry them *)
OneInstAttribGroup5 == { ZeroInstAttribGroup5 }

(***************************************************************************)
(* Inst Attrib Groups                                                      *)
(***************************************************************************)

InstAttribGroups5 ==
    [ blockLength     : Sample(2),
      instAttribGroup : SampleLists(OneInstAttribGroup5) ]

EncodeInstAttribGroups5(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instAttribGroup), 1)
        \o EncodeInstAttribGroup5List(message.instAttribGroup)

DecodeInstAttribGroups5(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instAttribGroup == ReadInstAttribGroup5List(numInGroup.rest, numInGroup.value) IN IF ~instAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         instAttribGroup |-> instAttribGroup.value ], instAttribGroup.rest)

ZeroInstAttribGroups5 ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      instAttribGroup |-> << >> ]

(* Inst Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroups5 ==
    { ZeroInstAttribGroups5 }
        \cup { [ZeroInstAttribGroups5 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstAttribGroups5 EXCEPT !.instAttribGroup = one] : one \in SampleLists(OneInstAttribGroup5) }

(***************************************************************************)
(* Lot Type Rules Group: 5 bytes                                           *)
(***************************************************************************)

LotTypeRulesGroup5 ==
    [ lotType    : Sample(1),
      minLotSize : Sample(4) ]

EncodeLotTypeRulesGroup5(message) ==
    message.lotType
        \o message.minLotSize

DecodeLotTypeRulesGroup5(bytes) ==
    LET lotType == ReadBytes(bytes, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET minLotSize == ReadBytes(lotType.rest, 4) IN IF ~minLotSize.ok THEN Fail ELSE
    Ok([ lotType    |-> lotType.value,
         minLotSize |-> minLotSize.value ], minLotSize.rest)

ZeroLotTypeRulesGroup5 ==
    [ lotType    |-> [i \in 1 .. 1 |-> 0],
      minLotSize |-> [i \in 1 .. 4 |-> 0] ]

(* Lot Type Rules Group at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroup5 ==
    { ZeroLotTypeRulesGroup5 }
        \cup { [ZeroLotTypeRulesGroup5 EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroLotTypeRulesGroup5 EXCEPT !.minLotSize = one] : one \in Sample(4) }

(* A run of Lot Type Rules Group, written one after another *)
RECURSIVE EncodeLotTypeRulesGroup5List(_)
EncodeLotTypeRulesGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLotTypeRulesGroup5(Head(messages)) \o EncodeLotTypeRulesGroup5List(Tail(messages))

(* As many Lot Type Rules Group as the field that counts them says *)
RECURSIVE ReadLotTypeRulesGroup5List(_, _)
ReadLotTypeRulesGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLotTypeRulesGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLotTypeRulesGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Lot Type Rules Group of each kind, for the lists that carry them *)
OneLotTypeRulesGroup5 == { ZeroLotTypeRulesGroup5 }

(***************************************************************************)
(* Lot Type Rules Groups                                                   *)
(***************************************************************************)

LotTypeRulesGroups5 ==
    [ blockLength       : Sample(2),
      lotTypeRulesGroup : SampleLists(OneLotTypeRulesGroup5) ]

EncodeLotTypeRulesGroups5(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.lotTypeRulesGroup), 1)
        \o EncodeLotTypeRulesGroup5List(message.lotTypeRulesGroup)

DecodeLotTypeRulesGroups5(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET lotTypeRulesGroup == ReadLotTypeRulesGroup5List(numInGroup.rest, numInGroup.value) IN IF ~lotTypeRulesGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         lotTypeRulesGroup |-> lotTypeRulesGroup.value ], lotTypeRulesGroup.rest)

ZeroLotTypeRulesGroups5 ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      lotTypeRulesGroup |-> << >> ]

(* Lot Type Rules Groups at zero, then each field in turn at the values it is checked at *)
CheckedLotTypeRulesGroups5 ==
    { ZeroLotTypeRulesGroups5 }
        \cup { [ZeroLotTypeRulesGroups5 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLotTypeRulesGroups5 EXCEPT !.lotTypeRulesGroup = one] : one \in SampleLists(OneLotTypeRulesGroup5) }

(***************************************************************************)
(* Repo Underlyings Group: 118 bytes                                       *)
(***************************************************************************)

RepoUnderlyingsGroup ==
    [ underlyingSymbol                      : Sample(20),
      underlyingSecurityIdOptional          : Sample(4),
      underlyingSecurityAltId               : Sample(12),
      underlyingSecurityAltIdSource         : Sample(1),
      underlyingFinancialInstrumentFullName : Sample(35),
      underlyingSecurityType                : Sample(6),
      underlyingCountryOfIssue              : Sample(2),
      underlyingIssuer                      : Sample(25),
      underlyingMaxLifeTime                 : Sample(1),
      underlyingMinDaysToMaturity           : Sample(2),
      underlyingInstrumentGuidOptional      : Sample(8),
      underlyingMaturityDate                : Sample(2) ]

EncodeRepoUnderlyingsGroup(message) ==
    message.underlyingSymbol
        \o message.underlyingSecurityIdOptional
        \o message.underlyingSecurityAltId
        \o message.underlyingSecurityAltIdSource
        \o message.underlyingFinancialInstrumentFullName
        \o message.underlyingSecurityType
        \o message.underlyingCountryOfIssue
        \o message.underlyingIssuer
        \o message.underlyingMaxLifeTime
        \o message.underlyingMinDaysToMaturity
        \o message.underlyingInstrumentGuidOptional
        \o message.underlyingMaturityDate

DecodeRepoUnderlyingsGroup(bytes) ==
    LET underlyingSymbol == ReadBytes(bytes, 20) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingSecurityIdOptional == ReadBytes(underlyingSymbol.rest, 4) IN IF ~underlyingSecurityIdOptional.ok THEN Fail ELSE
    LET underlyingSecurityAltId == ReadBytes(underlyingSecurityIdOptional.rest, 12) IN IF ~underlyingSecurityAltId.ok THEN Fail ELSE
    LET underlyingSecurityAltIdSource == ReadBytes(underlyingSecurityAltId.rest, 1) IN IF ~underlyingSecurityAltIdSource.ok THEN Fail ELSE
    LET underlyingFinancialInstrumentFullName == ReadBytes(underlyingSecurityAltIdSource.rest, 35) IN IF ~underlyingFinancialInstrumentFullName.ok THEN Fail ELSE
    LET underlyingSecurityType == ReadBytes(underlyingFinancialInstrumentFullName.rest, 6) IN IF ~underlyingSecurityType.ok THEN Fail ELSE
    LET underlyingCountryOfIssue == ReadBytes(underlyingSecurityType.rest, 2) IN IF ~underlyingCountryOfIssue.ok THEN Fail ELSE
    LET underlyingIssuer == ReadBytes(underlyingCountryOfIssue.rest, 25) IN IF ~underlyingIssuer.ok THEN Fail ELSE
    LET underlyingMaxLifeTime == ReadBytes(underlyingIssuer.rest, 1) IN IF ~underlyingMaxLifeTime.ok THEN Fail ELSE
    LET underlyingMinDaysToMaturity == ReadBytes(underlyingMaxLifeTime.rest, 2) IN IF ~underlyingMinDaysToMaturity.ok THEN Fail ELSE
    LET underlyingInstrumentGuidOptional == ReadBytes(underlyingMinDaysToMaturity.rest, 8) IN IF ~underlyingInstrumentGuidOptional.ok THEN Fail ELSE
    LET underlyingMaturityDate == ReadBytes(underlyingInstrumentGuidOptional.rest, 2) IN IF ~underlyingMaturityDate.ok THEN Fail ELSE
    Ok([ underlyingSymbol                      |-> underlyingSymbol.value,
         underlyingSecurityIdOptional          |-> underlyingSecurityIdOptional.value,
         underlyingSecurityAltId               |-> underlyingSecurityAltId.value,
         underlyingSecurityAltIdSource         |-> underlyingSecurityAltIdSource.value,
         underlyingFinancialInstrumentFullName |-> underlyingFinancialInstrumentFullName.value,
         underlyingSecurityType                |-> underlyingSecurityType.value,
         underlyingCountryOfIssue              |-> underlyingCountryOfIssue.value,
         underlyingIssuer                      |-> underlyingIssuer.value,
         underlyingMaxLifeTime                 |-> underlyingMaxLifeTime.value,
         underlyingMinDaysToMaturity           |-> underlyingMinDaysToMaturity.value,
         underlyingInstrumentGuidOptional      |-> underlyingInstrumentGuidOptional.value,
         underlyingMaturityDate                |-> underlyingMaturityDate.value ], underlyingMaturityDate.rest)

ZeroRepoUnderlyingsGroup ==
    [ underlyingSymbol                      |-> [i \in 1 .. 20 |-> 0],
      underlyingSecurityIdOptional          |-> [i \in 1 .. 4 |-> 0],
      underlyingSecurityAltId               |-> [i \in 1 .. 12 |-> 0],
      underlyingSecurityAltIdSource         |-> [i \in 1 .. 1 |-> 0],
      underlyingFinancialInstrumentFullName |-> [i \in 1 .. 35 |-> 0],
      underlyingSecurityType                |-> [i \in 1 .. 6 |-> 0],
      underlyingCountryOfIssue              |-> [i \in 1 .. 2 |-> 0],
      underlyingIssuer                      |-> [i \in 1 .. 25 |-> 0],
      underlyingMaxLifeTime                 |-> [i \in 1 .. 1 |-> 0],
      underlyingMinDaysToMaturity           |-> [i \in 1 .. 2 |-> 0],
      underlyingInstrumentGuidOptional      |-> [i \in 1 .. 8 |-> 0],
      underlyingMaturityDate                |-> [i \in 1 .. 2 |-> 0] ]

(* Repo Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedRepoUnderlyingsGroup ==
    { ZeroRepoUnderlyingsGroup }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(20) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingSecurityIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingSecurityAltId = one] : one \in Sample(12) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingSecurityAltIdSource = one] : one \in Sample(1) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingFinancialInstrumentFullName = one] : one \in Sample(35) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingSecurityType = one] : one \in Sample(6) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingCountryOfIssue = one] : one \in Sample(2) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingIssuer = one] : one \in Sample(25) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingMaxLifeTime = one] : one \in Sample(1) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingMinDaysToMaturity = one] : one \in Sample(2) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingInstrumentGuidOptional = one] : one \in Sample(8) }
        \cup { [ZeroRepoUnderlyingsGroup EXCEPT !.underlyingMaturityDate = one] : one \in Sample(2) }

(* A run of Repo Underlyings Group, written one after another *)
RECURSIVE EncodeRepoUnderlyingsGroupList(_)
EncodeRepoUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRepoUnderlyingsGroup(Head(messages)) \o EncodeRepoUnderlyingsGroupList(Tail(messages))

(* As many Repo Underlyings Group as the field that counts them says *)
RECURSIVE ReadRepoUnderlyingsGroupList(_, _)
ReadRepoUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRepoUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRepoUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Repo Underlyings Group of each kind, for the lists that carry them *)
OneRepoUnderlyingsGroup == { ZeroRepoUnderlyingsGroup }

(***************************************************************************)
(* Repo Underlyings Groups                                                 *)
(***************************************************************************)

RepoUnderlyingsGroups ==
    [ blockLength          : Sample(2),
      repoUnderlyingsGroup : SampleLists(OneRepoUnderlyingsGroup) ]

EncodeRepoUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.repoUnderlyingsGroup), 1)
        \o EncodeRepoUnderlyingsGroupList(message.repoUnderlyingsGroup)

DecodeRepoUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET repoUnderlyingsGroup == ReadRepoUnderlyingsGroupList(numInGroup.rest, numInGroup.value) IN IF ~repoUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength          |-> blockLength.value,
         repoUnderlyingsGroup |-> repoUnderlyingsGroup.value ], repoUnderlyingsGroup.rest)

ZeroRepoUnderlyingsGroups ==
    [ blockLength          |-> [i \in 1 .. 2 |-> 0],
      repoUnderlyingsGroup |-> << >> ]

(* Repo Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedRepoUnderlyingsGroups ==
    { ZeroRepoUnderlyingsGroups }
        \cup { [ZeroRepoUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRepoUnderlyingsGroups EXCEPT !.repoUnderlyingsGroup = one] : one \in SampleLists(OneRepoUnderlyingsGroup) }

(***************************************************************************)
(* Repo Related Instruments Group: 32 bytes                                *)
(***************************************************************************)

RepoRelatedInstrumentsGroup ==
    [ relatedSecurityId     : Sample(4),
      relatedSymbol         : Sample(20),
      relatedInstrumentGuid : Sample(8) ]

EncodeRepoRelatedInstrumentsGroup(message) ==
    message.relatedSecurityId
        \o message.relatedSymbol
        \o message.relatedInstrumentGuid

DecodeRepoRelatedInstrumentsGroup(bytes) ==
    LET relatedSecurityId == ReadBytes(bytes, 4) IN IF ~relatedSecurityId.ok THEN Fail ELSE
    LET relatedSymbol == ReadBytes(relatedSecurityId.rest, 20) IN IF ~relatedSymbol.ok THEN Fail ELSE
    LET relatedInstrumentGuid == ReadBytes(relatedSymbol.rest, 8) IN IF ~relatedInstrumentGuid.ok THEN Fail ELSE
    Ok([ relatedSecurityId     |-> relatedSecurityId.value,
         relatedSymbol         |-> relatedSymbol.value,
         relatedInstrumentGuid |-> relatedInstrumentGuid.value ], relatedInstrumentGuid.rest)

ZeroRepoRelatedInstrumentsGroup ==
    [ relatedSecurityId     |-> [i \in 1 .. 4 |-> 0],
      relatedSymbol         |-> [i \in 1 .. 20 |-> 0],
      relatedInstrumentGuid |-> [i \in 1 .. 8 |-> 0] ]

(* Repo Related Instruments Group at zero, then each field in turn at the values it is checked at *)
CheckedRepoRelatedInstrumentsGroup ==
    { ZeroRepoRelatedInstrumentsGroup }
        \cup { [ZeroRepoRelatedInstrumentsGroup EXCEPT !.relatedSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroRepoRelatedInstrumentsGroup EXCEPT !.relatedSymbol = one] : one \in Sample(20) }
        \cup { [ZeroRepoRelatedInstrumentsGroup EXCEPT !.relatedInstrumentGuid = one] : one \in Sample(8) }

(* A run of Repo Related Instruments Group, written one after another *)
RECURSIVE EncodeRepoRelatedInstrumentsGroupList(_)
EncodeRepoRelatedInstrumentsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRepoRelatedInstrumentsGroup(Head(messages)) \o EncodeRepoRelatedInstrumentsGroupList(Tail(messages))

(* As many Repo Related Instruments Group as the field that counts them says *)
RECURSIVE ReadRepoRelatedInstrumentsGroupList(_, _)
ReadRepoRelatedInstrumentsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRepoRelatedInstrumentsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRepoRelatedInstrumentsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Repo Related Instruments Group of each kind, for the lists that carry them *)
OneRepoRelatedInstrumentsGroup == { ZeroRepoRelatedInstrumentsGroup }

(***************************************************************************)
(* Repo Related Instruments Groups                                         *)
(***************************************************************************)

RepoRelatedInstrumentsGroups ==
    [ blockLength                 : Sample(2),
      repoRelatedInstrumentsGroup : SampleLists(OneRepoRelatedInstrumentsGroup) ]

EncodeRepoRelatedInstrumentsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.repoRelatedInstrumentsGroup), 1)
        \o EncodeRepoRelatedInstrumentsGroupList(message.repoRelatedInstrumentsGroup)

DecodeRepoRelatedInstrumentsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET repoRelatedInstrumentsGroup == ReadRepoRelatedInstrumentsGroupList(numInGroup.rest, numInGroup.value) IN IF ~repoRelatedInstrumentsGroup.ok THEN Fail ELSE
    Ok([ blockLength                 |-> blockLength.value,
         repoRelatedInstrumentsGroup |-> repoRelatedInstrumentsGroup.value ], repoRelatedInstrumentsGroup.rest)

ZeroRepoRelatedInstrumentsGroups ==
    [ blockLength                 |-> [i \in 1 .. 2 |-> 0],
      repoRelatedInstrumentsGroup |-> << >> ]

(* Repo Related Instruments Groups at zero, then each field in turn at the values it is checked at *)
CheckedRepoRelatedInstrumentsGroups ==
    { ZeroRepoRelatedInstrumentsGroups }
        \cup { [ZeroRepoRelatedInstrumentsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRepoRelatedInstrumentsGroups EXCEPT !.repoRelatedInstrumentsGroup = one] : one \in SampleLists(OneRepoRelatedInstrumentsGroup) }

(***************************************************************************)
(* Broken Dates Group: 16 bytes                                            *)
(***************************************************************************)

BrokenDatesGroup ==
    [ brokenDateGuid       : Sample(8),
      brokenDateSecurityId : Sample(4),
      brokenDateStart      : Sample(2),
      brokenDateEnd        : Sample(2) ]

EncodeBrokenDatesGroup(message) ==
    message.brokenDateGuid
        \o message.brokenDateSecurityId
        \o message.brokenDateStart
        \o message.brokenDateEnd

DecodeBrokenDatesGroup(bytes) ==
    LET brokenDateGuid == ReadBytes(bytes, 8) IN IF ~brokenDateGuid.ok THEN Fail ELSE
    LET brokenDateSecurityId == ReadBytes(brokenDateGuid.rest, 4) IN IF ~brokenDateSecurityId.ok THEN Fail ELSE
    LET brokenDateStart == ReadBytes(brokenDateSecurityId.rest, 2) IN IF ~brokenDateStart.ok THEN Fail ELSE
    LET brokenDateEnd == ReadBytes(brokenDateStart.rest, 2) IN IF ~brokenDateEnd.ok THEN Fail ELSE
    Ok([ brokenDateGuid       |-> brokenDateGuid.value,
         brokenDateSecurityId |-> brokenDateSecurityId.value,
         brokenDateStart      |-> brokenDateStart.value,
         brokenDateEnd        |-> brokenDateEnd.value ], brokenDateEnd.rest)

ZeroBrokenDatesGroup ==
    [ brokenDateGuid       |-> [i \in 1 .. 8 |-> 0],
      brokenDateSecurityId |-> [i \in 1 .. 4 |-> 0],
      brokenDateStart      |-> [i \in 1 .. 2 |-> 0],
      brokenDateEnd        |-> [i \in 1 .. 2 |-> 0] ]

(* Broken Dates Group at zero, then each field in turn at the values it is checked at *)
CheckedBrokenDatesGroup ==
    { ZeroBrokenDatesGroup }
        \cup { [ZeroBrokenDatesGroup EXCEPT !.brokenDateGuid = one] : one \in Sample(8) }
        \cup { [ZeroBrokenDatesGroup EXCEPT !.brokenDateSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroBrokenDatesGroup EXCEPT !.brokenDateStart = one] : one \in Sample(2) }
        \cup { [ZeroBrokenDatesGroup EXCEPT !.brokenDateEnd = one] : one \in Sample(2) }

(* A run of Broken Dates Group, written one after another *)
RECURSIVE EncodeBrokenDatesGroupList(_)
EncodeBrokenDatesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBrokenDatesGroup(Head(messages)) \o EncodeBrokenDatesGroupList(Tail(messages))

(* As many Broken Dates Group as the field that counts them says *)
RECURSIVE ReadBrokenDatesGroupList(_, _)
ReadBrokenDatesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBrokenDatesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBrokenDatesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Broken Dates Group of each kind, for the lists that carry them *)
OneBrokenDatesGroup == { ZeroBrokenDatesGroup }

(***************************************************************************)
(* Broken Dates Groups                                                     *)
(***************************************************************************)

BrokenDatesGroups ==
    [ blockLength      : Sample(2),
      brokenDatesGroup : SampleLists(OneBrokenDatesGroup) ]

EncodeBrokenDatesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.brokenDatesGroup), 1)
        \o EncodeBrokenDatesGroupList(message.brokenDatesGroup)

DecodeBrokenDatesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET brokenDatesGroup == ReadBrokenDatesGroupList(numInGroup.rest, numInGroup.value) IN IF ~brokenDatesGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         brokenDatesGroup |-> brokenDatesGroup.value ], brokenDatesGroup.rest)

ZeroBrokenDatesGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      brokenDatesGroup |-> << >> ]

(* Broken Dates Groups at zero, then each field in turn at the values it is checked at *)
CheckedBrokenDatesGroups ==
    { ZeroBrokenDatesGroups }
        \cup { [ZeroBrokenDatesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBrokenDatesGroups EXCEPT !.brokenDatesGroup = one] : one \in SampleLists(OneBrokenDatesGroup) }

(***************************************************************************)
(* Md Instrument Definition Repo                                           *)
(***************************************************************************)

MdInstrumentDefinitionRepo ==
    [ matchEventIndicator          : Sample(1),
      totNumReportsOptional        : Sample(4),
      securityUpdateAction         : Sample(1),
      lastUpdateTime               : Sample(8),
      mdSecurityTradingStatus      : Sample(1),
      applId                       : Sample(2),
      marketSegmentId              : Sample(1),
      underlyingProduct            : Sample(1),
      securityExchange             : Sample(4),
      securityGroup                : Sample(6),
      asset                        : Sample(6),
      symbol                       : Sample(20),
      securityId                   : Sample(4),
      securityType                 : Sample(6),
      cfiCode                      : Sample(6),
      currency                     : Sample(3),
      settlCurrency                : Sample(3),
      matchAlgorithm               : Sample(1),
      minTradeVol                  : Sample(4),
      maxTradeVol                  : Sample(4),
      minPriceIncrementEx          : Sample(8),
      displayFactor                : Sample(8),
      unitOfMeasure                : Sample(30),
      unitOfMeasureQty             : Sample(8),
      tradingReferencePrice        : Sample(8),
      tradingReferenceDate         : Sample(2),
      highLimitPrice               : Sample(8),
      lowLimitPrice                : Sample(8),
      maxPriceVariation            : Sample(8),
      financialInstrumentFullName  : Sample(35),
      partyRoleClearingOrg         : Sample(5),
      startDate                    : Sample(2),
      endDate                      : Sample(2),
      terminationType              : Sample(8),
      repoSubType                  : Sample(1),
      moneyOrPar                   : Sample(1),
      maxNoOfSubstitutions         : Sample(1),
      priceQuoteMethod             : Sample(5),
      userDefinedInstrument        : Sample(1),
      riskSet                      : Sample(6),
      marketSet                    : Sample(6),
      instrumentGuid               : Sample(8),
      termCode                     : Sample(20),
      brokenDateTermType           : Sample(1),
      eventsGroups                 : EventsGroups5,
      feedTypesGroups              : FeedTypesGroups5,
      instAttribGroups             : InstAttribGroups5,
      lotTypeRulesGroups           : LotTypeRulesGroups5,
      repoUnderlyingsGroups        : RepoUnderlyingsGroups,
      repoRelatedInstrumentsGroups : RepoRelatedInstrumentsGroups,
      brokenDatesGroups            : BrokenDatesGroups ]

EncodeMdInstrumentDefinitionRepo(message) ==
    message.matchEventIndicator
        \o message.totNumReportsOptional
        \o message.securityUpdateAction
        \o message.lastUpdateTime
        \o message.mdSecurityTradingStatus
        \o message.applId
        \o message.marketSegmentId
        \o message.underlyingProduct
        \o message.securityExchange
        \o message.securityGroup
        \o message.asset
        \o message.symbol
        \o message.securityId
        \o message.securityType
        \o message.cfiCode
        \o message.currency
        \o message.settlCurrency
        \o message.matchAlgorithm
        \o message.minTradeVol
        \o message.maxTradeVol
        \o message.minPriceIncrementEx
        \o message.displayFactor
        \o message.unitOfMeasure
        \o message.unitOfMeasureQty
        \o message.tradingReferencePrice
        \o message.tradingReferenceDate
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o message.financialInstrumentFullName
        \o message.partyRoleClearingOrg
        \o message.startDate
        \o message.endDate
        \o message.terminationType
        \o message.repoSubType
        \o message.moneyOrPar
        \o message.maxNoOfSubstitutions
        \o message.priceQuoteMethod
        \o message.userDefinedInstrument
        \o message.riskSet
        \o message.marketSet
        \o message.instrumentGuid
        \o message.termCode
        \o message.brokenDateTermType
        \o EncodeEventsGroups5(message.eventsGroups)
        \o EncodeFeedTypesGroups5(message.feedTypesGroups)
        \o EncodeInstAttribGroups5(message.instAttribGroups)
        \o EncodeLotTypeRulesGroups5(message.lotTypeRulesGroups)
        \o EncodeRepoUnderlyingsGroups(message.repoUnderlyingsGroups)
        \o EncodeRepoRelatedInstrumentsGroups(message.repoRelatedInstrumentsGroups)
        \o EncodeBrokenDatesGroups(message.brokenDatesGroups)

DecodeMdInstrumentDefinitionRepo(bytes) ==
    LET matchEventIndicator == ReadBytes(bytes, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET totNumReportsOptional == ReadBytes(matchEventIndicator.rest, 4) IN IF ~totNumReportsOptional.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(totNumReportsOptional.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityUpdateAction.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(lastUpdateTime.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET applId == ReadBytes(mdSecurityTradingStatus.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(applId.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET underlyingProduct == ReadBytes(marketSegmentId.rest, 1) IN IF ~underlyingProduct.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(underlyingProduct.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityExchange.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET asset == ReadBytes(securityGroup.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET symbol == ReadBytes(asset.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityId.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(securityType.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET currency == ReadBytes(cfiCode.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(currency.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(settlCurrency.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(minTradeVol.rest, 4) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET minPriceIncrementEx == ReadBytes(maxTradeVol.rest, 8) IN IF ~minPriceIncrementEx.ok THEN Fail ELSE
    LET displayFactor == ReadBytes(minPriceIncrementEx.rest, 8) IN IF ~displayFactor.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(displayFactor.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQty == ReadBytes(unitOfMeasure.rest, 8) IN IF ~unitOfMeasureQty.ok THEN Fail ELSE
    LET tradingReferencePrice == ReadBytes(unitOfMeasureQty.rest, 8) IN IF ~tradingReferencePrice.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(tradingReferencePrice.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(tradingReferenceDate.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET financialInstrumentFullName == ReadBytes(maxPriceVariation.rest, 35) IN IF ~financialInstrumentFullName.ok THEN Fail ELSE
    LET partyRoleClearingOrg == ReadBytes(financialInstrumentFullName.rest, 5) IN IF ~partyRoleClearingOrg.ok THEN Fail ELSE
    LET startDate == ReadBytes(partyRoleClearingOrg.rest, 2) IN IF ~startDate.ok THEN Fail ELSE
    LET endDate == ReadBytes(startDate.rest, 2) IN IF ~endDate.ok THEN Fail ELSE
    LET terminationType == ReadBytes(endDate.rest, 8) IN IF ~terminationType.ok THEN Fail ELSE
    LET repoSubType == ReadBytes(terminationType.rest, 1) IN IF ~repoSubType.ok THEN Fail ELSE
    LET moneyOrPar == ReadBytes(repoSubType.rest, 1) IN IF ~moneyOrPar.ok THEN Fail ELSE
    LET maxNoOfSubstitutions == ReadBytes(moneyOrPar.rest, 1) IN IF ~maxNoOfSubstitutions.ok THEN Fail ELSE
    LET priceQuoteMethod == ReadBytes(maxNoOfSubstitutions.rest, 5) IN IF ~priceQuoteMethod.ok THEN Fail ELSE
    LET userDefinedInstrument == ReadBytes(priceQuoteMethod.rest, 1) IN IF ~userDefinedInstrument.ok THEN Fail ELSE
    LET riskSet == ReadBytes(userDefinedInstrument.rest, 6) IN IF ~riskSet.ok THEN Fail ELSE
    LET marketSet == ReadBytes(riskSet.rest, 6) IN IF ~marketSet.ok THEN Fail ELSE
    LET instrumentGuid == ReadBytes(marketSet.rest, 8) IN IF ~instrumentGuid.ok THEN Fail ELSE
    LET termCode == ReadBytes(instrumentGuid.rest, 20) IN IF ~termCode.ok THEN Fail ELSE
    LET brokenDateTermType == ReadBytes(termCode.rest, 1) IN IF ~brokenDateTermType.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups5(brokenDateTermType.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET feedTypesGroups == DecodeFeedTypesGroups5(eventsGroups.rest) IN IF ~feedTypesGroups.ok THEN Fail ELSE
    LET instAttribGroups == DecodeInstAttribGroups5(feedTypesGroups.rest) IN IF ~instAttribGroups.ok THEN Fail ELSE
    LET lotTypeRulesGroups == DecodeLotTypeRulesGroups5(instAttribGroups.rest) IN IF ~lotTypeRulesGroups.ok THEN Fail ELSE
    LET repoUnderlyingsGroups == DecodeRepoUnderlyingsGroups(lotTypeRulesGroups.rest) IN IF ~repoUnderlyingsGroups.ok THEN Fail ELSE
    LET repoRelatedInstrumentsGroups == DecodeRepoRelatedInstrumentsGroups(repoUnderlyingsGroups.rest) IN IF ~repoRelatedInstrumentsGroups.ok THEN Fail ELSE
    LET brokenDatesGroups == DecodeBrokenDatesGroups(repoRelatedInstrumentsGroups.rest) IN IF ~brokenDatesGroups.ok THEN Fail ELSE
    Ok([ matchEventIndicator          |-> matchEventIndicator.value,
         totNumReportsOptional        |-> totNumReportsOptional.value,
         securityUpdateAction         |-> securityUpdateAction.value,
         lastUpdateTime               |-> lastUpdateTime.value,
         mdSecurityTradingStatus      |-> mdSecurityTradingStatus.value,
         applId                       |-> applId.value,
         marketSegmentId              |-> marketSegmentId.value,
         underlyingProduct            |-> underlyingProduct.value,
         securityExchange             |-> securityExchange.value,
         securityGroup                |-> securityGroup.value,
         asset                        |-> asset.value,
         symbol                       |-> symbol.value,
         securityId                   |-> securityId.value,
         securityType                 |-> securityType.value,
         cfiCode                      |-> cfiCode.value,
         currency                     |-> currency.value,
         settlCurrency                |-> settlCurrency.value,
         matchAlgorithm               |-> matchAlgorithm.value,
         minTradeVol                  |-> minTradeVol.value,
         maxTradeVol                  |-> maxTradeVol.value,
         minPriceIncrementEx          |-> minPriceIncrementEx.value,
         displayFactor                |-> displayFactor.value,
         unitOfMeasure                |-> unitOfMeasure.value,
         unitOfMeasureQty             |-> unitOfMeasureQty.value,
         tradingReferencePrice        |-> tradingReferencePrice.value,
         tradingReferenceDate         |-> tradingReferenceDate.value,
         highLimitPrice               |-> highLimitPrice.value,
         lowLimitPrice                |-> lowLimitPrice.value,
         maxPriceVariation            |-> maxPriceVariation.value,
         financialInstrumentFullName  |-> financialInstrumentFullName.value,
         partyRoleClearingOrg         |-> partyRoleClearingOrg.value,
         startDate                    |-> startDate.value,
         endDate                      |-> endDate.value,
         terminationType              |-> terminationType.value,
         repoSubType                  |-> repoSubType.value,
         moneyOrPar                   |-> moneyOrPar.value,
         maxNoOfSubstitutions         |-> maxNoOfSubstitutions.value,
         priceQuoteMethod             |-> priceQuoteMethod.value,
         userDefinedInstrument        |-> userDefinedInstrument.value,
         riskSet                      |-> riskSet.value,
         marketSet                    |-> marketSet.value,
         instrumentGuid               |-> instrumentGuid.value,
         termCode                     |-> termCode.value,
         brokenDateTermType           |-> brokenDateTermType.value,
         eventsGroups                 |-> eventsGroups.value,
         feedTypesGroups              |-> feedTypesGroups.value,
         instAttribGroups             |-> instAttribGroups.value,
         lotTypeRulesGroups           |-> lotTypeRulesGroups.value,
         repoUnderlyingsGroups        |-> repoUnderlyingsGroups.value,
         repoRelatedInstrumentsGroups |-> repoRelatedInstrumentsGroups.value,
         brokenDatesGroups            |-> brokenDatesGroups.value ], brokenDatesGroups.rest)

ZeroMdInstrumentDefinitionRepo ==
    [ matchEventIndicator          |-> [i \in 1 .. 1 |-> 0],
      totNumReportsOptional        |-> [i \in 1 .. 4 |-> 0],
      securityUpdateAction         |-> [i \in 1 .. 1 |-> 0],
      lastUpdateTime               |-> [i \in 1 .. 8 |-> 0],
      mdSecurityTradingStatus      |-> [i \in 1 .. 1 |-> 0],
      applId                       |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId              |-> [i \in 1 .. 1 |-> 0],
      underlyingProduct            |-> [i \in 1 .. 1 |-> 0],
      securityExchange             |-> [i \in 1 .. 4 |-> 0],
      securityGroup                |-> [i \in 1 .. 6 |-> 0],
      asset                        |-> [i \in 1 .. 6 |-> 0],
      symbol                       |-> [i \in 1 .. 20 |-> 0],
      securityId                   |-> [i \in 1 .. 4 |-> 0],
      securityType                 |-> [i \in 1 .. 6 |-> 0],
      cfiCode                      |-> [i \in 1 .. 6 |-> 0],
      currency                     |-> [i \in 1 .. 3 |-> 0],
      settlCurrency                |-> [i \in 1 .. 3 |-> 0],
      matchAlgorithm               |-> [i \in 1 .. 1 |-> 0],
      minTradeVol                  |-> [i \in 1 .. 4 |-> 0],
      maxTradeVol                  |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementEx          |-> [i \in 1 .. 8 |-> 0],
      displayFactor                |-> [i \in 1 .. 8 |-> 0],
      unitOfMeasure                |-> [i \in 1 .. 30 |-> 0],
      unitOfMeasureQty             |-> [i \in 1 .. 8 |-> 0],
      tradingReferencePrice        |-> [i \in 1 .. 8 |-> 0],
      tradingReferenceDate         |-> [i \in 1 .. 2 |-> 0],
      highLimitPrice               |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice                |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation            |-> [i \in 1 .. 8 |-> 0],
      financialInstrumentFullName  |-> [i \in 1 .. 35 |-> 0],
      partyRoleClearingOrg         |-> [i \in 1 .. 5 |-> 0],
      startDate                    |-> [i \in 1 .. 2 |-> 0],
      endDate                      |-> [i \in 1 .. 2 |-> 0],
      terminationType              |-> [i \in 1 .. 8 |-> 0],
      repoSubType                  |-> [i \in 1 .. 1 |-> 0],
      moneyOrPar                   |-> [i \in 1 .. 1 |-> 0],
      maxNoOfSubstitutions         |-> [i \in 1 .. 1 |-> 0],
      priceQuoteMethod             |-> [i \in 1 .. 5 |-> 0],
      userDefinedInstrument        |-> [i \in 1 .. 1 |-> 0],
      riskSet                      |-> [i \in 1 .. 6 |-> 0],
      marketSet                    |-> [i \in 1 .. 6 |-> 0],
      instrumentGuid               |-> [i \in 1 .. 8 |-> 0],
      termCode                     |-> [i \in 1 .. 20 |-> 0],
      brokenDateTermType           |-> [i \in 1 .. 1 |-> 0],
      eventsGroups                 |-> ZeroEventsGroups5,
      feedTypesGroups              |-> ZeroFeedTypesGroups5,
      instAttribGroups             |-> ZeroInstAttribGroups5,
      lotTypeRulesGroups           |-> ZeroLotTypeRulesGroups5,
      repoUnderlyingsGroups        |-> ZeroRepoUnderlyingsGroups,
      repoRelatedInstrumentsGroups |-> ZeroRepoRelatedInstrumentsGroups,
      brokenDatesGroups            |-> ZeroBrokenDatesGroups ]

(* Md Instrument Definition Repo at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionRepo ==
    { ZeroMdInstrumentDefinitionRepo }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.totNumReportsOptional = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.underlyingProduct = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.maxTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.minPriceIncrementEx = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.displayFactor = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.unitOfMeasureQty = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.tradingReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.financialInstrumentFullName = one] : one \in Sample(35) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.partyRoleClearingOrg = one] : one \in Sample(5) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.startDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.endDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.terminationType = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.repoSubType = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.moneyOrPar = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.maxNoOfSubstitutions = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.priceQuoteMethod = one] : one \in Sample(5) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.userDefinedInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.riskSet = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.marketSet = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.instrumentGuid = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.termCode = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.brokenDateTermType = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups5 }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.feedTypesGroups = one] : one \in CheckedFeedTypesGroups5 }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.instAttribGroups = one] : one \in CheckedInstAttribGroups5 }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.lotTypeRulesGroups = one] : one \in CheckedLotTypeRulesGroups5 }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.repoUnderlyingsGroups = one] : one \in CheckedRepoUnderlyingsGroups }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.repoRelatedInstrumentsGroups = one] : one \in CheckedRepoRelatedInstrumentsGroups }
        \cup { [ZeroMdInstrumentDefinitionRepo EXCEPT !.brokenDatesGroups = one] : one \in CheckedBrokenDatesGroups }

(***************************************************************************)
(* Snapshot Refresh Top Orders Group: 29 bytes                             *)
(***************************************************************************)

SnapshotRefreshTopOrdersGroup ==
    [ orderId         : Sample(8),
      mdOrderPriority : Sample(8),
      mdEntryPxEx     : Sample(8),
      mdDisplayQty    : Sample(4),
      mdEntryTypeBook : Sample(1) ]

EncodeSnapshotRefreshTopOrdersGroup(message) ==
    message.orderId
        \o message.mdOrderPriority
        \o message.mdEntryPxEx
        \o message.mdDisplayQty
        \o message.mdEntryTypeBook

DecodeSnapshotRefreshTopOrdersGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET mdOrderPriority == ReadBytes(orderId.rest, 8) IN IF ~mdOrderPriority.ok THEN Fail ELSE
    LET mdEntryPxEx == ReadBytes(mdOrderPriority.rest, 8) IN IF ~mdEntryPxEx.ok THEN Fail ELSE
    LET mdDisplayQty == ReadBytes(mdEntryPxEx.rest, 4) IN IF ~mdDisplayQty.ok THEN Fail ELSE
    LET mdEntryTypeBook == ReadBytes(mdDisplayQty.rest, 1) IN IF ~mdEntryTypeBook.ok THEN Fail ELSE
    Ok([ orderId         |-> orderId.value,
         mdOrderPriority |-> mdOrderPriority.value,
         mdEntryPxEx     |-> mdEntryPxEx.value,
         mdDisplayQty    |-> mdDisplayQty.value,
         mdEntryTypeBook |-> mdEntryTypeBook.value ], mdEntryTypeBook.rest)

ZeroSnapshotRefreshTopOrdersGroup ==
    [ orderId         |-> [i \in 1 .. 8 |-> 0],
      mdOrderPriority |-> [i \in 1 .. 8 |-> 0],
      mdEntryPxEx     |-> [i \in 1 .. 8 |-> 0],
      mdDisplayQty    |-> [i \in 1 .. 4 |-> 0],
      mdEntryTypeBook |-> [i \in 1 .. 1 |-> 0] ]

(* Snapshot Refresh Top Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotRefreshTopOrdersGroup ==
    { ZeroSnapshotRefreshTopOrdersGroup }
        \cup { [ZeroSnapshotRefreshTopOrdersGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotRefreshTopOrdersGroup EXCEPT !.mdOrderPriority = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotRefreshTopOrdersGroup EXCEPT !.mdEntryPxEx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotRefreshTopOrdersGroup EXCEPT !.mdDisplayQty = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotRefreshTopOrdersGroup EXCEPT !.mdEntryTypeBook = one] : one \in Sample(1) }

(* A run of Snapshot Refresh Top Orders Group, written one after another *)
RECURSIVE EncodeSnapshotRefreshTopOrdersGroupList(_)
EncodeSnapshotRefreshTopOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotRefreshTopOrdersGroup(Head(messages)) \o EncodeSnapshotRefreshTopOrdersGroupList(Tail(messages))

(* As many Snapshot Refresh Top Orders Group as the field that counts them says *)
RECURSIVE ReadSnapshotRefreshTopOrdersGroupList(_, _)
ReadSnapshotRefreshTopOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotRefreshTopOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotRefreshTopOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Refresh Top Orders Group of each kind, for the lists that carry them *)
OneSnapshotRefreshTopOrdersGroup == { ZeroSnapshotRefreshTopOrdersGroup }

(***************************************************************************)
(* Snapshot Refresh Top Orders Groups                                      *)
(***************************************************************************)

SnapshotRefreshTopOrdersGroups ==
    [ blockLength                   : Sample(2),
      snapshotRefreshTopOrdersGroup : SampleLists(OneSnapshotRefreshTopOrdersGroup) ]

EncodeSnapshotRefreshTopOrdersGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.snapshotRefreshTopOrdersGroup), 1)
        \o EncodeSnapshotRefreshTopOrdersGroupList(message.snapshotRefreshTopOrdersGroup)

DecodeSnapshotRefreshTopOrdersGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET snapshotRefreshTopOrdersGroup == ReadSnapshotRefreshTopOrdersGroupList(numInGroup.rest, numInGroup.value) IN IF ~snapshotRefreshTopOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLength                   |-> blockLength.value,
         snapshotRefreshTopOrdersGroup |-> snapshotRefreshTopOrdersGroup.value ], snapshotRefreshTopOrdersGroup.rest)

ZeroSnapshotRefreshTopOrdersGroups ==
    [ blockLength                   |-> [i \in 1 .. 2 |-> 0],
      snapshotRefreshTopOrdersGroup |-> << >> ]

(* Snapshot Refresh Top Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotRefreshTopOrdersGroups ==
    { ZeroSnapshotRefreshTopOrdersGroups }
        \cup { [ZeroSnapshotRefreshTopOrdersGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotRefreshTopOrdersGroups EXCEPT !.snapshotRefreshTopOrdersGroup = one] : one \in SampleLists(OneSnapshotRefreshTopOrdersGroup) }

(***************************************************************************)
(* Snapshot Refresh Top Orders                                             *)
(***************************************************************************)

SnapshotRefreshTopOrders ==
    [ transactTime                   : Sample(8),
      matchEventIndicator            : Sample(1),
      securityId                     : Sample(4),
      snapshotRefreshTopOrdersGroups : SnapshotRefreshTopOrdersGroups ]

EncodeSnapshotRefreshTopOrders(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.securityId
        \o EncodeSnapshotRefreshTopOrdersGroups(message.snapshotRefreshTopOrdersGroups)

DecodeSnapshotRefreshTopOrders(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET securityId == ReadBytes(matchEventIndicator.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET snapshotRefreshTopOrdersGroups == DecodeSnapshotRefreshTopOrdersGroups(securityId.rest) IN IF ~snapshotRefreshTopOrdersGroups.ok THEN Fail ELSE
    Ok([ transactTime                   |-> transactTime.value,
         matchEventIndicator            |-> matchEventIndicator.value,
         securityId                     |-> securityId.value,
         snapshotRefreshTopOrdersGroups |-> snapshotRefreshTopOrdersGroups.value ], snapshotRefreshTopOrdersGroups.rest)

ZeroSnapshotRefreshTopOrders ==
    [ transactTime                   |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator            |-> [i \in 1 .. 1 |-> 0],
      securityId                     |-> [i \in 1 .. 4 |-> 0],
      snapshotRefreshTopOrdersGroups |-> ZeroSnapshotRefreshTopOrdersGroups ]

(* Snapshot Refresh Top Orders at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotRefreshTopOrders ==
    { ZeroSnapshotRefreshTopOrders }
        \cup { [ZeroSnapshotRefreshTopOrders EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotRefreshTopOrders EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotRefreshTopOrders EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotRefreshTopOrders EXCEPT !.snapshotRefreshTopOrdersGroups = one] : one \in CheckedSnapshotRefreshTopOrdersGroups }

(***************************************************************************)
(* Security Status Workup Group: 10 bytes                                  *)
(***************************************************************************)

SecurityStatusWorkupGroup ==
    [ orderId            : Sample(8),
      side               : Sample(1),
      aggressorIndicator : Sample(1) ]

EncodeSecurityStatusWorkupGroup(message) ==
    message.orderId
        \o message.side
        \o message.aggressorIndicator

DecodeSecurityStatusWorkupGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET aggressorIndicator == ReadBytes(side.rest, 1) IN IF ~aggressorIndicator.ok THEN Fail ELSE
    Ok([ orderId            |-> orderId.value,
         side               |-> side.value,
         aggressorIndicator |-> aggressorIndicator.value ], aggressorIndicator.rest)

ZeroSecurityStatusWorkupGroup ==
    [ orderId            |-> [i \in 1 .. 8 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      aggressorIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Security Status Workup Group at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusWorkupGroup ==
    { ZeroSecurityStatusWorkupGroup }
        \cup { [ZeroSecurityStatusWorkupGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusWorkupGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusWorkupGroup EXCEPT !.aggressorIndicator = one] : one \in Sample(1) }

(* A run of Security Status Workup Group, written one after another *)
RECURSIVE EncodeSecurityStatusWorkupGroupList(_)
EncodeSecurityStatusWorkupGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSecurityStatusWorkupGroup(Head(messages)) \o EncodeSecurityStatusWorkupGroupList(Tail(messages))

(* As many Security Status Workup Group as the field that counts them says *)
RECURSIVE ReadSecurityStatusWorkupGroupList(_, _)
ReadSecurityStatusWorkupGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSecurityStatusWorkupGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSecurityStatusWorkupGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Security Status Workup Group of each kind, for the lists that carry them *)
OneSecurityStatusWorkupGroup == { ZeroSecurityStatusWorkupGroup }

(***************************************************************************)
(* Security Status Workup Groups                                           *)
(***************************************************************************)

SecurityStatusWorkupGroups ==
    [ blockLength               : Sample(2),
      securityStatusWorkupGroup : SampleLists(OneSecurityStatusWorkupGroup) ]

EncodeSecurityStatusWorkupGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.securityStatusWorkupGroup), 1)
        \o EncodeSecurityStatusWorkupGroupList(message.securityStatusWorkupGroup)

DecodeSecurityStatusWorkupGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET securityStatusWorkupGroup == ReadSecurityStatusWorkupGroupList(numInGroup.rest, numInGroup.value) IN IF ~securityStatusWorkupGroup.ok THEN Fail ELSE
    Ok([ blockLength               |-> blockLength.value,
         securityStatusWorkupGroup |-> securityStatusWorkupGroup.value ], securityStatusWorkupGroup.rest)

ZeroSecurityStatusWorkupGroups ==
    [ blockLength               |-> [i \in 1 .. 2 |-> 0],
      securityStatusWorkupGroup |-> << >> ]

(* Security Status Workup Groups at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusWorkupGroups ==
    { ZeroSecurityStatusWorkupGroups }
        \cup { [ZeroSecurityStatusWorkupGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSecurityStatusWorkupGroups EXCEPT !.securityStatusWorkupGroup = one] : one \in SampleLists(OneSecurityStatusWorkupGroup) }

(***************************************************************************)
(* Security Status Workup                                                  *)
(***************************************************************************)

SecurityStatusWorkup ==
    [ transactTime               : Sample(8),
      mdEntryPxOptionalEx        : Sample(8),
      securityId                 : Sample(4),
      matchEventIndicator        : Sample(1),
      tradeDate                  : Sample(2),
      tradeLinkId                : Sample(4),
      workupTradingStatus        : Sample(1),
      haltReason                 : Sample(1),
      securityTradingEvent       : Sample(1),
      securityStatusWorkupGroups : SecurityStatusWorkupGroups ]

EncodeSecurityStatusWorkup(message) ==
    message.transactTime
        \o message.mdEntryPxOptionalEx
        \o message.securityId
        \o message.matchEventIndicator
        \o message.tradeDate
        \o message.tradeLinkId
        \o message.workupTradingStatus
        \o message.haltReason
        \o message.securityTradingEvent
        \o EncodeSecurityStatusWorkupGroups(message.securityStatusWorkupGroups)

DecodeSecurityStatusWorkup(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET mdEntryPxOptionalEx == ReadBytes(transactTime.rest, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntryPxOptionalEx.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(matchEventIndicator.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeLinkId == ReadBytes(tradeDate.rest, 4) IN IF ~tradeLinkId.ok THEN Fail ELSE
    LET workupTradingStatus == ReadBytes(tradeLinkId.rest, 1) IN IF ~workupTradingStatus.ok THEN Fail ELSE
    LET haltReason == ReadBytes(workupTradingStatus.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    LET securityTradingEvent == ReadBytes(haltReason.rest, 1) IN IF ~securityTradingEvent.ok THEN Fail ELSE
    LET securityStatusWorkupGroups == DecodeSecurityStatusWorkupGroups(securityTradingEvent.rest) IN IF ~securityStatusWorkupGroups.ok THEN Fail ELSE
    Ok([ transactTime               |-> transactTime.value,
         mdEntryPxOptionalEx        |-> mdEntryPxOptionalEx.value,
         securityId                 |-> securityId.value,
         matchEventIndicator        |-> matchEventIndicator.value,
         tradeDate                  |-> tradeDate.value,
         tradeLinkId                |-> tradeLinkId.value,
         workupTradingStatus        |-> workupTradingStatus.value,
         haltReason                 |-> haltReason.value,
         securityTradingEvent       |-> securityTradingEvent.value,
         securityStatusWorkupGroups |-> securityStatusWorkupGroups.value ], securityStatusWorkupGroups.rest)

ZeroSecurityStatusWorkup ==
    [ transactTime               |-> [i \in 1 .. 8 |-> 0],
      mdEntryPxOptionalEx        |-> [i \in 1 .. 8 |-> 0],
      securityId                 |-> [i \in 1 .. 4 |-> 0],
      matchEventIndicator        |-> [i \in 1 .. 1 |-> 0],
      tradeDate                  |-> [i \in 1 .. 2 |-> 0],
      tradeLinkId                |-> [i \in 1 .. 4 |-> 0],
      workupTradingStatus        |-> [i \in 1 .. 1 |-> 0],
      haltReason                 |-> [i \in 1 .. 1 |-> 0],
      securityTradingEvent       |-> [i \in 1 .. 1 |-> 0],
      securityStatusWorkupGroups |-> ZeroSecurityStatusWorkupGroups ]

(* Security Status Workup at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusWorkup ==
    { ZeroSecurityStatusWorkup }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.tradeLinkId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.workupTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.haltReason = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.securityTradingEvent = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusWorkup EXCEPT !.securityStatusWorkupGroups = one] : one \in CheckedSecurityStatusWorkupGroups }

(***************************************************************************)
(* Snapshot Full Refresh Tcp Group: 26 bytes                               *)
(***************************************************************************)

SnapshotFullRefreshTcpGroup ==
    [ mdEntryPxOptionalEx      : Sample(8),
      mdEntrySizeShortOptional : Sample(4),
      tradeableSize            : Sample(4),
      numberOfOrdersOptional   : Sample(4),
      mdPriceLevelOptional     : Sample(1),
      openCloseSettlFlag       : Sample(1),
      mdEntryType              : Sample(1),
      tradingReferenceDate     : Sample(2),
      settlPriceType           : Sample(1) ]

EncodeSnapshotFullRefreshTcpGroup(message) ==
    message.mdEntryPxOptionalEx
        \o message.mdEntrySizeShortOptional
        \o message.tradeableSize
        \o message.numberOfOrdersOptional
        \o message.mdPriceLevelOptional
        \o message.openCloseSettlFlag
        \o message.mdEntryType
        \o message.tradingReferenceDate
        \o message.settlPriceType

DecodeSnapshotFullRefreshTcpGroup(bytes) ==
    LET mdEntryPxOptionalEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdEntrySizeShortOptional == ReadBytes(mdEntryPxOptionalEx.rest, 4) IN IF ~mdEntrySizeShortOptional.ok THEN Fail ELSE
    LET tradeableSize == ReadBytes(mdEntrySizeShortOptional.rest, 4) IN IF ~tradeableSize.ok THEN Fail ELSE
    LET numberOfOrdersOptional == ReadBytes(tradeableSize.rest, 4) IN IF ~numberOfOrdersOptional.ok THEN Fail ELSE
    LET mdPriceLevelOptional == ReadBytes(numberOfOrdersOptional.rest, 1) IN IF ~mdPriceLevelOptional.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdPriceLevelOptional.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(mdEntryType.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(tradingReferenceDate.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    Ok([ mdEntryPxOptionalEx      |-> mdEntryPxOptionalEx.value,
         mdEntrySizeShortOptional |-> mdEntrySizeShortOptional.value,
         tradeableSize            |-> tradeableSize.value,
         numberOfOrdersOptional   |-> numberOfOrdersOptional.value,
         mdPriceLevelOptional     |-> mdPriceLevelOptional.value,
         openCloseSettlFlag       |-> openCloseSettlFlag.value,
         mdEntryType              |-> mdEntryType.value,
         tradingReferenceDate     |-> tradingReferenceDate.value,
         settlPriceType           |-> settlPriceType.value ], settlPriceType.rest)

ZeroSnapshotFullRefreshTcpGroup ==
    [ mdEntryPxOptionalEx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeShortOptional |-> [i \in 1 .. 4 |-> 0],
      tradeableSize            |-> [i \in 1 .. 4 |-> 0],
      numberOfOrdersOptional   |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevelOptional     |-> [i \in 1 .. 1 |-> 0],
      openCloseSettlFlag       |-> [i \in 1 .. 1 |-> 0],
      mdEntryType              |-> [i \in 1 .. 1 |-> 0],
      tradingReferenceDate     |-> [i \in 1 .. 2 |-> 0],
      settlPriceType           |-> [i \in 1 .. 1 |-> 0] ]

(* Snapshot Full Refresh Tcp Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshTcpGroup ==
    { ZeroSnapshotFullRefreshTcpGroup }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.mdEntrySizeShortOptional = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.tradeableSize = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.numberOfOrdersOptional = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.mdPriceLevelOptional = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshTcpGroup EXCEPT !.settlPriceType = one] : one \in Sample(1) }

(* A run of Snapshot Full Refresh Tcp Group, written one after another *)
RECURSIVE EncodeSnapshotFullRefreshTcpGroupList(_)
EncodeSnapshotFullRefreshTcpGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotFullRefreshTcpGroup(Head(messages)) \o EncodeSnapshotFullRefreshTcpGroupList(Tail(messages))

(* As many Snapshot Full Refresh Tcp Group as the field that counts them says *)
RECURSIVE ReadSnapshotFullRefreshTcpGroupList(_, _)
ReadSnapshotFullRefreshTcpGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotFullRefreshTcpGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotFullRefreshTcpGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Full Refresh Tcp Group of each kind, for the lists that carry them *)
OneSnapshotFullRefreshTcpGroup == { ZeroSnapshotFullRefreshTcpGroup }

(***************************************************************************)
(* Snapshot Full Refresh Tcp Groups                                        *)
(***************************************************************************)

SnapshotFullRefreshTcpGroups ==
    [ blockLength                 : Sample(2),
      snapshotFullRefreshTcpGroup : SampleLists(OneSnapshotFullRefreshTcpGroup) ]

EncodeSnapshotFullRefreshTcpGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.snapshotFullRefreshTcpGroup), 1)
        \o EncodeSnapshotFullRefreshTcpGroupList(message.snapshotFullRefreshTcpGroup)

DecodeSnapshotFullRefreshTcpGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET snapshotFullRefreshTcpGroup == ReadSnapshotFullRefreshTcpGroupList(numInGroup.rest, numInGroup.value) IN IF ~snapshotFullRefreshTcpGroup.ok THEN Fail ELSE
    Ok([ blockLength                 |-> blockLength.value,
         snapshotFullRefreshTcpGroup |-> snapshotFullRefreshTcpGroup.value ], snapshotFullRefreshTcpGroup.rest)

ZeroSnapshotFullRefreshTcpGroups ==
    [ blockLength                 |-> [i \in 1 .. 2 |-> 0],
      snapshotFullRefreshTcpGroup |-> << >> ]

(* Snapshot Full Refresh Tcp Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshTcpGroups ==
    { ZeroSnapshotFullRefreshTcpGroups }
        \cup { [ZeroSnapshotFullRefreshTcpGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshTcpGroups EXCEPT !.snapshotFullRefreshTcpGroup = one] : one \in SampleLists(OneSnapshotFullRefreshTcpGroup) }

(***************************************************************************)
(* Snapshot Full Refresh Tcp                                               *)
(***************************************************************************)

SnapshotFullRefreshTcp ==
    [ transactTime                 : Sample(8),
      matchEventIndicator          : Sample(1),
      securityId                   : Sample(4),
      highLimitPrice               : Sample(8),
      lowLimitPrice                : Sample(8),
      maxPriceVariation            : Sample(8),
      snapshotFullRefreshTcpGroups : SnapshotFullRefreshTcpGroups ]

EncodeSnapshotFullRefreshTcp(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.securityId
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o EncodeSnapshotFullRefreshTcpGroups(message.snapshotFullRefreshTcpGroups)

DecodeSnapshotFullRefreshTcp(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET securityId == ReadBytes(matchEventIndicator.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(securityId.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET snapshotFullRefreshTcpGroups == DecodeSnapshotFullRefreshTcpGroups(maxPriceVariation.rest) IN IF ~snapshotFullRefreshTcpGroups.ok THEN Fail ELSE
    Ok([ transactTime                 |-> transactTime.value,
         matchEventIndicator          |-> matchEventIndicator.value,
         securityId                   |-> securityId.value,
         highLimitPrice               |-> highLimitPrice.value,
         lowLimitPrice                |-> lowLimitPrice.value,
         maxPriceVariation            |-> maxPriceVariation.value,
         snapshotFullRefreshTcpGroups |-> snapshotFullRefreshTcpGroups.value ], snapshotFullRefreshTcpGroups.rest)

ZeroSnapshotFullRefreshTcp ==
    [ transactTime                 |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator          |-> [i \in 1 .. 1 |-> 0],
      securityId                   |-> [i \in 1 .. 4 |-> 0],
      highLimitPrice               |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice                |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation            |-> [i \in 1 .. 8 |-> 0],
      snapshotFullRefreshTcpGroups |-> ZeroSnapshotFullRefreshTcpGroups ]

(* Snapshot Full Refresh Tcp at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshTcp ==
    { ZeroSnapshotFullRefreshTcp }
        \cup { [ZeroSnapshotFullRefreshTcp EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcp EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshTcp EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshTcp EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcp EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcp EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcp EXCEPT !.snapshotFullRefreshTcpGroups = one] : one \in CheckedSnapshotFullRefreshTcpGroups }

(***************************************************************************)
(* Collateral Market Value Group: 40 bytes                                 *)
(***************************************************************************)

CollateralMarketValueGroup ==
    [ underlyingSecurityAltId       : Sample(12),
      underlyingSecurityAltIdSource : Sample(1),
      collateralMarketPrice         : Sample(8),
      dirtyPrice                    : Sample(8),
      underlyingInstrumentGuid      : Sample(8),
      mdStreamId                    : Sample(1),
      padding2                      : Sample(2) ]

EncodeCollateralMarketValueGroup(message) ==
    message.underlyingSecurityAltId
        \o message.underlyingSecurityAltIdSource
        \o message.collateralMarketPrice
        \o message.dirtyPrice
        \o message.underlyingInstrumentGuid
        \o message.mdStreamId
        \o message.padding2

DecodeCollateralMarketValueGroup(bytes) ==
    LET underlyingSecurityAltId == ReadBytes(bytes, 12) IN IF ~underlyingSecurityAltId.ok THEN Fail ELSE
    LET underlyingSecurityAltIdSource == ReadBytes(underlyingSecurityAltId.rest, 1) IN IF ~underlyingSecurityAltIdSource.ok THEN Fail ELSE
    LET collateralMarketPrice == ReadBytes(underlyingSecurityAltIdSource.rest, 8) IN IF ~collateralMarketPrice.ok THEN Fail ELSE
    LET dirtyPrice == ReadBytes(collateralMarketPrice.rest, 8) IN IF ~dirtyPrice.ok THEN Fail ELSE
    LET underlyingInstrumentGuid == ReadBytes(dirtyPrice.rest, 8) IN IF ~underlyingInstrumentGuid.ok THEN Fail ELSE
    LET mdStreamId == ReadBytes(underlyingInstrumentGuid.rest, 1) IN IF ~mdStreamId.ok THEN Fail ELSE
    LET padding2 == ReadBytes(mdStreamId.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    Ok([ underlyingSecurityAltId       |-> underlyingSecurityAltId.value,
         underlyingSecurityAltIdSource |-> underlyingSecurityAltIdSource.value,
         collateralMarketPrice         |-> collateralMarketPrice.value,
         dirtyPrice                    |-> dirtyPrice.value,
         underlyingInstrumentGuid      |-> underlyingInstrumentGuid.value,
         mdStreamId                    |-> mdStreamId.value,
         padding2                      |-> padding2.value ], padding2.rest)

ZeroCollateralMarketValueGroup ==
    [ underlyingSecurityAltId       |-> [i \in 1 .. 12 |-> 0],
      underlyingSecurityAltIdSource |-> [i \in 1 .. 1 |-> 0],
      collateralMarketPrice         |-> [i \in 1 .. 8 |-> 0],
      dirtyPrice                    |-> [i \in 1 .. 8 |-> 0],
      underlyingInstrumentGuid      |-> [i \in 1 .. 8 |-> 0],
      mdStreamId                    |-> [i \in 1 .. 1 |-> 0],
      padding2                      |-> [i \in 1 .. 2 |-> 0] ]

(* Collateral Market Value Group at zero, then each field in turn at the values it is checked at *)
CheckedCollateralMarketValueGroup ==
    { ZeroCollateralMarketValueGroup }
        \cup { [ZeroCollateralMarketValueGroup EXCEPT !.underlyingSecurityAltId = one] : one \in Sample(12) }
        \cup { [ZeroCollateralMarketValueGroup EXCEPT !.underlyingSecurityAltIdSource = one] : one \in Sample(1) }
        \cup { [ZeroCollateralMarketValueGroup EXCEPT !.collateralMarketPrice = one] : one \in Sample(8) }
        \cup { [ZeroCollateralMarketValueGroup EXCEPT !.dirtyPrice = one] : one \in Sample(8) }
        \cup { [ZeroCollateralMarketValueGroup EXCEPT !.underlyingInstrumentGuid = one] : one \in Sample(8) }
        \cup { [ZeroCollateralMarketValueGroup EXCEPT !.mdStreamId = one] : one \in Sample(1) }
        \cup { [ZeroCollateralMarketValueGroup EXCEPT !.padding2 = one] : one \in Sample(2) }

(* A run of Collateral Market Value Group, written one after another *)
RECURSIVE EncodeCollateralMarketValueGroupList(_)
EncodeCollateralMarketValueGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCollateralMarketValueGroup(Head(messages)) \o EncodeCollateralMarketValueGroupList(Tail(messages))

(* As many Collateral Market Value Group as the field that counts them says *)
RECURSIVE ReadCollateralMarketValueGroupList(_, _)
ReadCollateralMarketValueGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCollateralMarketValueGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCollateralMarketValueGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Collateral Market Value Group of each kind, for the lists that carry them *)
OneCollateralMarketValueGroup == { ZeroCollateralMarketValueGroup }

(***************************************************************************)
(* Collateral Market Value Groups                                          *)
(***************************************************************************)

CollateralMarketValueGroups ==
    [ blockLength                : Sample(2),
      collateralMarketValueGroup : SampleLists(OneCollateralMarketValueGroup) ]

EncodeCollateralMarketValueGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.collateralMarketValueGroup), 1)
        \o EncodeCollateralMarketValueGroupList(message.collateralMarketValueGroup)

DecodeCollateralMarketValueGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET collateralMarketValueGroup == ReadCollateralMarketValueGroupList(numInGroup.rest, numInGroup.value) IN IF ~collateralMarketValueGroup.ok THEN Fail ELSE
    Ok([ blockLength                |-> blockLength.value,
         collateralMarketValueGroup |-> collateralMarketValueGroup.value ], collateralMarketValueGroup.rest)

ZeroCollateralMarketValueGroups ==
    [ blockLength                |-> [i \in 1 .. 2 |-> 0],
      collateralMarketValueGroup |-> << >> ]

(* Collateral Market Value Groups at zero, then each field in turn at the values it is checked at *)
CheckedCollateralMarketValueGroups ==
    { ZeroCollateralMarketValueGroups }
        \cup { [ZeroCollateralMarketValueGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroCollateralMarketValueGroups EXCEPT !.collateralMarketValueGroup = one] : one \in SampleLists(OneCollateralMarketValueGroup) }

(***************************************************************************)
(* Collateral Market Value                                                 *)
(***************************************************************************)

CollateralMarketValue ==
    [ transactTime                : Sample(8),
      matchEventIndicator         : Sample(1),
      padding2                    : Sample(2),
      collateralMarketValueGroups : CollateralMarketValueGroups ]

EncodeCollateralMarketValue(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeCollateralMarketValueGroups(message.collateralMarketValueGroups)

DecodeCollateralMarketValue(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET collateralMarketValueGroups == DecodeCollateralMarketValueGroups(padding2.rest) IN IF ~collateralMarketValueGroups.ok THEN Fail ELSE
    Ok([ transactTime                |-> transactTime.value,
         matchEventIndicator         |-> matchEventIndicator.value,
         padding2                    |-> padding2.value,
         collateralMarketValueGroups |-> collateralMarketValueGroups.value ], collateralMarketValueGroups.rest)

ZeroCollateralMarketValue ==
    [ transactTime                |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator         |-> [i \in 1 .. 1 |-> 0],
      padding2                    |-> [i \in 1 .. 2 |-> 0],
      collateralMarketValueGroups |-> ZeroCollateralMarketValueGroups ]

(* Collateral Market Value at zero, then each field in turn at the values it is checked at *)
CheckedCollateralMarketValue ==
    { ZeroCollateralMarketValue }
        \cup { [ZeroCollateralMarketValue EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroCollateralMarketValue EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCollateralMarketValue EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroCollateralMarketValue EXCEPT !.collateralMarketValueGroups = one] : one \in CheckedCollateralMarketValueGroups }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear4 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear4(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear4(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear4 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear4 ==
    { ZeroMaturityMonthYear4 }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup6 ==
    [ eventType : Sample(1),
      eventTime : Sample(8) ]

EncodeEventsGroup6(message) ==
    message.eventType
        \o message.eventTime

DecodeEventsGroup6(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventType.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventType |-> eventType.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroEventsGroup6 ==
    [ eventType |-> [i \in 1 .. 1 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup6 ==
    { ZeroEventsGroup6 }
        \cup { [ZeroEventsGroup6 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup6 EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroup6List(_)
EncodeEventsGroup6List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup6(Head(messages)) \o EncodeEventsGroup6List(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroup6List(_, _)
ReadEventsGroup6List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup6(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroup6List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup6 == { ZeroEventsGroup6 }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups6 ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup6) ]

EncodeEventsGroups6(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroup6List(message.eventsGroup)

DecodeEventsGroups6(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroup6List(numInGroup.rest, numInGroup.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups6 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups6 ==
    { ZeroEventsGroups6 }
        \cup { [ZeroEventsGroups6 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups6 EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup6) }

(***************************************************************************)
(* Feed Types Group: 4 bytes                                               *)
(***************************************************************************)

FeedTypesGroup6 ==
    [ mdFeedType  : Sample(3),
      marketDepth : Sample(1) ]

EncodeFeedTypesGroup6(message) ==
    message.mdFeedType
        \o message.marketDepth

DecodeFeedTypesGroup6(bytes) ==
    LET mdFeedType == ReadBytes(bytes, 3) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType.rest, 1) IN IF ~marketDepth.ok THEN Fail ELSE
    Ok([ mdFeedType  |-> mdFeedType.value,
         marketDepth |-> marketDepth.value ], marketDepth.rest)

ZeroFeedTypesGroup6 ==
    [ mdFeedType  |-> [i \in 1 .. 3 |-> 0],
      marketDepth |-> [i \in 1 .. 1 |-> 0] ]

(* Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroup6 ==
    { ZeroFeedTypesGroup6 }
        \cup { [ZeroFeedTypesGroup6 EXCEPT !.mdFeedType = one] : one \in Sample(3) }
        \cup { [ZeroFeedTypesGroup6 EXCEPT !.marketDepth = one] : one \in Sample(1) }

(* A run of Feed Types Group, written one after another *)
RECURSIVE EncodeFeedTypesGroup6List(_)
EncodeFeedTypesGroup6List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFeedTypesGroup6(Head(messages)) \o EncodeFeedTypesGroup6List(Tail(messages))

(* As many Feed Types Group as the field that counts them says *)
RECURSIVE ReadFeedTypesGroup6List(_, _)
ReadFeedTypesGroup6List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFeedTypesGroup6(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFeedTypesGroup6List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Feed Types Group of each kind, for the lists that carry them *)
OneFeedTypesGroup6 == { ZeroFeedTypesGroup6 }

(***************************************************************************)
(* Feed Types Groups                                                       *)
(***************************************************************************)

FeedTypesGroups6 ==
    [ blockLength    : Sample(2),
      feedTypesGroup : SampleLists(OneFeedTypesGroup6) ]

EncodeFeedTypesGroups6(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.feedTypesGroup), 1)
        \o EncodeFeedTypesGroup6List(message.feedTypesGroup)

DecodeFeedTypesGroups6(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET feedTypesGroup == ReadFeedTypesGroup6List(numInGroup.rest, numInGroup.value) IN IF ~feedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         feedTypesGroup |-> feedTypesGroup.value ], feedTypesGroup.rest)

ZeroFeedTypesGroups6 ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      feedTypesGroup |-> << >> ]

(* Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedFeedTypesGroups6 ==
    { ZeroFeedTypesGroups6 }
        \cup { [ZeroFeedTypesGroups6 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFeedTypesGroups6 EXCEPT !.feedTypesGroup = one] : one \in SampleLists(OneFeedTypesGroup6) }

(***************************************************************************)
(* Inst Attrib Group: 4 bytes                                              *)
(***************************************************************************)

InstAttribGroup6 ==
    [ instAttribValue : Sample(4) ]

EncodeInstAttribGroup6(message) ==
    message.instAttribValue

DecodeInstAttribGroup6(bytes) ==
    LET instAttribValue == ReadBytes(bytes, 4) IN IF ~instAttribValue.ok THEN Fail ELSE
    Ok([ instAttribValue |-> instAttribValue.value ], instAttribValue.rest)

ZeroInstAttribGroup6 ==
    [ instAttribValue |-> [i \in 1 .. 4 |-> 0] ]

(* Inst Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroup6 ==
    { ZeroInstAttribGroup6 }
        \cup { [ZeroInstAttribGroup6 EXCEPT !.instAttribValue = one] : one \in Sample(4) }

(* A run of Inst Attrib Group, written one after another *)
RECURSIVE EncodeInstAttribGroup6List(_)
EncodeInstAttribGroup6List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstAttribGroup6(Head(messages)) \o EncodeInstAttribGroup6List(Tail(messages))

(* As many Inst Attrib Group as the field that counts them says *)
RECURSIVE ReadInstAttribGroup6List(_, _)
ReadInstAttribGroup6List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstAttribGroup6(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstAttribGroup6List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Inst Attrib Group of each kind, for the lists that carry them *)
OneInstAttribGroup6 == { ZeroInstAttribGroup6 }

(***************************************************************************)
(* Inst Attrib Groups                                                      *)
(***************************************************************************)

InstAttribGroups6 ==
    [ blockLength     : Sample(2),
      instAttribGroup : SampleLists(OneInstAttribGroup6) ]

EncodeInstAttribGroups6(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instAttribGroup), 1)
        \o EncodeInstAttribGroup6List(message.instAttribGroup)

DecodeInstAttribGroups6(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instAttribGroup == ReadInstAttribGroup6List(numInGroup.rest, numInGroup.value) IN IF ~instAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         instAttribGroup |-> instAttribGroup.value ], instAttribGroup.rest)

ZeroInstAttribGroups6 ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      instAttribGroup |-> << >> ]

(* Inst Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroups6 ==
    { ZeroInstAttribGroups6 }
        \cup { [ZeroInstAttribGroups6 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstAttribGroups6 EXCEPT !.instAttribGroup = one] : one \in SampleLists(OneInstAttribGroup6) }

(***************************************************************************)
(* Fx Lot Type Rules Group: 9 bytes                                        *)
(***************************************************************************)

FxLotTypeRulesGroup ==
    [ lotType      : Sample(1),
      fxMinLotSize : Sample(8) ]

EncodeFxLotTypeRulesGroup(message) ==
    message.lotType
        \o message.fxMinLotSize

DecodeFxLotTypeRulesGroup(bytes) ==
    LET lotType == ReadBytes(bytes, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET fxMinLotSize == ReadBytes(lotType.rest, 8) IN IF ~fxMinLotSize.ok THEN Fail ELSE
    Ok([ lotType      |-> lotType.value,
         fxMinLotSize |-> fxMinLotSize.value ], fxMinLotSize.rest)

ZeroFxLotTypeRulesGroup ==
    [ lotType      |-> [i \in 1 .. 1 |-> 0],
      fxMinLotSize |-> [i \in 1 .. 8 |-> 0] ]

(* Fx Lot Type Rules Group at zero, then each field in turn at the values it is checked at *)
CheckedFxLotTypeRulesGroup ==
    { ZeroFxLotTypeRulesGroup }
        \cup { [ZeroFxLotTypeRulesGroup EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroFxLotTypeRulesGroup EXCEPT !.fxMinLotSize = one] : one \in Sample(8) }

(* A run of Fx Lot Type Rules Group, written one after another *)
RECURSIVE EncodeFxLotTypeRulesGroupList(_)
EncodeFxLotTypeRulesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFxLotTypeRulesGroup(Head(messages)) \o EncodeFxLotTypeRulesGroupList(Tail(messages))

(* As many Fx Lot Type Rules Group as the field that counts them says *)
RECURSIVE ReadFxLotTypeRulesGroupList(_, _)
ReadFxLotTypeRulesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFxLotTypeRulesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFxLotTypeRulesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fx Lot Type Rules Group of each kind, for the lists that carry them *)
OneFxLotTypeRulesGroup == { ZeroFxLotTypeRulesGroup }

(***************************************************************************)
(* Fx Lot Type Rules Groups                                                *)
(***************************************************************************)

FxLotTypeRulesGroups ==
    [ blockLength         : Sample(2),
      fxLotTypeRulesGroup : SampleLists(OneFxLotTypeRulesGroup) ]

EncodeFxLotTypeRulesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.fxLotTypeRulesGroup), 1)
        \o EncodeFxLotTypeRulesGroupList(message.fxLotTypeRulesGroup)

DecodeFxLotTypeRulesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fxLotTypeRulesGroup == ReadFxLotTypeRulesGroupList(numInGroup.rest, numInGroup.value) IN IF ~fxLotTypeRulesGroup.ok THEN Fail ELSE
    Ok([ blockLength         |-> blockLength.value,
         fxLotTypeRulesGroup |-> fxLotTypeRulesGroup.value ], fxLotTypeRulesGroup.rest)

ZeroFxLotTypeRulesGroups ==
    [ blockLength         |-> [i \in 1 .. 2 |-> 0],
      fxLotTypeRulesGroup |-> << >> ]

(* Fx Lot Type Rules Groups at zero, then each field in turn at the values it is checked at *)
CheckedFxLotTypeRulesGroups ==
    { ZeroFxLotTypeRulesGroups }
        \cup { [ZeroFxLotTypeRulesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroFxLotTypeRulesGroups EXCEPT !.fxLotTypeRulesGroup = one] : one \in SampleLists(OneFxLotTypeRulesGroup) }

(***************************************************************************)
(* Trading Sessions Group: 18 bytes                                        *)
(***************************************************************************)

TradingSessionsGroup ==
    [ tradeDate     : Sample(2),
      settlDate     : Sample(2),
      maturityDate  : Sample(2),
      securityAltId : Sample(12) ]

EncodeTradingSessionsGroup(message) ==
    message.tradeDate
        \o message.settlDate
        \o message.maturityDate
        \o message.securityAltId

DecodeTradingSessionsGroup(bytes) ==
    LET tradeDate == ReadBytes(bytes, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET settlDate == ReadBytes(tradeDate.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(settlDate.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET securityAltId == ReadBytes(maturityDate.rest, 12) IN IF ~securityAltId.ok THEN Fail ELSE
    Ok([ tradeDate     |-> tradeDate.value,
         settlDate     |-> settlDate.value,
         maturityDate  |-> maturityDate.value,
         securityAltId |-> securityAltId.value ], securityAltId.rest)

ZeroTradingSessionsGroup ==
    [ tradeDate     |-> [i \in 1 .. 2 |-> 0],
      settlDate     |-> [i \in 1 .. 2 |-> 0],
      maturityDate  |-> [i \in 1 .. 2 |-> 0],
      securityAltId |-> [i \in 1 .. 12 |-> 0] ]

(* Trading Sessions Group at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionsGroup ==
    { ZeroTradingSessionsGroup }
        \cup { [ZeroTradingSessionsGroup EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroTradingSessionsGroup EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroTradingSessionsGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroTradingSessionsGroup EXCEPT !.securityAltId = one] : one \in Sample(12) }

(* A run of Trading Sessions Group, written one after another *)
RECURSIVE EncodeTradingSessionsGroupList(_)
EncodeTradingSessionsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradingSessionsGroup(Head(messages)) \o EncodeTradingSessionsGroupList(Tail(messages))

(* As many Trading Sessions Group as the field that counts them says *)
RECURSIVE ReadTradingSessionsGroupList(_, _)
ReadTradingSessionsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradingSessionsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradingSessionsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trading Sessions Group of each kind, for the lists that carry them *)
OneTradingSessionsGroup == { ZeroTradingSessionsGroup }

(***************************************************************************)
(* Trading Sessions Groups                                                 *)
(***************************************************************************)

TradingSessionsGroups ==
    [ blockLength          : Sample(2),
      tradingSessionsGroup : SampleLists(OneTradingSessionsGroup) ]

EncodeTradingSessionsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradingSessionsGroup), 1)
        \o EncodeTradingSessionsGroupList(message.tradingSessionsGroup)

DecodeTradingSessionsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET tradingSessionsGroup == ReadTradingSessionsGroupList(numInGroup.rest, numInGroup.value) IN IF ~tradingSessionsGroup.ok THEN Fail ELSE
    Ok([ blockLength          |-> blockLength.value,
         tradingSessionsGroup |-> tradingSessionsGroup.value ], tradingSessionsGroup.rest)

ZeroTradingSessionsGroups ==
    [ blockLength          |-> [i \in 1 .. 2 |-> 0],
      tradingSessionsGroup |-> << >> ]

(* Trading Sessions Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionsGroups ==
    { ZeroTradingSessionsGroups }
        \cup { [ZeroTradingSessionsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradingSessionsGroups EXCEPT !.tradingSessionsGroup = one] : one \in SampleLists(OneTradingSessionsGroup) }

(***************************************************************************)
(* Md Instrument Definition Fx                                             *)
(***************************************************************************)

MdInstrumentDefinitionFx ==
    [ matchEventIndicator         : Sample(1),
      totNumReportsOptional       : Sample(4),
      securityUpdateAction        : Sample(1),
      lastUpdateTime              : Sample(8),
      mdSecurityTradingStatus     : Sample(1),
      applId                      : Sample(2),
      marketSegmentId             : Sample(1),
      underlyingProduct           : Sample(1),
      securityExchange            : Sample(4),
      securityGroup               : Sample(6),
      asset                       : Sample(6),
      symbol                      : Sample(20),
      securityId                  : Sample(4),
      securityType                : Sample(6),
      cfiCode                     : Sample(6),
      currency                    : Sample(3),
      settlCurrency               : Sample(3),
      priceQuoteCurrency          : Sample(3),
      matchAlgorithm              : Sample(1),
      minTradeVol                 : Sample(4),
      maxTradeVol                 : Sample(4),
      minPriceIncrementEx         : Sample(8),
      displayFactor               : Sample(8),
      pricePrecision              : Sample(1),
      unitOfMeasure               : Sample(30),
      unitOfMeasureQty            : Sample(8),
      highLimitPrice              : Sample(8),
      lowLimitPrice               : Sample(8),
      maxPriceVariation           : Sample(8),
      userDefinedInstrument       : Sample(1),
      financialInstrumentFullName : Sample(35),
      fxCurrencySymbol            : Sample(7),
      settlType                   : Sample(3),
      interveningDays             : Sample(2),
      fxBenchmarkRateFix          : Sample(20),
      rateSource                  : Sample(12),
      fixRateLocalTime            : Sample(8),
      fixRateLocalTimeZone        : Sample(20),
      minQuoteLife                : Sample(4),
      maxPriceDiscretionOffset    : Sample(8),
      instrumentGuid              : Sample(8),
      maturityMonthYear           : MaturityMonthYear4,
      settlementLocale            : Sample(8),
      altMinPriceIncrement        : Sample(8),
      altMinQuoteLife             : Sample(4),
      altPriceIncrementConstraint : Sample(8),
      maxBidAskConstraint         : Sample(8),
      eventsGroups                : EventsGroups6,
      feedTypesGroups             : FeedTypesGroups6,
      instAttribGroups            : InstAttribGroups6,
      fxLotTypeRulesGroups        : FxLotTypeRulesGroups,
      tradingSessionsGroups       : TradingSessionsGroups ]

EncodeMdInstrumentDefinitionFx(message) ==
    message.matchEventIndicator
        \o message.totNumReportsOptional
        \o message.securityUpdateAction
        \o message.lastUpdateTime
        \o message.mdSecurityTradingStatus
        \o message.applId
        \o message.marketSegmentId
        \o message.underlyingProduct
        \o message.securityExchange
        \o message.securityGroup
        \o message.asset
        \o message.symbol
        \o message.securityId
        \o message.securityType
        \o message.cfiCode
        \o message.currency
        \o message.settlCurrency
        \o message.priceQuoteCurrency
        \o message.matchAlgorithm
        \o message.minTradeVol
        \o message.maxTradeVol
        \o message.minPriceIncrementEx
        \o message.displayFactor
        \o message.pricePrecision
        \o message.unitOfMeasure
        \o message.unitOfMeasureQty
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o message.userDefinedInstrument
        \o message.financialInstrumentFullName
        \o message.fxCurrencySymbol
        \o message.settlType
        \o message.interveningDays
        \o message.fxBenchmarkRateFix
        \o message.rateSource
        \o message.fixRateLocalTime
        \o message.fixRateLocalTimeZone
        \o message.minQuoteLife
        \o message.maxPriceDiscretionOffset
        \o message.instrumentGuid
        \o EncodeMaturityMonthYear4(message.maturityMonthYear)
        \o message.settlementLocale
        \o message.altMinPriceIncrement
        \o message.altMinQuoteLife
        \o message.altPriceIncrementConstraint
        \o message.maxBidAskConstraint
        \o EncodeEventsGroups6(message.eventsGroups)
        \o EncodeFeedTypesGroups6(message.feedTypesGroups)
        \o EncodeInstAttribGroups6(message.instAttribGroups)
        \o EncodeFxLotTypeRulesGroups(message.fxLotTypeRulesGroups)
        \o EncodeTradingSessionsGroups(message.tradingSessionsGroups)

DecodeMdInstrumentDefinitionFx(bytes) ==
    LET matchEventIndicator == ReadBytes(bytes, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET totNumReportsOptional == ReadBytes(matchEventIndicator.rest, 4) IN IF ~totNumReportsOptional.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(totNumReportsOptional.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(securityUpdateAction.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(lastUpdateTime.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET applId == ReadBytes(mdSecurityTradingStatus.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(applId.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET underlyingProduct == ReadBytes(marketSegmentId.rest, 1) IN IF ~underlyingProduct.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(underlyingProduct.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityExchange.rest, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    LET asset == ReadBytes(securityGroup.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET symbol == ReadBytes(asset.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityId.rest, 6) IN IF ~securityType.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(securityType.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET currency == ReadBytes(cfiCode.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(currency.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET priceQuoteCurrency == ReadBytes(settlCurrency.rest, 3) IN IF ~priceQuoteCurrency.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(priceQuoteCurrency.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(minTradeVol.rest, 4) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET minPriceIncrementEx == ReadBytes(maxTradeVol.rest, 8) IN IF ~minPriceIncrementEx.ok THEN Fail ELSE
    LET displayFactor == ReadBytes(minPriceIncrementEx.rest, 8) IN IF ~displayFactor.ok THEN Fail ELSE
    LET pricePrecision == ReadBytes(displayFactor.rest, 1) IN IF ~pricePrecision.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(pricePrecision.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQty == ReadBytes(unitOfMeasure.rest, 8) IN IF ~unitOfMeasureQty.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(unitOfMeasureQty.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET userDefinedInstrument == ReadBytes(maxPriceVariation.rest, 1) IN IF ~userDefinedInstrument.ok THEN Fail ELSE
    LET financialInstrumentFullName == ReadBytes(userDefinedInstrument.rest, 35) IN IF ~financialInstrumentFullName.ok THEN Fail ELSE
    LET fxCurrencySymbol == ReadBytes(financialInstrumentFullName.rest, 7) IN IF ~fxCurrencySymbol.ok THEN Fail ELSE
    LET settlType == ReadBytes(fxCurrencySymbol.rest, 3) IN IF ~settlType.ok THEN Fail ELSE
    LET interveningDays == ReadBytes(settlType.rest, 2) IN IF ~interveningDays.ok THEN Fail ELSE
    LET fxBenchmarkRateFix == ReadBytes(interveningDays.rest, 20) IN IF ~fxBenchmarkRateFix.ok THEN Fail ELSE
    LET rateSource == ReadBytes(fxBenchmarkRateFix.rest, 12) IN IF ~rateSource.ok THEN Fail ELSE
    LET fixRateLocalTime == ReadBytes(rateSource.rest, 8) IN IF ~fixRateLocalTime.ok THEN Fail ELSE
    LET fixRateLocalTimeZone == ReadBytes(fixRateLocalTime.rest, 20) IN IF ~fixRateLocalTimeZone.ok THEN Fail ELSE
    LET minQuoteLife == ReadBytes(fixRateLocalTimeZone.rest, 4) IN IF ~minQuoteLife.ok THEN Fail ELSE
    LET maxPriceDiscretionOffset == ReadBytes(minQuoteLife.rest, 8) IN IF ~maxPriceDiscretionOffset.ok THEN Fail ELSE
    LET instrumentGuid == ReadBytes(maxPriceDiscretionOffset.rest, 8) IN IF ~instrumentGuid.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear4(instrumentGuid.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET settlementLocale == ReadBytes(maturityMonthYear.rest, 8) IN IF ~settlementLocale.ok THEN Fail ELSE
    LET altMinPriceIncrement == ReadBytes(settlementLocale.rest, 8) IN IF ~altMinPriceIncrement.ok THEN Fail ELSE
    LET altMinQuoteLife == ReadBytes(altMinPriceIncrement.rest, 4) IN IF ~altMinQuoteLife.ok THEN Fail ELSE
    LET altPriceIncrementConstraint == ReadBytes(altMinQuoteLife.rest, 8) IN IF ~altPriceIncrementConstraint.ok THEN Fail ELSE
    LET maxBidAskConstraint == ReadBytes(altPriceIncrementConstraint.rest, 8) IN IF ~maxBidAskConstraint.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups6(maxBidAskConstraint.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET feedTypesGroups == DecodeFeedTypesGroups6(eventsGroups.rest) IN IF ~feedTypesGroups.ok THEN Fail ELSE
    LET instAttribGroups == DecodeInstAttribGroups6(feedTypesGroups.rest) IN IF ~instAttribGroups.ok THEN Fail ELSE
    LET fxLotTypeRulesGroups == DecodeFxLotTypeRulesGroups(instAttribGroups.rest) IN IF ~fxLotTypeRulesGroups.ok THEN Fail ELSE
    LET tradingSessionsGroups == DecodeTradingSessionsGroups(fxLotTypeRulesGroups.rest) IN IF ~tradingSessionsGroups.ok THEN Fail ELSE
    Ok([ matchEventIndicator         |-> matchEventIndicator.value,
         totNumReportsOptional       |-> totNumReportsOptional.value,
         securityUpdateAction        |-> securityUpdateAction.value,
         lastUpdateTime              |-> lastUpdateTime.value,
         mdSecurityTradingStatus     |-> mdSecurityTradingStatus.value,
         applId                      |-> applId.value,
         marketSegmentId             |-> marketSegmentId.value,
         underlyingProduct           |-> underlyingProduct.value,
         securityExchange            |-> securityExchange.value,
         securityGroup               |-> securityGroup.value,
         asset                       |-> asset.value,
         symbol                      |-> symbol.value,
         securityId                  |-> securityId.value,
         securityType                |-> securityType.value,
         cfiCode                     |-> cfiCode.value,
         currency                    |-> currency.value,
         settlCurrency               |-> settlCurrency.value,
         priceQuoteCurrency          |-> priceQuoteCurrency.value,
         matchAlgorithm              |-> matchAlgorithm.value,
         minTradeVol                 |-> minTradeVol.value,
         maxTradeVol                 |-> maxTradeVol.value,
         minPriceIncrementEx         |-> minPriceIncrementEx.value,
         displayFactor               |-> displayFactor.value,
         pricePrecision              |-> pricePrecision.value,
         unitOfMeasure               |-> unitOfMeasure.value,
         unitOfMeasureQty            |-> unitOfMeasureQty.value,
         highLimitPrice              |-> highLimitPrice.value,
         lowLimitPrice               |-> lowLimitPrice.value,
         maxPriceVariation           |-> maxPriceVariation.value,
         userDefinedInstrument       |-> userDefinedInstrument.value,
         financialInstrumentFullName |-> financialInstrumentFullName.value,
         fxCurrencySymbol            |-> fxCurrencySymbol.value,
         settlType                   |-> settlType.value,
         interveningDays             |-> interveningDays.value,
         fxBenchmarkRateFix          |-> fxBenchmarkRateFix.value,
         rateSource                  |-> rateSource.value,
         fixRateLocalTime            |-> fixRateLocalTime.value,
         fixRateLocalTimeZone        |-> fixRateLocalTimeZone.value,
         minQuoteLife                |-> minQuoteLife.value,
         maxPriceDiscretionOffset    |-> maxPriceDiscretionOffset.value,
         instrumentGuid              |-> instrumentGuid.value,
         maturityMonthYear           |-> maturityMonthYear.value,
         settlementLocale            |-> settlementLocale.value,
         altMinPriceIncrement        |-> altMinPriceIncrement.value,
         altMinQuoteLife             |-> altMinQuoteLife.value,
         altPriceIncrementConstraint |-> altPriceIncrementConstraint.value,
         maxBidAskConstraint         |-> maxBidAskConstraint.value,
         eventsGroups                |-> eventsGroups.value,
         feedTypesGroups             |-> feedTypesGroups.value,
         instAttribGroups            |-> instAttribGroups.value,
         fxLotTypeRulesGroups        |-> fxLotTypeRulesGroups.value,
         tradingSessionsGroups       |-> tradingSessionsGroups.value ], tradingSessionsGroups.rest)

ZeroMdInstrumentDefinitionFx ==
    [ matchEventIndicator         |-> [i \in 1 .. 1 |-> 0],
      totNumReportsOptional       |-> [i \in 1 .. 4 |-> 0],
      securityUpdateAction        |-> [i \in 1 .. 1 |-> 0],
      lastUpdateTime              |-> [i \in 1 .. 8 |-> 0],
      mdSecurityTradingStatus     |-> [i \in 1 .. 1 |-> 0],
      applId                      |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 1 |-> 0],
      underlyingProduct           |-> [i \in 1 .. 1 |-> 0],
      securityExchange            |-> [i \in 1 .. 4 |-> 0],
      securityGroup               |-> [i \in 1 .. 6 |-> 0],
      asset                       |-> [i \in 1 .. 6 |-> 0],
      symbol                      |-> [i \in 1 .. 20 |-> 0],
      securityId                  |-> [i \in 1 .. 4 |-> 0],
      securityType                |-> [i \in 1 .. 6 |-> 0],
      cfiCode                     |-> [i \in 1 .. 6 |-> 0],
      currency                    |-> [i \in 1 .. 3 |-> 0],
      settlCurrency               |-> [i \in 1 .. 3 |-> 0],
      priceQuoteCurrency          |-> [i \in 1 .. 3 |-> 0],
      matchAlgorithm              |-> [i \in 1 .. 1 |-> 0],
      minTradeVol                 |-> [i \in 1 .. 4 |-> 0],
      maxTradeVol                 |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementEx         |-> [i \in 1 .. 8 |-> 0],
      displayFactor               |-> [i \in 1 .. 8 |-> 0],
      pricePrecision              |-> [i \in 1 .. 1 |-> 0],
      unitOfMeasure               |-> [i \in 1 .. 30 |-> 0],
      unitOfMeasureQty            |-> [i \in 1 .. 8 |-> 0],
      highLimitPrice              |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice               |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation           |-> [i \in 1 .. 8 |-> 0],
      userDefinedInstrument       |-> [i \in 1 .. 1 |-> 0],
      financialInstrumentFullName |-> [i \in 1 .. 35 |-> 0],
      fxCurrencySymbol            |-> [i \in 1 .. 7 |-> 0],
      settlType                   |-> [i \in 1 .. 3 |-> 0],
      interveningDays             |-> [i \in 1 .. 2 |-> 0],
      fxBenchmarkRateFix          |-> [i \in 1 .. 20 |-> 0],
      rateSource                  |-> [i \in 1 .. 12 |-> 0],
      fixRateLocalTime            |-> [i \in 1 .. 8 |-> 0],
      fixRateLocalTimeZone        |-> [i \in 1 .. 20 |-> 0],
      minQuoteLife                |-> [i \in 1 .. 4 |-> 0],
      maxPriceDiscretionOffset    |-> [i \in 1 .. 8 |-> 0],
      instrumentGuid              |-> [i \in 1 .. 8 |-> 0],
      maturityMonthYear           |-> ZeroMaturityMonthYear4,
      settlementLocale            |-> [i \in 1 .. 8 |-> 0],
      altMinPriceIncrement        |-> [i \in 1 .. 8 |-> 0],
      altMinQuoteLife             |-> [i \in 1 .. 4 |-> 0],
      altPriceIncrementConstraint |-> [i \in 1 .. 8 |-> 0],
      maxBidAskConstraint         |-> [i \in 1 .. 8 |-> 0],
      eventsGroups                |-> ZeroEventsGroups6,
      feedTypesGroups             |-> ZeroFeedTypesGroups6,
      instAttribGroups            |-> ZeroInstAttribGroups6,
      fxLotTypeRulesGroups        |-> ZeroFxLotTypeRulesGroups,
      tradingSessionsGroups       |-> ZeroTradingSessionsGroups ]

(* Md Instrument Definition Fx at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionFx ==
    { ZeroMdInstrumentDefinitionFx }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.totNumReportsOptional = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.underlyingProduct = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.securityGroup = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.securityType = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.priceQuoteCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.minTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.maxTradeVol = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.minPriceIncrementEx = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.displayFactor = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.pricePrecision = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.unitOfMeasureQty = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.userDefinedInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.financialInstrumentFullName = one] : one \in Sample(35) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.fxCurrencySymbol = one] : one \in Sample(7) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.settlType = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.interveningDays = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.fxBenchmarkRateFix = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.rateSource = one] : one \in Sample(12) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.fixRateLocalTime = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.fixRateLocalTimeZone = one] : one \in Sample(20) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.minQuoteLife = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.maxPriceDiscretionOffset = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.instrumentGuid = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear4 }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.settlementLocale = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.altMinPriceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.altMinQuoteLife = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.altPriceIncrementConstraint = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.maxBidAskConstraint = one] : one \in Sample(8) }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups6 }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.feedTypesGroups = one] : one \in CheckedFeedTypesGroups6 }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.instAttribGroups = one] : one \in CheckedInstAttribGroups6 }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.fxLotTypeRulesGroups = one] : one \in CheckedFxLotTypeRulesGroups }
        \cup { [ZeroMdInstrumentDefinitionFx EXCEPT !.tradingSessionsGroups = one] : one \in CheckedTradingSessionsGroups }

(***************************************************************************)
(* Incremental Refresh Book Long Group: 32 bytes                           *)
(***************************************************************************)

IncrementalRefreshBookLongGroup ==
    [ mdEntryPxOptionalEx    : Sample(8),
      mdEntrySizeOptional    : Sample(8),
      securityId             : Sample(4),
      rptSeq                 : Sample(4),
      numberOfOrdersOptional : Sample(4),
      mdPriceLevel           : Sample(1),
      mdUpdateAction         : Sample(1),
      mdEntryTypeBook        : Sample(1),
      padding1               : Sample(1) ]

EncodeIncrementalRefreshBookLongGroup(message) ==
    message.mdEntryPxOptionalEx
        \o message.mdEntrySizeOptional
        \o message.securityId
        \o message.rptSeq
        \o message.numberOfOrdersOptional
        \o message.mdPriceLevel
        \o message.mdUpdateAction
        \o message.mdEntryTypeBook
        \o message.padding1

DecodeIncrementalRefreshBookLongGroup(bytes) ==
    LET mdEntryPxOptionalEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxOptionalEx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySizeOptional.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET numberOfOrdersOptional == ReadBytes(rptSeq.rest, 4) IN IF ~numberOfOrdersOptional.ok THEN Fail ELSE
    LET mdPriceLevel == ReadBytes(numberOfOrdersOptional.rest, 1) IN IF ~mdPriceLevel.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(mdPriceLevel.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryTypeBook == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryTypeBook.ok THEN Fail ELSE
    LET padding1 == ReadBytes(mdEntryTypeBook.rest, 1) IN IF ~padding1.ok THEN Fail ELSE
    Ok([ mdEntryPxOptionalEx    |-> mdEntryPxOptionalEx.value,
         mdEntrySizeOptional    |-> mdEntrySizeOptional.value,
         securityId             |-> securityId.value,
         rptSeq                 |-> rptSeq.value,
         numberOfOrdersOptional |-> numberOfOrdersOptional.value,
         mdPriceLevel           |-> mdPriceLevel.value,
         mdUpdateAction         |-> mdUpdateAction.value,
         mdEntryTypeBook        |-> mdEntryTypeBook.value,
         padding1               |-> padding1.value ], padding1.rest)

ZeroIncrementalRefreshBookLongGroup ==
    [ mdEntryPxOptionalEx    |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional    |-> [i \in 1 .. 8 |-> 0],
      securityId             |-> [i \in 1 .. 4 |-> 0],
      rptSeq                 |-> [i \in 1 .. 4 |-> 0],
      numberOfOrdersOptional |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevel           |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction         |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypeBook        |-> [i \in 1 .. 1 |-> 0],
      padding1               |-> [i \in 1 .. 1 |-> 0] ]

(* Incremental Refresh Book Long Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookLongGroup ==
    { ZeroIncrementalRefreshBookLongGroup }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.numberOfOrdersOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.mdPriceLevel = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.mdEntryTypeBook = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookLongGroup EXCEPT !.padding1 = one] : one \in Sample(1) }

(* A run of Incremental Refresh Book Long Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshBookLongGroupList(_)
EncodeIncrementalRefreshBookLongGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshBookLongGroup(Head(messages)) \o EncodeIncrementalRefreshBookLongGroupList(Tail(messages))

(* As many Incremental Refresh Book Long Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshBookLongGroupList(_, _)
ReadIncrementalRefreshBookLongGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshBookLongGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshBookLongGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Book Long Group of each kind, for the lists that carry them *)
OneIncrementalRefreshBookLongGroup == { ZeroIncrementalRefreshBookLongGroup }

(***************************************************************************)
(* Incremental Refresh Book Long Groups                                    *)
(***************************************************************************)

IncrementalRefreshBookLongGroups ==
    [ blockLength                     : Sample(2),
      incrementalRefreshBookLongGroup : SampleLists(OneIncrementalRefreshBookLongGroup) ]

EncodeIncrementalRefreshBookLongGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshBookLongGroup), 1)
        \o EncodeIncrementalRefreshBookLongGroupList(message.incrementalRefreshBookLongGroup)

DecodeIncrementalRefreshBookLongGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshBookLongGroup == ReadIncrementalRefreshBookLongGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshBookLongGroup.ok THEN Fail ELSE
    Ok([ blockLength                     |-> blockLength.value,
         incrementalRefreshBookLongGroup |-> incrementalRefreshBookLongGroup.value ], incrementalRefreshBookLongGroup.rest)

ZeroIncrementalRefreshBookLongGroups ==
    [ blockLength                     |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshBookLongGroup |-> << >> ]

(* Incremental Refresh Book Long Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookLongGroups ==
    { ZeroIncrementalRefreshBookLongGroups }
        \cup { [ZeroIncrementalRefreshBookLongGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshBookLongGroups EXCEPT !.incrementalRefreshBookLongGroup = one] : one \in SampleLists(OneIncrementalRefreshBookLongGroup) }

(***************************************************************************)
(* Incremental Refresh Book Order Id Group: 24 bytes                       *)
(***************************************************************************)

IncrementalRefreshBookOrderIdGroup2 ==
    [ orderId                 : Sample(8),
      mdOrderPriorityOptional : Sample(8),
      mdDisplayQtyOptional    : Sample(4),
      referenceId             : Sample(1),
      orderUpdateAction       : Sample(1),
      padding2                : Sample(2) ]

EncodeIncrementalRefreshBookOrderIdGroup2(message) ==
    message.orderId
        \o message.mdOrderPriorityOptional
        \o message.mdDisplayQtyOptional
        \o message.referenceId
        \o message.orderUpdateAction
        \o message.padding2

DecodeIncrementalRefreshBookOrderIdGroup2(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET mdOrderPriorityOptional == ReadBytes(orderId.rest, 8) IN IF ~mdOrderPriorityOptional.ok THEN Fail ELSE
    LET mdDisplayQtyOptional == ReadBytes(mdOrderPriorityOptional.rest, 4) IN IF ~mdDisplayQtyOptional.ok THEN Fail ELSE
    LET referenceId == ReadBytes(mdDisplayQtyOptional.rest, 1) IN IF ~referenceId.ok THEN Fail ELSE
    LET orderUpdateAction == ReadBytes(referenceId.rest, 1) IN IF ~orderUpdateAction.ok THEN Fail ELSE
    LET padding2 == ReadBytes(orderUpdateAction.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    Ok([ orderId                 |-> orderId.value,
         mdOrderPriorityOptional |-> mdOrderPriorityOptional.value,
         mdDisplayQtyOptional    |-> mdDisplayQtyOptional.value,
         referenceId             |-> referenceId.value,
         orderUpdateAction       |-> orderUpdateAction.value,
         padding2                |-> padding2.value ], padding2.rest)

ZeroIncrementalRefreshBookOrderIdGroup2 ==
    [ orderId                 |-> [i \in 1 .. 8 |-> 0],
      mdOrderPriorityOptional |-> [i \in 1 .. 8 |-> 0],
      mdDisplayQtyOptional    |-> [i \in 1 .. 4 |-> 0],
      referenceId             |-> [i \in 1 .. 1 |-> 0],
      orderUpdateAction       |-> [i \in 1 .. 1 |-> 0],
      padding2                |-> [i \in 1 .. 2 |-> 0] ]

(* Incremental Refresh Book Order Id Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookOrderIdGroup2 ==
    { ZeroIncrementalRefreshBookOrderIdGroup2 }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup2 EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup2 EXCEPT !.mdOrderPriorityOptional = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup2 EXCEPT !.mdDisplayQtyOptional = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup2 EXCEPT !.referenceId = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup2 EXCEPT !.orderUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroup2 EXCEPT !.padding2 = one] : one \in Sample(2) }

(* A run of Incremental Refresh Book Order Id Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshBookOrderIdGroup2List(_)
EncodeIncrementalRefreshBookOrderIdGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshBookOrderIdGroup2(Head(messages)) \o EncodeIncrementalRefreshBookOrderIdGroup2List(Tail(messages))

(* As many Incremental Refresh Book Order Id Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshBookOrderIdGroup2List(_, _)
ReadIncrementalRefreshBookOrderIdGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshBookOrderIdGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshBookOrderIdGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Book Order Id Group of each kind, for the lists that carry them *)
OneIncrementalRefreshBookOrderIdGroup2 == { ZeroIncrementalRefreshBookOrderIdGroup2 }

(***************************************************************************)
(* Incremental Refresh Book Order Id Groups                                *)
(***************************************************************************)

IncrementalRefreshBookOrderIdGroups2 ==
    [ blockLength                        : Sample(2),
      padding5                           : Sample(5),
      incrementalRefreshBookOrderIdGroup : SampleLists(OneIncrementalRefreshBookOrderIdGroup2) ]

EncodeIncrementalRefreshBookOrderIdGroups2(message) ==
    message.blockLength
        \o message.padding5
        \o EncodeUIntBE(Len(message.incrementalRefreshBookOrderIdGroup), 1)
        \o EncodeIncrementalRefreshBookOrderIdGroup2List(message.incrementalRefreshBookOrderIdGroup)

DecodeIncrementalRefreshBookOrderIdGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET padding5 == ReadBytes(blockLength.rest, 5) IN IF ~padding5.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(padding5.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshBookOrderIdGroup == ReadIncrementalRefreshBookOrderIdGroup2List(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshBookOrderIdGroup.ok THEN Fail ELSE
    Ok([ blockLength                        |-> blockLength.value,
         padding5                           |-> padding5.value,
         incrementalRefreshBookOrderIdGroup |-> incrementalRefreshBookOrderIdGroup.value ], incrementalRefreshBookOrderIdGroup.rest)

ZeroIncrementalRefreshBookOrderIdGroups2 ==
    [ blockLength                        |-> [i \in 1 .. 2 |-> 0],
      padding5                           |-> [i \in 1 .. 5 |-> 0],
      incrementalRefreshBookOrderIdGroup |-> << >> ]

(* Incremental Refresh Book Order Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshBookOrderIdGroups2 ==
    { ZeroIncrementalRefreshBookOrderIdGroups2 }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroups2 EXCEPT !.padding5 = one] : one \in Sample(5) }
        \cup { [ZeroIncrementalRefreshBookOrderIdGroups2 EXCEPT !.incrementalRefreshBookOrderIdGroup = one] : one \in SampleLists(OneIncrementalRefreshBookOrderIdGroup2) }

(***************************************************************************)
(* Md Incremental Refresh Book Long Qty                                    *)
(***************************************************************************)

MdIncrementalRefreshBookLongQty ==
    [ transactTime                        : Sample(8),
      matchEventIndicator                 : Sample(1),
      padding2                            : Sample(2),
      incrementalRefreshBookLongGroups    : IncrementalRefreshBookLongGroups,
      incrementalRefreshBookOrderIdGroups : IncrementalRefreshBookOrderIdGroups2 ]

EncodeMdIncrementalRefreshBookLongQty(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshBookLongGroups(message.incrementalRefreshBookLongGroups)
        \o EncodeIncrementalRefreshBookOrderIdGroups2(message.incrementalRefreshBookOrderIdGroups)

DecodeMdIncrementalRefreshBookLongQty(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshBookLongGroups == DecodeIncrementalRefreshBookLongGroups(padding2.rest) IN IF ~incrementalRefreshBookLongGroups.ok THEN Fail ELSE
    LET incrementalRefreshBookOrderIdGroups == DecodeIncrementalRefreshBookOrderIdGroups2(incrementalRefreshBookLongGroups.rest) IN IF ~incrementalRefreshBookOrderIdGroups.ok THEN Fail ELSE
    Ok([ transactTime                        |-> transactTime.value,
         matchEventIndicator                 |-> matchEventIndicator.value,
         padding2                            |-> padding2.value,
         incrementalRefreshBookLongGroups    |-> incrementalRefreshBookLongGroups.value,
         incrementalRefreshBookOrderIdGroups |-> incrementalRefreshBookOrderIdGroups.value ], incrementalRefreshBookOrderIdGroups.rest)

ZeroMdIncrementalRefreshBookLongQty ==
    [ transactTime                        |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                 |-> [i \in 1 .. 1 |-> 0],
      padding2                            |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshBookLongGroups    |-> ZeroIncrementalRefreshBookLongGroups,
      incrementalRefreshBookOrderIdGroups |-> ZeroIncrementalRefreshBookOrderIdGroups2 ]

(* Md Incremental Refresh Book Long Qty at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshBookLongQty ==
    { ZeroMdIncrementalRefreshBookLongQty }
        \cup { [ZeroMdIncrementalRefreshBookLongQty EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshBookLongQty EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshBookLongQty EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshBookLongQty EXCEPT !.incrementalRefreshBookLongGroups = one] : one \in CheckedIncrementalRefreshBookLongGroups }
        \cup { [ZeroMdIncrementalRefreshBookLongQty EXCEPT !.incrementalRefreshBookOrderIdGroups = one] : one \in CheckedIncrementalRefreshBookOrderIdGroups2 }

(***************************************************************************)
(* Incremental Refresh Trade Summary Long Group: 40 bytes                  *)
(***************************************************************************)

IncrementalRefreshTradeSummaryLongGroup ==
    [ mdEntryPxEx    : Sample(8),
      mdEntrySize    : Sample(8),
      securityId     : Sample(4),
      rptSeq         : Sample(4),
      numberOfOrders : Sample(4),
      mdTradeEntry   : Sample(4),
      aggressorSide  : Sample(1),
      mdUpdateAction : Sample(1),
      padding6       : Sample(6) ]

EncodeIncrementalRefreshTradeSummaryLongGroup(message) ==
    message.mdEntryPxEx
        \o message.mdEntrySize
        \o message.securityId
        \o message.rptSeq
        \o message.numberOfOrders
        \o message.mdTradeEntry
        \o message.aggressorSide
        \o message.mdUpdateAction
        \o message.padding6

DecodeIncrementalRefreshTradeSummaryLongGroup(bytes) ==
    LET mdEntryPxEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxEx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPxEx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySize.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(rptSeq.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET mdTradeEntry == ReadBytes(numberOfOrders.rest, 4) IN IF ~mdTradeEntry.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(mdTradeEntry.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(aggressorSide.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET padding6 == ReadBytes(mdUpdateAction.rest, 6) IN IF ~padding6.ok THEN Fail ELSE
    Ok([ mdEntryPxEx    |-> mdEntryPxEx.value,
         mdEntrySize    |-> mdEntrySize.value,
         securityId     |-> securityId.value,
         rptSeq         |-> rptSeq.value,
         numberOfOrders |-> numberOfOrders.value,
         mdTradeEntry   |-> mdTradeEntry.value,
         aggressorSide  |-> aggressorSide.value,
         mdUpdateAction |-> mdUpdateAction.value,
         padding6       |-> padding6.value ], padding6.rest)

ZeroIncrementalRefreshTradeSummaryLongGroup ==
    [ mdEntryPxEx    |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      securityId     |-> [i \in 1 .. 4 |-> 0],
      rptSeq         |-> [i \in 1 .. 4 |-> 0],
      numberOfOrders |-> [i \in 1 .. 4 |-> 0],
      mdTradeEntry   |-> [i \in 1 .. 4 |-> 0],
      aggressorSide  |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction |-> [i \in 1 .. 1 |-> 0],
      padding6       |-> [i \in 1 .. 6 |-> 0] ]

(* Incremental Refresh Trade Summary Long Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryLongGroup ==
    { ZeroIncrementalRefreshTradeSummaryLongGroup }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.mdEntryPxEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.mdTradeEntry = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroup EXCEPT !.padding6 = one] : one \in Sample(6) }

(* A run of Incremental Refresh Trade Summary Long Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshTradeSummaryLongGroupList(_)
EncodeIncrementalRefreshTradeSummaryLongGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshTradeSummaryLongGroup(Head(messages)) \o EncodeIncrementalRefreshTradeSummaryLongGroupList(Tail(messages))

(* As many Incremental Refresh Trade Summary Long Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshTradeSummaryLongGroupList(_, _)
ReadIncrementalRefreshTradeSummaryLongGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshTradeSummaryLongGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshTradeSummaryLongGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Trade Summary Long Group of each kind, for the lists that carry them *)
OneIncrementalRefreshTradeSummaryLongGroup == { ZeroIncrementalRefreshTradeSummaryLongGroup }

(***************************************************************************)
(* Incremental Refresh Trade Summary Long Groups                           *)
(***************************************************************************)

IncrementalRefreshTradeSummaryLongGroups ==
    [ blockLength                             : Sample(2),
      incrementalRefreshTradeSummaryLongGroup : SampleLists(OneIncrementalRefreshTradeSummaryLongGroup) ]

EncodeIncrementalRefreshTradeSummaryLongGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshTradeSummaryLongGroup), 1)
        \o EncodeIncrementalRefreshTradeSummaryLongGroupList(message.incrementalRefreshTradeSummaryLongGroup)

DecodeIncrementalRefreshTradeSummaryLongGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryLongGroup == ReadIncrementalRefreshTradeSummaryLongGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshTradeSummaryLongGroup.ok THEN Fail ELSE
    Ok([ blockLength                             |-> blockLength.value,
         incrementalRefreshTradeSummaryLongGroup |-> incrementalRefreshTradeSummaryLongGroup.value ], incrementalRefreshTradeSummaryLongGroup.rest)

ZeroIncrementalRefreshTradeSummaryLongGroups ==
    [ blockLength                             |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshTradeSummaryLongGroup |-> << >> ]

(* Incremental Refresh Trade Summary Long Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryLongGroups ==
    { ZeroIncrementalRefreshTradeSummaryLongGroups }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshTradeSummaryLongGroups EXCEPT !.incrementalRefreshTradeSummaryLongGroup = one] : one \in SampleLists(OneIncrementalRefreshTradeSummaryLongGroup) }

(***************************************************************************)
(* Incremental Refresh Trade Summary Order Id Group: 16 bytes              *)
(***************************************************************************)

IncrementalRefreshTradeSummaryOrderIdGroup2 ==
    [ orderId  : Sample(8),
      lastQty  : Sample(4),
      padding4 : Sample(4) ]

EncodeIncrementalRefreshTradeSummaryOrderIdGroup2(message) ==
    message.orderId
        \o message.lastQty
        \o message.padding4

DecodeIncrementalRefreshTradeSummaryOrderIdGroup2(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET lastQty == ReadBytes(orderId.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET padding4 == ReadBytes(lastQty.rest, 4) IN IF ~padding4.ok THEN Fail ELSE
    Ok([ orderId  |-> orderId.value,
         lastQty  |-> lastQty.value,
         padding4 |-> padding4.value ], padding4.rest)

ZeroIncrementalRefreshTradeSummaryOrderIdGroup2 ==
    [ orderId  |-> [i \in 1 .. 8 |-> 0],
      lastQty  |-> [i \in 1 .. 4 |-> 0],
      padding4 |-> [i \in 1 .. 4 |-> 0] ]

(* Incremental Refresh Trade Summary Order Id Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryOrderIdGroup2 ==
    { ZeroIncrementalRefreshTradeSummaryOrderIdGroup2 }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroup2 EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroup2 EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroup2 EXCEPT !.padding4 = one] : one \in Sample(4) }

(* A run of Incremental Refresh Trade Summary Order Id Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshTradeSummaryOrderIdGroup2List(_)
EncodeIncrementalRefreshTradeSummaryOrderIdGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshTradeSummaryOrderIdGroup2(Head(messages)) \o EncodeIncrementalRefreshTradeSummaryOrderIdGroup2List(Tail(messages))

(* As many Incremental Refresh Trade Summary Order Id Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshTradeSummaryOrderIdGroup2List(_, _)
ReadIncrementalRefreshTradeSummaryOrderIdGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshTradeSummaryOrderIdGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshTradeSummaryOrderIdGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Trade Summary Order Id Group of each kind, for the lists that carry them *)
OneIncrementalRefreshTradeSummaryOrderIdGroup2 == { ZeroIncrementalRefreshTradeSummaryOrderIdGroup2 }

(***************************************************************************)
(* Incremental Refresh Trade Summary Order Id Groups                       *)
(***************************************************************************)

IncrementalRefreshTradeSummaryOrderIdGroups2 ==
    [ blockLength                                : Sample(2),
      padding5                                   : Sample(5),
      incrementalRefreshTradeSummaryOrderIdGroup : SampleLists(OneIncrementalRefreshTradeSummaryOrderIdGroup2) ]

EncodeIncrementalRefreshTradeSummaryOrderIdGroups2(message) ==
    message.blockLength
        \o message.padding5
        \o EncodeUIntBE(Len(message.incrementalRefreshTradeSummaryOrderIdGroup), 1)
        \o EncodeIncrementalRefreshTradeSummaryOrderIdGroup2List(message.incrementalRefreshTradeSummaryOrderIdGroup)

DecodeIncrementalRefreshTradeSummaryOrderIdGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET padding5 == ReadBytes(blockLength.rest, 5) IN IF ~padding5.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(padding5.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryOrderIdGroup == ReadIncrementalRefreshTradeSummaryOrderIdGroup2List(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshTradeSummaryOrderIdGroup.ok THEN Fail ELSE
    Ok([ blockLength                                |-> blockLength.value,
         padding5                                   |-> padding5.value,
         incrementalRefreshTradeSummaryOrderIdGroup |-> incrementalRefreshTradeSummaryOrderIdGroup.value ], incrementalRefreshTradeSummaryOrderIdGroup.rest)

ZeroIncrementalRefreshTradeSummaryOrderIdGroups2 ==
    [ blockLength                                |-> [i \in 1 .. 2 |-> 0],
      padding5                                   |-> [i \in 1 .. 5 |-> 0],
      incrementalRefreshTradeSummaryOrderIdGroup |-> << >> ]

(* Incremental Refresh Trade Summary Order Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshTradeSummaryOrderIdGroups2 ==
    { ZeroIncrementalRefreshTradeSummaryOrderIdGroups2 }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroups2 EXCEPT !.padding5 = one] : one \in Sample(5) }
        \cup { [ZeroIncrementalRefreshTradeSummaryOrderIdGroups2 EXCEPT !.incrementalRefreshTradeSummaryOrderIdGroup = one] : one \in SampleLists(OneIncrementalRefreshTradeSummaryOrderIdGroup2) }

(***************************************************************************)
(* Md Incremental Refresh Trade Summary Long Qty                           *)
(***************************************************************************)

MdIncrementalRefreshTradeSummaryLongQty ==
    [ transactTime                                : Sample(8),
      matchEventIndicator                         : Sample(1),
      padding2                                    : Sample(2),
      incrementalRefreshTradeSummaryLongGroups    : IncrementalRefreshTradeSummaryLongGroups,
      incrementalRefreshTradeSummaryOrderIdGroups : IncrementalRefreshTradeSummaryOrderIdGroups2 ]

EncodeMdIncrementalRefreshTradeSummaryLongQty(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshTradeSummaryLongGroups(message.incrementalRefreshTradeSummaryLongGroups)
        \o EncodeIncrementalRefreshTradeSummaryOrderIdGroups2(message.incrementalRefreshTradeSummaryOrderIdGroups)

DecodeMdIncrementalRefreshTradeSummaryLongQty(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryLongGroups == DecodeIncrementalRefreshTradeSummaryLongGroups(padding2.rest) IN IF ~incrementalRefreshTradeSummaryLongGroups.ok THEN Fail ELSE
    LET incrementalRefreshTradeSummaryOrderIdGroups == DecodeIncrementalRefreshTradeSummaryOrderIdGroups2(incrementalRefreshTradeSummaryLongGroups.rest) IN IF ~incrementalRefreshTradeSummaryOrderIdGroups.ok THEN Fail ELSE
    Ok([ transactTime                                |-> transactTime.value,
         matchEventIndicator                         |-> matchEventIndicator.value,
         padding2                                    |-> padding2.value,
         incrementalRefreshTradeSummaryLongGroups    |-> incrementalRefreshTradeSummaryLongGroups.value,
         incrementalRefreshTradeSummaryOrderIdGroups |-> incrementalRefreshTradeSummaryOrderIdGroups.value ], incrementalRefreshTradeSummaryOrderIdGroups.rest)

ZeroMdIncrementalRefreshTradeSummaryLongQty ==
    [ transactTime                                |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                         |-> [i \in 1 .. 1 |-> 0],
      padding2                                    |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshTradeSummaryLongGroups    |-> ZeroIncrementalRefreshTradeSummaryLongGroups,
      incrementalRefreshTradeSummaryOrderIdGroups |-> ZeroIncrementalRefreshTradeSummaryOrderIdGroups2 ]

(* Md Incremental Refresh Trade Summary Long Qty at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshTradeSummaryLongQty ==
    { ZeroMdIncrementalRefreshTradeSummaryLongQty }
        \cup { [ZeroMdIncrementalRefreshTradeSummaryLongQty EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshTradeSummaryLongQty EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshTradeSummaryLongQty EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshTradeSummaryLongQty EXCEPT !.incrementalRefreshTradeSummaryLongGroups = one] : one \in CheckedIncrementalRefreshTradeSummaryLongGroups }
        \cup { [ZeroMdIncrementalRefreshTradeSummaryLongQty EXCEPT !.incrementalRefreshTradeSummaryOrderIdGroups = one] : one \in CheckedIncrementalRefreshTradeSummaryOrderIdGroups2 }

(***************************************************************************)
(* Incremental Refresh Volume Long Group: 24 bytes                         *)
(***************************************************************************)

IncrementalRefreshVolumeLongGroup ==
    [ mdEntrySize    : Sample(8),
      securityId     : Sample(4),
      rptSeq         : Sample(4),
      mdUpdateAction : Sample(1),
      padding7       : Sample(7) ]

EncodeIncrementalRefreshVolumeLongGroup(message) ==
    message.mdEntrySize
        \o message.securityId
        \o message.rptSeq
        \o message.mdUpdateAction
        \o message.padding7

DecodeIncrementalRefreshVolumeLongGroup(bytes) ==
    LET mdEntrySize == ReadBytes(bytes, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySize.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(rptSeq.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET padding7 == ReadBytes(mdUpdateAction.rest, 7) IN IF ~padding7.ok THEN Fail ELSE
    Ok([ mdEntrySize    |-> mdEntrySize.value,
         securityId     |-> securityId.value,
         rptSeq         |-> rptSeq.value,
         mdUpdateAction |-> mdUpdateAction.value,
         padding7       |-> padding7.value ], padding7.rest)

ZeroIncrementalRefreshVolumeLongGroup ==
    [ mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      securityId     |-> [i \in 1 .. 4 |-> 0],
      rptSeq         |-> [i \in 1 .. 4 |-> 0],
      mdUpdateAction |-> [i \in 1 .. 1 |-> 0],
      padding7       |-> [i \in 1 .. 7 |-> 0] ]

(* Incremental Refresh Volume Long Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshVolumeLongGroup ==
    { ZeroIncrementalRefreshVolumeLongGroup }
        \cup { [ZeroIncrementalRefreshVolumeLongGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshVolumeLongGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshVolumeLongGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshVolumeLongGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshVolumeLongGroup EXCEPT !.padding7 = one] : one \in Sample(7) }

(* A run of Incremental Refresh Volume Long Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshVolumeLongGroupList(_)
EncodeIncrementalRefreshVolumeLongGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshVolumeLongGroup(Head(messages)) \o EncodeIncrementalRefreshVolumeLongGroupList(Tail(messages))

(* As many Incremental Refresh Volume Long Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshVolumeLongGroupList(_, _)
ReadIncrementalRefreshVolumeLongGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshVolumeLongGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshVolumeLongGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Volume Long Group of each kind, for the lists that carry them *)
OneIncrementalRefreshVolumeLongGroup == { ZeroIncrementalRefreshVolumeLongGroup }

(***************************************************************************)
(* Incremental Refresh Volume Long Groups                                  *)
(***************************************************************************)

IncrementalRefreshVolumeLongGroups ==
    [ blockLength                       : Sample(2),
      incrementalRefreshVolumeLongGroup : SampleLists(OneIncrementalRefreshVolumeLongGroup) ]

EncodeIncrementalRefreshVolumeLongGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshVolumeLongGroup), 1)
        \o EncodeIncrementalRefreshVolumeLongGroupList(message.incrementalRefreshVolumeLongGroup)

DecodeIncrementalRefreshVolumeLongGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshVolumeLongGroup == ReadIncrementalRefreshVolumeLongGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshVolumeLongGroup.ok THEN Fail ELSE
    Ok([ blockLength                       |-> blockLength.value,
         incrementalRefreshVolumeLongGroup |-> incrementalRefreshVolumeLongGroup.value ], incrementalRefreshVolumeLongGroup.rest)

ZeroIncrementalRefreshVolumeLongGroups ==
    [ blockLength                       |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshVolumeLongGroup |-> << >> ]

(* Incremental Refresh Volume Long Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshVolumeLongGroups ==
    { ZeroIncrementalRefreshVolumeLongGroups }
        \cup { [ZeroIncrementalRefreshVolumeLongGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshVolumeLongGroups EXCEPT !.incrementalRefreshVolumeLongGroup = one] : one \in SampleLists(OneIncrementalRefreshVolumeLongGroup) }

(***************************************************************************)
(* Md Incremental Refresh Volume Long Qty                                  *)
(***************************************************************************)

MdIncrementalRefreshVolumeLongQty ==
    [ transactTime                       : Sample(8),
      matchEventIndicator                : Sample(1),
      padding2                           : Sample(2),
      incrementalRefreshVolumeLongGroups : IncrementalRefreshVolumeLongGroups ]

EncodeMdIncrementalRefreshVolumeLongQty(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshVolumeLongGroups(message.incrementalRefreshVolumeLongGroups)

DecodeMdIncrementalRefreshVolumeLongQty(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshVolumeLongGroups == DecodeIncrementalRefreshVolumeLongGroups(padding2.rest) IN IF ~incrementalRefreshVolumeLongGroups.ok THEN Fail ELSE
    Ok([ transactTime                       |-> transactTime.value,
         matchEventIndicator                |-> matchEventIndicator.value,
         padding2                           |-> padding2.value,
         incrementalRefreshVolumeLongGroups |-> incrementalRefreshVolumeLongGroups.value ], incrementalRefreshVolumeLongGroups.rest)

ZeroMdIncrementalRefreshVolumeLongQty ==
    [ transactTime                       |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                |-> [i \in 1 .. 1 |-> 0],
      padding2                           |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshVolumeLongGroups |-> ZeroIncrementalRefreshVolumeLongGroups ]

(* Md Incremental Refresh Volume Long Qty at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshVolumeLongQty ==
    { ZeroMdIncrementalRefreshVolumeLongQty }
        \cup { [ZeroMdIncrementalRefreshVolumeLongQty EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshVolumeLongQty EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshVolumeLongQty EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshVolumeLongQty EXCEPT !.incrementalRefreshVolumeLongGroups = one] : one \in CheckedIncrementalRefreshVolumeLongGroups }

(***************************************************************************)
(* Incremental Refresh Session Statistics Long Group: 32 bytes             *)
(***************************************************************************)

IncrementalRefreshSessionStatisticsLongGroup ==
    [ mdEntryPxEx           : Sample(8),
      mdEntrySizeOptional   : Sample(8),
      securityId            : Sample(4),
      rptSeq                : Sample(4),
      openCloseSettlFlag    : Sample(1),
      mdUpdateAction        : Sample(1),
      mdEntryTypeStatistics : Sample(1),
      padding5              : Sample(5) ]

EncodeIncrementalRefreshSessionStatisticsLongGroup(message) ==
    message.mdEntryPxEx
        \o message.mdEntrySizeOptional
        \o message.securityId
        \o message.rptSeq
        \o message.openCloseSettlFlag
        \o message.mdUpdateAction
        \o message.mdEntryTypeStatistics
        \o message.padding5

DecodeIncrementalRefreshSessionStatisticsLongGroup(bytes) ==
    LET mdEntryPxEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxEx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxEx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdEntrySizeOptional.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(rptSeq.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryTypeStatistics == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryTypeStatistics.ok THEN Fail ELSE
    LET padding5 == ReadBytes(mdEntryTypeStatistics.rest, 5) IN IF ~padding5.ok THEN Fail ELSE
    Ok([ mdEntryPxEx           |-> mdEntryPxEx.value,
         mdEntrySizeOptional   |-> mdEntrySizeOptional.value,
         securityId            |-> securityId.value,
         rptSeq                |-> rptSeq.value,
         openCloseSettlFlag    |-> openCloseSettlFlag.value,
         mdUpdateAction        |-> mdUpdateAction.value,
         mdEntryTypeStatistics |-> mdEntryTypeStatistics.value,
         padding5              |-> padding5.value ], padding5.rest)

ZeroIncrementalRefreshSessionStatisticsLongGroup ==
    [ mdEntryPxEx           |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional   |-> [i \in 1 .. 8 |-> 0],
      securityId            |-> [i \in 1 .. 4 |-> 0],
      rptSeq                |-> [i \in 1 .. 4 |-> 0],
      openCloseSettlFlag    |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction        |-> [i \in 1 .. 1 |-> 0],
      mdEntryTypeStatistics |-> [i \in 1 .. 1 |-> 0],
      padding5              |-> [i \in 1 .. 5 |-> 0] ]

(* Incremental Refresh Session Statistics Long Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshSessionStatisticsLongGroup ==
    { ZeroIncrementalRefreshSessionStatisticsLongGroup }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.mdEntryPxEx = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.mdEntryTypeStatistics = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroup EXCEPT !.padding5 = one] : one \in Sample(5) }

(* A run of Incremental Refresh Session Statistics Long Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshSessionStatisticsLongGroupList(_)
EncodeIncrementalRefreshSessionStatisticsLongGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshSessionStatisticsLongGroup(Head(messages)) \o EncodeIncrementalRefreshSessionStatisticsLongGroupList(Tail(messages))

(* As many Incremental Refresh Session Statistics Long Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshSessionStatisticsLongGroupList(_, _)
ReadIncrementalRefreshSessionStatisticsLongGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshSessionStatisticsLongGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshSessionStatisticsLongGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Session Statistics Long Group of each kind, for the lists that carry them *)
OneIncrementalRefreshSessionStatisticsLongGroup == { ZeroIncrementalRefreshSessionStatisticsLongGroup }

(***************************************************************************)
(* Incremental Refresh Session Statistics Long Groups                      *)
(***************************************************************************)

IncrementalRefreshSessionStatisticsLongGroups ==
    [ blockLength                                  : Sample(2),
      incrementalRefreshSessionStatisticsLongGroup : SampleLists(OneIncrementalRefreshSessionStatisticsLongGroup) ]

EncodeIncrementalRefreshSessionStatisticsLongGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshSessionStatisticsLongGroup), 1)
        \o EncodeIncrementalRefreshSessionStatisticsLongGroupList(message.incrementalRefreshSessionStatisticsLongGroup)

DecodeIncrementalRefreshSessionStatisticsLongGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET incrementalRefreshSessionStatisticsLongGroup == ReadIncrementalRefreshSessionStatisticsLongGroupList(numInGroup.rest, numInGroup.value) IN IF ~incrementalRefreshSessionStatisticsLongGroup.ok THEN Fail ELSE
    Ok([ blockLength                                  |-> blockLength.value,
         incrementalRefreshSessionStatisticsLongGroup |-> incrementalRefreshSessionStatisticsLongGroup.value ], incrementalRefreshSessionStatisticsLongGroup.rest)

ZeroIncrementalRefreshSessionStatisticsLongGroups ==
    [ blockLength                                  |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshSessionStatisticsLongGroup |-> << >> ]

(* Incremental Refresh Session Statistics Long Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshSessionStatisticsLongGroups ==
    { ZeroIncrementalRefreshSessionStatisticsLongGroups }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshSessionStatisticsLongGroups EXCEPT !.incrementalRefreshSessionStatisticsLongGroup = one] : one \in SampleLists(OneIncrementalRefreshSessionStatisticsLongGroup) }

(***************************************************************************)
(* Md Incremental Refresh Session Statistics Long Qty                      *)
(***************************************************************************)

MdIncrementalRefreshSessionStatisticsLongQty ==
    [ transactTime                                  : Sample(8),
      matchEventIndicator                           : Sample(1),
      padding2                                      : Sample(2),
      incrementalRefreshSessionStatisticsLongGroups : IncrementalRefreshSessionStatisticsLongGroups ]

EncodeMdIncrementalRefreshSessionStatisticsLongQty(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.padding2
        \o EncodeIncrementalRefreshSessionStatisticsLongGroups(message.incrementalRefreshSessionStatisticsLongGroups)

DecodeMdIncrementalRefreshSessionStatisticsLongQty(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET padding2 == ReadBytes(matchEventIndicator.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET incrementalRefreshSessionStatisticsLongGroups == DecodeIncrementalRefreshSessionStatisticsLongGroups(padding2.rest) IN IF ~incrementalRefreshSessionStatisticsLongGroups.ok THEN Fail ELSE
    Ok([ transactTime                                  |-> transactTime.value,
         matchEventIndicator                           |-> matchEventIndicator.value,
         padding2                                      |-> padding2.value,
         incrementalRefreshSessionStatisticsLongGroups |-> incrementalRefreshSessionStatisticsLongGroups.value ], incrementalRefreshSessionStatisticsLongGroups.rest)

ZeroMdIncrementalRefreshSessionStatisticsLongQty ==
    [ transactTime                                  |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator                           |-> [i \in 1 .. 1 |-> 0],
      padding2                                      |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshSessionStatisticsLongGroups |-> ZeroIncrementalRefreshSessionStatisticsLongGroups ]

(* Md Incremental Refresh Session Statistics Long Qty at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshSessionStatisticsLongQty ==
    { ZeroMdIncrementalRefreshSessionStatisticsLongQty }
        \cup { [ZeroMdIncrementalRefreshSessionStatisticsLongQty EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshSessionStatisticsLongQty EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshSessionStatisticsLongQty EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshSessionStatisticsLongQty EXCEPT !.incrementalRefreshSessionStatisticsLongGroups = one] : one \in CheckedIncrementalRefreshSessionStatisticsLongGroups }

(***************************************************************************)
(* Snapshot Full Refresh Long Group: 23 bytes                              *)
(***************************************************************************)

SnapshotFullRefreshLongGroup ==
    [ mdEntryPxOptionalEx          : Sample(8),
      mdEntrySizeOptional          : Sample(8),
      numberOfOrdersOptional       : Sample(4),
      mdPriceLevelUnsignedOptional : Sample(1),
      openCloseSettlFlag           : Sample(1),
      mdEntryType                  : Sample(1) ]

EncodeSnapshotFullRefreshLongGroup(message) ==
    message.mdEntryPxOptionalEx
        \o message.mdEntrySizeOptional
        \o message.numberOfOrdersOptional
        \o message.mdPriceLevelUnsignedOptional
        \o message.openCloseSettlFlag
        \o message.mdEntryType

DecodeSnapshotFullRefreshLongGroup(bytes) ==
    LET mdEntryPxOptionalEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxOptionalEx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET numberOfOrdersOptional == ReadBytes(mdEntrySizeOptional.rest, 4) IN IF ~numberOfOrdersOptional.ok THEN Fail ELSE
    LET mdPriceLevelUnsignedOptional == ReadBytes(numberOfOrdersOptional.rest, 1) IN IF ~mdPriceLevelUnsignedOptional.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdPriceLevelUnsignedOptional.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    Ok([ mdEntryPxOptionalEx          |-> mdEntryPxOptionalEx.value,
         mdEntrySizeOptional          |-> mdEntrySizeOptional.value,
         numberOfOrdersOptional       |-> numberOfOrdersOptional.value,
         mdPriceLevelUnsignedOptional |-> mdPriceLevelUnsignedOptional.value,
         openCloseSettlFlag           |-> openCloseSettlFlag.value,
         mdEntryType                  |-> mdEntryType.value ], mdEntryType.rest)

ZeroSnapshotFullRefreshLongGroup ==
    [ mdEntryPxOptionalEx          |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional          |-> [i \in 1 .. 8 |-> 0],
      numberOfOrdersOptional       |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevelUnsignedOptional |-> [i \in 1 .. 1 |-> 0],
      openCloseSettlFlag           |-> [i \in 1 .. 1 |-> 0],
      mdEntryType                  |-> [i \in 1 .. 1 |-> 0] ]

(* Snapshot Full Refresh Long Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshLongGroup ==
    { ZeroSnapshotFullRefreshLongGroup }
        \cup { [ZeroSnapshotFullRefreshLongGroup EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongGroup EXCEPT !.numberOfOrdersOptional = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshLongGroup EXCEPT !.mdPriceLevelUnsignedOptional = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshLongGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshLongGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }

(* A run of Snapshot Full Refresh Long Group, written one after another *)
RECURSIVE EncodeSnapshotFullRefreshLongGroupList(_)
EncodeSnapshotFullRefreshLongGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotFullRefreshLongGroup(Head(messages)) \o EncodeSnapshotFullRefreshLongGroupList(Tail(messages))

(* As many Snapshot Full Refresh Long Group as the field that counts them says *)
RECURSIVE ReadSnapshotFullRefreshLongGroupList(_, _)
ReadSnapshotFullRefreshLongGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotFullRefreshLongGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotFullRefreshLongGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Full Refresh Long Group of each kind, for the lists that carry them *)
OneSnapshotFullRefreshLongGroup == { ZeroSnapshotFullRefreshLongGroup }

(***************************************************************************)
(* Snapshot Full Refresh Long Groups                                       *)
(***************************************************************************)

SnapshotFullRefreshLongGroups ==
    [ blockLength                  : Sample(2),
      snapshotFullRefreshLongGroup : SampleLists(OneSnapshotFullRefreshLongGroup) ]

EncodeSnapshotFullRefreshLongGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.snapshotFullRefreshLongGroup), 1)
        \o EncodeSnapshotFullRefreshLongGroupList(message.snapshotFullRefreshLongGroup)

DecodeSnapshotFullRefreshLongGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET snapshotFullRefreshLongGroup == ReadSnapshotFullRefreshLongGroupList(numInGroup.rest, numInGroup.value) IN IF ~snapshotFullRefreshLongGroup.ok THEN Fail ELSE
    Ok([ blockLength                  |-> blockLength.value,
         snapshotFullRefreshLongGroup |-> snapshotFullRefreshLongGroup.value ], snapshotFullRefreshLongGroup.rest)

ZeroSnapshotFullRefreshLongGroups ==
    [ blockLength                  |-> [i \in 1 .. 2 |-> 0],
      snapshotFullRefreshLongGroup |-> << >> ]

(* Snapshot Full Refresh Long Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshLongGroups ==
    { ZeroSnapshotFullRefreshLongGroups }
        \cup { [ZeroSnapshotFullRefreshLongGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshLongGroups EXCEPT !.snapshotFullRefreshLongGroup = one] : one \in SampleLists(OneSnapshotFullRefreshLongGroup) }

(***************************************************************************)
(* Snapshot Full Refresh Tcp Long Qty                                      *)
(***************************************************************************)

SnapshotFullRefreshTcpLongQty ==
    [ transactTime                  : Sample(8),
      matchEventIndicator           : Sample(1),
      securityId                    : Sample(4),
      highLimitPrice                : Sample(8),
      lowLimitPrice                 : Sample(8),
      maxPriceVariation             : Sample(8),
      snapshotFullRefreshLongGroups : SnapshotFullRefreshLongGroups ]

EncodeSnapshotFullRefreshTcpLongQty(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.securityId
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o EncodeSnapshotFullRefreshLongGroups(message.snapshotFullRefreshLongGroups)

DecodeSnapshotFullRefreshTcpLongQty(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET securityId == ReadBytes(matchEventIndicator.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(securityId.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET snapshotFullRefreshLongGroups == DecodeSnapshotFullRefreshLongGroups(maxPriceVariation.rest) IN IF ~snapshotFullRefreshLongGroups.ok THEN Fail ELSE
    Ok([ transactTime                  |-> transactTime.value,
         matchEventIndicator           |-> matchEventIndicator.value,
         securityId                    |-> securityId.value,
         highLimitPrice                |-> highLimitPrice.value,
         lowLimitPrice                 |-> lowLimitPrice.value,
         maxPriceVariation             |-> maxPriceVariation.value,
         snapshotFullRefreshLongGroups |-> snapshotFullRefreshLongGroups.value ], snapshotFullRefreshLongGroups.rest)

ZeroSnapshotFullRefreshTcpLongQty ==
    [ transactTime                  |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator           |-> [i \in 1 .. 1 |-> 0],
      securityId                    |-> [i \in 1 .. 4 |-> 0],
      highLimitPrice                |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice                 |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation             |-> [i \in 1 .. 8 |-> 0],
      snapshotFullRefreshLongGroups |-> ZeroSnapshotFullRefreshLongGroups ]

(* Snapshot Full Refresh Tcp Long Qty at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshTcpLongQty ==
    { ZeroSnapshotFullRefreshTcpLongQty }
        \cup { [ZeroSnapshotFullRefreshTcpLongQty EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcpLongQty EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshTcpLongQty EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshTcpLongQty EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcpLongQty EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcpLongQty EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshTcpLongQty EXCEPT !.snapshotFullRefreshLongGroups = one] : one \in CheckedSnapshotFullRefreshLongGroups }

(***************************************************************************)
(* Snapshot Full Refresh Long Group: 23 bytes                              *)
(***************************************************************************)

SnapshotFullRefreshLongGroup2 ==
    [ mdEntryPxOptionalEx          : Sample(8),
      mdEntrySizeOptional          : Sample(8),
      numberOfOrdersOptional       : Sample(4),
      mdPriceLevelUnsignedOptional : Sample(1),
      openCloseSettlFlag           : Sample(1),
      mdEntryType                  : Sample(1) ]

EncodeSnapshotFullRefreshLongGroup2(message) ==
    message.mdEntryPxOptionalEx
        \o message.mdEntrySizeOptional
        \o message.numberOfOrdersOptional
        \o message.mdPriceLevelUnsignedOptional
        \o message.openCloseSettlFlag
        \o message.mdEntryType

DecodeSnapshotFullRefreshLongGroup2(bytes) ==
    LET mdEntryPxOptionalEx == ReadBytes(bytes, 8) IN IF ~mdEntryPxOptionalEx.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxOptionalEx.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET numberOfOrdersOptional == ReadBytes(mdEntrySizeOptional.rest, 4) IN IF ~numberOfOrdersOptional.ok THEN Fail ELSE
    LET mdPriceLevelUnsignedOptional == ReadBytes(numberOfOrdersOptional.rest, 1) IN IF ~mdPriceLevelUnsignedOptional.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdPriceLevelUnsignedOptional.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    Ok([ mdEntryPxOptionalEx          |-> mdEntryPxOptionalEx.value,
         mdEntrySizeOptional          |-> mdEntrySizeOptional.value,
         numberOfOrdersOptional       |-> numberOfOrdersOptional.value,
         mdPriceLevelUnsignedOptional |-> mdPriceLevelUnsignedOptional.value,
         openCloseSettlFlag           |-> openCloseSettlFlag.value,
         mdEntryType                  |-> mdEntryType.value ], mdEntryType.rest)

ZeroSnapshotFullRefreshLongGroup2 ==
    [ mdEntryPxOptionalEx          |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional          |-> [i \in 1 .. 8 |-> 0],
      numberOfOrdersOptional       |-> [i \in 1 .. 4 |-> 0],
      mdPriceLevelUnsignedOptional |-> [i \in 1 .. 1 |-> 0],
      openCloseSettlFlag           |-> [i \in 1 .. 1 |-> 0],
      mdEntryType                  |-> [i \in 1 .. 1 |-> 0] ]

(* Snapshot Full Refresh Long Group at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshLongGroup2 ==
    { ZeroSnapshotFullRefreshLongGroup2 }
        \cup { [ZeroSnapshotFullRefreshLongGroup2 EXCEPT !.mdEntryPxOptionalEx = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongGroup2 EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongGroup2 EXCEPT !.numberOfOrdersOptional = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshLongGroup2 EXCEPT !.mdPriceLevelUnsignedOptional = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshLongGroup2 EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshLongGroup2 EXCEPT !.mdEntryType = one] : one \in Sample(1) }

(* A run of Snapshot Full Refresh Long Group, written one after another *)
RECURSIVE EncodeSnapshotFullRefreshLongGroup2List(_)
EncodeSnapshotFullRefreshLongGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSnapshotFullRefreshLongGroup2(Head(messages)) \o EncodeSnapshotFullRefreshLongGroup2List(Tail(messages))

(* As many Snapshot Full Refresh Long Group as the field that counts them says *)
RECURSIVE ReadSnapshotFullRefreshLongGroup2List(_, _)
ReadSnapshotFullRefreshLongGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSnapshotFullRefreshLongGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSnapshotFullRefreshLongGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Snapshot Full Refresh Long Group of each kind, for the lists that carry them *)
OneSnapshotFullRefreshLongGroup2 == { ZeroSnapshotFullRefreshLongGroup2 }

(***************************************************************************)
(* Snapshot Full Refresh Long Groups                                       *)
(***************************************************************************)

SnapshotFullRefreshLongGroups2 ==
    [ blockLength                  : Sample(2),
      snapshotFullRefreshLongGroup : SampleLists(OneSnapshotFullRefreshLongGroup2) ]

EncodeSnapshotFullRefreshLongGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.snapshotFullRefreshLongGroup), 1)
        \o EncodeSnapshotFullRefreshLongGroup2List(message.snapshotFullRefreshLongGroup)

DecodeSnapshotFullRefreshLongGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET snapshotFullRefreshLongGroup == ReadSnapshotFullRefreshLongGroup2List(numInGroup.rest, numInGroup.value) IN IF ~snapshotFullRefreshLongGroup.ok THEN Fail ELSE
    Ok([ blockLength                  |-> blockLength.value,
         snapshotFullRefreshLongGroup |-> snapshotFullRefreshLongGroup.value ], snapshotFullRefreshLongGroup.rest)

ZeroSnapshotFullRefreshLongGroups2 ==
    [ blockLength                  |-> [i \in 1 .. 2 |-> 0],
      snapshotFullRefreshLongGroup |-> << >> ]

(* Snapshot Full Refresh Long Groups at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshLongGroups2 ==
    { ZeroSnapshotFullRefreshLongGroups2 }
        \cup { [ZeroSnapshotFullRefreshLongGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshLongGroups2 EXCEPT !.snapshotFullRefreshLongGroup = one] : one \in SampleLists(OneSnapshotFullRefreshLongGroup2) }

(***************************************************************************)
(* Snapshot Full Refresh Long Qty                                          *)
(***************************************************************************)

SnapshotFullRefreshLongQty ==
    [ lastMsgSeqNumProcessed        : Sample(4),
      totNumReports                 : Sample(4),
      securityId                    : Sample(4),
      rptSeq                        : Sample(4),
      transactTime                  : Sample(8),
      lastUpdateTime                : Sample(8),
      tradeDate                     : Sample(2),
      mdSecurityTradingStatus       : Sample(1),
      highLimitPrice                : Sample(8),
      lowLimitPrice                 : Sample(8),
      maxPriceVariation             : Sample(8),
      snapshotFullRefreshLongGroups : SnapshotFullRefreshLongGroups2 ]

EncodeSnapshotFullRefreshLongQty(message) ==
    message.lastMsgSeqNumProcessed
        \o message.totNumReports
        \o message.securityId
        \o message.rptSeq
        \o message.transactTime
        \o message.lastUpdateTime
        \o message.tradeDate
        \o message.mdSecurityTradingStatus
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.maxPriceVariation
        \o EncodeSnapshotFullRefreshLongGroups2(message.snapshotFullRefreshLongGroups)

DecodeSnapshotFullRefreshLongQty(bytes) ==
    LET lastMsgSeqNumProcessed == ReadBytes(bytes, 4) IN IF ~lastMsgSeqNumProcessed.ok THEN Fail ELSE
    LET totNumReports == ReadBytes(lastMsgSeqNumProcessed.rest, 4) IN IF ~totNumReports.ok THEN Fail ELSE
    LET securityId == ReadBytes(totNumReports.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET transactTime == ReadBytes(rptSeq.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET lastUpdateTime == ReadBytes(transactTime.rest, 8) IN IF ~lastUpdateTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(lastUpdateTime.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdSecurityTradingStatus == ReadBytes(tradeDate.rest, 1) IN IF ~mdSecurityTradingStatus.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(mdSecurityTradingStatus.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET maxPriceVariation == ReadBytes(lowLimitPrice.rest, 8) IN IF ~maxPriceVariation.ok THEN Fail ELSE
    LET snapshotFullRefreshLongGroups == DecodeSnapshotFullRefreshLongGroups2(maxPriceVariation.rest) IN IF ~snapshotFullRefreshLongGroups.ok THEN Fail ELSE
    Ok([ lastMsgSeqNumProcessed        |-> lastMsgSeqNumProcessed.value,
         totNumReports                 |-> totNumReports.value,
         securityId                    |-> securityId.value,
         rptSeq                        |-> rptSeq.value,
         transactTime                  |-> transactTime.value,
         lastUpdateTime                |-> lastUpdateTime.value,
         tradeDate                     |-> tradeDate.value,
         mdSecurityTradingStatus       |-> mdSecurityTradingStatus.value,
         highLimitPrice                |-> highLimitPrice.value,
         lowLimitPrice                 |-> lowLimitPrice.value,
         maxPriceVariation             |-> maxPriceVariation.value,
         snapshotFullRefreshLongGroups |-> snapshotFullRefreshLongGroups.value ], snapshotFullRefreshLongGroups.rest)

ZeroSnapshotFullRefreshLongQty ==
    [ lastMsgSeqNumProcessed        |-> [i \in 1 .. 4 |-> 0],
      totNumReports                 |-> [i \in 1 .. 4 |-> 0],
      securityId                    |-> [i \in 1 .. 4 |-> 0],
      rptSeq                        |-> [i \in 1 .. 4 |-> 0],
      transactTime                  |-> [i \in 1 .. 8 |-> 0],
      lastUpdateTime                |-> [i \in 1 .. 8 |-> 0],
      tradeDate                     |-> [i \in 1 .. 2 |-> 0],
      mdSecurityTradingStatus       |-> [i \in 1 .. 1 |-> 0],
      highLimitPrice                |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice                 |-> [i \in 1 .. 8 |-> 0],
      maxPriceVariation             |-> [i \in 1 .. 8 |-> 0],
      snapshotFullRefreshLongGroups |-> ZeroSnapshotFullRefreshLongGroups2 ]

(* Snapshot Full Refresh Long Qty at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshLongQty ==
    { ZeroSnapshotFullRefreshLongQty }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.lastMsgSeqNumProcessed = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.totNumReports = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.lastUpdateTime = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.mdSecurityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.maxPriceVariation = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshLongQty EXCEPT !.snapshotFullRefreshLongGroups = one] : one \in CheckedSnapshotFullRefreshLongGroups2 }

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
(* Negotiation Reject: 70 bytes                                            *)
(***************************************************************************)

NegotiationReject ==
    [ reason           : Sample(48),
      uuid             : Sample(8),
      requestTimestamp : Sample(8),
      errorCodes       : Sample(1),
      padding5         : Sample(5) ]

EncodeNegotiationReject(message) ==
    message.reason
        \o message.uuid
        \o message.requestTimestamp
        \o message.errorCodes
        \o message.padding5

DecodeNegotiationReject(bytes) ==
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

ZeroNegotiationReject ==
    [ reason           |-> [i \in 1 .. 48 |-> 0],
      uuid             |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp |-> [i \in 1 .. 8 |-> 0],
      errorCodes       |-> [i \in 1 .. 1 |-> 0],
      padding5         |-> [i \in 1 .. 5 |-> 0] ]

(* Negotiation Reject at zero, then each field in turn at the values it is checked at *)
CheckedNegotiationReject ==
    { ZeroNegotiationReject }
        \cup { [ZeroNegotiationReject EXCEPT !.reason = one] : one \in Sample(48) }
        \cup { [ZeroNegotiationReject EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationReject EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationReject EXCEPT !.errorCodes = one] : one \in Sample(1) }
        \cup { [ZeroNegotiationReject EXCEPT !.padding5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Negotiation Response: 22 bytes                                          *)
(***************************************************************************)

NegotiationResponse ==
    [ uuid                        : Sample(8),
      requestTimestamp            : Sample(8),
      secretKeySecureIdExpiration : Sample(2),
      padding4                    : Sample(4) ]

EncodeNegotiationResponse(message) ==
    message.uuid
        \o message.requestTimestamp
        \o message.secretKeySecureIdExpiration
        \o message.padding4

DecodeNegotiationResponse(bytes) ==
    LET uuid == ReadBytes(bytes, 8) IN IF ~uuid.ok THEN Fail ELSE
    LET requestTimestamp == ReadBytes(uuid.rest, 8) IN IF ~requestTimestamp.ok THEN Fail ELSE
    LET secretKeySecureIdExpiration == ReadBytes(requestTimestamp.rest, 2) IN IF ~secretKeySecureIdExpiration.ok THEN Fail ELSE
    LET padding4 == ReadBytes(secretKeySecureIdExpiration.rest, 4) IN IF ~padding4.ok THEN Fail ELSE
    Ok([ uuid                        |-> uuid.value,
         requestTimestamp            |-> requestTimestamp.value,
         secretKeySecureIdExpiration |-> secretKeySecureIdExpiration.value,
         padding4                    |-> padding4.value ], padding4.rest)

ZeroNegotiationResponse ==
    [ uuid                        |-> [i \in 1 .. 8 |-> 0],
      requestTimestamp            |-> [i \in 1 .. 8 |-> 0],
      secretKeySecureIdExpiration |-> [i \in 1 .. 2 |-> 0],
      padding4                    |-> [i \in 1 .. 4 |-> 0] ]

(* Negotiation Response at zero, then each field in turn at the values it is checked at *)
CheckedNegotiationResponse ==
    { ZeroNegotiationResponse }
        \cup { [ZeroNegotiationResponse EXCEPT !.uuid = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationResponse EXCEPT !.requestTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroNegotiationResponse EXCEPT !.secretKeySecureIdExpiration = one] : one \in Sample(2) }
        \cup { [ZeroNegotiationResponse EXCEPT !.padding4 = one] : one \in Sample(4) }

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
(* Request Ack Security Group: 6 bytes                                     *)
(***************************************************************************)

RequestAckSecurityGroup ==
    [ securityGroup : Sample(6) ]

EncodeRequestAckSecurityGroup(message) ==
    message.securityGroup

DecodeRequestAckSecurityGroup(bytes) ==
    LET securityGroup == ReadBytes(bytes, 6) IN IF ~securityGroup.ok THEN Fail ELSE
    Ok([ securityGroup |-> securityGroup.value ], securityGroup.rest)

ZeroRequestAckSecurityGroup ==
    [ securityGroup |-> [i \in 1 .. 6 |-> 0] ]

(* Request Ack Security Group at zero, then each field in turn at the values it is checked at *)
CheckedRequestAckSecurityGroup ==
    { ZeroRequestAckSecurityGroup }
        \cup { [ZeroRequestAckSecurityGroup EXCEPT !.securityGroup = one] : one \in Sample(6) }

(* A run of Request Ack Security Group, written one after another *)
RECURSIVE EncodeRequestAckSecurityGroupList(_)
EncodeRequestAckSecurityGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestAckSecurityGroup(Head(messages)) \o EncodeRequestAckSecurityGroupList(Tail(messages))

(* As many Request Ack Security Group as the field that counts them says *)
RECURSIVE ReadRequestAckSecurityGroupList(_, _)
ReadRequestAckSecurityGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestAckSecurityGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestAckSecurityGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Request Ack Security Group of each kind, for the lists that carry them *)
OneRequestAckSecurityGroup == { ZeroRequestAckSecurityGroup }

(***************************************************************************)
(* Request Ack Security Groups                                             *)
(***************************************************************************)

RequestAckSecurityGroups ==
    [ blockLength             : Sample(2),
      requestAckSecurityGroup : SampleLists(OneRequestAckSecurityGroup) ]

EncodeRequestAckSecurityGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.requestAckSecurityGroup), 1)
        \o EncodeRequestAckSecurityGroupList(message.requestAckSecurityGroup)

DecodeRequestAckSecurityGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET requestAckSecurityGroup == ReadRequestAckSecurityGroupList(numInGroup.rest, numInGroup.value) IN IF ~requestAckSecurityGroup.ok THEN Fail ELSE
    Ok([ blockLength             |-> blockLength.value,
         requestAckSecurityGroup |-> requestAckSecurityGroup.value ], requestAckSecurityGroup.rest)

ZeroRequestAckSecurityGroups ==
    [ blockLength             |-> [i \in 1 .. 2 |-> 0],
      requestAckSecurityGroup |-> << >> ]

(* Request Ack Security Groups at zero, then each field in turn at the values it is checked at *)
CheckedRequestAckSecurityGroups ==
    { ZeroRequestAckSecurityGroups }
        \cup { [ZeroRequestAckSecurityGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRequestAckSecurityGroups EXCEPT !.requestAckSecurityGroup = one] : one \in SampleLists(OneRequestAckSecurityGroup) }

(***************************************************************************)
(* Request Ack Related Symbol Group: 4 bytes                               *)
(***************************************************************************)

RequestAckRelatedSymbolGroup ==
    [ securityId : Sample(4) ]

EncodeRequestAckRelatedSymbolGroup(message) ==
    message.securityId

DecodeRequestAckRelatedSymbolGroup(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    Ok([ securityId |-> securityId.value ], securityId.rest)

ZeroRequestAckRelatedSymbolGroup ==
    [ securityId |-> [i \in 1 .. 4 |-> 0] ]

(* Request Ack Related Symbol Group at zero, then each field in turn at the values it is checked at *)
CheckedRequestAckRelatedSymbolGroup ==
    { ZeroRequestAckRelatedSymbolGroup }
        \cup { [ZeroRequestAckRelatedSymbolGroup EXCEPT !.securityId = one] : one \in Sample(4) }

(* A run of Request Ack Related Symbol Group, written one after another *)
RECURSIVE EncodeRequestAckRelatedSymbolGroupList(_)
EncodeRequestAckRelatedSymbolGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestAckRelatedSymbolGroup(Head(messages)) \o EncodeRequestAckRelatedSymbolGroupList(Tail(messages))

(* As many Request Ack Related Symbol Group as the field that counts them says *)
RECURSIVE ReadRequestAckRelatedSymbolGroupList(_, _)
ReadRequestAckRelatedSymbolGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestAckRelatedSymbolGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestAckRelatedSymbolGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Request Ack Related Symbol Group of each kind, for the lists that carry them *)
OneRequestAckRelatedSymbolGroup == { ZeroRequestAckRelatedSymbolGroup }

(***************************************************************************)
(* Request Ack Related Symbol Groups                                       *)
(***************************************************************************)

RequestAckRelatedSymbolGroups ==
    [ blockLength                  : Sample(2),
      requestAckRelatedSymbolGroup : SampleLists(OneRequestAckRelatedSymbolGroup) ]

EncodeRequestAckRelatedSymbolGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.requestAckRelatedSymbolGroup), 1)
        \o EncodeRequestAckRelatedSymbolGroupList(message.requestAckRelatedSymbolGroup)

DecodeRequestAckRelatedSymbolGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET requestAckRelatedSymbolGroup == ReadRequestAckRelatedSymbolGroupList(numInGroup.rest, numInGroup.value) IN IF ~requestAckRelatedSymbolGroup.ok THEN Fail ELSE
    Ok([ blockLength                  |-> blockLength.value,
         requestAckRelatedSymbolGroup |-> requestAckRelatedSymbolGroup.value ], requestAckRelatedSymbolGroup.rest)

ZeroRequestAckRelatedSymbolGroups ==
    [ blockLength                  |-> [i \in 1 .. 2 |-> 0],
      requestAckRelatedSymbolGroup |-> << >> ]

(* Request Ack Related Symbol Groups at zero, then each field in turn at the values it is checked at *)
CheckedRequestAckRelatedSymbolGroups ==
    { ZeroRequestAckRelatedSymbolGroups }
        \cup { [ZeroRequestAckRelatedSymbolGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroRequestAckRelatedSymbolGroups EXCEPT !.requestAckRelatedSymbolGroup = one] : one \in SampleLists(OneRequestAckRelatedSymbolGroup) }

(***************************************************************************)
(* Request Ack                                                             *)
(***************************************************************************)

RequestAck ==
    [ mdReqId                       : Sample(4),
      subscriptionReqType           : Sample(1),
      mdReqIdStatus                 : Sample(1),
      requestAckSecurityGroups      : RequestAckSecurityGroups,
      requestAckRelatedSymbolGroups : RequestAckRelatedSymbolGroups ]

EncodeRequestAck(message) ==
    message.mdReqId
        \o message.subscriptionReqType
        \o message.mdReqIdStatus
        \o EncodeRequestAckSecurityGroups(message.requestAckSecurityGroups)
        \o EncodeRequestAckRelatedSymbolGroups(message.requestAckRelatedSymbolGroups)

DecodeRequestAck(bytes) ==
    LET mdReqId == ReadBytes(bytes, 4) IN IF ~mdReqId.ok THEN Fail ELSE
    LET subscriptionReqType == ReadBytes(mdReqId.rest, 1) IN IF ~subscriptionReqType.ok THEN Fail ELSE
    LET mdReqIdStatus == ReadBytes(subscriptionReqType.rest, 1) IN IF ~mdReqIdStatus.ok THEN Fail ELSE
    LET requestAckSecurityGroups == DecodeRequestAckSecurityGroups(mdReqIdStatus.rest) IN IF ~requestAckSecurityGroups.ok THEN Fail ELSE
    LET requestAckRelatedSymbolGroups == DecodeRequestAckRelatedSymbolGroups(requestAckSecurityGroups.rest) IN IF ~requestAckRelatedSymbolGroups.ok THEN Fail ELSE
    Ok([ mdReqId                       |-> mdReqId.value,
         subscriptionReqType           |-> subscriptionReqType.value,
         mdReqIdStatus                 |-> mdReqIdStatus.value,
         requestAckSecurityGroups      |-> requestAckSecurityGroups.value,
         requestAckRelatedSymbolGroups |-> requestAckRelatedSymbolGroups.value ], requestAckRelatedSymbolGroups.rest)

ZeroRequestAck ==
    [ mdReqId                       |-> [i \in 1 .. 4 |-> 0],
      subscriptionReqType           |-> [i \in 1 .. 1 |-> 0],
      mdReqIdStatus                 |-> [i \in 1 .. 1 |-> 0],
      requestAckSecurityGroups      |-> ZeroRequestAckSecurityGroups,
      requestAckRelatedSymbolGroups |-> ZeroRequestAckRelatedSymbolGroups ]

(* Request Ack at zero, then each field in turn at the values it is checked at *)
CheckedRequestAck ==
    { ZeroRequestAck }
        \cup { [ZeroRequestAck EXCEPT !.mdReqId = one] : one \in Sample(4) }
        \cup { [ZeroRequestAck EXCEPT !.subscriptionReqType = one] : one \in Sample(1) }
        \cup { [ZeroRequestAck EXCEPT !.mdReqIdStatus = one] : one \in Sample(1) }
        \cup { [ZeroRequestAck EXCEPT !.requestAckSecurityGroups = one] : one \in CheckedRequestAckSecurityGroups }
        \cup { [ZeroRequestAck EXCEPT !.requestAckRelatedSymbolGroups = one] : one \in CheckedRequestAckRelatedSymbolGroups }

(***************************************************************************)
(* Request Reject: 105 bytes                                               *)
(***************************************************************************)

RequestReject ==
    [ mdReqIdOptional : Sample(4),
      mdReqRejReason  : Sample(1),
      sessionText     : Sample(100) ]

EncodeRequestReject(message) ==
    message.mdReqIdOptional
        \o message.mdReqRejReason
        \o message.sessionText

DecodeRequestReject(bytes) ==
    LET mdReqIdOptional == ReadBytes(bytes, 4) IN IF ~mdReqIdOptional.ok THEN Fail ELSE
    LET mdReqRejReason == ReadBytes(mdReqIdOptional.rest, 1) IN IF ~mdReqRejReason.ok THEN Fail ELSE
    LET sessionText == ReadBytes(mdReqRejReason.rest, 100) IN IF ~sessionText.ok THEN Fail ELSE
    Ok([ mdReqIdOptional |-> mdReqIdOptional.value,
         mdReqRejReason  |-> mdReqRejReason.value,
         sessionText     |-> sessionText.value ], sessionText.rest)

ZeroRequestReject ==
    [ mdReqIdOptional |-> [i \in 1 .. 4 |-> 0],
      mdReqRejReason  |-> [i \in 1 .. 1 |-> 0],
      sessionText     |-> [i \in 1 .. 100 |-> 0] ]

(* Request Reject at zero, then each field in turn at the values it is checked at *)
CheckedRequestReject ==
    { ZeroRequestReject }
        \cup { [ZeroRequestReject EXCEPT !.mdReqIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroRequestReject EXCEPT !.mdReqRejReason = one] : one \in Sample(1) }
        \cup { [ZeroRequestReject EXCEPT !.sessionText = one] : one \in Sample(100) }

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
(* Payload, selected by Schema Id and Template Id                          *)
(***************************************************************************)

ChannelResetCode == <<1, 4>>  \* 0x01, 0x04
AdminHeartbeatCode == <<1, 12>>  \* 0x01, 0x0c
AdminLoginCode == <<1, 15>>  \* 0x01, 0x0f
AdminLogoutCode == <<1, 16>>  \* 0x01, 0x10
SecurityStatusCode == <<1, 30>>  \* 0x01, 0x1e
MdIncrementalRefreshVolumeCode == <<1, 37>>  \* 0x01, 0x25
QuoteRequestCode == <<1, 39>>  \* 0x01, 0x27
MdIncrementalRefreshBookCode == <<1, 46>>  \* 0x01, 0x2e
MdIncrementalRefreshOrderBookCode == <<1, 47>>  \* 0x01, 0x2f
MdIncrementalRefreshTradeSummaryCode == <<1, 48>>  \* 0x01, 0x30
MdIncrementalRefreshDailyStatisticsCode == <<1, 49>>  \* 0x01, 0x31
MdIncrementalRefreshLimitsBandingCode == <<1, 50>>  \* 0x01, 0x32
MdIncrementalRefreshSessionStatisticsCode == <<1, 51>>  \* 0x01, 0x33
SnapshotFullRefreshCode == <<1, 52>>  \* 0x01, 0x34
SnapshotFullRefreshOrderBookCode == <<1, 53>>  \* 0x01, 0x35
MdInstrumentDefinitionFutureCode == <<1, 54>>  \* 0x01, 0x36
MdInstrumentDefinitionOptionCode == <<1, 55>>  \* 0x01, 0x37
MdInstrumentDefinitionSpreadCode == <<1, 56>>  \* 0x01, 0x38
MdInstrumentDefinitionFixedIncomeCode == <<1, 57>>  \* 0x01, 0x39
MdInstrumentDefinitionRepoCode == <<1, 58>>  \* 0x01, 0x3a
SnapshotRefreshTopOrdersCode == <<1, 59>>  \* 0x01, 0x3b
SecurityStatusWorkupCode == <<1, 60>>  \* 0x01, 0x3c
SnapshotFullRefreshTcpCode == <<1, 61>>  \* 0x01, 0x3d
CollateralMarketValueCode == <<1, 62>>  \* 0x01, 0x3e
MdInstrumentDefinitionFxCode == <<1, 63>>  \* 0x01, 0x3f
MdIncrementalRefreshBookLongQtyCode == <<1, 64>>  \* 0x01, 0x40
MdIncrementalRefreshTradeSummaryLongQtyCode == <<1, 65>>  \* 0x01, 0x41
MdIncrementalRefreshVolumeLongQtyCode == <<1, 66>>  \* 0x01, 0x42
MdIncrementalRefreshSessionStatisticsLongQtyCode == <<1, 67>>  \* 0x01, 0x43
SnapshotFullRefreshTcpLongQtyCode == <<1, 68>>  \* 0x01, 0x44
SnapshotFullRefreshLongQtyCode == <<1, 69>>  \* 0x01, 0x45
NegotiateCode == <<2, 200>>  \* 0x02, 0xc8
NegotiationRejectCode == <<2, 201>>  \* 0x02, 0xc9
NegotiationResponseCode == <<2, 202>>  \* 0x02, 0xca
TerminateCode == <<2, 203>>  \* 0x02, 0xcb
MarketDataRequestCode == <<2, 205>>  \* 0x02, 0xcd
RequestAckCode == <<2, 206>>  \* 0x02, 0xce
RequestRejectCode == <<2, 207>>  \* 0x02, 0xcf
SecurityListRequestCode == <<2, 208>>  \* 0x02, 0xd0
SecurityStatusRequestCode == <<2, 209>>  \* 0x02, 0xd1
SubscriberHeartbeatCode == <<2, 210>>  \* 0x02, 0xd2

Payload ==
    [ tag : {ChannelResetCode}, body : ChannelReset ]
        \cup [ tag : {AdminHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {AdminLoginCode}, body : AdminLogin ]
        \cup [ tag : {AdminLogoutCode}, body : AdminLogout ]
        \cup [ tag : {SecurityStatusCode}, body : SecurityStatus ]
        \cup [ tag : {MdIncrementalRefreshVolumeCode}, body : MdIncrementalRefreshVolume ]
        \cup [ tag : {QuoteRequestCode}, body : QuoteRequest ]
        \cup [ tag : {MdIncrementalRefreshBookCode}, body : MdIncrementalRefreshBook ]
        \cup [ tag : {MdIncrementalRefreshOrderBookCode}, body : MdIncrementalRefreshOrderBook ]
        \cup [ tag : {MdIncrementalRefreshTradeSummaryCode}, body : MdIncrementalRefreshTradeSummary ]
        \cup [ tag : {MdIncrementalRefreshDailyStatisticsCode}, body : MdIncrementalRefreshDailyStatistics ]
        \cup [ tag : {MdIncrementalRefreshLimitsBandingCode}, body : MdIncrementalRefreshLimitsBanding ]
        \cup [ tag : {MdIncrementalRefreshSessionStatisticsCode}, body : MdIncrementalRefreshSessionStatistics ]
        \cup [ tag : {SnapshotFullRefreshCode}, body : SnapshotFullRefresh ]
        \cup [ tag : {SnapshotFullRefreshOrderBookCode}, body : SnapshotFullRefreshOrderBook ]
        \cup [ tag : {MdInstrumentDefinitionFutureCode}, body : MdInstrumentDefinitionFuture ]
        \cup [ tag : {MdInstrumentDefinitionOptionCode}, body : MdInstrumentDefinitionOption ]
        \cup [ tag : {MdInstrumentDefinitionSpreadCode}, body : MdInstrumentDefinitionSpread ]
        \cup [ tag : {MdInstrumentDefinitionFixedIncomeCode}, body : MdInstrumentDefinitionFixedIncome ]
        \cup [ tag : {MdInstrumentDefinitionRepoCode}, body : MdInstrumentDefinitionRepo ]
        \cup [ tag : {SnapshotRefreshTopOrdersCode}, body : SnapshotRefreshTopOrders ]
        \cup [ tag : {SecurityStatusWorkupCode}, body : SecurityStatusWorkup ]
        \cup [ tag : {SnapshotFullRefreshTcpCode}, body : SnapshotFullRefreshTcp ]
        \cup [ tag : {CollateralMarketValueCode}, body : CollateralMarketValue ]
        \cup [ tag : {MdInstrumentDefinitionFxCode}, body : MdInstrumentDefinitionFx ]
        \cup [ tag : {MdIncrementalRefreshBookLongQtyCode}, body : MdIncrementalRefreshBookLongQty ]
        \cup [ tag : {MdIncrementalRefreshTradeSummaryLongQtyCode}, body : MdIncrementalRefreshTradeSummaryLongQty ]
        \cup [ tag : {MdIncrementalRefreshVolumeLongQtyCode}, body : MdIncrementalRefreshVolumeLongQty ]
        \cup [ tag : {MdIncrementalRefreshSessionStatisticsLongQtyCode}, body : MdIncrementalRefreshSessionStatisticsLongQty ]
        \cup [ tag : {SnapshotFullRefreshTcpLongQtyCode}, body : SnapshotFullRefreshTcpLongQty ]
        \cup [ tag : {SnapshotFullRefreshLongQtyCode}, body : SnapshotFullRefreshLongQty ]
        \cup [ tag : {NegotiateCode}, body : Negotiate ]
        \cup [ tag : {NegotiationRejectCode}, body : NegotiationReject ]
        \cup [ tag : {NegotiationResponseCode}, body : NegotiationResponse ]
        \cup [ tag : {TerminateCode}, body : Terminate ]
        \cup [ tag : {MarketDataRequestCode}, body : MarketDataRequest ]
        \cup [ tag : {RequestAckCode}, body : RequestAck ]
        \cup [ tag : {RequestRejectCode}, body : RequestReject ]
        \cup [ tag : {SecurityListRequestCode}, body : SecurityListRequest ]
        \cup [ tag : {SecurityStatusRequestCode}, body : SecurityStatusRequest ]
        \cup [ tag : {SubscriberHeartbeatCode}, body : {[empty |-> 0]} ]

EncodePayload(message) ==
    CASE message.tag = ChannelResetCode -> EncodeChannelReset(message.body)
      [] message.tag = AdminHeartbeatCode -> << >>
      [] message.tag = AdminLoginCode -> EncodeAdminLogin(message.body)
      [] message.tag = AdminLogoutCode -> EncodeAdminLogout(message.body)
      [] message.tag = SecurityStatusCode -> EncodeSecurityStatus(message.body)
      [] message.tag = MdIncrementalRefreshVolumeCode -> EncodeMdIncrementalRefreshVolume(message.body)
      [] message.tag = QuoteRequestCode -> EncodeQuoteRequest(message.body)
      [] message.tag = MdIncrementalRefreshBookCode -> EncodeMdIncrementalRefreshBook(message.body)
      [] message.tag = MdIncrementalRefreshOrderBookCode -> EncodeMdIncrementalRefreshOrderBook(message.body)
      [] message.tag = MdIncrementalRefreshTradeSummaryCode -> EncodeMdIncrementalRefreshTradeSummary(message.body)
      [] message.tag = MdIncrementalRefreshDailyStatisticsCode -> EncodeMdIncrementalRefreshDailyStatistics(message.body)
      [] message.tag = MdIncrementalRefreshLimitsBandingCode -> EncodeMdIncrementalRefreshLimitsBanding(message.body)
      [] message.tag = MdIncrementalRefreshSessionStatisticsCode -> EncodeMdIncrementalRefreshSessionStatistics(message.body)
      [] message.tag = SnapshotFullRefreshCode -> EncodeSnapshotFullRefresh(message.body)
      [] message.tag = SnapshotFullRefreshOrderBookCode -> EncodeSnapshotFullRefreshOrderBook(message.body)
      [] message.tag = MdInstrumentDefinitionFutureCode -> EncodeMdInstrumentDefinitionFuture(message.body)
      [] message.tag = MdInstrumentDefinitionOptionCode -> EncodeMdInstrumentDefinitionOption(message.body)
      [] message.tag = MdInstrumentDefinitionSpreadCode -> EncodeMdInstrumentDefinitionSpread(message.body)
      [] message.tag = MdInstrumentDefinitionFixedIncomeCode -> EncodeMdInstrumentDefinitionFixedIncome(message.body)
      [] message.tag = MdInstrumentDefinitionRepoCode -> EncodeMdInstrumentDefinitionRepo(message.body)
      [] message.tag = SnapshotRefreshTopOrdersCode -> EncodeSnapshotRefreshTopOrders(message.body)
      [] message.tag = SecurityStatusWorkupCode -> EncodeSecurityStatusWorkup(message.body)
      [] message.tag = SnapshotFullRefreshTcpCode -> EncodeSnapshotFullRefreshTcp(message.body)
      [] message.tag = CollateralMarketValueCode -> EncodeCollateralMarketValue(message.body)
      [] message.tag = MdInstrumentDefinitionFxCode -> EncodeMdInstrumentDefinitionFx(message.body)
      [] message.tag = MdIncrementalRefreshBookLongQtyCode -> EncodeMdIncrementalRefreshBookLongQty(message.body)
      [] message.tag = MdIncrementalRefreshTradeSummaryLongQtyCode -> EncodeMdIncrementalRefreshTradeSummaryLongQty(message.body)
      [] message.tag = MdIncrementalRefreshVolumeLongQtyCode -> EncodeMdIncrementalRefreshVolumeLongQty(message.body)
      [] message.tag = MdIncrementalRefreshSessionStatisticsLongQtyCode -> EncodeMdIncrementalRefreshSessionStatisticsLongQty(message.body)
      [] message.tag = SnapshotFullRefreshTcpLongQtyCode -> EncodeSnapshotFullRefreshTcpLongQty(message.body)
      [] message.tag = SnapshotFullRefreshLongQtyCode -> EncodeSnapshotFullRefreshLongQty(message.body)
      [] message.tag = NegotiateCode -> EncodeNegotiate(message.body)
      [] message.tag = NegotiationRejectCode -> EncodeNegotiationReject(message.body)
      [] message.tag = NegotiationResponseCode -> EncodeNegotiationResponse(message.body)
      [] message.tag = TerminateCode -> EncodeTerminate(message.body)
      [] message.tag = MarketDataRequestCode -> EncodeMarketDataRequest(message.body)
      [] message.tag = RequestAckCode -> EncodeRequestAck(message.body)
      [] message.tag = RequestRejectCode -> EncodeRequestReject(message.body)
      [] message.tag = SecurityListRequestCode -> EncodeSecurityListRequest(message.body)
      [] message.tag = SecurityStatusRequestCode -> EncodeSecurityStatusRequest(message.body)
      [] message.tag = SubscriberHeartbeatCode -> << >>

DecodePayload(schemaId, templateId, bytes) ==
    LET read ==
            CASE <<schemaId, templateId>> = ChannelResetCode -> DecodeChannelReset(bytes)
              [] <<schemaId, templateId>> = AdminHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] <<schemaId, templateId>> = AdminLoginCode -> DecodeAdminLogin(bytes)
              [] <<schemaId, templateId>> = AdminLogoutCode -> DecodeAdminLogout(bytes)
              [] <<schemaId, templateId>> = SecurityStatusCode -> DecodeSecurityStatus(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshVolumeCode -> DecodeMdIncrementalRefreshVolume(bytes)
              [] <<schemaId, templateId>> = QuoteRequestCode -> DecodeQuoteRequest(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshBookCode -> DecodeMdIncrementalRefreshBook(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshOrderBookCode -> DecodeMdIncrementalRefreshOrderBook(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshTradeSummaryCode -> DecodeMdIncrementalRefreshTradeSummary(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshDailyStatisticsCode -> DecodeMdIncrementalRefreshDailyStatistics(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshLimitsBandingCode -> DecodeMdIncrementalRefreshLimitsBanding(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshSessionStatisticsCode -> DecodeMdIncrementalRefreshSessionStatistics(bytes)
              [] <<schemaId, templateId>> = SnapshotFullRefreshCode -> DecodeSnapshotFullRefresh(bytes)
              [] <<schemaId, templateId>> = SnapshotFullRefreshOrderBookCode -> DecodeSnapshotFullRefreshOrderBook(bytes)
              [] <<schemaId, templateId>> = MdInstrumentDefinitionFutureCode -> DecodeMdInstrumentDefinitionFuture(bytes)
              [] <<schemaId, templateId>> = MdInstrumentDefinitionOptionCode -> DecodeMdInstrumentDefinitionOption(bytes)
              [] <<schemaId, templateId>> = MdInstrumentDefinitionSpreadCode -> DecodeMdInstrumentDefinitionSpread(bytes)
              [] <<schemaId, templateId>> = MdInstrumentDefinitionFixedIncomeCode -> DecodeMdInstrumentDefinitionFixedIncome(bytes)
              [] <<schemaId, templateId>> = MdInstrumentDefinitionRepoCode -> DecodeMdInstrumentDefinitionRepo(bytes)
              [] <<schemaId, templateId>> = SnapshotRefreshTopOrdersCode -> DecodeSnapshotRefreshTopOrders(bytes)
              [] <<schemaId, templateId>> = SecurityStatusWorkupCode -> DecodeSecurityStatusWorkup(bytes)
              [] <<schemaId, templateId>> = SnapshotFullRefreshTcpCode -> DecodeSnapshotFullRefreshTcp(bytes)
              [] <<schemaId, templateId>> = CollateralMarketValueCode -> DecodeCollateralMarketValue(bytes)
              [] <<schemaId, templateId>> = MdInstrumentDefinitionFxCode -> DecodeMdInstrumentDefinitionFx(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshBookLongQtyCode -> DecodeMdIncrementalRefreshBookLongQty(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshTradeSummaryLongQtyCode -> DecodeMdIncrementalRefreshTradeSummaryLongQty(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshVolumeLongQtyCode -> DecodeMdIncrementalRefreshVolumeLongQty(bytes)
              [] <<schemaId, templateId>> = MdIncrementalRefreshSessionStatisticsLongQtyCode -> DecodeMdIncrementalRefreshSessionStatisticsLongQty(bytes)
              [] <<schemaId, templateId>> = SnapshotFullRefreshTcpLongQtyCode -> DecodeSnapshotFullRefreshTcpLongQty(bytes)
              [] <<schemaId, templateId>> = SnapshotFullRefreshLongQtyCode -> DecodeSnapshotFullRefreshLongQty(bytes)
              [] <<schemaId, templateId>> = NegotiateCode -> DecodeNegotiate(bytes)
              [] <<schemaId, templateId>> = NegotiationRejectCode -> DecodeNegotiationReject(bytes)
              [] <<schemaId, templateId>> = NegotiationResponseCode -> DecodeNegotiationResponse(bytes)
              [] <<schemaId, templateId>> = TerminateCode -> DecodeTerminate(bytes)
              [] <<schemaId, templateId>> = MarketDataRequestCode -> DecodeMarketDataRequest(bytes)
              [] <<schemaId, templateId>> = RequestAckCode -> DecodeRequestAck(bytes)
              [] <<schemaId, templateId>> = RequestRejectCode -> DecodeRequestReject(bytes)
              [] <<schemaId, templateId>> = SecurityListRequestCode -> DecodeSecurityListRequest(bytes)
              [] <<schemaId, templateId>> = SecurityStatusRequestCode -> DecodeSecurityStatusRequest(bytes)
              [] <<schemaId, templateId>> = SubscriberHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> <<schemaId, templateId>>, body |-> read.value], read.rest)

ZeroPayload == [tag |-> ChannelResetCode, body |-> ZeroChannelReset]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> ChannelResetCode, body |-> one] : one \in CheckedChannelReset }
        \cup { [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> AdminLoginCode, body |-> one] : one \in CheckedAdminLogin }
        \cup { [tag |-> AdminLogoutCode, body |-> one] : one \in CheckedAdminLogout }
        \cup { [tag |-> SecurityStatusCode, body |-> one] : one \in CheckedSecurityStatus }
        \cup { [tag |-> MdIncrementalRefreshVolumeCode, body |-> one] : one \in CheckedMdIncrementalRefreshVolume }
        \cup { [tag |-> QuoteRequestCode, body |-> one] : one \in CheckedQuoteRequest }
        \cup { [tag |-> MdIncrementalRefreshBookCode, body |-> one] : one \in CheckedMdIncrementalRefreshBook }
        \cup { [tag |-> MdIncrementalRefreshOrderBookCode, body |-> one] : one \in CheckedMdIncrementalRefreshOrderBook }
        \cup { [tag |-> MdIncrementalRefreshTradeSummaryCode, body |-> one] : one \in CheckedMdIncrementalRefreshTradeSummary }
        \cup { [tag |-> MdIncrementalRefreshDailyStatisticsCode, body |-> one] : one \in CheckedMdIncrementalRefreshDailyStatistics }
        \cup { [tag |-> MdIncrementalRefreshLimitsBandingCode, body |-> one] : one \in CheckedMdIncrementalRefreshLimitsBanding }
        \cup { [tag |-> MdIncrementalRefreshSessionStatisticsCode, body |-> one] : one \in CheckedMdIncrementalRefreshSessionStatistics }
        \cup { [tag |-> SnapshotFullRefreshCode, body |-> one] : one \in CheckedSnapshotFullRefresh }
        \cup { [tag |-> SnapshotFullRefreshOrderBookCode, body |-> one] : one \in CheckedSnapshotFullRefreshOrderBook }
        \cup { [tag |-> MdInstrumentDefinitionFutureCode, body |-> one] : one \in CheckedMdInstrumentDefinitionFuture }
        \cup { [tag |-> MdInstrumentDefinitionOptionCode, body |-> one] : one \in CheckedMdInstrumentDefinitionOption }
        \cup { [tag |-> MdInstrumentDefinitionSpreadCode, body |-> one] : one \in CheckedMdInstrumentDefinitionSpread }
        \cup { [tag |-> MdInstrumentDefinitionFixedIncomeCode, body |-> one] : one \in CheckedMdInstrumentDefinitionFixedIncome }
        \cup { [tag |-> MdInstrumentDefinitionRepoCode, body |-> one] : one \in CheckedMdInstrumentDefinitionRepo }
        \cup { [tag |-> SnapshotRefreshTopOrdersCode, body |-> one] : one \in CheckedSnapshotRefreshTopOrders }
        \cup { [tag |-> SecurityStatusWorkupCode, body |-> one] : one \in CheckedSecurityStatusWorkup }
        \cup { [tag |-> SnapshotFullRefreshTcpCode, body |-> one] : one \in CheckedSnapshotFullRefreshTcp }
        \cup { [tag |-> CollateralMarketValueCode, body |-> one] : one \in CheckedCollateralMarketValue }
        \cup { [tag |-> MdInstrumentDefinitionFxCode, body |-> one] : one \in CheckedMdInstrumentDefinitionFx }
        \cup { [tag |-> MdIncrementalRefreshBookLongQtyCode, body |-> one] : one \in CheckedMdIncrementalRefreshBookLongQty }
        \cup { [tag |-> MdIncrementalRefreshTradeSummaryLongQtyCode, body |-> one] : one \in CheckedMdIncrementalRefreshTradeSummaryLongQty }
        \cup { [tag |-> MdIncrementalRefreshVolumeLongQtyCode, body |-> one] : one \in CheckedMdIncrementalRefreshVolumeLongQty }
        \cup { [tag |-> MdIncrementalRefreshSessionStatisticsLongQtyCode, body |-> one] : one \in CheckedMdIncrementalRefreshSessionStatisticsLongQty }
        \cup { [tag |-> SnapshotFullRefreshTcpLongQtyCode, body |-> one] : one \in CheckedSnapshotFullRefreshTcpLongQty }
        \cup { [tag |-> SnapshotFullRefreshLongQtyCode, body |-> one] : one \in CheckedSnapshotFullRefreshLongQty }
        \cup { [tag |-> NegotiateCode, body |-> one] : one \in CheckedNegotiate }
        \cup { [tag |-> NegotiationRejectCode, body |-> one] : one \in CheckedNegotiationReject }
        \cup { [tag |-> NegotiationResponseCode, body |-> one] : one \in CheckedNegotiationResponse }
        \cup { [tag |-> TerminateCode, body |-> one] : one \in CheckedTerminate }
        \cup { [tag |-> MarketDataRequestCode, body |-> one] : one \in CheckedMarketDataRequest }
        \cup { [tag |-> RequestAckCode, body |-> one] : one \in CheckedRequestAck }
        \cup { [tag |-> RequestRejectCode, body |-> one] : one \in CheckedRequestReject }
        \cup { [tag |-> SecurityListRequestCode, body |-> one] : one \in CheckedSecurityListRequest }
        \cup { [tag |-> SecurityStatusRequestCode, body |-> one] : one \in CheckedSecurityStatusRequest }
        \cup { [tag |-> SubscriberHeartbeatCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Mdp3 Message, framed by Message Size                                    *)
(***************************************************************************)

Mdp3Message ==
    [ blockLength : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeMdp3MessageBody(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag[2], 2)
        \o EncodeUIntLE(message.payload.tag[1], 2)
        \o message.version
        \o EncodePayload(message.payload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeMdp3Message(message) ==
    LET body == EncodeMdp3MessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMdp3MessageBody(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadUIntLE(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(schemaId.value, templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

DecodeMdp3Message(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMdp3MessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMdp3Message ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Mdp3 Message at zero, then each field in turn at the values it is checked at *)
CheckedMdp3Message ==
    { ZeroMdp3Message }
        \cup { [ZeroMdp3Message EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMdp3Message EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroMdp3Message EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Mdp3 Message, written one after another *)
RECURSIVE EncodeMdp3MessageList(_)
EncodeMdp3MessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMdp3Message(Head(messages)) \o EncodeMdp3MessageList(Tail(messages))

(* As many Mdp3 Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMdp3MessageAll(_)
ReadMdp3MessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMdp3Message(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMdp3MessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mdp3 Message of each kind, for the lists that carry them *)
OneMdp3Message ==
    { [ZeroMdp3Message EXCEPT !.payload = [tag |-> ChannelResetCode, body |-> ZeroChannelReset]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> AdminLoginCode, body |-> ZeroAdminLogin]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> AdminLogoutCode, body |-> ZeroAdminLogout]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SecurityStatusCode, body |-> ZeroSecurityStatus]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshVolumeCode, body |-> ZeroMdIncrementalRefreshVolume]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> QuoteRequestCode, body |-> ZeroQuoteRequest]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshBookCode, body |-> ZeroMdIncrementalRefreshBook]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshOrderBookCode, body |-> ZeroMdIncrementalRefreshOrderBook]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeSummaryCode, body |-> ZeroMdIncrementalRefreshTradeSummary]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshDailyStatisticsCode, body |-> ZeroMdIncrementalRefreshDailyStatistics]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshLimitsBandingCode, body |-> ZeroMdIncrementalRefreshLimitsBanding]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshSessionStatisticsCode, body |-> ZeroMdIncrementalRefreshSessionStatistics]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SnapshotFullRefreshCode, body |-> ZeroSnapshotFullRefresh]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SnapshotFullRefreshOrderBookCode, body |-> ZeroSnapshotFullRefreshOrderBook]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdInstrumentDefinitionFutureCode, body |-> ZeroMdInstrumentDefinitionFuture]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdInstrumentDefinitionOptionCode, body |-> ZeroMdInstrumentDefinitionOption]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdInstrumentDefinitionSpreadCode, body |-> ZeroMdInstrumentDefinitionSpread]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdInstrumentDefinitionFixedIncomeCode, body |-> ZeroMdInstrumentDefinitionFixedIncome]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdInstrumentDefinitionRepoCode, body |-> ZeroMdInstrumentDefinitionRepo]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SnapshotRefreshTopOrdersCode, body |-> ZeroSnapshotRefreshTopOrders]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SecurityStatusWorkupCode, body |-> ZeroSecurityStatusWorkup]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SnapshotFullRefreshTcpCode, body |-> ZeroSnapshotFullRefreshTcp]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> CollateralMarketValueCode, body |-> ZeroCollateralMarketValue]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdInstrumentDefinitionFxCode, body |-> ZeroMdInstrumentDefinitionFx]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshBookLongQtyCode, body |-> ZeroMdIncrementalRefreshBookLongQty]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeSummaryLongQtyCode, body |-> ZeroMdIncrementalRefreshTradeSummaryLongQty]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshVolumeLongQtyCode, body |-> ZeroMdIncrementalRefreshVolumeLongQty]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MdIncrementalRefreshSessionStatisticsLongQtyCode, body |-> ZeroMdIncrementalRefreshSessionStatisticsLongQty]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SnapshotFullRefreshTcpLongQtyCode, body |-> ZeroSnapshotFullRefreshTcpLongQty]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SnapshotFullRefreshLongQtyCode, body |-> ZeroSnapshotFullRefreshLongQty]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> NegotiateCode, body |-> ZeroNegotiate]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> NegotiationRejectCode, body |-> ZeroNegotiationReject]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> NegotiationResponseCode, body |-> ZeroNegotiationResponse]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> TerminateCode, body |-> ZeroTerminate]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> MarketDataRequestCode, body |-> ZeroMarketDataRequest]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> RequestAckCode, body |-> ZeroRequestAck]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> RequestRejectCode, body |-> ZeroRequestReject]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SecurityListRequestCode, body |-> ZeroSecurityListRequest]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SecurityStatusRequestCode, body |-> ZeroSecurityStatusRequest]],
      [ZeroMdp3Message EXCEPT !.payload = [tag |-> SubscriberHeartbeatCode, body |-> [empty |-> 0]]] }

(***************************************************************************)
(* Udp Packet                                                              *)
(***************************************************************************)

UdpPacket ==
    [ binaryPacketHeader : BinaryPacketHeader,
      mdp3Message        : SampleLists(OneMdp3Message) ]

EncodeUdpPacket(message) ==
    EncodeBinaryPacketHeader(message.binaryPacketHeader)
        \o EncodeMdp3MessageList(message.mdp3Message)

DecodeUdpPacket(bytes) ==
    LET binaryPacketHeader == DecodeBinaryPacketHeader(bytes) IN IF ~binaryPacketHeader.ok THEN Fail ELSE
    LET mdp3Message == ReadMdp3MessageAll(binaryPacketHeader.rest) IN IF ~mdp3Message.ok THEN Fail ELSE
    Ok([ binaryPacketHeader |-> binaryPacketHeader.value,
         mdp3Message        |-> mdp3Message.value ], mdp3Message.rest)

ZeroUdpPacket ==
    [ binaryPacketHeader |-> ZeroBinaryPacketHeader,
      mdp3Message        |-> << >> ]

(* Udp Packet at zero, then each field in turn at the values it is checked at *)
CheckedUdpPacket ==
    { ZeroUdpPacket }
        \cup { [ZeroUdpPacket EXCEPT !.binaryPacketHeader = one] : one \in CheckedBinaryPacketHeader }
        \cup { [ZeroUdpPacket EXCEPT !.mdp3Message = one] : one \in SampleLists(OneMdp3Message) }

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

(* Every Channel Reset Group decodes back to what was encoded, and leaves nothing over *)
RoundTripChannelResetGroup ==
    \A message \in CheckedChannelResetGroup :
        LET read == DecodeChannelResetGroup(EncodeChannelResetGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Channel Reset Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripChannelResetGroups ==
    \A message \in CheckedChannelResetGroups :
        LET read == DecodeChannelResetGroups(EncodeChannelResetGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Channel Reset decodes back to what was encoded, and leaves nothing over *)
RoundTripChannelReset ==
    \A message \in CheckedChannelReset :
        LET read == DecodeChannelReset(EncodeChannelReset(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Admin Login decodes back to what was encoded, and leaves nothing over *)
RoundTripAdminLogin ==
    \A message \in CheckedAdminLogin :
        LET read == DecodeAdminLogin(EncodeAdminLogin(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Admin Logout decodes back to what was encoded, and leaves nothing over *)
RoundTripAdminLogout ==
    \A message \in CheckedAdminLogout :
        LET read == DecodeAdminLogout(EncodeAdminLogout(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatus ==
    \A message \in CheckedSecurityStatus :
        LET read == DecodeSecurityStatus(EncodeSecurityStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Volume Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshVolumeGroup ==
    \A message \in CheckedIncrementalRefreshVolumeGroup :
        LET read == DecodeIncrementalRefreshVolumeGroup(EncodeIncrementalRefreshVolumeGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Volume Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshVolumeGroups ==
    \A message \in CheckedIncrementalRefreshVolumeGroups :
        LET read == DecodeIncrementalRefreshVolumeGroups(EncodeIncrementalRefreshVolumeGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Volume decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshVolume ==
    \A message \in CheckedMdIncrementalRefreshVolume :
        LET read == DecodeMdIncrementalRefreshVolume(EncodeMdIncrementalRefreshVolume(message))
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

(* Every Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequest ==
    \A message \in CheckedQuoteRequest :
        LET read == DecodeQuoteRequest(EncodeQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookGroup ==
    \A message \in CheckedIncrementalRefreshBookGroup :
        LET read == DecodeIncrementalRefreshBookGroup(EncodeIncrementalRefreshBookGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookGroups ==
    \A message \in CheckedIncrementalRefreshBookGroups :
        LET read == DecodeIncrementalRefreshBookGroups(EncodeIncrementalRefreshBookGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Order Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookOrderIdGroup ==
    \A message \in CheckedIncrementalRefreshBookOrderIdGroup :
        LET read == DecodeIncrementalRefreshBookOrderIdGroup(EncodeIncrementalRefreshBookOrderIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Order Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookOrderIdGroups ==
    \A message \in CheckedIncrementalRefreshBookOrderIdGroups :
        LET read == DecodeIncrementalRefreshBookOrderIdGroups(EncodeIncrementalRefreshBookOrderIdGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Book decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshBook ==
    \A message \in CheckedMdIncrementalRefreshBook :
        LET read == DecodeMdIncrementalRefreshBook(EncodeMdIncrementalRefreshBook(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Order Book Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshOrderBookGroup ==
    \A message \in CheckedIncrementalRefreshOrderBookGroup :
        LET read == DecodeIncrementalRefreshOrderBookGroup(EncodeIncrementalRefreshOrderBookGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Order Book Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshOrderBookGroups ==
    \A message \in CheckedIncrementalRefreshOrderBookGroups :
        LET read == DecodeIncrementalRefreshOrderBookGroups(EncodeIncrementalRefreshOrderBookGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Order Book decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshOrderBook ==
    \A message \in CheckedMdIncrementalRefreshOrderBook :
        LET read == DecodeMdIncrementalRefreshOrderBook(EncodeMdIncrementalRefreshOrderBook(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryGroup ==
    \A message \in CheckedIncrementalRefreshTradeSummaryGroup :
        LET read == DecodeIncrementalRefreshTradeSummaryGroup(EncodeIncrementalRefreshTradeSummaryGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryGroups ==
    \A message \in CheckedIncrementalRefreshTradeSummaryGroups :
        LET read == DecodeIncrementalRefreshTradeSummaryGroups(EncodeIncrementalRefreshTradeSummaryGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Order Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryOrderIdGroup ==
    \A message \in CheckedIncrementalRefreshTradeSummaryOrderIdGroup :
        LET read == DecodeIncrementalRefreshTradeSummaryOrderIdGroup(EncodeIncrementalRefreshTradeSummaryOrderIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Order Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryOrderIdGroups ==
    \A message \in CheckedIncrementalRefreshTradeSummaryOrderIdGroups :
        LET read == DecodeIncrementalRefreshTradeSummaryOrderIdGroups(EncodeIncrementalRefreshTradeSummaryOrderIdGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Trade Summary decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshTradeSummary ==
    \A message \in CheckedMdIncrementalRefreshTradeSummary :
        LET read == DecodeMdIncrementalRefreshTradeSummary(EncodeMdIncrementalRefreshTradeSummary(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Daily Statistics Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshDailyStatisticsGroup ==
    \A message \in CheckedIncrementalRefreshDailyStatisticsGroup :
        LET read == DecodeIncrementalRefreshDailyStatisticsGroup(EncodeIncrementalRefreshDailyStatisticsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Daily Statistics Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshDailyStatisticsGroups ==
    \A message \in CheckedIncrementalRefreshDailyStatisticsGroups :
        LET read == DecodeIncrementalRefreshDailyStatisticsGroups(EncodeIncrementalRefreshDailyStatisticsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Daily Statistics decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshDailyStatistics ==
    \A message \in CheckedMdIncrementalRefreshDailyStatistics :
        LET read == DecodeMdIncrementalRefreshDailyStatistics(EncodeMdIncrementalRefreshDailyStatistics(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Limits Banding Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshLimitsBandingGroup ==
    \A message \in CheckedIncrementalRefreshLimitsBandingGroup :
        LET read == DecodeIncrementalRefreshLimitsBandingGroup(EncodeIncrementalRefreshLimitsBandingGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Limits Banding Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshLimitsBandingGroups ==
    \A message \in CheckedIncrementalRefreshLimitsBandingGroups :
        LET read == DecodeIncrementalRefreshLimitsBandingGroups(EncodeIncrementalRefreshLimitsBandingGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Limits Banding decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshLimitsBanding ==
    \A message \in CheckedMdIncrementalRefreshLimitsBanding :
        LET read == DecodeMdIncrementalRefreshLimitsBanding(EncodeMdIncrementalRefreshLimitsBanding(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Session Statistics Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshSessionStatisticsGroup ==
    \A message \in CheckedIncrementalRefreshSessionStatisticsGroup :
        LET read == DecodeIncrementalRefreshSessionStatisticsGroup(EncodeIncrementalRefreshSessionStatisticsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Session Statistics Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshSessionStatisticsGroups ==
    \A message \in CheckedIncrementalRefreshSessionStatisticsGroups :
        LET read == DecodeIncrementalRefreshSessionStatisticsGroups(EncodeIncrementalRefreshSessionStatisticsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Session Statistics decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshSessionStatistics ==
    \A message \in CheckedMdIncrementalRefreshSessionStatistics :
        LET read == DecodeMdIncrementalRefreshSessionStatistics(EncodeMdIncrementalRefreshSessionStatistics(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshGroup ==
    \A message \in CheckedSnapshotFullRefreshGroup :
        LET read == DecodeSnapshotFullRefreshGroup(EncodeSnapshotFullRefreshGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshGroups ==
    \A message \in CheckedSnapshotFullRefreshGroups :
        LET read == DecodeSnapshotFullRefreshGroups(EncodeSnapshotFullRefreshGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefresh ==
    \A message \in CheckedSnapshotFullRefresh :
        LET read == DecodeSnapshotFullRefresh(EncodeSnapshotFullRefresh(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Order Book Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshOrderBookGroup ==
    \A message \in CheckedSnapshotFullRefreshOrderBookGroup :
        LET read == DecodeSnapshotFullRefreshOrderBookGroup(EncodeSnapshotFullRefreshOrderBookGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Order Book Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshOrderBookGroups ==
    \A message \in CheckedSnapshotFullRefreshOrderBookGroups :
        LET read == DecodeSnapshotFullRefreshOrderBookGroups(EncodeSnapshotFullRefreshOrderBookGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Order Book decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshOrderBook ==
    \A message \in CheckedSnapshotFullRefreshOrderBook :
        LET read == DecodeSnapshotFullRefreshOrderBook(EncodeSnapshotFullRefreshOrderBook(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear ==
    \A message \in CheckedMaturityMonthYear :
        LET read == DecodeMaturityMonthYear(EncodeMaturityMonthYear(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup ==
    \A message \in CheckedEventsGroup :
        LET read == DecodeEventsGroup(EncodeEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups ==
    \A message \in CheckedEventsGroups :
        LET read == DecodeEventsGroups(EncodeEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroup ==
    \A message \in CheckedFeedTypesGroup :
        LET read == DecodeFeedTypesGroup(EncodeFeedTypesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroups ==
    \A message \in CheckedFeedTypesGroups :
        LET read == DecodeFeedTypesGroups(EncodeFeedTypesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroup ==
    \A message \in CheckedInstAttribGroup :
        LET read == DecodeInstAttribGroup(EncodeInstAttribGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroups ==
    \A message \in CheckedInstAttribGroups :
        LET read == DecodeInstAttribGroups(EncodeInstAttribGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroup ==
    \A message \in CheckedLotTypeRulesGroup :
        LET read == DecodeLotTypeRulesGroup(EncodeLotTypeRulesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroups ==
    \A message \in CheckedLotTypeRulesGroups :
        LET read == DecodeLotTypeRulesGroups(EncodeLotTypeRulesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Instrument Definition Future decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionFuture ==
    \A message \in CheckedMdInstrumentDefinitionFuture :
        LET read == DecodeMdInstrumentDefinitionFuture(EncodeMdInstrumentDefinitionFuture(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear2 ==
    \A message \in CheckedMaturityMonthYear2 :
        LET read == DecodeMaturityMonthYear2(EncodeMaturityMonthYear2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup2 ==
    \A message \in CheckedEventsGroup2 :
        LET read == DecodeEventsGroup2(EncodeEventsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups2 ==
    \A message \in CheckedEventsGroups2 :
        LET read == DecodeEventsGroups2(EncodeEventsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroup2 ==
    \A message \in CheckedFeedTypesGroup2 :
        LET read == DecodeFeedTypesGroup2(EncodeFeedTypesGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroups2 ==
    \A message \in CheckedFeedTypesGroups2 :
        LET read == DecodeFeedTypesGroups2(EncodeFeedTypesGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroup2 ==
    \A message \in CheckedInstAttribGroup2 :
        LET read == DecodeInstAttribGroup2(EncodeInstAttribGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroups2 ==
    \A message \in CheckedInstAttribGroups2 :
        LET read == DecodeInstAttribGroups2(EncodeInstAttribGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroup2 ==
    \A message \in CheckedLotTypeRulesGroup2 :
        LET read == DecodeLotTypeRulesGroup2(EncodeLotTypeRulesGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroups2 ==
    \A message \in CheckedLotTypeRulesGroups2 :
        LET read == DecodeLotTypeRulesGroups2(EncodeLotTypeRulesGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionUnderlyingsGroup ==
    \A message \in CheckedOptionUnderlyingsGroup :
        LET read == DecodeOptionUnderlyingsGroup(EncodeOptionUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionUnderlyingsGroups ==
    \A message \in CheckedOptionUnderlyingsGroups :
        LET read == DecodeOptionUnderlyingsGroups(EncodeOptionUnderlyingsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Related Instruments Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionRelatedInstrumentsGroup ==
    \A message \in CheckedOptionRelatedInstrumentsGroup :
        LET read == DecodeOptionRelatedInstrumentsGroup(EncodeOptionRelatedInstrumentsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Related Instruments Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionRelatedInstrumentsGroups ==
    \A message \in CheckedOptionRelatedInstrumentsGroups :
        LET read == DecodeOptionRelatedInstrumentsGroups(EncodeOptionRelatedInstrumentsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Instrument Definition Option decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionOption ==
    \A message \in CheckedMdInstrumentDefinitionOption :
        LET read == DecodeMdInstrumentDefinitionOption(EncodeMdInstrumentDefinitionOption(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear3 ==
    \A message \in CheckedMaturityMonthYear3 :
        LET read == DecodeMaturityMonthYear3(EncodeMaturityMonthYear3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup3 ==
    \A message \in CheckedEventsGroup3 :
        LET read == DecodeEventsGroup3(EncodeEventsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups3 ==
    \A message \in CheckedEventsGroups3 :
        LET read == DecodeEventsGroups3(EncodeEventsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroup3 ==
    \A message \in CheckedFeedTypesGroup3 :
        LET read == DecodeFeedTypesGroup3(EncodeFeedTypesGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroups3 ==
    \A message \in CheckedFeedTypesGroups3 :
        LET read == DecodeFeedTypesGroups3(EncodeFeedTypesGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroup3 ==
    \A message \in CheckedInstAttribGroup3 :
        LET read == DecodeInstAttribGroup3(EncodeInstAttribGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroups3 ==
    \A message \in CheckedInstAttribGroups3 :
        LET read == DecodeInstAttribGroups3(EncodeInstAttribGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroup3 ==
    \A message \in CheckedLotTypeRulesGroup3 :
        LET read == DecodeLotTypeRulesGroup3(EncodeLotTypeRulesGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroups3 ==
    \A message \in CheckedLotTypeRulesGroups3 :
        LET read == DecodeLotTypeRulesGroups3(EncodeLotTypeRulesGroups3(message))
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

(* Every Md Instrument Definition Spread decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionSpread ==
    \A message \in CheckedMdInstrumentDefinitionSpread :
        LET read == DecodeMdInstrumentDefinitionSpread(EncodeMdInstrumentDefinitionSpread(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup4 ==
    \A message \in CheckedEventsGroup4 :
        LET read == DecodeEventsGroup4(EncodeEventsGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups4 ==
    \A message \in CheckedEventsGroups4 :
        LET read == DecodeEventsGroups4(EncodeEventsGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroup4 ==
    \A message \in CheckedFeedTypesGroup4 :
        LET read == DecodeFeedTypesGroup4(EncodeFeedTypesGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroups4 ==
    \A message \in CheckedFeedTypesGroups4 :
        LET read == DecodeFeedTypesGroups4(EncodeFeedTypesGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroup4 ==
    \A message \in CheckedInstAttribGroup4 :
        LET read == DecodeInstAttribGroup4(EncodeInstAttribGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroups4 ==
    \A message \in CheckedInstAttribGroups4 :
        LET read == DecodeInstAttribGroups4(EncodeInstAttribGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroup4 ==
    \A message \in CheckedLotTypeRulesGroup4 :
        LET read == DecodeLotTypeRulesGroup4(EncodeLotTypeRulesGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroups4 ==
    \A message \in CheckedLotTypeRulesGroups4 :
        LET read == DecodeLotTypeRulesGroups4(EncodeLotTypeRulesGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Instrument Definition Fixed Income decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionFixedIncome ==
    \A message \in CheckedMdInstrumentDefinitionFixedIncome :
        LET read == DecodeMdInstrumentDefinitionFixedIncome(EncodeMdInstrumentDefinitionFixedIncome(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup5 ==
    \A message \in CheckedEventsGroup5 :
        LET read == DecodeEventsGroup5(EncodeEventsGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups5 ==
    \A message \in CheckedEventsGroups5 :
        LET read == DecodeEventsGroups5(EncodeEventsGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroup5 ==
    \A message \in CheckedFeedTypesGroup5 :
        LET read == DecodeFeedTypesGroup5(EncodeFeedTypesGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroups5 ==
    \A message \in CheckedFeedTypesGroups5 :
        LET read == DecodeFeedTypesGroups5(EncodeFeedTypesGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroup5 ==
    \A message \in CheckedInstAttribGroup5 :
        LET read == DecodeInstAttribGroup5(EncodeInstAttribGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroups5 ==
    \A message \in CheckedInstAttribGroups5 :
        LET read == DecodeInstAttribGroups5(EncodeInstAttribGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroup5 ==
    \A message \in CheckedLotTypeRulesGroup5 :
        LET read == DecodeLotTypeRulesGroup5(EncodeLotTypeRulesGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Type Rules Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLotTypeRulesGroups5 ==
    \A message \in CheckedLotTypeRulesGroups5 :
        LET read == DecodeLotTypeRulesGroups5(EncodeLotTypeRulesGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Repo Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRepoUnderlyingsGroup ==
    \A message \in CheckedRepoUnderlyingsGroup :
        LET read == DecodeRepoUnderlyingsGroup(EncodeRepoUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Repo Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRepoUnderlyingsGroups ==
    \A message \in CheckedRepoUnderlyingsGroups :
        LET read == DecodeRepoUnderlyingsGroups(EncodeRepoUnderlyingsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Repo Related Instruments Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRepoRelatedInstrumentsGroup ==
    \A message \in CheckedRepoRelatedInstrumentsGroup :
        LET read == DecodeRepoRelatedInstrumentsGroup(EncodeRepoRelatedInstrumentsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Repo Related Instruments Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRepoRelatedInstrumentsGroups ==
    \A message \in CheckedRepoRelatedInstrumentsGroups :
        LET read == DecodeRepoRelatedInstrumentsGroups(EncodeRepoRelatedInstrumentsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Dates Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenDatesGroup ==
    \A message \in CheckedBrokenDatesGroup :
        LET read == DecodeBrokenDatesGroup(EncodeBrokenDatesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Dates Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenDatesGroups ==
    \A message \in CheckedBrokenDatesGroups :
        LET read == DecodeBrokenDatesGroups(EncodeBrokenDatesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Instrument Definition Repo decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionRepo ==
    \A message \in CheckedMdInstrumentDefinitionRepo :
        LET read == DecodeMdInstrumentDefinitionRepo(EncodeMdInstrumentDefinitionRepo(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Refresh Top Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotRefreshTopOrdersGroup ==
    \A message \in CheckedSnapshotRefreshTopOrdersGroup :
        LET read == DecodeSnapshotRefreshTopOrdersGroup(EncodeSnapshotRefreshTopOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Refresh Top Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotRefreshTopOrdersGroups ==
    \A message \in CheckedSnapshotRefreshTopOrdersGroups :
        LET read == DecodeSnapshotRefreshTopOrdersGroups(EncodeSnapshotRefreshTopOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Refresh Top Orders decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotRefreshTopOrders ==
    \A message \in CheckedSnapshotRefreshTopOrders :
        LET read == DecodeSnapshotRefreshTopOrders(EncodeSnapshotRefreshTopOrders(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Workup Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusWorkupGroup ==
    \A message \in CheckedSecurityStatusWorkupGroup :
        LET read == DecodeSecurityStatusWorkupGroup(EncodeSecurityStatusWorkupGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Workup Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusWorkupGroups ==
    \A message \in CheckedSecurityStatusWorkupGroups :
        LET read == DecodeSecurityStatusWorkupGroups(EncodeSecurityStatusWorkupGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Workup decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusWorkup ==
    \A message \in CheckedSecurityStatusWorkup :
        LET read == DecodeSecurityStatusWorkup(EncodeSecurityStatusWorkup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Tcp Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshTcpGroup ==
    \A message \in CheckedSnapshotFullRefreshTcpGroup :
        LET read == DecodeSnapshotFullRefreshTcpGroup(EncodeSnapshotFullRefreshTcpGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Tcp Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshTcpGroups ==
    \A message \in CheckedSnapshotFullRefreshTcpGroups :
        LET read == DecodeSnapshotFullRefreshTcpGroups(EncodeSnapshotFullRefreshTcpGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Tcp decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshTcp ==
    \A message \in CheckedSnapshotFullRefreshTcp :
        LET read == DecodeSnapshotFullRefreshTcp(EncodeSnapshotFullRefreshTcp(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Collateral Market Value Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCollateralMarketValueGroup ==
    \A message \in CheckedCollateralMarketValueGroup :
        LET read == DecodeCollateralMarketValueGroup(EncodeCollateralMarketValueGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Collateral Market Value Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCollateralMarketValueGroups ==
    \A message \in CheckedCollateralMarketValueGroups :
        LET read == DecodeCollateralMarketValueGroups(EncodeCollateralMarketValueGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Collateral Market Value decodes back to what was encoded, and leaves nothing over *)
RoundTripCollateralMarketValue ==
    \A message \in CheckedCollateralMarketValue :
        LET read == DecodeCollateralMarketValue(EncodeCollateralMarketValue(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear4 ==
    \A message \in CheckedMaturityMonthYear4 :
        LET read == DecodeMaturityMonthYear4(EncodeMaturityMonthYear4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup6 ==
    \A message \in CheckedEventsGroup6 :
        LET read == DecodeEventsGroup6(EncodeEventsGroup6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups6 ==
    \A message \in CheckedEventsGroups6 :
        LET read == DecodeEventsGroups6(EncodeEventsGroups6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroup6 ==
    \A message \in CheckedFeedTypesGroup6 :
        LET read == DecodeFeedTypesGroup6(EncodeFeedTypesGroup6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFeedTypesGroups6 ==
    \A message \in CheckedFeedTypesGroups6 :
        LET read == DecodeFeedTypesGroups6(EncodeFeedTypesGroups6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroup6 ==
    \A message \in CheckedInstAttribGroup6 :
        LET read == DecodeInstAttribGroup6(EncodeInstAttribGroup6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroups6 ==
    \A message \in CheckedInstAttribGroups6 :
        LET read == DecodeInstAttribGroups6(EncodeInstAttribGroups6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fx Lot Type Rules Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFxLotTypeRulesGroup ==
    \A message \in CheckedFxLotTypeRulesGroup :
        LET read == DecodeFxLotTypeRulesGroup(EncodeFxLotTypeRulesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fx Lot Type Rules Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFxLotTypeRulesGroups ==
    \A message \in CheckedFxLotTypeRulesGroups :
        LET read == DecodeFxLotTypeRulesGroups(EncodeFxLotTypeRulesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Sessions Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionsGroup ==
    \A message \in CheckedTradingSessionsGroup :
        LET read == DecodeTradingSessionsGroup(EncodeTradingSessionsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Sessions Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionsGroups ==
    \A message \in CheckedTradingSessionsGroups :
        LET read == DecodeTradingSessionsGroups(EncodeTradingSessionsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Instrument Definition Fx decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionFx ==
    \A message \in CheckedMdInstrumentDefinitionFx :
        LET read == DecodeMdInstrumentDefinitionFx(EncodeMdInstrumentDefinitionFx(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Long Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookLongGroup ==
    \A message \in CheckedIncrementalRefreshBookLongGroup :
        LET read == DecodeIncrementalRefreshBookLongGroup(EncodeIncrementalRefreshBookLongGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Long Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookLongGroups ==
    \A message \in CheckedIncrementalRefreshBookLongGroups :
        LET read == DecodeIncrementalRefreshBookLongGroups(EncodeIncrementalRefreshBookLongGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Order Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookOrderIdGroup2 ==
    \A message \in CheckedIncrementalRefreshBookOrderIdGroup2 :
        LET read == DecodeIncrementalRefreshBookOrderIdGroup2(EncodeIncrementalRefreshBookOrderIdGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Book Order Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshBookOrderIdGroups2 ==
    \A message \in CheckedIncrementalRefreshBookOrderIdGroups2 :
        LET read == DecodeIncrementalRefreshBookOrderIdGroups2(EncodeIncrementalRefreshBookOrderIdGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Book Long Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshBookLongQty ==
    \A message \in CheckedMdIncrementalRefreshBookLongQty :
        LET read == DecodeMdIncrementalRefreshBookLongQty(EncodeMdIncrementalRefreshBookLongQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Long Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryLongGroup ==
    \A message \in CheckedIncrementalRefreshTradeSummaryLongGroup :
        LET read == DecodeIncrementalRefreshTradeSummaryLongGroup(EncodeIncrementalRefreshTradeSummaryLongGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Long Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryLongGroups ==
    \A message \in CheckedIncrementalRefreshTradeSummaryLongGroups :
        LET read == DecodeIncrementalRefreshTradeSummaryLongGroups(EncodeIncrementalRefreshTradeSummaryLongGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Order Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryOrderIdGroup2 ==
    \A message \in CheckedIncrementalRefreshTradeSummaryOrderIdGroup2 :
        LET read == DecodeIncrementalRefreshTradeSummaryOrderIdGroup2(EncodeIncrementalRefreshTradeSummaryOrderIdGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Trade Summary Order Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshTradeSummaryOrderIdGroups2 ==
    \A message \in CheckedIncrementalRefreshTradeSummaryOrderIdGroups2 :
        LET read == DecodeIncrementalRefreshTradeSummaryOrderIdGroups2(EncodeIncrementalRefreshTradeSummaryOrderIdGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Trade Summary Long Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshTradeSummaryLongQty ==
    \A message \in CheckedMdIncrementalRefreshTradeSummaryLongQty :
        LET read == DecodeMdIncrementalRefreshTradeSummaryLongQty(EncodeMdIncrementalRefreshTradeSummaryLongQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Volume Long Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshVolumeLongGroup ==
    \A message \in CheckedIncrementalRefreshVolumeLongGroup :
        LET read == DecodeIncrementalRefreshVolumeLongGroup(EncodeIncrementalRefreshVolumeLongGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Volume Long Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshVolumeLongGroups ==
    \A message \in CheckedIncrementalRefreshVolumeLongGroups :
        LET read == DecodeIncrementalRefreshVolumeLongGroups(EncodeIncrementalRefreshVolumeLongGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Volume Long Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshVolumeLongQty ==
    \A message \in CheckedMdIncrementalRefreshVolumeLongQty :
        LET read == DecodeMdIncrementalRefreshVolumeLongQty(EncodeMdIncrementalRefreshVolumeLongQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Session Statistics Long Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshSessionStatisticsLongGroup ==
    \A message \in CheckedIncrementalRefreshSessionStatisticsLongGroup :
        LET read == DecodeIncrementalRefreshSessionStatisticsLongGroup(EncodeIncrementalRefreshSessionStatisticsLongGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Session Statistics Long Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshSessionStatisticsLongGroups ==
    \A message \in CheckedIncrementalRefreshSessionStatisticsLongGroups :
        LET read == DecodeIncrementalRefreshSessionStatisticsLongGroups(EncodeIncrementalRefreshSessionStatisticsLongGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Session Statistics Long Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshSessionStatisticsLongQty ==
    \A message \in CheckedMdIncrementalRefreshSessionStatisticsLongQty :
        LET read == DecodeMdIncrementalRefreshSessionStatisticsLongQty(EncodeMdIncrementalRefreshSessionStatisticsLongQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Long Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshLongGroup ==
    \A message \in CheckedSnapshotFullRefreshLongGroup :
        LET read == DecodeSnapshotFullRefreshLongGroup(EncodeSnapshotFullRefreshLongGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Long Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshLongGroups ==
    \A message \in CheckedSnapshotFullRefreshLongGroups :
        LET read == DecodeSnapshotFullRefreshLongGroups(EncodeSnapshotFullRefreshLongGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Tcp Long Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshTcpLongQty ==
    \A message \in CheckedSnapshotFullRefreshTcpLongQty :
        LET read == DecodeSnapshotFullRefreshTcpLongQty(EncodeSnapshotFullRefreshTcpLongQty(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Long Group decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshLongGroup2 ==
    \A message \in CheckedSnapshotFullRefreshLongGroup2 :
        LET read == DecodeSnapshotFullRefreshLongGroup2(EncodeSnapshotFullRefreshLongGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Long Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshLongGroups2 ==
    \A message \in CheckedSnapshotFullRefreshLongGroups2 :
        LET read == DecodeSnapshotFullRefreshLongGroups2(EncodeSnapshotFullRefreshLongGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Long Qty decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshLongQty ==
    \A message \in CheckedSnapshotFullRefreshLongQty :
        LET read == DecodeSnapshotFullRefreshLongQty(EncodeSnapshotFullRefreshLongQty(message))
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

(* Every Negotiation Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripNegotiationReject ==
    \A message \in CheckedNegotiationReject :
        LET read == DecodeNegotiationReject(EncodeNegotiationReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Negotiation Response decodes back to what was encoded, and leaves nothing over *)
RoundTripNegotiationResponse ==
    \A message \in CheckedNegotiationResponse :
        LET read == DecodeNegotiationResponse(EncodeNegotiationResponse(message))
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

(* Every Request Ack Security Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestAckSecurityGroup ==
    \A message \in CheckedRequestAckSecurityGroup :
        LET read == DecodeRequestAckSecurityGroup(EncodeRequestAckSecurityGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Ack Security Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestAckSecurityGroups ==
    \A message \in CheckedRequestAckSecurityGroups :
        LET read == DecodeRequestAckSecurityGroups(EncodeRequestAckSecurityGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Ack Related Symbol Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestAckRelatedSymbolGroup ==
    \A message \in CheckedRequestAckRelatedSymbolGroup :
        LET read == DecodeRequestAckRelatedSymbolGroup(EncodeRequestAckRelatedSymbolGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Ack Related Symbol Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestAckRelatedSymbolGroups ==
    \A message \in CheckedRequestAckRelatedSymbolGroups :
        LET read == DecodeRequestAckRelatedSymbolGroups(EncodeRequestAckRelatedSymbolGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Ack decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestAck ==
    \A message \in CheckedRequestAck :
        LET read == DecodeRequestAck(EncodeRequestAck(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestReject ==
    \A message \in CheckedRequestReject :
        LET read == DecodeRequestReject(EncodeRequestReject(message))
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

(* Every Mdp3 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMdp3Message ==
    \A message \in CheckedMdp3Message :
        LET read == DecodeMdp3Message(EncodeMdp3Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Udp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUdpPacket ==
    \A message \in CheckedUdpPacket :
        LET read == DecodeUdpPacket(EncodeUdpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Schema Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag[1], message.tag[2], sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Size is written from the bytes it frames *)
FramesMdp3Message ==
    \A message \in CheckedMdp3Message :
        LET bytes == EncodeMdp3Message(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* Binary Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidBinaryPacketHeader ==
    << [ value |-> [ packetSequenceNumber |-> Placed(1, 4),
                     sendingTime          |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Binary Packet Header writes every byte where the model places it, and reads it from there *)
LayoutBinaryPacketHeader ==
    \A at \in DOMAIN LaidBinaryPacketHeader :
        LET laid == LaidBinaryPacketHeader[at]
            read == DecodeBinaryPacketHeader(laid.sent)
        IN  /\ EncodeBinaryPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Channel Reset Group laid out: what each field holds, and the bytes the model sends it as *)
LaidChannelResetGroup ==
    << [ value |-> [ applId |-> Placed(1, 2) ],
         sent  |-> Placed(1, 2) ] >>

(* Channel Reset Group writes every byte where the model places it, and reads it from there *)
LayoutChannelResetGroup ==
    \A at \in DOMAIN LaidChannelResetGroup :
        LET laid == LaidChannelResetGroup[at]
            read == DecodeChannelResetGroup(laid.sent)
        IN  /\ EncodeChannelResetGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Channel Reset Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidChannelResetGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     channelResetGroup |-> <<LaidChannelResetGroup[1].value, LaidChannelResetGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidChannelResetGroup[1].sent \o LaidChannelResetGroup[1].sent ] >>

(* Channel Reset Groups writes every byte where the model places it, and reads it from there *)
LayoutChannelResetGroups ==
    \A at \in DOMAIN LaidChannelResetGroups :
        LET laid == LaidChannelResetGroups[at]
            read == DecodeChannelResetGroups(laid.sent)
        IN  /\ EncodeChannelResetGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Channel Reset laid out: what each field holds, and the bytes the model sends it as *)
LaidChannelReset ==
    << [ value |-> [ transactTime        |-> Placed(1, 8),
                     matchEventIndicator |-> Placed(9, 1),
                     channelResetGroups  |-> LaidChannelResetGroups[1].value ],
         sent  |-> Placed(1, 9) \o LaidChannelResetGroups[1].sent ] >>

(* Channel Reset writes every byte where the model places it, and reads it from there *)
LayoutChannelReset ==
    \A at \in DOMAIN LaidChannelReset :
        LET laid == LaidChannelReset[at]
            read == DecodeChannelReset(laid.sent)
        IN  /\ EncodeChannelReset(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Admin Login laid out: what each field holds, and the bytes the model sends it as *)
LaidAdminLogin ==
    << [ value |-> [ heartBtInt |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Admin Login writes every byte where the model places it, and reads it from there *)
LayoutAdminLogin ==
    \A at \in DOMAIN LaidAdminLogin :
        LET laid == LaidAdminLogin[at]
            read == DecodeAdminLogin(laid.sent)
        IN  /\ EncodeAdminLogin(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Admin Logout laid out: what each field holds, and the bytes the model sends it as *)
LaidAdminLogout ==
    << [ value |-> [ logoutText |-> Placed(1, 180) ],
         sent  |-> Placed(1, 180) ] >>

(* Admin Logout writes every byte where the model places it, and reads it from there *)
LayoutAdminLogout ==
    \A at \in DOMAIN LaidAdminLogout :
        LET laid == LaidAdminLogout[at]
            read == DecodeAdminLogout(laid.sent)
        IN  /\ EncodeAdminLogout(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatus ==
    << [ value |-> [ transactTime          |-> Placed(1, 8),
                     securityGroup         |-> Placed(9, 6),
                     asset                 |-> Placed(15, 6),
                     securityIdOptional    |-> Placed(21, 4),
                     tradeDate             |-> Placed(25, 2),
                     matchEventIndicator   |-> Placed(27, 1),
                     securityTradingStatus |-> Placed(28, 1),
                     haltReason            |-> Placed(29, 1),
                     securityTradingEvent  |-> Placed(30, 1) ],
         sent  |-> Placed(1, 30) ] >>

(* Security Status writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatus ==
    \A at \in DOMAIN LaidSecurityStatus :
        LET laid == LaidSecurityStatus[at]
            read == DecodeSecurityStatus(laid.sent)
        IN  /\ EncodeSecurityStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Volume Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshVolumeGroup ==
    << [ value |-> [ mdEntrySizeShort |-> Placed(1, 4),
                     securityId       |-> Placed(5, 4),
                     rptSeq           |-> Placed(9, 4),
                     mdUpdateAction   |-> Placed(13, 1),
                     padding3         |-> Placed(14, 3) ],
         sent  |-> Placed(1, 16) ] >>

(* Incremental Refresh Volume Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshVolumeGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshVolumeGroup :
        LET laid == LaidIncrementalRefreshVolumeGroup[at]
            read == DecodeIncrementalRefreshVolumeGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshVolumeGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Volume Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshVolumeGroups ==
    << [ value |-> [ blockLength                   |-> Placed(1, 2),
                     incrementalRefreshVolumeGroup |-> <<LaidIncrementalRefreshVolumeGroup[1].value, LaidIncrementalRefreshVolumeGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshVolumeGroup[1].sent \o LaidIncrementalRefreshVolumeGroup[1].sent ] >>

(* Incremental Refresh Volume Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshVolumeGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshVolumeGroups :
        LET laid == LaidIncrementalRefreshVolumeGroups[at]
            read == DecodeIncrementalRefreshVolumeGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshVolumeGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Volume laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshVolume ==
    << [ value |-> [ transactTime                   |-> Placed(1, 8),
                     matchEventIndicator            |-> Placed(9, 1),
                     padding2                       |-> Placed(10, 2),
                     incrementalRefreshVolumeGroups |-> LaidIncrementalRefreshVolumeGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshVolumeGroups[1].sent ] >>

(* Md Incremental Refresh Volume writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshVolume ==
    \A at \in DOMAIN LaidMdIncrementalRefreshVolume :
        LET laid == LaidMdIncrementalRefreshVolume[at]
            read == DecodeMdIncrementalRefreshVolume(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshVolume(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Sym Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymGroup ==
    << [ value |-> [ symbol       |-> Placed(1, 20),
                     securityId   |-> Placed(21, 4),
                     orderQty     |-> Placed(25, 4),
                     quoteType    |-> Placed(29, 1),
                     sideOptional |-> Placed(30, 1),
                     padding2     |-> Placed(31, 2) ],
         sent  |-> Placed(1, 32) ] >>

(* Related Sym Group writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymGroup ==
    \A at \in DOMAIN LaidRelatedSymGroup :
        LET laid == LaidRelatedSymGroup[at]
            read == DecodeRelatedSymGroup(laid.sent)
        IN  /\ EncodeRelatedSymGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Sym Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymGroups ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     relatedSymGroup |-> <<LaidRelatedSymGroup[1].value, LaidRelatedSymGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRelatedSymGroup[1].sent \o LaidRelatedSymGroup[1].sent ] >>

(* Related Sym Groups writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymGroups ==
    \A at \in DOMAIN LaidRelatedSymGroups :
        LET laid == LaidRelatedSymGroups[at]
            read == DecodeRelatedSymGroups(laid.sent)
        IN  /\ EncodeRelatedSymGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequest ==
    << [ value |-> [ transactTime        |-> Placed(1, 8),
                     quoteReqId          |-> Placed(9, 23),
                     matchEventIndicator |-> Placed(32, 1),
                     padding3            |-> Placed(33, 3),
                     relatedSymGroups    |-> LaidRelatedSymGroups[1].value ],
         sent  |-> Placed(1, 35) \o LaidRelatedSymGroups[1].sent ] >>

(* Quote Request writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequest ==
    \A at \in DOMAIN LaidQuoteRequest :
        LET laid == LaidQuoteRequest[at]
            read == DecodeQuoteRequest(laid.sent)
        IN  /\ EncodeQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookGroup ==
    << [ value |-> [ mdEntryPxOptionalEx      |-> Placed(1, 8),
                     mdEntrySizeShortOptional |-> Placed(9, 4),
                     securityId               |-> Placed(13, 4),
                     rptSeq                   |-> Placed(17, 4),
                     numberOfOrdersOptional   |-> Placed(21, 4),
                     mdPriceLevel             |-> Placed(25, 1),
                     mdUpdateAction           |-> Placed(26, 1),
                     mdEntryTypeBook          |-> Placed(27, 1),
                     tradeableSize            |-> Placed(28, 4),
                     padding1                 |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Incremental Refresh Book Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshBookGroup :
        LET laid == LaidIncrementalRefreshBookGroup[at]
            read == DecodeIncrementalRefreshBookGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookGroups ==
    << [ value |-> [ blockLength                 |-> Placed(1, 2),
                     incrementalRefreshBookGroup |-> <<LaidIncrementalRefreshBookGroup[1].value, LaidIncrementalRefreshBookGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshBookGroup[1].sent \o LaidIncrementalRefreshBookGroup[1].sent ] >>

(* Incremental Refresh Book Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshBookGroups :
        LET laid == LaidIncrementalRefreshBookGroups[at]
            read == DecodeIncrementalRefreshBookGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Order Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookOrderIdGroup ==
    << [ value |-> [ orderId                 |-> Placed(1, 8),
                     mdOrderPriorityOptional |-> Placed(9, 8),
                     mdDisplayQtyOptional    |-> Placed(17, 4),
                     referenceId             |-> Placed(21, 1),
                     orderUpdateAction       |-> Placed(22, 1),
                     padding2                |-> Placed(23, 2) ],
         sent  |-> Placed(1, 24) ] >>

(* Incremental Refresh Book Order Id Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookOrderIdGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshBookOrderIdGroup :
        LET laid == LaidIncrementalRefreshBookOrderIdGroup[at]
            read == DecodeIncrementalRefreshBookOrderIdGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookOrderIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Order Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookOrderIdGroups ==
    << [ value |-> [ blockLength                        |-> Placed(1, 2),
                     padding5                           |-> Placed(3, 5),
                     incrementalRefreshBookOrderIdGroup |-> <<LaidIncrementalRefreshBookOrderIdGroup[1].value, LaidIncrementalRefreshBookOrderIdGroup[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidIncrementalRefreshBookOrderIdGroup[1].sent \o LaidIncrementalRefreshBookOrderIdGroup[1].sent ] >>

(* Incremental Refresh Book Order Id Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookOrderIdGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshBookOrderIdGroups :
        LET laid == LaidIncrementalRefreshBookOrderIdGroups[at]
            read == DecodeIncrementalRefreshBookOrderIdGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookOrderIdGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Book laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshBook ==
    << [ value |-> [ transactTime                        |-> Placed(1, 8),
                     matchEventIndicator                 |-> Placed(9, 1),
                     padding2                            |-> Placed(10, 2),
                     incrementalRefreshBookGroups        |-> LaidIncrementalRefreshBookGroups[1].value,
                     incrementalRefreshBookOrderIdGroups |-> LaidIncrementalRefreshBookOrderIdGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshBookGroups[1].sent \o LaidIncrementalRefreshBookOrderIdGroups[1].sent ] >>

(* Md Incremental Refresh Book writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshBook ==
    \A at \in DOMAIN LaidMdIncrementalRefreshBook :
        LET laid == LaidMdIncrementalRefreshBook[at]
            read == DecodeMdIncrementalRefreshBook(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshBook(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Order Book Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshOrderBookGroup ==
    << [ value |-> [ orderIdOptional         |-> Placed(1, 8),
                     mdOrderPriorityOptional |-> Placed(9, 8),
                     mdEntryPxOptionalEx     |-> Placed(17, 8),
                     mdDisplayQtyOptional    |-> Placed(25, 4),
                     securityId              |-> Placed(29, 4),
                     mdUpdateAction          |-> Placed(33, 1),
                     mdEntryTypeBook         |-> Placed(34, 1),
                     padding6                |-> Placed(35, 6) ],
         sent  |-> Placed(1, 40) ] >>

(* Incremental Refresh Order Book Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshOrderBookGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshOrderBookGroup :
        LET laid == LaidIncrementalRefreshOrderBookGroup[at]
            read == DecodeIncrementalRefreshOrderBookGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshOrderBookGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Order Book Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshOrderBookGroups ==
    << [ value |-> [ blockLength                      |-> Placed(1, 2),
                     incrementalRefreshOrderBookGroup |-> <<LaidIncrementalRefreshOrderBookGroup[1].value, LaidIncrementalRefreshOrderBookGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshOrderBookGroup[1].sent \o LaidIncrementalRefreshOrderBookGroup[1].sent ] >>

(* Incremental Refresh Order Book Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshOrderBookGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshOrderBookGroups :
        LET laid == LaidIncrementalRefreshOrderBookGroups[at]
            read == DecodeIncrementalRefreshOrderBookGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshOrderBookGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Order Book laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshOrderBook ==
    << [ value |-> [ transactTime                      |-> Placed(1, 8),
                     matchEventIndicator               |-> Placed(9, 1),
                     padding2                          |-> Placed(10, 2),
                     incrementalRefreshOrderBookGroups |-> LaidIncrementalRefreshOrderBookGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshOrderBookGroups[1].sent ] >>

(* Md Incremental Refresh Order Book writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshOrderBook ==
    \A at \in DOMAIN LaidMdIncrementalRefreshOrderBook :
        LET laid == LaidMdIncrementalRefreshOrderBook[at]
            read == DecodeMdIncrementalRefreshOrderBook(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshOrderBook(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryGroup ==
    << [ value |-> [ mdEntryPxEx          |-> Placed(1, 8),
                     mdEntrySizeShort     |-> Placed(9, 4),
                     securityId           |-> Placed(13, 4),
                     rptSeq               |-> Placed(17, 4),
                     numberOfOrders       |-> Placed(21, 4),
                     aggressorSide        |-> Placed(25, 1),
                     mdUpdateAction       |-> Placed(26, 1),
                     mdTradeEntryOptional |-> Placed(27, 4),
                     padding2             |-> Placed(31, 2) ],
         sent  |-> Placed(1, 32) ] >>

(* Incremental Refresh Trade Summary Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryGroup :
        LET laid == LaidIncrementalRefreshTradeSummaryGroup[at]
            read == DecodeIncrementalRefreshTradeSummaryGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryGroups ==
    << [ value |-> [ blockLength                         |-> Placed(1, 2),
                     incrementalRefreshTradeSummaryGroup |-> <<LaidIncrementalRefreshTradeSummaryGroup[1].value, LaidIncrementalRefreshTradeSummaryGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshTradeSummaryGroup[1].sent \o LaidIncrementalRefreshTradeSummaryGroup[1].sent ] >>

(* Incremental Refresh Trade Summary Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryGroups :
        LET laid == LaidIncrementalRefreshTradeSummaryGroups[at]
            read == DecodeIncrementalRefreshTradeSummaryGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Order Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryOrderIdGroup ==
    << [ value |-> [ orderId  |-> Placed(1, 8),
                     lastQty  |-> Placed(9, 4),
                     padding4 |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Incremental Refresh Trade Summary Order Id Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryOrderIdGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryOrderIdGroup :
        LET laid == LaidIncrementalRefreshTradeSummaryOrderIdGroup[at]
            read == DecodeIncrementalRefreshTradeSummaryOrderIdGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryOrderIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Order Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryOrderIdGroups ==
    << [ value |-> [ blockLength                                |-> Placed(1, 2),
                     padding5                                   |-> Placed(3, 5),
                     incrementalRefreshTradeSummaryOrderIdGroup |-> <<LaidIncrementalRefreshTradeSummaryOrderIdGroup[1].value, LaidIncrementalRefreshTradeSummaryOrderIdGroup[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidIncrementalRefreshTradeSummaryOrderIdGroup[1].sent \o LaidIncrementalRefreshTradeSummaryOrderIdGroup[1].sent ] >>

(* Incremental Refresh Trade Summary Order Id Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryOrderIdGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryOrderIdGroups :
        LET laid == LaidIncrementalRefreshTradeSummaryOrderIdGroups[at]
            read == DecodeIncrementalRefreshTradeSummaryOrderIdGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryOrderIdGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Trade Summary laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshTradeSummary ==
    << [ value |-> [ transactTime                                |-> Placed(1, 8),
                     matchEventIndicator                         |-> Placed(9, 1),
                     padding2                                    |-> Placed(10, 2),
                     incrementalRefreshTradeSummaryGroups        |-> LaidIncrementalRefreshTradeSummaryGroups[1].value,
                     incrementalRefreshTradeSummaryOrderIdGroups |-> LaidIncrementalRefreshTradeSummaryOrderIdGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshTradeSummaryGroups[1].sent \o LaidIncrementalRefreshTradeSummaryOrderIdGroups[1].sent ] >>

(* Md Incremental Refresh Trade Summary writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshTradeSummary ==
    \A at \in DOMAIN LaidMdIncrementalRefreshTradeSummary :
        LET laid == LaidMdIncrementalRefreshTradeSummary[at]
            read == DecodeMdIncrementalRefreshTradeSummary(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshTradeSummary(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Daily Statistics Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshDailyStatisticsGroup ==
    << [ value |-> [ mdEntryPxOptionalEx        |-> Placed(1, 8),
                     mdEntrySizeShortOptional   |-> Placed(9, 4),
                     securityId                 |-> Placed(13, 4),
                     rptSeq                     |-> Placed(17, 4),
                     tradingReferenceDate       |-> Placed(21, 2),
                     settlPriceType             |-> Placed(23, 1),
                     mdUpdateAction             |-> Placed(24, 1),
                     mdEntryTypeDailyStatistics |-> Placed(25, 1),
                     padding7                   |-> Placed(26, 7) ],
         sent  |-> Placed(1, 32) ] >>

(* Incremental Refresh Daily Statistics Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshDailyStatisticsGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshDailyStatisticsGroup :
        LET laid == LaidIncrementalRefreshDailyStatisticsGroup[at]
            read == DecodeIncrementalRefreshDailyStatisticsGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshDailyStatisticsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Daily Statistics Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshDailyStatisticsGroups ==
    << [ value |-> [ blockLength                            |-> Placed(1, 2),
                     incrementalRefreshDailyStatisticsGroup |-> <<LaidIncrementalRefreshDailyStatisticsGroup[1].value, LaidIncrementalRefreshDailyStatisticsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshDailyStatisticsGroup[1].sent \o LaidIncrementalRefreshDailyStatisticsGroup[1].sent ] >>

(* Incremental Refresh Daily Statistics Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshDailyStatisticsGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshDailyStatisticsGroups :
        LET laid == LaidIncrementalRefreshDailyStatisticsGroups[at]
            read == DecodeIncrementalRefreshDailyStatisticsGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshDailyStatisticsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Daily Statistics laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshDailyStatistics ==
    << [ value |-> [ transactTime                            |-> Placed(1, 8),
                     matchEventIndicator                     |-> Placed(9, 1),
                     padding2                                |-> Placed(10, 2),
                     incrementalRefreshDailyStatisticsGroups |-> LaidIncrementalRefreshDailyStatisticsGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshDailyStatisticsGroups[1].sent ] >>

(* Md Incremental Refresh Daily Statistics writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshDailyStatistics ==
    \A at \in DOMAIN LaidMdIncrementalRefreshDailyStatistics :
        LET laid == LaidMdIncrementalRefreshDailyStatistics[at]
            read == DecodeMdIncrementalRefreshDailyStatistics(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshDailyStatistics(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Limits Banding Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshLimitsBandingGroup ==
    << [ value |-> [ highLimitPrice    |-> Placed(1, 8),
                     lowLimitPrice     |-> Placed(9, 8),
                     maxPriceVariation |-> Placed(17, 8),
                     securityId        |-> Placed(25, 4),
                     rptSeq            |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Incremental Refresh Limits Banding Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshLimitsBandingGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshLimitsBandingGroup :
        LET laid == LaidIncrementalRefreshLimitsBandingGroup[at]
            read == DecodeIncrementalRefreshLimitsBandingGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshLimitsBandingGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Limits Banding Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshLimitsBandingGroups ==
    << [ value |-> [ blockLength                          |-> Placed(1, 2),
                     incrementalRefreshLimitsBandingGroup |-> <<LaidIncrementalRefreshLimitsBandingGroup[1].value, LaidIncrementalRefreshLimitsBandingGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshLimitsBandingGroup[1].sent \o LaidIncrementalRefreshLimitsBandingGroup[1].sent ] >>

(* Incremental Refresh Limits Banding Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshLimitsBandingGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshLimitsBandingGroups :
        LET laid == LaidIncrementalRefreshLimitsBandingGroups[at]
            read == DecodeIncrementalRefreshLimitsBandingGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshLimitsBandingGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Limits Banding laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshLimitsBanding ==
    << [ value |-> [ transactTime                          |-> Placed(1, 8),
                     matchEventIndicator                   |-> Placed(9, 1),
                     padding2                              |-> Placed(10, 2),
                     incrementalRefreshLimitsBandingGroups |-> LaidIncrementalRefreshLimitsBandingGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshLimitsBandingGroups[1].sent ] >>

(* Md Incremental Refresh Limits Banding writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshLimitsBanding ==
    \A at \in DOMAIN LaidMdIncrementalRefreshLimitsBanding :
        LET laid == LaidMdIncrementalRefreshLimitsBanding[at]
            read == DecodeMdIncrementalRefreshLimitsBanding(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshLimitsBanding(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Session Statistics Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshSessionStatisticsGroup ==
    << [ value |-> [ mdEntryPxEx              |-> Placed(1, 8),
                     securityId               |-> Placed(9, 4),
                     rptSeq                   |-> Placed(13, 4),
                     openCloseSettlFlag       |-> Placed(17, 1),
                     mdUpdateAction           |-> Placed(18, 1),
                     mdEntryTypeStatistics    |-> Placed(19, 1),
                     mdEntrySizeShortOptional |-> Placed(20, 4),
                     padding1                 |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

(* Incremental Refresh Session Statistics Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshSessionStatisticsGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshSessionStatisticsGroup :
        LET laid == LaidIncrementalRefreshSessionStatisticsGroup[at]
            read == DecodeIncrementalRefreshSessionStatisticsGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshSessionStatisticsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Session Statistics Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshSessionStatisticsGroups ==
    << [ value |-> [ blockLength                              |-> Placed(1, 2),
                     incrementalRefreshSessionStatisticsGroup |-> <<LaidIncrementalRefreshSessionStatisticsGroup[1].value, LaidIncrementalRefreshSessionStatisticsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshSessionStatisticsGroup[1].sent \o LaidIncrementalRefreshSessionStatisticsGroup[1].sent ] >>

(* Incremental Refresh Session Statistics Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshSessionStatisticsGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshSessionStatisticsGroups :
        LET laid == LaidIncrementalRefreshSessionStatisticsGroups[at]
            read == DecodeIncrementalRefreshSessionStatisticsGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshSessionStatisticsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Session Statistics laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshSessionStatistics ==
    << [ value |-> [ transactTime                              |-> Placed(1, 8),
                     matchEventIndicator                       |-> Placed(9, 1),
                     padding2                                  |-> Placed(10, 2),
                     incrementalRefreshSessionStatisticsGroups |-> LaidIncrementalRefreshSessionStatisticsGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshSessionStatisticsGroups[1].sent ] >>

(* Md Incremental Refresh Session Statistics writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshSessionStatistics ==
    \A at \in DOMAIN LaidMdIncrementalRefreshSessionStatistics :
        LET laid == LaidMdIncrementalRefreshSessionStatistics[at]
            read == DecodeMdIncrementalRefreshSessionStatistics(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshSessionStatistics(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshGroup ==
    << [ value |-> [ mdEntryPxOptionalEx      |-> Placed(1, 8),
                     mdEntrySizeShortOptional |-> Placed(9, 4),
                     numberOfOrdersOptional   |-> Placed(13, 4),
                     mdPriceLevelOptional     |-> Placed(17, 1),
                     tradingReferenceDate     |-> Placed(18, 2),
                     openCloseSettlFlag       |-> Placed(20, 1),
                     settlPriceType           |-> Placed(21, 1),
                     mdEntryType              |-> Placed(22, 1) ],
         sent  |-> Placed(1, 22) ] >>

(* Snapshot Full Refresh Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshGroup ==
    \A at \in DOMAIN LaidSnapshotFullRefreshGroup :
        LET laid == LaidSnapshotFullRefreshGroup[at]
            read == DecodeSnapshotFullRefreshGroup(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshGroups ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     snapshotFullRefreshGroup |-> <<LaidSnapshotFullRefreshGroup[1].value, LaidSnapshotFullRefreshGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSnapshotFullRefreshGroup[1].sent \o LaidSnapshotFullRefreshGroup[1].sent ] >>

(* Snapshot Full Refresh Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshGroups ==
    \A at \in DOMAIN LaidSnapshotFullRefreshGroups :
        LET laid == LaidSnapshotFullRefreshGroups[at]
            read == DecodeSnapshotFullRefreshGroups(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefresh ==
    << [ value |-> [ lastMsgSeqNumProcessed    |-> Placed(1, 4),
                     totNumReports             |-> Placed(5, 4),
                     securityId                |-> Placed(9, 4),
                     rptSeq                    |-> Placed(13, 4),
                     transactTime              |-> Placed(17, 8),
                     lastUpdateTime            |-> Placed(25, 8),
                     tradeDate                 |-> Placed(33, 2),
                     mdSecurityTradingStatus   |-> Placed(35, 1),
                     highLimitPrice            |-> Placed(36, 8),
                     lowLimitPrice             |-> Placed(44, 8),
                     maxPriceVariation         |-> Placed(52, 8),
                     snapshotFullRefreshGroups |-> LaidSnapshotFullRefreshGroups[1].value ],
         sent  |-> Placed(1, 59) \o LaidSnapshotFullRefreshGroups[1].sent ] >>

(* Snapshot Full Refresh writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefresh ==
    \A at \in DOMAIN LaidSnapshotFullRefresh :
        LET laid == LaidSnapshotFullRefresh[at]
            read == DecodeSnapshotFullRefresh(laid.sent)
        IN  /\ EncodeSnapshotFullRefresh(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Order Book Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshOrderBookGroup ==
    << [ value |-> [ orderId                 |-> Placed(1, 8),
                     mdOrderPriorityOptional |-> Placed(9, 8),
                     mdEntryPxEx             |-> Placed(17, 8),
                     mdDisplayQty            |-> Placed(25, 4),
                     mdEntryTypeBook         |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

(* Snapshot Full Refresh Order Book Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshOrderBookGroup ==
    \A at \in DOMAIN LaidSnapshotFullRefreshOrderBookGroup :
        LET laid == LaidSnapshotFullRefreshOrderBookGroup[at]
            read == DecodeSnapshotFullRefreshOrderBookGroup(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshOrderBookGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Order Book Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshOrderBookGroups ==
    << [ value |-> [ blockLength                       |-> Placed(1, 2),
                     snapshotFullRefreshOrderBookGroup |-> <<LaidSnapshotFullRefreshOrderBookGroup[1].value, LaidSnapshotFullRefreshOrderBookGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSnapshotFullRefreshOrderBookGroup[1].sent \o LaidSnapshotFullRefreshOrderBookGroup[1].sent ] >>

(* Snapshot Full Refresh Order Book Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshOrderBookGroups ==
    \A at \in DOMAIN LaidSnapshotFullRefreshOrderBookGroups :
        LET laid == LaidSnapshotFullRefreshOrderBookGroups[at]
            read == DecodeSnapshotFullRefreshOrderBookGroups(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshOrderBookGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Order Book laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshOrderBook ==
    << [ value |-> [ lastMsgSeqNumProcessed             |-> Placed(1, 4),
                     totNumReports                      |-> Placed(5, 4),
                     securityId                         |-> Placed(9, 4),
                     noChunks                           |-> Placed(13, 4),
                     currentChunk                       |-> Placed(17, 4),
                     transactTime                       |-> Placed(21, 8),
                     snapshotFullRefreshOrderBookGroups |-> LaidSnapshotFullRefreshOrderBookGroups[1].value ],
         sent  |-> Placed(1, 28) \o LaidSnapshotFullRefreshOrderBookGroups[1].sent ] >>

(* Snapshot Full Refresh Order Book writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshOrderBook ==
    \A at \in DOMAIN LaidSnapshotFullRefreshOrderBook :
        LET laid == LaidSnapshotFullRefreshOrderBook[at]
            read == DecodeSnapshotFullRefreshOrderBook(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshOrderBook(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear ==
    \A at \in DOMAIN LaidMaturityMonthYear :
        LET laid == LaidMaturityMonthYear[at]
            read == DecodeMaturityMonthYear(laid.sent)
        IN  /\ EncodeMaturityMonthYear(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup ==
    << [ value |-> [ eventType |-> Placed(1, 1),
                     eventTime |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup ==
    \A at \in DOMAIN LaidEventsGroup :
        LET laid == LaidEventsGroup[at]
            read == DecodeEventsGroup(laid.sent)
        IN  /\ EncodeEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup[1].value, LaidEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup[1].sent \o LaidEventsGroup[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups ==
    \A at \in DOMAIN LaidEventsGroups :
        LET laid == LaidEventsGroups[at]
            read == DecodeEventsGroups(laid.sent)
        IN  /\ EncodeEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroup ==
    << [ value |-> [ mdFeedType  |-> Placed(1, 3),
                     marketDepth |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroup ==
    \A at \in DOMAIN LaidFeedTypesGroup :
        LET laid == LaidFeedTypesGroup[at]
            read == DecodeFeedTypesGroup(laid.sent)
        IN  /\ EncodeFeedTypesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroups ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     feedTypesGroup |-> <<LaidFeedTypesGroup[1].value, LaidFeedTypesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFeedTypesGroup[1].sent \o LaidFeedTypesGroup[1].sent ] >>

(* Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroups ==
    \A at \in DOMAIN LaidFeedTypesGroups :
        LET laid == LaidFeedTypesGroups[at]
            read == DecodeFeedTypesGroups(laid.sent)
        IN  /\ EncodeFeedTypesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroup ==
    << [ value |-> [ instAttribValue |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Inst Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroup ==
    \A at \in DOMAIN LaidInstAttribGroup :
        LET laid == LaidInstAttribGroup[at]
            read == DecodeInstAttribGroup(laid.sent)
        IN  /\ EncodeInstAttribGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroups ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     instAttribGroup |-> <<LaidInstAttribGroup[1].value, LaidInstAttribGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidInstAttribGroup[1].sent \o LaidInstAttribGroup[1].sent ] >>

(* Inst Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroups ==
    \A at \in DOMAIN LaidInstAttribGroups :
        LET laid == LaidInstAttribGroups[at]
            read == DecodeInstAttribGroups(laid.sent)
        IN  /\ EncodeInstAttribGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroup ==
    << [ value |-> [ lotType    |-> Placed(1, 1),
                     minLotSize |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Lot Type Rules Group writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroup ==
    \A at \in DOMAIN LaidLotTypeRulesGroup :
        LET laid == LaidLotTypeRulesGroup[at]
            read == DecodeLotTypeRulesGroup(laid.sent)
        IN  /\ EncodeLotTypeRulesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     lotTypeRulesGroup |-> <<LaidLotTypeRulesGroup[1].value, LaidLotTypeRulesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLotTypeRulesGroup[1].sent \o LaidLotTypeRulesGroup[1].sent ] >>

(* Lot Type Rules Groups writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroups ==
    \A at \in DOMAIN LaidLotTypeRulesGroups :
        LET laid == LaidLotTypeRulesGroups[at]
            read == DecodeLotTypeRulesGroups(laid.sent)
        IN  /\ EncodeLotTypeRulesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Future laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionFuture ==
    << [ value |-> [ matchEventIndicator     |-> Placed(1, 1),
                     totNumReportsOptional   |-> Placed(2, 4),
                     securityUpdateAction    |-> Placed(6, 1),
                     lastUpdateTime          |-> Placed(7, 8),
                     mdSecurityTradingStatus |-> Placed(15, 1),
                     applId                  |-> Placed(16, 2),
                     marketSegmentId         |-> Placed(18, 1),
                     underlyingProduct       |-> Placed(19, 1),
                     securityExchange        |-> Placed(20, 4),
                     securityGroup           |-> Placed(24, 6),
                     asset                   |-> Placed(30, 6),
                     symbol                  |-> Placed(36, 20),
                     securityId              |-> Placed(56, 4),
                     securityType            |-> Placed(60, 6),
                     cfiCode                 |-> Placed(66, 6),
                     maturityMonthYear       |-> LaidMaturityMonthYear[1].value,
                     currency                |-> Placed(77, 3),
                     settlCurrency           |-> Placed(80, 3),
                     matchAlgorithm          |-> Placed(83, 1),
                     minTradeVol             |-> Placed(84, 4),
                     maxTradeVol             |-> Placed(88, 4),
                     minPriceIncrementEx     |-> Placed(92, 8),
                     displayFactor           |-> Placed(100, 8),
                     mainFraction            |-> Placed(108, 1),
                     subFraction             |-> Placed(109, 1),
                     priceDisplayFormat      |-> Placed(110, 1),
                     unitOfMeasure           |-> Placed(111, 30),
                     unitOfMeasureQty        |-> Placed(141, 8),
                     tradingReferencePrice   |-> Placed(149, 8),
                     settlPriceType          |-> Placed(157, 1),
                     openInterestQty         |-> Placed(158, 4),
                     clearedVolume           |-> Placed(162, 4),
                     highLimitPrice          |-> Placed(166, 8),
                     lowLimitPrice           |-> Placed(174, 8),
                     maxPriceVariation       |-> Placed(182, 8),
                     decayQuantity           |-> Placed(190, 4),
                     decayStartDate          |-> Placed(194, 2),
                     originalContractSize    |-> Placed(196, 4),
                     contractMultiplier      |-> Placed(200, 4),
                     contractMultiplierUnit  |-> Placed(204, 1),
                     flowScheduleType        |-> Placed(205, 1),
                     minPriceIncrementAmount |-> Placed(206, 8),
                     userDefinedInstrument   |-> Placed(214, 1),
                     tradingReferenceDate    |-> Placed(215, 2),
                     instrumentGuid          |-> Placed(217, 8),
                     eventsGroups            |-> LaidEventsGroups[1].value,
                     feedTypesGroups         |-> LaidFeedTypesGroups[1].value,
                     instAttribGroups        |-> LaidInstAttribGroups[1].value,
                     lotTypeRulesGroups      |-> LaidLotTypeRulesGroups[1].value ],
         sent  |-> Placed(1, 71) \o LaidMaturityMonthYear[1].sent \o Placed(77, 148) \o LaidEventsGroups[1].sent \o LaidFeedTypesGroups[1].sent \o LaidInstAttribGroups[1].sent \o LaidLotTypeRulesGroups[1].sent ] >>

(* Md Instrument Definition Future writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionFuture ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionFuture :
        LET laid == LaidMdInstrumentDefinitionFuture[at]
            read == DecodeMdInstrumentDefinitionFuture(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionFuture(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear2 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear2 ==
    \A at \in DOMAIN LaidMaturityMonthYear2 :
        LET laid == LaidMaturityMonthYear2[at]
            read == DecodeMaturityMonthYear2(laid.sent)
        IN  /\ EncodeMaturityMonthYear2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup2 ==
    << [ value |-> [ eventType |-> Placed(1, 1),
                     eventTime |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup2 ==
    \A at \in DOMAIN LaidEventsGroup2 :
        LET laid == LaidEventsGroup2[at]
            read == DecodeEventsGroup2(laid.sent)
        IN  /\ EncodeEventsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups2 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup2[1].value, LaidEventsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup2[1].sent \o LaidEventsGroup2[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups2 ==
    \A at \in DOMAIN LaidEventsGroups2 :
        LET laid == LaidEventsGroups2[at]
            read == DecodeEventsGroups2(laid.sent)
        IN  /\ EncodeEventsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroup2 ==
    << [ value |-> [ mdFeedType  |-> Placed(1, 3),
                     marketDepth |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroup2 ==
    \A at \in DOMAIN LaidFeedTypesGroup2 :
        LET laid == LaidFeedTypesGroup2[at]
            read == DecodeFeedTypesGroup2(laid.sent)
        IN  /\ EncodeFeedTypesGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroups2 ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     feedTypesGroup |-> <<LaidFeedTypesGroup2[1].value, LaidFeedTypesGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFeedTypesGroup2[1].sent \o LaidFeedTypesGroup2[1].sent ] >>

(* Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroups2 ==
    \A at \in DOMAIN LaidFeedTypesGroups2 :
        LET laid == LaidFeedTypesGroups2[at]
            read == DecodeFeedTypesGroups2(laid.sent)
        IN  /\ EncodeFeedTypesGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroup2 ==
    << [ value |-> [ instAttribValue |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Inst Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroup2 ==
    \A at \in DOMAIN LaidInstAttribGroup2 :
        LET laid == LaidInstAttribGroup2[at]
            read == DecodeInstAttribGroup2(laid.sent)
        IN  /\ EncodeInstAttribGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroups2 ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     instAttribGroup |-> <<LaidInstAttribGroup2[1].value, LaidInstAttribGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidInstAttribGroup2[1].sent \o LaidInstAttribGroup2[1].sent ] >>

(* Inst Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroups2 ==
    \A at \in DOMAIN LaidInstAttribGroups2 :
        LET laid == LaidInstAttribGroups2[at]
            read == DecodeInstAttribGroups2(laid.sent)
        IN  /\ EncodeInstAttribGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroup2 ==
    << [ value |-> [ lotType    |-> Placed(1, 1),
                     minLotSize |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Lot Type Rules Group writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroup2 ==
    \A at \in DOMAIN LaidLotTypeRulesGroup2 :
        LET laid == LaidLotTypeRulesGroup2[at]
            read == DecodeLotTypeRulesGroup2(laid.sent)
        IN  /\ EncodeLotTypeRulesGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroups2 ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     lotTypeRulesGroup |-> <<LaidLotTypeRulesGroup2[1].value, LaidLotTypeRulesGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLotTypeRulesGroup2[1].sent \o LaidLotTypeRulesGroup2[1].sent ] >>

(* Lot Type Rules Groups writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroups2 ==
    \A at \in DOMAIN LaidLotTypeRulesGroups2 :
        LET laid == LaidLotTypeRulesGroups2[at]
            read == DecodeLotTypeRulesGroups2(laid.sent)
        IN  /\ EncodeLotTypeRulesGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionUnderlyingsGroup ==
    << [ value |-> [ underlyingSecurityId |-> Placed(1, 4),
                     underlyingSymbol     |-> Placed(5, 20) ],
         sent  |-> Placed(1, 24) ] >>

(* Option Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutOptionUnderlyingsGroup ==
    \A at \in DOMAIN LaidOptionUnderlyingsGroup :
        LET laid == LaidOptionUnderlyingsGroup[at]
            read == DecodeOptionUnderlyingsGroup(laid.sent)
        IN  /\ EncodeOptionUnderlyingsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionUnderlyingsGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     optionUnderlyingsGroup |-> <<LaidOptionUnderlyingsGroup[1].value, LaidOptionUnderlyingsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOptionUnderlyingsGroup[1].sent \o LaidOptionUnderlyingsGroup[1].sent ] >>

(* Option Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutOptionUnderlyingsGroups ==
    \A at \in DOMAIN LaidOptionUnderlyingsGroups :
        LET laid == LaidOptionUnderlyingsGroups[at]
            read == DecodeOptionUnderlyingsGroups(laid.sent)
        IN  /\ EncodeOptionUnderlyingsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Related Instruments Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionRelatedInstrumentsGroup ==
    << [ value |-> [ relatedSecurityId |-> Placed(1, 4),
                     relatedSymbol     |-> Placed(5, 20) ],
         sent  |-> Placed(1, 24) ] >>

(* Option Related Instruments Group writes every byte where the model places it, and reads it from there *)
LayoutOptionRelatedInstrumentsGroup ==
    \A at \in DOMAIN LaidOptionRelatedInstrumentsGroup :
        LET laid == LaidOptionRelatedInstrumentsGroup[at]
            read == DecodeOptionRelatedInstrumentsGroup(laid.sent)
        IN  /\ EncodeOptionRelatedInstrumentsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Related Instruments Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionRelatedInstrumentsGroups ==
    << [ value |-> [ blockLength                   |-> Placed(1, 2),
                     optionRelatedInstrumentsGroup |-> <<LaidOptionRelatedInstrumentsGroup[1].value, LaidOptionRelatedInstrumentsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOptionRelatedInstrumentsGroup[1].sent \o LaidOptionRelatedInstrumentsGroup[1].sent ] >>

(* Option Related Instruments Groups writes every byte where the model places it, and reads it from there *)
LayoutOptionRelatedInstrumentsGroups ==
    \A at \in DOMAIN LaidOptionRelatedInstrumentsGroups :
        LET laid == LaidOptionRelatedInstrumentsGroups[at]
            read == DecodeOptionRelatedInstrumentsGroups(laid.sent)
        IN  /\ EncodeOptionRelatedInstrumentsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Option laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionOption ==
    << [ value |-> [ matchEventIndicator            |-> Placed(1, 1),
                     totNumReportsOptional          |-> Placed(2, 4),
                     securityUpdateAction           |-> Placed(6, 1),
                     lastUpdateTime                 |-> Placed(7, 8),
                     mdSecurityTradingStatus        |-> Placed(15, 1),
                     applId                         |-> Placed(16, 2),
                     marketSegmentId                |-> Placed(18, 1),
                     underlyingProduct              |-> Placed(19, 1),
                     securityExchange               |-> Placed(20, 4),
                     securityGroup                  |-> Placed(24, 6),
                     asset                          |-> Placed(30, 6),
                     symbol                         |-> Placed(36, 20),
                     securityId                     |-> Placed(56, 4),
                     securityType                   |-> Placed(60, 6),
                     cfiCode                        |-> Placed(66, 6),
                     putOrCall                      |-> Placed(72, 1),
                     maturityMonthYear              |-> LaidMaturityMonthYear2[1].value,
                     currency                       |-> Placed(78, 3),
                     strikePrice                    |-> Placed(81, 8),
                     strikeCurrency                 |-> Placed(89, 3),
                     settlCurrency                  |-> Placed(92, 3),
                     minCabPrice                    |-> Placed(95, 8),
                     matchAlgorithm                 |-> Placed(103, 1),
                     minTradeVol                    |-> Placed(104, 4),
                     maxTradeVol                    |-> Placed(108, 4),
                     minPriceIncrementOptionalEx    |-> Placed(112, 8),
                     minPriceIncrementAmount        |-> Placed(120, 8),
                     displayFactor                  |-> Placed(128, 8),
                     tickRule                       |-> Placed(136, 1),
                     mainFraction                   |-> Placed(137, 1),
                     subFraction                    |-> Placed(138, 1),
                     priceDisplayFormat             |-> Placed(139, 1),
                     unitOfMeasure                  |-> Placed(140, 30),
                     unitOfMeasureQty               |-> Placed(170, 8),
                     tradingReferencePrice          |-> Placed(178, 8),
                     settlPriceType                 |-> Placed(186, 1),
                     clearedVolume                  |-> Placed(187, 4),
                     openInterestQty                |-> Placed(191, 4),
                     lowLimitPrice                  |-> Placed(195, 8),
                     highLimitPrice                 |-> Placed(203, 8),
                     userDefinedInstrument          |-> Placed(211, 1),
                     tradingReferenceDate           |-> Placed(212, 2),
                     instrumentGuid                 |-> Placed(214, 8),
                     eventsGroups                   |-> LaidEventsGroups2[1].value,
                     feedTypesGroups                |-> LaidFeedTypesGroups2[1].value,
                     instAttribGroups               |-> LaidInstAttribGroups2[1].value,
                     lotTypeRulesGroups             |-> LaidLotTypeRulesGroups2[1].value,
                     optionUnderlyingsGroups        |-> LaidOptionUnderlyingsGroups[1].value,
                     optionRelatedInstrumentsGroups |-> LaidOptionRelatedInstrumentsGroups[1].value ],
         sent  |-> Placed(1, 72) \o LaidMaturityMonthYear2[1].sent \o Placed(78, 144) \o LaidEventsGroups2[1].sent \o LaidFeedTypesGroups2[1].sent \o LaidInstAttribGroups2[1].sent \o LaidLotTypeRulesGroups2[1].sent \o LaidOptionUnderlyingsGroups[1].sent \o LaidOptionRelatedInstrumentsGroups[1].sent ] >>

(* Md Instrument Definition Option writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionOption ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionOption :
        LET laid == LaidMdInstrumentDefinitionOption[at]
            read == DecodeMdInstrumentDefinitionOption(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionOption(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear3 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear3 ==
    \A at \in DOMAIN LaidMaturityMonthYear3 :
        LET laid == LaidMaturityMonthYear3[at]
            read == DecodeMaturityMonthYear3(laid.sent)
        IN  /\ EncodeMaturityMonthYear3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup3 ==
    << [ value |-> [ eventType |-> Placed(1, 1),
                     eventTime |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup3 ==
    \A at \in DOMAIN LaidEventsGroup3 :
        LET laid == LaidEventsGroup3[at]
            read == DecodeEventsGroup3(laid.sent)
        IN  /\ EncodeEventsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups3 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup3[1].value, LaidEventsGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup3[1].sent \o LaidEventsGroup3[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups3 ==
    \A at \in DOMAIN LaidEventsGroups3 :
        LET laid == LaidEventsGroups3[at]
            read == DecodeEventsGroups3(laid.sent)
        IN  /\ EncodeEventsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroup3 ==
    << [ value |-> [ mdFeedType  |-> Placed(1, 3),
                     marketDepth |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroup3 ==
    \A at \in DOMAIN LaidFeedTypesGroup3 :
        LET laid == LaidFeedTypesGroup3[at]
            read == DecodeFeedTypesGroup3(laid.sent)
        IN  /\ EncodeFeedTypesGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroups3 ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     feedTypesGroup |-> <<LaidFeedTypesGroup3[1].value, LaidFeedTypesGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFeedTypesGroup3[1].sent \o LaidFeedTypesGroup3[1].sent ] >>

(* Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroups3 ==
    \A at \in DOMAIN LaidFeedTypesGroups3 :
        LET laid == LaidFeedTypesGroups3[at]
            read == DecodeFeedTypesGroups3(laid.sent)
        IN  /\ EncodeFeedTypesGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroup3 ==
    << [ value |-> [ instAttribValue |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Inst Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroup3 ==
    \A at \in DOMAIN LaidInstAttribGroup3 :
        LET laid == LaidInstAttribGroup3[at]
            read == DecodeInstAttribGroup3(laid.sent)
        IN  /\ EncodeInstAttribGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroups3 ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     instAttribGroup |-> <<LaidInstAttribGroup3[1].value, LaidInstAttribGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidInstAttribGroup3[1].sent \o LaidInstAttribGroup3[1].sent ] >>

(* Inst Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroups3 ==
    \A at \in DOMAIN LaidInstAttribGroups3 :
        LET laid == LaidInstAttribGroups3[at]
            read == DecodeInstAttribGroups3(laid.sent)
        IN  /\ EncodeInstAttribGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroup3 ==
    << [ value |-> [ lotType    |-> Placed(1, 1),
                     minLotSize |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Lot Type Rules Group writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroup3 ==
    \A at \in DOMAIN LaidLotTypeRulesGroup3 :
        LET laid == LaidLotTypeRulesGroup3[at]
            read == DecodeLotTypeRulesGroup3(laid.sent)
        IN  /\ EncodeLotTypeRulesGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroups3 ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     lotTypeRulesGroup |-> <<LaidLotTypeRulesGroup3[1].value, LaidLotTypeRulesGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLotTypeRulesGroup3[1].sent \o LaidLotTypeRulesGroup3[1].sent ] >>

(* Lot Type Rules Groups writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroups3 ==
    \A at \in DOMAIN LaidLotTypeRulesGroups3 :
        LET laid == LaidLotTypeRulesGroups3[at]
            read == DecodeLotTypeRulesGroups3(laid.sent)
        IN  /\ EncodeLotTypeRulesGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup ==
    << [ value |-> [ legSecurityId  |-> Placed(1, 4),
                     legSide        |-> Placed(5, 1),
                     legRatioQty    |-> Placed(6, 1),
                     legPrice       |-> Placed(7, 8),
                     legOptionDelta |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup ==
    \A at \in DOMAIN LaidLegsGroup :
        LET laid == LaidLegsGroup[at]
            read == DecodeLegsGroup(laid.sent)
        IN  /\ EncodeLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup[1].value, LaidLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLegsGroup[1].sent \o LaidLegsGroup[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups ==
    \A at \in DOMAIN LaidLegsGroups :
        LET laid == LaidLegsGroups[at]
            read == DecodeLegsGroups(laid.sent)
        IN  /\ EncodeLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Spread laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionSpread ==
    << [ value |-> [ matchEventIndicator         |-> Placed(1, 1),
                     totNumReportsOptional       |-> Placed(2, 4),
                     securityUpdateAction        |-> Placed(6, 1),
                     lastUpdateTime              |-> Placed(7, 8),
                     mdSecurityTradingStatus     |-> Placed(15, 1),
                     applId                      |-> Placed(16, 2),
                     marketSegmentId             |-> Placed(18, 1),
                     underlyingProductOptional   |-> Placed(19, 1),
                     securityExchange            |-> Placed(20, 4),
                     securityGroup               |-> Placed(24, 6),
                     asset                       |-> Placed(30, 6),
                     symbol                      |-> Placed(36, 20),
                     securityId                  |-> Placed(56, 4),
                     securityType                |-> Placed(60, 6),
                     cfiCode                     |-> Placed(66, 6),
                     maturityMonthYear           |-> LaidMaturityMonthYear3[1].value,
                     currency                    |-> Placed(77, 3),
                     securitySubType             |-> Placed(80, 5),
                     userDefinedInstrument       |-> Placed(85, 1),
                     matchAlgorithm              |-> Placed(86, 1),
                     minTradeVol                 |-> Placed(87, 4),
                     maxTradeVol                 |-> Placed(91, 4),
                     minPriceIncrementOptionalEx |-> Placed(95, 8),
                     displayFactor               |-> Placed(103, 8),
                     priceDisplayFormat          |-> Placed(111, 1),
                     priceRatio                  |-> Placed(112, 8),
                     tickRule                    |-> Placed(120, 1),
                     unitOfMeasure               |-> Placed(121, 30),
                     tradingReferencePrice       |-> Placed(151, 8),
                     settlPriceType              |-> Placed(159, 1),
                     openInterestQty             |-> Placed(160, 4),
                     clearedVolume               |-> Placed(164, 4),
                     highLimitPrice              |-> Placed(168, 8),
                     lowLimitPrice               |-> Placed(176, 8),
                     maxPriceVariation           |-> Placed(184, 8),
                     mainFraction                |-> Placed(192, 1),
                     subFraction                 |-> Placed(193, 1),
                     tradingReferenceDate        |-> Placed(194, 2),
                     priceQuoteMethod            |-> Placed(196, 5),
                     riskSet                     |-> Placed(201, 6),
                     marketSet                   |-> Placed(207, 6),
                     instrumentGuid              |-> Placed(213, 8),
                     financialInstrumentFullName |-> Placed(221, 35),
                     eventsGroups                |-> LaidEventsGroups3[1].value,
                     feedTypesGroups             |-> LaidFeedTypesGroups3[1].value,
                     instAttribGroups            |-> LaidInstAttribGroups3[1].value,
                     lotTypeRulesGroups          |-> LaidLotTypeRulesGroups3[1].value,
                     legsGroups                  |-> LaidLegsGroups[1].value ],
         sent  |-> Placed(1, 71) \o LaidMaturityMonthYear3[1].sent \o Placed(77, 179) \o LaidEventsGroups3[1].sent \o LaidFeedTypesGroups3[1].sent \o LaidInstAttribGroups3[1].sent \o LaidLotTypeRulesGroups3[1].sent \o LaidLegsGroups[1].sent ] >>

(* Md Instrument Definition Spread writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionSpread ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionSpread :
        LET laid == LaidMdInstrumentDefinitionSpread[at]
            read == DecodeMdInstrumentDefinitionSpread(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionSpread(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup4 ==
    << [ value |-> [ eventType |-> Placed(1, 1),
                     eventTime |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup4 ==
    \A at \in DOMAIN LaidEventsGroup4 :
        LET laid == LaidEventsGroup4[at]
            read == DecodeEventsGroup4(laid.sent)
        IN  /\ EncodeEventsGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups4 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup4[1].value, LaidEventsGroup4[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup4[1].sent \o LaidEventsGroup4[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups4 ==
    \A at \in DOMAIN LaidEventsGroups4 :
        LET laid == LaidEventsGroups4[at]
            read == DecodeEventsGroups4(laid.sent)
        IN  /\ EncodeEventsGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroup4 ==
    << [ value |-> [ mdFeedType  |-> Placed(1, 3),
                     marketDepth |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroup4 ==
    \A at \in DOMAIN LaidFeedTypesGroup4 :
        LET laid == LaidFeedTypesGroup4[at]
            read == DecodeFeedTypesGroup4(laid.sent)
        IN  /\ EncodeFeedTypesGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroups4 ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     feedTypesGroup |-> <<LaidFeedTypesGroup4[1].value, LaidFeedTypesGroup4[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFeedTypesGroup4[1].sent \o LaidFeedTypesGroup4[1].sent ] >>

(* Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroups4 ==
    \A at \in DOMAIN LaidFeedTypesGroups4 :
        LET laid == LaidFeedTypesGroups4[at]
            read == DecodeFeedTypesGroups4(laid.sent)
        IN  /\ EncodeFeedTypesGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroup4 ==
    << [ value |-> [ instAttribValue |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Inst Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroup4 ==
    \A at \in DOMAIN LaidInstAttribGroup4 :
        LET laid == LaidInstAttribGroup4[at]
            read == DecodeInstAttribGroup4(laid.sent)
        IN  /\ EncodeInstAttribGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroups4 ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     instAttribGroup |-> <<LaidInstAttribGroup4[1].value, LaidInstAttribGroup4[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidInstAttribGroup4[1].sent \o LaidInstAttribGroup4[1].sent ] >>

(* Inst Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroups4 ==
    \A at \in DOMAIN LaidInstAttribGroups4 :
        LET laid == LaidInstAttribGroups4[at]
            read == DecodeInstAttribGroups4(laid.sent)
        IN  /\ EncodeInstAttribGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroup4 ==
    << [ value |-> [ lotType    |-> Placed(1, 1),
                     minLotSize |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Lot Type Rules Group writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroup4 ==
    \A at \in DOMAIN LaidLotTypeRulesGroup4 :
        LET laid == LaidLotTypeRulesGroup4[at]
            read == DecodeLotTypeRulesGroup4(laid.sent)
        IN  /\ EncodeLotTypeRulesGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroups4 ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     lotTypeRulesGroup |-> <<LaidLotTypeRulesGroup4[1].value, LaidLotTypeRulesGroup4[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLotTypeRulesGroup4[1].sent \o LaidLotTypeRulesGroup4[1].sent ] >>

(* Lot Type Rules Groups writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroups4 ==
    \A at \in DOMAIN LaidLotTypeRulesGroups4 :
        LET laid == LaidLotTypeRulesGroups4[at]
            read == DecodeLotTypeRulesGroups4(laid.sent)
        IN  /\ EncodeLotTypeRulesGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Fixed Income laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionFixedIncome ==
    LET first ==
            [ matchEventIndicator         |-> Placed(1, 1),
              totNumReportsOptional       |-> Placed(2, 4),
              securityUpdateAction        |-> Placed(6, 1),
              lastUpdateTime              |-> Placed(7, 8),
              mdSecurityTradingStatus     |-> Placed(15, 1),
              applId                      |-> Placed(16, 2),
              marketSegmentId             |-> Placed(18, 1),
              underlyingProduct           |-> Placed(19, 1),
              securityExchange            |-> Placed(20, 4),
              securityGroup               |-> Placed(24, 6),
              asset                       |-> Placed(30, 6),
              symbol                      |-> Placed(36, 20),
              securityId                  |-> Placed(56, 4),
              securityType                |-> Placed(60, 6),
              cfiCode                     |-> Placed(66, 6),
              currency                    |-> Placed(72, 3),
              settlCurrency               |-> Placed(75, 3),
              matchAlgorithm              |-> Placed(78, 1),
              minTradeVol                 |-> Placed(79, 4),
              maxTradeVol                 |-> Placed(83, 4),
              minPriceIncrementOptionalEx |-> Placed(87, 8),
              displayFactor               |-> Placed(95, 8),
              mainFraction                |-> Placed(103, 1),
              subFraction                 |-> Placed(104, 1),
              priceDisplayFormat          |-> Placed(105, 1),
              unitOfMeasure               |-> Placed(106, 30),
              unitOfMeasureQty            |-> Placed(136, 8),
              tradingReferencePrice       |-> Placed(144, 8),
              tradingReferenceDate        |-> Placed(152, 2),
              highLimitPrice              |-> Placed(154, 8),
              lowLimitPrice               |-> Placed(162, 8),
              maxPriceVariation           |-> Placed(170, 8),
              minPriceIncrementAmount     |-> Placed(178, 8),
              issueDate                   |-> Placed(186, 2),
              datedDate                   |-> Placed(188, 2),
              maturityDate                |-> Placed(190, 2),
              couponRate                  |-> Placed(192, 8),
              parValue                    |-> Placed(200, 8),
              couponFrequencyUnit         |-> Placed(208, 3),
              couponFrequencyPeriod       |-> Placed(211, 2),
              couponDayCount              |-> Placed(213, 20),
              countryOfIssue              |-> Placed(233, 2),
              issuer                      |-> Placed(235, 25),
              financialInstrumentFullName |-> Placed(260, 35),
              securityAltId               |-> Placed(295, 12),
              securityAltIdSource         |-> Placed(307, 1),
              priceQuoteMethod            |-> Placed(308, 5),
              partyRoleClearingOrg        |-> Placed(313, 5),
              userDefinedInstrument       |-> Placed(318, 1),
              riskSet                     |-> Placed(319, 6),
              marketSet                   |-> Placed(325, 6),
              instrumentGuid              |-> Placed(331, 8),
              eventsGroups                |-> LaidEventsGroups4[1].value,
              feedTypesGroups             |-> LaidFeedTypesGroups4[1].value,
              instAttribGroups            |-> LaidInstAttribGroups4[1].value,
              lotTypeRulesGroups          |-> LaidLotTypeRulesGroups4[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 338) \o LaidEventsGroups4[1].sent \o LaidFeedTypesGroups4[1].sent \o LaidInstAttribGroups4[1].sent \o LaidLotTypeRulesGroups4[1].sent ],
       [ value |-> [first EXCEPT !.matchEventIndicator = Paged(1, 1), !.totNumReportsOptional = Paged(2, 4), !.securityUpdateAction = Paged(6, 1), !.lastUpdateTime = Paged(7, 8), !.mdSecurityTradingStatus = Paged(15, 1), !.applId = Paged(16, 2), !.marketSegmentId = Paged(18, 1), !.underlyingProduct = Paged(19, 1), !.securityExchange = Paged(20, 4), !.securityGroup = Paged(24, 6), !.asset = Paged(30, 6), !.symbol = Paged(36, 20), !.securityId = Paged(56, 4), !.securityType = Paged(60, 6), !.cfiCode = Paged(66, 6), !.currency = Paged(72, 3), !.settlCurrency = Paged(75, 3), !.matchAlgorithm = Paged(78, 1), !.minTradeVol = Paged(79, 4), !.maxTradeVol = Paged(83, 4), !.minPriceIncrementOptionalEx = Paged(87, 8), !.displayFactor = Paged(95, 8), !.mainFraction = Paged(103, 1), !.subFraction = Paged(104, 1), !.priceDisplayFormat = Paged(105, 1), !.unitOfMeasure = Paged(106, 30), !.unitOfMeasureQty = Paged(136, 8), !.tradingReferencePrice = Paged(144, 8), !.tradingReferenceDate = Paged(152, 2), !.highLimitPrice = Paged(154, 8), !.lowLimitPrice = Paged(162, 8), !.maxPriceVariation = Paged(170, 8), !.minPriceIncrementAmount = Paged(178, 8), !.issueDate = Paged(186, 2), !.datedDate = Paged(188, 2), !.maturityDate = Paged(190, 2), !.couponRate = Paged(192, 8), !.parValue = Paged(200, 8), !.couponFrequencyUnit = Paged(208, 3), !.couponFrequencyPeriod = Paged(211, 2), !.couponDayCount = Paged(213, 20), !.countryOfIssue = Paged(233, 2), !.issuer = Paged(235, 25), !.financialInstrumentFullName = Paged(260, 35), !.securityAltId = Paged(295, 12), !.securityAltIdSource = Paged(307, 1), !.priceQuoteMethod = Paged(308, 5), !.partyRoleClearingOrg = Paged(313, 5), !.userDefinedInstrument = Paged(318, 1), !.riskSet = Paged(319, 6), !.marketSet = Paged(325, 6), !.instrumentGuid = Paged(331, 8)],
         sent  |-> Paged(1, 338) \o LaidEventsGroups4[1].sent \o LaidFeedTypesGroups4[1].sent \o LaidInstAttribGroups4[1].sent \o LaidLotTypeRulesGroups4[1].sent ] >>

(* Md Instrument Definition Fixed Income writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionFixedIncome ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionFixedIncome :
        LET laid == LaidMdInstrumentDefinitionFixedIncome[at]
            read == DecodeMdInstrumentDefinitionFixedIncome(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionFixedIncome(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup5 ==
    << [ value |-> [ eventType |-> Placed(1, 1),
                     eventTime |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup5 ==
    \A at \in DOMAIN LaidEventsGroup5 :
        LET laid == LaidEventsGroup5[at]
            read == DecodeEventsGroup5(laid.sent)
        IN  /\ EncodeEventsGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups5 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup5[1].value, LaidEventsGroup5[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup5[1].sent \o LaidEventsGroup5[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups5 ==
    \A at \in DOMAIN LaidEventsGroups5 :
        LET laid == LaidEventsGroups5[at]
            read == DecodeEventsGroups5(laid.sent)
        IN  /\ EncodeEventsGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroup5 ==
    << [ value |-> [ mdFeedType  |-> Placed(1, 3),
                     marketDepth |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroup5 ==
    \A at \in DOMAIN LaidFeedTypesGroup5 :
        LET laid == LaidFeedTypesGroup5[at]
            read == DecodeFeedTypesGroup5(laid.sent)
        IN  /\ EncodeFeedTypesGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroups5 ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     feedTypesGroup |-> <<LaidFeedTypesGroup5[1].value, LaidFeedTypesGroup5[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFeedTypesGroup5[1].sent \o LaidFeedTypesGroup5[1].sent ] >>

(* Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroups5 ==
    \A at \in DOMAIN LaidFeedTypesGroups5 :
        LET laid == LaidFeedTypesGroups5[at]
            read == DecodeFeedTypesGroups5(laid.sent)
        IN  /\ EncodeFeedTypesGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroup5 ==
    << [ value |-> [ instAttribValue |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Inst Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroup5 ==
    \A at \in DOMAIN LaidInstAttribGroup5 :
        LET laid == LaidInstAttribGroup5[at]
            read == DecodeInstAttribGroup5(laid.sent)
        IN  /\ EncodeInstAttribGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroups5 ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     instAttribGroup |-> <<LaidInstAttribGroup5[1].value, LaidInstAttribGroup5[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidInstAttribGroup5[1].sent \o LaidInstAttribGroup5[1].sent ] >>

(* Inst Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroups5 ==
    \A at \in DOMAIN LaidInstAttribGroups5 :
        LET laid == LaidInstAttribGroups5[at]
            read == DecodeInstAttribGroups5(laid.sent)
        IN  /\ EncodeInstAttribGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroup5 ==
    << [ value |-> [ lotType    |-> Placed(1, 1),
                     minLotSize |-> Placed(2, 4) ],
         sent  |-> Placed(1, 5) ] >>

(* Lot Type Rules Group writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroup5 ==
    \A at \in DOMAIN LaidLotTypeRulesGroup5 :
        LET laid == LaidLotTypeRulesGroup5[at]
            read == DecodeLotTypeRulesGroup5(laid.sent)
        IN  /\ EncodeLotTypeRulesGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Type Rules Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLotTypeRulesGroups5 ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     lotTypeRulesGroup |-> <<LaidLotTypeRulesGroup5[1].value, LaidLotTypeRulesGroup5[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLotTypeRulesGroup5[1].sent \o LaidLotTypeRulesGroup5[1].sent ] >>

(* Lot Type Rules Groups writes every byte where the model places it, and reads it from there *)
LayoutLotTypeRulesGroups5 ==
    \A at \in DOMAIN LaidLotTypeRulesGroups5 :
        LET laid == LaidLotTypeRulesGroups5[at]
            read == DecodeLotTypeRulesGroups5(laid.sent)
        IN  /\ EncodeLotTypeRulesGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Repo Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRepoUnderlyingsGroup ==
    << [ value |-> [ underlyingSymbol                      |-> Placed(1, 20),
                     underlyingSecurityIdOptional          |-> Placed(21, 4),
                     underlyingSecurityAltId               |-> Placed(25, 12),
                     underlyingSecurityAltIdSource         |-> Placed(37, 1),
                     underlyingFinancialInstrumentFullName |-> Placed(38, 35),
                     underlyingSecurityType                |-> Placed(73, 6),
                     underlyingCountryOfIssue              |-> Placed(79, 2),
                     underlyingIssuer                      |-> Placed(81, 25),
                     underlyingMaxLifeTime                 |-> Placed(106, 1),
                     underlyingMinDaysToMaturity           |-> Placed(107, 2),
                     underlyingInstrumentGuidOptional      |-> Placed(109, 8),
                     underlyingMaturityDate                |-> Placed(117, 2) ],
         sent  |-> Placed(1, 118) ] >>

(* Repo Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutRepoUnderlyingsGroup ==
    \A at \in DOMAIN LaidRepoUnderlyingsGroup :
        LET laid == LaidRepoUnderlyingsGroup[at]
            read == DecodeRepoUnderlyingsGroup(laid.sent)
        IN  /\ EncodeRepoUnderlyingsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Repo Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRepoUnderlyingsGroups ==
    << [ value |-> [ blockLength          |-> Placed(1, 2),
                     repoUnderlyingsGroup |-> <<LaidRepoUnderlyingsGroup[1].value, LaidRepoUnderlyingsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRepoUnderlyingsGroup[1].sent \o LaidRepoUnderlyingsGroup[1].sent ] >>

(* Repo Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutRepoUnderlyingsGroups ==
    \A at \in DOMAIN LaidRepoUnderlyingsGroups :
        LET laid == LaidRepoUnderlyingsGroups[at]
            read == DecodeRepoUnderlyingsGroups(laid.sent)
        IN  /\ EncodeRepoUnderlyingsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Repo Related Instruments Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRepoRelatedInstrumentsGroup ==
    << [ value |-> [ relatedSecurityId     |-> Placed(1, 4),
                     relatedSymbol         |-> Placed(5, 20),
                     relatedInstrumentGuid |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Repo Related Instruments Group writes every byte where the model places it, and reads it from there *)
LayoutRepoRelatedInstrumentsGroup ==
    \A at \in DOMAIN LaidRepoRelatedInstrumentsGroup :
        LET laid == LaidRepoRelatedInstrumentsGroup[at]
            read == DecodeRepoRelatedInstrumentsGroup(laid.sent)
        IN  /\ EncodeRepoRelatedInstrumentsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Repo Related Instruments Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRepoRelatedInstrumentsGroups ==
    << [ value |-> [ blockLength                 |-> Placed(1, 2),
                     repoRelatedInstrumentsGroup |-> <<LaidRepoRelatedInstrumentsGroup[1].value, LaidRepoRelatedInstrumentsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRepoRelatedInstrumentsGroup[1].sent \o LaidRepoRelatedInstrumentsGroup[1].sent ] >>

(* Repo Related Instruments Groups writes every byte where the model places it, and reads it from there *)
LayoutRepoRelatedInstrumentsGroups ==
    \A at \in DOMAIN LaidRepoRelatedInstrumentsGroups :
        LET laid == LaidRepoRelatedInstrumentsGroups[at]
            read == DecodeRepoRelatedInstrumentsGroups(laid.sent)
        IN  /\ EncodeRepoRelatedInstrumentsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Dates Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenDatesGroup ==
    << [ value |-> [ brokenDateGuid       |-> Placed(1, 8),
                     brokenDateSecurityId |-> Placed(9, 4),
                     brokenDateStart      |-> Placed(13, 2),
                     brokenDateEnd        |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Broken Dates Group writes every byte where the model places it, and reads it from there *)
LayoutBrokenDatesGroup ==
    \A at \in DOMAIN LaidBrokenDatesGroup :
        LET laid == LaidBrokenDatesGroup[at]
            read == DecodeBrokenDatesGroup(laid.sent)
        IN  /\ EncodeBrokenDatesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Dates Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenDatesGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     brokenDatesGroup |-> <<LaidBrokenDatesGroup[1].value, LaidBrokenDatesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBrokenDatesGroup[1].sent \o LaidBrokenDatesGroup[1].sent ] >>

(* Broken Dates Groups writes every byte where the model places it, and reads it from there *)
LayoutBrokenDatesGroups ==
    \A at \in DOMAIN LaidBrokenDatesGroups :
        LET laid == LaidBrokenDatesGroups[at]
            read == DecodeBrokenDatesGroups(laid.sent)
        IN  /\ EncodeBrokenDatesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Repo laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionRepo ==
    LET first ==
            [ matchEventIndicator          |-> Placed(1, 1),
              totNumReportsOptional        |-> Placed(2, 4),
              securityUpdateAction         |-> Placed(6, 1),
              lastUpdateTime               |-> Placed(7, 8),
              mdSecurityTradingStatus      |-> Placed(15, 1),
              applId                       |-> Placed(16, 2),
              marketSegmentId              |-> Placed(18, 1),
              underlyingProduct            |-> Placed(19, 1),
              securityExchange             |-> Placed(20, 4),
              securityGroup                |-> Placed(24, 6),
              asset                        |-> Placed(30, 6),
              symbol                       |-> Placed(36, 20),
              securityId                   |-> Placed(56, 4),
              securityType                 |-> Placed(60, 6),
              cfiCode                      |-> Placed(66, 6),
              currency                     |-> Placed(72, 3),
              settlCurrency                |-> Placed(75, 3),
              matchAlgorithm               |-> Placed(78, 1),
              minTradeVol                  |-> Placed(79, 4),
              maxTradeVol                  |-> Placed(83, 4),
              minPriceIncrementEx          |-> Placed(87, 8),
              displayFactor                |-> Placed(95, 8),
              unitOfMeasure                |-> Placed(103, 30),
              unitOfMeasureQty             |-> Placed(133, 8),
              tradingReferencePrice        |-> Placed(141, 8),
              tradingReferenceDate         |-> Placed(149, 2),
              highLimitPrice               |-> Placed(151, 8),
              lowLimitPrice                |-> Placed(159, 8),
              maxPriceVariation            |-> Placed(167, 8),
              financialInstrumentFullName  |-> Placed(175, 35),
              partyRoleClearingOrg         |-> Placed(210, 5),
              startDate                    |-> Placed(215, 2),
              endDate                      |-> Placed(217, 2),
              terminationType              |-> Placed(219, 8),
              repoSubType                  |-> Placed(227, 1),
              moneyOrPar                   |-> Placed(228, 1),
              maxNoOfSubstitutions         |-> Placed(229, 1),
              priceQuoteMethod             |-> Placed(230, 5),
              userDefinedInstrument        |-> Placed(235, 1),
              riskSet                      |-> Placed(236, 6),
              marketSet                    |-> Placed(242, 6),
              instrumentGuid               |-> Placed(248, 8),
              termCode                     |-> Placed(256, 20),
              brokenDateTermType           |-> Placed(276, 1),
              eventsGroups                 |-> LaidEventsGroups5[1].value,
              feedTypesGroups              |-> LaidFeedTypesGroups5[1].value,
              instAttribGroups             |-> LaidInstAttribGroups5[1].value,
              lotTypeRulesGroups           |-> LaidLotTypeRulesGroups5[1].value,
              repoUnderlyingsGroups        |-> LaidRepoUnderlyingsGroups[1].value,
              repoRelatedInstrumentsGroups |-> LaidRepoRelatedInstrumentsGroups[1].value,
              brokenDatesGroups            |-> LaidBrokenDatesGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 276) \o LaidEventsGroups5[1].sent \o LaidFeedTypesGroups5[1].sent \o LaidInstAttribGroups5[1].sent \o LaidLotTypeRulesGroups5[1].sent \o LaidRepoUnderlyingsGroups[1].sent \o LaidRepoRelatedInstrumentsGroups[1].sent \o LaidBrokenDatesGroups[1].sent ],
       [ value |-> [first EXCEPT !.matchEventIndicator = Paged(1, 1), !.totNumReportsOptional = Paged(2, 4), !.securityUpdateAction = Paged(6, 1), !.lastUpdateTime = Paged(7, 8), !.mdSecurityTradingStatus = Paged(15, 1), !.applId = Paged(16, 2), !.marketSegmentId = Paged(18, 1), !.underlyingProduct = Paged(19, 1), !.securityExchange = Paged(20, 4), !.securityGroup = Paged(24, 6), !.asset = Paged(30, 6), !.symbol = Paged(36, 20), !.securityId = Paged(56, 4), !.securityType = Paged(60, 6), !.cfiCode = Paged(66, 6), !.currency = Paged(72, 3), !.settlCurrency = Paged(75, 3), !.matchAlgorithm = Paged(78, 1), !.minTradeVol = Paged(79, 4), !.maxTradeVol = Paged(83, 4), !.minPriceIncrementEx = Paged(87, 8), !.displayFactor = Paged(95, 8), !.unitOfMeasure = Paged(103, 30), !.unitOfMeasureQty = Paged(133, 8), !.tradingReferencePrice = Paged(141, 8), !.tradingReferenceDate = Paged(149, 2), !.highLimitPrice = Paged(151, 8), !.lowLimitPrice = Paged(159, 8), !.maxPriceVariation = Paged(167, 8), !.financialInstrumentFullName = Paged(175, 35), !.partyRoleClearingOrg = Paged(210, 5), !.startDate = Paged(215, 2), !.endDate = Paged(217, 2), !.terminationType = Paged(219, 8), !.repoSubType = Paged(227, 1), !.moneyOrPar = Paged(228, 1), !.maxNoOfSubstitutions = Paged(229, 1), !.priceQuoteMethod = Paged(230, 5), !.userDefinedInstrument = Paged(235, 1), !.riskSet = Paged(236, 6), !.marketSet = Paged(242, 6), !.instrumentGuid = Paged(248, 8), !.termCode = Paged(256, 20), !.brokenDateTermType = Paged(276, 1)],
         sent  |-> Paged(1, 276) \o LaidEventsGroups5[1].sent \o LaidFeedTypesGroups5[1].sent \o LaidInstAttribGroups5[1].sent \o LaidLotTypeRulesGroups5[1].sent \o LaidRepoUnderlyingsGroups[1].sent \o LaidRepoRelatedInstrumentsGroups[1].sent \o LaidBrokenDatesGroups[1].sent ] >>

(* Md Instrument Definition Repo writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionRepo ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionRepo :
        LET laid == LaidMdInstrumentDefinitionRepo[at]
            read == DecodeMdInstrumentDefinitionRepo(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionRepo(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Refresh Top Orders Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotRefreshTopOrdersGroup ==
    << [ value |-> [ orderId         |-> Placed(1, 8),
                     mdOrderPriority |-> Placed(9, 8),
                     mdEntryPxEx     |-> Placed(17, 8),
                     mdDisplayQty    |-> Placed(25, 4),
                     mdEntryTypeBook |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

(* Snapshot Refresh Top Orders Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotRefreshTopOrdersGroup ==
    \A at \in DOMAIN LaidSnapshotRefreshTopOrdersGroup :
        LET laid == LaidSnapshotRefreshTopOrdersGroup[at]
            read == DecodeSnapshotRefreshTopOrdersGroup(laid.sent)
        IN  /\ EncodeSnapshotRefreshTopOrdersGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Refresh Top Orders Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotRefreshTopOrdersGroups ==
    << [ value |-> [ blockLength                   |-> Placed(1, 2),
                     snapshotRefreshTopOrdersGroup |-> <<LaidSnapshotRefreshTopOrdersGroup[1].value, LaidSnapshotRefreshTopOrdersGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSnapshotRefreshTopOrdersGroup[1].sent \o LaidSnapshotRefreshTopOrdersGroup[1].sent ] >>

(* Snapshot Refresh Top Orders Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotRefreshTopOrdersGroups ==
    \A at \in DOMAIN LaidSnapshotRefreshTopOrdersGroups :
        LET laid == LaidSnapshotRefreshTopOrdersGroups[at]
            read == DecodeSnapshotRefreshTopOrdersGroups(laid.sent)
        IN  /\ EncodeSnapshotRefreshTopOrdersGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Refresh Top Orders laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotRefreshTopOrders ==
    << [ value |-> [ transactTime                   |-> Placed(1, 8),
                     matchEventIndicator            |-> Placed(9, 1),
                     securityId                     |-> Placed(10, 4),
                     snapshotRefreshTopOrdersGroups |-> LaidSnapshotRefreshTopOrdersGroups[1].value ],
         sent  |-> Placed(1, 13) \o LaidSnapshotRefreshTopOrdersGroups[1].sent ] >>

(* Snapshot Refresh Top Orders writes every byte where the model places it, and reads it from there *)
LayoutSnapshotRefreshTopOrders ==
    \A at \in DOMAIN LaidSnapshotRefreshTopOrders :
        LET laid == LaidSnapshotRefreshTopOrders[at]
            read == DecodeSnapshotRefreshTopOrders(laid.sent)
        IN  /\ EncodeSnapshotRefreshTopOrders(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Workup Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusWorkupGroup ==
    << [ value |-> [ orderId            |-> Placed(1, 8),
                     side               |-> Placed(9, 1),
                     aggressorIndicator |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Security Status Workup Group writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusWorkupGroup ==
    \A at \in DOMAIN LaidSecurityStatusWorkupGroup :
        LET laid == LaidSecurityStatusWorkupGroup[at]
            read == DecodeSecurityStatusWorkupGroup(laid.sent)
        IN  /\ EncodeSecurityStatusWorkupGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Workup Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusWorkupGroups ==
    << [ value |-> [ blockLength               |-> Placed(1, 2),
                     securityStatusWorkupGroup |-> <<LaidSecurityStatusWorkupGroup[1].value, LaidSecurityStatusWorkupGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSecurityStatusWorkupGroup[1].sent \o LaidSecurityStatusWorkupGroup[1].sent ] >>

(* Security Status Workup Groups writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusWorkupGroups ==
    \A at \in DOMAIN LaidSecurityStatusWorkupGroups :
        LET laid == LaidSecurityStatusWorkupGroups[at]
            read == DecodeSecurityStatusWorkupGroups(laid.sent)
        IN  /\ EncodeSecurityStatusWorkupGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Workup laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusWorkup ==
    << [ value |-> [ transactTime               |-> Placed(1, 8),
                     mdEntryPxOptionalEx        |-> Placed(9, 8),
                     securityId                 |-> Placed(17, 4),
                     matchEventIndicator        |-> Placed(21, 1),
                     tradeDate                  |-> Placed(22, 2),
                     tradeLinkId                |-> Placed(24, 4),
                     workupTradingStatus        |-> Placed(28, 1),
                     haltReason                 |-> Placed(29, 1),
                     securityTradingEvent       |-> Placed(30, 1),
                     securityStatusWorkupGroups |-> LaidSecurityStatusWorkupGroups[1].value ],
         sent  |-> Placed(1, 30) \o LaidSecurityStatusWorkupGroups[1].sent ] >>

(* Security Status Workup writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusWorkup ==
    \A at \in DOMAIN LaidSecurityStatusWorkup :
        LET laid == LaidSecurityStatusWorkup[at]
            read == DecodeSecurityStatusWorkup(laid.sent)
        IN  /\ EncodeSecurityStatusWorkup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Tcp Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshTcpGroup ==
    << [ value |-> [ mdEntryPxOptionalEx      |-> Placed(1, 8),
                     mdEntrySizeShortOptional |-> Placed(9, 4),
                     tradeableSize            |-> Placed(13, 4),
                     numberOfOrdersOptional   |-> Placed(17, 4),
                     mdPriceLevelOptional     |-> Placed(21, 1),
                     openCloseSettlFlag       |-> Placed(22, 1),
                     mdEntryType              |-> Placed(23, 1),
                     tradingReferenceDate     |-> Placed(24, 2),
                     settlPriceType           |-> Placed(26, 1) ],
         sent  |-> Placed(1, 26) ] >>

(* Snapshot Full Refresh Tcp Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshTcpGroup ==
    \A at \in DOMAIN LaidSnapshotFullRefreshTcpGroup :
        LET laid == LaidSnapshotFullRefreshTcpGroup[at]
            read == DecodeSnapshotFullRefreshTcpGroup(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshTcpGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Tcp Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshTcpGroups ==
    << [ value |-> [ blockLength                 |-> Placed(1, 2),
                     snapshotFullRefreshTcpGroup |-> <<LaidSnapshotFullRefreshTcpGroup[1].value, LaidSnapshotFullRefreshTcpGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSnapshotFullRefreshTcpGroup[1].sent \o LaidSnapshotFullRefreshTcpGroup[1].sent ] >>

(* Snapshot Full Refresh Tcp Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshTcpGroups ==
    \A at \in DOMAIN LaidSnapshotFullRefreshTcpGroups :
        LET laid == LaidSnapshotFullRefreshTcpGroups[at]
            read == DecodeSnapshotFullRefreshTcpGroups(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshTcpGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Tcp laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshTcp ==
    << [ value |-> [ transactTime                 |-> Placed(1, 8),
                     matchEventIndicator          |-> Placed(9, 1),
                     securityId                   |-> Placed(10, 4),
                     highLimitPrice               |-> Placed(14, 8),
                     lowLimitPrice                |-> Placed(22, 8),
                     maxPriceVariation            |-> Placed(30, 8),
                     snapshotFullRefreshTcpGroups |-> LaidSnapshotFullRefreshTcpGroups[1].value ],
         sent  |-> Placed(1, 37) \o LaidSnapshotFullRefreshTcpGroups[1].sent ] >>

(* Snapshot Full Refresh Tcp writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshTcp ==
    \A at \in DOMAIN LaidSnapshotFullRefreshTcp :
        LET laid == LaidSnapshotFullRefreshTcp[at]
            read == DecodeSnapshotFullRefreshTcp(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshTcp(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Collateral Market Value Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCollateralMarketValueGroup ==
    << [ value |-> [ underlyingSecurityAltId       |-> Placed(1, 12),
                     underlyingSecurityAltIdSource |-> Placed(13, 1),
                     collateralMarketPrice         |-> Placed(14, 8),
                     dirtyPrice                    |-> Placed(22, 8),
                     underlyingInstrumentGuid      |-> Placed(30, 8),
                     mdStreamId                    |-> Placed(38, 1),
                     padding2                      |-> Placed(39, 2) ],
         sent  |-> Placed(1, 40) ] >>

(* Collateral Market Value Group writes every byte where the model places it, and reads it from there *)
LayoutCollateralMarketValueGroup ==
    \A at \in DOMAIN LaidCollateralMarketValueGroup :
        LET laid == LaidCollateralMarketValueGroup[at]
            read == DecodeCollateralMarketValueGroup(laid.sent)
        IN  /\ EncodeCollateralMarketValueGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Collateral Market Value Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCollateralMarketValueGroups ==
    << [ value |-> [ blockLength                |-> Placed(1, 2),
                     collateralMarketValueGroup |-> <<LaidCollateralMarketValueGroup[1].value, LaidCollateralMarketValueGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidCollateralMarketValueGroup[1].sent \o LaidCollateralMarketValueGroup[1].sent ] >>

(* Collateral Market Value Groups writes every byte where the model places it, and reads it from there *)
LayoutCollateralMarketValueGroups ==
    \A at \in DOMAIN LaidCollateralMarketValueGroups :
        LET laid == LaidCollateralMarketValueGroups[at]
            read == DecodeCollateralMarketValueGroups(laid.sent)
        IN  /\ EncodeCollateralMarketValueGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Collateral Market Value laid out: what each field holds, and the bytes the model sends it as *)
LaidCollateralMarketValue ==
    << [ value |-> [ transactTime                |-> Placed(1, 8),
                     matchEventIndicator         |-> Placed(9, 1),
                     padding2                    |-> Placed(10, 2),
                     collateralMarketValueGroups |-> LaidCollateralMarketValueGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidCollateralMarketValueGroups[1].sent ] >>

(* Collateral Market Value writes every byte where the model places it, and reads it from there *)
LayoutCollateralMarketValue ==
    \A at \in DOMAIN LaidCollateralMarketValue :
        LET laid == LaidCollateralMarketValue[at]
            read == DecodeCollateralMarketValue(laid.sent)
        IN  /\ EncodeCollateralMarketValue(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear4 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear4 ==
    \A at \in DOMAIN LaidMaturityMonthYear4 :
        LET laid == LaidMaturityMonthYear4[at]
            read == DecodeMaturityMonthYear4(laid.sent)
        IN  /\ EncodeMaturityMonthYear4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup6 ==
    << [ value |-> [ eventType |-> Placed(1, 1),
                     eventTime |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup6 ==
    \A at \in DOMAIN LaidEventsGroup6 :
        LET laid == LaidEventsGroup6[at]
            read == DecodeEventsGroup6(laid.sent)
        IN  /\ EncodeEventsGroup6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups6 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup6[1].value, LaidEventsGroup6[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup6[1].sent \o LaidEventsGroup6[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups6 ==
    \A at \in DOMAIN LaidEventsGroups6 :
        LET laid == LaidEventsGroups6[at]
            read == DecodeEventsGroups6(laid.sent)
        IN  /\ EncodeEventsGroups6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroup6 ==
    << [ value |-> [ mdFeedType  |-> Placed(1, 3),
                     marketDepth |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroup6 ==
    \A at \in DOMAIN LaidFeedTypesGroup6 :
        LET laid == LaidFeedTypesGroup6[at]
            read == DecodeFeedTypesGroup6(laid.sent)
        IN  /\ EncodeFeedTypesGroup6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFeedTypesGroups6 ==
    << [ value |-> [ blockLength    |-> Placed(1, 2),
                     feedTypesGroup |-> <<LaidFeedTypesGroup6[1].value, LaidFeedTypesGroup6[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFeedTypesGroup6[1].sent \o LaidFeedTypesGroup6[1].sent ] >>

(* Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutFeedTypesGroups6 ==
    \A at \in DOMAIN LaidFeedTypesGroups6 :
        LET laid == LaidFeedTypesGroups6[at]
            read == DecodeFeedTypesGroups6(laid.sent)
        IN  /\ EncodeFeedTypesGroups6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroup6 ==
    << [ value |-> [ instAttribValue |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Inst Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroup6 ==
    \A at \in DOMAIN LaidInstAttribGroup6 :
        LET laid == LaidInstAttribGroup6[at]
            read == DecodeInstAttribGroup6(laid.sent)
        IN  /\ EncodeInstAttribGroup6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroups6 ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     instAttribGroup |-> <<LaidInstAttribGroup6[1].value, LaidInstAttribGroup6[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidInstAttribGroup6[1].sent \o LaidInstAttribGroup6[1].sent ] >>

(* Inst Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroups6 ==
    \A at \in DOMAIN LaidInstAttribGroups6 :
        LET laid == LaidInstAttribGroups6[at]
            read == DecodeInstAttribGroups6(laid.sent)
        IN  /\ EncodeInstAttribGroups6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fx Lot Type Rules Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFxLotTypeRulesGroup ==
    << [ value |-> [ lotType      |-> Placed(1, 1),
                     fxMinLotSize |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Fx Lot Type Rules Group writes every byte where the model places it, and reads it from there *)
LayoutFxLotTypeRulesGroup ==
    \A at \in DOMAIN LaidFxLotTypeRulesGroup :
        LET laid == LaidFxLotTypeRulesGroup[at]
            read == DecodeFxLotTypeRulesGroup(laid.sent)
        IN  /\ EncodeFxLotTypeRulesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fx Lot Type Rules Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFxLotTypeRulesGroups ==
    << [ value |-> [ blockLength         |-> Placed(1, 2),
                     fxLotTypeRulesGroup |-> <<LaidFxLotTypeRulesGroup[1].value, LaidFxLotTypeRulesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidFxLotTypeRulesGroup[1].sent \o LaidFxLotTypeRulesGroup[1].sent ] >>

(* Fx Lot Type Rules Groups writes every byte where the model places it, and reads it from there *)
LayoutFxLotTypeRulesGroups ==
    \A at \in DOMAIN LaidFxLotTypeRulesGroups :
        LET laid == LaidFxLotTypeRulesGroups[at]
            read == DecodeFxLotTypeRulesGroups(laid.sent)
        IN  /\ EncodeFxLotTypeRulesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Sessions Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionsGroup ==
    << [ value |-> [ tradeDate     |-> Placed(1, 2),
                     settlDate     |-> Placed(3, 2),
                     maturityDate  |-> Placed(5, 2),
                     securityAltId |-> Placed(7, 12) ],
         sent  |-> Placed(1, 18) ] >>

(* Trading Sessions Group writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionsGroup ==
    \A at \in DOMAIN LaidTradingSessionsGroup :
        LET laid == LaidTradingSessionsGroup[at]
            read == DecodeTradingSessionsGroup(laid.sent)
        IN  /\ EncodeTradingSessionsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Sessions Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionsGroups ==
    << [ value |-> [ blockLength          |-> Placed(1, 2),
                     tradingSessionsGroup |-> <<LaidTradingSessionsGroup[1].value, LaidTradingSessionsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradingSessionsGroup[1].sent \o LaidTradingSessionsGroup[1].sent ] >>

(* Trading Sessions Groups writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionsGroups ==
    \A at \in DOMAIN LaidTradingSessionsGroups :
        LET laid == LaidTradingSessionsGroups[at]
            read == DecodeTradingSessionsGroups(laid.sent)
        IN  /\ EncodeTradingSessionsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Fx laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionFx ==
    LET first ==
            [ matchEventIndicator         |-> Placed(1, 1),
              totNumReportsOptional       |-> Placed(2, 4),
              securityUpdateAction        |-> Placed(6, 1),
              lastUpdateTime              |-> Placed(7, 8),
              mdSecurityTradingStatus     |-> Placed(15, 1),
              applId                      |-> Placed(16, 2),
              marketSegmentId             |-> Placed(18, 1),
              underlyingProduct           |-> Placed(19, 1),
              securityExchange            |-> Placed(20, 4),
              securityGroup               |-> Placed(24, 6),
              asset                       |-> Placed(30, 6),
              symbol                      |-> Placed(36, 20),
              securityId                  |-> Placed(56, 4),
              securityType                |-> Placed(60, 6),
              cfiCode                     |-> Placed(66, 6),
              currency                    |-> Placed(72, 3),
              settlCurrency               |-> Placed(75, 3),
              priceQuoteCurrency          |-> Placed(78, 3),
              matchAlgorithm              |-> Placed(81, 1),
              minTradeVol                 |-> Placed(82, 4),
              maxTradeVol                 |-> Placed(86, 4),
              minPriceIncrementEx         |-> Placed(90, 8),
              displayFactor               |-> Placed(98, 8),
              pricePrecision              |-> Placed(106, 1),
              unitOfMeasure               |-> Placed(107, 30),
              unitOfMeasureQty            |-> Placed(137, 8),
              highLimitPrice              |-> Placed(145, 8),
              lowLimitPrice               |-> Placed(153, 8),
              maxPriceVariation           |-> Placed(161, 8),
              userDefinedInstrument       |-> Placed(169, 1),
              financialInstrumentFullName |-> Placed(170, 35),
              fxCurrencySymbol            |-> Placed(205, 7),
              settlType                   |-> Placed(212, 3),
              interveningDays             |-> Placed(215, 2),
              fxBenchmarkRateFix          |-> Placed(217, 20),
              rateSource                  |-> Placed(237, 12),
              fixRateLocalTime            |-> Placed(249, 8),
              fixRateLocalTimeZone        |-> Placed(257, 20),
              minQuoteLife                |-> Placed(277, 4),
              maxPriceDiscretionOffset    |-> Placed(281, 8),
              instrumentGuid              |-> Placed(289, 8),
              maturityMonthYear           |-> LaidMaturityMonthYear4[1].value,
              settlementLocale            |-> Placed(302, 8),
              altMinPriceIncrement        |-> Placed(310, 8),
              altMinQuoteLife             |-> Placed(318, 4),
              altPriceIncrementConstraint |-> Placed(322, 8),
              maxBidAskConstraint         |-> Placed(330, 8),
              eventsGroups                |-> LaidEventsGroups6[1].value,
              feedTypesGroups             |-> LaidFeedTypesGroups6[1].value,
              instAttribGroups            |-> LaidInstAttribGroups6[1].value,
              fxLotTypeRulesGroups        |-> LaidFxLotTypeRulesGroups[1].value,
              tradingSessionsGroups       |-> LaidTradingSessionsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 296) \o LaidMaturityMonthYear4[1].sent \o Placed(302, 36) \o LaidEventsGroups6[1].sent \o LaidFeedTypesGroups6[1].sent \o LaidInstAttribGroups6[1].sent \o LaidFxLotTypeRulesGroups[1].sent \o LaidTradingSessionsGroups[1].sent ],
       [ value |-> [first EXCEPT !.matchEventIndicator = Paged(1, 1), !.totNumReportsOptional = Paged(2, 4), !.securityUpdateAction = Paged(6, 1), !.lastUpdateTime = Paged(7, 8), !.mdSecurityTradingStatus = Paged(15, 1), !.applId = Paged(16, 2), !.marketSegmentId = Paged(18, 1), !.underlyingProduct = Paged(19, 1), !.securityExchange = Paged(20, 4), !.securityGroup = Paged(24, 6), !.asset = Paged(30, 6), !.symbol = Paged(36, 20), !.securityId = Paged(56, 4), !.securityType = Paged(60, 6), !.cfiCode = Paged(66, 6), !.currency = Paged(72, 3), !.settlCurrency = Paged(75, 3), !.priceQuoteCurrency = Paged(78, 3), !.matchAlgorithm = Paged(81, 1), !.minTradeVol = Paged(82, 4), !.maxTradeVol = Paged(86, 4), !.minPriceIncrementEx = Paged(90, 8), !.displayFactor = Paged(98, 8), !.pricePrecision = Paged(106, 1), !.unitOfMeasure = Paged(107, 30), !.unitOfMeasureQty = Paged(137, 8), !.highLimitPrice = Paged(145, 8), !.lowLimitPrice = Paged(153, 8), !.maxPriceVariation = Paged(161, 8), !.userDefinedInstrument = Paged(169, 1), !.financialInstrumentFullName = Paged(170, 35), !.fxCurrencySymbol = Paged(205, 7), !.settlType = Paged(212, 3), !.interveningDays = Paged(215, 2), !.fxBenchmarkRateFix = Paged(217, 20), !.rateSource = Paged(237, 12), !.fixRateLocalTime = Paged(249, 8), !.fixRateLocalTimeZone = Paged(257, 20), !.minQuoteLife = Paged(277, 4), !.maxPriceDiscretionOffset = Paged(281, 8), !.instrumentGuid = Paged(289, 8), !.settlementLocale = Paged(302, 8), !.altMinPriceIncrement = Paged(310, 8), !.altMinQuoteLife = Paged(318, 4), !.altPriceIncrementConstraint = Paged(322, 8), !.maxBidAskConstraint = Paged(330, 8)],
         sent  |-> Paged(1, 296) \o LaidMaturityMonthYear4[1].sent \o Paged(302, 36) \o LaidEventsGroups6[1].sent \o LaidFeedTypesGroups6[1].sent \o LaidInstAttribGroups6[1].sent \o LaidFxLotTypeRulesGroups[1].sent \o LaidTradingSessionsGroups[1].sent ] >>

(* Md Instrument Definition Fx writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionFx ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionFx :
        LET laid == LaidMdInstrumentDefinitionFx[at]
            read == DecodeMdInstrumentDefinitionFx(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionFx(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Long Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookLongGroup ==
    << [ value |-> [ mdEntryPxOptionalEx    |-> Placed(1, 8),
                     mdEntrySizeOptional    |-> Placed(9, 8),
                     securityId             |-> Placed(17, 4),
                     rptSeq                 |-> Placed(21, 4),
                     numberOfOrdersOptional |-> Placed(25, 4),
                     mdPriceLevel           |-> Placed(29, 1),
                     mdUpdateAction         |-> Placed(30, 1),
                     mdEntryTypeBook        |-> Placed(31, 1),
                     padding1               |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Incremental Refresh Book Long Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookLongGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshBookLongGroup :
        LET laid == LaidIncrementalRefreshBookLongGroup[at]
            read == DecodeIncrementalRefreshBookLongGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookLongGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Long Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookLongGroups ==
    << [ value |-> [ blockLength                     |-> Placed(1, 2),
                     incrementalRefreshBookLongGroup |-> <<LaidIncrementalRefreshBookLongGroup[1].value, LaidIncrementalRefreshBookLongGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshBookLongGroup[1].sent \o LaidIncrementalRefreshBookLongGroup[1].sent ] >>

(* Incremental Refresh Book Long Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookLongGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshBookLongGroups :
        LET laid == LaidIncrementalRefreshBookLongGroups[at]
            read == DecodeIncrementalRefreshBookLongGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookLongGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Order Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookOrderIdGroup2 ==
    << [ value |-> [ orderId                 |-> Placed(1, 8),
                     mdOrderPriorityOptional |-> Placed(9, 8),
                     mdDisplayQtyOptional    |-> Placed(17, 4),
                     referenceId             |-> Placed(21, 1),
                     orderUpdateAction       |-> Placed(22, 1),
                     padding2                |-> Placed(23, 2) ],
         sent  |-> Placed(1, 24) ] >>

(* Incremental Refresh Book Order Id Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookOrderIdGroup2 ==
    \A at \in DOMAIN LaidIncrementalRefreshBookOrderIdGroup2 :
        LET laid == LaidIncrementalRefreshBookOrderIdGroup2[at]
            read == DecodeIncrementalRefreshBookOrderIdGroup2(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookOrderIdGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Book Order Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshBookOrderIdGroups2 ==
    << [ value |-> [ blockLength                        |-> Placed(1, 2),
                     padding5                           |-> Placed(3, 5),
                     incrementalRefreshBookOrderIdGroup |-> <<LaidIncrementalRefreshBookOrderIdGroup2[1].value, LaidIncrementalRefreshBookOrderIdGroup2[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidIncrementalRefreshBookOrderIdGroup2[1].sent \o LaidIncrementalRefreshBookOrderIdGroup2[1].sent ] >>

(* Incremental Refresh Book Order Id Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshBookOrderIdGroups2 ==
    \A at \in DOMAIN LaidIncrementalRefreshBookOrderIdGroups2 :
        LET laid == LaidIncrementalRefreshBookOrderIdGroups2[at]
            read == DecodeIncrementalRefreshBookOrderIdGroups2(laid.sent)
        IN  /\ EncodeIncrementalRefreshBookOrderIdGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Book Long Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshBookLongQty ==
    << [ value |-> [ transactTime                        |-> Placed(1, 8),
                     matchEventIndicator                 |-> Placed(9, 1),
                     padding2                            |-> Placed(10, 2),
                     incrementalRefreshBookLongGroups    |-> LaidIncrementalRefreshBookLongGroups[1].value,
                     incrementalRefreshBookOrderIdGroups |-> LaidIncrementalRefreshBookOrderIdGroups2[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshBookLongGroups[1].sent \o LaidIncrementalRefreshBookOrderIdGroups2[1].sent ] >>

(* Md Incremental Refresh Book Long Qty writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshBookLongQty ==
    \A at \in DOMAIN LaidMdIncrementalRefreshBookLongQty :
        LET laid == LaidMdIncrementalRefreshBookLongQty[at]
            read == DecodeMdIncrementalRefreshBookLongQty(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshBookLongQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Long Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryLongGroup ==
    << [ value |-> [ mdEntryPxEx    |-> Placed(1, 8),
                     mdEntrySize    |-> Placed(9, 8),
                     securityId     |-> Placed(17, 4),
                     rptSeq         |-> Placed(21, 4),
                     numberOfOrders |-> Placed(25, 4),
                     mdTradeEntry   |-> Placed(29, 4),
                     aggressorSide  |-> Placed(33, 1),
                     mdUpdateAction |-> Placed(34, 1),
                     padding6       |-> Placed(35, 6) ],
         sent  |-> Placed(1, 40) ] >>

(* Incremental Refresh Trade Summary Long Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryLongGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryLongGroup :
        LET laid == LaidIncrementalRefreshTradeSummaryLongGroup[at]
            read == DecodeIncrementalRefreshTradeSummaryLongGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryLongGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Long Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryLongGroups ==
    << [ value |-> [ blockLength                             |-> Placed(1, 2),
                     incrementalRefreshTradeSummaryLongGroup |-> <<LaidIncrementalRefreshTradeSummaryLongGroup[1].value, LaidIncrementalRefreshTradeSummaryLongGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshTradeSummaryLongGroup[1].sent \o LaidIncrementalRefreshTradeSummaryLongGroup[1].sent ] >>

(* Incremental Refresh Trade Summary Long Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryLongGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryLongGroups :
        LET laid == LaidIncrementalRefreshTradeSummaryLongGroups[at]
            read == DecodeIncrementalRefreshTradeSummaryLongGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryLongGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Order Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryOrderIdGroup2 ==
    << [ value |-> [ orderId  |-> Placed(1, 8),
                     lastQty  |-> Placed(9, 4),
                     padding4 |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Incremental Refresh Trade Summary Order Id Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryOrderIdGroup2 ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryOrderIdGroup2 :
        LET laid == LaidIncrementalRefreshTradeSummaryOrderIdGroup2[at]
            read == DecodeIncrementalRefreshTradeSummaryOrderIdGroup2(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryOrderIdGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Trade Summary Order Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshTradeSummaryOrderIdGroups2 ==
    << [ value |-> [ blockLength                                |-> Placed(1, 2),
                     padding5                                   |-> Placed(3, 5),
                     incrementalRefreshTradeSummaryOrderIdGroup |-> <<LaidIncrementalRefreshTradeSummaryOrderIdGroup2[1].value, LaidIncrementalRefreshTradeSummaryOrderIdGroup2[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidIncrementalRefreshTradeSummaryOrderIdGroup2[1].sent \o LaidIncrementalRefreshTradeSummaryOrderIdGroup2[1].sent ] >>

(* Incremental Refresh Trade Summary Order Id Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshTradeSummaryOrderIdGroups2 ==
    \A at \in DOMAIN LaidIncrementalRefreshTradeSummaryOrderIdGroups2 :
        LET laid == LaidIncrementalRefreshTradeSummaryOrderIdGroups2[at]
            read == DecodeIncrementalRefreshTradeSummaryOrderIdGroups2(laid.sent)
        IN  /\ EncodeIncrementalRefreshTradeSummaryOrderIdGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Trade Summary Long Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshTradeSummaryLongQty ==
    << [ value |-> [ transactTime                                |-> Placed(1, 8),
                     matchEventIndicator                         |-> Placed(9, 1),
                     padding2                                    |-> Placed(10, 2),
                     incrementalRefreshTradeSummaryLongGroups    |-> LaidIncrementalRefreshTradeSummaryLongGroups[1].value,
                     incrementalRefreshTradeSummaryOrderIdGroups |-> LaidIncrementalRefreshTradeSummaryOrderIdGroups2[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshTradeSummaryLongGroups[1].sent \o LaidIncrementalRefreshTradeSummaryOrderIdGroups2[1].sent ] >>

(* Md Incremental Refresh Trade Summary Long Qty writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshTradeSummaryLongQty ==
    \A at \in DOMAIN LaidMdIncrementalRefreshTradeSummaryLongQty :
        LET laid == LaidMdIncrementalRefreshTradeSummaryLongQty[at]
            read == DecodeMdIncrementalRefreshTradeSummaryLongQty(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshTradeSummaryLongQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Volume Long Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshVolumeLongGroup ==
    << [ value |-> [ mdEntrySize    |-> Placed(1, 8),
                     securityId     |-> Placed(9, 4),
                     rptSeq         |-> Placed(13, 4),
                     mdUpdateAction |-> Placed(17, 1),
                     padding7       |-> Placed(18, 7) ],
         sent  |-> Placed(1, 24) ] >>

(* Incremental Refresh Volume Long Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshVolumeLongGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshVolumeLongGroup :
        LET laid == LaidIncrementalRefreshVolumeLongGroup[at]
            read == DecodeIncrementalRefreshVolumeLongGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshVolumeLongGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Volume Long Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshVolumeLongGroups ==
    << [ value |-> [ blockLength                       |-> Placed(1, 2),
                     incrementalRefreshVolumeLongGroup |-> <<LaidIncrementalRefreshVolumeLongGroup[1].value, LaidIncrementalRefreshVolumeLongGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshVolumeLongGroup[1].sent \o LaidIncrementalRefreshVolumeLongGroup[1].sent ] >>

(* Incremental Refresh Volume Long Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshVolumeLongGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshVolumeLongGroups :
        LET laid == LaidIncrementalRefreshVolumeLongGroups[at]
            read == DecodeIncrementalRefreshVolumeLongGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshVolumeLongGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Volume Long Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshVolumeLongQty ==
    << [ value |-> [ transactTime                       |-> Placed(1, 8),
                     matchEventIndicator                |-> Placed(9, 1),
                     padding2                           |-> Placed(10, 2),
                     incrementalRefreshVolumeLongGroups |-> LaidIncrementalRefreshVolumeLongGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshVolumeLongGroups[1].sent ] >>

(* Md Incremental Refresh Volume Long Qty writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshVolumeLongQty ==
    \A at \in DOMAIN LaidMdIncrementalRefreshVolumeLongQty :
        LET laid == LaidMdIncrementalRefreshVolumeLongQty[at]
            read == DecodeMdIncrementalRefreshVolumeLongQty(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshVolumeLongQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Session Statistics Long Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshSessionStatisticsLongGroup ==
    << [ value |-> [ mdEntryPxEx           |-> Placed(1, 8),
                     mdEntrySizeOptional   |-> Placed(9, 8),
                     securityId            |-> Placed(17, 4),
                     rptSeq                |-> Placed(21, 4),
                     openCloseSettlFlag    |-> Placed(25, 1),
                     mdUpdateAction        |-> Placed(26, 1),
                     mdEntryTypeStatistics |-> Placed(27, 1),
                     padding5              |-> Placed(28, 5) ],
         sent  |-> Placed(1, 32) ] >>

(* Incremental Refresh Session Statistics Long Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshSessionStatisticsLongGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshSessionStatisticsLongGroup :
        LET laid == LaidIncrementalRefreshSessionStatisticsLongGroup[at]
            read == DecodeIncrementalRefreshSessionStatisticsLongGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshSessionStatisticsLongGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Session Statistics Long Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshSessionStatisticsLongGroups ==
    << [ value |-> [ blockLength                                  |-> Placed(1, 2),
                     incrementalRefreshSessionStatisticsLongGroup |-> <<LaidIncrementalRefreshSessionStatisticsLongGroup[1].value, LaidIncrementalRefreshSessionStatisticsLongGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshSessionStatisticsLongGroup[1].sent \o LaidIncrementalRefreshSessionStatisticsLongGroup[1].sent ] >>

(* Incremental Refresh Session Statistics Long Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshSessionStatisticsLongGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshSessionStatisticsLongGroups :
        LET laid == LaidIncrementalRefreshSessionStatisticsLongGroups[at]
            read == DecodeIncrementalRefreshSessionStatisticsLongGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshSessionStatisticsLongGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Session Statistics Long Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshSessionStatisticsLongQty ==
    << [ value |-> [ transactTime                                  |-> Placed(1, 8),
                     matchEventIndicator                           |-> Placed(9, 1),
                     padding2                                      |-> Placed(10, 2),
                     incrementalRefreshSessionStatisticsLongGroups |-> LaidIncrementalRefreshSessionStatisticsLongGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidIncrementalRefreshSessionStatisticsLongGroups[1].sent ] >>

(* Md Incremental Refresh Session Statistics Long Qty writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshSessionStatisticsLongQty ==
    \A at \in DOMAIN LaidMdIncrementalRefreshSessionStatisticsLongQty :
        LET laid == LaidMdIncrementalRefreshSessionStatisticsLongQty[at]
            read == DecodeMdIncrementalRefreshSessionStatisticsLongQty(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshSessionStatisticsLongQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Long Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshLongGroup ==
    << [ value |-> [ mdEntryPxOptionalEx          |-> Placed(1, 8),
                     mdEntrySizeOptional          |-> Placed(9, 8),
                     numberOfOrdersOptional       |-> Placed(17, 4),
                     mdPriceLevelUnsignedOptional |-> Placed(21, 1),
                     openCloseSettlFlag           |-> Placed(22, 1),
                     mdEntryType                  |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Snapshot Full Refresh Long Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshLongGroup ==
    \A at \in DOMAIN LaidSnapshotFullRefreshLongGroup :
        LET laid == LaidSnapshotFullRefreshLongGroup[at]
            read == DecodeSnapshotFullRefreshLongGroup(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshLongGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Long Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshLongGroups ==
    << [ value |-> [ blockLength                  |-> Placed(1, 2),
                     snapshotFullRefreshLongGroup |-> <<LaidSnapshotFullRefreshLongGroup[1].value, LaidSnapshotFullRefreshLongGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSnapshotFullRefreshLongGroup[1].sent \o LaidSnapshotFullRefreshLongGroup[1].sent ] >>

(* Snapshot Full Refresh Long Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshLongGroups ==
    \A at \in DOMAIN LaidSnapshotFullRefreshLongGroups :
        LET laid == LaidSnapshotFullRefreshLongGroups[at]
            read == DecodeSnapshotFullRefreshLongGroups(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshLongGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Tcp Long Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshTcpLongQty ==
    << [ value |-> [ transactTime                  |-> Placed(1, 8),
                     matchEventIndicator           |-> Placed(9, 1),
                     securityId                    |-> Placed(10, 4),
                     highLimitPrice                |-> Placed(14, 8),
                     lowLimitPrice                 |-> Placed(22, 8),
                     maxPriceVariation             |-> Placed(30, 8),
                     snapshotFullRefreshLongGroups |-> LaidSnapshotFullRefreshLongGroups[1].value ],
         sent  |-> Placed(1, 37) \o LaidSnapshotFullRefreshLongGroups[1].sent ] >>

(* Snapshot Full Refresh Tcp Long Qty writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshTcpLongQty ==
    \A at \in DOMAIN LaidSnapshotFullRefreshTcpLongQty :
        LET laid == LaidSnapshotFullRefreshTcpLongQty[at]
            read == DecodeSnapshotFullRefreshTcpLongQty(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshTcpLongQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Long Group laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshLongGroup2 ==
    << [ value |-> [ mdEntryPxOptionalEx          |-> Placed(1, 8),
                     mdEntrySizeOptional          |-> Placed(9, 8),
                     numberOfOrdersOptional       |-> Placed(17, 4),
                     mdPriceLevelUnsignedOptional |-> Placed(21, 1),
                     openCloseSettlFlag           |-> Placed(22, 1),
                     mdEntryType                  |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Snapshot Full Refresh Long Group writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshLongGroup2 ==
    \A at \in DOMAIN LaidSnapshotFullRefreshLongGroup2 :
        LET laid == LaidSnapshotFullRefreshLongGroup2[at]
            read == DecodeSnapshotFullRefreshLongGroup2(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshLongGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Long Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshLongGroups2 ==
    << [ value |-> [ blockLength                  |-> Placed(1, 2),
                     snapshotFullRefreshLongGroup |-> <<LaidSnapshotFullRefreshLongGroup2[1].value, LaidSnapshotFullRefreshLongGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidSnapshotFullRefreshLongGroup2[1].sent \o LaidSnapshotFullRefreshLongGroup2[1].sent ] >>

(* Snapshot Full Refresh Long Groups writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshLongGroups2 ==
    \A at \in DOMAIN LaidSnapshotFullRefreshLongGroups2 :
        LET laid == LaidSnapshotFullRefreshLongGroups2[at]
            read == DecodeSnapshotFullRefreshLongGroups2(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshLongGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Full Refresh Long Qty laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotFullRefreshLongQty ==
    << [ value |-> [ lastMsgSeqNumProcessed        |-> Placed(1, 4),
                     totNumReports                 |-> Placed(5, 4),
                     securityId                    |-> Placed(9, 4),
                     rptSeq                        |-> Placed(13, 4),
                     transactTime                  |-> Placed(17, 8),
                     lastUpdateTime                |-> Placed(25, 8),
                     tradeDate                     |-> Placed(33, 2),
                     mdSecurityTradingStatus       |-> Placed(35, 1),
                     highLimitPrice                |-> Placed(36, 8),
                     lowLimitPrice                 |-> Placed(44, 8),
                     maxPriceVariation             |-> Placed(52, 8),
                     snapshotFullRefreshLongGroups |-> LaidSnapshotFullRefreshLongGroups2[1].value ],
         sent  |-> Placed(1, 59) \o LaidSnapshotFullRefreshLongGroups2[1].sent ] >>

(* Snapshot Full Refresh Long Qty writes every byte where the model places it, and reads it from there *)
LayoutSnapshotFullRefreshLongQty ==
    \A at \in DOMAIN LaidSnapshotFullRefreshLongQty :
        LET laid == LaidSnapshotFullRefreshLongQty[at]
            read == DecodeSnapshotFullRefreshLongQty(laid.sent)
        IN  /\ EncodeSnapshotFullRefreshLongQty(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Negotiate laid out: what each field holds, and the bytes the model sends it as *)
LaidNegotiate ==
    << [ value |-> [ hmacSignature    |-> Placed(1, 32),
                     accessKeyId      |-> Placed(33, 20),
                     uuid             |-> Placed(53, 8),
                     requestTimestamp |-> Placed(61, 8),
                     session          |-> Placed(69, 5),
                     firm             |-> Placed(74, 5) ],
         sent  |-> Placed(1, 78) ] >>

(* Negotiate writes every byte where the model places it, and reads it from there *)
LayoutNegotiate ==
    \A at \in DOMAIN LaidNegotiate :
        LET laid == LaidNegotiate[at]
            read == DecodeNegotiate(laid.sent)
        IN  /\ EncodeNegotiate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Negotiation Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidNegotiationReject ==
    << [ value |-> [ reason           |-> Placed(1, 48),
                     uuid             |-> Placed(49, 8),
                     requestTimestamp |-> Placed(57, 8),
                     errorCodes       |-> Placed(65, 1),
                     padding5         |-> Placed(66, 5) ],
         sent  |-> Placed(1, 70) ] >>

(* Negotiation Reject writes every byte where the model places it, and reads it from there *)
LayoutNegotiationReject ==
    \A at \in DOMAIN LaidNegotiationReject :
        LET laid == LaidNegotiationReject[at]
            read == DecodeNegotiationReject(laid.sent)
        IN  /\ EncodeNegotiationReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Negotiation Response laid out: what each field holds, and the bytes the model sends it as *)
LaidNegotiationResponse ==
    << [ value |-> [ uuid                        |-> Placed(1, 8),
                     requestTimestamp            |-> Placed(9, 8),
                     secretKeySecureIdExpiration |-> Placed(17, 2),
                     padding4                    |-> Placed(19, 4) ],
         sent  |-> Placed(1, 22) ] >>

(* Negotiation Response writes every byte where the model places it, and reads it from there *)
LayoutNegotiationResponse ==
    \A at \in DOMAIN LaidNegotiationResponse :
        LET laid == LaidNegotiationResponse[at]
            read == DecodeNegotiationResponse(laid.sent)
        IN  /\ EncodeNegotiationResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Terminate laid out: what each field holds, and the bytes the model sends it as *)
LaidTerminate ==
    << [ value |-> [ reason           |-> Placed(1, 48),
                     uuid             |-> Placed(49, 8),
                     requestTimestamp |-> Placed(57, 8),
                     errorCodes       |-> Placed(65, 1),
                     padding5         |-> Placed(66, 5) ],
         sent  |-> Placed(1, 70) ] >>

(* Terminate writes every byte where the model places it, and reads it from there *)
LayoutTerminate ==
    \A at \in DOMAIN LaidTerminate :
        LET laid == LaidTerminate[at]
            read == DecodeTerminate(laid.sent)
        IN  /\ EncodeTerminate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Requested Security Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestedSecurityGroup ==
    << [ value |-> [ securityGroup |-> Placed(1, 6) ],
         sent  |-> Placed(1, 6) ] >>

(* Requested Security Group writes every byte where the model places it, and reads it from there *)
LayoutRequestedSecurityGroup ==
    \A at \in DOMAIN LaidRequestedSecurityGroup :
        LET laid == LaidRequestedSecurityGroup[at]
            read == DecodeRequestedSecurityGroup(laid.sent)
        IN  /\ EncodeRequestedSecurityGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Requested Security Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestedSecurityGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     requestedSecurityGroup |-> <<LaidRequestedSecurityGroup[1].value, LaidRequestedSecurityGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRequestedSecurityGroup[1].sent \o LaidRequestedSecurityGroup[1].sent ] >>

(* Requested Security Groups writes every byte where the model places it, and reads it from there *)
LayoutRequestedSecurityGroups ==
    \A at \in DOMAIN LaidRequestedSecurityGroups :
        LET laid == LaidRequestedSecurityGroups[at]
            read == DecodeRequestedSecurityGroups(laid.sent)
        IN  /\ EncodeRequestedSecurityGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Symbol Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymbolGroup ==
    << [ value |-> [ securityId |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Related Symbol Group writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymbolGroup ==
    \A at \in DOMAIN LaidRelatedSymbolGroup :
        LET laid == LaidRelatedSymbolGroup[at]
            read == DecodeRelatedSymbolGroup(laid.sent)
        IN  /\ EncodeRelatedSymbolGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Symbol Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymbolGroups ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     relatedSymbolGroup |-> <<LaidRelatedSymbolGroup[1].value, LaidRelatedSymbolGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRelatedSymbolGroup[1].sent \o LaidRelatedSymbolGroup[1].sent ] >>

(* Related Symbol Groups writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymbolGroups ==
    \A at \in DOMAIN LaidRelatedSymbolGroups :
        LET laid == LaidRelatedSymbolGroups[at]
            read == DecodeRelatedSymbolGroups(laid.sent)
        IN  /\ EncodeRelatedSymbolGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Request laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataRequest ==
    << [ value |-> [ mdReqId                 |-> Placed(1, 4),
                     subscriptionReqType     |-> Placed(5, 1),
                     requestedSecurityGroups |-> LaidRequestedSecurityGroups[1].value,
                     relatedSymbolGroups     |-> LaidRelatedSymbolGroups[1].value ],
         sent  |-> Placed(1, 5) \o LaidRequestedSecurityGroups[1].sent \o LaidRelatedSymbolGroups[1].sent ] >>

(* Market Data Request writes every byte where the model places it, and reads it from there *)
LayoutMarketDataRequest ==
    \A at \in DOMAIN LaidMarketDataRequest :
        LET laid == LaidMarketDataRequest[at]
            read == DecodeMarketDataRequest(laid.sent)
        IN  /\ EncodeMarketDataRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Ack Security Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestAckSecurityGroup ==
    << [ value |-> [ securityGroup |-> Placed(1, 6) ],
         sent  |-> Placed(1, 6) ] >>

(* Request Ack Security Group writes every byte where the model places it, and reads it from there *)
LayoutRequestAckSecurityGroup ==
    \A at \in DOMAIN LaidRequestAckSecurityGroup :
        LET laid == LaidRequestAckSecurityGroup[at]
            read == DecodeRequestAckSecurityGroup(laid.sent)
        IN  /\ EncodeRequestAckSecurityGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Ack Security Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestAckSecurityGroups ==
    << [ value |-> [ blockLength             |-> Placed(1, 2),
                     requestAckSecurityGroup |-> <<LaidRequestAckSecurityGroup[1].value, LaidRequestAckSecurityGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRequestAckSecurityGroup[1].sent \o LaidRequestAckSecurityGroup[1].sent ] >>

(* Request Ack Security Groups writes every byte where the model places it, and reads it from there *)
LayoutRequestAckSecurityGroups ==
    \A at \in DOMAIN LaidRequestAckSecurityGroups :
        LET laid == LaidRequestAckSecurityGroups[at]
            read == DecodeRequestAckSecurityGroups(laid.sent)
        IN  /\ EncodeRequestAckSecurityGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Ack Related Symbol Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestAckRelatedSymbolGroup ==
    << [ value |-> [ securityId |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Request Ack Related Symbol Group writes every byte where the model places it, and reads it from there *)
LayoutRequestAckRelatedSymbolGroup ==
    \A at \in DOMAIN LaidRequestAckRelatedSymbolGroup :
        LET laid == LaidRequestAckRelatedSymbolGroup[at]
            read == DecodeRequestAckRelatedSymbolGroup(laid.sent)
        IN  /\ EncodeRequestAckRelatedSymbolGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Ack Related Symbol Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestAckRelatedSymbolGroups ==
    << [ value |-> [ blockLength                  |-> Placed(1, 2),
                     requestAckRelatedSymbolGroup |-> <<LaidRequestAckRelatedSymbolGroup[1].value, LaidRequestAckRelatedSymbolGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRequestAckRelatedSymbolGroup[1].sent \o LaidRequestAckRelatedSymbolGroup[1].sent ] >>

(* Request Ack Related Symbol Groups writes every byte where the model places it, and reads it from there *)
LayoutRequestAckRelatedSymbolGroups ==
    \A at \in DOMAIN LaidRequestAckRelatedSymbolGroups :
        LET laid == LaidRequestAckRelatedSymbolGroups[at]
            read == DecodeRequestAckRelatedSymbolGroups(laid.sent)
        IN  /\ EncodeRequestAckRelatedSymbolGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Ack laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestAck ==
    << [ value |-> [ mdReqId                       |-> Placed(1, 4),
                     subscriptionReqType           |-> Placed(5, 1),
                     mdReqIdStatus                 |-> Placed(6, 1),
                     requestAckSecurityGroups      |-> LaidRequestAckSecurityGroups[1].value,
                     requestAckRelatedSymbolGroups |-> LaidRequestAckRelatedSymbolGroups[1].value ],
         sent  |-> Placed(1, 6) \o LaidRequestAckSecurityGroups[1].sent \o LaidRequestAckRelatedSymbolGroups[1].sent ] >>

(* Request Ack writes every byte where the model places it, and reads it from there *)
LayoutRequestAck ==
    \A at \in DOMAIN LaidRequestAck :
        LET laid == LaidRequestAck[at]
            read == DecodeRequestAck(laid.sent)
        IN  /\ EncodeRequestAck(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestReject ==
    << [ value |-> [ mdReqIdOptional |-> Placed(1, 4),
                     mdReqRejReason  |-> Placed(5, 1),
                     sessionText     |-> Placed(6, 100) ],
         sent  |-> Placed(1, 105) ] >>

(* Request Reject writes every byte where the model places it, and reads it from there *)
LayoutRequestReject ==
    \A at \in DOMAIN LaidRequestReject :
        LET laid == LaidRequestReject[at]
            read == DecodeRequestReject(laid.sent)
        IN  /\ EncodeRequestReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Requested Security Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestedSecurityGroup2 ==
    << [ value |-> [ securityGroup |-> Placed(1, 6) ],
         sent  |-> Placed(1, 6) ] >>

(* Requested Security Group writes every byte where the model places it, and reads it from there *)
LayoutRequestedSecurityGroup2 ==
    \A at \in DOMAIN LaidRequestedSecurityGroup2 :
        LET laid == LaidRequestedSecurityGroup2[at]
            read == DecodeRequestedSecurityGroup2(laid.sent)
        IN  /\ EncodeRequestedSecurityGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Requested Security Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestedSecurityGroups2 ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     requestedSecurityGroup |-> <<LaidRequestedSecurityGroup2[1].value, LaidRequestedSecurityGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRequestedSecurityGroup2[1].sent \o LaidRequestedSecurityGroup2[1].sent ] >>

(* Requested Security Groups writes every byte where the model places it, and reads it from there *)
LayoutRequestedSecurityGroups2 ==
    \A at \in DOMAIN LaidRequestedSecurityGroups2 :
        LET laid == LaidRequestedSecurityGroups2[at]
            read == DecodeRequestedSecurityGroups2(laid.sent)
        IN  /\ EncodeRequestedSecurityGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Symbol Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymbolGroup2 ==
    << [ value |-> [ securityId |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Related Symbol Group writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymbolGroup2 ==
    \A at \in DOMAIN LaidRelatedSymbolGroup2 :
        LET laid == LaidRelatedSymbolGroup2[at]
            read == DecodeRelatedSymbolGroup2(laid.sent)
        IN  /\ EncodeRelatedSymbolGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Symbol Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymbolGroups2 ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     relatedSymbolGroup |-> <<LaidRelatedSymbolGroup2[1].value, LaidRelatedSymbolGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRelatedSymbolGroup2[1].sent \o LaidRelatedSymbolGroup2[1].sent ] >>

(* Related Symbol Groups writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymbolGroups2 ==
    \A at \in DOMAIN LaidRelatedSymbolGroups2 :
        LET laid == LaidRelatedSymbolGroups2[at]
            read == DecodeRelatedSymbolGroups2(laid.sent)
        IN  /\ EncodeRelatedSymbolGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security List Request laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityListRequest ==
    << [ value |-> [ mdReqId                 |-> Placed(1, 4),
                     subscriptionReqType     |-> Placed(5, 1),
                     requestedSecurityGroups |-> LaidRequestedSecurityGroups2[1].value,
                     relatedSymbolGroups     |-> LaidRelatedSymbolGroups2[1].value ],
         sent  |-> Placed(1, 5) \o LaidRequestedSecurityGroups2[1].sent \o LaidRelatedSymbolGroups2[1].sent ] >>

(* Security List Request writes every byte where the model places it, and reads it from there *)
LayoutSecurityListRequest ==
    \A at \in DOMAIN LaidSecurityListRequest :
        LET laid == LaidSecurityListRequest[at]
            read == DecodeSecurityListRequest(laid.sent)
        IN  /\ EncodeSecurityListRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Requested Security Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestedSecurityGroup3 ==
    << [ value |-> [ securityGroup |-> Placed(1, 6) ],
         sent  |-> Placed(1, 6) ] >>

(* Requested Security Group writes every byte where the model places it, and reads it from there *)
LayoutRequestedSecurityGroup3 ==
    \A at \in DOMAIN LaidRequestedSecurityGroup3 :
        LET laid == LaidRequestedSecurityGroup3[at]
            read == DecodeRequestedSecurityGroup3(laid.sent)
        IN  /\ EncodeRequestedSecurityGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Requested Security Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestedSecurityGroups3 ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     requestedSecurityGroup |-> <<LaidRequestedSecurityGroup3[1].value, LaidRequestedSecurityGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRequestedSecurityGroup3[1].sent \o LaidRequestedSecurityGroup3[1].sent ] >>

(* Requested Security Groups writes every byte where the model places it, and reads it from there *)
LayoutRequestedSecurityGroups3 ==
    \A at \in DOMAIN LaidRequestedSecurityGroups3 :
        LET laid == LaidRequestedSecurityGroups3[at]
            read == DecodeRequestedSecurityGroups3(laid.sent)
        IN  /\ EncodeRequestedSecurityGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Symbol Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymbolGroup3 ==
    << [ value |-> [ securityId |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Related Symbol Group writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymbolGroup3 ==
    \A at \in DOMAIN LaidRelatedSymbolGroup3 :
        LET laid == LaidRelatedSymbolGroup3[at]
            read == DecodeRelatedSymbolGroup3(laid.sent)
        IN  /\ EncodeRelatedSymbolGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Symbol Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymbolGroups3 ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     relatedSymbolGroup |-> <<LaidRelatedSymbolGroup3[1].value, LaidRelatedSymbolGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidRelatedSymbolGroup3[1].sent \o LaidRelatedSymbolGroup3[1].sent ] >>

(* Related Symbol Groups writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymbolGroups3 ==
    \A at \in DOMAIN LaidRelatedSymbolGroups3 :
        LET laid == LaidRelatedSymbolGroups3[at]
            read == DecodeRelatedSymbolGroups3(laid.sent)
        IN  /\ EncodeRelatedSymbolGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Request laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusRequest ==
    << [ value |-> [ mdReqId                 |-> Placed(1, 4),
                     subscriptionReqType     |-> Placed(5, 1),
                     requestedSecurityGroups |-> LaidRequestedSecurityGroups3[1].value,
                     relatedSymbolGroups     |-> LaidRelatedSymbolGroups3[1].value ],
         sent  |-> Placed(1, 5) \o LaidRequestedSecurityGroups3[1].sent \o LaidRelatedSymbolGroups3[1].sent ] >>

(* Security Status Request writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusRequest ==
    \A at \in DOMAIN LaidSecurityStatusRequest :
        LET laid == LaidSecurityStatusRequest[at]
            read == DecodeSecurityStatusRequest(laid.sent)
        IN  /\ EncodeSecurityStatusRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mdp3 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMdp3Message ==
    LET first ==
            [ blockLength |-> Placed(3, 2),
              version     |-> Placed(9, 2),
              payload     |-> [tag |-> ChannelResetCode, body |-> LaidChannelReset[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<26, 0>> \o Placed(3, 2) \o <<4, 0, 1, 0>> \o Placed(9, 2) \o LaidChannelReset[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]]],
         sent  |-> <<10, 0>> \o Placed(3, 2) \o <<12, 0, 1, 0>> \o Placed(9, 2) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AdminLoginCode, body |-> LaidAdminLogin[1].value]],
         sent  |-> <<11, 0>> \o Placed(3, 2) \o <<15, 0, 1, 0>> \o Placed(9, 2) \o LaidAdminLogin[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AdminLogoutCode, body |-> LaidAdminLogout[1].value]],
         sent  |-> <<190, 0>> \o Placed(3, 2) \o <<16, 0, 1, 0>> \o Placed(9, 2) \o LaidAdminLogout[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityStatusCode, body |-> LaidSecurityStatus[1].value]],
         sent  |-> <<40, 0>> \o Placed(3, 2) \o <<30, 0, 1, 0>> \o Placed(9, 2) \o LaidSecurityStatus[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshVolumeCode, body |-> LaidMdIncrementalRefreshVolume[1].value]],
         sent  |-> <<56, 0>> \o Placed(3, 2) \o <<37, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshVolume[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteRequestCode, body |-> LaidQuoteRequest[1].value]],
         sent  |-> <<112, 0>> \o Placed(3, 2) \o <<39, 0, 1, 0>> \o Placed(9, 2) \o LaidQuoteRequest[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshBookCode, body |-> LaidMdIncrementalRefreshBook[1].value]],
         sent  |-> <<144, 0>> \o Placed(3, 2) \o <<46, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshBook[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshOrderBookCode, body |-> LaidMdIncrementalRefreshOrderBook[1].value]],
         sent  |-> <<104, 0>> \o Placed(3, 2) \o <<47, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshOrderBook[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeSummaryCode, body |-> LaidMdIncrementalRefreshTradeSummary[1].value]],
         sent  |-> <<128, 0>> \o Placed(3, 2) \o <<48, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshTradeSummary[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshDailyStatisticsCode, body |-> LaidMdIncrementalRefreshDailyStatistics[1].value]],
         sent  |-> <<88, 0>> \o Placed(3, 2) \o <<49, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshDailyStatistics[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshLimitsBandingCode, body |-> LaidMdIncrementalRefreshLimitsBanding[1].value]],
         sent  |-> <<88, 0>> \o Placed(3, 2) \o <<50, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshLimitsBanding[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshSessionStatisticsCode, body |-> LaidMdIncrementalRefreshSessionStatistics[1].value]],
         sent  |-> <<72, 0>> \o Placed(3, 2) \o <<51, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshSessionStatistics[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotFullRefreshCode, body |-> LaidSnapshotFullRefresh[1].value]],
         sent  |-> <<116, 0>> \o Placed(3, 2) \o <<52, 0, 1, 0>> \o Placed(9, 2) \o LaidSnapshotFullRefresh[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotFullRefreshOrderBookCode, body |-> LaidSnapshotFullRefreshOrderBook[1].value]],
         sent  |-> <<99, 0>> \o Placed(3, 2) \o <<53, 0, 1, 0>> \o Placed(9, 2) \o LaidSnapshotFullRefreshOrderBook[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionFutureCode, body |-> LaidMdInstrumentDefinitionFuture[1].value]],
         sent  |-> <<34, 1>> \o Placed(3, 2) \o <<54, 0, 1, 0>> \o Placed(9, 2) \o LaidMdInstrumentDefinitionFuture[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionOptionCode, body |-> LaidMdInstrumentDefinitionOption[1].value]],
         sent  |-> <<133, 1>> \o Placed(3, 2) \o <<55, 0, 1, 0>> \o Placed(9, 2) \o LaidMdInstrumentDefinitionOption[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionSpreadCode, body |-> LaidMdInstrumentDefinitionSpread[1].value]],
         sent  |-> <<104, 1>> \o Placed(3, 2) \o <<56, 0, 1, 0>> \o Placed(9, 2) \o LaidMdInstrumentDefinitionSpread[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionFixedIncomeCode, body |-> LaidMdInstrumentDefinitionFixedIncome[1].value]],
         sent  |-> <<148, 1>> \o Placed(3, 2) \o <<57, 0, 1, 0>> \o Placed(9, 2) \o LaidMdInstrumentDefinitionFixedIncome[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionRepoCode, body |-> LaidMdInstrumentDefinitionRepo[1].value]],
         sent  |-> <<171, 2>> \o Placed(3, 2) \o <<58, 0, 1, 0>> \o Placed(9, 2) \o LaidMdInstrumentDefinitionRepo[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotRefreshTopOrdersCode, body |-> LaidSnapshotRefreshTopOrders[1].value]],
         sent  |-> <<84, 0>> \o Placed(3, 2) \o <<59, 0, 1, 0>> \o Placed(9, 2) \o LaidSnapshotRefreshTopOrders[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityStatusWorkupCode, body |-> LaidSecurityStatusWorkup[1].value]],
         sent  |-> <<63, 0>> \o Placed(3, 2) \o <<60, 0, 1, 0>> \o Placed(9, 2) \o LaidSecurityStatusWorkup[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotFullRefreshTcpCode, body |-> LaidSnapshotFullRefreshTcp[1].value]],
         sent  |-> <<102, 0>> \o Placed(3, 2) \o <<61, 0, 1, 0>> \o Placed(9, 2) \o LaidSnapshotFullRefreshTcp[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CollateralMarketValueCode, body |-> LaidCollateralMarketValue[1].value]],
         sent  |-> <<104, 0>> \o Placed(3, 2) \o <<62, 0, 1, 0>> \o Placed(9, 2) \o LaidCollateralMarketValue[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionFxCode, body |-> LaidMdInstrumentDefinitionFx[1].value]],
         sent  |-> <<194, 1>> \o Placed(3, 2) \o <<63, 0, 1, 0>> \o Placed(9, 2) \o LaidMdInstrumentDefinitionFx[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshBookLongQtyCode, body |-> LaidMdIncrementalRefreshBookLongQty[1].value]],
         sent  |-> <<144, 0>> \o Placed(3, 2) \o <<64, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshBookLongQty[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeSummaryLongQtyCode, body |-> LaidMdIncrementalRefreshTradeSummaryLongQty[1].value]],
         sent  |-> <<144, 0>> \o Placed(3, 2) \o <<65, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshTradeSummaryLongQty[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshVolumeLongQtyCode, body |-> LaidMdIncrementalRefreshVolumeLongQty[1].value]],
         sent  |-> <<72, 0>> \o Placed(3, 2) \o <<66, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshVolumeLongQty[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshSessionStatisticsLongQtyCode, body |-> LaidMdIncrementalRefreshSessionStatisticsLongQty[1].value]],
         sent  |-> <<88, 0>> \o Placed(3, 2) \o <<67, 0, 1, 0>> \o Placed(9, 2) \o LaidMdIncrementalRefreshSessionStatisticsLongQty[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotFullRefreshTcpLongQtyCode, body |-> LaidSnapshotFullRefreshTcpLongQty[1].value]],
         sent  |-> <<96, 0>> \o Placed(3, 2) \o <<68, 0, 1, 0>> \o Placed(9, 2) \o LaidSnapshotFullRefreshTcpLongQty[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotFullRefreshLongQtyCode, body |-> LaidSnapshotFullRefreshLongQty[1].value]],
         sent  |-> <<118, 0>> \o Placed(3, 2) \o <<69, 0, 1, 0>> \o Placed(9, 2) \o LaidSnapshotFullRefreshLongQty[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NegotiateCode, body |-> LaidNegotiate[1].value]],
         sent  |-> <<88, 0>> \o Placed(3, 2) \o <<200, 0, 2, 0>> \o Placed(9, 2) \o LaidNegotiate[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NegotiationRejectCode, body |-> LaidNegotiationReject[1].value]],
         sent  |-> <<80, 0>> \o Placed(3, 2) \o <<201, 0, 2, 0>> \o Placed(9, 2) \o LaidNegotiationReject[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NegotiationResponseCode, body |-> LaidNegotiationResponse[1].value]],
         sent  |-> <<32, 0>> \o Placed(3, 2) \o <<202, 0, 2, 0>> \o Placed(9, 2) \o LaidNegotiationResponse[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TerminateCode, body |-> LaidTerminate[1].value]],
         sent  |-> <<80, 0>> \o Placed(3, 2) \o <<203, 0, 2, 0>> \o Placed(9, 2) \o LaidTerminate[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataRequestCode, body |-> LaidMarketDataRequest[1].value]],
         sent  |-> <<41, 0>> \o Placed(3, 2) \o <<205, 0, 2, 0>> \o Placed(9, 2) \o LaidMarketDataRequest[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RequestAckCode, body |-> LaidRequestAck[1].value]],
         sent  |-> <<42, 0>> \o Placed(3, 2) \o <<206, 0, 2, 0>> \o Placed(9, 2) \o LaidRequestAck[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RequestRejectCode, body |-> LaidRequestReject[1].value]],
         sent  |-> <<115, 0>> \o Placed(3, 2) \o <<207, 0, 2, 0>> \o Placed(9, 2) \o LaidRequestReject[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityListRequestCode, body |-> LaidSecurityListRequest[1].value]],
         sent  |-> <<41, 0>> \o Placed(3, 2) \o <<208, 0, 2, 0>> \o Placed(9, 2) \o LaidSecurityListRequest[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityStatusRequestCode, body |-> LaidSecurityStatusRequest[1].value]],
         sent  |-> <<41, 0>> \o Placed(3, 2) \o <<209, 0, 2, 0>> \o Placed(9, 2) \o LaidSecurityStatusRequest[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SubscriberHeartbeatCode, body |-> [empty |-> 0]]],
         sent  |-> <<10, 0>> \o Placed(3, 2) \o <<210, 0, 2, 0>> \o Placed(9, 2) ] >>

(* Mdp3 Message writes every byte where the model places it, and reads it from there *)
LayoutMdp3Message ==
    \A at \in DOMAIN LaidMdp3Message :
        LET laid == LaidMdp3Message[at]
            read == DecodeMdp3Message(laid.sent)
        IN  /\ EncodeMdp3Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Udp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUdpPacket ==
    << [ value |-> [ binaryPacketHeader |-> LaidBinaryPacketHeader[1].value,
                     mdp3Message        |-> <<LaidMdp3Message[1].value, LaidMdp3Message[2].value>> ],
         sent  |-> LaidBinaryPacketHeader[1].sent \o LaidMdp3Message[1].sent \o LaidMdp3Message[2].sent ] >>

(* Udp Packet writes every byte where the model places it, and reads it from there *)
LayoutUdpPacket ==
    \A at \in DOMAIN LaidUdpPacket :
        LET laid == LaidUdpPacket[at]
            read == DecodeUdpPacket(laid.sent)
        IN  /\ EncodeUdpPacket(laid.value) = laid.sent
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

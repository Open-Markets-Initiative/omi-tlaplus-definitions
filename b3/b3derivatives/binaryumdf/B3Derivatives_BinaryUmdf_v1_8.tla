------------------- MODULE B3Derivatives_BinaryUmdf_v1_8 -------------------
(***************************************************************************)
(* Brasil, Bolsa, Balcão Binary Unified Market Data Feed v1.8              *)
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
(* Packet Header: 16 bytes                                                 *)
(***************************************************************************)

PacketHeader ==
    [ channelId       : Sample(1),
      packetReserved  : Sample(1),
      sequenceVersion : Sample(2),
      sequenceNumber  : Sample(4),
      sendingTime     : Sample(8) ]

EncodePacketHeader(message) ==
    message.channelId
        \o message.packetReserved
        \o message.sequenceVersion
        \o message.sequenceNumber
        \o message.sendingTime

DecodePacketHeader(bytes) ==
    LET channelId == ReadBytes(bytes, 1) IN IF ~channelId.ok THEN Fail ELSE
    LET packetReserved == ReadBytes(channelId.rest, 1) IN IF ~packetReserved.ok THEN Fail ELSE
    LET sequenceVersion == ReadBytes(packetReserved.rest, 2) IN IF ~sequenceVersion.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(sequenceVersion.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(sequenceNumber.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ channelId       |-> channelId.value,
         packetReserved  |-> packetReserved.value,
         sequenceVersion |-> sequenceVersion.value,
         sequenceNumber  |-> sequenceNumber.value,
         sendingTime     |-> sendingTime.value ], sendingTime.rest)

ZeroPacketHeader ==
    [ channelId       |-> [i \in 1 .. 1 |-> 0],
      packetReserved  |-> [i \in 1 .. 1 |-> 0],
      sequenceVersion |-> [i \in 1 .. 2 |-> 0],
      sequenceNumber  |-> [i \in 1 .. 4 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0] ]

(* Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedPacketHeader ==
    { ZeroPacketHeader }
        \cup { [ZeroPacketHeader EXCEPT !.channelId = one] : one \in Sample(1) }
        \cup { [ZeroPacketHeader EXCEPT !.packetReserved = one] : one \in Sample(1) }
        \cup { [ZeroPacketHeader EXCEPT !.sequenceVersion = one] : one \in Sample(2) }
        \cup { [ZeroPacketHeader EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Sequence Message: 4 bytes                                               *)
(***************************************************************************)

SequenceMessage ==
    [ nextSeqNo : Sample(4) ]

EncodeSequenceMessage(message) ==
    message.nextSeqNo

DecodeSequenceMessage(bytes) ==
    LET nextSeqNo == ReadBytes(bytes, 4) IN IF ~nextSeqNo.ok THEN Fail ELSE
    Ok([ nextSeqNo |-> nextSeqNo.value ], nextSeqNo.rest)

ZeroSequenceMessage ==
    [ nextSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceMessage ==
    { ZeroSequenceMessage }
        \cup { [ZeroSequenceMessage EXCEPT !.nextSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Empty Book Message: 20 bytes                                            *)
(***************************************************************************)

EmptyBookMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      offset9Padding3     : Sample(3),
      mdEntryTimestamp    : Sample(8) ]

EncodeEmptyBookMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.offset9Padding3
        \o message.mdEntryTimestamp

DecodeEmptyBookMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET offset9Padding3 == ReadBytes(matchEventIndicator.rest, 3) IN IF ~offset9Padding3.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(offset9Padding3.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         offset9Padding3     |-> offset9Padding3.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value ], mdEntryTimestamp.rest)

ZeroEmptyBookMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      offset9Padding3     |-> [i \in 1 .. 3 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0] ]

(* Empty Book Message at zero, then each field in turn at the values it is checked at *)
CheckedEmptyBookMessage ==
    { ZeroEmptyBookMessage }
        \cup { [ZeroEmptyBookMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroEmptyBookMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEmptyBookMessage EXCEPT !.offset9Padding3 = one] : one \in Sample(3) }
        \cup { [ZeroEmptyBookMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Channel Reset Message: 12 bytes                                         *)
(***************************************************************************)

ChannelResetMessage ==
    [ matchEventIndicator : Sample(1),
      offset1Padding3     : Sample(3),
      mdEntryTimestamp    : Sample(8) ]

EncodeChannelResetMessage(message) ==
    message.matchEventIndicator
        \o message.offset1Padding3
        \o message.mdEntryTimestamp

DecodeChannelResetMessage(bytes) ==
    LET matchEventIndicator == ReadBytes(bytes, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET offset1Padding3 == ReadBytes(matchEventIndicator.rest, 3) IN IF ~offset1Padding3.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(offset1Padding3.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    Ok([ matchEventIndicator |-> matchEventIndicator.value,
         offset1Padding3     |-> offset1Padding3.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value ], mdEntryTimestamp.rest)

ZeroChannelResetMessage ==
    [ matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      offset1Padding3     |-> [i \in 1 .. 3 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0] ]

(* Channel Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedChannelResetMessage ==
    { ZeroChannelResetMessage }
        \cup { [ZeroChannelResetMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroChannelResetMessage EXCEPT !.offset1Padding3 = one] : one \in Sample(3) }
        \cup { [ZeroChannelResetMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Security Status Message: 36 bytes                                       *)
(***************************************************************************)

SecurityStatusMessage ==
    [ securityId            : Sample(8),
      matchEventIndicator   : Sample(1),
      tradingSessionId      : Sample(1),
      securityTradingStatus : Sample(1),
      securityTradingEvent  : Sample(1),
      tradeDate             : Sample(2),
      offset14Padding2      : Sample(2),
      tradSesOpenTime       : Sample(8),
      transactTime          : Sample(8),
      rptSeq                : Sample(4) ]

EncodeSecurityStatusMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.tradingSessionId
        \o message.securityTradingStatus
        \o message.securityTradingEvent
        \o message.tradeDate
        \o message.offset14Padding2
        \o message.tradSesOpenTime
        \o message.transactTime
        \o message.rptSeq

DecodeSecurityStatusMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchEventIndicator.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(tradingSessionId.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET securityTradingEvent == ReadBytes(securityTradingStatus.rest, 1) IN IF ~securityTradingEvent.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(securityTradingEvent.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET offset14Padding2 == ReadBytes(tradeDate.rest, 2) IN IF ~offset14Padding2.ok THEN Fail ELSE
    LET tradSesOpenTime == ReadBytes(offset14Padding2.rest, 8) IN IF ~tradSesOpenTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(tradSesOpenTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(transactTime.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId            |-> securityId.value,
         matchEventIndicator   |-> matchEventIndicator.value,
         tradingSessionId      |-> tradingSessionId.value,
         securityTradingStatus |-> securityTradingStatus.value,
         securityTradingEvent  |-> securityTradingEvent.value,
         tradeDate             |-> tradeDate.value,
         offset14Padding2      |-> offset14Padding2.value,
         tradSesOpenTime       |-> tradSesOpenTime.value,
         transactTime          |-> transactTime.value,
         rptSeq                |-> rptSeq.value ], rptSeq.rest)

ZeroSecurityStatusMessage ==
    [ securityId            |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator   |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId      |-> [i \in 1 .. 1 |-> 0],
      securityTradingStatus |-> [i \in 1 .. 1 |-> 0],
      securityTradingEvent  |-> [i \in 1 .. 1 |-> 0],
      tradeDate             |-> [i \in 1 .. 2 |-> 0],
      offset14Padding2      |-> [i \in 1 .. 2 |-> 0],
      tradSesOpenTime       |-> [i \in 1 .. 8 |-> 0],
      transactTime          |-> [i \in 1 .. 8 |-> 0],
      rptSeq                |-> [i \in 1 .. 4 |-> 0] ]

(* Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusMessage ==
    { ZeroSecurityStatusMessage }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityTradingEvent = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.offset14Padding2 = one] : one \in Sample(2) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.tradSesOpenTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Security Group Phase Message: 32 bytes                                  *)
(***************************************************************************)

SecurityGroupPhaseMessage ==
    [ securityGroup        : Sample(3),
      offset3Padding5      : Sample(5),
      matchEventIndicator  : Sample(1),
      tradingSessionId     : Sample(1),
      tradingSessionSubId  : Sample(1),
      securityTradingEvent : Sample(1),
      tradeDate            : Sample(2),
      offset14Padding2     : Sample(2),
      tradSesOpenTime      : Sample(8),
      transactTime         : Sample(8) ]

EncodeSecurityGroupPhaseMessage(message) ==
    message.securityGroup
        \o message.offset3Padding5
        \o message.matchEventIndicator
        \o message.tradingSessionId
        \o message.tradingSessionSubId
        \o message.securityTradingEvent
        \o message.tradeDate
        \o message.offset14Padding2
        \o message.tradSesOpenTime
        \o message.transactTime

DecodeSecurityGroupPhaseMessage(bytes) ==
    LET securityGroup == ReadBytes(bytes, 3) IN IF ~securityGroup.ok THEN Fail ELSE
    LET offset3Padding5 == ReadBytes(securityGroup.rest, 5) IN IF ~offset3Padding5.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(offset3Padding5.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchEventIndicator.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradingSessionSubId == ReadBytes(tradingSessionId.rest, 1) IN IF ~tradingSessionSubId.ok THEN Fail ELSE
    LET securityTradingEvent == ReadBytes(tradingSessionSubId.rest, 1) IN IF ~securityTradingEvent.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(securityTradingEvent.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET offset14Padding2 == ReadBytes(tradeDate.rest, 2) IN IF ~offset14Padding2.ok THEN Fail ELSE
    LET tradSesOpenTime == ReadBytes(offset14Padding2.rest, 8) IN IF ~tradSesOpenTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(tradSesOpenTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    Ok([ securityGroup        |-> securityGroup.value,
         offset3Padding5      |-> offset3Padding5.value,
         matchEventIndicator  |-> matchEventIndicator.value,
         tradingSessionId     |-> tradingSessionId.value,
         tradingSessionSubId  |-> tradingSessionSubId.value,
         securityTradingEvent |-> securityTradingEvent.value,
         tradeDate            |-> tradeDate.value,
         offset14Padding2     |-> offset14Padding2.value,
         tradSesOpenTime      |-> tradSesOpenTime.value,
         transactTime         |-> transactTime.value ], transactTime.rest)

ZeroSecurityGroupPhaseMessage ==
    [ securityGroup        |-> [i \in 1 .. 3 |-> 0],
      offset3Padding5      |-> [i \in 1 .. 5 |-> 0],
      matchEventIndicator  |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId     |-> [i \in 1 .. 1 |-> 0],
      tradingSessionSubId  |-> [i \in 1 .. 1 |-> 0],
      securityTradingEvent |-> [i \in 1 .. 1 |-> 0],
      tradeDate            |-> [i \in 1 .. 2 |-> 0],
      offset14Padding2     |-> [i \in 1 .. 2 |-> 0],
      tradSesOpenTime      |-> [i \in 1 .. 8 |-> 0],
      transactTime         |-> [i \in 1 .. 8 |-> 0] ]

(* Security Group Phase Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityGroupPhaseMessage ==
    { ZeroSecurityGroupPhaseMessage }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.securityGroup = one] : one \in Sample(3) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.offset3Padding5 = one] : one \in Sample(5) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.tradingSessionSubId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.securityTradingEvent = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.offset14Padding2 = one] : one \in Sample(2) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.tradSesOpenTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityGroupPhaseMessage EXCEPT !.transactTime = one] : one \in Sample(8) }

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
(* Contract Settl Month: 5 bytes                                           *)
(***************************************************************************)

ContractSettlMonth ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeContractSettlMonth(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeContractSettlMonth(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroContractSettlMonth ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Contract Settl Month at zero, then each field in turn at the values it is checked at *)
CheckedContractSettlMonth ==
    { ZeroContractSettlMonth }
        \cup { [ZeroContractSettlMonth EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroContractSettlMonth EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroContractSettlMonth EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroContractSettlMonth EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Deprecated Underlyings Group: 44 bytes                                  *)
(***************************************************************************)

DeprecatedUnderlyingsGroup ==
    [ underlyingSecurityId : Sample(8),
      indexPct             : Sample(8),
      indexTheoreticalQty  : Sample(8),
      underlyingSymbol     : Sample(20) ]

EncodeDeprecatedUnderlyingsGroup(message) ==
    message.underlyingSecurityId
        \o message.indexPct
        \o message.indexTheoreticalQty
        \o message.underlyingSymbol

DecodeDeprecatedUnderlyingsGroup(bytes) ==
    LET underlyingSecurityId == ReadBytes(bytes, 8) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET indexPct == ReadBytes(underlyingSecurityId.rest, 8) IN IF ~indexPct.ok THEN Fail ELSE
    LET indexTheoreticalQty == ReadBytes(indexPct.rest, 8) IN IF ~indexTheoreticalQty.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(indexTheoreticalQty.rest, 20) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    Ok([ underlyingSecurityId |-> underlyingSecurityId.value,
         indexPct             |-> indexPct.value,
         indexTheoreticalQty  |-> indexTheoreticalQty.value,
         underlyingSymbol     |-> underlyingSymbol.value ], underlyingSymbol.rest)

ZeroDeprecatedUnderlyingsGroup ==
    [ underlyingSecurityId |-> [i \in 1 .. 8 |-> 0],
      indexPct             |-> [i \in 1 .. 8 |-> 0],
      indexTheoreticalQty  |-> [i \in 1 .. 8 |-> 0],
      underlyingSymbol     |-> [i \in 1 .. 20 |-> 0] ]

(* Deprecated Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedDeprecatedUnderlyingsGroup ==
    { ZeroDeprecatedUnderlyingsGroup }
        \cup { [ZeroDeprecatedUnderlyingsGroup EXCEPT !.underlyingSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedUnderlyingsGroup EXCEPT !.indexPct = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedUnderlyingsGroup EXCEPT !.indexTheoreticalQty = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedUnderlyingsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(20) }

(* A run of Deprecated Underlyings Group, written one after another *)
RECURSIVE EncodeDeprecatedUnderlyingsGroupList(_)
EncodeDeprecatedUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDeprecatedUnderlyingsGroup(Head(messages)) \o EncodeDeprecatedUnderlyingsGroupList(Tail(messages))

(* As many Deprecated Underlyings Group as the field that counts them says *)
RECURSIVE ReadDeprecatedUnderlyingsGroupList(_, _)
ReadDeprecatedUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeDeprecatedUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDeprecatedUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Deprecated Underlyings Group of each kind, for the lists that carry them *)
OneDeprecatedUnderlyingsGroup == { ZeroDeprecatedUnderlyingsGroup }

(***************************************************************************)
(* Deprecated Underlyings Groups                                           *)
(***************************************************************************)

DeprecatedUnderlyingsGroups ==
    [ blockLength                : Sample(2),
      deprecatedUnderlyingsGroup : SampleLists(OneDeprecatedUnderlyingsGroup) ]

EncodeDeprecatedUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.deprecatedUnderlyingsGroup), 1)
        \o EncodeDeprecatedUnderlyingsGroupList(message.deprecatedUnderlyingsGroup)

DecodeDeprecatedUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET deprecatedUnderlyingsGroup == ReadDeprecatedUnderlyingsGroupList(numInGroup.rest, numInGroup.value) IN IF ~deprecatedUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength                |-> blockLength.value,
         deprecatedUnderlyingsGroup |-> deprecatedUnderlyingsGroup.value ], deprecatedUnderlyingsGroup.rest)

ZeroDeprecatedUnderlyingsGroups ==
    [ blockLength                |-> [i \in 1 .. 2 |-> 0],
      deprecatedUnderlyingsGroup |-> << >> ]

(* Deprecated Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedDeprecatedUnderlyingsGroups ==
    { ZeroDeprecatedUnderlyingsGroups }
        \cup { [ZeroDeprecatedUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroDeprecatedUnderlyingsGroups EXCEPT !.deprecatedUnderlyingsGroup = one] : one \in SampleLists(OneDeprecatedUnderlyingsGroup) }

(***************************************************************************)
(* Legs Group: 38 bytes                                                    *)
(***************************************************************************)

LegsGroup ==
    [ legSecurityId   : Sample(8),
      legRatioQty     : Sample(8),
      legSecurityType : Sample(1),
      legSide         : Sample(1),
      legSymbol       : Sample(20) ]

EncodeLegsGroup(message) ==
    message.legSecurityId
        \o message.legRatioQty
        \o message.legSecurityType
        \o message.legSide
        \o message.legSymbol

DecodeLegsGroup(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSecurityId.rest, 8) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legRatioQty.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legSide == ReadBytes(legSecurityType.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legSide.rest, 20) IN IF ~legSymbol.ok THEN Fail ELSE
    Ok([ legSecurityId   |-> legSecurityId.value,
         legRatioQty     |-> legRatioQty.value,
         legSecurityType |-> legSecurityType.value,
         legSide         |-> legSide.value,
         legSymbol       |-> legSymbol.value ], legSymbol.rest)

ZeroLegsGroup ==
    [ legSecurityId   |-> [i \in 1 .. 8 |-> 0],
      legRatioQty     |-> [i \in 1 .. 8 |-> 0],
      legSecurityType |-> [i \in 1 .. 1 |-> 0],
      legSide         |-> [i \in 1 .. 1 |-> 0],
      legSymbol       |-> [i \in 1 .. 20 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup ==
    { ZeroLegsGroup }
        \cup { [ZeroLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup EXCEPT !.legRatioQty = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroLegsGroup EXCEPT !.legSymbol = one] : one \in Sample(20) }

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
(* Instr Attribs Group: 2 bytes                                            *)
(***************************************************************************)

InstrAttribsGroup ==
    [ instrAttribType  : Sample(1),
      instrAttribValue : Sample(1) ]

EncodeInstrAttribsGroup(message) ==
    message.instrAttribType
        \o message.instrAttribValue

DecodeInstrAttribsGroup(bytes) ==
    LET instrAttribType == ReadBytes(bytes, 1) IN IF ~instrAttribType.ok THEN Fail ELSE
    LET instrAttribValue == ReadBytes(instrAttribType.rest, 1) IN IF ~instrAttribValue.ok THEN Fail ELSE
    Ok([ instrAttribType  |-> instrAttribType.value,
         instrAttribValue |-> instrAttribValue.value ], instrAttribValue.rest)

ZeroInstrAttribsGroup ==
    [ instrAttribType  |-> [i \in 1 .. 1 |-> 0],
      instrAttribValue |-> [i \in 1 .. 1 |-> 0] ]

(* Instr Attribs Group at zero, then each field in turn at the values it is checked at *)
CheckedInstrAttribsGroup ==
    { ZeroInstrAttribsGroup }
        \cup { [ZeroInstrAttribsGroup EXCEPT !.instrAttribType = one] : one \in Sample(1) }
        \cup { [ZeroInstrAttribsGroup EXCEPT !.instrAttribValue = one] : one \in Sample(1) }

(* A run of Instr Attribs Group, written one after another *)
RECURSIVE EncodeInstrAttribsGroupList(_)
EncodeInstrAttribsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrAttribsGroup(Head(messages)) \o EncodeInstrAttribsGroupList(Tail(messages))

(* As many Instr Attribs Group as the field that counts them says *)
RECURSIVE ReadInstrAttribsGroupList(_, _)
ReadInstrAttribsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrAttribsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrAttribsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instr Attribs Group of each kind, for the lists that carry them *)
OneInstrAttribsGroup == { ZeroInstrAttribsGroup }

(***************************************************************************)
(* Instr Attribs Groups                                                    *)
(***************************************************************************)

InstrAttribsGroups ==
    [ blockLength       : Sample(2),
      instrAttribsGroup : SampleLists(OneInstrAttribsGroup) ]

EncodeInstrAttribsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instrAttribsGroup), 1)
        \o EncodeInstrAttribsGroupList(message.instrAttribsGroup)

DecodeInstrAttribsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instrAttribsGroup == ReadInstrAttribsGroupList(numInGroup.rest, numInGroup.value) IN IF ~instrAttribsGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         instrAttribsGroup |-> instrAttribsGroup.value ], instrAttribsGroup.rest)

ZeroInstrAttribsGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      instrAttribsGroup |-> << >> ]

(* Instr Attribs Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstrAttribsGroups ==
    { ZeroInstrAttribsGroups }
        \cup { [ZeroInstrAttribsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstrAttribsGroups EXCEPT !.instrAttribsGroup = one] : one \in SampleLists(OneInstrAttribsGroup) }

(***************************************************************************)
(* Security Desc                                                           *)
(***************************************************************************)

SecurityDesc ==
    [ securityDescData : SampleBytes ]

EncodeSecurityDesc(message) ==
    EncodeUIntBE(Len(message.securityDescData), 1)
        \o message.securityDescData

DecodeSecurityDesc(bytes) ==
    LET securityDescLength == ReadUIntBE(bytes, 1) IN IF ~securityDescLength.ok THEN Fail ELSE
    LET securityDescData == ReadBytes(securityDescLength.rest, securityDescLength.value) IN IF ~securityDescData.ok THEN Fail ELSE
    Ok([ securityDescData |-> securityDescData.value ], securityDescData.rest)

ZeroSecurityDesc ==
    [ securityDescData |-> << >> ]

(* Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDesc ==
    { ZeroSecurityDesc }
        \cup { [ZeroSecurityDesc EXCEPT !.securityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Deprecated Security Definition Message                                  *)
(***************************************************************************)

DeprecatedSecurityDefinitionMessage ==
    [ securityId                  : Sample(8),
      securityExchange            : Sample(4),
      securityIdSource            : Sample(1),
      securityGroup               : Sample(3),
      symbol                      : Sample(20),
      securityUpdateAction        : Sample(1),
      securityType                : Sample(1),
      securitySubType             : Sample(2),
      totNoRelatedSym             : Sample(4),
      minPriceIncrementLegacy     : Sample(8),
      strikePrice                 : Sample(8),
      contractMultiplier          : Sample(8),
      priceDivisor                : Sample(8),
      securityValidityTimestamp   : Sample(8),
      noSharesIssued              : Sample(8),
      clearingHouseId             : Sample(8),
      minOrderQty                 : Sample(8),
      maxOrderQty                 : Sample(8),
      minLotSize                  : Sample(8),
      minTradeVol                 : Sample(8),
      corporateActionEventId      : Sample(4),
      issueDate                   : Sample(4),
      maturityDate                : Sample(4),
      countryOfIssue              : Sample(2),
      startDate                   : Sample(4),
      endDate                     : Sample(4),
      settlType                   : Sample(2),
      settlDate                   : Sample(4),
      datedDate                   : Sample(4),
      isinNumber                  : Sample(12),
      asset                       : Sample(6),
      cfiCode                     : Sample(6),
      maturityMonthYear           : MaturityMonthYear,
      contractSettlMonth          : ContractSettlMonth,
      currency                    : Sample(3),
      strikeCurrency              : Sample(3),
      settlCurrency               : Sample(3),
      securityStrategyType        : Sample(3),
      lotType                     : Sample(1),
      tickSizeDenominator         : Sample(1),
      product                     : Sample(1),
      exerciseStyle               : Sample(1),
      putOrCall                   : Sample(1),
      priceTypeOptional           : Sample(1),
      marketSegmentId             : Sample(1),
      governanceIndicator         : Sample(1),
      securityMatchType           : Sample(1),
      lastFragment                : Sample(1),
      multiLegModel               : Sample(1),
      multiLegPriceMethod         : Sample(1),
      minCrossQty                 : Sample(8),
      deprecatedUnderlyingsGroups : DeprecatedUnderlyingsGroups,
      legsGroups                  : LegsGroups,
      instrAttribsGroups          : InstrAttribsGroups,
      securityDesc                : SecurityDesc ]

EncodeDeprecatedSecurityDefinitionMessage(message) ==
    message.securityId
        \o message.securityExchange
        \o message.securityIdSource
        \o message.securityGroup
        \o message.symbol
        \o message.securityUpdateAction
        \o message.securityType
        \o message.securitySubType
        \o message.totNoRelatedSym
        \o message.minPriceIncrementLegacy
        \o message.strikePrice
        \o message.contractMultiplier
        \o message.priceDivisor
        \o message.securityValidityTimestamp
        \o message.noSharesIssued
        \o message.clearingHouseId
        \o message.minOrderQty
        \o message.maxOrderQty
        \o message.minLotSize
        \o message.minTradeVol
        \o message.corporateActionEventId
        \o message.issueDate
        \o message.maturityDate
        \o message.countryOfIssue
        \o message.startDate
        \o message.endDate
        \o message.settlType
        \o message.settlDate
        \o message.datedDate
        \o message.isinNumber
        \o message.asset
        \o message.cfiCode
        \o EncodeMaturityMonthYear(message.maturityMonthYear)
        \o EncodeContractSettlMonth(message.contractSettlMonth)
        \o message.currency
        \o message.strikeCurrency
        \o message.settlCurrency
        \o message.securityStrategyType
        \o message.lotType
        \o message.tickSizeDenominator
        \o message.product
        \o message.exerciseStyle
        \o message.putOrCall
        \o message.priceTypeOptional
        \o message.marketSegmentId
        \o message.governanceIndicator
        \o message.securityMatchType
        \o message.lastFragment
        \o message.multiLegModel
        \o message.multiLegPriceMethod
        \o message.minCrossQty
        \o EncodeDeprecatedUnderlyingsGroups(message.deprecatedUnderlyingsGroups)
        \o EncodeLegsGroups(message.legsGroups)
        \o EncodeInstrAttribsGroups(message.instrAttribsGroups)
        \o EncodeSecurityDesc(message.securityDesc)

DecodeDeprecatedSecurityDefinitionMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(securityId.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityIdSource == ReadBytes(securityExchange.rest, 1) IN IF ~securityIdSource.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityIdSource.rest, 3) IN IF ~securityGroup.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityGroup.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(symbol.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityUpdateAction.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(securityType.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET totNoRelatedSym == ReadBytes(securitySubType.rest, 4) IN IF ~totNoRelatedSym.ok THEN Fail ELSE
    LET minPriceIncrementLegacy == ReadBytes(totNoRelatedSym.rest, 8) IN IF ~minPriceIncrementLegacy.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(minPriceIncrementLegacy.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(strikePrice.rest, 8) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET priceDivisor == ReadBytes(contractMultiplier.rest, 8) IN IF ~priceDivisor.ok THEN Fail ELSE
    LET securityValidityTimestamp == ReadBytes(priceDivisor.rest, 8) IN IF ~securityValidityTimestamp.ok THEN Fail ELSE
    LET noSharesIssued == ReadBytes(securityValidityTimestamp.rest, 8) IN IF ~noSharesIssued.ok THEN Fail ELSE
    LET clearingHouseId == ReadBytes(noSharesIssued.rest, 8) IN IF ~clearingHouseId.ok THEN Fail ELSE
    LET minOrderQty == ReadBytes(clearingHouseId.rest, 8) IN IF ~minOrderQty.ok THEN Fail ELSE
    LET maxOrderQty == ReadBytes(minOrderQty.rest, 8) IN IF ~maxOrderQty.ok THEN Fail ELSE
    LET minLotSize == ReadBytes(maxOrderQty.rest, 8) IN IF ~minLotSize.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(minLotSize.rest, 8) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET corporateActionEventId == ReadBytes(minTradeVol.rest, 4) IN IF ~corporateActionEventId.ok THEN Fail ELSE
    LET issueDate == ReadBytes(corporateActionEventId.rest, 4) IN IF ~issueDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(issueDate.rest, 4) IN IF ~maturityDate.ok THEN Fail ELSE
    LET countryOfIssue == ReadBytes(maturityDate.rest, 2) IN IF ~countryOfIssue.ok THEN Fail ELSE
    LET startDate == ReadBytes(countryOfIssue.rest, 4) IN IF ~startDate.ok THEN Fail ELSE
    LET endDate == ReadBytes(startDate.rest, 4) IN IF ~endDate.ok THEN Fail ELSE
    LET settlType == ReadBytes(endDate.rest, 2) IN IF ~settlType.ok THEN Fail ELSE
    LET settlDate == ReadBytes(settlType.rest, 4) IN IF ~settlDate.ok THEN Fail ELSE
    LET datedDate == ReadBytes(settlDate.rest, 4) IN IF ~datedDate.ok THEN Fail ELSE
    LET isinNumber == ReadBytes(datedDate.rest, 12) IN IF ~isinNumber.ok THEN Fail ELSE
    LET asset == ReadBytes(isinNumber.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(asset.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear(cfiCode.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET contractSettlMonth == DecodeContractSettlMonth(maturityMonthYear.rest) IN IF ~contractSettlMonth.ok THEN Fail ELSE
    LET currency == ReadBytes(contractSettlMonth.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET strikeCurrency == ReadBytes(currency.rest, 3) IN IF ~strikeCurrency.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(strikeCurrency.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET securityStrategyType == ReadBytes(settlCurrency.rest, 3) IN IF ~securityStrategyType.ok THEN Fail ELSE
    LET lotType == ReadBytes(securityStrategyType.rest, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET tickSizeDenominator == ReadBytes(lotType.rest, 1) IN IF ~tickSizeDenominator.ok THEN Fail ELSE
    LET product == ReadBytes(tickSizeDenominator.rest, 1) IN IF ~product.ok THEN Fail ELSE
    LET exerciseStyle == ReadBytes(product.rest, 1) IN IF ~exerciseStyle.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(exerciseStyle.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET priceTypeOptional == ReadBytes(putOrCall.rest, 1) IN IF ~priceTypeOptional.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(priceTypeOptional.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET governanceIndicator == ReadBytes(marketSegmentId.rest, 1) IN IF ~governanceIndicator.ok THEN Fail ELSE
    LET securityMatchType == ReadBytes(governanceIndicator.rest, 1) IN IF ~securityMatchType.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(securityMatchType.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET multiLegModel == ReadBytes(lastFragment.rest, 1) IN IF ~multiLegModel.ok THEN Fail ELSE
    LET multiLegPriceMethod == ReadBytes(multiLegModel.rest, 1) IN IF ~multiLegPriceMethod.ok THEN Fail ELSE
    LET minCrossQty == ReadBytes(multiLegPriceMethod.rest, 8) IN IF ~minCrossQty.ok THEN Fail ELSE
    LET deprecatedUnderlyingsGroups == DecodeDeprecatedUnderlyingsGroups(minCrossQty.rest) IN IF ~deprecatedUnderlyingsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups(deprecatedUnderlyingsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    LET instrAttribsGroups == DecodeInstrAttribsGroups(legsGroups.rest) IN IF ~instrAttribsGroups.ok THEN Fail ELSE
    LET securityDesc == DecodeSecurityDesc(instrAttribsGroups.rest) IN IF ~securityDesc.ok THEN Fail ELSE
    Ok([ securityId                  |-> securityId.value,
         securityExchange            |-> securityExchange.value,
         securityIdSource            |-> securityIdSource.value,
         securityGroup               |-> securityGroup.value,
         symbol                      |-> symbol.value,
         securityUpdateAction        |-> securityUpdateAction.value,
         securityType                |-> securityType.value,
         securitySubType             |-> securitySubType.value,
         totNoRelatedSym             |-> totNoRelatedSym.value,
         minPriceIncrementLegacy     |-> minPriceIncrementLegacy.value,
         strikePrice                 |-> strikePrice.value,
         contractMultiplier          |-> contractMultiplier.value,
         priceDivisor                |-> priceDivisor.value,
         securityValidityTimestamp   |-> securityValidityTimestamp.value,
         noSharesIssued              |-> noSharesIssued.value,
         clearingHouseId             |-> clearingHouseId.value,
         minOrderQty                 |-> minOrderQty.value,
         maxOrderQty                 |-> maxOrderQty.value,
         minLotSize                  |-> minLotSize.value,
         minTradeVol                 |-> minTradeVol.value,
         corporateActionEventId      |-> corporateActionEventId.value,
         issueDate                   |-> issueDate.value,
         maturityDate                |-> maturityDate.value,
         countryOfIssue              |-> countryOfIssue.value,
         startDate                   |-> startDate.value,
         endDate                     |-> endDate.value,
         settlType                   |-> settlType.value,
         settlDate                   |-> settlDate.value,
         datedDate                   |-> datedDate.value,
         isinNumber                  |-> isinNumber.value,
         asset                       |-> asset.value,
         cfiCode                     |-> cfiCode.value,
         maturityMonthYear           |-> maturityMonthYear.value,
         contractSettlMonth          |-> contractSettlMonth.value,
         currency                    |-> currency.value,
         strikeCurrency              |-> strikeCurrency.value,
         settlCurrency               |-> settlCurrency.value,
         securityStrategyType        |-> securityStrategyType.value,
         lotType                     |-> lotType.value,
         tickSizeDenominator         |-> tickSizeDenominator.value,
         product                     |-> product.value,
         exerciseStyle               |-> exerciseStyle.value,
         putOrCall                   |-> putOrCall.value,
         priceTypeOptional           |-> priceTypeOptional.value,
         marketSegmentId             |-> marketSegmentId.value,
         governanceIndicator         |-> governanceIndicator.value,
         securityMatchType           |-> securityMatchType.value,
         lastFragment                |-> lastFragment.value,
         multiLegModel               |-> multiLegModel.value,
         multiLegPriceMethod         |-> multiLegPriceMethod.value,
         minCrossQty                 |-> minCrossQty.value,
         deprecatedUnderlyingsGroups |-> deprecatedUnderlyingsGroups.value,
         legsGroups                  |-> legsGroups.value,
         instrAttribsGroups          |-> instrAttribsGroups.value,
         securityDesc                |-> securityDesc.value ], securityDesc.rest)

ZeroDeprecatedSecurityDefinitionMessage ==
    [ securityId                  |-> [i \in 1 .. 8 |-> 0],
      securityExchange            |-> [i \in 1 .. 4 |-> 0],
      securityIdSource            |-> [i \in 1 .. 1 |-> 0],
      securityGroup               |-> [i \in 1 .. 3 |-> 0],
      symbol                      |-> [i \in 1 .. 20 |-> 0],
      securityUpdateAction        |-> [i \in 1 .. 1 |-> 0],
      securityType                |-> [i \in 1 .. 1 |-> 0],
      securitySubType             |-> [i \in 1 .. 2 |-> 0],
      totNoRelatedSym             |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementLegacy     |-> [i \in 1 .. 8 |-> 0],
      strikePrice                 |-> [i \in 1 .. 8 |-> 0],
      contractMultiplier          |-> [i \in 1 .. 8 |-> 0],
      priceDivisor                |-> [i \in 1 .. 8 |-> 0],
      securityValidityTimestamp   |-> [i \in 1 .. 8 |-> 0],
      noSharesIssued              |-> [i \in 1 .. 8 |-> 0],
      clearingHouseId             |-> [i \in 1 .. 8 |-> 0],
      minOrderQty                 |-> [i \in 1 .. 8 |-> 0],
      maxOrderQty                 |-> [i \in 1 .. 8 |-> 0],
      minLotSize                  |-> [i \in 1 .. 8 |-> 0],
      minTradeVol                 |-> [i \in 1 .. 8 |-> 0],
      corporateActionEventId      |-> [i \in 1 .. 4 |-> 0],
      issueDate                   |-> [i \in 1 .. 4 |-> 0],
      maturityDate                |-> [i \in 1 .. 4 |-> 0],
      countryOfIssue              |-> [i \in 1 .. 2 |-> 0],
      startDate                   |-> [i \in 1 .. 4 |-> 0],
      endDate                     |-> [i \in 1 .. 4 |-> 0],
      settlType                   |-> [i \in 1 .. 2 |-> 0],
      settlDate                   |-> [i \in 1 .. 4 |-> 0],
      datedDate                   |-> [i \in 1 .. 4 |-> 0],
      isinNumber                  |-> [i \in 1 .. 12 |-> 0],
      asset                       |-> [i \in 1 .. 6 |-> 0],
      cfiCode                     |-> [i \in 1 .. 6 |-> 0],
      maturityMonthYear           |-> ZeroMaturityMonthYear,
      contractSettlMonth          |-> ZeroContractSettlMonth,
      currency                    |-> [i \in 1 .. 3 |-> 0],
      strikeCurrency              |-> [i \in 1 .. 3 |-> 0],
      settlCurrency               |-> [i \in 1 .. 3 |-> 0],
      securityStrategyType        |-> [i \in 1 .. 3 |-> 0],
      lotType                     |-> [i \in 1 .. 1 |-> 0],
      tickSizeDenominator         |-> [i \in 1 .. 1 |-> 0],
      product                     |-> [i \in 1 .. 1 |-> 0],
      exerciseStyle               |-> [i \in 1 .. 1 |-> 0],
      putOrCall                   |-> [i \in 1 .. 1 |-> 0],
      priceTypeOptional           |-> [i \in 1 .. 1 |-> 0],
      marketSegmentId             |-> [i \in 1 .. 1 |-> 0],
      governanceIndicator         |-> [i \in 1 .. 1 |-> 0],
      securityMatchType           |-> [i \in 1 .. 1 |-> 0],
      lastFragment                |-> [i \in 1 .. 1 |-> 0],
      multiLegModel               |-> [i \in 1 .. 1 |-> 0],
      multiLegPriceMethod         |-> [i \in 1 .. 1 |-> 0],
      minCrossQty                 |-> [i \in 1 .. 8 |-> 0],
      deprecatedUnderlyingsGroups |-> ZeroDeprecatedUnderlyingsGroups,
      legsGroups                  |-> ZeroLegsGroups,
      instrAttribsGroups          |-> ZeroInstrAttribsGroups,
      securityDesc                |-> ZeroSecurityDesc ]

(* Deprecated Security Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedDeprecatedSecurityDefinitionMessage ==
    { ZeroDeprecatedSecurityDefinitionMessage }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityIdSource = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityGroup = one] : one \in Sample(3) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.totNoRelatedSym = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.minPriceIncrementLegacy = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.contractMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.priceDivisor = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityValidityTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.noSharesIssued = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.clearingHouseId = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.minOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.maxOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.minLotSize = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.minTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.corporateActionEventId = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.issueDate = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.maturityDate = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.countryOfIssue = one] : one \in Sample(2) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.startDate = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.endDate = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.settlType = one] : one \in Sample(2) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.settlDate = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.datedDate = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.isinNumber = one] : one \in Sample(12) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.contractSettlMonth = one] : one \in CheckedContractSettlMonth }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.strikeCurrency = one] : one \in Sample(3) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityStrategyType = one] : one \in Sample(3) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.tickSizeDenominator = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.product = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.exerciseStyle = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.priceTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.governanceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityMatchType = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.multiLegModel = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.multiLegPriceMethod = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.minCrossQty = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.deprecatedUnderlyingsGroups = one] : one \in CheckedDeprecatedUnderlyingsGroups }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.instrAttribsGroups = one] : one \in CheckedInstrAttribsGroups }
        \cup { [ZeroDeprecatedSecurityDefinitionMessage EXCEPT !.securityDesc = one] : one \in CheckedSecurityDesc }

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
(* Contract Settl Month: 5 bytes                                           *)
(***************************************************************************)

ContractSettlMonth2 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeContractSettlMonth2(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeContractSettlMonth2(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroContractSettlMonth2 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Contract Settl Month at zero, then each field in turn at the values it is checked at *)
CheckedContractSettlMonth2 ==
    { ZeroContractSettlMonth2 }
        \cup { [ZeroContractSettlMonth2 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroContractSettlMonth2 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroContractSettlMonth2 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroContractSettlMonth2 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlyings Group: 28 bytes                                             *)
(***************************************************************************)

UnderlyingsGroup ==
    [ underlyingSecurityId : Sample(8),
      underlyingSymbol     : Sample(20) ]

EncodeUnderlyingsGroup(message) ==
    message.underlyingSecurityId
        \o message.underlyingSymbol

DecodeUnderlyingsGroup(bytes) ==
    LET underlyingSecurityId == ReadBytes(bytes, 8) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(underlyingSecurityId.rest, 20) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    Ok([ underlyingSecurityId |-> underlyingSecurityId.value,
         underlyingSymbol     |-> underlyingSymbol.value ], underlyingSymbol.rest)

ZeroUnderlyingsGroup ==
    [ underlyingSecurityId |-> [i \in 1 .. 8 |-> 0],
      underlyingSymbol     |-> [i \in 1 .. 20 |-> 0] ]

(* Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingsGroup ==
    { ZeroUnderlyingsGroup }
        \cup { [ZeroUnderlyingsGroup EXCEPT !.underlyingSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroUnderlyingsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(20) }

(* A run of Underlyings Group, written one after another *)
RECURSIVE EncodeUnderlyingsGroupList(_)
EncodeUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnderlyingsGroup(Head(messages)) \o EncodeUnderlyingsGroupList(Tail(messages))

(* As many Underlyings Group as the field that counts them says *)
RECURSIVE ReadUnderlyingsGroupList(_, _)
ReadUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Underlyings Group of each kind, for the lists that carry them *)
OneUnderlyingsGroup == { ZeroUnderlyingsGroup }

(***************************************************************************)
(* Underlyings Groups                                                      *)
(***************************************************************************)

UnderlyingsGroups ==
    [ blockLength      : Sample(2),
      underlyingsGroup : SampleLists(OneUnderlyingsGroup) ]

EncodeUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.underlyingsGroup), 1)
        \o EncodeUnderlyingsGroupList(message.underlyingsGroup)

DecodeUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET underlyingsGroup == ReadUnderlyingsGroupList(numInGroup.rest, numInGroup.value) IN IF ~underlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         underlyingsGroup |-> underlyingsGroup.value ], underlyingsGroup.rest)

ZeroUnderlyingsGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      underlyingsGroup |-> << >> ]

(* Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingsGroups ==
    { ZeroUnderlyingsGroups }
        \cup { [ZeroUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingsGroups EXCEPT !.underlyingsGroup = one] : one \in SampleLists(OneUnderlyingsGroup) }

(***************************************************************************)
(* Legs Group: 38 bytes                                                    *)
(***************************************************************************)

LegsGroup2 ==
    [ legSecurityId   : Sample(8),
      legRatioQty     : Sample(8),
      legSecurityType : Sample(1),
      legSide         : Sample(1),
      legSymbol       : Sample(20) ]

EncodeLegsGroup2(message) ==
    message.legSecurityId
        \o message.legRatioQty
        \o message.legSecurityType
        \o message.legSide
        \o message.legSymbol

DecodeLegsGroup2(bytes) ==
    LET legSecurityId == ReadBytes(bytes, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSecurityId.rest, 8) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legRatioQty.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legSide == ReadBytes(legSecurityType.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legSide.rest, 20) IN IF ~legSymbol.ok THEN Fail ELSE
    Ok([ legSecurityId   |-> legSecurityId.value,
         legRatioQty     |-> legRatioQty.value,
         legSecurityType |-> legSecurityType.value,
         legSide         |-> legSide.value,
         legSymbol       |-> legSymbol.value ], legSymbol.rest)

ZeroLegsGroup2 ==
    [ legSecurityId   |-> [i \in 1 .. 8 |-> 0],
      legRatioQty     |-> [i \in 1 .. 8 |-> 0],
      legSecurityType |-> [i \in 1 .. 1 |-> 0],
      legSide         |-> [i \in 1 .. 1 |-> 0],
      legSymbol       |-> [i \in 1 .. 20 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup2 ==
    { ZeroLegsGroup2 }
        \cup { [ZeroLegsGroup2 EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup2 EXCEPT !.legRatioQty = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup2 EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroLegsGroup2 EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroLegsGroup2 EXCEPT !.legSymbol = one] : one \in Sample(20) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroup2List(_)
EncodeLegsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup2(Head(messages)) \o EncodeLegsGroup2List(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroup2List(_, _)
ReadLegsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup2 == { ZeroLegsGroup2 }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups2 ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup2) ]

EncodeLegsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.legsGroup), 1)
        \o EncodeLegsGroup2List(message.legsGroup)

DecodeLegsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups2 ==
    { ZeroLegsGroups2 }
        \cup { [ZeroLegsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups2 EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup2) }

(***************************************************************************)
(* Instr Attribs Group: 2 bytes                                            *)
(***************************************************************************)

InstrAttribsGroup2 ==
    [ instrAttribType  : Sample(1),
      instrAttribValue : Sample(1) ]

EncodeInstrAttribsGroup2(message) ==
    message.instrAttribType
        \o message.instrAttribValue

DecodeInstrAttribsGroup2(bytes) ==
    LET instrAttribType == ReadBytes(bytes, 1) IN IF ~instrAttribType.ok THEN Fail ELSE
    LET instrAttribValue == ReadBytes(instrAttribType.rest, 1) IN IF ~instrAttribValue.ok THEN Fail ELSE
    Ok([ instrAttribType  |-> instrAttribType.value,
         instrAttribValue |-> instrAttribValue.value ], instrAttribValue.rest)

ZeroInstrAttribsGroup2 ==
    [ instrAttribType  |-> [i \in 1 .. 1 |-> 0],
      instrAttribValue |-> [i \in 1 .. 1 |-> 0] ]

(* Instr Attribs Group at zero, then each field in turn at the values it is checked at *)
CheckedInstrAttribsGroup2 ==
    { ZeroInstrAttribsGroup2 }
        \cup { [ZeroInstrAttribsGroup2 EXCEPT !.instrAttribType = one] : one \in Sample(1) }
        \cup { [ZeroInstrAttribsGroup2 EXCEPT !.instrAttribValue = one] : one \in Sample(1) }

(* A run of Instr Attribs Group, written one after another *)
RECURSIVE EncodeInstrAttribsGroup2List(_)
EncodeInstrAttribsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrAttribsGroup2(Head(messages)) \o EncodeInstrAttribsGroup2List(Tail(messages))

(* As many Instr Attribs Group as the field that counts them says *)
RECURSIVE ReadInstrAttribsGroup2List(_, _)
ReadInstrAttribsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrAttribsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrAttribsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instr Attribs Group of each kind, for the lists that carry them *)
OneInstrAttribsGroup2 == { ZeroInstrAttribsGroup2 }

(***************************************************************************)
(* Instr Attribs Groups                                                    *)
(***************************************************************************)

InstrAttribsGroups2 ==
    [ blockLength       : Sample(2),
      instrAttribsGroup : SampleLists(OneInstrAttribsGroup2) ]

EncodeInstrAttribsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instrAttribsGroup), 1)
        \o EncodeInstrAttribsGroup2List(message.instrAttribsGroup)

DecodeInstrAttribsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instrAttribsGroup == ReadInstrAttribsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~instrAttribsGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         instrAttribsGroup |-> instrAttribsGroup.value ], instrAttribsGroup.rest)

ZeroInstrAttribsGroups2 ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      instrAttribsGroup |-> << >> ]

(* Instr Attribs Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstrAttribsGroups2 ==
    { ZeroInstrAttribsGroups2 }
        \cup { [ZeroInstrAttribsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstrAttribsGroups2 EXCEPT !.instrAttribsGroup = one] : one \in SampleLists(OneInstrAttribsGroup2) }

(***************************************************************************)
(* Security Desc                                                           *)
(***************************************************************************)

SecurityDesc2 ==
    [ securityDescData : SampleBytes ]

EncodeSecurityDesc2(message) ==
    EncodeUIntBE(Len(message.securityDescData), 1)
        \o message.securityDescData

DecodeSecurityDesc2(bytes) ==
    LET securityDescLength == ReadUIntBE(bytes, 1) IN IF ~securityDescLength.ok THEN Fail ELSE
    LET securityDescData == ReadBytes(securityDescLength.rest, securityDescLength.value) IN IF ~securityDescData.ok THEN Fail ELSE
    Ok([ securityDescData |-> securityDescData.value ], securityDescData.rest)

ZeroSecurityDesc2 ==
    [ securityDescData |-> << >> ]

(* Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDesc2 ==
    { ZeroSecurityDesc2 }
        \cup { [ZeroSecurityDesc2 EXCEPT !.securityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Definition Message                                             *)
(***************************************************************************)

SecurityDefinitionMessage ==
    [ securityId                : Sample(8),
      securityExchange          : Sample(4),
      securityIdSource          : Sample(1),
      securityGroup             : Sample(3),
      symbol                    : Sample(20),
      securityUpdateAction      : Sample(1),
      securityType              : Sample(1),
      securitySubType           : Sample(2),
      totNoRelatedSym           : Sample(4),
      minPriceIncrementOptional : Sample(8),
      strikePrice               : Sample(8),
      contractMultiplier        : Sample(8),
      priceDivisor              : Sample(8),
      securityValidityTimestamp : Sample(8),
      noSharesIssued            : Sample(8),
      clearingHouseId           : Sample(8),
      minOrderQty               : Sample(8),
      maxOrderQty               : Sample(8),
      minLotSize                : Sample(8),
      minTradeVol               : Sample(8),
      corporateActionEventId    : Sample(4),
      issueDate                 : Sample(4),
      maturityDate              : Sample(4),
      countryOfIssue            : Sample(2),
      startDate                 : Sample(4),
      endDate                   : Sample(4),
      settlType                 : Sample(2),
      settlDate                 : Sample(4),
      datedDate                 : Sample(4),
      isinNumber                : Sample(12),
      asset                     : Sample(6),
      cfiCode                   : Sample(6),
      maturityMonthYear         : MaturityMonthYear2,
      contractSettlMonth        : ContractSettlMonth2,
      currency                  : Sample(3),
      strikeCurrency            : Sample(3),
      settlCurrency             : Sample(3),
      securityStrategyType      : Sample(3),
      lotType                   : Sample(1),
      tickSizeDenominator       : Sample(1),
      product                   : Sample(1),
      exerciseStyle             : Sample(1),
      putOrCall                 : Sample(1),
      priceTypeOptional         : Sample(1),
      marketSegmentId           : Sample(1),
      governanceIndicator       : Sample(1),
      securityMatchType         : Sample(1),
      lastFragment              : Sample(1),
      multiLegModel             : Sample(1),
      multiLegPriceMethod       : Sample(1),
      minCrossQty               : Sample(8),
      underlyingsGroups         : UnderlyingsGroups,
      legsGroups                : LegsGroups2,
      instrAttribsGroups        : InstrAttribsGroups2,
      securityDesc              : SecurityDesc2 ]

EncodeSecurityDefinitionMessage(message) ==
    message.securityId
        \o message.securityExchange
        \o message.securityIdSource
        \o message.securityGroup
        \o message.symbol
        \o message.securityUpdateAction
        \o message.securityType
        \o message.securitySubType
        \o message.totNoRelatedSym
        \o message.minPriceIncrementOptional
        \o message.strikePrice
        \o message.contractMultiplier
        \o message.priceDivisor
        \o message.securityValidityTimestamp
        \o message.noSharesIssued
        \o message.clearingHouseId
        \o message.minOrderQty
        \o message.maxOrderQty
        \o message.minLotSize
        \o message.minTradeVol
        \o message.corporateActionEventId
        \o message.issueDate
        \o message.maturityDate
        \o message.countryOfIssue
        \o message.startDate
        \o message.endDate
        \o message.settlType
        \o message.settlDate
        \o message.datedDate
        \o message.isinNumber
        \o message.asset
        \o message.cfiCode
        \o EncodeMaturityMonthYear2(message.maturityMonthYear)
        \o EncodeContractSettlMonth2(message.contractSettlMonth)
        \o message.currency
        \o message.strikeCurrency
        \o message.settlCurrency
        \o message.securityStrategyType
        \o message.lotType
        \o message.tickSizeDenominator
        \o message.product
        \o message.exerciseStyle
        \o message.putOrCall
        \o message.priceTypeOptional
        \o message.marketSegmentId
        \o message.governanceIndicator
        \o message.securityMatchType
        \o message.lastFragment
        \o message.multiLegModel
        \o message.multiLegPriceMethod
        \o message.minCrossQty
        \o EncodeUnderlyingsGroups(message.underlyingsGroups)
        \o EncodeLegsGroups2(message.legsGroups)
        \o EncodeInstrAttribsGroups2(message.instrAttribsGroups)
        \o EncodeSecurityDesc2(message.securityDesc)

DecodeSecurityDefinitionMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(securityId.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET securityIdSource == ReadBytes(securityExchange.rest, 1) IN IF ~securityIdSource.ok THEN Fail ELSE
    LET securityGroup == ReadBytes(securityIdSource.rest, 3) IN IF ~securityGroup.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityGroup.rest, 20) IN IF ~symbol.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(symbol.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityUpdateAction.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(securityType.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET totNoRelatedSym == ReadBytes(securitySubType.rest, 4) IN IF ~totNoRelatedSym.ok THEN Fail ELSE
    LET minPriceIncrementOptional == ReadBytes(totNoRelatedSym.rest, 8) IN IF ~minPriceIncrementOptional.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(minPriceIncrementOptional.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(strikePrice.rest, 8) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET priceDivisor == ReadBytes(contractMultiplier.rest, 8) IN IF ~priceDivisor.ok THEN Fail ELSE
    LET securityValidityTimestamp == ReadBytes(priceDivisor.rest, 8) IN IF ~securityValidityTimestamp.ok THEN Fail ELSE
    LET noSharesIssued == ReadBytes(securityValidityTimestamp.rest, 8) IN IF ~noSharesIssued.ok THEN Fail ELSE
    LET clearingHouseId == ReadBytes(noSharesIssued.rest, 8) IN IF ~clearingHouseId.ok THEN Fail ELSE
    LET minOrderQty == ReadBytes(clearingHouseId.rest, 8) IN IF ~minOrderQty.ok THEN Fail ELSE
    LET maxOrderQty == ReadBytes(minOrderQty.rest, 8) IN IF ~maxOrderQty.ok THEN Fail ELSE
    LET minLotSize == ReadBytes(maxOrderQty.rest, 8) IN IF ~minLotSize.ok THEN Fail ELSE
    LET minTradeVol == ReadBytes(minLotSize.rest, 8) IN IF ~minTradeVol.ok THEN Fail ELSE
    LET corporateActionEventId == ReadBytes(minTradeVol.rest, 4) IN IF ~corporateActionEventId.ok THEN Fail ELSE
    LET issueDate == ReadBytes(corporateActionEventId.rest, 4) IN IF ~issueDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(issueDate.rest, 4) IN IF ~maturityDate.ok THEN Fail ELSE
    LET countryOfIssue == ReadBytes(maturityDate.rest, 2) IN IF ~countryOfIssue.ok THEN Fail ELSE
    LET startDate == ReadBytes(countryOfIssue.rest, 4) IN IF ~startDate.ok THEN Fail ELSE
    LET endDate == ReadBytes(startDate.rest, 4) IN IF ~endDate.ok THEN Fail ELSE
    LET settlType == ReadBytes(endDate.rest, 2) IN IF ~settlType.ok THEN Fail ELSE
    LET settlDate == ReadBytes(settlType.rest, 4) IN IF ~settlDate.ok THEN Fail ELSE
    LET datedDate == ReadBytes(settlDate.rest, 4) IN IF ~datedDate.ok THEN Fail ELSE
    LET isinNumber == ReadBytes(datedDate.rest, 12) IN IF ~isinNumber.ok THEN Fail ELSE
    LET asset == ReadBytes(isinNumber.rest, 6) IN IF ~asset.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(asset.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear2(cfiCode.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET contractSettlMonth == DecodeContractSettlMonth2(maturityMonthYear.rest) IN IF ~contractSettlMonth.ok THEN Fail ELSE
    LET currency == ReadBytes(contractSettlMonth.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET strikeCurrency == ReadBytes(currency.rest, 3) IN IF ~strikeCurrency.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(strikeCurrency.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET securityStrategyType == ReadBytes(settlCurrency.rest, 3) IN IF ~securityStrategyType.ok THEN Fail ELSE
    LET lotType == ReadBytes(securityStrategyType.rest, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET tickSizeDenominator == ReadBytes(lotType.rest, 1) IN IF ~tickSizeDenominator.ok THEN Fail ELSE
    LET product == ReadBytes(tickSizeDenominator.rest, 1) IN IF ~product.ok THEN Fail ELSE
    LET exerciseStyle == ReadBytes(product.rest, 1) IN IF ~exerciseStyle.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(exerciseStyle.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET priceTypeOptional == ReadBytes(putOrCall.rest, 1) IN IF ~priceTypeOptional.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(priceTypeOptional.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET governanceIndicator == ReadBytes(marketSegmentId.rest, 1) IN IF ~governanceIndicator.ok THEN Fail ELSE
    LET securityMatchType == ReadBytes(governanceIndicator.rest, 1) IN IF ~securityMatchType.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(securityMatchType.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET multiLegModel == ReadBytes(lastFragment.rest, 1) IN IF ~multiLegModel.ok THEN Fail ELSE
    LET multiLegPriceMethod == ReadBytes(multiLegModel.rest, 1) IN IF ~multiLegPriceMethod.ok THEN Fail ELSE
    LET minCrossQty == ReadBytes(multiLegPriceMethod.rest, 8) IN IF ~minCrossQty.ok THEN Fail ELSE
    LET underlyingsGroups == DecodeUnderlyingsGroups(minCrossQty.rest) IN IF ~underlyingsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups2(underlyingsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    LET instrAttribsGroups == DecodeInstrAttribsGroups2(legsGroups.rest) IN IF ~instrAttribsGroups.ok THEN Fail ELSE
    LET securityDesc == DecodeSecurityDesc2(instrAttribsGroups.rest) IN IF ~securityDesc.ok THEN Fail ELSE
    Ok([ securityId                |-> securityId.value,
         securityExchange          |-> securityExchange.value,
         securityIdSource          |-> securityIdSource.value,
         securityGroup             |-> securityGroup.value,
         symbol                    |-> symbol.value,
         securityUpdateAction      |-> securityUpdateAction.value,
         securityType              |-> securityType.value,
         securitySubType           |-> securitySubType.value,
         totNoRelatedSym           |-> totNoRelatedSym.value,
         minPriceIncrementOptional |-> minPriceIncrementOptional.value,
         strikePrice               |-> strikePrice.value,
         contractMultiplier        |-> contractMultiplier.value,
         priceDivisor              |-> priceDivisor.value,
         securityValidityTimestamp |-> securityValidityTimestamp.value,
         noSharesIssued            |-> noSharesIssued.value,
         clearingHouseId           |-> clearingHouseId.value,
         minOrderQty               |-> minOrderQty.value,
         maxOrderQty               |-> maxOrderQty.value,
         minLotSize                |-> minLotSize.value,
         minTradeVol               |-> minTradeVol.value,
         corporateActionEventId    |-> corporateActionEventId.value,
         issueDate                 |-> issueDate.value,
         maturityDate              |-> maturityDate.value,
         countryOfIssue            |-> countryOfIssue.value,
         startDate                 |-> startDate.value,
         endDate                   |-> endDate.value,
         settlType                 |-> settlType.value,
         settlDate                 |-> settlDate.value,
         datedDate                 |-> datedDate.value,
         isinNumber                |-> isinNumber.value,
         asset                     |-> asset.value,
         cfiCode                   |-> cfiCode.value,
         maturityMonthYear         |-> maturityMonthYear.value,
         contractSettlMonth        |-> contractSettlMonth.value,
         currency                  |-> currency.value,
         strikeCurrency            |-> strikeCurrency.value,
         settlCurrency             |-> settlCurrency.value,
         securityStrategyType      |-> securityStrategyType.value,
         lotType                   |-> lotType.value,
         tickSizeDenominator       |-> tickSizeDenominator.value,
         product                   |-> product.value,
         exerciseStyle             |-> exerciseStyle.value,
         putOrCall                 |-> putOrCall.value,
         priceTypeOptional         |-> priceTypeOptional.value,
         marketSegmentId           |-> marketSegmentId.value,
         governanceIndicator       |-> governanceIndicator.value,
         securityMatchType         |-> securityMatchType.value,
         lastFragment              |-> lastFragment.value,
         multiLegModel             |-> multiLegModel.value,
         multiLegPriceMethod       |-> multiLegPriceMethod.value,
         minCrossQty               |-> minCrossQty.value,
         underlyingsGroups         |-> underlyingsGroups.value,
         legsGroups                |-> legsGroups.value,
         instrAttribsGroups        |-> instrAttribsGroups.value,
         securityDesc              |-> securityDesc.value ], securityDesc.rest)

ZeroSecurityDefinitionMessage ==
    [ securityId                |-> [i \in 1 .. 8 |-> 0],
      securityExchange          |-> [i \in 1 .. 4 |-> 0],
      securityIdSource          |-> [i \in 1 .. 1 |-> 0],
      securityGroup             |-> [i \in 1 .. 3 |-> 0],
      symbol                    |-> [i \in 1 .. 20 |-> 0],
      securityUpdateAction      |-> [i \in 1 .. 1 |-> 0],
      securityType              |-> [i \in 1 .. 1 |-> 0],
      securitySubType           |-> [i \in 1 .. 2 |-> 0],
      totNoRelatedSym           |-> [i \in 1 .. 4 |-> 0],
      minPriceIncrementOptional |-> [i \in 1 .. 8 |-> 0],
      strikePrice               |-> [i \in 1 .. 8 |-> 0],
      contractMultiplier        |-> [i \in 1 .. 8 |-> 0],
      priceDivisor              |-> [i \in 1 .. 8 |-> 0],
      securityValidityTimestamp |-> [i \in 1 .. 8 |-> 0],
      noSharesIssued            |-> [i \in 1 .. 8 |-> 0],
      clearingHouseId           |-> [i \in 1 .. 8 |-> 0],
      minOrderQty               |-> [i \in 1 .. 8 |-> 0],
      maxOrderQty               |-> [i \in 1 .. 8 |-> 0],
      minLotSize                |-> [i \in 1 .. 8 |-> 0],
      minTradeVol               |-> [i \in 1 .. 8 |-> 0],
      corporateActionEventId    |-> [i \in 1 .. 4 |-> 0],
      issueDate                 |-> [i \in 1 .. 4 |-> 0],
      maturityDate              |-> [i \in 1 .. 4 |-> 0],
      countryOfIssue            |-> [i \in 1 .. 2 |-> 0],
      startDate                 |-> [i \in 1 .. 4 |-> 0],
      endDate                   |-> [i \in 1 .. 4 |-> 0],
      settlType                 |-> [i \in 1 .. 2 |-> 0],
      settlDate                 |-> [i \in 1 .. 4 |-> 0],
      datedDate                 |-> [i \in 1 .. 4 |-> 0],
      isinNumber                |-> [i \in 1 .. 12 |-> 0],
      asset                     |-> [i \in 1 .. 6 |-> 0],
      cfiCode                   |-> [i \in 1 .. 6 |-> 0],
      maturityMonthYear         |-> ZeroMaturityMonthYear2,
      contractSettlMonth        |-> ZeroContractSettlMonth2,
      currency                  |-> [i \in 1 .. 3 |-> 0],
      strikeCurrency            |-> [i \in 1 .. 3 |-> 0],
      settlCurrency             |-> [i \in 1 .. 3 |-> 0],
      securityStrategyType      |-> [i \in 1 .. 3 |-> 0],
      lotType                   |-> [i \in 1 .. 1 |-> 0],
      tickSizeDenominator       |-> [i \in 1 .. 1 |-> 0],
      product                   |-> [i \in 1 .. 1 |-> 0],
      exerciseStyle             |-> [i \in 1 .. 1 |-> 0],
      putOrCall                 |-> [i \in 1 .. 1 |-> 0],
      priceTypeOptional         |-> [i \in 1 .. 1 |-> 0],
      marketSegmentId           |-> [i \in 1 .. 1 |-> 0],
      governanceIndicator       |-> [i \in 1 .. 1 |-> 0],
      securityMatchType         |-> [i \in 1 .. 1 |-> 0],
      lastFragment              |-> [i \in 1 .. 1 |-> 0],
      multiLegModel             |-> [i \in 1 .. 1 |-> 0],
      multiLegPriceMethod       |-> [i \in 1 .. 1 |-> 0],
      minCrossQty               |-> [i \in 1 .. 8 |-> 0],
      underlyingsGroups         |-> ZeroUnderlyingsGroups,
      legsGroups                |-> ZeroLegsGroups2,
      instrAttribsGroups        |-> ZeroInstrAttribsGroups2,
      securityDesc              |-> ZeroSecurityDesc2 ]

(* Security Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionMessage ==
    { ZeroSecurityDefinitionMessage }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityIdSource = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityGroup = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.symbol = one] : one \in Sample(20) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.totNoRelatedSym = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minPriceIncrementOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.contractMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.priceDivisor = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityValidityTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.noSharesIssued = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.clearingHouseId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.maxOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minLotSize = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.corporateActionEventId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.issueDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.maturityDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.countryOfIssue = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.startDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.endDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlType = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.datedDate = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.isinNumber = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.asset = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear2 }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.contractSettlMonth = one] : one \in CheckedContractSettlMonth2 }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.strikeCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityStrategyType = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.tickSizeDenominator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.product = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.exerciseStyle = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.priceTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.governanceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityMatchType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.multiLegModel = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.multiLegPriceMethod = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minCrossQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.underlyingsGroups = one] : one \in CheckedUnderlyingsGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups2 }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.instrAttribsGroups = one] : one \in CheckedInstrAttribsGroups2 }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityDesc = one] : one \in CheckedSecurityDesc2 }

(***************************************************************************)
(* Headline                                                                *)
(***************************************************************************)

Headline ==
    [ headlineData : SampleBytes ]

EncodeHeadline(message) ==
    EncodeUIntLE(Len(message.headlineData), 2)
        \o message.headlineData

DecodeHeadline(bytes) ==
    LET headlineLength == ReadUIntLE(bytes, 2) IN IF ~headlineLength.ok THEN Fail ELSE
    LET headlineData == ReadBytes(headlineLength.rest, headlineLength.value) IN IF ~headlineData.ok THEN Fail ELSE
    Ok([ headlineData |-> headlineData.value ], headlineData.rest)

ZeroHeadline ==
    [ headlineData |-> << >> ]

(* Headline at zero, then each field in turn at the values it is checked at *)
CheckedHeadline ==
    { ZeroHeadline }
        \cup { [ZeroHeadline EXCEPT !.headlineData = one] : one \in SampleBytes }

(***************************************************************************)
(* Text                                                                    *)
(***************************************************************************)

Text ==
    [ textData : SampleBytes ]

EncodeText(message) ==
    EncodeUIntLE(Len(message.textData), 2)
        \o message.textData

DecodeText(bytes) ==
    LET textLength == ReadUIntLE(bytes, 2) IN IF ~textLength.ok THEN Fail ELSE
    LET textData == ReadBytes(textLength.rest, textLength.value) IN IF ~textData.ok THEN Fail ELSE
    Ok([ textData |-> textData.value ], textData.rest)

ZeroText ==
    [ textData |-> << >> ]

(* Text at zero, then each field in turn at the values it is checked at *)
CheckedText ==
    { ZeroText }
        \cup { [ZeroText EXCEPT !.textData = one] : one \in SampleBytes }

(***************************************************************************)
(* Url Link                                                                *)
(***************************************************************************)

UrlLink ==
    [ urlLinkData : SampleBytes ]

EncodeUrlLink(message) ==
    EncodeUIntLE(Len(message.urlLinkData), 2)
        \o message.urlLinkData

DecodeUrlLink(bytes) ==
    LET urlLinkLength == ReadUIntLE(bytes, 2) IN IF ~urlLinkLength.ok THEN Fail ELSE
    LET urlLinkData == ReadBytes(urlLinkLength.rest, urlLinkLength.value) IN IF ~urlLinkData.ok THEN Fail ELSE
    Ok([ urlLinkData |-> urlLinkData.value ], urlLinkData.rest)

ZeroUrlLink ==
    [ urlLinkData |-> << >> ]

(* Url Link at zero, then each field in turn at the values it is checked at *)
CheckedUrlLink ==
    { ZeroUrlLink }
        \cup { [ZeroUrlLink EXCEPT !.urlLinkData = one] : one \in SampleBytes }

(***************************************************************************)
(* News Message                                                            *)
(***************************************************************************)

NewsMessage ==
    [ securityIdOptional  : Sample(8),
      matchEventIndicator : Sample(1),
      newsSource          : Sample(1),
      languageCode        : Sample(2),
      partCount           : Sample(2),
      partNumber          : Sample(2),
      newsId              : Sample(8),
      origTime            : Sample(8),
      totalTextLength     : Sample(4),
      headline            : Headline,
      text                : Text,
      urlLink             : UrlLink ]

EncodeNewsMessage(message) ==
    message.securityIdOptional
        \o message.matchEventIndicator
        \o message.newsSource
        \o message.languageCode
        \o message.partCount
        \o message.partNumber
        \o message.newsId
        \o message.origTime
        \o message.totalTextLength
        \o EncodeHeadline(message.headline)
        \o EncodeText(message.text)
        \o EncodeUrlLink(message.urlLink)

DecodeNewsMessage(bytes) ==
    LET securityIdOptional == ReadBytes(bytes, 8) IN IF ~securityIdOptional.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityIdOptional.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET newsSource == ReadBytes(matchEventIndicator.rest, 1) IN IF ~newsSource.ok THEN Fail ELSE
    LET languageCode == ReadBytes(newsSource.rest, 2) IN IF ~languageCode.ok THEN Fail ELSE
    LET partCount == ReadBytes(languageCode.rest, 2) IN IF ~partCount.ok THEN Fail ELSE
    LET partNumber == ReadBytes(partCount.rest, 2) IN IF ~partNumber.ok THEN Fail ELSE
    LET newsId == ReadBytes(partNumber.rest, 8) IN IF ~newsId.ok THEN Fail ELSE
    LET origTime == ReadBytes(newsId.rest, 8) IN IF ~origTime.ok THEN Fail ELSE
    LET totalTextLength == ReadBytes(origTime.rest, 4) IN IF ~totalTextLength.ok THEN Fail ELSE
    LET headline == DecodeHeadline(totalTextLength.rest) IN IF ~headline.ok THEN Fail ELSE
    LET text == DecodeText(headline.rest) IN IF ~text.ok THEN Fail ELSE
    LET urlLink == DecodeUrlLink(text.rest) IN IF ~urlLink.ok THEN Fail ELSE
    Ok([ securityIdOptional  |-> securityIdOptional.value,
         matchEventIndicator |-> matchEventIndicator.value,
         newsSource          |-> newsSource.value,
         languageCode        |-> languageCode.value,
         partCount           |-> partCount.value,
         partNumber          |-> partNumber.value,
         newsId              |-> newsId.value,
         origTime            |-> origTime.value,
         totalTextLength     |-> totalTextLength.value,
         headline            |-> headline.value,
         text                |-> text.value,
         urlLink             |-> urlLink.value ], urlLink.rest)

ZeroNewsMessage ==
    [ securityIdOptional  |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      newsSource          |-> [i \in 1 .. 1 |-> 0],
      languageCode        |-> [i \in 1 .. 2 |-> 0],
      partCount           |-> [i \in 1 .. 2 |-> 0],
      partNumber          |-> [i \in 1 .. 2 |-> 0],
      newsId              |-> [i \in 1 .. 8 |-> 0],
      origTime            |-> [i \in 1 .. 8 |-> 0],
      totalTextLength     |-> [i \in 1 .. 4 |-> 0],
      headline            |-> ZeroHeadline,
      text                |-> ZeroText,
      urlLink             |-> ZeroUrlLink ]

(* News Message at zero, then each field in turn at the values it is checked at *)
CheckedNewsMessage ==
    { ZeroNewsMessage }
        \cup { [ZeroNewsMessage EXCEPT !.securityIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroNewsMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewsMessage EXCEPT !.newsSource = one] : one \in Sample(1) }
        \cup { [ZeroNewsMessage EXCEPT !.languageCode = one] : one \in Sample(2) }
        \cup { [ZeroNewsMessage EXCEPT !.partCount = one] : one \in Sample(2) }
        \cup { [ZeroNewsMessage EXCEPT !.partNumber = one] : one \in Sample(2) }
        \cup { [ZeroNewsMessage EXCEPT !.newsId = one] : one \in Sample(8) }
        \cup { [ZeroNewsMessage EXCEPT !.origTime = one] : one \in Sample(8) }
        \cup { [ZeroNewsMessage EXCEPT !.totalTextLength = one] : one \in Sample(4) }
        \cup { [ZeroNewsMessage EXCEPT !.headline = one] : one \in CheckedHeadline }
        \cup { [ZeroNewsMessage EXCEPT !.text = one] : one \in CheckedText }
        \cup { [ZeroNewsMessage EXCEPT !.urlLink = one] : one \in CheckedUrlLink }

(***************************************************************************)
(* Opening Price Message: 44 bytes                                         *)
(***************************************************************************)

OpeningPriceMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      mdUpdateAction      : Sample(1),
      openCloseSettlFlag  : Sample(1),
      offset11Padding1    : Sample(1),
      mdFuturePrice       : Sample(8),
      netChgPrevDay       : Sample(8),
      tradeDate           : Sample(2),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4),
      padding2            : Sample(2) ]

EncodeOpeningPriceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.mdUpdateAction
        \o message.openCloseSettlFlag
        \o message.offset11Padding1
        \o message.mdFuturePrice
        \o message.netChgPrevDay
        \o message.tradeDate
        \o message.mdEntryTimestamp
        \o message.rptSeq
        \o message.padding2

DecodeOpeningPriceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(matchEventIndicator.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdUpdateAction.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET offset11Padding1 == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~offset11Padding1.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(offset11Padding1.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET netChgPrevDay == ReadBytes(mdFuturePrice.rest, 8) IN IF ~netChgPrevDay.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(netChgPrevDay.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(tradeDate.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET padding2 == ReadBytes(rptSeq.rest, 2) IN IF ~padding2.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         mdUpdateAction      |-> mdUpdateAction.value,
         openCloseSettlFlag  |-> openCloseSettlFlag.value,
         offset11Padding1    |-> offset11Padding1.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         netChgPrevDay       |-> netChgPrevDay.value,
         tradeDate           |-> tradeDate.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value,
         padding2            |-> padding2.value ], padding2.rest)

ZeroOpeningPriceMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction      |-> [i \in 1 .. 1 |-> 0],
      openCloseSettlFlag  |-> [i \in 1 .. 1 |-> 0],
      offset11Padding1    |-> [i \in 1 .. 1 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      netChgPrevDay       |-> [i \in 1 .. 8 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0],
      padding2            |-> [i \in 1 .. 2 |-> 0] ]

(* Opening Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOpeningPriceMessage ==
    { ZeroOpeningPriceMessage }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.offset11Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.netChgPrevDay = one] : one \in Sample(8) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroOpeningPriceMessage EXCEPT !.padding2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Theoretical Opening Price Message: 40 bytes                             *)
(***************************************************************************)

TheoreticalOpeningPriceMessage ==
    [ securityId                     : Sample(8),
      matchEventIndicator            : Sample(1),
      mdUpdateAction                 : Sample(1),
      tradeDate                      : Sample(2),
      mdCorporateOffsetPriceOptional : Sample(8),
      mdEntrySizeOptional            : Sample(8),
      mdEntryTimestamp               : Sample(8),
      rptSeq                         : Sample(4) ]

EncodeTheoreticalOpeningPriceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.mdUpdateAction
        \o message.tradeDate
        \o message.mdCorporateOffsetPriceOptional
        \o message.mdEntrySizeOptional
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeTheoreticalOpeningPriceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(matchEventIndicator.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(mdUpdateAction.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdCorporateOffsetPriceOptional == ReadBytes(tradeDate.rest, 8) IN IF ~mdCorporateOffsetPriceOptional.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdCorporateOffsetPriceOptional.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(mdEntrySizeOptional.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId                     |-> securityId.value,
         matchEventIndicator            |-> matchEventIndicator.value,
         mdUpdateAction                 |-> mdUpdateAction.value,
         tradeDate                      |-> tradeDate.value,
         mdCorporateOffsetPriceOptional |-> mdCorporateOffsetPriceOptional.value,
         mdEntrySizeOptional            |-> mdEntrySizeOptional.value,
         mdEntryTimestamp               |-> mdEntryTimestamp.value,
         rptSeq                         |-> rptSeq.value ], rptSeq.rest)

ZeroTheoreticalOpeningPriceMessage ==
    [ securityId                     |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator            |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction                 |-> [i \in 1 .. 1 |-> 0],
      tradeDate                      |-> [i \in 1 .. 2 |-> 0],
      mdCorporateOffsetPriceOptional |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional            |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp               |-> [i \in 1 .. 8 |-> 0],
      rptSeq                         |-> [i \in 1 .. 4 |-> 0] ]

(* Theoretical Opening Price Message at zero, then each field in turn at the values it is checked at *)
CheckedTheoreticalOpeningPriceMessage ==
    { ZeroTheoreticalOpeningPriceMessage }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.mdCorporateOffsetPriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTheoreticalOpeningPriceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Closing Price Message: 36 bytes                                         *)
(***************************************************************************)

ClosingPriceMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      openCloseSettlFlag  : Sample(1),
      offset10Padding2    : Sample(2),
      mdCorporatePrice    : Sample(8),
      lastTradeDate       : Sample(2),
      tradeDate           : Sample(2),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeClosingPriceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.openCloseSettlFlag
        \o message.offset10Padding2
        \o message.mdCorporatePrice
        \o message.lastTradeDate
        \o message.tradeDate
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeClosingPriceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(matchEventIndicator.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET offset10Padding2 == ReadBytes(openCloseSettlFlag.rest, 2) IN IF ~offset10Padding2.ok THEN Fail ELSE
    LET mdCorporatePrice == ReadBytes(offset10Padding2.rest, 8) IN IF ~mdCorporatePrice.ok THEN Fail ELSE
    LET lastTradeDate == ReadBytes(mdCorporatePrice.rest, 2) IN IF ~lastTradeDate.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(lastTradeDate.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(tradeDate.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         openCloseSettlFlag  |-> openCloseSettlFlag.value,
         offset10Padding2    |-> offset10Padding2.value,
         mdCorporatePrice    |-> mdCorporatePrice.value,
         lastTradeDate       |-> lastTradeDate.value,
         tradeDate           |-> tradeDate.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroClosingPriceMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      openCloseSettlFlag  |-> [i \in 1 .. 1 |-> 0],
      offset10Padding2    |-> [i \in 1 .. 2 |-> 0],
      mdCorporatePrice    |-> [i \in 1 .. 8 |-> 0],
      lastTradeDate       |-> [i \in 1 .. 2 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Closing Price Message at zero, then each field in turn at the values it is checked at *)
CheckedClosingPriceMessage ==
    { ZeroClosingPriceMessage }
        \cup { [ZeroClosingPriceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.offset10Padding2 = one] : one \in Sample(2) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.mdCorporatePrice = one] : one \in Sample(8) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.lastTradeDate = one] : one \in Sample(2) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroClosingPriceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Auction Imbalance Message: 32 bytes                                     *)
(***************************************************************************)

AuctionImbalanceMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      mdUpdateAction      : Sample(1),
      imbalanceCondition  : Sample(2),
      mdEntrySizeOptional : Sample(8),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeAuctionImbalanceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.mdUpdateAction
        \o message.imbalanceCondition
        \o message.mdEntrySizeOptional
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeAuctionImbalanceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(matchEventIndicator.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET imbalanceCondition == ReadBytes(mdUpdateAction.rest, 2) IN IF ~imbalanceCondition.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(imbalanceCondition.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(mdEntrySizeOptional.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         mdUpdateAction      |-> mdUpdateAction.value,
         imbalanceCondition  |-> imbalanceCondition.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroAuctionImbalanceMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction      |-> [i \in 1 .. 1 |-> 0],
      imbalanceCondition  |-> [i \in 1 .. 2 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Auction Imbalance Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionImbalanceMessage ==
    { ZeroAuctionImbalanceMessage }
        \cup { [ZeroAuctionImbalanceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroAuctionImbalanceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAuctionImbalanceMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroAuctionImbalanceMessage EXCEPT !.imbalanceCondition = one] : one \in Sample(2) }
        \cup { [ZeroAuctionImbalanceMessage EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroAuctionImbalanceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroAuctionImbalanceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Deprecated Price Band Message: 48 bytes                                 *)
(***************************************************************************)

DeprecatedPriceBandMessage ==
    [ securityId                  : Sample(8),
      matchEventIndicator         : Sample(1),
      priceBandType               : Sample(1),
      priceLimitType              : Sample(1),
      priceBandMidpointPriceType  : Sample(1),
      lowLimitPrice               : Sample(8),
      highLimitPrice              : Sample(8),
      tradingReferencePriceLegacy : Sample(8),
      mdEntryTimestamp            : Sample(8),
      rptSeq                      : Sample(4) ]

EncodeDeprecatedPriceBandMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.priceBandType
        \o message.priceLimitType
        \o message.priceBandMidpointPriceType
        \o message.lowLimitPrice
        \o message.highLimitPrice
        \o message.tradingReferencePriceLegacy
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeDeprecatedPriceBandMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET priceBandType == ReadBytes(matchEventIndicator.rest, 1) IN IF ~priceBandType.ok THEN Fail ELSE
    LET priceLimitType == ReadBytes(priceBandType.rest, 1) IN IF ~priceLimitType.ok THEN Fail ELSE
    LET priceBandMidpointPriceType == ReadBytes(priceLimitType.rest, 1) IN IF ~priceBandMidpointPriceType.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(priceBandMidpointPriceType.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(lowLimitPrice.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET tradingReferencePriceLegacy == ReadBytes(highLimitPrice.rest, 8) IN IF ~tradingReferencePriceLegacy.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(tradingReferencePriceLegacy.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId                  |-> securityId.value,
         matchEventIndicator         |-> matchEventIndicator.value,
         priceBandType               |-> priceBandType.value,
         priceLimitType              |-> priceLimitType.value,
         priceBandMidpointPriceType  |-> priceBandMidpointPriceType.value,
         lowLimitPrice               |-> lowLimitPrice.value,
         highLimitPrice              |-> highLimitPrice.value,
         tradingReferencePriceLegacy |-> tradingReferencePriceLegacy.value,
         mdEntryTimestamp            |-> mdEntryTimestamp.value,
         rptSeq                      |-> rptSeq.value ], rptSeq.rest)

ZeroDeprecatedPriceBandMessage ==
    [ securityId                  |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator         |-> [i \in 1 .. 1 |-> 0],
      priceBandType               |-> [i \in 1 .. 1 |-> 0],
      priceLimitType              |-> [i \in 1 .. 1 |-> 0],
      priceBandMidpointPriceType  |-> [i \in 1 .. 1 |-> 0],
      lowLimitPrice               |-> [i \in 1 .. 8 |-> 0],
      highLimitPrice              |-> [i \in 1 .. 8 |-> 0],
      tradingReferencePriceLegacy |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp            |-> [i \in 1 .. 8 |-> 0],
      rptSeq                      |-> [i \in 1 .. 4 |-> 0] ]

(* Deprecated Price Band Message at zero, then each field in turn at the values it is checked at *)
CheckedDeprecatedPriceBandMessage ==
    { ZeroDeprecatedPriceBandMessage }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.priceBandType = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.priceLimitType = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.priceBandMidpointPriceType = one] : one \in Sample(1) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.tradingReferencePriceLegacy = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroDeprecatedPriceBandMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Quantity Band Message: 40 bytes                                         *)
(***************************************************************************)

QuantityBandMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      offset9Padding3     : Sample(3),
      avgDailyTradedQty   : Sample(8),
      maxTradeVol         : Sample(8),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeQuantityBandMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.offset9Padding3
        \o message.avgDailyTradedQty
        \o message.maxTradeVol
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeQuantityBandMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET offset9Padding3 == ReadBytes(matchEventIndicator.rest, 3) IN IF ~offset9Padding3.ok THEN Fail ELSE
    LET avgDailyTradedQty == ReadBytes(offset9Padding3.rest, 8) IN IF ~avgDailyTradedQty.ok THEN Fail ELSE
    LET maxTradeVol == ReadBytes(avgDailyTradedQty.rest, 8) IN IF ~maxTradeVol.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(maxTradeVol.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         offset9Padding3     |-> offset9Padding3.value,
         avgDailyTradedQty   |-> avgDailyTradedQty.value,
         maxTradeVol         |-> maxTradeVol.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroQuantityBandMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      offset9Padding3     |-> [i \in 1 .. 3 |-> 0],
      avgDailyTradedQty   |-> [i \in 1 .. 8 |-> 0],
      maxTradeVol         |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Quantity Band Message at zero, then each field in turn at the values it is checked at *)
CheckedQuantityBandMessage ==
    { ZeroQuantityBandMessage }
        \cup { [ZeroQuantityBandMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroQuantityBandMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroQuantityBandMessage EXCEPT !.offset9Padding3 = one] : one \in Sample(3) }
        \cup { [ZeroQuantityBandMessage EXCEPT !.avgDailyTradedQty = one] : one \in Sample(8) }
        \cup { [ZeroQuantityBandMessage EXCEPT !.maxTradeVol = one] : one \in Sample(8) }
        \cup { [ZeroQuantityBandMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroQuantityBandMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Price Band Message: 48 bytes                                            *)
(***************************************************************************)

PriceBandMessage ==
    [ securityId                    : Sample(8),
      matchEventIndicator           : Sample(1),
      priceBandType                 : Sample(1),
      priceLimitType                : Sample(1),
      priceBandMidpointPriceType    : Sample(1),
      lowLimitPrice                 : Sample(8),
      highLimitPrice                : Sample(8),
      tradingReferencePriceOptional : Sample(8),
      mdEntryTimestamp              : Sample(8),
      rptSeq                        : Sample(4) ]

EncodePriceBandMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.priceBandType
        \o message.priceLimitType
        \o message.priceBandMidpointPriceType
        \o message.lowLimitPrice
        \o message.highLimitPrice
        \o message.tradingReferencePriceOptional
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodePriceBandMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET priceBandType == ReadBytes(matchEventIndicator.rest, 1) IN IF ~priceBandType.ok THEN Fail ELSE
    LET priceLimitType == ReadBytes(priceBandType.rest, 1) IN IF ~priceLimitType.ok THEN Fail ELSE
    LET priceBandMidpointPriceType == ReadBytes(priceLimitType.rest, 1) IN IF ~priceBandMidpointPriceType.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(priceBandMidpointPriceType.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(lowLimitPrice.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET tradingReferencePriceOptional == ReadBytes(highLimitPrice.rest, 8) IN IF ~tradingReferencePriceOptional.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(tradingReferencePriceOptional.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId                    |-> securityId.value,
         matchEventIndicator           |-> matchEventIndicator.value,
         priceBandType                 |-> priceBandType.value,
         priceLimitType                |-> priceLimitType.value,
         priceBandMidpointPriceType    |-> priceBandMidpointPriceType.value,
         lowLimitPrice                 |-> lowLimitPrice.value,
         highLimitPrice                |-> highLimitPrice.value,
         tradingReferencePriceOptional |-> tradingReferencePriceOptional.value,
         mdEntryTimestamp              |-> mdEntryTimestamp.value,
         rptSeq                        |-> rptSeq.value ], rptSeq.rest)

ZeroPriceBandMessage ==
    [ securityId                    |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator           |-> [i \in 1 .. 1 |-> 0],
      priceBandType                 |-> [i \in 1 .. 1 |-> 0],
      priceLimitType                |-> [i \in 1 .. 1 |-> 0],
      priceBandMidpointPriceType    |-> [i \in 1 .. 1 |-> 0],
      lowLimitPrice                 |-> [i \in 1 .. 8 |-> 0],
      highLimitPrice                |-> [i \in 1 .. 8 |-> 0],
      tradingReferencePriceOptional |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp              |-> [i \in 1 .. 8 |-> 0],
      rptSeq                        |-> [i \in 1 .. 4 |-> 0] ]

(* Price Band Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceBandMessage ==
    { ZeroPriceBandMessage }
        \cup { [ZeroPriceBandMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroPriceBandMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroPriceBandMessage EXCEPT !.priceBandType = one] : one \in Sample(1) }
        \cup { [ZeroPriceBandMessage EXCEPT !.priceLimitType = one] : one \in Sample(1) }
        \cup { [ZeroPriceBandMessage EXCEPT !.priceBandMidpointPriceType = one] : one \in Sample(1) }
        \cup { [ZeroPriceBandMessage EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroPriceBandMessage EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroPriceBandMessage EXCEPT !.tradingReferencePriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroPriceBandMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroPriceBandMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* High Price Message: 32 bytes                                            *)
(***************************************************************************)

HighPriceMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      mdUpdateAction      : Sample(1),
      tradeDate           : Sample(2),
      mdFuturePrice       : Sample(8),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeHighPriceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.mdUpdateAction
        \o message.tradeDate
        \o message.mdFuturePrice
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeHighPriceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(matchEventIndicator.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(mdUpdateAction.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(tradeDate.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(mdFuturePrice.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         mdUpdateAction      |-> mdUpdateAction.value,
         tradeDate           |-> tradeDate.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroHighPriceMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction      |-> [i \in 1 .. 1 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* High Price Message at zero, then each field in turn at the values it is checked at *)
CheckedHighPriceMessage ==
    { ZeroHighPriceMessage }
        \cup { [ZeroHighPriceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroHighPriceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroHighPriceMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroHighPriceMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroHighPriceMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroHighPriceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroHighPriceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Low Price Message: 32 bytes                                             *)
(***************************************************************************)

LowPriceMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      mdUpdateAction      : Sample(1),
      tradeDate           : Sample(2),
      mdFuturePrice       : Sample(8),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeLowPriceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.mdUpdateAction
        \o message.tradeDate
        \o message.mdFuturePrice
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeLowPriceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(matchEventIndicator.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(mdUpdateAction.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(tradeDate.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(mdFuturePrice.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         mdUpdateAction      |-> mdUpdateAction.value,
         tradeDate           |-> tradeDate.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroLowPriceMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction      |-> [i \in 1 .. 1 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Low Price Message at zero, then each field in turn at the values it is checked at *)
CheckedLowPriceMessage ==
    { ZeroLowPriceMessage }
        \cup { [ZeroLowPriceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroLowPriceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLowPriceMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroLowPriceMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroLowPriceMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroLowPriceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroLowPriceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Last Trade Price Message: 68 bytes                                      *)
(***************************************************************************)

LastTradePriceMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      tradingSessionId    : Sample(1),
      tradeCondition      : Sample(2),
      mdFuturePrice       : Sample(8),
      mdEntrySize         : Sample(8),
      tradeId             : Sample(4),
      mdEntryBuyer        : Sample(4),
      mdEntrySeller       : Sample(4),
      tradeDate           : Sample(2),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4),
      sellerDays          : Sample(2),
      mdEntryInterestRate : Sample(8),
      trdSubType          : Sample(1),
      padding3            : Sample(3) ]

EncodeLastTradePriceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.tradingSessionId
        \o message.tradeCondition
        \o message.mdFuturePrice
        \o message.mdEntrySize
        \o message.tradeId
        \o message.mdEntryBuyer
        \o message.mdEntrySeller
        \o message.tradeDate
        \o message.mdEntryTimestamp
        \o message.rptSeq
        \o message.sellerDays
        \o message.mdEntryInterestRate
        \o message.trdSubType
        \o message.padding3

DecodeLastTradePriceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchEventIndicator.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(tradingSessionId.rest, 2) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(tradeCondition.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdFuturePrice.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET tradeId == ReadBytes(mdEntrySize.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET mdEntryBuyer == ReadBytes(tradeId.rest, 4) IN IF ~mdEntryBuyer.ok THEN Fail ELSE
    LET mdEntrySeller == ReadBytes(mdEntryBuyer.rest, 4) IN IF ~mdEntrySeller.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(mdEntrySeller.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(tradeDate.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET sellerDays == ReadBytes(rptSeq.rest, 2) IN IF ~sellerDays.ok THEN Fail ELSE
    LET mdEntryInterestRate == ReadBytes(sellerDays.rest, 8) IN IF ~mdEntryInterestRate.ok THEN Fail ELSE
    LET trdSubType == ReadBytes(mdEntryInterestRate.rest, 1) IN IF ~trdSubType.ok THEN Fail ELSE
    LET padding3 == ReadBytes(trdSubType.rest, 3) IN IF ~padding3.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         tradingSessionId    |-> tradingSessionId.value,
         tradeCondition      |-> tradeCondition.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         mdEntrySize         |-> mdEntrySize.value,
         tradeId             |-> tradeId.value,
         mdEntryBuyer        |-> mdEntryBuyer.value,
         mdEntrySeller       |-> mdEntrySeller.value,
         tradeDate           |-> tradeDate.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value,
         sellerDays          |-> sellerDays.value,
         mdEntryInterestRate |-> mdEntryInterestRate.value,
         trdSubType          |-> trdSubType.value,
         padding3            |-> padding3.value ], padding3.rest)

ZeroLastTradePriceMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition      |-> [i \in 1 .. 2 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize         |-> [i \in 1 .. 8 |-> 0],
      tradeId             |-> [i \in 1 .. 4 |-> 0],
      mdEntryBuyer        |-> [i \in 1 .. 4 |-> 0],
      mdEntrySeller       |-> [i \in 1 .. 4 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0],
      sellerDays          |-> [i \in 1 .. 2 |-> 0],
      mdEntryInterestRate |-> [i \in 1 .. 8 |-> 0],
      trdSubType          |-> [i \in 1 .. 1 |-> 0],
      padding3            |-> [i \in 1 .. 3 |-> 0] ]

(* Last Trade Price Message at zero, then each field in turn at the values it is checked at *)
CheckedLastTradePriceMessage ==
    { ZeroLastTradePriceMessage }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.tradeCondition = one] : one \in Sample(2) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.mdEntryBuyer = one] : one \in Sample(4) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.mdEntrySeller = one] : one \in Sample(4) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.sellerDays = one] : one \in Sample(2) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.mdEntryInterestRate = one] : one \in Sample(8) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.trdSubType = one] : one \in Sample(1) }
        \cup { [ZeroLastTradePriceMessage EXCEPT !.padding3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Settlement Price Message: 36 bytes                                      *)
(***************************************************************************)

SettlementPriceMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      offset9Padding1     : Sample(1),
      tradeDate           : Sample(2),
      mdFuturePrice       : Sample(8),
      mdEntryTimestamp    : Sample(8),
      openCloseSettlFlag  : Sample(1),
      priceType           : Sample(1),
      settlPriceType      : Sample(1),
      rptSeq              : Sample(4),
      padding1            : Sample(1) ]

EncodeSettlementPriceMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.offset9Padding1
        \o message.tradeDate
        \o message.mdFuturePrice
        \o message.mdEntryTimestamp
        \o message.openCloseSettlFlag
        \o message.priceType
        \o message.settlPriceType
        \o message.rptSeq
        \o message.padding1

DecodeSettlementPriceMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET offset9Padding1 == ReadBytes(matchEventIndicator.rest, 1) IN IF ~offset9Padding1.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(offset9Padding1.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(tradeDate.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(mdFuturePrice.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdEntryTimestamp.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET priceType == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(priceType.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(settlPriceType.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET padding1 == ReadBytes(rptSeq.rest, 1) IN IF ~padding1.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         offset9Padding1     |-> offset9Padding1.value,
         tradeDate           |-> tradeDate.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         openCloseSettlFlag  |-> openCloseSettlFlag.value,
         priceType           |-> priceType.value,
         settlPriceType      |-> settlPriceType.value,
         rptSeq              |-> rptSeq.value,
         padding1            |-> padding1.value ], padding1.rest)

ZeroSettlementPriceMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      offset9Padding1     |-> [i \in 1 .. 1 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      openCloseSettlFlag  |-> [i \in 1 .. 1 |-> 0],
      priceType           |-> [i \in 1 .. 1 |-> 0],
      settlPriceType      |-> [i \in 1 .. 1 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0],
      padding1            |-> [i \in 1 .. 1 |-> 0] ]

(* Settlement Price Message at zero, then each field in turn at the values it is checked at *)
CheckedSettlementPriceMessage ==
    { ZeroSettlementPriceMessage }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.offset9Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.settlPriceType = one] : one \in Sample(1) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.padding1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Open Interest Message: 32 bytes                                         *)
(***************************************************************************)

OpenInterestMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      offset9Padding1     : Sample(1),
      tradeDate           : Sample(2),
      mdEntrySize         : Sample(8),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeOpenInterestMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.offset9Padding1
        \o message.tradeDate
        \o message.mdEntrySize
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeOpenInterestMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET offset9Padding1 == ReadBytes(matchEventIndicator.rest, 1) IN IF ~offset9Padding1.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(offset9Padding1.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(tradeDate.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(mdEntrySize.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         offset9Padding1     |-> offset9Padding1.value,
         tradeDate           |-> tradeDate.value,
         mdEntrySize         |-> mdEntrySize.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroOpenInterestMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      offset9Padding1     |-> [i \in 1 .. 1 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdEntrySize         |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestMessage ==
    { ZeroOpenInterestMessage }
        \cup { [ZeroOpenInterestMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.offset9Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Snapshot Full Refresh Header Message: 32 bytes                          *)
(***************************************************************************)

SnapshotFullRefreshHeaderMessage ==
    [ securityId             : Sample(8),
      lastMsgSeqNumProcessed : Sample(4),
      totNumReports          : Sample(4),
      totNumBids             : Sample(4),
      totNumOffers           : Sample(4),
      totNumStats            : Sample(2),
      offset26Padding2       : Sample(2),
      lastRptSeq             : Sample(4) ]

EncodeSnapshotFullRefreshHeaderMessage(message) ==
    message.securityId
        \o message.lastMsgSeqNumProcessed
        \o message.totNumReports
        \o message.totNumBids
        \o message.totNumOffers
        \o message.totNumStats
        \o message.offset26Padding2
        \o message.lastRptSeq

DecodeSnapshotFullRefreshHeaderMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET lastMsgSeqNumProcessed == ReadBytes(securityId.rest, 4) IN IF ~lastMsgSeqNumProcessed.ok THEN Fail ELSE
    LET totNumReports == ReadBytes(lastMsgSeqNumProcessed.rest, 4) IN IF ~totNumReports.ok THEN Fail ELSE
    LET totNumBids == ReadBytes(totNumReports.rest, 4) IN IF ~totNumBids.ok THEN Fail ELSE
    LET totNumOffers == ReadBytes(totNumBids.rest, 4) IN IF ~totNumOffers.ok THEN Fail ELSE
    LET totNumStats == ReadBytes(totNumOffers.rest, 2) IN IF ~totNumStats.ok THEN Fail ELSE
    LET offset26Padding2 == ReadBytes(totNumStats.rest, 2) IN IF ~offset26Padding2.ok THEN Fail ELSE
    LET lastRptSeq == ReadBytes(offset26Padding2.rest, 4) IN IF ~lastRptSeq.ok THEN Fail ELSE
    Ok([ securityId             |-> securityId.value,
         lastMsgSeqNumProcessed |-> lastMsgSeqNumProcessed.value,
         totNumReports          |-> totNumReports.value,
         totNumBids             |-> totNumBids.value,
         totNumOffers           |-> totNumOffers.value,
         totNumStats            |-> totNumStats.value,
         offset26Padding2       |-> offset26Padding2.value,
         lastRptSeq             |-> lastRptSeq.value ], lastRptSeq.rest)

ZeroSnapshotFullRefreshHeaderMessage ==
    [ securityId             |-> [i \in 1 .. 8 |-> 0],
      lastMsgSeqNumProcessed |-> [i \in 1 .. 4 |-> 0],
      totNumReports          |-> [i \in 1 .. 4 |-> 0],
      totNumBids             |-> [i \in 1 .. 4 |-> 0],
      totNumOffers           |-> [i \in 1 .. 4 |-> 0],
      totNumStats            |-> [i \in 1 .. 2 |-> 0],
      offset26Padding2       |-> [i \in 1 .. 2 |-> 0],
      lastRptSeq             |-> [i \in 1 .. 4 |-> 0] ]

(* Snapshot Full Refresh Header Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshHeaderMessage ==
    { ZeroSnapshotFullRefreshHeaderMessage }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.lastMsgSeqNumProcessed = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.totNumReports = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.totNumBids = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.totNumOffers = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.totNumStats = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.offset26Padding2 = one] : one \in Sample(2) }
        \cup { [ZeroSnapshotFullRefreshHeaderMessage EXCEPT !.lastRptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Mbo Message: 64 bytes                                             *)
(***************************************************************************)

OrderMboMessage ==
    [ securityId                     : Sample(8),
      matchEventIndicator            : Sample(1),
      mdUpdateAction                 : Sample(1),
      mdEntryType                    : Sample(1),
      offset11Padding1               : Sample(1),
      mdCorporateOffsetPriceOptional : Sample(8),
      mdEntrySize                    : Sample(8),
      mdEntryPositionNo              : Sample(4),
      enteringFirm                   : Sample(4),
      mdInsertTimestamp              : Sample(8),
      secondaryOrderId               : Sample(8),
      rptSeq                         : Sample(4),
      mdEntryTimestamp               : Sample(8) ]

EncodeOrderMboMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.mdUpdateAction
        \o message.mdEntryType
        \o message.offset11Padding1
        \o message.mdCorporateOffsetPriceOptional
        \o message.mdEntrySize
        \o message.mdEntryPositionNo
        \o message.enteringFirm
        \o message.mdInsertTimestamp
        \o message.secondaryOrderId
        \o message.rptSeq
        \o message.mdEntryTimestamp

DecodeOrderMboMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(matchEventIndicator.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET offset11Padding1 == ReadBytes(mdEntryType.rest, 1) IN IF ~offset11Padding1.ok THEN Fail ELSE
    LET mdCorporateOffsetPriceOptional == ReadBytes(offset11Padding1.rest, 8) IN IF ~mdCorporateOffsetPriceOptional.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdCorporateOffsetPriceOptional.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(mdEntrySize.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET enteringFirm == ReadBytes(mdEntryPositionNo.rest, 4) IN IF ~enteringFirm.ok THEN Fail ELSE
    LET mdInsertTimestamp == ReadBytes(enteringFirm.rest, 8) IN IF ~mdInsertTimestamp.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(mdInsertTimestamp.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(secondaryOrderId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(rptSeq.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    Ok([ securityId                     |-> securityId.value,
         matchEventIndicator            |-> matchEventIndicator.value,
         mdUpdateAction                 |-> mdUpdateAction.value,
         mdEntryType                    |-> mdEntryType.value,
         offset11Padding1               |-> offset11Padding1.value,
         mdCorporateOffsetPriceOptional |-> mdCorporateOffsetPriceOptional.value,
         mdEntrySize                    |-> mdEntrySize.value,
         mdEntryPositionNo              |-> mdEntryPositionNo.value,
         enteringFirm                   |-> enteringFirm.value,
         mdInsertTimestamp              |-> mdInsertTimestamp.value,
         secondaryOrderId               |-> secondaryOrderId.value,
         rptSeq                         |-> rptSeq.value,
         mdEntryTimestamp               |-> mdEntryTimestamp.value ], mdEntryTimestamp.rest)

ZeroOrderMboMessage ==
    [ securityId                     |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator            |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction                 |-> [i \in 1 .. 1 |-> 0],
      mdEntryType                    |-> [i \in 1 .. 1 |-> 0],
      offset11Padding1               |-> [i \in 1 .. 1 |-> 0],
      mdCorporateOffsetPriceOptional |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize                    |-> [i \in 1 .. 8 |-> 0],
      mdEntryPositionNo              |-> [i \in 1 .. 4 |-> 0],
      enteringFirm                   |-> [i \in 1 .. 4 |-> 0],
      mdInsertTimestamp              |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId               |-> [i \in 1 .. 8 |-> 0],
      rptSeq                         |-> [i \in 1 .. 4 |-> 0],
      mdEntryTimestamp               |-> [i \in 1 .. 8 |-> 0] ]

(* Order Mbo Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderMboMessage ==
    { ZeroOrderMboMessage }
        \cup { [ZeroOrderMboMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMboMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderMboMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroOrderMboMessage EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroOrderMboMessage EXCEPT !.offset11Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderMboMessage EXCEPT !.mdCorporateOffsetPriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroOrderMboMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroOrderMboMessage EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroOrderMboMessage EXCEPT !.enteringFirm = one] : one \in Sample(4) }
        \cup { [ZeroOrderMboMessage EXCEPT !.mdInsertTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderMboMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderMboMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroOrderMboMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Delete Order Mbo Message: 44 bytes                                      *)
(***************************************************************************)

DeleteOrderMboMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      offset9Padding1     : Sample(1),
      mdEntryType         : Sample(1),
      offset11Padding1    : Sample(1),
      mdEntryPositionNo   : Sample(4),
      mdEntrySizeOptional : Sample(8),
      secondaryOrderId    : Sample(8),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeDeleteOrderMboMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.offset9Padding1
        \o message.mdEntryType
        \o message.offset11Padding1
        \o message.mdEntryPositionNo
        \o message.mdEntrySizeOptional
        \o message.secondaryOrderId
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeDeleteOrderMboMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET offset9Padding1 == ReadBytes(matchEventIndicator.rest, 1) IN IF ~offset9Padding1.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(offset9Padding1.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET offset11Padding1 == ReadBytes(mdEntryType.rest, 1) IN IF ~offset11Padding1.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(offset11Padding1.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPositionNo.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(mdEntrySizeOptional.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(secondaryOrderId.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         offset9Padding1     |-> offset9Padding1.value,
         mdEntryType         |-> mdEntryType.value,
         offset11Padding1    |-> offset11Padding1.value,
         mdEntryPositionNo   |-> mdEntryPositionNo.value,
         mdEntrySizeOptional |-> mdEntrySizeOptional.value,
         secondaryOrderId    |-> secondaryOrderId.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroDeleteOrderMboMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      offset9Padding1     |-> [i \in 1 .. 1 |-> 0],
      mdEntryType         |-> [i \in 1 .. 1 |-> 0],
      offset11Padding1    |-> [i \in 1 .. 1 |-> 0],
      mdEntryPositionNo   |-> [i \in 1 .. 4 |-> 0],
      mdEntrySizeOptional |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId    |-> [i \in 1 .. 8 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Delete Order Mbo Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMboMessage ==
    { ZeroDeleteOrderMboMessage }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.offset9Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.offset11Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMboMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Mass Delete Orders Mbo Message: 28 bytes                                *)
(***************************************************************************)

MassDeleteOrdersMboMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      mdUpdateAction      : Sample(1),
      mdEntryType         : Sample(1),
      offset11Padding1    : Sample(1),
      mdEntryPositionNo   : Sample(4),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeMassDeleteOrdersMboMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.mdUpdateAction
        \o message.mdEntryType
        \o message.offset11Padding1
        \o message.mdEntryPositionNo
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeMassDeleteOrdersMboMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(matchEventIndicator.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET offset11Padding1 == ReadBytes(mdEntryType.rest, 1) IN IF ~offset11Padding1.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(offset11Padding1.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(mdEntryPositionNo.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         mdUpdateAction      |-> mdUpdateAction.value,
         mdEntryType         |-> mdEntryType.value,
         offset11Padding1    |-> offset11Padding1.value,
         mdEntryPositionNo   |-> mdEntryPositionNo.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroMassDeleteOrdersMboMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      mdUpdateAction      |-> [i \in 1 .. 1 |-> 0],
      mdEntryType         |-> [i \in 1 .. 1 |-> 0],
      offset11Padding1    |-> [i \in 1 .. 1 |-> 0],
      mdEntryPositionNo   |-> [i \in 1 .. 4 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Mass Delete Orders Mbo Message at zero, then each field in turn at the values it is checked at *)
CheckedMassDeleteOrdersMboMessage ==
    { ZeroMassDeleteOrdersMboMessage }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.offset11Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMassDeleteOrdersMboMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Message: 56 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      tradingSessionId    : Sample(1),
      tradeCondition      : Sample(2),
      mdFuturePrice       : Sample(8),
      mdEntrySize         : Sample(8),
      tradeId             : Sample(4),
      mdEntryBuyer        : Sample(4),
      mdEntrySeller       : Sample(4),
      tradeDate           : Sample(2),
      trdSubType          : Sample(1),
      offset43Padding1    : Sample(1),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeTradeMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.tradingSessionId
        \o message.tradeCondition
        \o message.mdFuturePrice
        \o message.mdEntrySize
        \o message.tradeId
        \o message.mdEntryBuyer
        \o message.mdEntrySeller
        \o message.tradeDate
        \o message.trdSubType
        \o message.offset43Padding1
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeTradeMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchEventIndicator.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(tradingSessionId.rest, 2) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(tradeCondition.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdFuturePrice.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET tradeId == ReadBytes(mdEntrySize.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET mdEntryBuyer == ReadBytes(tradeId.rest, 4) IN IF ~mdEntryBuyer.ok THEN Fail ELSE
    LET mdEntrySeller == ReadBytes(mdEntryBuyer.rest, 4) IN IF ~mdEntrySeller.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(mdEntrySeller.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET trdSubType == ReadBytes(tradeDate.rest, 1) IN IF ~trdSubType.ok THEN Fail ELSE
    LET offset43Padding1 == ReadBytes(trdSubType.rest, 1) IN IF ~offset43Padding1.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(offset43Padding1.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         tradingSessionId    |-> tradingSessionId.value,
         tradeCondition      |-> tradeCondition.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         mdEntrySize         |-> mdEntrySize.value,
         tradeId             |-> tradeId.value,
         mdEntryBuyer        |-> mdEntryBuyer.value,
         mdEntrySeller       |-> mdEntrySeller.value,
         tradeDate           |-> tradeDate.value,
         trdSubType          |-> trdSubType.value,
         offset43Padding1    |-> offset43Padding1.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroTradeMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition      |-> [i \in 1 .. 2 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize         |-> [i \in 1 .. 8 |-> 0],
      tradeId             |-> [i \in 1 .. 4 |-> 0],
      mdEntryBuyer        |-> [i \in 1 .. 4 |-> 0],
      mdEntrySeller       |-> [i \in 1 .. 4 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      trdSubType          |-> [i \in 1 .. 1 |-> 0],
      offset43Padding1    |-> [i \in 1 .. 1 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeCondition = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.mdEntryBuyer = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.mdEntrySeller = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.trdSubType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.offset43Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Forward Trade Message: 68 bytes                                         *)
(***************************************************************************)

ForwardTradeMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      tradingSessionId    : Sample(1),
      tradeCondition      : Sample(2),
      mdFuturePrice       : Sample(8),
      mdEntrySize         : Sample(8),
      tradeId             : Sample(4),
      mdEntryBuyer        : Sample(4),
      mdEntrySeller       : Sample(4),
      tradeDate           : Sample(2),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4),
      sellerDays          : Sample(2),
      mdEntryInterestRate : Sample(8),
      trdSubType          : Sample(1),
      padding3            : Sample(3) ]

EncodeForwardTradeMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.tradingSessionId
        \o message.tradeCondition
        \o message.mdFuturePrice
        \o message.mdEntrySize
        \o message.tradeId
        \o message.mdEntryBuyer
        \o message.mdEntrySeller
        \o message.tradeDate
        \o message.mdEntryTimestamp
        \o message.rptSeq
        \o message.sellerDays
        \o message.mdEntryInterestRate
        \o message.trdSubType
        \o message.padding3

DecodeForwardTradeMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchEventIndicator.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(tradingSessionId.rest, 2) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(tradeCondition.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdFuturePrice.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET tradeId == ReadBytes(mdEntrySize.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET mdEntryBuyer == ReadBytes(tradeId.rest, 4) IN IF ~mdEntryBuyer.ok THEN Fail ELSE
    LET mdEntrySeller == ReadBytes(mdEntryBuyer.rest, 4) IN IF ~mdEntrySeller.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(mdEntrySeller.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(tradeDate.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET sellerDays == ReadBytes(rptSeq.rest, 2) IN IF ~sellerDays.ok THEN Fail ELSE
    LET mdEntryInterestRate == ReadBytes(sellerDays.rest, 8) IN IF ~mdEntryInterestRate.ok THEN Fail ELSE
    LET trdSubType == ReadBytes(mdEntryInterestRate.rest, 1) IN IF ~trdSubType.ok THEN Fail ELSE
    LET padding3 == ReadBytes(trdSubType.rest, 3) IN IF ~padding3.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         tradingSessionId    |-> tradingSessionId.value,
         tradeCondition      |-> tradeCondition.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         mdEntrySize         |-> mdEntrySize.value,
         tradeId             |-> tradeId.value,
         mdEntryBuyer        |-> mdEntryBuyer.value,
         mdEntrySeller       |-> mdEntrySeller.value,
         tradeDate           |-> tradeDate.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value,
         sellerDays          |-> sellerDays.value,
         mdEntryInterestRate |-> mdEntryInterestRate.value,
         trdSubType          |-> trdSubType.value,
         padding3            |-> padding3.value ], padding3.rest)

ZeroForwardTradeMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId    |-> [i \in 1 .. 1 |-> 0],
      tradeCondition      |-> [i \in 1 .. 2 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize         |-> [i \in 1 .. 8 |-> 0],
      tradeId             |-> [i \in 1 .. 4 |-> 0],
      mdEntryBuyer        |-> [i \in 1 .. 4 |-> 0],
      mdEntrySeller       |-> [i \in 1 .. 4 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0],
      sellerDays          |-> [i \in 1 .. 2 |-> 0],
      mdEntryInterestRate |-> [i \in 1 .. 8 |-> 0],
      trdSubType          |-> [i \in 1 .. 1 |-> 0],
      padding3            |-> [i \in 1 .. 3 |-> 0] ]

(* Forward Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedForwardTradeMessage ==
    { ZeroForwardTradeMessage }
        \cup { [ZeroForwardTradeMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.tradeCondition = one] : one \in Sample(2) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.mdEntryBuyer = one] : one \in Sample(4) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.mdEntrySeller = one] : one \in Sample(4) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.sellerDays = one] : one \in Sample(2) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.mdEntryInterestRate = one] : one \in Sample(8) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.trdSubType = one] : one \in Sample(1) }
        \cup { [ZeroForwardTradeMessage EXCEPT !.padding3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Execution Summary Message: 64 bytes                                     *)
(***************************************************************************)

ExecutionSummaryMessage ==
    [ securityId       : Sample(8),
      offset8Padding2  : Sample(2),
      aggressorSide    : Sample(1),
      offset11Padding1 : Sample(1),
      lastPx           : Sample(8),
      fillQty          : Sample(8),
      tradedHiddenQty  : Sample(8),
      cxlQty           : Sample(8),
      aggressorTime    : Sample(8),
      rptSeq           : Sample(4),
      mdEntryTimestamp : Sample(8) ]

EncodeExecutionSummaryMessage(message) ==
    message.securityId
        \o message.offset8Padding2
        \o message.aggressorSide
        \o message.offset11Padding1
        \o message.lastPx
        \o message.fillQty
        \o message.tradedHiddenQty
        \o message.cxlQty
        \o message.aggressorTime
        \o message.rptSeq
        \o message.mdEntryTimestamp

DecodeExecutionSummaryMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET offset8Padding2 == ReadBytes(securityId.rest, 2) IN IF ~offset8Padding2.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(offset8Padding2.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET offset11Padding1 == ReadBytes(aggressorSide.rest, 1) IN IF ~offset11Padding1.ok THEN Fail ELSE
    LET lastPx == ReadBytes(offset11Padding1.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET fillQty == ReadBytes(lastPx.rest, 8) IN IF ~fillQty.ok THEN Fail ELSE
    LET tradedHiddenQty == ReadBytes(fillQty.rest, 8) IN IF ~tradedHiddenQty.ok THEN Fail ELSE
    LET cxlQty == ReadBytes(tradedHiddenQty.rest, 8) IN IF ~cxlQty.ok THEN Fail ELSE
    LET aggressorTime == ReadBytes(cxlQty.rest, 8) IN IF ~aggressorTime.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(aggressorTime.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(rptSeq.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    Ok([ securityId       |-> securityId.value,
         offset8Padding2  |-> offset8Padding2.value,
         aggressorSide    |-> aggressorSide.value,
         offset11Padding1 |-> offset11Padding1.value,
         lastPx           |-> lastPx.value,
         fillQty          |-> fillQty.value,
         tradedHiddenQty  |-> tradedHiddenQty.value,
         cxlQty           |-> cxlQty.value,
         aggressorTime    |-> aggressorTime.value,
         rptSeq           |-> rptSeq.value,
         mdEntryTimestamp |-> mdEntryTimestamp.value ], mdEntryTimestamp.rest)

ZeroExecutionSummaryMessage ==
    [ securityId       |-> [i \in 1 .. 8 |-> 0],
      offset8Padding2  |-> [i \in 1 .. 2 |-> 0],
      aggressorSide    |-> [i \in 1 .. 1 |-> 0],
      offset11Padding1 |-> [i \in 1 .. 1 |-> 0],
      lastPx           |-> [i \in 1 .. 8 |-> 0],
      fillQty          |-> [i \in 1 .. 8 |-> 0],
      tradedHiddenQty  |-> [i \in 1 .. 8 |-> 0],
      cxlQty           |-> [i \in 1 .. 8 |-> 0],
      aggressorTime    |-> [i \in 1 .. 8 |-> 0],
      rptSeq           |-> [i \in 1 .. 4 |-> 0],
      mdEntryTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Execution Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionSummaryMessage ==
    { ZeroExecutionSummaryMessage }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.offset8Padding2 = one] : one \in Sample(2) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.offset11Padding1 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.fillQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.tradedHiddenQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.cxlQty = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.aggressorTime = one] : one \in Sample(8) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Execution Statistics Message: 52 bytes                                  *)
(***************************************************************************)

ExecutionStatisticsMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      tradingSessionId    : Sample(1),
      tradeDate           : Sample(2),
      tradeVolume         : Sample(8),
      vwapPx              : Sample(8),
      netChgPrevDay       : Sample(8),
      numberOfTrades      : Sample(4),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeExecutionStatisticsMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.tradingSessionId
        \o message.tradeDate
        \o message.tradeVolume
        \o message.vwapPx
        \o message.netChgPrevDay
        \o message.numberOfTrades
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeExecutionStatisticsMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchEventIndicator.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(tradingSessionId.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradeDate.rest, 8) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET vwapPx == ReadBytes(tradeVolume.rest, 8) IN IF ~vwapPx.ok THEN Fail ELSE
    LET netChgPrevDay == ReadBytes(vwapPx.rest, 8) IN IF ~netChgPrevDay.ok THEN Fail ELSE
    LET numberOfTrades == ReadBytes(netChgPrevDay.rest, 4) IN IF ~numberOfTrades.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(numberOfTrades.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         tradingSessionId    |-> tradingSessionId.value,
         tradeDate           |-> tradeDate.value,
         tradeVolume         |-> tradeVolume.value,
         vwapPx              |-> vwapPx.value,
         netChgPrevDay       |-> netChgPrevDay.value,
         numberOfTrades      |-> numberOfTrades.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroExecutionStatisticsMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId    |-> [i \in 1 .. 1 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      tradeVolume         |-> [i \in 1 .. 8 |-> 0],
      vwapPx              |-> [i \in 1 .. 8 |-> 0],
      netChgPrevDay       |-> [i \in 1 .. 8 |-> 0],
      numberOfTrades      |-> [i \in 1 .. 4 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Execution Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionStatisticsMessage ==
    { ZeroExecutionStatisticsMessage }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.tradeVolume = one] : one \in Sample(8) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.vwapPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.netChgPrevDay = one] : one \in Sample(8) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.numberOfTrades = one] : one \in Sample(4) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroExecutionStatisticsMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Bust Message: 48 bytes                                            *)
(***************************************************************************)

TradeBustMessage ==
    [ securityId          : Sample(8),
      matchEventIndicator : Sample(1),
      tradingSessionId    : Sample(1),
      offset10Padding2    : Sample(2),
      mdFuturePrice       : Sample(8),
      mdEntrySize         : Sample(8),
      tradeId             : Sample(4),
      tradeDate           : Sample(2),
      offset34Padding2    : Sample(2),
      mdEntryTimestamp    : Sample(8),
      rptSeq              : Sample(4) ]

EncodeTradeBustMessage(message) ==
    message.securityId
        \o message.matchEventIndicator
        \o message.tradingSessionId
        \o message.offset10Padding2
        \o message.mdFuturePrice
        \o message.mdEntrySize
        \o message.tradeId
        \o message.tradeDate
        \o message.offset34Padding2
        \o message.mdEntryTimestamp
        \o message.rptSeq

DecodeTradeBustMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(securityId.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(matchEventIndicator.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET offset10Padding2 == ReadBytes(tradingSessionId.rest, 2) IN IF ~offset10Padding2.ok THEN Fail ELSE
    LET mdFuturePrice == ReadBytes(offset10Padding2.rest, 8) IN IF ~mdFuturePrice.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdFuturePrice.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET tradeId == ReadBytes(mdEntrySize.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(tradeId.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET offset34Padding2 == ReadBytes(tradeDate.rest, 2) IN IF ~offset34Padding2.ok THEN Fail ELSE
    LET mdEntryTimestamp == ReadBytes(offset34Padding2.rest, 8) IN IF ~mdEntryTimestamp.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTimestamp.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    Ok([ securityId          |-> securityId.value,
         matchEventIndicator |-> matchEventIndicator.value,
         tradingSessionId    |-> tradingSessionId.value,
         offset10Padding2    |-> offset10Padding2.value,
         mdFuturePrice       |-> mdFuturePrice.value,
         mdEntrySize         |-> mdEntrySize.value,
         tradeId             |-> tradeId.value,
         tradeDate           |-> tradeDate.value,
         offset34Padding2    |-> offset34Padding2.value,
         mdEntryTimestamp    |-> mdEntryTimestamp.value,
         rptSeq              |-> rptSeq.value ], rptSeq.rest)

ZeroTradeBustMessage ==
    [ securityId          |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId    |-> [i \in 1 .. 1 |-> 0],
      offset10Padding2    |-> [i \in 1 .. 2 |-> 0],
      mdFuturePrice       |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize         |-> [i \in 1 .. 8 |-> 0],
      tradeId             |-> [i \in 1 .. 4 |-> 0],
      tradeDate           |-> [i \in 1 .. 2 |-> 0],
      offset34Padding2    |-> [i \in 1 .. 2 |-> 0],
      mdEntryTimestamp    |-> [i \in 1 .. 8 |-> 0],
      rptSeq              |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Bust Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBustMessage ==
    { ZeroTradeBustMessage }
        \cup { [ZeroTradeBustMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustMessage EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustMessage EXCEPT !.offset10Padding2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeBustMessage EXCEPT !.mdFuturePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustMessage EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeBustMessage EXCEPT !.offset34Padding2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeBustMessage EXCEPT !.mdEntryTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }

(***************************************************************************)
(* Md Entries Group: 41 bytes                                              *)
(***************************************************************************)

MdEntriesGroup ==
    [ mdCorporateOffsetPriceOptional : Sample(8),
      mdEntrySize                    : Sample(8),
      mdEntryPositionNo              : Sample(4),
      enteringFirm                   : Sample(4),
      mdInsertTimestamp              : Sample(8),
      secondaryOrderId               : Sample(8),
      mdEntryType                    : Sample(1) ]

EncodeMdEntriesGroup(message) ==
    message.mdCorporateOffsetPriceOptional
        \o message.mdEntrySize
        \o message.mdEntryPositionNo
        \o message.enteringFirm
        \o message.mdInsertTimestamp
        \o message.secondaryOrderId
        \o message.mdEntryType

DecodeMdEntriesGroup(bytes) ==
    LET mdCorporateOffsetPriceOptional == ReadBytes(bytes, 8) IN IF ~mdCorporateOffsetPriceOptional.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdCorporateOffsetPriceOptional.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(mdEntrySize.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET enteringFirm == ReadBytes(mdEntryPositionNo.rest, 4) IN IF ~enteringFirm.ok THEN Fail ELSE
    LET mdInsertTimestamp == ReadBytes(enteringFirm.rest, 8) IN IF ~mdInsertTimestamp.ok THEN Fail ELSE
    LET secondaryOrderId == ReadBytes(mdInsertTimestamp.rest, 8) IN IF ~secondaryOrderId.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(secondaryOrderId.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    Ok([ mdCorporateOffsetPriceOptional |-> mdCorporateOffsetPriceOptional.value,
         mdEntrySize                    |-> mdEntrySize.value,
         mdEntryPositionNo              |-> mdEntryPositionNo.value,
         enteringFirm                   |-> enteringFirm.value,
         mdInsertTimestamp              |-> mdInsertTimestamp.value,
         secondaryOrderId               |-> secondaryOrderId.value,
         mdEntryType                    |-> mdEntryType.value ], mdEntryType.rest)

ZeroMdEntriesGroup ==
    [ mdCorporateOffsetPriceOptional |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize                    |-> [i \in 1 .. 8 |-> 0],
      mdEntryPositionNo              |-> [i \in 1 .. 4 |-> 0],
      enteringFirm                   |-> [i \in 1 .. 4 |-> 0],
      mdInsertTimestamp              |-> [i \in 1 .. 8 |-> 0],
      secondaryOrderId               |-> [i \in 1 .. 8 |-> 0],
      mdEntryType                    |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedMdEntriesGroup ==
    { ZeroMdEntriesGroup }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdCorporateOffsetPriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.enteringFirm = one] : one \in Sample(4) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdInsertTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.secondaryOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMdEntriesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }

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
    [ blockLength    : Sample(2),
      mdEntriesGroup : SampleLists(OneMdEntriesGroup) ]

EncodeMdEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.mdEntriesGroup), 1)
        \o EncodeMdEntriesGroupList(message.mdEntriesGroup)

DecodeMdEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mdEntriesGroup == ReadMdEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~mdEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength    |-> blockLength.value,
         mdEntriesGroup |-> mdEntriesGroup.value ], mdEntriesGroup.rest)

ZeroMdEntriesGroups ==
    [ blockLength    |-> [i \in 1 .. 2 |-> 0],
      mdEntriesGroup |-> << >> ]

(* Md Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedMdEntriesGroups ==
    { ZeroMdEntriesGroups }
        \cup { [ZeroMdEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMdEntriesGroups EXCEPT !.mdEntriesGroup = one] : one \in SampleLists(OneMdEntriesGroup) }

(***************************************************************************)
(* Snapshot Full Refresh Orders Mbo Message                                *)
(***************************************************************************)

SnapshotFullRefreshOrdersMboMessage ==
    [ securityId      : Sample(8),
      mdEntriesGroups : MdEntriesGroups ]

EncodeSnapshotFullRefreshOrdersMboMessage(message) ==
    message.securityId
        \o EncodeMdEntriesGroups(message.mdEntriesGroups)

DecodeSnapshotFullRefreshOrdersMboMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET mdEntriesGroups == DecodeMdEntriesGroups(securityId.rest) IN IF ~mdEntriesGroups.ok THEN Fail ELSE
    Ok([ securityId      |-> securityId.value,
         mdEntriesGroups |-> mdEntriesGroups.value ], mdEntriesGroups.rest)

ZeroSnapshotFullRefreshOrdersMboMessage ==
    [ securityId      |-> [i \in 1 .. 8 |-> 0],
      mdEntriesGroups |-> ZeroMdEntriesGroups ]

(* Snapshot Full Refresh Orders Mbo Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotFullRefreshOrdersMboMessage ==
    { ZeroSnapshotFullRefreshOrdersMboMessage }
        \cup { [ZeroSnapshotFullRefreshOrdersMboMessage EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotFullRefreshOrdersMboMessage EXCEPT !.mdEntriesGroups = one] : one \in CheckedMdEntriesGroups }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

SequenceResetMessageCode == 1  \* 0x01
SequenceMessageCode == 2  \* 0x02
EmptyBookMessageCode == 9  \* 0x09
ChannelResetMessageCode == 11  \* 0x0b
SecurityStatusMessageCode == 3  \* 0x03
SecurityGroupPhaseMessageCode == 10  \* 0x0a
DeprecatedSecurityDefinitionMessageCode == 4  \* 0x04
SecurityDefinitionMessageCode == 12  \* 0x0c
NewsMessageCode == 5  \* 0x05
OpeningPriceMessageCode == 15  \* 0x0f
TheoreticalOpeningPriceMessageCode == 16  \* 0x10
ClosingPriceMessageCode == 17  \* 0x11
AuctionImbalanceMessageCode == 19  \* 0x13
DeprecatedPriceBandMessageCode == 20  \* 0x14
QuantityBandMessageCode == 21  \* 0x15
PriceBandMessageCode == 22  \* 0x16
HighPriceMessageCode == 24  \* 0x18
LowPriceMessageCode == 25  \* 0x19
LastTradePriceMessageCode == 27  \* 0x1b
SettlementPriceMessageCode == 28  \* 0x1c
OpenInterestMessageCode == 29  \* 0x1d
SnapshotFullRefreshHeaderMessageCode == 30  \* 0x1e
OrderMboMessageCode == 50  \* 0x32
DeleteOrderMboMessageCode == 51  \* 0x33
MassDeleteOrdersMboMessageCode == 52  \* 0x34
TradeMessageCode == 53  \* 0x35
ForwardTradeMessageCode == 54  \* 0x36
ExecutionSummaryMessageCode == 55  \* 0x37
ExecutionStatisticsMessageCode == 56  \* 0x38
TradeBustMessageCode == 57  \* 0x39
SnapshotFullRefreshOrdersMboMessageCode == 71  \* 0x47

Payload ==
    [ tag : {SequenceResetMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SequenceMessageCode}, body : SequenceMessage ]
        \cup [ tag : {EmptyBookMessageCode}, body : EmptyBookMessage ]
        \cup [ tag : {ChannelResetMessageCode}, body : ChannelResetMessage ]
        \cup [ tag : {SecurityStatusMessageCode}, body : SecurityStatusMessage ]
        \cup [ tag : {SecurityGroupPhaseMessageCode}, body : SecurityGroupPhaseMessage ]
        \cup [ tag : {DeprecatedSecurityDefinitionMessageCode}, body : DeprecatedSecurityDefinitionMessage ]
        \cup [ tag : {SecurityDefinitionMessageCode}, body : SecurityDefinitionMessage ]
        \cup [ tag : {NewsMessageCode}, body : NewsMessage ]
        \cup [ tag : {OpeningPriceMessageCode}, body : OpeningPriceMessage ]
        \cup [ tag : {TheoreticalOpeningPriceMessageCode}, body : TheoreticalOpeningPriceMessage ]
        \cup [ tag : {ClosingPriceMessageCode}, body : ClosingPriceMessage ]
        \cup [ tag : {AuctionImbalanceMessageCode}, body : AuctionImbalanceMessage ]
        \cup [ tag : {DeprecatedPriceBandMessageCode}, body : DeprecatedPriceBandMessage ]
        \cup [ tag : {QuantityBandMessageCode}, body : QuantityBandMessage ]
        \cup [ tag : {PriceBandMessageCode}, body : PriceBandMessage ]
        \cup [ tag : {HighPriceMessageCode}, body : HighPriceMessage ]
        \cup [ tag : {LowPriceMessageCode}, body : LowPriceMessage ]
        \cup [ tag : {LastTradePriceMessageCode}, body : LastTradePriceMessage ]
        \cup [ tag : {SettlementPriceMessageCode}, body : SettlementPriceMessage ]
        \cup [ tag : {OpenInterestMessageCode}, body : OpenInterestMessage ]
        \cup [ tag : {SnapshotFullRefreshHeaderMessageCode}, body : SnapshotFullRefreshHeaderMessage ]
        \cup [ tag : {OrderMboMessageCode}, body : OrderMboMessage ]
        \cup [ tag : {DeleteOrderMboMessageCode}, body : DeleteOrderMboMessage ]
        \cup [ tag : {MassDeleteOrdersMboMessageCode}, body : MassDeleteOrdersMboMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {ForwardTradeMessageCode}, body : ForwardTradeMessage ]
        \cup [ tag : {ExecutionSummaryMessageCode}, body : ExecutionSummaryMessage ]
        \cup [ tag : {ExecutionStatisticsMessageCode}, body : ExecutionStatisticsMessage ]
        \cup [ tag : {TradeBustMessageCode}, body : TradeBustMessage ]
        \cup [ tag : {SnapshotFullRefreshOrdersMboMessageCode}, body : SnapshotFullRefreshOrdersMboMessage ]

EncodePayload(message) ==
    CASE message.tag = SequenceResetMessageCode -> << >>
      [] message.tag = SequenceMessageCode -> EncodeSequenceMessage(message.body)
      [] message.tag = EmptyBookMessageCode -> EncodeEmptyBookMessage(message.body)
      [] message.tag = ChannelResetMessageCode -> EncodeChannelResetMessage(message.body)
      [] message.tag = SecurityStatusMessageCode -> EncodeSecurityStatusMessage(message.body)
      [] message.tag = SecurityGroupPhaseMessageCode -> EncodeSecurityGroupPhaseMessage(message.body)
      [] message.tag = DeprecatedSecurityDefinitionMessageCode -> EncodeDeprecatedSecurityDefinitionMessage(message.body)
      [] message.tag = SecurityDefinitionMessageCode -> EncodeSecurityDefinitionMessage(message.body)
      [] message.tag = NewsMessageCode -> EncodeNewsMessage(message.body)
      [] message.tag = OpeningPriceMessageCode -> EncodeOpeningPriceMessage(message.body)
      [] message.tag = TheoreticalOpeningPriceMessageCode -> EncodeTheoreticalOpeningPriceMessage(message.body)
      [] message.tag = ClosingPriceMessageCode -> EncodeClosingPriceMessage(message.body)
      [] message.tag = AuctionImbalanceMessageCode -> EncodeAuctionImbalanceMessage(message.body)
      [] message.tag = DeprecatedPriceBandMessageCode -> EncodeDeprecatedPriceBandMessage(message.body)
      [] message.tag = QuantityBandMessageCode -> EncodeQuantityBandMessage(message.body)
      [] message.tag = PriceBandMessageCode -> EncodePriceBandMessage(message.body)
      [] message.tag = HighPriceMessageCode -> EncodeHighPriceMessage(message.body)
      [] message.tag = LowPriceMessageCode -> EncodeLowPriceMessage(message.body)
      [] message.tag = LastTradePriceMessageCode -> EncodeLastTradePriceMessage(message.body)
      [] message.tag = SettlementPriceMessageCode -> EncodeSettlementPriceMessage(message.body)
      [] message.tag = OpenInterestMessageCode -> EncodeOpenInterestMessage(message.body)
      [] message.tag = SnapshotFullRefreshHeaderMessageCode -> EncodeSnapshotFullRefreshHeaderMessage(message.body)
      [] message.tag = OrderMboMessageCode -> EncodeOrderMboMessage(message.body)
      [] message.tag = DeleteOrderMboMessageCode -> EncodeDeleteOrderMboMessage(message.body)
      [] message.tag = MassDeleteOrdersMboMessageCode -> EncodeMassDeleteOrdersMboMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = ForwardTradeMessageCode -> EncodeForwardTradeMessage(message.body)
      [] message.tag = ExecutionSummaryMessageCode -> EncodeExecutionSummaryMessage(message.body)
      [] message.tag = ExecutionStatisticsMessageCode -> EncodeExecutionStatisticsMessage(message.body)
      [] message.tag = TradeBustMessageCode -> EncodeTradeBustMessage(message.body)
      [] message.tag = SnapshotFullRefreshOrdersMboMessageCode -> EncodeSnapshotFullRefreshOrdersMboMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceResetMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = SequenceMessageCode -> DecodeSequenceMessage(bytes)
              [] tag = EmptyBookMessageCode -> DecodeEmptyBookMessage(bytes)
              [] tag = ChannelResetMessageCode -> DecodeChannelResetMessage(bytes)
              [] tag = SecurityStatusMessageCode -> DecodeSecurityStatusMessage(bytes)
              [] tag = SecurityGroupPhaseMessageCode -> DecodeSecurityGroupPhaseMessage(bytes)
              [] tag = DeprecatedSecurityDefinitionMessageCode -> DecodeDeprecatedSecurityDefinitionMessage(bytes)
              [] tag = SecurityDefinitionMessageCode -> DecodeSecurityDefinitionMessage(bytes)
              [] tag = NewsMessageCode -> DecodeNewsMessage(bytes)
              [] tag = OpeningPriceMessageCode -> DecodeOpeningPriceMessage(bytes)
              [] tag = TheoreticalOpeningPriceMessageCode -> DecodeTheoreticalOpeningPriceMessage(bytes)
              [] tag = ClosingPriceMessageCode -> DecodeClosingPriceMessage(bytes)
              [] tag = AuctionImbalanceMessageCode -> DecodeAuctionImbalanceMessage(bytes)
              [] tag = DeprecatedPriceBandMessageCode -> DecodeDeprecatedPriceBandMessage(bytes)
              [] tag = QuantityBandMessageCode -> DecodeQuantityBandMessage(bytes)
              [] tag = PriceBandMessageCode -> DecodePriceBandMessage(bytes)
              [] tag = HighPriceMessageCode -> DecodeHighPriceMessage(bytes)
              [] tag = LowPriceMessageCode -> DecodeLowPriceMessage(bytes)
              [] tag = LastTradePriceMessageCode -> DecodeLastTradePriceMessage(bytes)
              [] tag = SettlementPriceMessageCode -> DecodeSettlementPriceMessage(bytes)
              [] tag = OpenInterestMessageCode -> DecodeOpenInterestMessage(bytes)
              [] tag = SnapshotFullRefreshHeaderMessageCode -> DecodeSnapshotFullRefreshHeaderMessage(bytes)
              [] tag = OrderMboMessageCode -> DecodeOrderMboMessage(bytes)
              [] tag = DeleteOrderMboMessageCode -> DecodeDeleteOrderMboMessage(bytes)
              [] tag = MassDeleteOrdersMboMessageCode -> DecodeMassDeleteOrdersMboMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = ForwardTradeMessageCode -> DecodeForwardTradeMessage(bytes)
              [] tag = ExecutionSummaryMessageCode -> DecodeExecutionSummaryMessage(bytes)
              [] tag = ExecutionStatisticsMessageCode -> DecodeExecutionStatisticsMessage(bytes)
              [] tag = TradeBustMessageCode -> DecodeTradeBustMessage(bytes)
              [] tag = SnapshotFullRefreshOrdersMboMessageCode -> DecodeSnapshotFullRefreshOrdersMboMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SequenceResetMessageCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SequenceResetMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SequenceMessageCode, body |-> one] : one \in CheckedSequenceMessage }
        \cup { [tag |-> EmptyBookMessageCode, body |-> one] : one \in CheckedEmptyBookMessage }
        \cup { [tag |-> ChannelResetMessageCode, body |-> one] : one \in CheckedChannelResetMessage }
        \cup { [tag |-> SecurityStatusMessageCode, body |-> one] : one \in CheckedSecurityStatusMessage }
        \cup { [tag |-> SecurityGroupPhaseMessageCode, body |-> one] : one \in CheckedSecurityGroupPhaseMessage }
        \cup { [tag |-> DeprecatedSecurityDefinitionMessageCode, body |-> one] : one \in CheckedDeprecatedSecurityDefinitionMessage }
        \cup { [tag |-> SecurityDefinitionMessageCode, body |-> one] : one \in CheckedSecurityDefinitionMessage }
        \cup { [tag |-> NewsMessageCode, body |-> one] : one \in CheckedNewsMessage }
        \cup { [tag |-> OpeningPriceMessageCode, body |-> one] : one \in CheckedOpeningPriceMessage }
        \cup { [tag |-> TheoreticalOpeningPriceMessageCode, body |-> one] : one \in CheckedTheoreticalOpeningPriceMessage }
        \cup { [tag |-> ClosingPriceMessageCode, body |-> one] : one \in CheckedClosingPriceMessage }
        \cup { [tag |-> AuctionImbalanceMessageCode, body |-> one] : one \in CheckedAuctionImbalanceMessage }
        \cup { [tag |-> DeprecatedPriceBandMessageCode, body |-> one] : one \in CheckedDeprecatedPriceBandMessage }
        \cup { [tag |-> QuantityBandMessageCode, body |-> one] : one \in CheckedQuantityBandMessage }
        \cup { [tag |-> PriceBandMessageCode, body |-> one] : one \in CheckedPriceBandMessage }
        \cup { [tag |-> HighPriceMessageCode, body |-> one] : one \in CheckedHighPriceMessage }
        \cup { [tag |-> LowPriceMessageCode, body |-> one] : one \in CheckedLowPriceMessage }
        \cup { [tag |-> LastTradePriceMessageCode, body |-> one] : one \in CheckedLastTradePriceMessage }
        \cup { [tag |-> SettlementPriceMessageCode, body |-> one] : one \in CheckedSettlementPriceMessage }
        \cup { [tag |-> OpenInterestMessageCode, body |-> one] : one \in CheckedOpenInterestMessage }
        \cup { [tag |-> SnapshotFullRefreshHeaderMessageCode, body |-> one] : one \in CheckedSnapshotFullRefreshHeaderMessage }
        \cup { [tag |-> OrderMboMessageCode, body |-> one] : one \in CheckedOrderMboMessage }
        \cup { [tag |-> DeleteOrderMboMessageCode, body |-> one] : one \in CheckedDeleteOrderMboMessage }
        \cup { [tag |-> MassDeleteOrdersMboMessageCode, body |-> one] : one \in CheckedMassDeleteOrdersMboMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> ForwardTradeMessageCode, body |-> one] : one \in CheckedForwardTradeMessage }
        \cup { [tag |-> ExecutionSummaryMessageCode, body |-> one] : one \in CheckedExecutionSummaryMessage }
        \cup { [tag |-> ExecutionStatisticsMessageCode, body |-> one] : one \in CheckedExecutionStatisticsMessage }
        \cup { [tag |-> TradeBustMessageCode, body |-> one] : one \in CheckedTradeBustMessage }
        \cup { [tag |-> SnapshotFullRefreshOrdersMboMessageCode, body |-> one] : one \in CheckedSnapshotFullRefreshOrdersMboMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ encodingType : Sample(2),
      blockLength  : Sample(2),
      schemaId     : Sample(2),
      version      : Sample(2),
      payload      : Payload ]

EncodeMessageBody(message) ==
    message.encodingType
        \o message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET encodingType == ReadBytes(bytes, 2) IN IF ~encodingType.ok THEN Fail ELSE
    LET blockLength == ReadBytes(encodingType.rest, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ encodingType |-> encodingType.value,
         blockLength  |-> blockLength.value,
         schemaId     |-> schemaId.value,
         version      |-> version.value,
         payload      |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ encodingType |-> [i \in 1 .. 2 |-> 0],
      blockLength  |-> [i \in 1 .. 2 |-> 0],
      schemaId     |-> [i \in 1 .. 2 |-> 0],
      version      |-> [i \in 1 .. 2 |-> 0],
      payload      |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.encodingType = one] : one \in Sample(2) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SequenceMessageCode, body |-> ZeroSequenceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EmptyBookMessageCode, body |-> ZeroEmptyBookMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ChannelResetMessageCode, body |-> ZeroChannelResetMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> ZeroSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityGroupPhaseMessageCode, body |-> ZeroSecurityGroupPhaseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeprecatedSecurityDefinitionMessageCode, body |-> ZeroDeprecatedSecurityDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> ZeroSecurityDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewsMessageCode, body |-> ZeroNewsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpeningPriceMessageCode, body |-> ZeroOpeningPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TheoreticalOpeningPriceMessageCode, body |-> ZeroTheoreticalOpeningPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ClosingPriceMessageCode, body |-> ZeroClosingPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AuctionImbalanceMessageCode, body |-> ZeroAuctionImbalanceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeprecatedPriceBandMessageCode, body |-> ZeroDeprecatedPriceBandMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuantityBandMessageCode, body |-> ZeroQuantityBandMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PriceBandMessageCode, body |-> ZeroPriceBandMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HighPriceMessageCode, body |-> ZeroHighPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LowPriceMessageCode, body |-> ZeroLowPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LastTradePriceMessageCode, body |-> ZeroLastTradePriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SettlementPriceMessageCode, body |-> ZeroSettlementPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> ZeroOpenInterestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SnapshotFullRefreshHeaderMessageCode, body |-> ZeroSnapshotFullRefreshHeaderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderMboMessageCode, body |-> ZeroOrderMboMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderMboMessageCode, body |-> ZeroDeleteOrderMboMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MassDeleteOrdersMboMessageCode, body |-> ZeroMassDeleteOrdersMboMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ForwardTradeMessageCode, body |-> ZeroForwardTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionSummaryMessageCode, body |-> ZeroExecutionSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionStatisticsMessageCode, body |-> ZeroExecutionStatisticsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeBustMessageCode, body |-> ZeroTradeBustMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SnapshotFullRefreshOrdersMboMessageCode, body |-> ZeroSnapshotFullRefreshOrdersMboMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ packetHeader : PacketHeader,
      message      : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodePacketHeader(message.packetHeader)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET packetHeader == DecodePacketHeader(bytes) IN IF ~packetHeader.ok THEN Fail ELSE
    LET message == ReadMessageAll(packetHeader.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ packetHeader |-> packetHeader.value,
         message      |-> message.value ], message.rest)

ZeroPacket ==
    [ packetHeader |-> ZeroPacketHeader,
      message      |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.packetHeader = one] : one \in CheckedPacketHeader }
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

(* Every Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripPacketHeader ==
    \A message \in CheckedPacketHeader :
        LET read == DecodePacketHeader(EncodePacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceMessage ==
    \A message \in CheckedSequenceMessage :
        LET read == DecodeSequenceMessage(EncodeSequenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Empty Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEmptyBookMessage ==
    \A message \in CheckedEmptyBookMessage :
        LET read == DecodeEmptyBookMessage(EncodeEmptyBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Channel Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChannelResetMessage ==
    \A message \in CheckedChannelResetMessage :
        LET read == DecodeChannelResetMessage(EncodeChannelResetMessage(message))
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

(* Every Security Group Phase Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityGroupPhaseMessage ==
    \A message \in CheckedSecurityGroupPhaseMessage :
        LET read == DecodeSecurityGroupPhaseMessage(EncodeSecurityGroupPhaseMessage(message))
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

(* Every Contract Settl Month decodes back to what was encoded, and leaves nothing over *)
RoundTripContractSettlMonth ==
    \A message \in CheckedContractSettlMonth :
        LET read == DecodeContractSettlMonth(EncodeContractSettlMonth(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Deprecated Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripDeprecatedUnderlyingsGroup ==
    \A message \in CheckedDeprecatedUnderlyingsGroup :
        LET read == DecodeDeprecatedUnderlyingsGroup(EncodeDeprecatedUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Deprecated Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripDeprecatedUnderlyingsGroups ==
    \A message \in CheckedDeprecatedUnderlyingsGroups :
        LET read == DecodeDeprecatedUnderlyingsGroups(EncodeDeprecatedUnderlyingsGroups(message))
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

(* Every Instr Attribs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrAttribsGroup ==
    \A message \in CheckedInstrAttribsGroup :
        LET read == DecodeInstrAttribsGroup(EncodeInstrAttribsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instr Attribs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrAttribsGroups ==
    \A message \in CheckedInstrAttribsGroups :
        LET read == DecodeInstrAttribsGroups(EncodeInstrAttribsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDesc ==
    \A message \in CheckedSecurityDesc :
        LET read == DecodeSecurityDesc(EncodeSecurityDesc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Deprecated Security Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeprecatedSecurityDefinitionMessage ==
    \A message \in CheckedDeprecatedSecurityDefinitionMessage :
        LET read == DecodeDeprecatedSecurityDefinitionMessage(EncodeDeprecatedSecurityDefinitionMessage(message))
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

(* Every Contract Settl Month decodes back to what was encoded, and leaves nothing over *)
RoundTripContractSettlMonth2 ==
    \A message \in CheckedContractSettlMonth2 :
        LET read == DecodeContractSettlMonth2(EncodeContractSettlMonth2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingsGroup ==
    \A message \in CheckedUnderlyingsGroup :
        LET read == DecodeUnderlyingsGroup(EncodeUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingsGroups ==
    \A message \in CheckedUnderlyingsGroups :
        LET read == DecodeUnderlyingsGroups(EncodeUnderlyingsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup2 ==
    \A message \in CheckedLegsGroup2 :
        LET read == DecodeLegsGroup2(EncodeLegsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups2 ==
    \A message \in CheckedLegsGroups2 :
        LET read == DecodeLegsGroups2(EncodeLegsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instr Attribs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrAttribsGroup2 ==
    \A message \in CheckedInstrAttribsGroup2 :
        LET read == DecodeInstrAttribsGroup2(EncodeInstrAttribsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instr Attribs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrAttribsGroups2 ==
    \A message \in CheckedInstrAttribsGroups2 :
        LET read == DecodeInstrAttribsGroups2(EncodeInstrAttribsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDesc2 ==
    \A message \in CheckedSecurityDesc2 :
        LET read == DecodeSecurityDesc2(EncodeSecurityDesc2(message))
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

(* Every Headline decodes back to what was encoded, and leaves nothing over *)
RoundTripHeadline ==
    \A message \in CheckedHeadline :
        LET read == DecodeHeadline(EncodeHeadline(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Text decodes back to what was encoded, and leaves nothing over *)
RoundTripText ==
    \A message \in CheckedText :
        LET read == DecodeText(EncodeText(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Url Link decodes back to what was encoded, and leaves nothing over *)
RoundTripUrlLink ==
    \A message \in CheckedUrlLink :
        LET read == DecodeUrlLink(EncodeUrlLink(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every News Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewsMessage ==
    \A message \in CheckedNewsMessage :
        LET read == DecodeNewsMessage(EncodeNewsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Opening Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpeningPriceMessage ==
    \A message \in CheckedOpeningPriceMessage :
        LET read == DecodeOpeningPriceMessage(EncodeOpeningPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Theoretical Opening Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTheoreticalOpeningPriceMessage ==
    \A message \in CheckedTheoreticalOpeningPriceMessage :
        LET read == DecodeTheoreticalOpeningPriceMessage(EncodeTheoreticalOpeningPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Closing Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClosingPriceMessage ==
    \A message \in CheckedClosingPriceMessage :
        LET read == DecodeClosingPriceMessage(EncodeClosingPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Imbalance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionImbalanceMessage ==
    \A message \in CheckedAuctionImbalanceMessage :
        LET read == DecodeAuctionImbalanceMessage(EncodeAuctionImbalanceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Deprecated Price Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeprecatedPriceBandMessage ==
    \A message \in CheckedDeprecatedPriceBandMessage :
        LET read == DecodeDeprecatedPriceBandMessage(EncodeDeprecatedPriceBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantityBandMessage ==
    \A message \in CheckedQuantityBandMessage :
        LET read == DecodeQuantityBandMessage(EncodeQuantityBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceBandMessage ==
    \A message \in CheckedPriceBandMessage :
        LET read == DecodePriceBandMessage(EncodePriceBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every High Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHighPriceMessage ==
    \A message \in CheckedHighPriceMessage :
        LET read == DecodeHighPriceMessage(EncodeHighPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Low Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLowPriceMessage ==
    \A message \in CheckedLowPriceMessage :
        LET read == DecodeLowPriceMessage(EncodeLowPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Last Trade Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLastTradePriceMessage ==
    \A message \in CheckedLastTradePriceMessage :
        LET read == DecodeLastTradePriceMessage(EncodeLastTradePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementPriceMessage ==
    \A message \in CheckedSettlementPriceMessage :
        LET read == DecodeSettlementPriceMessage(EncodeSettlementPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open Interest Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenInterestMessage ==
    \A message \in CheckedOpenInterestMessage :
        LET read == DecodeOpenInterestMessage(EncodeOpenInterestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Full Refresh Header Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshHeaderMessage ==
    \A message \in CheckedSnapshotFullRefreshHeaderMessage :
        LET read == DecodeSnapshotFullRefreshHeaderMessage(EncodeSnapshotFullRefreshHeaderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Mbo Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderMboMessage ==
    \A message \in CheckedOrderMboMessage :
        LET read == DecodeOrderMboMessage(EncodeOrderMboMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Mbo Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderMboMessage ==
    \A message \in CheckedDeleteOrderMboMessage :
        LET read == DecodeDeleteOrderMboMessage(EncodeDeleteOrderMboMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Delete Orders Mbo Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassDeleteOrdersMboMessage ==
    \A message \in CheckedMassDeleteOrdersMboMessage :
        LET read == DecodeMassDeleteOrdersMboMessage(EncodeMassDeleteOrdersMboMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMessage ==
    \A message \in CheckedTradeMessage :
        LET read == DecodeTradeMessage(EncodeTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forward Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForwardTradeMessage ==
    \A message \in CheckedForwardTradeMessage :
        LET read == DecodeForwardTradeMessage(EncodeForwardTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionSummaryMessage ==
    \A message \in CheckedExecutionSummaryMessage :
        LET read == DecodeExecutionSummaryMessage(EncodeExecutionSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Statistics Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionStatisticsMessage ==
    \A message \in CheckedExecutionStatisticsMessage :
        LET read == DecodeExecutionStatisticsMessage(EncodeExecutionStatisticsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Bust Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBustMessage ==
    \A message \in CheckedTradeBustMessage :
        LET read == DecodeTradeBustMessage(EncodeTradeBustMessage(message))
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

(* Every Snapshot Full Refresh Orders Mbo Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotFullRefreshOrdersMboMessage ==
    \A message \in CheckedSnapshotFullRefreshOrdersMboMessage :
        LET read == DecodeSnapshotFullRefreshOrdersMboMessage(EncodeSnapshotFullRefreshOrdersMboMessage(message))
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
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

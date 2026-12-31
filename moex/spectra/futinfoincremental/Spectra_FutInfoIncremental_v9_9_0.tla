----------------- MODULE Spectra_FutInfoIncremental_v9_9_0 -----------------
(***************************************************************************)
(* Moscow Exchange SIMBA Spectra Futures Instrument Incremental v9.9.0     *)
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
(* Market Data Packet Header: 16 bytes                                     *)
(***************************************************************************)

MarketDataPacketHeader ==
    [ msgSeqNum   : Sample(4),
      msgSize     : Sample(2),
      msgFlags    : Sample(2),
      sendingTime : Sample(8) ]

EncodeMarketDataPacketHeader(message) ==
    message.msgSeqNum
        \o message.msgSize
        \o message.msgFlags
        \o message.sendingTime

DecodeMarketDataPacketHeader(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET msgSize == ReadBytes(msgSeqNum.rest, 2) IN IF ~msgSize.ok THEN Fail ELSE
    LET msgFlags == ReadBytes(msgSize.rest, 2) IN IF ~msgFlags.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(msgFlags.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         msgSize     |-> msgSize.value,
         msgFlags    |-> msgFlags.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroMarketDataPacketHeader ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      msgSize     |-> [i \in 1 .. 2 |-> 0],
      msgFlags    |-> [i \in 1 .. 2 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataPacketHeader ==
    { ZeroMarketDataPacketHeader }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSize = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgFlags = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Incremental Packet Header: 12 bytes                                     *)
(***************************************************************************)

IncrementalPacketHeader ==
    [ transactTime                     : Sample(8),
      exchangeTradingSessionIdOptional : Sample(4) ]

EncodeIncrementalPacketHeader(message) ==
    message.transactTime
        \o message.exchangeTradingSessionIdOptional

DecodeIncrementalPacketHeader(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET exchangeTradingSessionIdOptional == ReadBytes(transactTime.rest, 4) IN IF ~exchangeTradingSessionIdOptional.ok THEN Fail ELSE
    Ok([ transactTime                     |-> transactTime.value,
         exchangeTradingSessionIdOptional |-> exchangeTradingSessionIdOptional.value ], exchangeTradingSessionIdOptional.rest)

ZeroIncrementalPacketHeader ==
    [ transactTime                     |-> [i \in 1 .. 8 |-> 0],
      exchangeTradingSessionIdOptional |-> [i \in 1 .. 4 |-> 0] ]

(* Incremental Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalPacketHeader ==
    { ZeroIncrementalPacketHeader }
        \cup { [ZeroIncrementalPacketHeader EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalPacketHeader EXCEPT !.exchangeTradingSessionIdOptional = one] : one \in Sample(4) }

(***************************************************************************)
(* Sequence Reset Message: 4 bytes                                         *)
(***************************************************************************)

SequenceResetMessage ==
    [ newSeqNo : Sample(4) ]

EncodeSequenceResetMessage(message) ==
    message.newSeqNo

DecodeSequenceResetMessage(bytes) ==
    LET newSeqNo == ReadBytes(bytes, 4) IN IF ~newSeqNo.ok THEN Fail ELSE
    Ok([ newSeqNo |-> newSeqNo.value ], newSeqNo.rest)

ZeroSequenceResetMessage ==
    [ newSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceResetMessage ==
    { ZeroSequenceResetMessage }
        \cup { [ZeroSequenceResetMessage EXCEPT !.newSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Security Status Message: 86 bytes                                       *)
(***************************************************************************)

SecurityStatusMessage ==
    [ securityId            : Sample(4),
      symbol                : Sample(25),
      securityTradingStatus : Sample(1),
      highLimitPx           : Sample(8),
      lowLimitPx            : Sample(8),
      initialMarginOnBuy    : Sample(8),
      initialMarginOnSell   : Sample(8),
      initialMarginSyntetic : Sample(8),
      highLimitPxWeekend    : Sample(8),
      lowLimitPxWeekend     : Sample(8) ]

EncodeSecurityStatusMessage(message) ==
    message.securityId
        \o message.symbol
        \o message.securityTradingStatus
        \o message.highLimitPx
        \o message.lowLimitPx
        \o message.initialMarginOnBuy
        \o message.initialMarginOnSell
        \o message.initialMarginSyntetic
        \o message.highLimitPxWeekend
        \o message.lowLimitPxWeekend

DecodeSecurityStatusMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityId.rest, 25) IN IF ~symbol.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(symbol.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET highLimitPx == ReadBytes(securityTradingStatus.rest, 8) IN IF ~highLimitPx.ok THEN Fail ELSE
    LET lowLimitPx == ReadBytes(highLimitPx.rest, 8) IN IF ~lowLimitPx.ok THEN Fail ELSE
    LET initialMarginOnBuy == ReadBytes(lowLimitPx.rest, 8) IN IF ~initialMarginOnBuy.ok THEN Fail ELSE
    LET initialMarginOnSell == ReadBytes(initialMarginOnBuy.rest, 8) IN IF ~initialMarginOnSell.ok THEN Fail ELSE
    LET initialMarginSyntetic == ReadBytes(initialMarginOnSell.rest, 8) IN IF ~initialMarginSyntetic.ok THEN Fail ELSE
    LET highLimitPxWeekend == ReadBytes(initialMarginSyntetic.rest, 8) IN IF ~highLimitPxWeekend.ok THEN Fail ELSE
    LET lowLimitPxWeekend == ReadBytes(highLimitPxWeekend.rest, 8) IN IF ~lowLimitPxWeekend.ok THEN Fail ELSE
    Ok([ securityId            |-> securityId.value,
         symbol                |-> symbol.value,
         securityTradingStatus |-> securityTradingStatus.value,
         highLimitPx           |-> highLimitPx.value,
         lowLimitPx            |-> lowLimitPx.value,
         initialMarginOnBuy    |-> initialMarginOnBuy.value,
         initialMarginOnSell   |-> initialMarginOnSell.value,
         initialMarginSyntetic |-> initialMarginSyntetic.value,
         highLimitPxWeekend    |-> highLimitPxWeekend.value,
         lowLimitPxWeekend     |-> lowLimitPxWeekend.value ], lowLimitPxWeekend.rest)

ZeroSecurityStatusMessage ==
    [ securityId            |-> [i \in 1 .. 4 |-> 0],
      symbol                |-> [i \in 1 .. 25 |-> 0],
      securityTradingStatus |-> [i \in 1 .. 1 |-> 0],
      highLimitPx           |-> [i \in 1 .. 8 |-> 0],
      lowLimitPx            |-> [i \in 1 .. 8 |-> 0],
      initialMarginOnBuy    |-> [i \in 1 .. 8 |-> 0],
      initialMarginOnSell   |-> [i \in 1 .. 8 |-> 0],
      initialMarginSyntetic |-> [i \in 1 .. 8 |-> 0],
      highLimitPxWeekend    |-> [i \in 1 .. 8 |-> 0],
      lowLimitPxWeekend     |-> [i \in 1 .. 8 |-> 0] ]

(* Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusMessage ==
    { ZeroSecurityStatusMessage }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.symbol = one] : one \in Sample(25) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.highLimitPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.lowLimitPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.initialMarginOnBuy = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.initialMarginOnSell = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.initialMarginSyntetic = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.highLimitPxWeekend = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.lowLimitPxWeekend = one] : one \in Sample(8) }

(***************************************************************************)
(* Trading Session Status Message: 48 bytes                                *)
(***************************************************************************)

TradingSessionStatusMessage ==
    [ tradSesOpenTime                           : Sample(8),
      tradSesCloseTime                          : Sample(8),
      tradingSessionId                          : Sample(1),
      exchangeTradingSessionIdInt32NullOptional : Sample(4),
      tradSesStatus                             : Sample(1),
      marketSegmentId                           : Sample(1),
      tradSesEvent                              : Sample(1),
      tradePeriodId                             : Sample(8),
      settlSessBegin                            : Sample(8),
      clrSessBegin                              : Sample(8) ]

EncodeTradingSessionStatusMessage(message) ==
    message.tradSesOpenTime
        \o message.tradSesCloseTime
        \o message.tradingSessionId
        \o message.exchangeTradingSessionIdInt32NullOptional
        \o message.tradSesStatus
        \o message.marketSegmentId
        \o message.tradSesEvent
        \o message.tradePeriodId
        \o message.settlSessBegin
        \o message.clrSessBegin

DecodeTradingSessionStatusMessage(bytes) ==
    LET tradSesOpenTime == ReadBytes(bytes, 8) IN IF ~tradSesOpenTime.ok THEN Fail ELSE
    LET tradSesCloseTime == ReadBytes(tradSesOpenTime.rest, 8) IN IF ~tradSesCloseTime.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(tradSesCloseTime.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET exchangeTradingSessionIdInt32NullOptional == ReadBytes(tradingSessionId.rest, 4) IN IF ~exchangeTradingSessionIdInt32NullOptional.ok THEN Fail ELSE
    LET tradSesStatus == ReadBytes(exchangeTradingSessionIdInt32NullOptional.rest, 1) IN IF ~tradSesStatus.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(tradSesStatus.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    LET tradePeriodId == ReadBytes(tradSesEvent.rest, 8) IN IF ~tradePeriodId.ok THEN Fail ELSE
    LET settlSessBegin == ReadBytes(tradePeriodId.rest, 8) IN IF ~settlSessBegin.ok THEN Fail ELSE
    LET clrSessBegin == ReadBytes(settlSessBegin.rest, 8) IN IF ~clrSessBegin.ok THEN Fail ELSE
    Ok([ tradSesOpenTime                           |-> tradSesOpenTime.value,
         tradSesCloseTime                          |-> tradSesCloseTime.value,
         tradingSessionId                          |-> tradingSessionId.value,
         exchangeTradingSessionIdInt32NullOptional |-> exchangeTradingSessionIdInt32NullOptional.value,
         tradSesStatus                             |-> tradSesStatus.value,
         marketSegmentId                           |-> marketSegmentId.value,
         tradSesEvent                              |-> tradSesEvent.value,
         tradePeriodId                             |-> tradePeriodId.value,
         settlSessBegin                            |-> settlSessBegin.value,
         clrSessBegin                              |-> clrSessBegin.value ], clrSessBegin.rest)

ZeroTradingSessionStatusMessage ==
    [ tradSesOpenTime                           |-> [i \in 1 .. 8 |-> 0],
      tradSesCloseTime                          |-> [i \in 1 .. 8 |-> 0],
      tradingSessionId                          |-> [i \in 1 .. 1 |-> 0],
      exchangeTradingSessionIdInt32NullOptional |-> [i \in 1 .. 4 |-> 0],
      tradSesStatus                             |-> [i \in 1 .. 1 |-> 0],
      marketSegmentId                           |-> [i \in 1 .. 1 |-> 0],
      tradSesEvent                              |-> [i \in 1 .. 1 |-> 0],
      tradePeriodId                             |-> [i \in 1 .. 8 |-> 0],
      settlSessBegin                            |-> [i \in 1 .. 8 |-> 0],
      clrSessBegin                              |-> [i \in 1 .. 8 |-> 0] ]

(* Trading Session Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionStatusMessage ==
    { ZeroTradingSessionStatusMessage }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesOpenTime = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesCloseTime = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.exchangeTradingSessionIdInt32NullOptional = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesEvent = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradePeriodId = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.settlSessBegin = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.clrSessBegin = one] : one \in Sample(8) }

(***************************************************************************)
(* Underlying Symbol Text                                                  *)
(***************************************************************************)

UnderlyingSymbolText ==
    [ underlyingSymbolTextData : SampleBytes ]

EncodeUnderlyingSymbolText(message) ==
    EncodeUIntLE(Len(message.underlyingSymbolTextData), 2)
        \o message.underlyingSymbolTextData

DecodeUnderlyingSymbolText(bytes) ==
    LET underlyingSymbolTextLength == ReadUIntLE(bytes, 2) IN IF ~underlyingSymbolTextLength.ok THEN Fail ELSE
    LET underlyingSymbolTextData == ReadBytes(underlyingSymbolTextLength.rest, underlyingSymbolTextLength.value) IN IF ~underlyingSymbolTextData.ok THEN Fail ELSE
    Ok([ underlyingSymbolTextData |-> underlyingSymbolTextData.value ], underlyingSymbolTextData.rest)

ZeroUnderlyingSymbolText ==
    [ underlyingSymbolTextData |-> << >> ]

(* Underlying Symbol Text at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingSymbolText ==
    { ZeroUnderlyingSymbolText }
        \cup { [ZeroUnderlyingSymbolText EXCEPT !.underlyingSymbolTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* Discrete Auction Underlyings Group                                      *)
(***************************************************************************)

DiscreteAuctionUnderlyingsGroup ==
    [ underlyingSymbolText : UnderlyingSymbolText ]

EncodeDiscreteAuctionUnderlyingsGroup(message) ==
    EncodeUnderlyingSymbolText(message.underlyingSymbolText)

DecodeDiscreteAuctionUnderlyingsGroup(bytes) ==
    LET underlyingSymbolText == DecodeUnderlyingSymbolText(bytes) IN IF ~underlyingSymbolText.ok THEN Fail ELSE
    Ok([ underlyingSymbolText |-> underlyingSymbolText.value ], underlyingSymbolText.rest)

ZeroDiscreteAuctionUnderlyingsGroup ==
    [ underlyingSymbolText |-> ZeroUnderlyingSymbolText ]

(* Discrete Auction Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedDiscreteAuctionUnderlyingsGroup ==
    { ZeroDiscreteAuctionUnderlyingsGroup }
        \cup { [ZeroDiscreteAuctionUnderlyingsGroup EXCEPT !.underlyingSymbolText = one] : one \in CheckedUnderlyingSymbolText }

(* A run of Discrete Auction Underlyings Group, written one after another *)
RECURSIVE EncodeDiscreteAuctionUnderlyingsGroupList(_)
EncodeDiscreteAuctionUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDiscreteAuctionUnderlyingsGroup(Head(messages)) \o EncodeDiscreteAuctionUnderlyingsGroupList(Tail(messages))

(* As many Discrete Auction Underlyings Group as the field that counts them says *)
RECURSIVE ReadDiscreteAuctionUnderlyingsGroupList(_, _)
ReadDiscreteAuctionUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeDiscreteAuctionUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDiscreteAuctionUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Discrete Auction Underlyings Group of each kind, for the lists that carry them *)
OneDiscreteAuctionUnderlyingsGroup == { ZeroDiscreteAuctionUnderlyingsGroup }

(***************************************************************************)
(* Discrete Auction Underlyings Groups                                     *)
(***************************************************************************)

DiscreteAuctionUnderlyingsGroups ==
    [ blockLength                     : Sample(2),
      discreteAuctionUnderlyingsGroup : SampleLists(OneDiscreteAuctionUnderlyingsGroup) ]

EncodeDiscreteAuctionUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.discreteAuctionUnderlyingsGroup), 1)
        \o EncodeDiscreteAuctionUnderlyingsGroupList(message.discreteAuctionUnderlyingsGroup)

DecodeDiscreteAuctionUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET discreteAuctionUnderlyingsGroup == ReadDiscreteAuctionUnderlyingsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~discreteAuctionUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength                     |-> blockLength.value,
         discreteAuctionUnderlyingsGroup |-> discreteAuctionUnderlyingsGroup.value ], discreteAuctionUnderlyingsGroup.rest)

ZeroDiscreteAuctionUnderlyingsGroups ==
    [ blockLength                     |-> [i \in 1 .. 2 |-> 0],
      discreteAuctionUnderlyingsGroup |-> << >> ]

(* Discrete Auction Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedDiscreteAuctionUnderlyingsGroups ==
    { ZeroDiscreteAuctionUnderlyingsGroups }
        \cup { [ZeroDiscreteAuctionUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroDiscreteAuctionUnderlyingsGroups EXCEPT !.discreteAuctionUnderlyingsGroup = one] : one \in SampleLists(OneDiscreteAuctionUnderlyingsGroup) }

(***************************************************************************)
(* Discrete Auction Message                                                *)
(***************************************************************************)

DiscreteAuctionMessage ==
    [ tradSesOpenTime                  : Sample(8),
      tradSesCloseTimeFrom             : Sample(8),
      tradSesCloseTimeTill             : Sample(8),
      auctionId                        : Sample(8),
      exchangeTradingSessionIdInt32    : Sample(4),
      eventIdOpen                      : Sample(4),
      eventIdClose                     : Sample(4),
      tradePeriodId                    : Sample(8),
      discreteAuctionUnderlyingsGroups : DiscreteAuctionUnderlyingsGroups ]

EncodeDiscreteAuctionMessage(message) ==
    message.tradSesOpenTime
        \o message.tradSesCloseTimeFrom
        \o message.tradSesCloseTimeTill
        \o message.auctionId
        \o message.exchangeTradingSessionIdInt32
        \o message.eventIdOpen
        \o message.eventIdClose
        \o message.tradePeriodId
        \o EncodeDiscreteAuctionUnderlyingsGroups(message.discreteAuctionUnderlyingsGroups)

DecodeDiscreteAuctionMessage(bytes) ==
    LET tradSesOpenTime == ReadBytes(bytes, 8) IN IF ~tradSesOpenTime.ok THEN Fail ELSE
    LET tradSesCloseTimeFrom == ReadBytes(tradSesOpenTime.rest, 8) IN IF ~tradSesCloseTimeFrom.ok THEN Fail ELSE
    LET tradSesCloseTimeTill == ReadBytes(tradSesCloseTimeFrom.rest, 8) IN IF ~tradSesCloseTimeTill.ok THEN Fail ELSE
    LET auctionId == ReadBytes(tradSesCloseTimeTill.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET exchangeTradingSessionIdInt32 == ReadBytes(auctionId.rest, 4) IN IF ~exchangeTradingSessionIdInt32.ok THEN Fail ELSE
    LET eventIdOpen == ReadBytes(exchangeTradingSessionIdInt32.rest, 4) IN IF ~eventIdOpen.ok THEN Fail ELSE
    LET eventIdClose == ReadBytes(eventIdOpen.rest, 4) IN IF ~eventIdClose.ok THEN Fail ELSE
    LET tradePeriodId == ReadBytes(eventIdClose.rest, 8) IN IF ~tradePeriodId.ok THEN Fail ELSE
    LET discreteAuctionUnderlyingsGroups == DecodeDiscreteAuctionUnderlyingsGroups(tradePeriodId.rest) IN IF ~discreteAuctionUnderlyingsGroups.ok THEN Fail ELSE
    Ok([ tradSesOpenTime                  |-> tradSesOpenTime.value,
         tradSesCloseTimeFrom             |-> tradSesCloseTimeFrom.value,
         tradSesCloseTimeTill             |-> tradSesCloseTimeTill.value,
         auctionId                        |-> auctionId.value,
         exchangeTradingSessionIdInt32    |-> exchangeTradingSessionIdInt32.value,
         eventIdOpen                      |-> eventIdOpen.value,
         eventIdClose                     |-> eventIdClose.value,
         tradePeriodId                    |-> tradePeriodId.value,
         discreteAuctionUnderlyingsGroups |-> discreteAuctionUnderlyingsGroups.value ], discreteAuctionUnderlyingsGroups.rest)

ZeroDiscreteAuctionMessage ==
    [ tradSesOpenTime                  |-> [i \in 1 .. 8 |-> 0],
      tradSesCloseTimeFrom             |-> [i \in 1 .. 8 |-> 0],
      tradSesCloseTimeTill             |-> [i \in 1 .. 8 |-> 0],
      auctionId                        |-> [i \in 1 .. 8 |-> 0],
      exchangeTradingSessionIdInt32    |-> [i \in 1 .. 4 |-> 0],
      eventIdOpen                      |-> [i \in 1 .. 4 |-> 0],
      eventIdClose                     |-> [i \in 1 .. 4 |-> 0],
      tradePeriodId                    |-> [i \in 1 .. 8 |-> 0],
      discreteAuctionUnderlyingsGroups |-> ZeroDiscreteAuctionUnderlyingsGroups ]

(* Discrete Auction Message at zero, then each field in turn at the values it is checked at *)
CheckedDiscreteAuctionMessage ==
    { ZeroDiscreteAuctionMessage }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradSesOpenTime = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradSesCloseTimeFrom = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradSesCloseTimeTill = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.exchangeTradingSessionIdInt32 = one] : one \in Sample(4) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.eventIdOpen = one] : one \in Sample(4) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.eventIdClose = one] : one \in Sample(4) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradePeriodId = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.discreteAuctionUnderlyingsGroups = one] : one \in CheckedDiscreteAuctionUnderlyingsGroups }

(***************************************************************************)
(* Related Sym Group: 5 bytes                                              *)
(***************************************************************************)

RelatedSymGroup ==
    [ securityId            : Sample(4),
      securityTradingStatus : Sample(1) ]

EncodeRelatedSymGroup(message) ==
    message.securityId
        \o message.securityTradingStatus

DecodeRelatedSymGroup(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(securityId.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    Ok([ securityId            |-> securityId.value,
         securityTradingStatus |-> securityTradingStatus.value ], securityTradingStatus.rest)

ZeroRelatedSymGroup ==
    [ securityId            |-> [i \in 1 .. 4 |-> 0],
      securityTradingStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedRelatedSymGroup ==
    { ZeroRelatedSymGroup }
        \cup { [ZeroRelatedSymGroup EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroRelatedSymGroup EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }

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
        \o EncodeUIntLE(Len(message.relatedSymGroup), 2)
        \o EncodeRelatedSymGroupList(message.relatedSymGroup)

DecodeRelatedSymGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET relatedSymGroup == ReadRelatedSymGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~relatedSymGroup.ok THEN Fail ELSE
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
(* Security Mass Status Message                                            *)
(***************************************************************************)

SecurityMassStatusMessage ==
    [ relatedSymGroups : RelatedSymGroups ]

EncodeSecurityMassStatusMessage(message) ==
    EncodeRelatedSymGroups(message.relatedSymGroups)

DecodeSecurityMassStatusMessage(bytes) ==
    LET relatedSymGroups == DecodeRelatedSymGroups(bytes) IN IF ~relatedSymGroups.ok THEN Fail ELSE
    Ok([ relatedSymGroups |-> relatedSymGroups.value ], relatedSymGroups.rest)

ZeroSecurityMassStatusMessage ==
    [ relatedSymGroups |-> ZeroRelatedSymGroups ]

(* Security Mass Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityMassStatusMessage ==
    { ZeroSecurityMassStatusMessage }
        \cup { [ZeroSecurityMassStatusMessage EXCEPT !.relatedSymGroups = one] : one \in CheckedRelatedSymGroups }

(***************************************************************************)
(* Security Group Status Message: 38 bytes                                 *)
(***************************************************************************)

SecurityGroupStatusMessage ==
    [ securityGroupId        : Sample(8),
      haltType               : Sample(1),
      tradeModeMask          : Sample(4),
      groupMaskOptional      : Sample(8),
      sectionIdOptional      : Sample(4),
      baseContractIdOptional : Sample(4),
      securityTradingStatus  : Sample(1),
      statusChangeTime       : Sample(8) ]

EncodeSecurityGroupStatusMessage(message) ==
    message.securityGroupId
        \o message.haltType
        \o message.tradeModeMask
        \o message.groupMaskOptional
        \o message.sectionIdOptional
        \o message.baseContractIdOptional
        \o message.securityTradingStatus
        \o message.statusChangeTime

DecodeSecurityGroupStatusMessage(bytes) ==
    LET securityGroupId == ReadBytes(bytes, 8) IN IF ~securityGroupId.ok THEN Fail ELSE
    LET haltType == ReadBytes(securityGroupId.rest, 1) IN IF ~haltType.ok THEN Fail ELSE
    LET tradeModeMask == ReadBytes(haltType.rest, 4) IN IF ~tradeModeMask.ok THEN Fail ELSE
    LET groupMaskOptional == ReadBytes(tradeModeMask.rest, 8) IN IF ~groupMaskOptional.ok THEN Fail ELSE
    LET sectionIdOptional == ReadBytes(groupMaskOptional.rest, 4) IN IF ~sectionIdOptional.ok THEN Fail ELSE
    LET baseContractIdOptional == ReadBytes(sectionIdOptional.rest, 4) IN IF ~baseContractIdOptional.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(baseContractIdOptional.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET statusChangeTime == ReadBytes(securityTradingStatus.rest, 8) IN IF ~statusChangeTime.ok THEN Fail ELSE
    Ok([ securityGroupId        |-> securityGroupId.value,
         haltType               |-> haltType.value,
         tradeModeMask          |-> tradeModeMask.value,
         groupMaskOptional      |-> groupMaskOptional.value,
         sectionIdOptional      |-> sectionIdOptional.value,
         baseContractIdOptional |-> baseContractIdOptional.value,
         securityTradingStatus  |-> securityTradingStatus.value,
         statusChangeTime       |-> statusChangeTime.value ], statusChangeTime.rest)

ZeroSecurityGroupStatusMessage ==
    [ securityGroupId        |-> [i \in 1 .. 8 |-> 0],
      haltType               |-> [i \in 1 .. 1 |-> 0],
      tradeModeMask          |-> [i \in 1 .. 4 |-> 0],
      groupMaskOptional      |-> [i \in 1 .. 8 |-> 0],
      sectionIdOptional      |-> [i \in 1 .. 4 |-> 0],
      baseContractIdOptional |-> [i \in 1 .. 4 |-> 0],
      securityTradingStatus  |-> [i \in 1 .. 1 |-> 0],
      statusChangeTime       |-> [i \in 1 .. 8 |-> 0] ]

(* Security Group Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityGroupStatusMessage ==
    { ZeroSecurityGroupStatusMessage }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.securityGroupId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.haltType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.tradeModeMask = one] : one \in Sample(4) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.groupMaskOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.sectionIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.baseContractIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.statusChangeTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

HeartbeatMessageCode == 1  \* 0x01
SequenceResetMessageCode == 2  \* 0x02
SecurityStatusMessageCode == 28  \* 0x1c
TradingSessionStatusMessageCode == 26  \* 0x1a
DiscreteAuctionMessageCode == 24  \* 0x18
SecurityMassStatusMessageCode == 19  \* 0x13
SecurityGroupStatusMessageCode == 22  \* 0x16

Payload ==
    [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SequenceResetMessageCode}, body : SequenceResetMessage ]
        \cup [ tag : {SecurityStatusMessageCode}, body : SecurityStatusMessage ]
        \cup [ tag : {TradingSessionStatusMessageCode}, body : TradingSessionStatusMessage ]
        \cup [ tag : {DiscreteAuctionMessageCode}, body : DiscreteAuctionMessage ]
        \cup [ tag : {SecurityMassStatusMessageCode}, body : SecurityMassStatusMessage ]
        \cup [ tag : {SecurityGroupStatusMessageCode}, body : SecurityGroupStatusMessage ]

EncodePayload(message) ==
    CASE message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = SequenceResetMessageCode -> EncodeSequenceResetMessage(message.body)
      [] message.tag = SecurityStatusMessageCode -> EncodeSecurityStatusMessage(message.body)
      [] message.tag = TradingSessionStatusMessageCode -> EncodeTradingSessionStatusMessage(message.body)
      [] message.tag = DiscreteAuctionMessageCode -> EncodeDiscreteAuctionMessage(message.body)
      [] message.tag = SecurityMassStatusMessageCode -> EncodeSecurityMassStatusMessage(message.body)
      [] message.tag = SecurityGroupStatusMessageCode -> EncodeSecurityGroupStatusMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = SequenceResetMessageCode -> DecodeSequenceResetMessage(bytes)
              [] tag = SecurityStatusMessageCode -> DecodeSecurityStatusMessage(bytes)
              [] tag = TradingSessionStatusMessageCode -> DecodeTradingSessionStatusMessage(bytes)
              [] tag = DiscreteAuctionMessageCode -> DecodeDiscreteAuctionMessage(bytes)
              [] tag = SecurityMassStatusMessageCode -> DecodeSecurityMassStatusMessage(bytes)
              [] tag = SecurityGroupStatusMessageCode -> DecodeSecurityGroupStatusMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SequenceResetMessageCode, body |-> one] : one \in CheckedSequenceResetMessage }
        \cup { [tag |-> SecurityStatusMessageCode, body |-> one] : one \in CheckedSecurityStatusMessage }
        \cup { [tag |-> TradingSessionStatusMessageCode, body |-> one] : one \in CheckedTradingSessionStatusMessage }
        \cup { [tag |-> DiscreteAuctionMessageCode, body |-> one] : one \in CheckedDiscreteAuctionMessage }
        \cup { [tag |-> SecurityMassStatusMessageCode, body |-> one] : one \in CheckedSecurityMassStatusMessage }
        \cup { [tag |-> SecurityGroupStatusMessageCode, body |-> one] : one \in CheckedSecurityGroupStatusMessage }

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
    { [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> ZeroSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingSessionStatusMessageCode, body |-> ZeroTradingSessionStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DiscreteAuctionMessageCode, body |-> ZeroDiscreteAuctionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityMassStatusMessageCode, body |-> ZeroSecurityMassStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityGroupStatusMessageCode, body |-> ZeroSecurityGroupStatusMessage]] }

(***************************************************************************)
(* Udp Packet                                                              *)
(***************************************************************************)

UdpPacket ==
    [ marketDataPacketHeader  : MarketDataPacketHeader,
      incrementalPacketHeader : IncrementalPacketHeader,
      message                 : SampleLists(OneMessage) ]

EncodeUdpPacket(message) ==
    EncodeMarketDataPacketHeader(message.marketDataPacketHeader)
        \o EncodeIncrementalPacketHeader(message.incrementalPacketHeader)
        \o EncodeMessageList(message.message)

DecodeUdpPacket(bytes) ==
    LET marketDataPacketHeader == DecodeMarketDataPacketHeader(bytes) IN IF ~marketDataPacketHeader.ok THEN Fail ELSE
    LET incrementalPacketHeader == DecodeIncrementalPacketHeader(marketDataPacketHeader.rest) IN IF ~incrementalPacketHeader.ok THEN Fail ELSE
    LET message == ReadMessageAll(incrementalPacketHeader.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ marketDataPacketHeader  |-> marketDataPacketHeader.value,
         incrementalPacketHeader |-> incrementalPacketHeader.value,
         message                 |-> message.value ], message.rest)

ZeroUdpPacket ==
    [ marketDataPacketHeader  |-> ZeroMarketDataPacketHeader,
      incrementalPacketHeader |-> ZeroIncrementalPacketHeader,
      message                 |-> << >> ]

(* Udp Packet at zero, then each field in turn at the values it is checked at *)
CheckedUdpPacket ==
    { ZeroUdpPacket }
        \cup { [ZeroUdpPacket EXCEPT !.marketDataPacketHeader = one] : one \in CheckedMarketDataPacketHeader }
        \cup { [ZeroUdpPacket EXCEPT !.incrementalPacketHeader = one] : one \in CheckedIncrementalPacketHeader }
        \cup { [ZeroUdpPacket EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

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

(* Every Market Data Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataPacketHeader ==
    \A message \in CheckedMarketDataPacketHeader :
        LET read == DecodeMarketDataPacketHeader(EncodeMarketDataPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalPacketHeader ==
    \A message \in CheckedIncrementalPacketHeader :
        LET read == DecodeIncrementalPacketHeader(EncodeIncrementalPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceResetMessage ==
    \A message \in CheckedSequenceResetMessage :
        LET read == DecodeSequenceResetMessage(EncodeSequenceResetMessage(message))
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

(* Every Trading Session Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionStatusMessage ==
    \A message \in CheckedTradingSessionStatusMessage :
        LET read == DecodeTradingSessionStatusMessage(EncodeTradingSessionStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Symbol Text decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingSymbolText ==
    \A message \in CheckedUnderlyingSymbolText :
        LET read == DecodeUnderlyingSymbolText(EncodeUnderlyingSymbolText(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discrete Auction Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscreteAuctionUnderlyingsGroup ==
    \A message \in CheckedDiscreteAuctionUnderlyingsGroup :
        LET read == DecodeDiscreteAuctionUnderlyingsGroup(EncodeDiscreteAuctionUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discrete Auction Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscreteAuctionUnderlyingsGroups ==
    \A message \in CheckedDiscreteAuctionUnderlyingsGroups :
        LET read == DecodeDiscreteAuctionUnderlyingsGroups(EncodeDiscreteAuctionUnderlyingsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discrete Auction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscreteAuctionMessage ==
    \A message \in CheckedDiscreteAuctionMessage :
        LET read == DecodeDiscreteAuctionMessage(EncodeDiscreteAuctionMessage(message))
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

(* Every Security Mass Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityMassStatusMessage ==
    \A message \in CheckedSecurityMassStatusMessage :
        LET read == DecodeSecurityMassStatusMessage(EncodeSecurityMassStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Group Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityGroupStatusMessage ==
    \A message \in CheckedSecurityGroupStatusMessage :
        LET read == DecodeSecurityGroupStatusMessage(EncodeSecurityGroupStatusMessage(message))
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

(* Every Udp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUdpPacket ==
    \A message \in CheckedUdpPacket :
        LET read == DecodeUdpPacket(EncodeUdpPacket(message))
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

(* Market Data Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataPacketHeader ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     msgSize     |-> Placed(5, 2),
                     msgFlags    |-> Placed(7, 2),
                     sendingTime |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Market Data Packet Header writes every byte where the model places it, and reads it from there *)
LayoutMarketDataPacketHeader ==
    \A at \in DOMAIN LaidMarketDataPacketHeader :
        LET laid == LaidMarketDataPacketHeader[at]
            read == DecodeMarketDataPacketHeader(laid.sent)
        IN  /\ EncodeMarketDataPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalPacketHeader ==
    << [ value |-> [ transactTime                     |-> Placed(1, 8),
                     exchangeTradingSessionIdOptional |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Incremental Packet Header writes every byte where the model places it, and reads it from there *)
LayoutIncrementalPacketHeader ==
    \A at \in DOMAIN LaidIncrementalPacketHeader :
        LET laid == LaidIncrementalPacketHeader[at]
            read == DecodeIncrementalPacketHeader(laid.sent)
        IN  /\ EncodeIncrementalPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceResetMessage ==
    << [ value |-> [ newSeqNo |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Sequence Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceResetMessage ==
    \A at \in DOMAIN LaidSequenceResetMessage :
        LET laid == LaidSequenceResetMessage[at]
            read == DecodeSequenceResetMessage(laid.sent)
        IN  /\ EncodeSequenceResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusMessage ==
    << [ value |-> [ securityId            |-> Placed(1, 4),
                     symbol                |-> Placed(5, 25),
                     securityTradingStatus |-> Placed(30, 1),
                     highLimitPx           |-> Placed(31, 8),
                     lowLimitPx            |-> Placed(39, 8),
                     initialMarginOnBuy    |-> Placed(47, 8),
                     initialMarginOnSell   |-> Placed(55, 8),
                     initialMarginSyntetic |-> Placed(63, 8),
                     highLimitPxWeekend    |-> Placed(71, 8),
                     lowLimitPxWeekend     |-> Placed(79, 8) ],
         sent  |-> Placed(1, 86) ] >>

(* Security Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusMessage ==
    \A at \in DOMAIN LaidSecurityStatusMessage :
        LET laid == LaidSecurityStatusMessage[at]
            read == DecodeSecurityStatusMessage(laid.sent)
        IN  /\ EncodeSecurityStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionStatusMessage ==
    << [ value |-> [ tradSesOpenTime                           |-> Placed(1, 8),
                     tradSesCloseTime                          |-> Placed(9, 8),
                     tradingSessionId                          |-> Placed(17, 1),
                     exchangeTradingSessionIdInt32NullOptional |-> Placed(18, 4),
                     tradSesStatus                             |-> Placed(22, 1),
                     marketSegmentId                           |-> Placed(23, 1),
                     tradSesEvent                              |-> Placed(24, 1),
                     tradePeriodId                             |-> Placed(25, 8),
                     settlSessBegin                            |-> Placed(33, 8),
                     clrSessBegin                              |-> Placed(41, 8) ],
         sent  |-> Placed(1, 48) ] >>

(* Trading Session Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionStatusMessage ==
    \A at \in DOMAIN LaidTradingSessionStatusMessage :
        LET laid == LaidTradingSessionStatusMessage[at]
            read == DecodeTradingSessionStatusMessage(laid.sent)
        IN  /\ EncodeTradingSessionStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Symbol Text laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingSymbolText ==
    << [ value |-> [ underlyingSymbolTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Underlying Symbol Text writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingSymbolText ==
    \A at \in DOMAIN LaidUnderlyingSymbolText :
        LET laid == LaidUnderlyingSymbolText[at]
            read == DecodeUnderlyingSymbolText(laid.sent)
        IN  /\ EncodeUnderlyingSymbolText(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discrete Auction Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscreteAuctionUnderlyingsGroup ==
    << [ value |-> [ underlyingSymbolText |-> LaidUnderlyingSymbolText[1].value ],
         sent  |-> LaidUnderlyingSymbolText[1].sent ] >>

(* Discrete Auction Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutDiscreteAuctionUnderlyingsGroup ==
    \A at \in DOMAIN LaidDiscreteAuctionUnderlyingsGroup :
        LET laid == LaidDiscreteAuctionUnderlyingsGroup[at]
            read == DecodeDiscreteAuctionUnderlyingsGroup(laid.sent)
        IN  /\ EncodeDiscreteAuctionUnderlyingsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discrete Auction Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscreteAuctionUnderlyingsGroups ==
    << [ value |-> [ blockLength                     |-> Placed(1, 2),
                     discreteAuctionUnderlyingsGroup |-> <<LaidDiscreteAuctionUnderlyingsGroup[1].value, LaidDiscreteAuctionUnderlyingsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidDiscreteAuctionUnderlyingsGroup[1].sent \o LaidDiscreteAuctionUnderlyingsGroup[1].sent ] >>

(* Discrete Auction Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutDiscreteAuctionUnderlyingsGroups ==
    \A at \in DOMAIN LaidDiscreteAuctionUnderlyingsGroups :
        LET laid == LaidDiscreteAuctionUnderlyingsGroups[at]
            read == DecodeDiscreteAuctionUnderlyingsGroups(laid.sent)
        IN  /\ EncodeDiscreteAuctionUnderlyingsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discrete Auction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscreteAuctionMessage ==
    << [ value |-> [ tradSesOpenTime                  |-> Placed(1, 8),
                     tradSesCloseTimeFrom             |-> Placed(9, 8),
                     tradSesCloseTimeTill             |-> Placed(17, 8),
                     auctionId                        |-> Placed(25, 8),
                     exchangeTradingSessionIdInt32    |-> Placed(33, 4),
                     eventIdOpen                      |-> Placed(37, 4),
                     eventIdClose                     |-> Placed(41, 4),
                     tradePeriodId                    |-> Placed(45, 8),
                     discreteAuctionUnderlyingsGroups |-> LaidDiscreteAuctionUnderlyingsGroups[1].value ],
         sent  |-> Placed(1, 52) \o LaidDiscreteAuctionUnderlyingsGroups[1].sent ] >>

(* Discrete Auction Message writes every byte where the model places it, and reads it from there *)
LayoutDiscreteAuctionMessage ==
    \A at \in DOMAIN LaidDiscreteAuctionMessage :
        LET laid == LaidDiscreteAuctionMessage[at]
            read == DecodeDiscreteAuctionMessage(laid.sent)
        IN  /\ EncodeDiscreteAuctionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Related Sym Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRelatedSymGroup ==
    << [ value |-> [ securityId            |-> Placed(1, 4),
                     securityTradingStatus |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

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
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidRelatedSymGroup[1].sent \o LaidRelatedSymGroup[1].sent ] >>

(* Related Sym Groups writes every byte where the model places it, and reads it from there *)
LayoutRelatedSymGroups ==
    \A at \in DOMAIN LaidRelatedSymGroups :
        LET laid == LaidRelatedSymGroups[at]
            read == DecodeRelatedSymGroups(laid.sent)
        IN  /\ EncodeRelatedSymGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Mass Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityMassStatusMessage ==
    << [ value |-> [ relatedSymGroups |-> LaidRelatedSymGroups[1].value ],
         sent  |-> LaidRelatedSymGroups[1].sent ] >>

(* Security Mass Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityMassStatusMessage ==
    \A at \in DOMAIN LaidSecurityMassStatusMessage :
        LET laid == LaidSecurityMassStatusMessage[at]
            read == DecodeSecurityMassStatusMessage(laid.sent)
        IN  /\ EncodeSecurityMassStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Group Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityGroupStatusMessage ==
    << [ value |-> [ securityGroupId        |-> Placed(1, 8),
                     haltType               |-> Placed(9, 1),
                     tradeModeMask          |-> Placed(10, 4),
                     groupMaskOptional      |-> Placed(14, 8),
                     sectionIdOptional      |-> Placed(22, 4),
                     baseContractIdOptional |-> Placed(26, 4),
                     securityTradingStatus  |-> Placed(30, 1),
                     statusChangeTime       |-> Placed(31, 8) ],
         sent  |-> Placed(1, 38) ] >>

(* Security Group Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityGroupStatusMessage ==
    \A at \in DOMAIN LaidSecurityGroupStatusMessage :
        LET laid == LaidSecurityGroupStatusMessage[at]
            read == DecodeSecurityGroupStatusMessage(laid.sent)
        IN  /\ EncodeSecurityGroupStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ blockLength |-> Placed(1, 2),
              schemaId    |-> Placed(5, 2),
              version     |-> Placed(7, 2),
              payload     |-> [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<1, 0>> \o Placed(5, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> LaidSequenceResetMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o Placed(5, 4) \o LaidSequenceResetMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> LaidSecurityStatusMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<28, 0>> \o Placed(5, 4) \o LaidSecurityStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradingSessionStatusMessageCode, body |-> LaidTradingSessionStatusMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<26, 0>> \o Placed(5, 4) \o LaidTradingSessionStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DiscreteAuctionMessageCode, body |-> LaidDiscreteAuctionMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<24, 0>> \o Placed(5, 4) \o LaidDiscreteAuctionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityMassStatusMessageCode, body |-> LaidSecurityMassStatusMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<19, 0>> \o Placed(5, 4) \o LaidSecurityMassStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityGroupStatusMessageCode, body |-> LaidSecurityGroupStatusMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<22, 0>> \o Placed(5, 4) \o LaidSecurityGroupStatusMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Udp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUdpPacket ==
    << [ value |-> [ marketDataPacketHeader  |-> LaidMarketDataPacketHeader[1].value,
                     incrementalPacketHeader |-> LaidIncrementalPacketHeader[1].value,
                     message                 |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMarketDataPacketHeader[1].sent \o LaidIncrementalPacketHeader[1].sent \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

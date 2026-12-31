----------------- MODULE NsmEquities_Aggregated_v2_0_2026 ------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) TotalView Aggregated v2.0.2026                                 *)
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
(* Note: a Message Count of 0 marks Heartbeat and carries no Message.      *)
(*                                                                         *)
(* Note: a Message Count of 0 marks End Of Session and carries no Message. *)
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
(* System Event Message: 9 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      eventCode      : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         eventCode      |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      eventCode      |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Stock Directory Message: 36 bytes                                       *)
(***************************************************************************)

StockDirectoryMessage ==
    [ trackingNumber              : Sample(2),
      timestamp                   : Sample(6),
      stock                       : Sample(8),
      marketCategory              : Sample(1),
      financialStatusIndicator    : Sample(1),
      roundLotSize                : Sample(4),
      roundLotsOnly               : Sample(1),
      issueClassification         : Sample(1),
      issueSubType                : Sample(2),
      authenticity                : Sample(1),
      shortSaleThresholdIndicator : Sample(1),
      ipoFlag                     : Sample(1),
      luldReferencePriceTier      : Sample(1),
      etpFlag                     : Sample(1),
      etpLeverageFactor           : Sample(4),
      inverseIndicator            : Sample(1) ]

EncodeStockDirectoryMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.marketCategory
        \o message.financialStatusIndicator
        \o message.roundLotSize
        \o message.roundLotsOnly
        \o message.issueClassification
        \o message.issueSubType
        \o message.authenticity
        \o message.shortSaleThresholdIndicator
        \o message.ipoFlag
        \o message.luldReferencePriceTier
        \o message.etpFlag
        \o message.etpLeverageFactor
        \o message.inverseIndicator

DecodeStockDirectoryMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET marketCategory == ReadBytes(stock.rest, 1) IN IF ~marketCategory.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(marketCategory.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(financialStatusIndicator.rest, 4) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET roundLotsOnly == ReadBytes(roundLotSize.rest, 1) IN IF ~roundLotsOnly.ok THEN Fail ELSE
    LET issueClassification == ReadBytes(roundLotsOnly.rest, 1) IN IF ~issueClassification.ok THEN Fail ELSE
    LET issueSubType == ReadBytes(issueClassification.rest, 2) IN IF ~issueSubType.ok THEN Fail ELSE
    LET authenticity == ReadBytes(issueSubType.rest, 1) IN IF ~authenticity.ok THEN Fail ELSE
    LET shortSaleThresholdIndicator == ReadBytes(authenticity.rest, 1) IN IF ~shortSaleThresholdIndicator.ok THEN Fail ELSE
    LET ipoFlag == ReadBytes(shortSaleThresholdIndicator.rest, 1) IN IF ~ipoFlag.ok THEN Fail ELSE
    LET luldReferencePriceTier == ReadBytes(ipoFlag.rest, 1) IN IF ~luldReferencePriceTier.ok THEN Fail ELSE
    LET etpFlag == ReadBytes(luldReferencePriceTier.rest, 1) IN IF ~etpFlag.ok THEN Fail ELSE
    LET etpLeverageFactor == ReadBytes(etpFlag.rest, 4) IN IF ~etpLeverageFactor.ok THEN Fail ELSE
    LET inverseIndicator == ReadBytes(etpLeverageFactor.rest, 1) IN IF ~inverseIndicator.ok THEN Fail ELSE
    Ok([ trackingNumber              |-> trackingNumber.value,
         timestamp                   |-> timestamp.value,
         stock                       |-> stock.value,
         marketCategory              |-> marketCategory.value,
         financialStatusIndicator    |-> financialStatusIndicator.value,
         roundLotSize                |-> roundLotSize.value,
         roundLotsOnly               |-> roundLotsOnly.value,
         issueClassification         |-> issueClassification.value,
         issueSubType                |-> issueSubType.value,
         authenticity                |-> authenticity.value,
         shortSaleThresholdIndicator |-> shortSaleThresholdIndicator.value,
         ipoFlag                     |-> ipoFlag.value,
         luldReferencePriceTier      |-> luldReferencePriceTier.value,
         etpFlag                     |-> etpFlag.value,
         etpLeverageFactor           |-> etpLeverageFactor.value,
         inverseIndicator            |-> inverseIndicator.value ], inverseIndicator.rest)

ZeroStockDirectoryMessage ==
    [ trackingNumber              |-> [i \in 1 .. 2 |-> 0],
      timestamp                   |-> [i \in 1 .. 6 |-> 0],
      stock                       |-> [i \in 1 .. 8 |-> 0],
      marketCategory              |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator    |-> [i \in 1 .. 1 |-> 0],
      roundLotSize                |-> [i \in 1 .. 4 |-> 0],
      roundLotsOnly               |-> [i \in 1 .. 1 |-> 0],
      issueClassification         |-> [i \in 1 .. 1 |-> 0],
      issueSubType                |-> [i \in 1 .. 2 |-> 0],
      authenticity                |-> [i \in 1 .. 1 |-> 0],
      shortSaleThresholdIndicator |-> [i \in 1 .. 1 |-> 0],
      ipoFlag                     |-> [i \in 1 .. 1 |-> 0],
      luldReferencePriceTier      |-> [i \in 1 .. 1 |-> 0],
      etpFlag                     |-> [i \in 1 .. 1 |-> 0],
      etpLeverageFactor           |-> [i \in 1 .. 4 |-> 0],
      inverseIndicator            |-> [i \in 1 .. 1 |-> 0] ]

(* Stock Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedStockDirectoryMessage ==
    { ZeroStockDirectoryMessage }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.marketCategory = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.roundLotSize = one] : one \in Sample(4) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.roundLotsOnly = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.issueClassification = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.issueSubType = one] : one \in Sample(2) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.authenticity = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.shortSaleThresholdIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.ipoFlag = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.luldReferencePriceTier = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.etpFlag = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.etpLeverageFactor = one] : one \in Sample(4) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.inverseIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Stock Trading Action Message: 21 bytes                                  *)
(***************************************************************************)

StockTradingActionMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      stock          : Sample(8),
      tradingState   : Sample(1),
      reason         : Sample(4) ]

EncodeStockTradingActionMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.tradingState
        \o message.reason

DecodeStockTradingActionMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET tradingState == ReadBytes(stock.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET reason == ReadBytes(tradingState.rest, 4) IN IF ~reason.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         stock          |-> stock.value,
         tradingState   |-> tradingState.value,
         reason         |-> reason.value ], reason.rest)

ZeroStockTradingActionMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      stock          |-> [i \in 1 .. 8 |-> 0],
      tradingState   |-> [i \in 1 .. 1 |-> 0],
      reason         |-> [i \in 1 .. 4 |-> 0] ]

(* Stock Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedStockTradingActionMessage ==
    { ZeroStockTradingActionMessage }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.reason = one] : one \in Sample(4) }

(***************************************************************************)
(* Reg Sho Short Sale Price Test Restricted Indicator Message: 17 bytes    *)
(***************************************************************************)

RegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      stock          : Sample(8),
      regShoAction   : Sample(1) ]

EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.regShoAction

DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(stock.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         stock          |-> stock.value,
         regShoAction   |-> regShoAction.value ], regShoAction.rest)

ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      stock          |-> [i \in 1 .. 8 |-> 0],
      regShoAction   |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Short Sale Price Test Restricted Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    { ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Participant Position Message: 23 bytes                           *)
(***************************************************************************)

MarketParticipantPositionMessage ==
    [ trackingNumber         : Sample(2),
      timestamp              : Sample(6),
      mpid                   : Sample(4),
      stock                  : Sample(8),
      primaryMarketMaker     : Sample(1),
      marketMakerMode        : Sample(1),
      marketParticipantState : Sample(1) ]

EncodeMarketParticipantPositionMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.mpid
        \o message.stock
        \o message.primaryMarketMaker
        \o message.marketMakerMode
        \o message.marketParticipantState

DecodeMarketParticipantPositionMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET mpid == ReadBytes(timestamp.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET stock == ReadBytes(mpid.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET primaryMarketMaker == ReadBytes(stock.rest, 1) IN IF ~primaryMarketMaker.ok THEN Fail ELSE
    LET marketMakerMode == ReadBytes(primaryMarketMaker.rest, 1) IN IF ~marketMakerMode.ok THEN Fail ELSE
    LET marketParticipantState == ReadBytes(marketMakerMode.rest, 1) IN IF ~marketParticipantState.ok THEN Fail ELSE
    Ok([ trackingNumber         |-> trackingNumber.value,
         timestamp              |-> timestamp.value,
         mpid                   |-> mpid.value,
         stock                  |-> stock.value,
         primaryMarketMaker     |-> primaryMarketMaker.value,
         marketMakerMode        |-> marketMakerMode.value,
         marketParticipantState |-> marketParticipantState.value ], marketParticipantState.rest)

ZeroMarketParticipantPositionMessage ==
    [ trackingNumber         |-> [i \in 1 .. 2 |-> 0],
      timestamp              |-> [i \in 1 .. 6 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      stock                  |-> [i \in 1 .. 8 |-> 0],
      primaryMarketMaker     |-> [i \in 1 .. 1 |-> 0],
      marketMakerMode        |-> [i \in 1 .. 1 |-> 0],
      marketParticipantState |-> [i \in 1 .. 1 |-> 0] ]

(* Market Participant Position Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketParticipantPositionMessage ==
    { ZeroMarketParticipantPositionMessage }
        \cup { [ZeroMarketParticipantPositionMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroMarketParticipantPositionMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroMarketParticipantPositionMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroMarketParticipantPositionMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroMarketParticipantPositionMessage EXCEPT !.primaryMarketMaker = one] : one \in Sample(1) }
        \cup { [ZeroMarketParticipantPositionMessage EXCEPT !.marketMakerMode = one] : one \in Sample(1) }
        \cup { [ZeroMarketParticipantPositionMessage EXCEPT !.marketParticipantState = one] : one \in Sample(1) }

(***************************************************************************)
(* Mwcb Decline Level Message: 32 bytes                                    *)
(***************************************************************************)

MwcbDeclineLevelMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      level1         : Sample(8),
      level2         : Sample(8),
      level3         : Sample(8) ]

EncodeMwcbDeclineLevelMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.level1
        \o message.level2
        \o message.level3

DecodeMwcbDeclineLevelMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET level1 == ReadBytes(timestamp.rest, 8) IN IF ~level1.ok THEN Fail ELSE
    LET level2 == ReadBytes(level1.rest, 8) IN IF ~level2.ok THEN Fail ELSE
    LET level3 == ReadBytes(level2.rest, 8) IN IF ~level3.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         level1         |-> level1.value,
         level2         |-> level2.value,
         level3         |-> level3.value ], level3.rest)

ZeroMwcbDeclineLevelMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      level1         |-> [i \in 1 .. 8 |-> 0],
      level2         |-> [i \in 1 .. 8 |-> 0],
      level3         |-> [i \in 1 .. 8 |-> 0] ]

(* Mwcb Decline Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbDeclineLevelMessage ==
    { ZeroMwcbDeclineLevelMessage }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level1 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level2 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level3 = one] : one \in Sample(8) }

(***************************************************************************)
(* Mwcb Status Message: 9 bytes                                            *)
(***************************************************************************)

MwcbStatusMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      breachedLevel  : Sample(1) ]

EncodeMwcbStatusMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.breachedLevel

DecodeMwcbStatusMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET breachedLevel == ReadBytes(timestamp.rest, 1) IN IF ~breachedLevel.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         breachedLevel  |-> breachedLevel.value ], breachedLevel.rest)

ZeroMwcbStatusMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      breachedLevel  |-> [i \in 1 .. 1 |-> 0] ]

(* Mwcb Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbStatusMessage ==
    { ZeroMwcbStatusMessage }
        \cup { [ZeroMwcbStatusMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroMwcbStatusMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroMwcbStatusMessage EXCEPT !.breachedLevel = one] : one \in Sample(1) }

(***************************************************************************)
(* Ipo Quoting Period Update Message: 25 bytes                             *)
(***************************************************************************)

IpoQuotingPeriodUpdateMessage ==
    [ trackingNumber               : Sample(2),
      timestamp                    : Sample(6),
      stock                        : Sample(8),
      ipoQuotationReleaseTime      : Sample(4),
      ipoQuotationReleaseQualifier : Sample(1),
      ipoPrice                     : Sample(4) ]

EncodeIpoQuotingPeriodUpdateMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.ipoQuotationReleaseTime
        \o message.ipoQuotationReleaseQualifier
        \o message.ipoPrice

DecodeIpoQuotingPeriodUpdateMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET ipoQuotationReleaseTime == ReadBytes(stock.rest, 4) IN IF ~ipoQuotationReleaseTime.ok THEN Fail ELSE
    LET ipoQuotationReleaseQualifier == ReadBytes(ipoQuotationReleaseTime.rest, 1) IN IF ~ipoQuotationReleaseQualifier.ok THEN Fail ELSE
    LET ipoPrice == ReadBytes(ipoQuotationReleaseQualifier.rest, 4) IN IF ~ipoPrice.ok THEN Fail ELSE
    Ok([ trackingNumber               |-> trackingNumber.value,
         timestamp                    |-> timestamp.value,
         stock                        |-> stock.value,
         ipoQuotationReleaseTime      |-> ipoQuotationReleaseTime.value,
         ipoQuotationReleaseQualifier |-> ipoQuotationReleaseQualifier.value,
         ipoPrice                     |-> ipoPrice.value ], ipoPrice.rest)

ZeroIpoQuotingPeriodUpdateMessage ==
    [ trackingNumber               |-> [i \in 1 .. 2 |-> 0],
      timestamp                    |-> [i \in 1 .. 6 |-> 0],
      stock                        |-> [i \in 1 .. 8 |-> 0],
      ipoQuotationReleaseTime      |-> [i \in 1 .. 4 |-> 0],
      ipoQuotationReleaseQualifier |-> [i \in 1 .. 1 |-> 0],
      ipoPrice                     |-> [i \in 1 .. 4 |-> 0] ]

(* Ipo Quoting Period Update Message at zero, then each field in turn at the values it is checked at *)
CheckedIpoQuotingPeriodUpdateMessage ==
    { ZeroIpoQuotingPeriodUpdateMessage }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.ipoQuotationReleaseTime = one] : one \in Sample(4) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.ipoQuotationReleaseQualifier = one] : one \in Sample(1) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.ipoPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Luld Auction Collar Message: 32 bytes                                   *)
(***************************************************************************)

LuldAuctionCollarMessage ==
    [ trackingNumber              : Sample(2),
      timestamp                   : Sample(6),
      stock                       : Sample(8),
      auctionCollarReferencePrice : Sample(4),
      upperAuctionCollarPrice     : Sample(4),
      lowerAuctionCollarPrice     : Sample(4),
      auctionCollarExtension      : Sample(4) ]

EncodeLuldAuctionCollarMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.auctionCollarReferencePrice
        \o message.upperAuctionCollarPrice
        \o message.lowerAuctionCollarPrice
        \o message.auctionCollarExtension

DecodeLuldAuctionCollarMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET auctionCollarReferencePrice == ReadBytes(stock.rest, 4) IN IF ~auctionCollarReferencePrice.ok THEN Fail ELSE
    LET upperAuctionCollarPrice == ReadBytes(auctionCollarReferencePrice.rest, 4) IN IF ~upperAuctionCollarPrice.ok THEN Fail ELSE
    LET lowerAuctionCollarPrice == ReadBytes(upperAuctionCollarPrice.rest, 4) IN IF ~lowerAuctionCollarPrice.ok THEN Fail ELSE
    LET auctionCollarExtension == ReadBytes(lowerAuctionCollarPrice.rest, 4) IN IF ~auctionCollarExtension.ok THEN Fail ELSE
    Ok([ trackingNumber              |-> trackingNumber.value,
         timestamp                   |-> timestamp.value,
         stock                       |-> stock.value,
         auctionCollarReferencePrice |-> auctionCollarReferencePrice.value,
         upperAuctionCollarPrice     |-> upperAuctionCollarPrice.value,
         lowerAuctionCollarPrice     |-> lowerAuctionCollarPrice.value,
         auctionCollarExtension      |-> auctionCollarExtension.value ], auctionCollarExtension.rest)

ZeroLuldAuctionCollarMessage ==
    [ trackingNumber              |-> [i \in 1 .. 2 |-> 0],
      timestamp                   |-> [i \in 1 .. 6 |-> 0],
      stock                       |-> [i \in 1 .. 8 |-> 0],
      auctionCollarReferencePrice |-> [i \in 1 .. 4 |-> 0],
      upperAuctionCollarPrice     |-> [i \in 1 .. 4 |-> 0],
      lowerAuctionCollarPrice     |-> [i \in 1 .. 4 |-> 0],
      auctionCollarExtension      |-> [i \in 1 .. 4 |-> 0] ]

(* Luld Auction Collar Message at zero, then each field in turn at the values it is checked at *)
CheckedLuldAuctionCollarMessage ==
    { ZeroLuldAuctionCollarMessage }
        \cup { [ZeroLuldAuctionCollarMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroLuldAuctionCollarMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroLuldAuctionCollarMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroLuldAuctionCollarMessage EXCEPT !.auctionCollarReferencePrice = one] : one \in Sample(4) }
        \cup { [ZeroLuldAuctionCollarMessage EXCEPT !.upperAuctionCollarPrice = one] : one \in Sample(4) }
        \cup { [ZeroLuldAuctionCollarMessage EXCEPT !.lowerAuctionCollarPrice = one] : one \in Sample(4) }
        \cup { [ZeroLuldAuctionCollarMessage EXCEPT !.auctionCollarExtension = one] : one \in Sample(4) }

(***************************************************************************)
(* Operational Halt Message: 18 bytes                                      *)
(***************************************************************************)

OperationalHaltMessage ==
    [ trackingNumber        : Sample(2),
      timestamp             : Sample(6),
      stock                 : Sample(8),
      marketCode            : Sample(1),
      operationalHaltAction : Sample(1) ]

EncodeOperationalHaltMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.marketCode
        \o message.operationalHaltAction

DecodeOperationalHaltMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET marketCode == ReadBytes(stock.rest, 1) IN IF ~marketCode.ok THEN Fail ELSE
    LET operationalHaltAction == ReadBytes(marketCode.rest, 1) IN IF ~operationalHaltAction.ok THEN Fail ELSE
    Ok([ trackingNumber        |-> trackingNumber.value,
         timestamp             |-> timestamp.value,
         stock                 |-> stock.value,
         marketCode            |-> marketCode.value,
         operationalHaltAction |-> operationalHaltAction.value ], operationalHaltAction.rest)

ZeroOperationalHaltMessage ==
    [ trackingNumber        |-> [i \in 1 .. 2 |-> 0],
      timestamp             |-> [i \in 1 .. 6 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      marketCode            |-> [i \in 1 .. 1 |-> 0],
      operationalHaltAction |-> [i \in 1 .. 1 |-> 0] ]

(* Operational Halt Message at zero, then each field in turn at the values it is checked at *)
CheckedOperationalHaltMessage ==
    { ZeroOperationalHaltMessage }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.marketCode = one] : one \in Sample(1) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.operationalHaltAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Price Level Update Message: 33 bytes                                    *)
(***************************************************************************)

PriceLevelUpdateMessage ==
    [ trackingNumber    : Sample(2),
      timestamp         : Sample(6),
      marketSide        : Sample(1),
      participantShares : Sample(4),
      aggregateShares   : Sample(4),
      stock             : Sample(8),
      price             : Sample(4),
      mpid              : Sample(4) ]

EncodePriceLevelUpdateMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.marketSide
        \o message.participantShares
        \o message.aggregateShares
        \o message.stock
        \o message.price
        \o message.mpid

DecodePriceLevelUpdateMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketSide == ReadBytes(timestamp.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    LET participantShares == ReadBytes(marketSide.rest, 4) IN IF ~participantShares.ok THEN Fail ELSE
    LET aggregateShares == ReadBytes(participantShares.rest, 4) IN IF ~aggregateShares.ok THEN Fail ELSE
    LET stock == ReadBytes(aggregateShares.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET price == ReadBytes(stock.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET mpid == ReadBytes(price.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    Ok([ trackingNumber    |-> trackingNumber.value,
         timestamp         |-> timestamp.value,
         marketSide        |-> marketSide.value,
         participantShares |-> participantShares.value,
         aggregateShares   |-> aggregateShares.value,
         stock             |-> stock.value,
         price             |-> price.value,
         mpid              |-> mpid.value ], mpid.rest)

ZeroPriceLevelUpdateMessage ==
    [ trackingNumber    |-> [i \in 1 .. 2 |-> 0],
      timestamp         |-> [i \in 1 .. 6 |-> 0],
      marketSide        |-> [i \in 1 .. 1 |-> 0],
      participantShares |-> [i \in 1 .. 4 |-> 0],
      aggregateShares   |-> [i \in 1 .. 4 |-> 0],
      stock             |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 4 |-> 0],
      mpid              |-> [i \in 1 .. 4 |-> 0] ]

(* Price Level Update Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceLevelUpdateMessage ==
    { ZeroPriceLevelUpdateMessage }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.participantShares = one] : one \in Sample(4) }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.aggregateShares = one] : one \in Sample(4) }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroPriceLevelUpdateMessage EXCEPT !.mpid = one] : one \in Sample(4) }

(***************************************************************************)
(* Net Order Imbalance Indicator Message: 47 bytes                         *)
(***************************************************************************)

NetOrderImbalanceIndicatorMessage ==
    [ trackingNumber          : Sample(2),
      timestamp               : Sample(6),
      pairedShares            : Sample(8),
      imbalanceShares         : Sample(8),
      imbalanceDirection      : Sample(1),
      stock                   : Sample(8),
      farPrice                : Sample(4),
      nearPrice               : Sample(4),
      currentReferencePrice   : Sample(4),
      crossType               : Sample(1),
      priceVariationIndicator : Sample(1) ]

EncodeNetOrderImbalanceIndicatorMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.pairedShares
        \o message.imbalanceShares
        \o message.imbalanceDirection
        \o message.stock
        \o message.farPrice
        \o message.nearPrice
        \o message.currentReferencePrice
        \o message.crossType
        \o message.priceVariationIndicator

DecodeNetOrderImbalanceIndicatorMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET pairedShares == ReadBytes(timestamp.rest, 8) IN IF ~pairedShares.ok THEN Fail ELSE
    LET imbalanceShares == ReadBytes(pairedShares.rest, 8) IN IF ~imbalanceShares.ok THEN Fail ELSE
    LET imbalanceDirection == ReadBytes(imbalanceShares.rest, 1) IN IF ~imbalanceDirection.ok THEN Fail ELSE
    LET stock == ReadBytes(imbalanceDirection.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET farPrice == ReadBytes(stock.rest, 4) IN IF ~farPrice.ok THEN Fail ELSE
    LET nearPrice == ReadBytes(farPrice.rest, 4) IN IF ~nearPrice.ok THEN Fail ELSE
    LET currentReferencePrice == ReadBytes(nearPrice.rest, 4) IN IF ~currentReferencePrice.ok THEN Fail ELSE
    LET crossType == ReadBytes(currentReferencePrice.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET priceVariationIndicator == ReadBytes(crossType.rest, 1) IN IF ~priceVariationIndicator.ok THEN Fail ELSE
    Ok([ trackingNumber          |-> trackingNumber.value,
         timestamp               |-> timestamp.value,
         pairedShares            |-> pairedShares.value,
         imbalanceShares         |-> imbalanceShares.value,
         imbalanceDirection      |-> imbalanceDirection.value,
         stock                   |-> stock.value,
         farPrice                |-> farPrice.value,
         nearPrice               |-> nearPrice.value,
         currentReferencePrice   |-> currentReferencePrice.value,
         crossType               |-> crossType.value,
         priceVariationIndicator |-> priceVariationIndicator.value ], priceVariationIndicator.rest)

ZeroNetOrderImbalanceIndicatorMessage ==
    [ trackingNumber          |-> [i \in 1 .. 2 |-> 0],
      timestamp               |-> [i \in 1 .. 6 |-> 0],
      pairedShares            |-> [i \in 1 .. 8 |-> 0],
      imbalanceShares         |-> [i \in 1 .. 8 |-> 0],
      imbalanceDirection      |-> [i \in 1 .. 1 |-> 0],
      stock                   |-> [i \in 1 .. 8 |-> 0],
      farPrice                |-> [i \in 1 .. 4 |-> 0],
      nearPrice               |-> [i \in 1 .. 4 |-> 0],
      currentReferencePrice   |-> [i \in 1 .. 4 |-> 0],
      crossType               |-> [i \in 1 .. 1 |-> 0],
      priceVariationIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Net Order Imbalance Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedNetOrderImbalanceIndicatorMessage ==
    { ZeroNetOrderImbalanceIndicatorMessage }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.pairedShares = one] : one \in Sample(8) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.imbalanceShares = one] : one \in Sample(8) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.imbalanceDirection = one] : one \in Sample(1) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.farPrice = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.nearPrice = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.currentReferencePrice = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroNetOrderImbalanceIndicatorMessage EXCEPT !.priceVariationIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Retail Price Improvement Indicator Message: 17 bytes                    *)
(***************************************************************************)

RetailPriceImprovementIndicatorMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      stock          : Sample(8),
      interestFlag   : Sample(1) ]

EncodeRetailPriceImprovementIndicatorMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.interestFlag

DecodeRetailPriceImprovementIndicatorMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET interestFlag == ReadBytes(stock.rest, 1) IN IF ~interestFlag.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         stock          |-> stock.value,
         interestFlag   |-> interestFlag.value ], interestFlag.rest)

ZeroRetailPriceImprovementIndicatorMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      stock          |-> [i \in 1 .. 8 |-> 0],
      interestFlag   |-> [i \in 1 .. 1 |-> 0] ]

(* Retail Price Improvement Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRetailPriceImprovementIndicatorMessage ==
    { ZeroRetailPriceImprovementIndicatorMessage }
        \cup { [ZeroRetailPriceImprovementIndicatorMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroRetailPriceImprovementIndicatorMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroRetailPriceImprovementIndicatorMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroRetailPriceImprovementIndicatorMessage EXCEPT !.interestFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Direct Listing With Capital Raise Price Discovery Message: 45 bytes     *)
(***************************************************************************)

DirectListingWithCapitalRaisePriceDiscoveryMessage ==
    [ trackingNumber        : Sample(2),
      timestamp             : Sample(6),
      stock                 : Sample(8),
      openEligibilityStatus : Sample(1),
      minimumAllowablePrice : Sample(4),
      maximumAllowablePrice : Sample(4),
      nearExecutionPrice    : Sample(4),
      nearExecutionTime     : Sample(8),
      lowerPriceRangeCollar : Sample(4),
      upperPriceRangeCollar : Sample(4) ]

EncodeDirectListingWithCapitalRaisePriceDiscoveryMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.openEligibilityStatus
        \o message.minimumAllowablePrice
        \o message.maximumAllowablePrice
        \o message.nearExecutionPrice
        \o message.nearExecutionTime
        \o message.lowerPriceRangeCollar
        \o message.upperPriceRangeCollar

DecodeDirectListingWithCapitalRaisePriceDiscoveryMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET openEligibilityStatus == ReadBytes(stock.rest, 1) IN IF ~openEligibilityStatus.ok THEN Fail ELSE
    LET minimumAllowablePrice == ReadBytes(openEligibilityStatus.rest, 4) IN IF ~minimumAllowablePrice.ok THEN Fail ELSE
    LET maximumAllowablePrice == ReadBytes(minimumAllowablePrice.rest, 4) IN IF ~maximumAllowablePrice.ok THEN Fail ELSE
    LET nearExecutionPrice == ReadBytes(maximumAllowablePrice.rest, 4) IN IF ~nearExecutionPrice.ok THEN Fail ELSE
    LET nearExecutionTime == ReadBytes(nearExecutionPrice.rest, 8) IN IF ~nearExecutionTime.ok THEN Fail ELSE
    LET lowerPriceRangeCollar == ReadBytes(nearExecutionTime.rest, 4) IN IF ~lowerPriceRangeCollar.ok THEN Fail ELSE
    LET upperPriceRangeCollar == ReadBytes(lowerPriceRangeCollar.rest, 4) IN IF ~upperPriceRangeCollar.ok THEN Fail ELSE
    Ok([ trackingNumber        |-> trackingNumber.value,
         timestamp             |-> timestamp.value,
         stock                 |-> stock.value,
         openEligibilityStatus |-> openEligibilityStatus.value,
         minimumAllowablePrice |-> minimumAllowablePrice.value,
         maximumAllowablePrice |-> maximumAllowablePrice.value,
         nearExecutionPrice    |-> nearExecutionPrice.value,
         nearExecutionTime     |-> nearExecutionTime.value,
         lowerPriceRangeCollar |-> lowerPriceRangeCollar.value,
         upperPriceRangeCollar |-> upperPriceRangeCollar.value ], upperPriceRangeCollar.rest)

ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage ==
    [ trackingNumber        |-> [i \in 1 .. 2 |-> 0],
      timestamp             |-> [i \in 1 .. 6 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      openEligibilityStatus |-> [i \in 1 .. 1 |-> 0],
      minimumAllowablePrice |-> [i \in 1 .. 4 |-> 0],
      maximumAllowablePrice |-> [i \in 1 .. 4 |-> 0],
      nearExecutionPrice    |-> [i \in 1 .. 4 |-> 0],
      nearExecutionTime     |-> [i \in 1 .. 8 |-> 0],
      lowerPriceRangeCollar |-> [i \in 1 .. 4 |-> 0],
      upperPriceRangeCollar |-> [i \in 1 .. 4 |-> 0] ]

(* Direct Listing With Capital Raise Price Discovery Message at zero, then each field in turn at the values it is checked at *)
CheckedDirectListingWithCapitalRaisePriceDiscoveryMessage ==
    { ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.openEligibilityStatus = one] : one \in Sample(1) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.minimumAllowablePrice = one] : one \in Sample(4) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.maximumAllowablePrice = one] : one \in Sample(4) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.nearExecutionPrice = one] : one \in Sample(4) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.nearExecutionTime = one] : one \in Sample(8) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.lowerPriceRangeCollar = one] : one \in Sample(4) }
        \cup { [ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage EXCEPT !.upperPriceRangeCollar = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
StockDirectoryMessageCode == 82  \* "R"
StockTradingActionMessageCode == 72  \* "H"
RegShoShortSalePriceTestRestrictedIndicatorMessageCode == 89  \* "Y"
MarketParticipantPositionMessageCode == 80  \* "P"
MwcbDeclineLevelMessageCode == 86  \* "V"
MwcbStatusMessageCode == 87  \* "W"
IpoQuotingPeriodUpdateMessageCode == 75  \* "K"
LuldAuctionCollarMessageCode == 74  \* "J"
OperationalHaltMessageCode == 104  \* "h"
PriceLevelUpdateMessageCode == 85  \* "U"
NetOrderImbalanceIndicatorMessageCode == 73  \* "I"
RetailPriceImprovementIndicatorMessageCode == 78  \* "N"
DirectListingWithCapitalRaisePriceDiscoveryMessageCode == 79  \* "O"

Payload ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {StockDirectoryMessageCode}, body : StockDirectoryMessage ]
        \cup [ tag : {StockTradingActionMessageCode}, body : StockTradingActionMessage ]
        \cup [ tag : {RegShoShortSalePriceTestRestrictedIndicatorMessageCode}, body : RegShoShortSalePriceTestRestrictedIndicatorMessage ]
        \cup [ tag : {MarketParticipantPositionMessageCode}, body : MarketParticipantPositionMessage ]
        \cup [ tag : {MwcbDeclineLevelMessageCode}, body : MwcbDeclineLevelMessage ]
        \cup [ tag : {MwcbStatusMessageCode}, body : MwcbStatusMessage ]
        \cup [ tag : {IpoQuotingPeriodUpdateMessageCode}, body : IpoQuotingPeriodUpdateMessage ]
        \cup [ tag : {LuldAuctionCollarMessageCode}, body : LuldAuctionCollarMessage ]
        \cup [ tag : {OperationalHaltMessageCode}, body : OperationalHaltMessage ]
        \cup [ tag : {PriceLevelUpdateMessageCode}, body : PriceLevelUpdateMessage ]
        \cup [ tag : {NetOrderImbalanceIndicatorMessageCode}, body : NetOrderImbalanceIndicatorMessage ]
        \cup [ tag : {RetailPriceImprovementIndicatorMessageCode}, body : RetailPriceImprovementIndicatorMessage ]
        \cup [ tag : {DirectListingWithCapitalRaisePriceDiscoveryMessageCode}, body : DirectListingWithCapitalRaisePriceDiscoveryMessage ]

EncodePayload(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = StockDirectoryMessageCode -> EncodeStockDirectoryMessage(message.body)
      [] message.tag = StockTradingActionMessageCode -> EncodeStockTradingActionMessage(message.body)
      [] message.tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message.body)
      [] message.tag = MarketParticipantPositionMessageCode -> EncodeMarketParticipantPositionMessage(message.body)
      [] message.tag = MwcbDeclineLevelMessageCode -> EncodeMwcbDeclineLevelMessage(message.body)
      [] message.tag = MwcbStatusMessageCode -> EncodeMwcbStatusMessage(message.body)
      [] message.tag = IpoQuotingPeriodUpdateMessageCode -> EncodeIpoQuotingPeriodUpdateMessage(message.body)
      [] message.tag = LuldAuctionCollarMessageCode -> EncodeLuldAuctionCollarMessage(message.body)
      [] message.tag = OperationalHaltMessageCode -> EncodeOperationalHaltMessage(message.body)
      [] message.tag = PriceLevelUpdateMessageCode -> EncodePriceLevelUpdateMessage(message.body)
      [] message.tag = NetOrderImbalanceIndicatorMessageCode -> EncodeNetOrderImbalanceIndicatorMessage(message.body)
      [] message.tag = RetailPriceImprovementIndicatorMessageCode -> EncodeRetailPriceImprovementIndicatorMessage(message.body)
      [] message.tag = DirectListingWithCapitalRaisePriceDiscoveryMessageCode -> EncodeDirectListingWithCapitalRaisePriceDiscoveryMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = StockDirectoryMessageCode -> DecodeStockDirectoryMessage(bytes)
              [] tag = StockTradingActionMessageCode -> DecodeStockTradingActionMessage(bytes)
              [] tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes)
              [] tag = MarketParticipantPositionMessageCode -> DecodeMarketParticipantPositionMessage(bytes)
              [] tag = MwcbDeclineLevelMessageCode -> DecodeMwcbDeclineLevelMessage(bytes)
              [] tag = MwcbStatusMessageCode -> DecodeMwcbStatusMessage(bytes)
              [] tag = IpoQuotingPeriodUpdateMessageCode -> DecodeIpoQuotingPeriodUpdateMessage(bytes)
              [] tag = LuldAuctionCollarMessageCode -> DecodeLuldAuctionCollarMessage(bytes)
              [] tag = OperationalHaltMessageCode -> DecodeOperationalHaltMessage(bytes)
              [] tag = PriceLevelUpdateMessageCode -> DecodePriceLevelUpdateMessage(bytes)
              [] tag = NetOrderImbalanceIndicatorMessageCode -> DecodeNetOrderImbalanceIndicatorMessage(bytes)
              [] tag = RetailPriceImprovementIndicatorMessageCode -> DecodeRetailPriceImprovementIndicatorMessage(bytes)
              [] tag = DirectListingWithCapitalRaisePriceDiscoveryMessageCode -> DecodeDirectListingWithCapitalRaisePriceDiscoveryMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> StockDirectoryMessageCode, body |-> one] : one \in CheckedStockDirectoryMessage }
        \cup { [tag |-> StockTradingActionMessageCode, body |-> one] : one \in CheckedStockTradingActionMessage }
        \cup { [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> one] : one \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [tag |-> MarketParticipantPositionMessageCode, body |-> one] : one \in CheckedMarketParticipantPositionMessage }
        \cup { [tag |-> MwcbDeclineLevelMessageCode, body |-> one] : one \in CheckedMwcbDeclineLevelMessage }
        \cup { [tag |-> MwcbStatusMessageCode, body |-> one] : one \in CheckedMwcbStatusMessage }
        \cup { [tag |-> IpoQuotingPeriodUpdateMessageCode, body |-> one] : one \in CheckedIpoQuotingPeriodUpdateMessage }
        \cup { [tag |-> LuldAuctionCollarMessageCode, body |-> one] : one \in CheckedLuldAuctionCollarMessage }
        \cup { [tag |-> OperationalHaltMessageCode, body |-> one] : one \in CheckedOperationalHaltMessage }
        \cup { [tag |-> PriceLevelUpdateMessageCode, body |-> one] : one \in CheckedPriceLevelUpdateMessage }
        \cup { [tag |-> NetOrderImbalanceIndicatorMessageCode, body |-> one] : one \in CheckedNetOrderImbalanceIndicatorMessage }
        \cup { [tag |-> RetailPriceImprovementIndicatorMessageCode, body |-> one] : one \in CheckedRetailPriceImprovementIndicatorMessage }
        \cup { [tag |-> DirectListingWithCapitalRaisePriceDiscoveryMessageCode, body |-> one] : one \in CheckedDirectListingWithCapitalRaisePriceDiscoveryMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ payload |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the field that counts them says *)
RECURSIVE ReadMessageList(_, _)
ReadMessageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StockDirectoryMessageCode, body |-> ZeroStockDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StockTradingActionMessageCode, body |-> ZeroStockTradingActionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketParticipantPositionMessageCode, body |-> ZeroMarketParticipantPositionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbDeclineLevelMessageCode, body |-> ZeroMwcbDeclineLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbStatusMessageCode, body |-> ZeroMwcbStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IpoQuotingPeriodUpdateMessageCode, body |-> ZeroIpoQuotingPeriodUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LuldAuctionCollarMessageCode, body |-> ZeroLuldAuctionCollarMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OperationalHaltMessageCode, body |-> ZeroOperationalHaltMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PriceLevelUpdateMessageCode, body |-> ZeroPriceLevelUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NetOrderImbalanceIndicatorMessageCode, body |-> ZeroNetOrderImbalanceIndicatorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetailPriceImprovementIndicatorMessageCode, body |-> ZeroRetailPriceImprovementIndicatorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DirectListingWithCapitalRaisePriceDiscoveryMessageCode, body |-> ZeroDirectListingWithCapitalRaisePriceDiscoveryMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session        : Sample(10),
      sequenceNumber : Sample(8),
      message        : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.session
        \o message.sequenceNumber
        \o EncodeUIntBE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 10) IN IF ~session.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(session.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(sequenceNumber.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session        |-> session.value,
         sequenceNumber |-> sequenceNumber.value,
         message        |-> message.value ], message.rest)

ZeroPacket ==
    [ session        |-> [i \in 1 .. 10 |-> 0],
      sequenceNumber |-> [i \in 1 .. 8 |-> 0],
      message        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(10) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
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

(* Every System Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventMessage ==
    \A message \in CheckedSystemEventMessage :
        LET read == DecodeSystemEventMessage(EncodeSystemEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stock Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStockDirectoryMessage ==
    \A message \in CheckedStockDirectoryMessage :
        LET read == DecodeStockDirectoryMessage(EncodeStockDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stock Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStockTradingActionMessage ==
    \A message \in CheckedStockTradingActionMessage :
        LET read == DecodeStockTradingActionMessage(EncodeStockTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reg Sho Short Sale Price Test Restricted Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    \A message \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage :
        LET read == DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Participant Position Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketParticipantPositionMessage ==
    \A message \in CheckedMarketParticipantPositionMessage :
        LET read == DecodeMarketParticipantPositionMessage(EncodeMarketParticipantPositionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mwcb Decline Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMwcbDeclineLevelMessage ==
    \A message \in CheckedMwcbDeclineLevelMessage :
        LET read == DecodeMwcbDeclineLevelMessage(EncodeMwcbDeclineLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mwcb Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMwcbStatusMessage ==
    \A message \in CheckedMwcbStatusMessage :
        LET read == DecodeMwcbStatusMessage(EncodeMwcbStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ipo Quoting Period Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIpoQuotingPeriodUpdateMessage ==
    \A message \in CheckedIpoQuotingPeriodUpdateMessage :
        LET read == DecodeIpoQuotingPeriodUpdateMessage(EncodeIpoQuotingPeriodUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Luld Auction Collar Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLuldAuctionCollarMessage ==
    \A message \in CheckedLuldAuctionCollarMessage :
        LET read == DecodeLuldAuctionCollarMessage(EncodeLuldAuctionCollarMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Operational Halt Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOperationalHaltMessage ==
    \A message \in CheckedOperationalHaltMessage :
        LET read == DecodeOperationalHaltMessage(EncodeOperationalHaltMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Level Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceLevelUpdateMessage ==
    \A message \in CheckedPriceLevelUpdateMessage :
        LET read == DecodePriceLevelUpdateMessage(EncodePriceLevelUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Net Order Imbalance Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNetOrderImbalanceIndicatorMessage ==
    \A message \in CheckedNetOrderImbalanceIndicatorMessage :
        LET read == DecodeNetOrderImbalanceIndicatorMessage(EncodeNetOrderImbalanceIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retail Price Improvement Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetailPriceImprovementIndicatorMessage ==
    \A message \in CheckedRetailPriceImprovementIndicatorMessage :
        LET read == DecodeRetailPriceImprovementIndicatorMessage(EncodeRetailPriceImprovementIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Direct Listing With Capital Raise Price Discovery Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDirectListingWithCapitalRaisePriceDiscoveryMessage ==
    \A message \in CheckedDirectListingWithCapitalRaisePriceDiscoveryMessage :
        LET read == DecodeDirectListingWithCapitalRaisePriceDiscoveryMessage(EncodeDirectListingWithCapitalRaisePriceDiscoveryMessage(message))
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

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     eventCode      |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStockDirectoryMessage ==
    << [ value |-> [ trackingNumber              |-> Placed(1, 2),
                     timestamp                   |-> Placed(3, 6),
                     stock                       |-> Placed(9, 8),
                     marketCategory              |-> Placed(17, 1),
                     financialStatusIndicator    |-> Placed(18, 1),
                     roundLotSize                |-> Placed(19, 4),
                     roundLotsOnly               |-> Placed(23, 1),
                     issueClassification         |-> Placed(24, 1),
                     issueSubType                |-> Placed(25, 2),
                     authenticity                |-> Placed(27, 1),
                     shortSaleThresholdIndicator |-> Placed(28, 1),
                     ipoFlag                     |-> Placed(29, 1),
                     luldReferencePriceTier      |-> Placed(30, 1),
                     etpFlag                     |-> Placed(31, 1),
                     etpLeverageFactor           |-> Placed(32, 4),
                     inverseIndicator            |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Stock Directory Message writes every byte where the model places it, and reads it from there *)
LayoutStockDirectoryMessage ==
    \A at \in DOMAIN LaidStockDirectoryMessage :
        LET laid == LaidStockDirectoryMessage[at]
            read == DecodeStockDirectoryMessage(laid.sent)
        IN  /\ EncodeStockDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStockTradingActionMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     stock          |-> Placed(9, 8),
                     tradingState   |-> Placed(17, 1),
                     reason         |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Stock Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutStockTradingActionMessage ==
    \A at \in DOMAIN LaidStockTradingActionMessage :
        LET laid == LaidStockTradingActionMessage[at]
            read == DecodeStockTradingActionMessage(laid.sent)
        IN  /\ EncodeStockTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     stock          |-> Placed(9, 8),
                     regShoAction   |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    \A at \in DOMAIN LaidRegShoShortSalePriceTestRestrictedIndicatorMessage :
        LET laid == LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[at]
            read == DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.sent)
        IN  /\ EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Participant Position Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketParticipantPositionMessage ==
    << [ value |-> [ trackingNumber         |-> Placed(1, 2),
                     timestamp              |-> Placed(3, 6),
                     mpid                   |-> Placed(9, 4),
                     stock                  |-> Placed(13, 8),
                     primaryMarketMaker     |-> Placed(21, 1),
                     marketMakerMode        |-> Placed(22, 1),
                     marketParticipantState |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Market Participant Position Message writes every byte where the model places it, and reads it from there *)
LayoutMarketParticipantPositionMessage ==
    \A at \in DOMAIN LaidMarketParticipantPositionMessage :
        LET laid == LaidMarketParticipantPositionMessage[at]
            read == DecodeMarketParticipantPositionMessage(laid.sent)
        IN  /\ EncodeMarketParticipantPositionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mwcb Decline Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMwcbDeclineLevelMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     level1         |-> Placed(9, 8),
                     level2         |-> Placed(17, 8),
                     level3         |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Mwcb Decline Level Message writes every byte where the model places it, and reads it from there *)
LayoutMwcbDeclineLevelMessage ==
    \A at \in DOMAIN LaidMwcbDeclineLevelMessage :
        LET laid == LaidMwcbDeclineLevelMessage[at]
            read == DecodeMwcbDeclineLevelMessage(laid.sent)
        IN  /\ EncodeMwcbDeclineLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mwcb Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMwcbStatusMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     breachedLevel  |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Mwcb Status Message writes every byte where the model places it, and reads it from there *)
LayoutMwcbStatusMessage ==
    \A at \in DOMAIN LaidMwcbStatusMessage :
        LET laid == LaidMwcbStatusMessage[at]
            read == DecodeMwcbStatusMessage(laid.sent)
        IN  /\ EncodeMwcbStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ipo Quoting Period Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIpoQuotingPeriodUpdateMessage ==
    << [ value |-> [ trackingNumber               |-> Placed(1, 2),
                     timestamp                    |-> Placed(3, 6),
                     stock                        |-> Placed(9, 8),
                     ipoQuotationReleaseTime      |-> Placed(17, 4),
                     ipoQuotationReleaseQualifier |-> Placed(21, 1),
                     ipoPrice                     |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Ipo Quoting Period Update Message writes every byte where the model places it, and reads it from there *)
LayoutIpoQuotingPeriodUpdateMessage ==
    \A at \in DOMAIN LaidIpoQuotingPeriodUpdateMessage :
        LET laid == LaidIpoQuotingPeriodUpdateMessage[at]
            read == DecodeIpoQuotingPeriodUpdateMessage(laid.sent)
        IN  /\ EncodeIpoQuotingPeriodUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Luld Auction Collar Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLuldAuctionCollarMessage ==
    << [ value |-> [ trackingNumber              |-> Placed(1, 2),
                     timestamp                   |-> Placed(3, 6),
                     stock                       |-> Placed(9, 8),
                     auctionCollarReferencePrice |-> Placed(17, 4),
                     upperAuctionCollarPrice     |-> Placed(21, 4),
                     lowerAuctionCollarPrice     |-> Placed(25, 4),
                     auctionCollarExtension      |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Luld Auction Collar Message writes every byte where the model places it, and reads it from there *)
LayoutLuldAuctionCollarMessage ==
    \A at \in DOMAIN LaidLuldAuctionCollarMessage :
        LET laid == LaidLuldAuctionCollarMessage[at]
            read == DecodeLuldAuctionCollarMessage(laid.sent)
        IN  /\ EncodeLuldAuctionCollarMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Operational Halt Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOperationalHaltMessage ==
    << [ value |-> [ trackingNumber        |-> Placed(1, 2),
                     timestamp             |-> Placed(3, 6),
                     stock                 |-> Placed(9, 8),
                     marketCode            |-> Placed(17, 1),
                     operationalHaltAction |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Operational Halt Message writes every byte where the model places it, and reads it from there *)
LayoutOperationalHaltMessage ==
    \A at \in DOMAIN LaidOperationalHaltMessage :
        LET laid == LaidOperationalHaltMessage[at]
            read == DecodeOperationalHaltMessage(laid.sent)
        IN  /\ EncodeOperationalHaltMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Level Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceLevelUpdateMessage ==
    << [ value |-> [ trackingNumber    |-> Placed(1, 2),
                     timestamp         |-> Placed(3, 6),
                     marketSide        |-> Placed(9, 1),
                     participantShares |-> Placed(10, 4),
                     aggregateShares   |-> Placed(14, 4),
                     stock             |-> Placed(18, 8),
                     price             |-> Placed(26, 4),
                     mpid              |-> Placed(30, 4) ],
         sent  |-> Placed(1, 33) ] >>

(* Price Level Update Message writes every byte where the model places it, and reads it from there *)
LayoutPriceLevelUpdateMessage ==
    \A at \in DOMAIN LaidPriceLevelUpdateMessage :
        LET laid == LaidPriceLevelUpdateMessage[at]
            read == DecodePriceLevelUpdateMessage(laid.sent)
        IN  /\ EncodePriceLevelUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Net Order Imbalance Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNetOrderImbalanceIndicatorMessage ==
    << [ value |-> [ trackingNumber          |-> Placed(1, 2),
                     timestamp               |-> Placed(3, 6),
                     pairedShares            |-> Placed(9, 8),
                     imbalanceShares         |-> Placed(17, 8),
                     imbalanceDirection      |-> Placed(25, 1),
                     stock                   |-> Placed(26, 8),
                     farPrice                |-> Placed(34, 4),
                     nearPrice               |-> Placed(38, 4),
                     currentReferencePrice   |-> Placed(42, 4),
                     crossType               |-> Placed(46, 1),
                     priceVariationIndicator |-> Placed(47, 1) ],
         sent  |-> Placed(1, 47) ] >>

(* Net Order Imbalance Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutNetOrderImbalanceIndicatorMessage ==
    \A at \in DOMAIN LaidNetOrderImbalanceIndicatorMessage :
        LET laid == LaidNetOrderImbalanceIndicatorMessage[at]
            read == DecodeNetOrderImbalanceIndicatorMessage(laid.sent)
        IN  /\ EncodeNetOrderImbalanceIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retail Price Improvement Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetailPriceImprovementIndicatorMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     stock          |-> Placed(9, 8),
                     interestFlag   |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Retail Price Improvement Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutRetailPriceImprovementIndicatorMessage ==
    \A at \in DOMAIN LaidRetailPriceImprovementIndicatorMessage :
        LET laid == LaidRetailPriceImprovementIndicatorMessage[at]
            read == DecodeRetailPriceImprovementIndicatorMessage(laid.sent)
        IN  /\ EncodeRetailPriceImprovementIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Direct Listing With Capital Raise Price Discovery Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDirectListingWithCapitalRaisePriceDiscoveryMessage ==
    << [ value |-> [ trackingNumber        |-> Placed(1, 2),
                     timestamp             |-> Placed(3, 6),
                     stock                 |-> Placed(9, 8),
                     openEligibilityStatus |-> Placed(17, 1),
                     minimumAllowablePrice |-> Placed(18, 4),
                     maximumAllowablePrice |-> Placed(22, 4),
                     nearExecutionPrice    |-> Placed(26, 4),
                     nearExecutionTime     |-> Placed(30, 8),
                     lowerPriceRangeCollar |-> Placed(38, 4),
                     upperPriceRangeCollar |-> Placed(42, 4) ],
         sent  |-> Placed(1, 45) ] >>

(* Direct Listing With Capital Raise Price Discovery Message writes every byte where the model places it, and reads it from there *)
LayoutDirectListingWithCapitalRaisePriceDiscoveryMessage ==
    \A at \in DOMAIN LaidDirectListingWithCapitalRaisePriceDiscoveryMessage :
        LET laid == LaidDirectListingWithCapitalRaisePriceDiscoveryMessage[at]
            read == DecodeDirectListingWithCapitalRaisePriceDiscoveryMessage(laid.sent)
        IN  /\ EncodeDirectListingWithCapitalRaisePriceDiscoveryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 10, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StockDirectoryMessageCode, body |-> LaidStockDirectoryMessage[1].value] ],
         sent  |-> <<0, 37, 82>> \o LaidStockDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StockTradingActionMessageCode, body |-> LaidStockTradingActionMessage[1].value] ],
         sent  |-> <<0, 22, 72>> \o LaidStockTradingActionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].value] ],
         sent  |-> <<0, 18, 89>> \o LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketParticipantPositionMessageCode, body |-> LaidMarketParticipantPositionMessage[1].value] ],
         sent  |-> <<0, 24, 80>> \o LaidMarketParticipantPositionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MwcbDeclineLevelMessageCode, body |-> LaidMwcbDeclineLevelMessage[1].value] ],
         sent  |-> <<0, 33, 86>> \o LaidMwcbDeclineLevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MwcbStatusMessageCode, body |-> LaidMwcbStatusMessage[1].value] ],
         sent  |-> <<0, 10, 87>> \o LaidMwcbStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IpoQuotingPeriodUpdateMessageCode, body |-> LaidIpoQuotingPeriodUpdateMessage[1].value] ],
         sent  |-> <<0, 26, 75>> \o LaidIpoQuotingPeriodUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LuldAuctionCollarMessageCode, body |-> LaidLuldAuctionCollarMessage[1].value] ],
         sent  |-> <<0, 33, 74>> \o LaidLuldAuctionCollarMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OperationalHaltMessageCode, body |-> LaidOperationalHaltMessage[1].value] ],
         sent  |-> <<0, 19, 104>> \o LaidOperationalHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PriceLevelUpdateMessageCode, body |-> LaidPriceLevelUpdateMessage[1].value] ],
         sent  |-> <<0, 34, 85>> \o LaidPriceLevelUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NetOrderImbalanceIndicatorMessageCode, body |-> LaidNetOrderImbalanceIndicatorMessage[1].value] ],
         sent  |-> <<0, 48, 73>> \o LaidNetOrderImbalanceIndicatorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetailPriceImprovementIndicatorMessageCode, body |-> LaidRetailPriceImprovementIndicatorMessage[1].value] ],
         sent  |-> <<0, 18, 78>> \o LaidRetailPriceImprovementIndicatorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DirectListingWithCapitalRaisePriceDiscoveryMessageCode, body |-> LaidDirectListingWithCapitalRaisePriceDiscoveryMessage[1].value] ],
         sent  |-> <<0, 46, 79>> \o LaidDirectListingWithCapitalRaisePriceDiscoveryMessage[1].sent ] >>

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
    << [ value |-> [ session        |-> Placed(1, 10),
                     sequenceNumber |-> Placed(11, 8),
                     message        |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 18) \o <<0, 2>> \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

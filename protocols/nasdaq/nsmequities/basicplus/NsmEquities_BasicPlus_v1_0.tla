-------------------- MODULE NsmEquities_BasicPlus_v1_0 ---------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Basic Plus v1.0                                                *)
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
    [ timestamp : Sample(8),
      eventCode : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.timestamp
        \o message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ timestamp |-> timestamp.value,
         eventCode |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ timestamp |-> [i \in 1 .. 8 |-> 0],
      eventCode |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Consolidated Quotation Message: 42 bytes                                *)
(***************************************************************************)

ConsolidatedQuotationMessage ==
    [ timestamp          : Sample(8),
      stock              : Sample(8),
      bestBidPrice       : Sample(8),
      bestBidSize        : Sample(4),
      bestOfferPrice     : Sample(8),
      bestOfferSize      : Sample(4),
      bestBidExchanges   : Sample(1),
      bestOfferExchanges : Sample(1) ]

EncodeConsolidatedQuotationMessage(message) ==
    message.timestamp
        \o message.stock
        \o message.bestBidPrice
        \o message.bestBidSize
        \o message.bestOfferPrice
        \o message.bestOfferSize
        \o message.bestBidExchanges
        \o message.bestOfferExchanges

DecodeConsolidatedQuotationMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET bestBidPrice == ReadBytes(stock.rest, 8) IN IF ~bestBidPrice.ok THEN Fail ELSE
    LET bestBidSize == ReadBytes(bestBidPrice.rest, 4) IN IF ~bestBidSize.ok THEN Fail ELSE
    LET bestOfferPrice == ReadBytes(bestBidSize.rest, 8) IN IF ~bestOfferPrice.ok THEN Fail ELSE
    LET bestOfferSize == ReadBytes(bestOfferPrice.rest, 4) IN IF ~bestOfferSize.ok THEN Fail ELSE
    LET bestBidExchanges == ReadBytes(bestOfferSize.rest, 1) IN IF ~bestBidExchanges.ok THEN Fail ELSE
    LET bestOfferExchanges == ReadBytes(bestBidExchanges.rest, 1) IN IF ~bestOfferExchanges.ok THEN Fail ELSE
    Ok([ timestamp          |-> timestamp.value,
         stock              |-> stock.value,
         bestBidPrice       |-> bestBidPrice.value,
         bestBidSize        |-> bestBidSize.value,
         bestOfferPrice     |-> bestOfferPrice.value,
         bestOfferSize      |-> bestOfferSize.value,
         bestBidExchanges   |-> bestBidExchanges.value,
         bestOfferExchanges |-> bestOfferExchanges.value ], bestOfferExchanges.rest)

ZeroConsolidatedQuotationMessage ==
    [ timestamp          |-> [i \in 1 .. 8 |-> 0],
      stock              |-> [i \in 1 .. 8 |-> 0],
      bestBidPrice       |-> [i \in 1 .. 8 |-> 0],
      bestBidSize        |-> [i \in 1 .. 4 |-> 0],
      bestOfferPrice     |-> [i \in 1 .. 8 |-> 0],
      bestOfferSize      |-> [i \in 1 .. 4 |-> 0],
      bestBidExchanges   |-> [i \in 1 .. 1 |-> 0],
      bestOfferExchanges |-> [i \in 1 .. 1 |-> 0] ]

(* Consolidated Quotation Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedQuotationMessage ==
    { ZeroConsolidatedQuotationMessage }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.bestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.bestBidSize = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.bestOfferPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.bestOfferSize = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.bestBidExchanges = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedQuotationMessage EXCEPT !.bestOfferExchanges = one] : one \in Sample(1) }

(***************************************************************************)
(* Retail Price Improvement Message: 18 bytes                              *)
(***************************************************************************)

RetailPriceImprovementMessage ==
    [ timestamp            : Sample(8),
      stock                : Sample(8),
      buySideRpiExchanges  : Sample(1),
      sellSideRpiExchanges : Sample(1) ]

EncodeRetailPriceImprovementMessage(message) ==
    message.timestamp
        \o message.stock
        \o message.buySideRpiExchanges
        \o message.sellSideRpiExchanges

DecodeRetailPriceImprovementMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET buySideRpiExchanges == ReadBytes(stock.rest, 1) IN IF ~buySideRpiExchanges.ok THEN Fail ELSE
    LET sellSideRpiExchanges == ReadBytes(buySideRpiExchanges.rest, 1) IN IF ~sellSideRpiExchanges.ok THEN Fail ELSE
    Ok([ timestamp            |-> timestamp.value,
         stock                |-> stock.value,
         buySideRpiExchanges  |-> buySideRpiExchanges.value,
         sellSideRpiExchanges |-> sellSideRpiExchanges.value ], sellSideRpiExchanges.rest)

ZeroRetailPriceImprovementMessage ==
    [ timestamp            |-> [i \in 1 .. 8 |-> 0],
      stock                |-> [i \in 1 .. 8 |-> 0],
      buySideRpiExchanges  |-> [i \in 1 .. 1 |-> 0],
      sellSideRpiExchanges |-> [i \in 1 .. 1 |-> 0] ]

(* Retail Price Improvement Message at zero, then each field in turn at the values it is checked at *)
CheckedRetailPriceImprovementMessage ==
    { ZeroRetailPriceImprovementMessage }
        \cup { [ZeroRetailPriceImprovementMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroRetailPriceImprovementMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroRetailPriceImprovementMessage EXCEPT !.buySideRpiExchanges = one] : one \in Sample(1) }
        \cup { [ZeroRetailPriceImprovementMessage EXCEPT !.sellSideRpiExchanges = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Action Message: 21 bytes                                        *)
(***************************************************************************)

TradingActionMessage ==
    [ timestamp    : Sample(8),
      stock        : Sample(8),
      tradingState : Sample(1),
      reasonCode   : Sample(4) ]

EncodeTradingActionMessage(message) ==
    message.timestamp
        \o message.stock
        \o message.tradingState
        \o message.reasonCode

DecodeTradingActionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET tradingState == ReadBytes(stock.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(tradingState.rest, 4) IN IF ~reasonCode.ok THEN Fail ELSE
    Ok([ timestamp    |-> timestamp.value,
         stock        |-> stock.value,
         tradingState |-> tradingState.value,
         reasonCode   |-> reasonCode.value ], reasonCode.rest)

ZeroTradingActionMessage ==
    [ timestamp    |-> [i \in 1 .. 8 |-> 0],
      stock        |-> [i \in 1 .. 8 |-> 0],
      tradingState |-> [i \in 1 .. 1 |-> 0],
      reasonCode   |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingActionMessage ==
    { ZeroTradingActionMessage }
        \cup { [ZeroTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradingActionMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroTradingActionMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroTradingActionMessage EXCEPT !.reasonCode = one] : one \in Sample(4) }

(***************************************************************************)
(* Reg Sho Restriction Message: 17 bytes                                   *)
(***************************************************************************)

RegShoRestrictionMessage ==
    [ timestamp    : Sample(8),
      stock        : Sample(8),
      regShoAction : Sample(1) ]

EncodeRegShoRestrictionMessage(message) ==
    message.timestamp
        \o message.stock
        \o message.regShoAction

DecodeRegShoRestrictionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(stock.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ timestamp    |-> timestamp.value,
         stock        |-> stock.value,
         regShoAction |-> regShoAction.value ], regShoAction.rest)

ZeroRegShoRestrictionMessage ==
    [ timestamp    |-> [i \in 1 .. 8 |-> 0],
      stock        |-> [i \in 1 .. 8 |-> 0],
      regShoAction |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Restriction Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoRestrictionMessage ==
    { ZeroRegShoRestrictionMessage }
        \cup { [ZeroRegShoRestrictionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroRegShoRestrictionMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroRegShoRestrictionMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Stock Directory Message: 36 bytes                                       *)
(***************************************************************************)

StockDirectoryMessage ==
    [ timestamp                   : Sample(8),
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
    message.timestamp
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
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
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
    Ok([ timestamp                   |-> timestamp.value,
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
    [ timestamp                   |-> [i \in 1 .. 8 |-> 0],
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
        \cup { [ZeroStockDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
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
(* Mwcb Decline Level Message: 32 bytes                                    *)
(***************************************************************************)

MwcbDeclineLevelMessage ==
    [ timestamp : Sample(8),
      level1    : Sample(8),
      level2    : Sample(8),
      level3    : Sample(8) ]

EncodeMwcbDeclineLevelMessage(message) ==
    message.timestamp
        \o message.level1
        \o message.level2
        \o message.level3

DecodeMwcbDeclineLevelMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET level1 == ReadBytes(timestamp.rest, 8) IN IF ~level1.ok THEN Fail ELSE
    LET level2 == ReadBytes(level1.rest, 8) IN IF ~level2.ok THEN Fail ELSE
    LET level3 == ReadBytes(level2.rest, 8) IN IF ~level3.ok THEN Fail ELSE
    Ok([ timestamp |-> timestamp.value,
         level1    |-> level1.value,
         level2    |-> level2.value,
         level3    |-> level3.value ], level3.rest)

ZeroMwcbDeclineLevelMessage ==
    [ timestamp |-> [i \in 1 .. 8 |-> 0],
      level1    |-> [i \in 1 .. 8 |-> 0],
      level2    |-> [i \in 1 .. 8 |-> 0],
      level3    |-> [i \in 1 .. 8 |-> 0] ]

(* Mwcb Decline Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbDeclineLevelMessage ==
    { ZeroMwcbDeclineLevelMessage }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level1 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level2 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level3 = one] : one \in Sample(8) }

(***************************************************************************)
(* Mwcb Status Message: 9 bytes                                            *)
(***************************************************************************)

MwcbStatusMessage ==
    [ timestamp     : Sample(8),
      breachedLevel : Sample(1) ]

EncodeMwcbStatusMessage(message) ==
    message.timestamp
        \o message.breachedLevel

DecodeMwcbStatusMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET breachedLevel == ReadBytes(timestamp.rest, 1) IN IF ~breachedLevel.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         breachedLevel |-> breachedLevel.value ], breachedLevel.rest)

ZeroMwcbStatusMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      breachedLevel |-> [i \in 1 .. 1 |-> 0] ]

(* Mwcb Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbStatusMessage ==
    { ZeroMwcbStatusMessage }
        \cup { [ZeroMwcbStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMwcbStatusMessage EXCEPT !.breachedLevel = one] : one \in Sample(1) }

(***************************************************************************)
(* Ipo Quoting Period Update: 29 bytes                                     *)
(***************************************************************************)

IpoQuotingPeriodUpdate ==
    [ timestamp                    : Sample(8),
      stock                        : Sample(8),
      ipoQuotationReleaseTime      : Sample(4),
      ipoQuotationReleaseQualifier : Sample(1),
      ipoPrice                     : Sample(8) ]

EncodeIpoQuotingPeriodUpdate(message) ==
    message.timestamp
        \o message.stock
        \o message.ipoQuotationReleaseTime
        \o message.ipoQuotationReleaseQualifier
        \o message.ipoPrice

DecodeIpoQuotingPeriodUpdate(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET ipoQuotationReleaseTime == ReadBytes(stock.rest, 4) IN IF ~ipoQuotationReleaseTime.ok THEN Fail ELSE
    LET ipoQuotationReleaseQualifier == ReadBytes(ipoQuotationReleaseTime.rest, 1) IN IF ~ipoQuotationReleaseQualifier.ok THEN Fail ELSE
    LET ipoPrice == ReadBytes(ipoQuotationReleaseQualifier.rest, 8) IN IF ~ipoPrice.ok THEN Fail ELSE
    Ok([ timestamp                    |-> timestamp.value,
         stock                        |-> stock.value,
         ipoQuotationReleaseTime      |-> ipoQuotationReleaseTime.value,
         ipoQuotationReleaseQualifier |-> ipoQuotationReleaseQualifier.value,
         ipoPrice                     |-> ipoPrice.value ], ipoPrice.rest)

ZeroIpoQuotingPeriodUpdate ==
    [ timestamp                    |-> [i \in 1 .. 8 |-> 0],
      stock                        |-> [i \in 1 .. 8 |-> 0],
      ipoQuotationReleaseTime      |-> [i \in 1 .. 4 |-> 0],
      ipoQuotationReleaseQualifier |-> [i \in 1 .. 1 |-> 0],
      ipoPrice                     |-> [i \in 1 .. 8 |-> 0] ]

(* Ipo Quoting Period Update at zero, then each field in turn at the values it is checked at *)
CheckedIpoQuotingPeriodUpdate ==
    { ZeroIpoQuotingPeriodUpdate }
        \cup { [ZeroIpoQuotingPeriodUpdate EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroIpoQuotingPeriodUpdate EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroIpoQuotingPeriodUpdate EXCEPT !.ipoQuotationReleaseTime = one] : one \in Sample(4) }
        \cup { [ZeroIpoQuotingPeriodUpdate EXCEPT !.ipoQuotationReleaseQualifier = one] : one \in Sample(1) }
        \cup { [ZeroIpoQuotingPeriodUpdate EXCEPT !.ipoPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Operational Halt Message: 18 bytes                                      *)
(***************************************************************************)

OperationalHaltMessage ==
    [ timestamp             : Sample(8),
      stock                 : Sample(8),
      marketCode            : Sample(1),
      operationalHaltAction : Sample(1) ]

EncodeOperationalHaltMessage(message) ==
    message.timestamp
        \o message.stock
        \o message.marketCode
        \o message.operationalHaltAction

DecodeOperationalHaltMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET marketCode == ReadBytes(stock.rest, 1) IN IF ~marketCode.ok THEN Fail ELSE
    LET operationalHaltAction == ReadBytes(marketCode.rest, 1) IN IF ~operationalHaltAction.ok THEN Fail ELSE
    Ok([ timestamp             |-> timestamp.value,
         stock                 |-> stock.value,
         marketCode            |-> marketCode.value,
         operationalHaltAction |-> operationalHaltAction.value ], operationalHaltAction.rest)

ZeroOperationalHaltMessage ==
    [ timestamp             |-> [i \in 1 .. 8 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      marketCode            |-> [i \in 1 .. 1 |-> 0],
      operationalHaltAction |-> [i \in 1 .. 1 |-> 0] ]

(* Operational Halt Message at zero, then each field in turn at the values it is checked at *)
CheckedOperationalHaltMessage ==
    { ZeroOperationalHaltMessage }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.marketCode = one] : one \in Sample(1) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.operationalHaltAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
ConsolidatedQuotationMessageCode == 81  \* "Q"
RetailPriceImprovementMessageCode == 78  \* "N"
TradingActionMessageCode == 72  \* "H"
RegShoRestrictionMessageCode == 89  \* "Y"
StockDirectoryMessageCode == 82  \* "R"
MwcbDeclineLevelMessageCode == 86  \* "V"
MwcbStatusMessageCode == 87  \* "W"
IpoQuotingPeriodUpdateCode == 75  \* "K"
OperationalHaltMessageCode == 104  \* "h"

Payload ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {ConsolidatedQuotationMessageCode}, body : ConsolidatedQuotationMessage ]
        \cup [ tag : {RetailPriceImprovementMessageCode}, body : RetailPriceImprovementMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {RegShoRestrictionMessageCode}, body : RegShoRestrictionMessage ]
        \cup [ tag : {StockDirectoryMessageCode}, body : StockDirectoryMessage ]
        \cup [ tag : {MwcbDeclineLevelMessageCode}, body : MwcbDeclineLevelMessage ]
        \cup [ tag : {MwcbStatusMessageCode}, body : MwcbStatusMessage ]
        \cup [ tag : {IpoQuotingPeriodUpdateCode}, body : IpoQuotingPeriodUpdate ]
        \cup [ tag : {OperationalHaltMessageCode}, body : OperationalHaltMessage ]

EncodePayload(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = ConsolidatedQuotationMessageCode -> EncodeConsolidatedQuotationMessage(message.body)
      [] message.tag = RetailPriceImprovementMessageCode -> EncodeRetailPriceImprovementMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = RegShoRestrictionMessageCode -> EncodeRegShoRestrictionMessage(message.body)
      [] message.tag = StockDirectoryMessageCode -> EncodeStockDirectoryMessage(message.body)
      [] message.tag = MwcbDeclineLevelMessageCode -> EncodeMwcbDeclineLevelMessage(message.body)
      [] message.tag = MwcbStatusMessageCode -> EncodeMwcbStatusMessage(message.body)
      [] message.tag = IpoQuotingPeriodUpdateCode -> EncodeIpoQuotingPeriodUpdate(message.body)
      [] message.tag = OperationalHaltMessageCode -> EncodeOperationalHaltMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = ConsolidatedQuotationMessageCode -> DecodeConsolidatedQuotationMessage(bytes)
              [] tag = RetailPriceImprovementMessageCode -> DecodeRetailPriceImprovementMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = RegShoRestrictionMessageCode -> DecodeRegShoRestrictionMessage(bytes)
              [] tag = StockDirectoryMessageCode -> DecodeStockDirectoryMessage(bytes)
              [] tag = MwcbDeclineLevelMessageCode -> DecodeMwcbDeclineLevelMessage(bytes)
              [] tag = MwcbStatusMessageCode -> DecodeMwcbStatusMessage(bytes)
              [] tag = IpoQuotingPeriodUpdateCode -> DecodeIpoQuotingPeriodUpdate(bytes)
              [] tag = OperationalHaltMessageCode -> DecodeOperationalHaltMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> ConsolidatedQuotationMessageCode, body |-> one] : one \in CheckedConsolidatedQuotationMessage }
        \cup { [tag |-> RetailPriceImprovementMessageCode, body |-> one] : one \in CheckedRetailPriceImprovementMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> RegShoRestrictionMessageCode, body |-> one] : one \in CheckedRegShoRestrictionMessage }
        \cup { [tag |-> StockDirectoryMessageCode, body |-> one] : one \in CheckedStockDirectoryMessage }
        \cup { [tag |-> MwcbDeclineLevelMessageCode, body |-> one] : one \in CheckedMwcbDeclineLevelMessage }
        \cup { [tag |-> MwcbStatusMessageCode, body |-> one] : one \in CheckedMwcbStatusMessage }
        \cup { [tag |-> IpoQuotingPeriodUpdateCode, body |-> one] : one \in CheckedIpoQuotingPeriodUpdate }
        \cup { [tag |-> OperationalHaltMessageCode, body |-> one] : one \in CheckedOperationalHaltMessage }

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
      [ZeroMessage EXCEPT !.payload = [tag |-> ConsolidatedQuotationMessageCode, body |-> ZeroConsolidatedQuotationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetailPriceImprovementMessageCode, body |-> ZeroRetailPriceImprovementMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingActionMessageCode, body |-> ZeroTradingActionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RegShoRestrictionMessageCode, body |-> ZeroRegShoRestrictionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StockDirectoryMessageCode, body |-> ZeroStockDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbDeclineLevelMessageCode, body |-> ZeroMwcbDeclineLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbStatusMessageCode, body |-> ZeroMwcbStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IpoQuotingPeriodUpdateCode, body |-> ZeroIpoQuotingPeriodUpdate]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OperationalHaltMessageCode, body |-> ZeroOperationalHaltMessage]] }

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

(* Every Consolidated Quotation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedQuotationMessage ==
    \A message \in CheckedConsolidatedQuotationMessage :
        LET read == DecodeConsolidatedQuotationMessage(EncodeConsolidatedQuotationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retail Price Improvement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetailPriceImprovementMessage ==
    \A message \in CheckedRetailPriceImprovementMessage :
        LET read == DecodeRetailPriceImprovementMessage(EncodeRetailPriceImprovementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingActionMessage ==
    \A message \in CheckedTradingActionMessage :
        LET read == DecodeTradingActionMessage(EncodeTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reg Sho Restriction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRegShoRestrictionMessage ==
    \A message \in CheckedRegShoRestrictionMessage :
        LET read == DecodeRegShoRestrictionMessage(EncodeRegShoRestrictionMessage(message))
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

(* Every Ipo Quoting Period Update decodes back to what was encoded, and leaves nothing over *)
RoundTripIpoQuotingPeriodUpdate ==
    \A message \in CheckedIpoQuotingPeriodUpdate :
        LET read == DecodeIpoQuotingPeriodUpdate(EncodeIpoQuotingPeriodUpdate(message))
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
    << [ value |-> [ timestamp |-> Placed(1, 8),
                     eventCode |-> Placed(9, 1) ],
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

(* Consolidated Quotation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedQuotationMessage ==
    << [ value |-> [ timestamp          |-> Placed(1, 8),
                     stock              |-> Placed(9, 8),
                     bestBidPrice       |-> Placed(17, 8),
                     bestBidSize        |-> Placed(25, 4),
                     bestOfferPrice     |-> Placed(29, 8),
                     bestOfferSize      |-> Placed(37, 4),
                     bestBidExchanges   |-> Placed(41, 1),
                     bestOfferExchanges |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Consolidated Quotation Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedQuotationMessage ==
    \A at \in DOMAIN LaidConsolidatedQuotationMessage :
        LET laid == LaidConsolidatedQuotationMessage[at]
            read == DecodeConsolidatedQuotationMessage(laid.sent)
        IN  /\ EncodeConsolidatedQuotationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retail Price Improvement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetailPriceImprovementMessage ==
    << [ value |-> [ timestamp            |-> Placed(1, 8),
                     stock                |-> Placed(9, 8),
                     buySideRpiExchanges  |-> Placed(17, 1),
                     sellSideRpiExchanges |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Retail Price Improvement Message writes every byte where the model places it, and reads it from there *)
LayoutRetailPriceImprovementMessage ==
    \A at \in DOMAIN LaidRetailPriceImprovementMessage :
        LET laid == LaidRetailPriceImprovementMessage[at]
            read == DecodeRetailPriceImprovementMessage(laid.sent)
        IN  /\ EncodeRetailPriceImprovementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingActionMessage ==
    << [ value |-> [ timestamp    |-> Placed(1, 8),
                     stock        |-> Placed(9, 8),
                     tradingState |-> Placed(17, 1),
                     reasonCode   |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutTradingActionMessage ==
    \A at \in DOMAIN LaidTradingActionMessage :
        LET laid == LaidTradingActionMessage[at]
            read == DecodeTradingActionMessage(laid.sent)
        IN  /\ EncodeTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reg Sho Restriction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegShoRestrictionMessage ==
    << [ value |-> [ timestamp    |-> Placed(1, 8),
                     stock        |-> Placed(9, 8),
                     regShoAction |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Reg Sho Restriction Message writes every byte where the model places it, and reads it from there *)
LayoutRegShoRestrictionMessage ==
    \A at \in DOMAIN LaidRegShoRestrictionMessage :
        LET laid == LaidRegShoRestrictionMessage[at]
            read == DecodeRegShoRestrictionMessage(laid.sent)
        IN  /\ EncodeRegShoRestrictionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStockDirectoryMessage ==
    << [ value |-> [ timestamp                   |-> Placed(1, 8),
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

(* Mwcb Decline Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMwcbDeclineLevelMessage ==
    << [ value |-> [ timestamp |-> Placed(1, 8),
                     level1    |-> Placed(9, 8),
                     level2    |-> Placed(17, 8),
                     level3    |-> Placed(25, 8) ],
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
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     breachedLevel |-> Placed(9, 1) ],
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

(* Ipo Quoting Period Update laid out: what each field holds, and the bytes the model sends it as *)
LaidIpoQuotingPeriodUpdate ==
    << [ value |-> [ timestamp                    |-> Placed(1, 8),
                     stock                        |-> Placed(9, 8),
                     ipoQuotationReleaseTime      |-> Placed(17, 4),
                     ipoQuotationReleaseQualifier |-> Placed(21, 1),
                     ipoPrice                     |-> Placed(22, 8) ],
         sent  |-> Placed(1, 29) ] >>

(* Ipo Quoting Period Update writes every byte where the model places it, and reads it from there *)
LayoutIpoQuotingPeriodUpdate ==
    \A at \in DOMAIN LaidIpoQuotingPeriodUpdate :
        LET laid == LaidIpoQuotingPeriodUpdate[at]
            read == DecodeIpoQuotingPeriodUpdate(laid.sent)
        IN  /\ EncodeIpoQuotingPeriodUpdate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Operational Halt Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOperationalHaltMessage ==
    << [ value |-> [ timestamp             |-> Placed(1, 8),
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

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 10, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedQuotationMessageCode, body |-> LaidConsolidatedQuotationMessage[1].value] ],
         sent  |-> <<0, 43, 81>> \o LaidConsolidatedQuotationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetailPriceImprovementMessageCode, body |-> LaidRetailPriceImprovementMessage[1].value] ],
         sent  |-> <<0, 19, 78>> \o LaidRetailPriceImprovementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<0, 22, 72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RegShoRestrictionMessageCode, body |-> LaidRegShoRestrictionMessage[1].value] ],
         sent  |-> <<0, 18, 89>> \o LaidRegShoRestrictionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StockDirectoryMessageCode, body |-> LaidStockDirectoryMessage[1].value] ],
         sent  |-> <<0, 37, 82>> \o LaidStockDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MwcbDeclineLevelMessageCode, body |-> LaidMwcbDeclineLevelMessage[1].value] ],
         sent  |-> <<0, 33, 86>> \o LaidMwcbDeclineLevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MwcbStatusMessageCode, body |-> LaidMwcbStatusMessage[1].value] ],
         sent  |-> <<0, 10, 87>> \o LaidMwcbStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IpoQuotingPeriodUpdateCode, body |-> LaidIpoQuotingPeriodUpdate[1].value] ],
         sent  |-> <<0, 30, 75>> \o LaidIpoQuotingPeriodUpdate[1].sent ],
       [ value |-> [ payload |-> [tag |-> OperationalHaltMessageCode, body |-> LaidOperationalHaltMessage[1].value] ],
         sent  |-> <<0, 19, 104>> \o LaidOperationalHaltMessage[1].sent ] >>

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

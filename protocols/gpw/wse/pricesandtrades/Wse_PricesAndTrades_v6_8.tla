--------------------- MODULE Wse_PricesAndTrades_v6_8 ----------------------
(***************************************************************************)
(* Giełda Papierów Wartościowych w Warszawie Warsaw Stock Exchange Prices  *)
(* and Trades v6.8                                                         *)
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
(* Note: a Delivery Flag of 16 to 255 says Message Buffer was transformed, *)
(* and one of 0 to 15 that it was not, so it is then read as it stands.    *)
(*                                                                         *)
(* Note: Message Buffer untransformed is as many Message as Number Msg     *)
(* Entries says, which is read beside the flag and handed to the choice:   *)
(* the count says how many the bytes hold, and transformed they hold a run *)
(* no reading of them states, so it is carried rather than written from    *)
(* the run.                                                                *)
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
(* Message Buffer                                                          *)
(***************************************************************************)

MessageBufferZlib ==
    [ transformed : SampleBytes ]

EncodeMessageBufferZlib(message) ==
    message.transformed

DecodeMessageBufferZlib(bytes) ==
    LET transformed == Ok(bytes, << >>) IN IF ~transformed.ok THEN Fail ELSE
    Ok([ transformed |-> transformed.value ], transformed.rest)

ZeroMessageBufferZlib ==
    [ transformed |-> << >> ]

(* Message Buffer at zero, then each field in turn at the values it is checked at *)
CheckedMessageBufferZlib ==
    { ZeroMessageBufferZlib }
        \cup { [ZeroMessageBufferZlib EXCEPT !.transformed = one] : one \in SampleBytes }

(***************************************************************************)
(* Trade Full Information Message: 272 bytes                               *)
(***************************************************************************)

TradeFullInformationMessage ==
    [ symbolIndex                 : Sample(4),
      sourceTime                  : Sample(4),
      tradeIdNumber               : Sample(4),
      venueOfExecution            : Sample(4),
      sourceSeqNum                : Sample(4),
      priceNotation               : Sample(4),
      transactionToBeCleared      : Sample(4),
      cumulativeQuantity          : Sample(4),
      highestPrice                : Sample(4),
      lowestPrice                 : Sample(4),
      variationLastPrice          : Sample(4),
      systemId                    : Sample(4),
      sourceTimeMicroSecs         : Sample(2),
      priceCurrency               : Sample(3),
      lastTradeIndicator          : Sample(1),
      typeOfTrade                 : Sample(1),
      tradeOrigin                 : Sample(1),
      tickDirection               : Sample(1),
      openingTradeIndicator       : Sample(1),
      variationScaleCode          : Sample(1),
      priceScaleCode              : Sample(1),
      tradingDateTime             : Sample(27),
      publicationDateTime         : Sample(27),
      instrumentIdCodeType        : Sample(4),
      instrumentIdCode            : Sample(12),
      tradedPrice                 : Sample(20),
      quantity                    : Sample(20),
      notionalAmount              : Sample(20),
      notionalCurrency            : Sample(3),
      reserved1                   : Sample(1),
      transactionIdCode           : Sample(52),
      mmtMarketMechanism          : Sample(1),
      mmtTradingMode              : Sample(1),
      mmtAlgorithmicIndicator     : Sample(4),
      mmtModificationIndicator    : Sample(4),
      mmtNegotiationIndicator     : Sample(4),
      mmtSpecialDividendIndicator : Sample(4),
      mmtContributionToPrice      : Sample(4),
      mmtBenchmarkIndicator       : Sample(4) ]

EncodeTradeFullInformationMessage(message) ==
    message.symbolIndex
        \o message.sourceTime
        \o message.tradeIdNumber
        \o message.venueOfExecution
        \o message.sourceSeqNum
        \o message.priceNotation
        \o message.transactionToBeCleared
        \o message.cumulativeQuantity
        \o message.highestPrice
        \o message.lowestPrice
        \o message.variationLastPrice
        \o message.systemId
        \o message.sourceTimeMicroSecs
        \o message.priceCurrency
        \o message.lastTradeIndicator
        \o message.typeOfTrade
        \o message.tradeOrigin
        \o message.tickDirection
        \o message.openingTradeIndicator
        \o message.variationScaleCode
        \o message.priceScaleCode
        \o message.tradingDateTime
        \o message.publicationDateTime
        \o message.instrumentIdCodeType
        \o message.instrumentIdCode
        \o message.tradedPrice
        \o message.quantity
        \o message.notionalAmount
        \o message.notionalCurrency
        \o message.reserved1
        \o message.transactionIdCode
        \o message.mmtMarketMechanism
        \o message.mmtTradingMode
        \o message.mmtAlgorithmicIndicator
        \o message.mmtModificationIndicator
        \o message.mmtNegotiationIndicator
        \o message.mmtSpecialDividendIndicator
        \o message.mmtContributionToPrice
        \o message.mmtBenchmarkIndicator

DecodeTradeFullInformationMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET sourceTime == ReadBytes(symbolIndex.rest, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET tradeIdNumber == ReadBytes(sourceTime.rest, 4) IN IF ~tradeIdNumber.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(tradeIdNumber.rest, 4) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET sourceSeqNum == ReadBytes(venueOfExecution.rest, 4) IN IF ~sourceSeqNum.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(sourceSeqNum.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET transactionToBeCleared == ReadBytes(priceNotation.rest, 4) IN IF ~transactionToBeCleared.ok THEN Fail ELSE
    LET cumulativeQuantity == ReadBytes(transactionToBeCleared.rest, 4) IN IF ~cumulativeQuantity.ok THEN Fail ELSE
    LET highestPrice == ReadBytes(cumulativeQuantity.rest, 4) IN IF ~highestPrice.ok THEN Fail ELSE
    LET lowestPrice == ReadBytes(highestPrice.rest, 4) IN IF ~lowestPrice.ok THEN Fail ELSE
    LET variationLastPrice == ReadBytes(lowestPrice.rest, 4) IN IF ~variationLastPrice.ok THEN Fail ELSE
    LET systemId == ReadBytes(variationLastPrice.rest, 4) IN IF ~systemId.ok THEN Fail ELSE
    LET sourceTimeMicroSecs == ReadBytes(systemId.rest, 2) IN IF ~sourceTimeMicroSecs.ok THEN Fail ELSE
    LET priceCurrency == ReadBytes(sourceTimeMicroSecs.rest, 3) IN IF ~priceCurrency.ok THEN Fail ELSE
    LET lastTradeIndicator == ReadBytes(priceCurrency.rest, 1) IN IF ~lastTradeIndicator.ok THEN Fail ELSE
    LET typeOfTrade == ReadBytes(lastTradeIndicator.rest, 1) IN IF ~typeOfTrade.ok THEN Fail ELSE
    LET tradeOrigin == ReadBytes(typeOfTrade.rest, 1) IN IF ~tradeOrigin.ok THEN Fail ELSE
    LET tickDirection == ReadBytes(tradeOrigin.rest, 1) IN IF ~tickDirection.ok THEN Fail ELSE
    LET openingTradeIndicator == ReadBytes(tickDirection.rest, 1) IN IF ~openingTradeIndicator.ok THEN Fail ELSE
    LET variationScaleCode == ReadBytes(openingTradeIndicator.rest, 1) IN IF ~variationScaleCode.ok THEN Fail ELSE
    LET priceScaleCode == ReadBytes(variationScaleCode.rest, 1) IN IF ~priceScaleCode.ok THEN Fail ELSE
    LET tradingDateTime == ReadBytes(priceScaleCode.rest, 27) IN IF ~tradingDateTime.ok THEN Fail ELSE
    LET publicationDateTime == ReadBytes(tradingDateTime.rest, 27) IN IF ~publicationDateTime.ok THEN Fail ELSE
    LET instrumentIdCodeType == ReadBytes(publicationDateTime.rest, 4) IN IF ~instrumentIdCodeType.ok THEN Fail ELSE
    LET instrumentIdCode == ReadBytes(instrumentIdCodeType.rest, 12) IN IF ~instrumentIdCode.ok THEN Fail ELSE
    LET tradedPrice == ReadBytes(instrumentIdCode.rest, 20) IN IF ~tradedPrice.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradedPrice.rest, 20) IN IF ~quantity.ok THEN Fail ELSE
    LET notionalAmount == ReadBytes(quantity.rest, 20) IN IF ~notionalAmount.ok THEN Fail ELSE
    LET notionalCurrency == ReadBytes(notionalAmount.rest, 3) IN IF ~notionalCurrency.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(notionalCurrency.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET transactionIdCode == ReadBytes(reserved1.rest, 52) IN IF ~transactionIdCode.ok THEN Fail ELSE
    LET mmtMarketMechanism == ReadBytes(transactionIdCode.rest, 1) IN IF ~mmtMarketMechanism.ok THEN Fail ELSE
    LET mmtTradingMode == ReadBytes(mmtMarketMechanism.rest, 1) IN IF ~mmtTradingMode.ok THEN Fail ELSE
    LET mmtAlgorithmicIndicator == ReadBytes(mmtTradingMode.rest, 4) IN IF ~mmtAlgorithmicIndicator.ok THEN Fail ELSE
    LET mmtModificationIndicator == ReadBytes(mmtAlgorithmicIndicator.rest, 4) IN IF ~mmtModificationIndicator.ok THEN Fail ELSE
    LET mmtNegotiationIndicator == ReadBytes(mmtModificationIndicator.rest, 4) IN IF ~mmtNegotiationIndicator.ok THEN Fail ELSE
    LET mmtSpecialDividendIndicator == ReadBytes(mmtNegotiationIndicator.rest, 4) IN IF ~mmtSpecialDividendIndicator.ok THEN Fail ELSE
    LET mmtContributionToPrice == ReadBytes(mmtSpecialDividendIndicator.rest, 4) IN IF ~mmtContributionToPrice.ok THEN Fail ELSE
    LET mmtBenchmarkIndicator == ReadBytes(mmtContributionToPrice.rest, 4) IN IF ~mmtBenchmarkIndicator.ok THEN Fail ELSE
    Ok([ symbolIndex                 |-> symbolIndex.value,
         sourceTime                  |-> sourceTime.value,
         tradeIdNumber               |-> tradeIdNumber.value,
         venueOfExecution            |-> venueOfExecution.value,
         sourceSeqNum                |-> sourceSeqNum.value,
         priceNotation               |-> priceNotation.value,
         transactionToBeCleared      |-> transactionToBeCleared.value,
         cumulativeQuantity          |-> cumulativeQuantity.value,
         highestPrice                |-> highestPrice.value,
         lowestPrice                 |-> lowestPrice.value,
         variationLastPrice          |-> variationLastPrice.value,
         systemId                    |-> systemId.value,
         sourceTimeMicroSecs         |-> sourceTimeMicroSecs.value,
         priceCurrency               |-> priceCurrency.value,
         lastTradeIndicator          |-> lastTradeIndicator.value,
         typeOfTrade                 |-> typeOfTrade.value,
         tradeOrigin                 |-> tradeOrigin.value,
         tickDirection               |-> tickDirection.value,
         openingTradeIndicator       |-> openingTradeIndicator.value,
         variationScaleCode          |-> variationScaleCode.value,
         priceScaleCode              |-> priceScaleCode.value,
         tradingDateTime             |-> tradingDateTime.value,
         publicationDateTime         |-> publicationDateTime.value,
         instrumentIdCodeType        |-> instrumentIdCodeType.value,
         instrumentIdCode            |-> instrumentIdCode.value,
         tradedPrice                 |-> tradedPrice.value,
         quantity                    |-> quantity.value,
         notionalAmount              |-> notionalAmount.value,
         notionalCurrency            |-> notionalCurrency.value,
         reserved1                   |-> reserved1.value,
         transactionIdCode           |-> transactionIdCode.value,
         mmtMarketMechanism          |-> mmtMarketMechanism.value,
         mmtTradingMode              |-> mmtTradingMode.value,
         mmtAlgorithmicIndicator     |-> mmtAlgorithmicIndicator.value,
         mmtModificationIndicator    |-> mmtModificationIndicator.value,
         mmtNegotiationIndicator     |-> mmtNegotiationIndicator.value,
         mmtSpecialDividendIndicator |-> mmtSpecialDividendIndicator.value,
         mmtContributionToPrice      |-> mmtContributionToPrice.value,
         mmtBenchmarkIndicator       |-> mmtBenchmarkIndicator.value ], mmtBenchmarkIndicator.rest)

ZeroTradeFullInformationMessage ==
    [ symbolIndex                 |-> [i \in 1 .. 4 |-> 0],
      sourceTime                  |-> [i \in 1 .. 4 |-> 0],
      tradeIdNumber               |-> [i \in 1 .. 4 |-> 0],
      venueOfExecution            |-> [i \in 1 .. 4 |-> 0],
      sourceSeqNum                |-> [i \in 1 .. 4 |-> 0],
      priceNotation               |-> [i \in 1 .. 4 |-> 0],
      transactionToBeCleared      |-> [i \in 1 .. 4 |-> 0],
      cumulativeQuantity          |-> [i \in 1 .. 4 |-> 0],
      highestPrice                |-> [i \in 1 .. 4 |-> 0],
      lowestPrice                 |-> [i \in 1 .. 4 |-> 0],
      variationLastPrice          |-> [i \in 1 .. 4 |-> 0],
      systemId                    |-> [i \in 1 .. 4 |-> 0],
      sourceTimeMicroSecs         |-> [i \in 1 .. 2 |-> 0],
      priceCurrency               |-> [i \in 1 .. 3 |-> 0],
      lastTradeIndicator          |-> [i \in 1 .. 1 |-> 0],
      typeOfTrade                 |-> [i \in 1 .. 1 |-> 0],
      tradeOrigin                 |-> [i \in 1 .. 1 |-> 0],
      tickDirection               |-> [i \in 1 .. 1 |-> 0],
      openingTradeIndicator       |-> [i \in 1 .. 1 |-> 0],
      variationScaleCode          |-> [i \in 1 .. 1 |-> 0],
      priceScaleCode              |-> [i \in 1 .. 1 |-> 0],
      tradingDateTime             |-> [i \in 1 .. 27 |-> 0],
      publicationDateTime         |-> [i \in 1 .. 27 |-> 0],
      instrumentIdCodeType        |-> [i \in 1 .. 4 |-> 0],
      instrumentIdCode            |-> [i \in 1 .. 12 |-> 0],
      tradedPrice                 |-> [i \in 1 .. 20 |-> 0],
      quantity                    |-> [i \in 1 .. 20 |-> 0],
      notionalAmount              |-> [i \in 1 .. 20 |-> 0],
      notionalCurrency            |-> [i \in 1 .. 3 |-> 0],
      reserved1                   |-> [i \in 1 .. 1 |-> 0],
      transactionIdCode           |-> [i \in 1 .. 52 |-> 0],
      mmtMarketMechanism          |-> [i \in 1 .. 1 |-> 0],
      mmtTradingMode              |-> [i \in 1 .. 1 |-> 0],
      mmtAlgorithmicIndicator     |-> [i \in 1 .. 4 |-> 0],
      mmtModificationIndicator    |-> [i \in 1 .. 4 |-> 0],
      mmtNegotiationIndicator     |-> [i \in 1 .. 4 |-> 0],
      mmtSpecialDividendIndicator |-> [i \in 1 .. 4 |-> 0],
      mmtContributionToPrice      |-> [i \in 1 .. 4 |-> 0],
      mmtBenchmarkIndicator       |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Full Information Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeFullInformationMessage ==
    { ZeroTradeFullInformationMessage }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.tradeIdNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.venueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.sourceSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.transactionToBeCleared = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.cumulativeQuantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.highestPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.lowestPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.variationLastPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.systemId = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.sourceTimeMicroSecs = one] : one \in Sample(2) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.priceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.lastTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.typeOfTrade = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.tradeOrigin = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.tickDirection = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.openingTradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.variationScaleCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.priceScaleCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.tradingDateTime = one] : one \in Sample(27) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.publicationDateTime = one] : one \in Sample(27) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.instrumentIdCodeType = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.instrumentIdCode = one] : one \in Sample(12) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.tradedPrice = one] : one \in Sample(20) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.quantity = one] : one \in Sample(20) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.notionalAmount = one] : one \in Sample(20) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.notionalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.transactionIdCode = one] : one \in Sample(52) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtMarketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtTradingMode = one] : one \in Sample(1) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtAlgorithmicIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtModificationIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtNegotiationIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtSpecialDividendIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtContributionToPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeFullInformationMessage EXCEPT !.mmtBenchmarkIndicator = one] : one \in Sample(4) }

(***************************************************************************)
(* Price Update Message: 40 bytes                                          *)
(***************************************************************************)

PriceUpdateMessage ==
    [ symbolIndex         : Sample(4),
      sourceTime          : Sample(4),
      sourceSeqNum        : Sample(4),
      price               : Sample(4),
      highestPrice        : Sample(4),
      lowestPrice         : Sample(4),
      variationLastPrice  : Sample(4),
      systemId            : Sample(4),
      sourceTimeMicroSecs : Sample(2),
      typeOfPrice         : Sample(2),
      reserved2           : Sample(2),
      priceScaleCode      : Sample(1),
      variationScaleCode  : Sample(1) ]

EncodePriceUpdateMessage(message) ==
    message.symbolIndex
        \o message.sourceTime
        \o message.sourceSeqNum
        \o message.price
        \o message.highestPrice
        \o message.lowestPrice
        \o message.variationLastPrice
        \o message.systemId
        \o message.sourceTimeMicroSecs
        \o message.typeOfPrice
        \o message.reserved2
        \o message.priceScaleCode
        \o message.variationScaleCode

DecodePriceUpdateMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET sourceTime == ReadBytes(symbolIndex.rest, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceSeqNum == ReadBytes(sourceTime.rest, 4) IN IF ~sourceSeqNum.ok THEN Fail ELSE
    LET price == ReadBytes(sourceSeqNum.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET highestPrice == ReadBytes(price.rest, 4) IN IF ~highestPrice.ok THEN Fail ELSE
    LET lowestPrice == ReadBytes(highestPrice.rest, 4) IN IF ~lowestPrice.ok THEN Fail ELSE
    LET variationLastPrice == ReadBytes(lowestPrice.rest, 4) IN IF ~variationLastPrice.ok THEN Fail ELSE
    LET systemId == ReadBytes(variationLastPrice.rest, 4) IN IF ~systemId.ok THEN Fail ELSE
    LET sourceTimeMicroSecs == ReadBytes(systemId.rest, 2) IN IF ~sourceTimeMicroSecs.ok THEN Fail ELSE
    LET typeOfPrice == ReadBytes(sourceTimeMicroSecs.rest, 2) IN IF ~typeOfPrice.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(typeOfPrice.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET priceScaleCode == ReadBytes(reserved2.rest, 1) IN IF ~priceScaleCode.ok THEN Fail ELSE
    LET variationScaleCode == ReadBytes(priceScaleCode.rest, 1) IN IF ~variationScaleCode.ok THEN Fail ELSE
    Ok([ symbolIndex         |-> symbolIndex.value,
         sourceTime          |-> sourceTime.value,
         sourceSeqNum        |-> sourceSeqNum.value,
         price               |-> price.value,
         highestPrice        |-> highestPrice.value,
         lowestPrice         |-> lowestPrice.value,
         variationLastPrice  |-> variationLastPrice.value,
         systemId            |-> systemId.value,
         sourceTimeMicroSecs |-> sourceTimeMicroSecs.value,
         typeOfPrice         |-> typeOfPrice.value,
         reserved2           |-> reserved2.value,
         priceScaleCode      |-> priceScaleCode.value,
         variationScaleCode  |-> variationScaleCode.value ], variationScaleCode.rest)

ZeroPriceUpdateMessage ==
    [ symbolIndex         |-> [i \in 1 .. 4 |-> 0],
      sourceTime          |-> [i \in 1 .. 4 |-> 0],
      sourceSeqNum        |-> [i \in 1 .. 4 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      highestPrice        |-> [i \in 1 .. 4 |-> 0],
      lowestPrice         |-> [i \in 1 .. 4 |-> 0],
      variationLastPrice  |-> [i \in 1 .. 4 |-> 0],
      systemId            |-> [i \in 1 .. 4 |-> 0],
      sourceTimeMicroSecs |-> [i \in 1 .. 2 |-> 0],
      typeOfPrice         |-> [i \in 1 .. 2 |-> 0],
      reserved2           |-> [i \in 1 .. 2 |-> 0],
      priceScaleCode      |-> [i \in 1 .. 1 |-> 0],
      variationScaleCode  |-> [i \in 1 .. 1 |-> 0] ]

(* Price Update Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceUpdateMessage ==
    { ZeroPriceUpdateMessage }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.sourceSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.highestPrice = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.lowestPrice = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.variationLastPrice = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.systemId = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.sourceTimeMicroSecs = one] : one \in Sample(2) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.typeOfPrice = one] : one \in Sample(2) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.priceScaleCode = one] : one \in Sample(1) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.variationScaleCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Publication Message: 284 bytes                                    *)
(***************************************************************************)

TradePublicationMessage ==
    [ symbolIndex                 : Sample(4),
      sourceTime                  : Sample(4),
      sourceSeqNum                : Sample(4),
      venueOfExecution            : Sample(4),
      instrumentIdCodeType        : Sample(4),
      priceMultiplier             : Sample(4),
      systemId                    : Sample(4),
      sourceTimeMicroSecs         : Sample(2),
      tradingDateTime             : Sample(27),
      priceCurrency               : Sample(3),
      instrumentIdCode            : Sample(12),
      publicationDateTime         : Sample(27),
      notionalCurrency            : Sample(3),
      tcsTradeId                  : Sample(16),
      priceNotation               : Sample(4),
      reserved1                   : Sample(1),
      transactionToBeCleared      : Sample(4),
      mmtBenchmarkIndicator       : Sample(4),
      mmtContributionToPrice      : Sample(4),
      multiplierScaleCode         : Sample(1),
      tradedPrice                 : Sample(20),
      quantity                    : Sample(20),
      notionalAmount              : Sample(20),
      transactionIdCode           : Sample(52),
      mmtMarketMechanism          : Sample(1),
      mmtTradingMode              : Sample(1),
      mmtSpecialDividendIndicator : Sample(4),
      mmtNegotiationIndicator     : Sample(4),
      mmtAgencyCrossIndicator     : Sample(4),
      mmtTransactionCategory      : Sample(4),
      mmtModificationIndicator    : Sample(4),
      mmtDuplicativeIndicator     : Sample(4),
      mmtPublicationMode          : Sample(4),
      mmtAlgorithmicIndicator     : Sample(4),
      reserved2                   : Sample(2) ]

EncodeTradePublicationMessage(message) ==
    message.symbolIndex
        \o message.sourceTime
        \o message.sourceSeqNum
        \o message.venueOfExecution
        \o message.instrumentIdCodeType
        \o message.priceMultiplier
        \o message.systemId
        \o message.sourceTimeMicroSecs
        \o message.tradingDateTime
        \o message.priceCurrency
        \o message.instrumentIdCode
        \o message.publicationDateTime
        \o message.notionalCurrency
        \o message.tcsTradeId
        \o message.priceNotation
        \o message.reserved1
        \o message.transactionToBeCleared
        \o message.mmtBenchmarkIndicator
        \o message.mmtContributionToPrice
        \o message.multiplierScaleCode
        \o message.tradedPrice
        \o message.quantity
        \o message.notionalAmount
        \o message.transactionIdCode
        \o message.mmtMarketMechanism
        \o message.mmtTradingMode
        \o message.mmtSpecialDividendIndicator
        \o message.mmtNegotiationIndicator
        \o message.mmtAgencyCrossIndicator
        \o message.mmtTransactionCategory
        \o message.mmtModificationIndicator
        \o message.mmtDuplicativeIndicator
        \o message.mmtPublicationMode
        \o message.mmtAlgorithmicIndicator
        \o message.reserved2

DecodeTradePublicationMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET sourceTime == ReadBytes(symbolIndex.rest, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceSeqNum == ReadBytes(sourceTime.rest, 4) IN IF ~sourceSeqNum.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(sourceSeqNum.rest, 4) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET instrumentIdCodeType == ReadBytes(venueOfExecution.rest, 4) IN IF ~instrumentIdCodeType.ok THEN Fail ELSE
    LET priceMultiplier == ReadBytes(instrumentIdCodeType.rest, 4) IN IF ~priceMultiplier.ok THEN Fail ELSE
    LET systemId == ReadBytes(priceMultiplier.rest, 4) IN IF ~systemId.ok THEN Fail ELSE
    LET sourceTimeMicroSecs == ReadBytes(systemId.rest, 2) IN IF ~sourceTimeMicroSecs.ok THEN Fail ELSE
    LET tradingDateTime == ReadBytes(sourceTimeMicroSecs.rest, 27) IN IF ~tradingDateTime.ok THEN Fail ELSE
    LET priceCurrency == ReadBytes(tradingDateTime.rest, 3) IN IF ~priceCurrency.ok THEN Fail ELSE
    LET instrumentIdCode == ReadBytes(priceCurrency.rest, 12) IN IF ~instrumentIdCode.ok THEN Fail ELSE
    LET publicationDateTime == ReadBytes(instrumentIdCode.rest, 27) IN IF ~publicationDateTime.ok THEN Fail ELSE
    LET notionalCurrency == ReadBytes(publicationDateTime.rest, 3) IN IF ~notionalCurrency.ok THEN Fail ELSE
    LET tcsTradeId == ReadBytes(notionalCurrency.rest, 16) IN IF ~tcsTradeId.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(tcsTradeId.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(priceNotation.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET transactionToBeCleared == ReadBytes(reserved1.rest, 4) IN IF ~transactionToBeCleared.ok THEN Fail ELSE
    LET mmtBenchmarkIndicator == ReadBytes(transactionToBeCleared.rest, 4) IN IF ~mmtBenchmarkIndicator.ok THEN Fail ELSE
    LET mmtContributionToPrice == ReadBytes(mmtBenchmarkIndicator.rest, 4) IN IF ~mmtContributionToPrice.ok THEN Fail ELSE
    LET multiplierScaleCode == ReadBytes(mmtContributionToPrice.rest, 1) IN IF ~multiplierScaleCode.ok THEN Fail ELSE
    LET tradedPrice == ReadBytes(multiplierScaleCode.rest, 20) IN IF ~tradedPrice.ok THEN Fail ELSE
    LET quantity == ReadBytes(tradedPrice.rest, 20) IN IF ~quantity.ok THEN Fail ELSE
    LET notionalAmount == ReadBytes(quantity.rest, 20) IN IF ~notionalAmount.ok THEN Fail ELSE
    LET transactionIdCode == ReadBytes(notionalAmount.rest, 52) IN IF ~transactionIdCode.ok THEN Fail ELSE
    LET mmtMarketMechanism == ReadBytes(transactionIdCode.rest, 1) IN IF ~mmtMarketMechanism.ok THEN Fail ELSE
    LET mmtTradingMode == ReadBytes(mmtMarketMechanism.rest, 1) IN IF ~mmtTradingMode.ok THEN Fail ELSE
    LET mmtSpecialDividendIndicator == ReadBytes(mmtTradingMode.rest, 4) IN IF ~mmtSpecialDividendIndicator.ok THEN Fail ELSE
    LET mmtNegotiationIndicator == ReadBytes(mmtSpecialDividendIndicator.rest, 4) IN IF ~mmtNegotiationIndicator.ok THEN Fail ELSE
    LET mmtAgencyCrossIndicator == ReadBytes(mmtNegotiationIndicator.rest, 4) IN IF ~mmtAgencyCrossIndicator.ok THEN Fail ELSE
    LET mmtTransactionCategory == ReadBytes(mmtAgencyCrossIndicator.rest, 4) IN IF ~mmtTransactionCategory.ok THEN Fail ELSE
    LET mmtModificationIndicator == ReadBytes(mmtTransactionCategory.rest, 4) IN IF ~mmtModificationIndicator.ok THEN Fail ELSE
    LET mmtDuplicativeIndicator == ReadBytes(mmtModificationIndicator.rest, 4) IN IF ~mmtDuplicativeIndicator.ok THEN Fail ELSE
    LET mmtPublicationMode == ReadBytes(mmtDuplicativeIndicator.rest, 4) IN IF ~mmtPublicationMode.ok THEN Fail ELSE
    LET mmtAlgorithmicIndicator == ReadBytes(mmtPublicationMode.rest, 4) IN IF ~mmtAlgorithmicIndicator.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(mmtAlgorithmicIndicator.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    Ok([ symbolIndex                 |-> symbolIndex.value,
         sourceTime                  |-> sourceTime.value,
         sourceSeqNum                |-> sourceSeqNum.value,
         venueOfExecution            |-> venueOfExecution.value,
         instrumentIdCodeType        |-> instrumentIdCodeType.value,
         priceMultiplier             |-> priceMultiplier.value,
         systemId                    |-> systemId.value,
         sourceTimeMicroSecs         |-> sourceTimeMicroSecs.value,
         tradingDateTime             |-> tradingDateTime.value,
         priceCurrency               |-> priceCurrency.value,
         instrumentIdCode            |-> instrumentIdCode.value,
         publicationDateTime         |-> publicationDateTime.value,
         notionalCurrency            |-> notionalCurrency.value,
         tcsTradeId                  |-> tcsTradeId.value,
         priceNotation               |-> priceNotation.value,
         reserved1                   |-> reserved1.value,
         transactionToBeCleared      |-> transactionToBeCleared.value,
         mmtBenchmarkIndicator       |-> mmtBenchmarkIndicator.value,
         mmtContributionToPrice      |-> mmtContributionToPrice.value,
         multiplierScaleCode         |-> multiplierScaleCode.value,
         tradedPrice                 |-> tradedPrice.value,
         quantity                    |-> quantity.value,
         notionalAmount              |-> notionalAmount.value,
         transactionIdCode           |-> transactionIdCode.value,
         mmtMarketMechanism          |-> mmtMarketMechanism.value,
         mmtTradingMode              |-> mmtTradingMode.value,
         mmtSpecialDividendIndicator |-> mmtSpecialDividendIndicator.value,
         mmtNegotiationIndicator     |-> mmtNegotiationIndicator.value,
         mmtAgencyCrossIndicator     |-> mmtAgencyCrossIndicator.value,
         mmtTransactionCategory      |-> mmtTransactionCategory.value,
         mmtModificationIndicator    |-> mmtModificationIndicator.value,
         mmtDuplicativeIndicator     |-> mmtDuplicativeIndicator.value,
         mmtPublicationMode          |-> mmtPublicationMode.value,
         mmtAlgorithmicIndicator     |-> mmtAlgorithmicIndicator.value,
         reserved2                   |-> reserved2.value ], reserved2.rest)

ZeroTradePublicationMessage ==
    [ symbolIndex                 |-> [i \in 1 .. 4 |-> 0],
      sourceTime                  |-> [i \in 1 .. 4 |-> 0],
      sourceSeqNum                |-> [i \in 1 .. 4 |-> 0],
      venueOfExecution            |-> [i \in 1 .. 4 |-> 0],
      instrumentIdCodeType        |-> [i \in 1 .. 4 |-> 0],
      priceMultiplier             |-> [i \in 1 .. 4 |-> 0],
      systemId                    |-> [i \in 1 .. 4 |-> 0],
      sourceTimeMicroSecs         |-> [i \in 1 .. 2 |-> 0],
      tradingDateTime             |-> [i \in 1 .. 27 |-> 0],
      priceCurrency               |-> [i \in 1 .. 3 |-> 0],
      instrumentIdCode            |-> [i \in 1 .. 12 |-> 0],
      publicationDateTime         |-> [i \in 1 .. 27 |-> 0],
      notionalCurrency            |-> [i \in 1 .. 3 |-> 0],
      tcsTradeId                  |-> [i \in 1 .. 16 |-> 0],
      priceNotation               |-> [i \in 1 .. 4 |-> 0],
      reserved1                   |-> [i \in 1 .. 1 |-> 0],
      transactionToBeCleared      |-> [i \in 1 .. 4 |-> 0],
      mmtBenchmarkIndicator       |-> [i \in 1 .. 4 |-> 0],
      mmtContributionToPrice      |-> [i \in 1 .. 4 |-> 0],
      multiplierScaleCode         |-> [i \in 1 .. 1 |-> 0],
      tradedPrice                 |-> [i \in 1 .. 20 |-> 0],
      quantity                    |-> [i \in 1 .. 20 |-> 0],
      notionalAmount              |-> [i \in 1 .. 20 |-> 0],
      transactionIdCode           |-> [i \in 1 .. 52 |-> 0],
      mmtMarketMechanism          |-> [i \in 1 .. 1 |-> 0],
      mmtTradingMode              |-> [i \in 1 .. 1 |-> 0],
      mmtSpecialDividendIndicator |-> [i \in 1 .. 4 |-> 0],
      mmtNegotiationIndicator     |-> [i \in 1 .. 4 |-> 0],
      mmtAgencyCrossIndicator     |-> [i \in 1 .. 4 |-> 0],
      mmtTransactionCategory      |-> [i \in 1 .. 4 |-> 0],
      mmtModificationIndicator    |-> [i \in 1 .. 4 |-> 0],
      mmtDuplicativeIndicator     |-> [i \in 1 .. 4 |-> 0],
      mmtPublicationMode          |-> [i \in 1 .. 4 |-> 0],
      mmtAlgorithmicIndicator     |-> [i \in 1 .. 4 |-> 0],
      reserved2                   |-> [i \in 1 .. 2 |-> 0] ]

(* Trade Publication Message at zero, then each field in turn at the values it is checked at *)
CheckedTradePublicationMessage ==
    { ZeroTradePublicationMessage }
        \cup { [ZeroTradePublicationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.sourceSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.venueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.instrumentIdCodeType = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.priceMultiplier = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.systemId = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.sourceTimeMicroSecs = one] : one \in Sample(2) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.tradingDateTime = one] : one \in Sample(27) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.priceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.instrumentIdCode = one] : one \in Sample(12) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.publicationDateTime = one] : one \in Sample(27) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.notionalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.tcsTradeId = one] : one \in Sample(16) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.transactionToBeCleared = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtBenchmarkIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtContributionToPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.multiplierScaleCode = one] : one \in Sample(1) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.tradedPrice = one] : one \in Sample(20) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.quantity = one] : one \in Sample(20) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.notionalAmount = one] : one \in Sample(20) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.transactionIdCode = one] : one \in Sample(52) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtMarketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtTradingMode = one] : one \in Sample(1) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtSpecialDividendIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtNegotiationIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtAgencyCrossIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtTransactionCategory = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtModificationIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtDuplicativeIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtPublicationMode = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.mmtAlgorithmicIndicator = one] : one \in Sample(4) }
        \cup { [ZeroTradePublicationMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Auction Summary Message: 48 bytes                                       *)
(***************************************************************************)

AuctionSummaryMessage ==
    [ symbolIndex              : Sample(4),
      sourceTime               : Sample(4),
      sourceSeqNum             : Sample(4),
      firstPrice               : Sample(4),
      lastPrice                : Sample(4),
      highestPrice             : Sample(4),
      lowestPrice              : Sample(4),
      cumulativeQuantity       : Sample(4),
      variation                : Sample(4),
      systemId                 : Sample(4),
      sourceTimeMicroSecs      : Sample(2),
      typeOfLastPrice          : Sample(2),
      tickDirection            : Sample(1),
      instrumentValuationPrice : Sample(1),
      priceScaleCode           : Sample(1),
      variationScaleCode       : Sample(1) ]

EncodeAuctionSummaryMessage(message) ==
    message.symbolIndex
        \o message.sourceTime
        \o message.sourceSeqNum
        \o message.firstPrice
        \o message.lastPrice
        \o message.highestPrice
        \o message.lowestPrice
        \o message.cumulativeQuantity
        \o message.variation
        \o message.systemId
        \o message.sourceTimeMicroSecs
        \o message.typeOfLastPrice
        \o message.tickDirection
        \o message.instrumentValuationPrice
        \o message.priceScaleCode
        \o message.variationScaleCode

DecodeAuctionSummaryMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET sourceTime == ReadBytes(symbolIndex.rest, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceSeqNum == ReadBytes(sourceTime.rest, 4) IN IF ~sourceSeqNum.ok THEN Fail ELSE
    LET firstPrice == ReadBytes(sourceSeqNum.rest, 4) IN IF ~firstPrice.ok THEN Fail ELSE
    LET lastPrice == ReadBytes(firstPrice.rest, 4) IN IF ~lastPrice.ok THEN Fail ELSE
    LET highestPrice == ReadBytes(lastPrice.rest, 4) IN IF ~highestPrice.ok THEN Fail ELSE
    LET lowestPrice == ReadBytes(highestPrice.rest, 4) IN IF ~lowestPrice.ok THEN Fail ELSE
    LET cumulativeQuantity == ReadBytes(lowestPrice.rest, 4) IN IF ~cumulativeQuantity.ok THEN Fail ELSE
    LET variation == ReadBytes(cumulativeQuantity.rest, 4) IN IF ~variation.ok THEN Fail ELSE
    LET systemId == ReadBytes(variation.rest, 4) IN IF ~systemId.ok THEN Fail ELSE
    LET sourceTimeMicroSecs == ReadBytes(systemId.rest, 2) IN IF ~sourceTimeMicroSecs.ok THEN Fail ELSE
    LET typeOfLastPrice == ReadBytes(sourceTimeMicroSecs.rest, 2) IN IF ~typeOfLastPrice.ok THEN Fail ELSE
    LET tickDirection == ReadBytes(typeOfLastPrice.rest, 1) IN IF ~tickDirection.ok THEN Fail ELSE
    LET instrumentValuationPrice == ReadBytes(tickDirection.rest, 1) IN IF ~instrumentValuationPrice.ok THEN Fail ELSE
    LET priceScaleCode == ReadBytes(instrumentValuationPrice.rest, 1) IN IF ~priceScaleCode.ok THEN Fail ELSE
    LET variationScaleCode == ReadBytes(priceScaleCode.rest, 1) IN IF ~variationScaleCode.ok THEN Fail ELSE
    Ok([ symbolIndex              |-> symbolIndex.value,
         sourceTime               |-> sourceTime.value,
         sourceSeqNum             |-> sourceSeqNum.value,
         firstPrice               |-> firstPrice.value,
         lastPrice                |-> lastPrice.value,
         highestPrice             |-> highestPrice.value,
         lowestPrice              |-> lowestPrice.value,
         cumulativeQuantity       |-> cumulativeQuantity.value,
         variation                |-> variation.value,
         systemId                 |-> systemId.value,
         sourceTimeMicroSecs      |-> sourceTimeMicroSecs.value,
         typeOfLastPrice          |-> typeOfLastPrice.value,
         tickDirection            |-> tickDirection.value,
         instrumentValuationPrice |-> instrumentValuationPrice.value,
         priceScaleCode           |-> priceScaleCode.value,
         variationScaleCode       |-> variationScaleCode.value ], variationScaleCode.rest)

ZeroAuctionSummaryMessage ==
    [ symbolIndex              |-> [i \in 1 .. 4 |-> 0],
      sourceTime               |-> [i \in 1 .. 4 |-> 0],
      sourceSeqNum             |-> [i \in 1 .. 4 |-> 0],
      firstPrice               |-> [i \in 1 .. 4 |-> 0],
      lastPrice                |-> [i \in 1 .. 4 |-> 0],
      highestPrice             |-> [i \in 1 .. 4 |-> 0],
      lowestPrice              |-> [i \in 1 .. 4 |-> 0],
      cumulativeQuantity       |-> [i \in 1 .. 4 |-> 0],
      variation                |-> [i \in 1 .. 4 |-> 0],
      systemId                 |-> [i \in 1 .. 4 |-> 0],
      sourceTimeMicroSecs      |-> [i \in 1 .. 2 |-> 0],
      typeOfLastPrice          |-> [i \in 1 .. 2 |-> 0],
      tickDirection            |-> [i \in 1 .. 1 |-> 0],
      instrumentValuationPrice |-> [i \in 1 .. 1 |-> 0],
      priceScaleCode           |-> [i \in 1 .. 1 |-> 0],
      variationScaleCode       |-> [i \in 1 .. 1 |-> 0] ]

(* Auction Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionSummaryMessage ==
    { ZeroAuctionSummaryMessage }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.sourceSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.firstPrice = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.lastPrice = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.highestPrice = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.lowestPrice = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.cumulativeQuantity = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.variation = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.systemId = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.sourceTimeMicroSecs = one] : one \in Sample(2) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.typeOfLastPrice = one] : one \in Sample(2) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.tickDirection = one] : one \in Sample(1) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.instrumentValuationPrice = one] : one \in Sample(1) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.priceScaleCode = one] : one \in Sample(1) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.variationScaleCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Vwap Closing Price Message: 52 bytes                                    *)
(***************************************************************************)

VwapClosingPriceMessage ==
    [ symbolIndex          : Sample(4),
      sourceTime           : Sample(4),
      sourceSeqNum         : Sample(4),
      sendingIndicator     : Sample(2),
      closingPriceRule     : Sample(2),
      closingPrice         : Sample(4),
      adjustedClosingPrice : Sample(4),
      nbTrades             : Sample(4),
      amountTraded         : Sample(8),
      qtyShares            : Sample(4),
      systemId             : Sample(4),
      sourceTimeMicroSecs  : Sample(2),
      scaleCode            : Sample(1),
      reserved5            : Sample(5) ]

EncodeVwapClosingPriceMessage(message) ==
    message.symbolIndex
        \o message.sourceTime
        \o message.sourceSeqNum
        \o message.sendingIndicator
        \o message.closingPriceRule
        \o message.closingPrice
        \o message.adjustedClosingPrice
        \o message.nbTrades
        \o message.amountTraded
        \o message.qtyShares
        \o message.systemId
        \o message.sourceTimeMicroSecs
        \o message.scaleCode
        \o message.reserved5

DecodeVwapClosingPriceMessage(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET sourceTime == ReadBytes(symbolIndex.rest, 4) IN IF ~sourceTime.ok THEN Fail ELSE
    LET sourceSeqNum == ReadBytes(sourceTime.rest, 4) IN IF ~sourceSeqNum.ok THEN Fail ELSE
    LET sendingIndicator == ReadBytes(sourceSeqNum.rest, 2) IN IF ~sendingIndicator.ok THEN Fail ELSE
    LET closingPriceRule == ReadBytes(sendingIndicator.rest, 2) IN IF ~closingPriceRule.ok THEN Fail ELSE
    LET closingPrice == ReadBytes(closingPriceRule.rest, 4) IN IF ~closingPrice.ok THEN Fail ELSE
    LET adjustedClosingPrice == ReadBytes(closingPrice.rest, 4) IN IF ~adjustedClosingPrice.ok THEN Fail ELSE
    LET nbTrades == ReadBytes(adjustedClosingPrice.rest, 4) IN IF ~nbTrades.ok THEN Fail ELSE
    LET amountTraded == ReadBytes(nbTrades.rest, 8) IN IF ~amountTraded.ok THEN Fail ELSE
    LET qtyShares == ReadBytes(amountTraded.rest, 4) IN IF ~qtyShares.ok THEN Fail ELSE
    LET systemId == ReadBytes(qtyShares.rest, 4) IN IF ~systemId.ok THEN Fail ELSE
    LET sourceTimeMicroSecs == ReadBytes(systemId.rest, 2) IN IF ~sourceTimeMicroSecs.ok THEN Fail ELSE
    LET scaleCode == ReadBytes(sourceTimeMicroSecs.rest, 1) IN IF ~scaleCode.ok THEN Fail ELSE
    LET reserved5 == ReadBytes(scaleCode.rest, 5) IN IF ~reserved5.ok THEN Fail ELSE
    Ok([ symbolIndex          |-> symbolIndex.value,
         sourceTime           |-> sourceTime.value,
         sourceSeqNum         |-> sourceSeqNum.value,
         sendingIndicator     |-> sendingIndicator.value,
         closingPriceRule     |-> closingPriceRule.value,
         closingPrice         |-> closingPrice.value,
         adjustedClosingPrice |-> adjustedClosingPrice.value,
         nbTrades             |-> nbTrades.value,
         amountTraded         |-> amountTraded.value,
         qtyShares            |-> qtyShares.value,
         systemId             |-> systemId.value,
         sourceTimeMicroSecs  |-> sourceTimeMicroSecs.value,
         scaleCode            |-> scaleCode.value,
         reserved5            |-> reserved5.value ], reserved5.rest)

ZeroVwapClosingPriceMessage ==
    [ symbolIndex          |-> [i \in 1 .. 4 |-> 0],
      sourceTime           |-> [i \in 1 .. 4 |-> 0],
      sourceSeqNum         |-> [i \in 1 .. 4 |-> 0],
      sendingIndicator     |-> [i \in 1 .. 2 |-> 0],
      closingPriceRule     |-> [i \in 1 .. 2 |-> 0],
      closingPrice         |-> [i \in 1 .. 4 |-> 0],
      adjustedClosingPrice |-> [i \in 1 .. 4 |-> 0],
      nbTrades             |-> [i \in 1 .. 4 |-> 0],
      amountTraded         |-> [i \in 1 .. 8 |-> 0],
      qtyShares            |-> [i \in 1 .. 4 |-> 0],
      systemId             |-> [i \in 1 .. 4 |-> 0],
      sourceTimeMicroSecs  |-> [i \in 1 .. 2 |-> 0],
      scaleCode            |-> [i \in 1 .. 1 |-> 0],
      reserved5            |-> [i \in 1 .. 5 |-> 0] ]

(* Vwap Closing Price Message at zero, then each field in turn at the values it is checked at *)
CheckedVwapClosingPriceMessage ==
    { ZeroVwapClosingPriceMessage }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.sourceTime = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.sourceSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.sendingIndicator = one] : one \in Sample(2) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.closingPriceRule = one] : one \in Sample(2) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.closingPrice = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.adjustedClosingPrice = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.nbTrades = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.amountTraded = one] : one \in Sample(8) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.qtyShares = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.systemId = one] : one \in Sample(4) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.sourceTimeMicroSecs = one] : one \in Sample(2) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.scaleCode = one] : one \in Sample(1) }
        \cup { [ZeroVwapClosingPriceMessage EXCEPT !.reserved5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

TradeFullInformationMessageCode == 240  \* 0xf0
PriceUpdateMessageCode == 241  \* 0xf1
TradePublicationMessageCode == 243  \* 0xf3
AuctionSummaryMessageCode == 245  \* 0xf5
VwapClosingPriceMessageCode == 247  \* 0xf7

Payload ==
    [ tag : {TradeFullInformationMessageCode}, body : TradeFullInformationMessage ]
        \cup [ tag : {PriceUpdateMessageCode}, body : PriceUpdateMessage ]
        \cup [ tag : {TradePublicationMessageCode}, body : TradePublicationMessage ]
        \cup [ tag : {AuctionSummaryMessageCode}, body : AuctionSummaryMessage ]
        \cup [ tag : {VwapClosingPriceMessageCode}, body : VwapClosingPriceMessage ]

EncodePayload(message) ==
    CASE message.tag = TradeFullInformationMessageCode -> EncodeTradeFullInformationMessage(message.body)
      [] message.tag = PriceUpdateMessageCode -> EncodePriceUpdateMessage(message.body)
      [] message.tag = TradePublicationMessageCode -> EncodeTradePublicationMessage(message.body)
      [] message.tag = AuctionSummaryMessageCode -> EncodeAuctionSummaryMessage(message.body)
      [] message.tag = VwapClosingPriceMessageCode -> EncodeVwapClosingPriceMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TradeFullInformationMessageCode -> DecodeTradeFullInformationMessage(bytes)
              [] tag = PriceUpdateMessageCode -> DecodePriceUpdateMessage(bytes)
              [] tag = TradePublicationMessageCode -> DecodeTradePublicationMessage(bytes)
              [] tag = AuctionSummaryMessageCode -> DecodeAuctionSummaryMessage(bytes)
              [] tag = VwapClosingPriceMessageCode -> DecodeVwapClosingPriceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TradeFullInformationMessageCode, body |-> ZeroTradeFullInformationMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TradeFullInformationMessageCode, body |-> one] : one \in CheckedTradeFullInformationMessage }
        \cup { [tag |-> PriceUpdateMessageCode, body |-> one] : one \in CheckedPriceUpdateMessage }
        \cup { [tag |-> TradePublicationMessageCode, body |-> one] : one \in CheckedTradePublicationMessage }
        \cup { [tag |-> AuctionSummaryMessageCode, body |-> one] : one \in CheckedAuctionSummaryMessage }
        \cup { [tag |-> VwapClosingPriceMessageCode, body |-> one] : one \in CheckedVwapClosingPriceMessage }

(***************************************************************************)
(* Message, framed by Message Size                                         *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 2)
        \o EncodePayload(message.payload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 2) IN IF ~messageType.ok THEN Fail ELSE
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> TradeFullInformationMessageCode, body |-> ZeroTradeFullInformationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PriceUpdateMessageCode, body |-> ZeroPriceUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradePublicationMessageCode, body |-> ZeroTradePublicationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AuctionSummaryMessageCode, body |-> ZeroAuctionSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> VwapClosingPriceMessageCode, body |-> ZeroVwapClosingPriceMessage]] }

(***************************************************************************)
(* Message Buffer, selected by Delivery Flag                               *)
(***************************************************************************)

MessageBufferZlibCode == 16  \* 0x10
MessageBufferPlainCode == 0  \* 0x00

MessageBufferBody ==
    [ tag : 16 .. 255, body : MessageBufferZlib ]
        \cup { [tag |-> tag, body |-> [entries |-> one]] : tag \in {0, 15}, one \in SampleLists(OneMessage) }

EncodeMessageBufferBody(message) ==
    CASE message.tag \in 16 .. 255 -> EncodeMessageBufferZlib(message.body)
      [] message.tag \in 0 .. 15 -> EncodeMessageList(message.body.entries)

(* How many Message a Message Buffer holds, which is what Number Msg Entries states. *)
(* A case that is no run of them says nothing about the number, so it holds whatever was stated. *)
CountMessageBufferBody(choice, stated) ==
    CASE choice.tag \in 16 .. 255 -> stated
      [] choice.tag \in 0 .. 15 -> Len(choice.body.entries)

DecodeMessageBufferBody(tag, count, bytes) ==
    LET read ==
            CASE tag \in 16 .. 255 -> DecodeMessageBufferZlib(bytes)
              [] tag \in 0 .. 15 -> (LET listed == ReadMessageList(bytes, count) IN IF ~listed.ok THEN Fail ELSE Ok([entries |-> listed.value], listed.rest))
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageBufferBody == [tag |-> MessageBufferZlibCode, body |-> ZeroMessageBufferZlib]

(* Each Message Buffer in turn, at the values the message it names is checked at *)
CheckedMessageBufferBody ==
    { [tag |-> tag, body |-> one] : tag \in {16, 255}, one \in CheckedMessageBufferZlib }
        \cup { [tag |-> tag, body |-> [entries |-> one]] : tag \in {0, 15}, one \in SampleLists(OneMessage) }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ packetLength         : Sample(2),
      packetType           : Sample(2),
      packetSequenceNumber : Sample(4),
      sendTime             : Sample(4),
      serviceId            : Sample(2),
      numberMsgEntries     : 0 .. 255,
      messageBuffer        : MessageBufferBody ]

EncodePacket(message) ==
    message.packetLength
        \o message.packetType
        \o message.packetSequenceNumber
        \o message.sendTime
        \o message.serviceId
        \o EncodeUIntBE(message.messageBuffer.tag, 1)
        \o EncodeUIntBE(message.numberMsgEntries, 1)
        \o EncodeMessageBufferBody(message.messageBuffer)

DecodePacket(bytes) ==
    LET packetLength == ReadBytes(bytes, 2) IN IF ~packetLength.ok THEN Fail ELSE
    LET packetType == ReadBytes(packetLength.rest, 2) IN IF ~packetType.ok THEN Fail ELSE
    LET packetSequenceNumber == ReadBytes(packetType.rest, 4) IN IF ~packetSequenceNumber.ok THEN Fail ELSE
    LET sendTime == ReadBytes(packetSequenceNumber.rest, 4) IN IF ~sendTime.ok THEN Fail ELSE
    LET serviceId == ReadBytes(sendTime.rest, 2) IN IF ~serviceId.ok THEN Fail ELSE
    LET deliveryFlag == ReadUIntBE(serviceId.rest, 1) IN IF ~deliveryFlag.ok THEN Fail ELSE
    LET numberMsgEntries == ReadUIntBE(deliveryFlag.rest, 1) IN IF ~numberMsgEntries.ok THEN Fail ELSE
    LET messageBuffer == DecodeMessageBufferBody(deliveryFlag.value, numberMsgEntries.value, numberMsgEntries.rest) IN IF ~messageBuffer.ok THEN Fail ELSE
    Ok([ packetLength         |-> packetLength.value,
         packetType           |-> packetType.value,
         packetSequenceNumber |-> packetSequenceNumber.value,
         sendTime             |-> sendTime.value,
         serviceId            |-> serviceId.value,
         numberMsgEntries     |-> numberMsgEntries.value,
         messageBuffer        |-> messageBuffer.value ], messageBuffer.rest)

ZeroPacket ==
    [ packetLength         |-> [i \in 1 .. 2 |-> 0],
      packetType           |-> [i \in 1 .. 2 |-> 0],
      packetSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      sendTime             |-> [i \in 1 .. 4 |-> 0],
      serviceId            |-> [i \in 1 .. 2 |-> 0],
      numberMsgEntries     |-> 0,
      messageBuffer        |-> ZeroMessageBufferBody ]

(* Packet at zero, then each field in turn at the values it is checked at *)
(* Number Msg Entries is varied with the Message Buffer it counts, which is read as many as it says *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.packetLength = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.packetType = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.packetSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sendTime = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.serviceId = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.numberMsgEntries = one] : one \in {0, 1, 255} }
        \cup { [ZeroPacket EXCEPT !.numberMsgEntries = CountMessageBufferBody(one, 0), !.messageBuffer = one] : one \in CheckedMessageBufferBody }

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

(* Every Message Buffer decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageBufferZlib ==
    \A message \in CheckedMessageBufferZlib :
        LET read == DecodeMessageBufferZlib(EncodeMessageBufferZlib(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Full Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeFullInformationMessage ==
    \A message \in CheckedTradeFullInformationMessage :
        LET read == DecodeTradeFullInformationMessage(EncodeTradeFullInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceUpdateMessage ==
    \A message \in CheckedPriceUpdateMessage :
        LET read == DecodePriceUpdateMessage(EncodePriceUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Publication Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradePublicationMessage ==
    \A message \in CheckedTradePublicationMessage :
        LET read == DecodeTradePublicationMessage(EncodeTradePublicationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionSummaryMessage ==
    \A message \in CheckedAuctionSummaryMessage :
        LET read == DecodeAuctionSummaryMessage(EncodeAuctionSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Vwap Closing Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripVwapClosingPriceMessage ==
    \A message \in CheckedVwapClosingPriceMessage :
        LET read == DecodeVwapClosingPriceMessage(EncodeVwapClosingPriceMessage(message))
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

(* A Message Buffer is selected by the Delivery Flag it is written under *)
SelectsMessageBufferBody ==
    \A message \in CheckedMessageBufferBody :
        LET sent == EncodeMessageBufferBody(message)
            read == DecodeMessageBufferBody(message.tag, CountMessageBufferBody(message, 0), sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Size is written from the bytes it frames *)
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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Message Buffer laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageBufferZlib ==
    << [ value |-> [ transformed |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Message Buffer writes every byte where the model places it, and reads it from there *)
LayoutMessageBufferZlib ==
    \A at \in DOMAIN LaidMessageBufferZlib :
        LET laid == LaidMessageBufferZlib[at]
            read == DecodeMessageBufferZlib(laid.sent)
        IN  /\ EncodeMessageBufferZlib(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Full Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeFullInformationMessage ==
    LET first ==
            [ symbolIndex                 |-> Placed(1, 4),
              sourceTime                  |-> Placed(5, 4),
              tradeIdNumber               |-> Placed(9, 4),
              venueOfExecution            |-> Placed(13, 4),
              sourceSeqNum                |-> Placed(17, 4),
              priceNotation               |-> Placed(21, 4),
              transactionToBeCleared      |-> Placed(25, 4),
              cumulativeQuantity          |-> Placed(29, 4),
              highestPrice                |-> Placed(33, 4),
              lowestPrice                 |-> Placed(37, 4),
              variationLastPrice          |-> Placed(41, 4),
              systemId                    |-> Placed(45, 4),
              sourceTimeMicroSecs         |-> Placed(49, 2),
              priceCurrency               |-> Placed(51, 3),
              lastTradeIndicator          |-> Placed(54, 1),
              typeOfTrade                 |-> Placed(55, 1),
              tradeOrigin                 |-> Placed(56, 1),
              tickDirection               |-> Placed(57, 1),
              openingTradeIndicator       |-> Placed(58, 1),
              variationScaleCode          |-> Placed(59, 1),
              priceScaleCode              |-> Placed(60, 1),
              tradingDateTime             |-> Placed(61, 27),
              publicationDateTime         |-> Placed(88, 27),
              instrumentIdCodeType        |-> Placed(115, 4),
              instrumentIdCode            |-> Placed(119, 12),
              tradedPrice                 |-> Placed(131, 20),
              quantity                    |-> Placed(151, 20),
              notionalAmount              |-> Placed(171, 20),
              notionalCurrency            |-> Placed(191, 3),
              reserved1                   |-> Placed(194, 1),
              transactionIdCode           |-> Placed(195, 52),
              mmtMarketMechanism          |-> Placed(247, 1),
              mmtTradingMode              |-> Placed(248, 1),
              mmtAlgorithmicIndicator     |-> Placed(249, 4),
              mmtModificationIndicator    |-> Placed(253, 4),
              mmtNegotiationIndicator     |-> Placed(257, 4),
              mmtSpecialDividendIndicator |-> Placed(261, 4),
              mmtContributionToPrice      |-> Placed(265, 4),
              mmtBenchmarkIndicator       |-> Placed(269, 4) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 272) ],
       [ value |-> [first EXCEPT !.symbolIndex = Paged(1, 4), !.sourceTime = Paged(5, 4), !.tradeIdNumber = Paged(9, 4), !.venueOfExecution = Paged(13, 4), !.sourceSeqNum = Paged(17, 4), !.priceNotation = Paged(21, 4), !.transactionToBeCleared = Paged(25, 4), !.cumulativeQuantity = Paged(29, 4), !.highestPrice = Paged(33, 4), !.lowestPrice = Paged(37, 4), !.variationLastPrice = Paged(41, 4), !.systemId = Paged(45, 4), !.sourceTimeMicroSecs = Paged(49, 2), !.priceCurrency = Paged(51, 3), !.lastTradeIndicator = Paged(54, 1), !.typeOfTrade = Paged(55, 1), !.tradeOrigin = Paged(56, 1), !.tickDirection = Paged(57, 1), !.openingTradeIndicator = Paged(58, 1), !.variationScaleCode = Paged(59, 1), !.priceScaleCode = Paged(60, 1), !.tradingDateTime = Paged(61, 27), !.publicationDateTime = Paged(88, 27), !.instrumentIdCodeType = Paged(115, 4), !.instrumentIdCode = Paged(119, 12), !.tradedPrice = Paged(131, 20), !.quantity = Paged(151, 20), !.notionalAmount = Paged(171, 20), !.notionalCurrency = Paged(191, 3), !.reserved1 = Paged(194, 1), !.transactionIdCode = Paged(195, 52), !.mmtMarketMechanism = Paged(247, 1), !.mmtTradingMode = Paged(248, 1), !.mmtAlgorithmicIndicator = Paged(249, 4), !.mmtModificationIndicator = Paged(253, 4), !.mmtNegotiationIndicator = Paged(257, 4), !.mmtSpecialDividendIndicator = Paged(261, 4), !.mmtContributionToPrice = Paged(265, 4), !.mmtBenchmarkIndicator = Paged(269, 4)],
         sent  |-> Paged(1, 272) ] >>

(* Trade Full Information Message writes every byte where the model places it, and reads it from there *)
LayoutTradeFullInformationMessage ==
    \A at \in DOMAIN LaidTradeFullInformationMessage :
        LET laid == LaidTradeFullInformationMessage[at]
            read == DecodeTradeFullInformationMessage(laid.sent)
        IN  /\ EncodeTradeFullInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceUpdateMessage ==
    << [ value |-> [ symbolIndex         |-> Placed(1, 4),
                     sourceTime          |-> Placed(5, 4),
                     sourceSeqNum        |-> Placed(9, 4),
                     price               |-> Placed(13, 4),
                     highestPrice        |-> Placed(17, 4),
                     lowestPrice         |-> Placed(21, 4),
                     variationLastPrice  |-> Placed(25, 4),
                     systemId            |-> Placed(29, 4),
                     sourceTimeMicroSecs |-> Placed(33, 2),
                     typeOfPrice         |-> Placed(35, 2),
                     reserved2           |-> Placed(37, 2),
                     priceScaleCode      |-> Placed(39, 1),
                     variationScaleCode  |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Price Update Message writes every byte where the model places it, and reads it from there *)
LayoutPriceUpdateMessage ==
    \A at \in DOMAIN LaidPriceUpdateMessage :
        LET laid == LaidPriceUpdateMessage[at]
            read == DecodePriceUpdateMessage(laid.sent)
        IN  /\ EncodePriceUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Publication Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradePublicationMessage ==
    LET first ==
            [ symbolIndex                 |-> Placed(1, 4),
              sourceTime                  |-> Placed(5, 4),
              sourceSeqNum                |-> Placed(9, 4),
              venueOfExecution            |-> Placed(13, 4),
              instrumentIdCodeType        |-> Placed(17, 4),
              priceMultiplier             |-> Placed(21, 4),
              systemId                    |-> Placed(25, 4),
              sourceTimeMicroSecs         |-> Placed(29, 2),
              tradingDateTime             |-> Placed(31, 27),
              priceCurrency               |-> Placed(58, 3),
              instrumentIdCode            |-> Placed(61, 12),
              publicationDateTime         |-> Placed(73, 27),
              notionalCurrency            |-> Placed(100, 3),
              tcsTradeId                  |-> Placed(103, 16),
              priceNotation               |-> Placed(119, 4),
              reserved1                   |-> Placed(123, 1),
              transactionToBeCleared      |-> Placed(124, 4),
              mmtBenchmarkIndicator       |-> Placed(128, 4),
              mmtContributionToPrice      |-> Placed(132, 4),
              multiplierScaleCode         |-> Placed(136, 1),
              tradedPrice                 |-> Placed(137, 20),
              quantity                    |-> Placed(157, 20),
              notionalAmount              |-> Placed(177, 20),
              transactionIdCode           |-> Placed(197, 52),
              mmtMarketMechanism          |-> Placed(249, 1),
              mmtTradingMode              |-> Placed(250, 1),
              mmtSpecialDividendIndicator |-> Placed(251, 4),
              mmtNegotiationIndicator     |-> Placed(255, 4),
              mmtAgencyCrossIndicator     |-> Placed(259, 4),
              mmtTransactionCategory      |-> Placed(263, 4),
              mmtModificationIndicator    |-> Placed(267, 4),
              mmtDuplicativeIndicator     |-> Placed(271, 4),
              mmtPublicationMode          |-> Placed(275, 4),
              mmtAlgorithmicIndicator     |-> Placed(279, 4),
              reserved2                   |-> Placed(283, 2) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 284) ],
       [ value |-> [first EXCEPT !.symbolIndex = Paged(1, 4), !.sourceTime = Paged(5, 4), !.sourceSeqNum = Paged(9, 4), !.venueOfExecution = Paged(13, 4), !.instrumentIdCodeType = Paged(17, 4), !.priceMultiplier = Paged(21, 4), !.systemId = Paged(25, 4), !.sourceTimeMicroSecs = Paged(29, 2), !.tradingDateTime = Paged(31, 27), !.priceCurrency = Paged(58, 3), !.instrumentIdCode = Paged(61, 12), !.publicationDateTime = Paged(73, 27), !.notionalCurrency = Paged(100, 3), !.tcsTradeId = Paged(103, 16), !.priceNotation = Paged(119, 4), !.reserved1 = Paged(123, 1), !.transactionToBeCleared = Paged(124, 4), !.mmtBenchmarkIndicator = Paged(128, 4), !.mmtContributionToPrice = Paged(132, 4), !.multiplierScaleCode = Paged(136, 1), !.tradedPrice = Paged(137, 20), !.quantity = Paged(157, 20), !.notionalAmount = Paged(177, 20), !.transactionIdCode = Paged(197, 52), !.mmtMarketMechanism = Paged(249, 1), !.mmtTradingMode = Paged(250, 1), !.mmtSpecialDividendIndicator = Paged(251, 4), !.mmtNegotiationIndicator = Paged(255, 4), !.mmtAgencyCrossIndicator = Paged(259, 4), !.mmtTransactionCategory = Paged(263, 4), !.mmtModificationIndicator = Paged(267, 4), !.mmtDuplicativeIndicator = Paged(271, 4), !.mmtPublicationMode = Paged(275, 4), !.mmtAlgorithmicIndicator = Paged(279, 4), !.reserved2 = Paged(283, 2)],
         sent  |-> Paged(1, 284) ] >>

(* Trade Publication Message writes every byte where the model places it, and reads it from there *)
LayoutTradePublicationMessage ==
    \A at \in DOMAIN LaidTradePublicationMessage :
        LET laid == LaidTradePublicationMessage[at]
            read == DecodeTradePublicationMessage(laid.sent)
        IN  /\ EncodeTradePublicationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionSummaryMessage ==
    << [ value |-> [ symbolIndex              |-> Placed(1, 4),
                     sourceTime               |-> Placed(5, 4),
                     sourceSeqNum             |-> Placed(9, 4),
                     firstPrice               |-> Placed(13, 4),
                     lastPrice                |-> Placed(17, 4),
                     highestPrice             |-> Placed(21, 4),
                     lowestPrice              |-> Placed(25, 4),
                     cumulativeQuantity       |-> Placed(29, 4),
                     variation                |-> Placed(33, 4),
                     systemId                 |-> Placed(37, 4),
                     sourceTimeMicroSecs      |-> Placed(41, 2),
                     typeOfLastPrice          |-> Placed(43, 2),
                     tickDirection            |-> Placed(45, 1),
                     instrumentValuationPrice |-> Placed(46, 1),
                     priceScaleCode           |-> Placed(47, 1),
                     variationScaleCode       |-> Placed(48, 1) ],
         sent  |-> Placed(1, 48) ] >>

(* Auction Summary Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionSummaryMessage ==
    \A at \in DOMAIN LaidAuctionSummaryMessage :
        LET laid == LaidAuctionSummaryMessage[at]
            read == DecodeAuctionSummaryMessage(laid.sent)
        IN  /\ EncodeAuctionSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Vwap Closing Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidVwapClosingPriceMessage ==
    << [ value |-> [ symbolIndex          |-> Placed(1, 4),
                     sourceTime           |-> Placed(5, 4),
                     sourceSeqNum         |-> Placed(9, 4),
                     sendingIndicator     |-> Placed(13, 2),
                     closingPriceRule     |-> Placed(15, 2),
                     closingPrice         |-> Placed(17, 4),
                     adjustedClosingPrice |-> Placed(21, 4),
                     nbTrades             |-> Placed(25, 4),
                     amountTraded         |-> Placed(29, 8),
                     qtyShares            |-> Placed(37, 4),
                     systemId             |-> Placed(41, 4),
                     sourceTimeMicroSecs  |-> Placed(45, 2),
                     scaleCode            |-> Placed(47, 1),
                     reserved5            |-> Placed(48, 5) ],
         sent  |-> Placed(1, 52) ] >>

(* Vwap Closing Price Message writes every byte where the model places it, and reads it from there *)
LayoutVwapClosingPriceMessage ==
    \A at \in DOMAIN LaidVwapClosingPriceMessage :
        LET laid == LaidVwapClosingPriceMessage[at]
            read == DecodeVwapClosingPriceMessage(laid.sent)
        IN  /\ EncodeVwapClosingPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> TradeFullInformationMessageCode, body |-> LaidTradeFullInformationMessage[1].value] ],
         sent  |-> <<1, 18, 0, 240>> \o LaidTradeFullInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PriceUpdateMessageCode, body |-> LaidPriceUpdateMessage[1].value] ],
         sent  |-> <<0, 42, 0, 241>> \o LaidPriceUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradePublicationMessageCode, body |-> LaidTradePublicationMessage[1].value] ],
         sent  |-> <<1, 30, 0, 243>> \o LaidTradePublicationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AuctionSummaryMessageCode, body |-> LaidAuctionSummaryMessage[1].value] ],
         sent  |-> <<0, 50, 0, 245>> \o LaidAuctionSummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> VwapClosingPriceMessageCode, body |-> LaidVwapClosingPriceMessage[1].value] ],
         sent  |-> <<0, 54, 0, 247>> \o LaidVwapClosingPriceMessage[1].sent ] >>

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
    LET first ==
            [ packetLength         |-> Placed(1, 2),
              packetType           |-> Placed(3, 2),
              packetSequenceNumber |-> Placed(5, 4),
              sendTime             |-> Placed(9, 4),
              serviceId            |-> Placed(13, 2),
              numberMsgEntries     |-> 16,
              messageBuffer        |-> [tag |-> 16, body |-> LaidMessageBufferZlib[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 14) \o <<16, 16>> \o LaidMessageBufferZlib[1].sent ],
       [ value |-> [first EXCEPT !.numberMsgEntries = 2, !.messageBuffer = [tag |-> 0, body |-> [entries |-> <<LaidMessage[1].value, LaidMessage[2].value>>]]],
         sent  |-> Placed(1, 14) \o <<0, 2>> \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

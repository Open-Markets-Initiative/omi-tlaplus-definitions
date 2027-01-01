------------------- MODULE BmvMarketData_Product17_v1_1 --------------------
(***************************************************************************)
(* Bolsa Mexicana de Valores Bmv Market Data Product 17 v1.1               *)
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
(* Events System Message: 22 bytes                                         *)
(***************************************************************************)

EventsSystemMessage ==
    [ instrumentNumber : Sample(4),
      eventCode        : Sample(1),
      market           : Sample(1),
      sendingTime      : Sample(8),
      endingTime       : Sample(8) ]

EncodeEventsSystemMessage(message) ==
    message.instrumentNumber
        \o message.eventCode
        \o message.market
        \o message.sendingTime
        \o message.endingTime

DecodeEventsSystemMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET eventCode == ReadBytes(instrumentNumber.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    LET market == ReadBytes(eventCode.rest, 1) IN IF ~market.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(market.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET endingTime == ReadBytes(sendingTime.rest, 8) IN IF ~endingTime.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         eventCode        |-> eventCode.value,
         market           |-> market.value,
         sendingTime      |-> sendingTime.value,
         endingTime       |-> endingTime.value ], endingTime.rest)

ZeroEventsSystemMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      eventCode        |-> [i \in 1 .. 1 |-> 0],
      market           |-> [i \in 1 .. 1 |-> 0],
      sendingTime      |-> [i \in 1 .. 8 |-> 0],
      endingTime       |-> [i \in 1 .. 8 |-> 0] ]

(* Events System Message at zero, then each field in turn at the values it is checked at *)
CheckedEventsSystemMessage ==
    { ZeroEventsSystemMessage }
        \cup { [ZeroEventsSystemMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroEventsSystemMessage EXCEPT !.eventCode = one] : one \in Sample(1) }
        \cup { [ZeroEventsSystemMessage EXCEPT !.market = one] : one \in Sample(1) }
        \cup { [ZeroEventsSystemMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroEventsSystemMessage EXCEPT !.endingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Cancellation Message: 8 bytes                                     *)
(***************************************************************************)

TradeCancellationMessage ==
    [ instrumentNumber : Sample(4),
      tradeNumber      : Sample(4) ]

EncodeTradeCancellationMessage(message) ==
    message.instrumentNumber
        \o message.tradeNumber

DecodeTradeCancellationMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(instrumentNumber.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         tradeNumber      |-> tradeNumber.value ], tradeNumber.rest)

ZeroTradeCancellationMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      tradeNumber      |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancellationMessage ==
    { ZeroTradeCancellationMessage }
        \cup { [ZeroTradeCancellationMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Status Changes Message: 5 bytes                                         *)
(***************************************************************************)

StatusChangesMessage ==
    [ instrumentNumber : Sample(4),
      instrumentStatus : Sample(1) ]

EncodeStatusChangesMessage(message) ==
    message.instrumentNumber
        \o message.instrumentStatus

DecodeStatusChangesMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET instrumentStatus == ReadBytes(instrumentNumber.rest, 1) IN IF ~instrumentStatus.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         instrumentStatus |-> instrumentStatus.value ], instrumentStatus.rest)

ZeroStatusChangesMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      instrumentStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Status Changes Message at zero, then each field in turn at the values it is checked at *)
CheckedStatusChangesMessage ==
    { ZeroStatusChangesMessage }
        \cup { [ZeroStatusChangesMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroStatusChangesMessage EXCEPT !.instrumentStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Weighted Average Price Settlement Prices Message: 20 bytes              *)
(***************************************************************************)

WeightedAveragePriceSettlementPricesMessage ==
    [ instrumentNumber     : Sample(4),
      weightedAveragePrice : Sample(8),
      volatility           : Sample(8) ]

EncodeWeightedAveragePriceSettlementPricesMessage(message) ==
    message.instrumentNumber
        \o message.weightedAveragePrice
        \o message.volatility

DecodeWeightedAveragePriceSettlementPricesMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET weightedAveragePrice == ReadBytes(instrumentNumber.rest, 8) IN IF ~weightedAveragePrice.ok THEN Fail ELSE
    LET volatility == ReadBytes(weightedAveragePrice.rest, 8) IN IF ~volatility.ok THEN Fail ELSE
    Ok([ instrumentNumber     |-> instrumentNumber.value,
         weightedAveragePrice |-> weightedAveragePrice.value,
         volatility           |-> volatility.value ], volatility.rest)

ZeroWeightedAveragePriceSettlementPricesMessage ==
    [ instrumentNumber     |-> [i \in 1 .. 4 |-> 0],
      weightedAveragePrice |-> [i \in 1 .. 8 |-> 0],
      volatility           |-> [i \in 1 .. 8 |-> 0] ]

(* Weighted Average Price Settlement Prices Message at zero, then each field in turn at the values it is checked at *)
CheckedWeightedAveragePriceSettlementPricesMessage ==
    { ZeroWeightedAveragePriceSettlementPricesMessage }
        \cup { [ZeroWeightedAveragePriceSettlementPricesMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroWeightedAveragePriceSettlementPricesMessage EXCEPT !.weightedAveragePrice = one] : one \in Sample(8) }
        \cup { [ZeroWeightedAveragePriceSettlementPricesMessage EXCEPT !.volatility = one] : one \in Sample(8) }

(***************************************************************************)
(* Capital Trades Message: 51 bytes                                        *)
(***************************************************************************)

CapitalTradesMessage ==
    [ instrumentNumber : Sample(4),
      tradeTime        : Sample(8),
      volume           : Sample(4),
      price            : Sample(8),
      concertationType : Sample(1),
      tradeNumber      : Sample(4),
      priceSetter      : Sample(1),
      operationType    : Sample(1),
      amount           : Sample(8),
      buy              : Sample(5),
      sell             : Sample(5),
      settlement       : Sample(1),
      auctionIndicator : Sample(1) ]

EncodeCapitalTradesMessage(message) ==
    message.instrumentNumber
        \o message.tradeTime
        \o message.volume
        \o message.price
        \o message.concertationType
        \o message.tradeNumber
        \o message.priceSetter
        \o message.operationType
        \o message.amount
        \o message.buy
        \o message.sell
        \o message.settlement
        \o message.auctionIndicator

DecodeCapitalTradesMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(instrumentNumber.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    LET volume == ReadBytes(tradeTime.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET price == ReadBytes(volume.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET concertationType == ReadBytes(price.rest, 1) IN IF ~concertationType.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(concertationType.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET priceSetter == ReadBytes(tradeNumber.rest, 1) IN IF ~priceSetter.ok THEN Fail ELSE
    LET operationType == ReadBytes(priceSetter.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET amount == ReadBytes(operationType.rest, 8) IN IF ~amount.ok THEN Fail ELSE
    LET buy == ReadBytes(amount.rest, 5) IN IF ~buy.ok THEN Fail ELSE
    LET sell == ReadBytes(buy.rest, 5) IN IF ~sell.ok THEN Fail ELSE
    LET settlement == ReadBytes(sell.rest, 1) IN IF ~settlement.ok THEN Fail ELSE
    LET auctionIndicator == ReadBytes(settlement.rest, 1) IN IF ~auctionIndicator.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         tradeTime        |-> tradeTime.value,
         volume           |-> volume.value,
         price            |-> price.value,
         concertationType |-> concertationType.value,
         tradeNumber      |-> tradeNumber.value,
         priceSetter      |-> priceSetter.value,
         operationType    |-> operationType.value,
         amount           |-> amount.value,
         buy              |-> buy.value,
         sell             |-> sell.value,
         settlement       |-> settlement.value,
         auctionIndicator |-> auctionIndicator.value ], auctionIndicator.rest)

ZeroCapitalTradesMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      tradeTime        |-> [i \in 1 .. 8 |-> 0],
      volume           |-> [i \in 1 .. 4 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      concertationType |-> [i \in 1 .. 1 |-> 0],
      tradeNumber      |-> [i \in 1 .. 4 |-> 0],
      priceSetter      |-> [i \in 1 .. 1 |-> 0],
      operationType    |-> [i \in 1 .. 1 |-> 0],
      amount           |-> [i \in 1 .. 8 |-> 0],
      buy              |-> [i \in 1 .. 5 |-> 0],
      sell             |-> [i \in 1 .. 5 |-> 0],
      settlement       |-> [i \in 1 .. 1 |-> 0],
      auctionIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Capital Trades Message at zero, then each field in turn at the values it is checked at *)
CheckedCapitalTradesMessage ==
    { ZeroCapitalTradesMessage }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.concertationType = one] : one \in Sample(1) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.priceSetter = one] : one \in Sample(1) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.amount = one] : one \in Sample(8) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.buy = one] : one \in Sample(5) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.sell = one] : one \in Sample(5) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.settlement = one] : one \in Sample(1) }
        \cup { [ZeroCapitalTradesMessage EXCEPT !.auctionIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Probable Allocation Price Message: 16 bytes                             *)
(***************************************************************************)

ProbableAllocationPriceMessage ==
    [ instrumentNumber        : Sample(4),
      probableAllocationPrice : Sample(8),
      volume                  : Sample(4) ]

EncodeProbableAllocationPriceMessage(message) ==
    message.instrumentNumber
        \o message.probableAllocationPrice
        \o message.volume

DecodeProbableAllocationPriceMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET probableAllocationPrice == ReadBytes(instrumentNumber.rest, 8) IN IF ~probableAllocationPrice.ok THEN Fail ELSE
    LET volume == ReadBytes(probableAllocationPrice.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ instrumentNumber        |-> instrumentNumber.value,
         probableAllocationPrice |-> probableAllocationPrice.value,
         volume                  |-> volume.value ], volume.rest)

ZeroProbableAllocationPriceMessage ==
    [ instrumentNumber        |-> [i \in 1 .. 4 |-> 0],
      probableAllocationPrice |-> [i \in 1 .. 8 |-> 0],
      volume                  |-> [i \in 1 .. 4 |-> 0] ]

(* Probable Allocation Price Message at zero, then each field in turn at the values it is checked at *)
CheckedProbableAllocationPriceMessage ==
    { ZeroProbableAllocationPriceMessage }
        \cup { [ZeroProbableAllocationPriceMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroProbableAllocationPriceMessage EXCEPT !.probableAllocationPrice = one] : one \in Sample(8) }
        \cup { [ZeroProbableAllocationPriceMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Continuous Auctions Beginning Message: 20 bytes                         *)
(***************************************************************************)

ContinuousAuctionsBeginningMessage ==
    [ instrumentNumber       : Sample(4),
      beginningTimeOfAuction : Sample(8),
      endAuctionTime         : Sample(8) ]

EncodeContinuousAuctionsBeginningMessage(message) ==
    message.instrumentNumber
        \o message.beginningTimeOfAuction
        \o message.endAuctionTime

DecodeContinuousAuctionsBeginningMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET beginningTimeOfAuction == ReadBytes(instrumentNumber.rest, 8) IN IF ~beginningTimeOfAuction.ok THEN Fail ELSE
    LET endAuctionTime == ReadBytes(beginningTimeOfAuction.rest, 8) IN IF ~endAuctionTime.ok THEN Fail ELSE
    Ok([ instrumentNumber       |-> instrumentNumber.value,
         beginningTimeOfAuction |-> beginningTimeOfAuction.value,
         endAuctionTime         |-> endAuctionTime.value ], endAuctionTime.rest)

ZeroContinuousAuctionsBeginningMessage ==
    [ instrumentNumber       |-> [i \in 1 .. 4 |-> 0],
      beginningTimeOfAuction |-> [i \in 1 .. 8 |-> 0],
      endAuctionTime         |-> [i \in 1 .. 8 |-> 0] ]

(* Continuous Auctions Beginning Message at zero, then each field in turn at the values it is checked at *)
CheckedContinuousAuctionsBeginningMessage ==
    { ZeroContinuousAuctionsBeginningMessage }
        \cup { [ZeroContinuousAuctionsBeginningMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroContinuousAuctionsBeginningMessage EXCEPT !.beginningTimeOfAuction = one] : one \in Sample(8) }
        \cup { [ZeroContinuousAuctionsBeginningMessage EXCEPT !.endAuctionTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Middle Price Existing Quotes Message: 5 bytes                           *)
(***************************************************************************)

MiddlePriceExistingQuotesMessage ==
    [ instrumentNumber : Sample(4),
      existingPostures : Sample(1) ]

EncodeMiddlePriceExistingQuotesMessage(message) ==
    message.instrumentNumber
        \o message.existingPostures

DecodeMiddlePriceExistingQuotesMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET existingPostures == ReadBytes(instrumentNumber.rest, 1) IN IF ~existingPostures.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         existingPostures |-> existingPostures.value ], existingPostures.rest)

ZeroMiddlePriceExistingQuotesMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      existingPostures |-> [i \in 1 .. 1 |-> 0] ]

(* Middle Price Existing Quotes Message at zero, then each field in turn at the values it is checked at *)
CheckedMiddlePriceExistingQuotesMessage ==
    { ZeroMiddlePriceExistingQuotesMessage }
        \cup { [ZeroMiddlePriceExistingQuotesMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroMiddlePriceExistingQuotesMessage EXCEPT !.existingPostures = one] : one \in Sample(1) }

(***************************************************************************)
(* Registry Operations Message: 61 bytes                                   *)
(***************************************************************************)

RegistryOperationsMessage ==
    [ instrumentNumber : Sample(4),
      offerType        : Sample(1),
      income           : Sample(1),
      valueType        : Sample(4),
      issuer           : Sample(7),
      series           : Sample(6),
      maximumVolume    : Sample(8),
      registeredVolume : Sample(8),
      priceRate        : Sample(8),
      settlementDate   : Sample(8),
      firm             : Sample(5),
      movement         : Sample(1) ]

EncodeRegistryOperationsMessage(message) ==
    message.instrumentNumber
        \o message.offerType
        \o message.income
        \o message.valueType
        \o message.issuer
        \o message.series
        \o message.maximumVolume
        \o message.registeredVolume
        \o message.priceRate
        \o message.settlementDate
        \o message.firm
        \o message.movement

DecodeRegistryOperationsMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET offerType == ReadBytes(instrumentNumber.rest, 1) IN IF ~offerType.ok THEN Fail ELSE
    LET income == ReadBytes(offerType.rest, 1) IN IF ~income.ok THEN Fail ELSE
    LET valueType == ReadBytes(income.rest, 4) IN IF ~valueType.ok THEN Fail ELSE
    LET issuer == ReadBytes(valueType.rest, 7) IN IF ~issuer.ok THEN Fail ELSE
    LET series == ReadBytes(issuer.rest, 6) IN IF ~series.ok THEN Fail ELSE
    LET maximumVolume == ReadBytes(series.rest, 8) IN IF ~maximumVolume.ok THEN Fail ELSE
    LET registeredVolume == ReadBytes(maximumVolume.rest, 8) IN IF ~registeredVolume.ok THEN Fail ELSE
    LET priceRate == ReadBytes(registeredVolume.rest, 8) IN IF ~priceRate.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(priceRate.rest, 8) IN IF ~settlementDate.ok THEN Fail ELSE
    LET firm == ReadBytes(settlementDate.rest, 5) IN IF ~firm.ok THEN Fail ELSE
    LET movement == ReadBytes(firm.rest, 1) IN IF ~movement.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         offerType        |-> offerType.value,
         income           |-> income.value,
         valueType        |-> valueType.value,
         issuer           |-> issuer.value,
         series           |-> series.value,
         maximumVolume    |-> maximumVolume.value,
         registeredVolume |-> registeredVolume.value,
         priceRate        |-> priceRate.value,
         settlementDate   |-> settlementDate.value,
         firm             |-> firm.value,
         movement         |-> movement.value ], movement.rest)

ZeroRegistryOperationsMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      offerType        |-> [i \in 1 .. 1 |-> 0],
      income           |-> [i \in 1 .. 1 |-> 0],
      valueType        |-> [i \in 1 .. 4 |-> 0],
      issuer           |-> [i \in 1 .. 7 |-> 0],
      series           |-> [i \in 1 .. 6 |-> 0],
      maximumVolume    |-> [i \in 1 .. 8 |-> 0],
      registeredVolume |-> [i \in 1 .. 8 |-> 0],
      priceRate        |-> [i \in 1 .. 8 |-> 0],
      settlementDate   |-> [i \in 1 .. 8 |-> 0],
      firm             |-> [i \in 1 .. 5 |-> 0],
      movement         |-> [i \in 1 .. 1 |-> 0] ]

(* Registry Operations Message at zero, then each field in turn at the values it is checked at *)
CheckedRegistryOperationsMessage ==
    { ZeroRegistryOperationsMessage }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.offerType = one] : one \in Sample(1) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.income = one] : one \in Sample(1) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.valueType = one] : one \in Sample(4) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.issuer = one] : one \in Sample(7) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.series = one] : one \in Sample(6) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.maximumVolume = one] : one \in Sample(8) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.registeredVolume = one] : one \in Sample(8) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.priceRate = one] : one \in Sample(8) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.settlementDate = one] : one \in Sample(8) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.firm = one] : one \in Sample(5) }
        \cup { [ZeroRegistryOperationsMessage EXCEPT !.movement = one] : one \in Sample(1) }

(***************************************************************************)
(* Mutual Fund Trades Message: 52 bytes                                    *)
(***************************************************************************)

MutualFundTradesMessage ==
    [ instrumentNumber          : Sample(4),
      tradeDate                 : Sample(8),
      price                     : Sample(8),
      bookValue                 : Sample(8),
      numberOfSalesTransactions : Sample(4),
      salesVolume               : Sample(8),
      numberOfBuyTransactions   : Sample(4),
      buyVolume                 : Sample(8) ]

EncodeMutualFundTradesMessage(message) ==
    message.instrumentNumber
        \o message.tradeDate
        \o message.price
        \o message.bookValue
        \o message.numberOfSalesTransactions
        \o message.salesVolume
        \o message.numberOfBuyTransactions
        \o message.buyVolume

DecodeMutualFundTradesMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(instrumentNumber.rest, 8) IN IF ~tradeDate.ok THEN Fail ELSE
    LET price == ReadBytes(tradeDate.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET bookValue == ReadBytes(price.rest, 8) IN IF ~bookValue.ok THEN Fail ELSE
    LET numberOfSalesTransactions == ReadBytes(bookValue.rest, 4) IN IF ~numberOfSalesTransactions.ok THEN Fail ELSE
    LET salesVolume == ReadBytes(numberOfSalesTransactions.rest, 8) IN IF ~salesVolume.ok THEN Fail ELSE
    LET numberOfBuyTransactions == ReadBytes(salesVolume.rest, 4) IN IF ~numberOfBuyTransactions.ok THEN Fail ELSE
    LET buyVolume == ReadBytes(numberOfBuyTransactions.rest, 8) IN IF ~buyVolume.ok THEN Fail ELSE
    Ok([ instrumentNumber          |-> instrumentNumber.value,
         tradeDate                 |-> tradeDate.value,
         price                     |-> price.value,
         bookValue                 |-> bookValue.value,
         numberOfSalesTransactions |-> numberOfSalesTransactions.value,
         salesVolume               |-> salesVolume.value,
         numberOfBuyTransactions   |-> numberOfBuyTransactions.value,
         buyVolume                 |-> buyVolume.value ], buyVolume.rest)

ZeroMutualFundTradesMessage ==
    [ instrumentNumber          |-> [i \in 1 .. 4 |-> 0],
      tradeDate                 |-> [i \in 1 .. 8 |-> 0],
      price                     |-> [i \in 1 .. 8 |-> 0],
      bookValue                 |-> [i \in 1 .. 8 |-> 0],
      numberOfSalesTransactions |-> [i \in 1 .. 4 |-> 0],
      salesVolume               |-> [i \in 1 .. 8 |-> 0],
      numberOfBuyTransactions   |-> [i \in 1 .. 4 |-> 0],
      buyVolume                 |-> [i \in 1 .. 8 |-> 0] ]

(* Mutual Fund Trades Message at zero, then each field in turn at the values it is checked at *)
CheckedMutualFundTradesMessage ==
    { ZeroMutualFundTradesMessage }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.tradeDate = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.bookValue = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.numberOfSalesTransactions = one] : one \in Sample(4) }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.salesVolume = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.numberOfBuyTransactions = one] : one \in Sample(4) }
        \cup { [ZeroMutualFundTradesMessage EXCEPT !.buyVolume = one] : one \in Sample(8) }

(***************************************************************************)
(* Best Offer Message: 18 bytes                                            *)
(***************************************************************************)

BestOfferMessage ==
    [ instrumentNumber : Sample(4),
      volume           : Sample(4),
      priceRate        : Sample(8),
      offerDirection   : Sample(1),
      operationType    : Sample(1) ]

EncodeBestOfferMessage(message) ==
    message.instrumentNumber
        \o message.volume
        \o message.priceRate
        \o message.offerDirection
        \o message.operationType

DecodeBestOfferMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET volume == ReadBytes(instrumentNumber.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET priceRate == ReadBytes(volume.rest, 8) IN IF ~priceRate.ok THEN Fail ELSE
    LET offerDirection == ReadBytes(priceRate.rest, 1) IN IF ~offerDirection.ok THEN Fail ELSE
    LET operationType == ReadBytes(offerDirection.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         volume           |-> volume.value,
         priceRate        |-> priceRate.value,
         offerDirection   |-> offerDirection.value,
         operationType    |-> operationType.value ], operationType.rest)

ZeroBestOfferMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      volume           |-> [i \in 1 .. 4 |-> 0],
      priceRate        |-> [i \in 1 .. 8 |-> 0],
      offerDirection   |-> [i \in 1 .. 1 |-> 0],
      operationType    |-> [i \in 1 .. 1 |-> 0] ]

(* Best Offer Message at zero, then each field in turn at the values it is checked at *)
CheckedBestOfferMessage ==
    { ZeroBestOfferMessage }
        \cup { [ZeroBestOfferMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroBestOfferMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroBestOfferMessage EXCEPT !.priceRate = one] : one \in Sample(8) }
        \cup { [ZeroBestOfferMessage EXCEPT !.offerDirection = one] : one \in Sample(1) }
        \cup { [ZeroBestOfferMessage EXCEPT !.operationType = one] : one \in Sample(1) }

(***************************************************************************)
(* Public Offerings Message: 66 bytes                                      *)
(***************************************************************************)

PublicOfferingsMessage ==
    [ instrumentNumber    : Sample(4),
      number              : Sample(4),
      volumeLong          : Sample(8),
      discountRateOrPrice : Sample(8),
      rateOfReturn        : Sample(4),
      termDays            : Sample(2),
      currencyType        : Sample(1),
      settlement          : Sample(1),
      buy                 : Sample(5),
      sell                : Sample(5),
      placementDate       : Sample(8),
      issueDate           : Sample(8),
      maturityDate        : Sample(8) ]

EncodePublicOfferingsMessage(message) ==
    message.instrumentNumber
        \o message.number
        \o message.volumeLong
        \o message.discountRateOrPrice
        \o message.rateOfReturn
        \o message.termDays
        \o message.currencyType
        \o message.settlement
        \o message.buy
        \o message.sell
        \o message.placementDate
        \o message.issueDate
        \o message.maturityDate

DecodePublicOfferingsMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET number == ReadBytes(instrumentNumber.rest, 4) IN IF ~number.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(number.rest, 8) IN IF ~volumeLong.ok THEN Fail ELSE
    LET discountRateOrPrice == ReadBytes(volumeLong.rest, 8) IN IF ~discountRateOrPrice.ok THEN Fail ELSE
    LET rateOfReturn == ReadBytes(discountRateOrPrice.rest, 4) IN IF ~rateOfReturn.ok THEN Fail ELSE
    LET termDays == ReadBytes(rateOfReturn.rest, 2) IN IF ~termDays.ok THEN Fail ELSE
    LET currencyType == ReadBytes(termDays.rest, 1) IN IF ~currencyType.ok THEN Fail ELSE
    LET settlement == ReadBytes(currencyType.rest, 1) IN IF ~settlement.ok THEN Fail ELSE
    LET buy == ReadBytes(settlement.rest, 5) IN IF ~buy.ok THEN Fail ELSE
    LET sell == ReadBytes(buy.rest, 5) IN IF ~sell.ok THEN Fail ELSE
    LET placementDate == ReadBytes(sell.rest, 8) IN IF ~placementDate.ok THEN Fail ELSE
    LET issueDate == ReadBytes(placementDate.rest, 8) IN IF ~issueDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(issueDate.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    Ok([ instrumentNumber    |-> instrumentNumber.value,
         number              |-> number.value,
         volumeLong          |-> volumeLong.value,
         discountRateOrPrice |-> discountRateOrPrice.value,
         rateOfReturn        |-> rateOfReturn.value,
         termDays            |-> termDays.value,
         currencyType        |-> currencyType.value,
         settlement          |-> settlement.value,
         buy                 |-> buy.value,
         sell                |-> sell.value,
         placementDate       |-> placementDate.value,
         issueDate           |-> issueDate.value,
         maturityDate        |-> maturityDate.value ], maturityDate.rest)

ZeroPublicOfferingsMessage ==
    [ instrumentNumber    |-> [i \in 1 .. 4 |-> 0],
      number              |-> [i \in 1 .. 4 |-> 0],
      volumeLong          |-> [i \in 1 .. 8 |-> 0],
      discountRateOrPrice |-> [i \in 1 .. 8 |-> 0],
      rateOfReturn        |-> [i \in 1 .. 4 |-> 0],
      termDays            |-> [i \in 1 .. 2 |-> 0],
      currencyType        |-> [i \in 1 .. 1 |-> 0],
      settlement          |-> [i \in 1 .. 1 |-> 0],
      buy                 |-> [i \in 1 .. 5 |-> 0],
      sell                |-> [i \in 1 .. 5 |-> 0],
      placementDate       |-> [i \in 1 .. 8 |-> 0],
      issueDate           |-> [i \in 1 .. 8 |-> 0],
      maturityDate        |-> [i \in 1 .. 8 |-> 0] ]

(* Public Offerings Message at zero, then each field in turn at the values it is checked at *)
CheckedPublicOfferingsMessage ==
    { ZeroPublicOfferingsMessage }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.number = one] : one \in Sample(4) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.volumeLong = one] : one \in Sample(8) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.discountRateOrPrice = one] : one \in Sample(8) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.rateOfReturn = one] : one \in Sample(4) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.termDays = one] : one \in Sample(2) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.currencyType = one] : one \in Sample(1) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.settlement = one] : one \in Sample(1) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.buy = one] : one \in Sample(5) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.sell = one] : one \in Sample(5) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.placementDate = one] : one \in Sample(8) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.issueDate = one] : one \in Sample(8) }
        \cup { [ZeroPublicOfferingsMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

EventsSystemMessageCode == 83  \* 0x53
TradeCancellationMessageCode == 72  \* 0x48
StatusChangesMessageCode == 52  \* 0x34
WeightedAveragePriceSettlementPricesMessageCode == 77  \* 0x4d
CapitalTradesMessageCode == 80  \* 0x50
ProbableAllocationPriceMessageCode == 50  \* 0x32
ContinuousAuctionsBeginningMessageCode == 51  \* 0x33
MiddlePriceExistingQuotesMessageCode == 53  \* 0x35
RegistryOperationsMessageCode == 90  \* 0x5a
MutualFundTradesMessageCode == 89  \* 0x59
BestOfferMessageCode == 79  \* 0x4f
PublicOfferingsMessageCode == 66  \* 0x42

Payload ==
    [ tag : {EventsSystemMessageCode}, body : EventsSystemMessage ]
        \cup [ tag : {TradeCancellationMessageCode}, body : TradeCancellationMessage ]
        \cup [ tag : {StatusChangesMessageCode}, body : StatusChangesMessage ]
        \cup [ tag : {WeightedAveragePriceSettlementPricesMessageCode}, body : WeightedAveragePriceSettlementPricesMessage ]
        \cup [ tag : {CapitalTradesMessageCode}, body : CapitalTradesMessage ]
        \cup [ tag : {ProbableAllocationPriceMessageCode}, body : ProbableAllocationPriceMessage ]
        \cup [ tag : {ContinuousAuctionsBeginningMessageCode}, body : ContinuousAuctionsBeginningMessage ]
        \cup [ tag : {MiddlePriceExistingQuotesMessageCode}, body : MiddlePriceExistingQuotesMessage ]
        \cup [ tag : {RegistryOperationsMessageCode}, body : RegistryOperationsMessage ]
        \cup [ tag : {MutualFundTradesMessageCode}, body : MutualFundTradesMessage ]
        \cup [ tag : {BestOfferMessageCode}, body : BestOfferMessage ]
        \cup [ tag : {PublicOfferingsMessageCode}, body : PublicOfferingsMessage ]

EncodePayload(message) ==
    CASE message.tag = EventsSystemMessageCode -> EncodeEventsSystemMessage(message.body)
      [] message.tag = TradeCancellationMessageCode -> EncodeTradeCancellationMessage(message.body)
      [] message.tag = StatusChangesMessageCode -> EncodeStatusChangesMessage(message.body)
      [] message.tag = WeightedAveragePriceSettlementPricesMessageCode -> EncodeWeightedAveragePriceSettlementPricesMessage(message.body)
      [] message.tag = CapitalTradesMessageCode -> EncodeCapitalTradesMessage(message.body)
      [] message.tag = ProbableAllocationPriceMessageCode -> EncodeProbableAllocationPriceMessage(message.body)
      [] message.tag = ContinuousAuctionsBeginningMessageCode -> EncodeContinuousAuctionsBeginningMessage(message.body)
      [] message.tag = MiddlePriceExistingQuotesMessageCode -> EncodeMiddlePriceExistingQuotesMessage(message.body)
      [] message.tag = RegistryOperationsMessageCode -> EncodeRegistryOperationsMessage(message.body)
      [] message.tag = MutualFundTradesMessageCode -> EncodeMutualFundTradesMessage(message.body)
      [] message.tag = BestOfferMessageCode -> EncodeBestOfferMessage(message.body)
      [] message.tag = PublicOfferingsMessageCode -> EncodePublicOfferingsMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = EventsSystemMessageCode -> DecodeEventsSystemMessage(bytes)
              [] tag = TradeCancellationMessageCode -> DecodeTradeCancellationMessage(bytes)
              [] tag = StatusChangesMessageCode -> DecodeStatusChangesMessage(bytes)
              [] tag = WeightedAveragePriceSettlementPricesMessageCode -> DecodeWeightedAveragePriceSettlementPricesMessage(bytes)
              [] tag = CapitalTradesMessageCode -> DecodeCapitalTradesMessage(bytes)
              [] tag = ProbableAllocationPriceMessageCode -> DecodeProbableAllocationPriceMessage(bytes)
              [] tag = ContinuousAuctionsBeginningMessageCode -> DecodeContinuousAuctionsBeginningMessage(bytes)
              [] tag = MiddlePriceExistingQuotesMessageCode -> DecodeMiddlePriceExistingQuotesMessage(bytes)
              [] tag = RegistryOperationsMessageCode -> DecodeRegistryOperationsMessage(bytes)
              [] tag = MutualFundTradesMessageCode -> DecodeMutualFundTradesMessage(bytes)
              [] tag = BestOfferMessageCode -> DecodeBestOfferMessage(bytes)
              [] tag = PublicOfferingsMessageCode -> DecodePublicOfferingsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> EventsSystemMessageCode, body |-> ZeroEventsSystemMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> EventsSystemMessageCode, body |-> one] : one \in CheckedEventsSystemMessage }
        \cup { [tag |-> TradeCancellationMessageCode, body |-> one] : one \in CheckedTradeCancellationMessage }
        \cup { [tag |-> StatusChangesMessageCode, body |-> one] : one \in CheckedStatusChangesMessage }
        \cup { [tag |-> WeightedAveragePriceSettlementPricesMessageCode, body |-> one] : one \in CheckedWeightedAveragePriceSettlementPricesMessage }
        \cup { [tag |-> CapitalTradesMessageCode, body |-> one] : one \in CheckedCapitalTradesMessage }
        \cup { [tag |-> ProbableAllocationPriceMessageCode, body |-> one] : one \in CheckedProbableAllocationPriceMessage }
        \cup { [tag |-> ContinuousAuctionsBeginningMessageCode, body |-> one] : one \in CheckedContinuousAuctionsBeginningMessage }
        \cup { [tag |-> MiddlePriceExistingQuotesMessageCode, body |-> one] : one \in CheckedMiddlePriceExistingQuotesMessage }
        \cup { [tag |-> RegistryOperationsMessageCode, body |-> one] : one \in CheckedRegistryOperationsMessage }
        \cup { [tag |-> MutualFundTradesMessageCode, body |-> one] : one \in CheckedMutualFundTradesMessage }
        \cup { [tag |-> BestOfferMessageCode, body |-> one] : one \in CheckedBestOfferMessage }
        \cup { [tag |-> PublicOfferingsMessageCode, body |-> one] : one \in CheckedPublicOfferingsMessage }

(***************************************************************************)
(* Message Block, framed by Message Length                                 *)
(***************************************************************************)

MessageBlock ==
    [ payload : Payload ]

EncodeMessageBlockBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessageBlock(message) ==
    LET body == EncodeMessageBlockBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBlockBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessageBlock(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBlockBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessageBlock ==
    [ payload |-> ZeroPayload ]

(* Message Block at zero, then each field in turn at the values it is checked at *)
CheckedMessageBlock ==
    { ZeroMessageBlock }
        \cup { [ZeroMessageBlock EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Message Block, written one after another *)
RECURSIVE EncodeMessageBlockList(_)
EncodeMessageBlockList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessageBlock(Head(messages)) \o EncodeMessageBlockList(Tail(messages))

(* As many Message Block as the field that counts them says *)
RECURSIVE ReadMessageBlockList(_, _)
ReadMessageBlockList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMessageBlock(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageBlockList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message Block of each kind, for the lists that carry them *)
OneMessageBlock ==
    { [ZeroMessageBlock EXCEPT !.payload = [tag |-> EventsSystemMessageCode, body |-> ZeroEventsSystemMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> TradeCancellationMessageCode, body |-> ZeroTradeCancellationMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> StatusChangesMessageCode, body |-> ZeroStatusChangesMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> WeightedAveragePriceSettlementPricesMessageCode, body |-> ZeroWeightedAveragePriceSettlementPricesMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> CapitalTradesMessageCode, body |-> ZeroCapitalTradesMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ProbableAllocationPriceMessageCode, body |-> ZeroProbableAllocationPriceMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ContinuousAuctionsBeginningMessageCode, body |-> ZeroContinuousAuctionsBeginningMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> MiddlePriceExistingQuotesMessageCode, body |-> ZeroMiddlePriceExistingQuotesMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> RegistryOperationsMessageCode, body |-> ZeroRegistryOperationsMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> MutualFundTradesMessageCode, body |-> ZeroMutualFundTradesMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> BestOfferMessageCode, body |-> ZeroBestOfferMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> PublicOfferingsMessageCode, body |-> ZeroPublicOfferingsMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ length          : Sample(2),
      marketDataGroup : Sample(1),
      session         : Sample(1),
      sequenceNumber  : Sample(4),
      datetime        : Sample(8),
      messageBlock    : SampleLists(OneMessageBlock) ]

EncodePacket(message) ==
    message.length
        \o EncodeUIntBE(Len(message.messageBlock), 1)
        \o message.marketDataGroup
        \o message.session
        \o message.sequenceNumber
        \o message.datetime
        \o EncodeMessageBlockList(message.messageBlock)

DecodePacket(bytes) ==
    LET length == ReadBytes(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET totalMessages == ReadUIntBE(length.rest, 1) IN IF ~totalMessages.ok THEN Fail ELSE
    LET marketDataGroup == ReadBytes(totalMessages.rest, 1) IN IF ~marketDataGroup.ok THEN Fail ELSE
    LET session == ReadBytes(marketDataGroup.rest, 1) IN IF ~session.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(session.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET datetime == ReadBytes(sequenceNumber.rest, 8) IN IF ~datetime.ok THEN Fail ELSE
    LET messageBlock == ReadMessageBlockList(datetime.rest, totalMessages.value) IN IF ~messageBlock.ok THEN Fail ELSE
    Ok([ length          |-> length.value,
         marketDataGroup |-> marketDataGroup.value,
         session         |-> session.value,
         sequenceNumber  |-> sequenceNumber.value,
         datetime        |-> datetime.value,
         messageBlock    |-> messageBlock.value ], messageBlock.rest)

ZeroPacket ==
    [ length          |-> [i \in 1 .. 2 |-> 0],
      marketDataGroup |-> [i \in 1 .. 1 |-> 0],
      session         |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber  |-> [i \in 1 .. 4 |-> 0],
      datetime        |-> [i \in 1 .. 8 |-> 0],
      messageBlock    |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.length = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.marketDataGroup = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.datetime = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.messageBlock = one] : one \in SampleLists(OneMessageBlock) }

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

(* Every Events System Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsSystemMessage ==
    \A message \in CheckedEventsSystemMessage :
        LET read == DecodeEventsSystemMessage(EncodeEventsSystemMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancellationMessage ==
    \A message \in CheckedTradeCancellationMessage :
        LET read == DecodeTradeCancellationMessage(EncodeTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Status Changes Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatusChangesMessage ==
    \A message \in CheckedStatusChangesMessage :
        LET read == DecodeStatusChangesMessage(EncodeStatusChangesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Weighted Average Price Settlement Prices Message decodes back to what was encoded, and leaves nothing over *)
RoundTripWeightedAveragePriceSettlementPricesMessage ==
    \A message \in CheckedWeightedAveragePriceSettlementPricesMessage :
        LET read == DecodeWeightedAveragePriceSettlementPricesMessage(EncodeWeightedAveragePriceSettlementPricesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Capital Trades Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCapitalTradesMessage ==
    \A message \in CheckedCapitalTradesMessage :
        LET read == DecodeCapitalTradesMessage(EncodeCapitalTradesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Probable Allocation Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripProbableAllocationPriceMessage ==
    \A message \in CheckedProbableAllocationPriceMessage :
        LET read == DecodeProbableAllocationPriceMessage(EncodeProbableAllocationPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Continuous Auctions Beginning Message decodes back to what was encoded, and leaves nothing over *)
RoundTripContinuousAuctionsBeginningMessage ==
    \A message \in CheckedContinuousAuctionsBeginningMessage :
        LET read == DecodeContinuousAuctionsBeginningMessage(EncodeContinuousAuctionsBeginningMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Middle Price Existing Quotes Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMiddlePriceExistingQuotesMessage ==
    \A message \in CheckedMiddlePriceExistingQuotesMessage :
        LET read == DecodeMiddlePriceExistingQuotesMessage(EncodeMiddlePriceExistingQuotesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Registry Operations Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRegistryOperationsMessage ==
    \A message \in CheckedRegistryOperationsMessage :
        LET read == DecodeRegistryOperationsMessage(EncodeRegistryOperationsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mutual Fund Trades Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMutualFundTradesMessage ==
    \A message \in CheckedMutualFundTradesMessage :
        LET read == DecodeMutualFundTradesMessage(EncodeMutualFundTradesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Offer Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestOfferMessage ==
    \A message \in CheckedBestOfferMessage :
        LET read == DecodeBestOfferMessage(EncodeBestOfferMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Public Offerings Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPublicOfferingsMessage ==
    \A message \in CheckedPublicOfferingsMessage :
        LET read == DecodePublicOfferingsMessage(EncodePublicOfferingsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Block decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageBlock ==
    \A message \in CheckedMessageBlock :
        LET read == DecodeMessageBlock(EncodeMessageBlock(message))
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
FramesMessageBlock ==
    \A message \in CheckedMessageBlock :
        LET bytes == EncodeMessageBlock(message)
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

(* Events System Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsSystemMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     eventCode        |-> Placed(5, 1),
                     market           |-> Placed(6, 1),
                     sendingTime      |-> Placed(7, 8),
                     endingTime       |-> Placed(15, 8) ],
         sent  |-> Placed(1, 22) ] >>

(* Events System Message writes every byte where the model places it, and reads it from there *)
LayoutEventsSystemMessage ==
    \A at \in DOMAIN LaidEventsSystemMessage :
        LET laid == LaidEventsSystemMessage[at]
            read == DecodeEventsSystemMessage(laid.sent)
        IN  /\ EncodeEventsSystemMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancellationMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     tradeNumber      |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancellationMessage ==
    \A at \in DOMAIN LaidTradeCancellationMessage :
        LET laid == LaidTradeCancellationMessage[at]
            read == DecodeTradeCancellationMessage(laid.sent)
        IN  /\ EncodeTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Status Changes Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStatusChangesMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     instrumentStatus |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Status Changes Message writes every byte where the model places it, and reads it from there *)
LayoutStatusChangesMessage ==
    \A at \in DOMAIN LaidStatusChangesMessage :
        LET laid == LaidStatusChangesMessage[at]
            read == DecodeStatusChangesMessage(laid.sent)
        IN  /\ EncodeStatusChangesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Weighted Average Price Settlement Prices Message laid out: what each field holds, and the bytes the model sends it as *)
LaidWeightedAveragePriceSettlementPricesMessage ==
    << [ value |-> [ instrumentNumber     |-> Placed(1, 4),
                     weightedAveragePrice |-> Placed(5, 8),
                     volatility           |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Weighted Average Price Settlement Prices Message writes every byte where the model places it, and reads it from there *)
LayoutWeightedAveragePriceSettlementPricesMessage ==
    \A at \in DOMAIN LaidWeightedAveragePriceSettlementPricesMessage :
        LET laid == LaidWeightedAveragePriceSettlementPricesMessage[at]
            read == DecodeWeightedAveragePriceSettlementPricesMessage(laid.sent)
        IN  /\ EncodeWeightedAveragePriceSettlementPricesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Capital Trades Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCapitalTradesMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     tradeTime        |-> Placed(5, 8),
                     volume           |-> Placed(13, 4),
                     price            |-> Placed(17, 8),
                     concertationType |-> Placed(25, 1),
                     tradeNumber      |-> Placed(26, 4),
                     priceSetter      |-> Placed(30, 1),
                     operationType    |-> Placed(31, 1),
                     amount           |-> Placed(32, 8),
                     buy              |-> Placed(40, 5),
                     sell             |-> Placed(45, 5),
                     settlement       |-> Placed(50, 1),
                     auctionIndicator |-> Placed(51, 1) ],
         sent  |-> Placed(1, 51) ] >>

(* Capital Trades Message writes every byte where the model places it, and reads it from there *)
LayoutCapitalTradesMessage ==
    \A at \in DOMAIN LaidCapitalTradesMessage :
        LET laid == LaidCapitalTradesMessage[at]
            read == DecodeCapitalTradesMessage(laid.sent)
        IN  /\ EncodeCapitalTradesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Probable Allocation Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidProbableAllocationPriceMessage ==
    << [ value |-> [ instrumentNumber        |-> Placed(1, 4),
                     probableAllocationPrice |-> Placed(5, 8),
                     volume                  |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Probable Allocation Price Message writes every byte where the model places it, and reads it from there *)
LayoutProbableAllocationPriceMessage ==
    \A at \in DOMAIN LaidProbableAllocationPriceMessage :
        LET laid == LaidProbableAllocationPriceMessage[at]
            read == DecodeProbableAllocationPriceMessage(laid.sent)
        IN  /\ EncodeProbableAllocationPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Continuous Auctions Beginning Message laid out: what each field holds, and the bytes the model sends it as *)
LaidContinuousAuctionsBeginningMessage ==
    << [ value |-> [ instrumentNumber       |-> Placed(1, 4),
                     beginningTimeOfAuction |-> Placed(5, 8),
                     endAuctionTime         |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Continuous Auctions Beginning Message writes every byte where the model places it, and reads it from there *)
LayoutContinuousAuctionsBeginningMessage ==
    \A at \in DOMAIN LaidContinuousAuctionsBeginningMessage :
        LET laid == LaidContinuousAuctionsBeginningMessage[at]
            read == DecodeContinuousAuctionsBeginningMessage(laid.sent)
        IN  /\ EncodeContinuousAuctionsBeginningMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Middle Price Existing Quotes Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMiddlePriceExistingQuotesMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     existingPostures |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Middle Price Existing Quotes Message writes every byte where the model places it, and reads it from there *)
LayoutMiddlePriceExistingQuotesMessage ==
    \A at \in DOMAIN LaidMiddlePriceExistingQuotesMessage :
        LET laid == LaidMiddlePriceExistingQuotesMessage[at]
            read == DecodeMiddlePriceExistingQuotesMessage(laid.sent)
        IN  /\ EncodeMiddlePriceExistingQuotesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Registry Operations Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegistryOperationsMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     offerType        |-> Placed(5, 1),
                     income           |-> Placed(6, 1),
                     valueType        |-> Placed(7, 4),
                     issuer           |-> Placed(11, 7),
                     series           |-> Placed(18, 6),
                     maximumVolume    |-> Placed(24, 8),
                     registeredVolume |-> Placed(32, 8),
                     priceRate        |-> Placed(40, 8),
                     settlementDate   |-> Placed(48, 8),
                     firm             |-> Placed(56, 5),
                     movement         |-> Placed(61, 1) ],
         sent  |-> Placed(1, 61) ] >>

(* Registry Operations Message writes every byte where the model places it, and reads it from there *)
LayoutRegistryOperationsMessage ==
    \A at \in DOMAIN LaidRegistryOperationsMessage :
        LET laid == LaidRegistryOperationsMessage[at]
            read == DecodeRegistryOperationsMessage(laid.sent)
        IN  /\ EncodeRegistryOperationsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mutual Fund Trades Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMutualFundTradesMessage ==
    << [ value |-> [ instrumentNumber          |-> Placed(1, 4),
                     tradeDate                 |-> Placed(5, 8),
                     price                     |-> Placed(13, 8),
                     bookValue                 |-> Placed(21, 8),
                     numberOfSalesTransactions |-> Placed(29, 4),
                     salesVolume               |-> Placed(33, 8),
                     numberOfBuyTransactions   |-> Placed(41, 4),
                     buyVolume                 |-> Placed(45, 8) ],
         sent  |-> Placed(1, 52) ] >>

(* Mutual Fund Trades Message writes every byte where the model places it, and reads it from there *)
LayoutMutualFundTradesMessage ==
    \A at \in DOMAIN LaidMutualFundTradesMessage :
        LET laid == LaidMutualFundTradesMessage[at]
            read == DecodeMutualFundTradesMessage(laid.sent)
        IN  /\ EncodeMutualFundTradesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Offer Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestOfferMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     volume           |-> Placed(5, 4),
                     priceRate        |-> Placed(9, 8),
                     offerDirection   |-> Placed(17, 1),
                     operationType    |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Best Offer Message writes every byte where the model places it, and reads it from there *)
LayoutBestOfferMessage ==
    \A at \in DOMAIN LaidBestOfferMessage :
        LET laid == LaidBestOfferMessage[at]
            read == DecodeBestOfferMessage(laid.sent)
        IN  /\ EncodeBestOfferMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Public Offerings Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPublicOfferingsMessage ==
    << [ value |-> [ instrumentNumber    |-> Placed(1, 4),
                     number              |-> Placed(5, 4),
                     volumeLong          |-> Placed(9, 8),
                     discountRateOrPrice |-> Placed(17, 8),
                     rateOfReturn        |-> Placed(25, 4),
                     termDays            |-> Placed(29, 2),
                     currencyType        |-> Placed(31, 1),
                     settlement          |-> Placed(32, 1),
                     buy                 |-> Placed(33, 5),
                     sell                |-> Placed(38, 5),
                     placementDate       |-> Placed(43, 8),
                     issueDate           |-> Placed(51, 8),
                     maturityDate        |-> Placed(59, 8) ],
         sent  |-> Placed(1, 66) ] >>

(* Public Offerings Message writes every byte where the model places it, and reads it from there *)
LayoutPublicOfferingsMessage ==
    \A at \in DOMAIN LaidPublicOfferingsMessage :
        LET laid == LaidPublicOfferingsMessage[at]
            read == DecodePublicOfferingsMessage(laid.sent)
        IN  /\ EncodePublicOfferingsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Block laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageBlock ==
    << [ value |-> [ payload |-> [tag |-> EventsSystemMessageCode, body |-> LaidEventsSystemMessage[1].value] ],
         sent  |-> <<0, 23, 83>> \o LaidEventsSystemMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeCancellationMessageCode, body |-> LaidTradeCancellationMessage[1].value] ],
         sent  |-> <<0, 9, 72>> \o LaidTradeCancellationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StatusChangesMessageCode, body |-> LaidStatusChangesMessage[1].value] ],
         sent  |-> <<0, 6, 52>> \o LaidStatusChangesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> WeightedAveragePriceSettlementPricesMessageCode, body |-> LaidWeightedAveragePriceSettlementPricesMessage[1].value] ],
         sent  |-> <<0, 21, 77>> \o LaidWeightedAveragePriceSettlementPricesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CapitalTradesMessageCode, body |-> LaidCapitalTradesMessage[1].value] ],
         sent  |-> <<0, 52, 80>> \o LaidCapitalTradesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProbableAllocationPriceMessageCode, body |-> LaidProbableAllocationPriceMessage[1].value] ],
         sent  |-> <<0, 17, 50>> \o LaidProbableAllocationPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ContinuousAuctionsBeginningMessageCode, body |-> LaidContinuousAuctionsBeginningMessage[1].value] ],
         sent  |-> <<0, 21, 51>> \o LaidContinuousAuctionsBeginningMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MiddlePriceExistingQuotesMessageCode, body |-> LaidMiddlePriceExistingQuotesMessage[1].value] ],
         sent  |-> <<0, 6, 53>> \o LaidMiddlePriceExistingQuotesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RegistryOperationsMessageCode, body |-> LaidRegistryOperationsMessage[1].value] ],
         sent  |-> <<0, 62, 90>> \o LaidRegistryOperationsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MutualFundTradesMessageCode, body |-> LaidMutualFundTradesMessage[1].value] ],
         sent  |-> <<0, 53, 89>> \o LaidMutualFundTradesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BestOfferMessageCode, body |-> LaidBestOfferMessage[1].value] ],
         sent  |-> <<0, 19, 79>> \o LaidBestOfferMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PublicOfferingsMessageCode, body |-> LaidPublicOfferingsMessage[1].value] ],
         sent  |-> <<0, 67, 66>> \o LaidPublicOfferingsMessage[1].sent ] >>

(* Message Block writes every byte where the model places it, and reads it from there *)
LayoutMessageBlock ==
    \A at \in DOMAIN LaidMessageBlock :
        LET laid == LaidMessageBlock[at]
            read == DecodeMessageBlock(laid.sent)
        IN  /\ EncodeMessageBlock(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ length          |-> Placed(1, 2),
                     marketDataGroup |-> Placed(4, 1),
                     session         |-> Placed(5, 1),
                     sequenceNumber  |-> Placed(6, 4),
                     datetime        |-> Placed(10, 8),
                     messageBlock    |-> <<LaidMessageBlock[1].value, LaidMessageBlock[2].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o Placed(4, 14) \o LaidMessageBlock[1].sent \o LaidMessageBlock[2].sent ] >>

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

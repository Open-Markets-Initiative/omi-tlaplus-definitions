------------------- MODULE BmvMarketData_Product27_v1_1 --------------------
(***************************************************************************)
(* Bolsa Mexicana de Valores Bmv Market Data Product 27 v1.1               *)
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
(* Mutual Funds Trades Message: 53 bytes                                   *)
(***************************************************************************)

MutualFundsTradesMessage ==
    [ instrumentNumber       : Sample(4),
      origin                 : Sample(1),
      dateOfTheTrade         : Sample(8),
      price                  : Sample(8),
      bookValue              : Sample(8),
      numberOfSalesTrades    : Sample(4),
      salesVolume            : Sample(8),
      numberOfPurchaseTrades : Sample(4),
      purchaseVolume         : Sample(8) ]

EncodeMutualFundsTradesMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.dateOfTheTrade
        \o message.price
        \o message.bookValue
        \o message.numberOfSalesTrades
        \o message.salesVolume
        \o message.numberOfPurchaseTrades
        \o message.purchaseVolume

DecodeMutualFundsTradesMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET dateOfTheTrade == ReadBytes(origin.rest, 8) IN IF ~dateOfTheTrade.ok THEN Fail ELSE
    LET price == ReadBytes(dateOfTheTrade.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET bookValue == ReadBytes(price.rest, 8) IN IF ~bookValue.ok THEN Fail ELSE
    LET numberOfSalesTrades == ReadBytes(bookValue.rest, 4) IN IF ~numberOfSalesTrades.ok THEN Fail ELSE
    LET salesVolume == ReadBytes(numberOfSalesTrades.rest, 8) IN IF ~salesVolume.ok THEN Fail ELSE
    LET numberOfPurchaseTrades == ReadBytes(salesVolume.rest, 4) IN IF ~numberOfPurchaseTrades.ok THEN Fail ELSE
    LET purchaseVolume == ReadBytes(numberOfPurchaseTrades.rest, 8) IN IF ~purchaseVolume.ok THEN Fail ELSE
    Ok([ instrumentNumber       |-> instrumentNumber.value,
         origin                 |-> origin.value,
         dateOfTheTrade         |-> dateOfTheTrade.value,
         price                  |-> price.value,
         bookValue              |-> bookValue.value,
         numberOfSalesTrades    |-> numberOfSalesTrades.value,
         salesVolume            |-> salesVolume.value,
         numberOfPurchaseTrades |-> numberOfPurchaseTrades.value,
         purchaseVolume         |-> purchaseVolume.value ], purchaseVolume.rest)

ZeroMutualFundsTradesMessage ==
    [ instrumentNumber       |-> [i \in 1 .. 4 |-> 0],
      origin                 |-> [i \in 1 .. 1 |-> 0],
      dateOfTheTrade         |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      bookValue              |-> [i \in 1 .. 8 |-> 0],
      numberOfSalesTrades    |-> [i \in 1 .. 4 |-> 0],
      salesVolume            |-> [i \in 1 .. 8 |-> 0],
      numberOfPurchaseTrades |-> [i \in 1 .. 4 |-> 0],
      purchaseVolume         |-> [i \in 1 .. 8 |-> 0] ]

(* Mutual Funds Trades Message at zero, then each field in turn at the values it is checked at *)
CheckedMutualFundsTradesMessage ==
    { ZeroMutualFundsTradesMessage }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.dateOfTheTrade = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.bookValue = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.numberOfSalesTrades = one] : one \in Sample(4) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.salesVolume = one] : one \in Sample(8) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.numberOfPurchaseTrades = one] : one \in Sample(4) }
        \cup { [ZeroMutualFundsTradesMessage EXCEPT !.purchaseVolume = one] : one \in Sample(8) }

(***************************************************************************)
(* Opening Of Continuous Auctions Message: 21 bytes                        *)
(***************************************************************************)

OpeningOfContinuousAuctionsMessage ==
    [ instrumentNumber          : Sample(4),
      origin                    : Sample(1),
      auctionSessionStartupTime : Sample(8),
      auctionSessionEndTime     : Sample(8) ]

EncodeOpeningOfContinuousAuctionsMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.auctionSessionStartupTime
        \o message.auctionSessionEndTime

DecodeOpeningOfContinuousAuctionsMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET auctionSessionStartupTime == ReadBytes(origin.rest, 8) IN IF ~auctionSessionStartupTime.ok THEN Fail ELSE
    LET auctionSessionEndTime == ReadBytes(auctionSessionStartupTime.rest, 8) IN IF ~auctionSessionEndTime.ok THEN Fail ELSE
    Ok([ instrumentNumber          |-> instrumentNumber.value,
         origin                    |-> origin.value,
         auctionSessionStartupTime |-> auctionSessionStartupTime.value,
         auctionSessionEndTime     |-> auctionSessionEndTime.value ], auctionSessionEndTime.rest)

ZeroOpeningOfContinuousAuctionsMessage ==
    [ instrumentNumber          |-> [i \in 1 .. 4 |-> 0],
      origin                    |-> [i \in 1 .. 1 |-> 0],
      auctionSessionStartupTime |-> [i \in 1 .. 8 |-> 0],
      auctionSessionEndTime     |-> [i \in 1 .. 8 |-> 0] ]

(* Opening Of Continuous Auctions Message at zero, then each field in turn at the values it is checked at *)
CheckedOpeningOfContinuousAuctionsMessage ==
    { ZeroOpeningOfContinuousAuctionsMessage }
        \cup { [ZeroOpeningOfContinuousAuctionsMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroOpeningOfContinuousAuctionsMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroOpeningOfContinuousAuctionsMessage EXCEPT !.auctionSessionStartupTime = one] : one \in Sample(8) }
        \cup { [ZeroOpeningOfContinuousAuctionsMessage EXCEPT !.auctionSessionEndTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Existence Of Bids At Mid Price Message: 6 bytes                         *)
(***************************************************************************)

ExistenceOfBidsAtMidPriceMessage ==
    [ instrumentNumber : Sample(4),
      origin           : Sample(1),
      bidsExisting     : Sample(1) ]

EncodeExistenceOfBidsAtMidPriceMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.bidsExisting

DecodeExistenceOfBidsAtMidPriceMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET bidsExisting == ReadBytes(origin.rest, 1) IN IF ~bidsExisting.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         origin           |-> origin.value,
         bidsExisting     |-> bidsExisting.value ], bidsExisting.rest)

ZeroExistenceOfBidsAtMidPriceMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      origin           |-> [i \in 1 .. 1 |-> 0],
      bidsExisting     |-> [i \in 1 .. 1 |-> 0] ]

(* Existence Of Bids At Mid Price Message at zero, then each field in turn at the values it is checked at *)
CheckedExistenceOfBidsAtMidPriceMessage ==
    { ZeroExistenceOfBidsAtMidPriceMessage }
        \cup { [ZeroExistenceOfBidsAtMidPriceMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroExistenceOfBidsAtMidPriceMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroExistenceOfBidsAtMidPriceMessage EXCEPT !.bidsExisting = one] : one \in Sample(1) }

(***************************************************************************)
(* Catalogue Of Debt And Metals Instruments Message: 103 bytes             *)
(***************************************************************************)

CatalogueOfDebtAndMetalsInstrumentsMessage ==
    [ numberOfTheInstrument : Sample(4),
      origin                : Sample(1),
      typeOfValue           : Sample(2),
      issuingCompany        : Sample(7),
      issuance              : Sample(6),
      dateOfIssuance        : Sample(8),
      dateOfMaturity        : Sample(8),
      priceRateOfReference  : Sample(8),
      dateOfReference       : Sample(8),
      reference             : Sample(1),
      termDays              : Sample(2),
      couponPeriod          : Sample(2),
      isin                  : Sample(12),
      market                : Sample(1),
      currentNominalValue   : Sample(8),
      originalNominalValue  : Sample(8),
      outstandingShares     : Sample(8),
      amountPlaced          : Sample(8),
      tradesRatePrice       : Sample(1) ]

EncodeCatalogueOfDebtAndMetalsInstrumentsMessage(message) ==
    message.numberOfTheInstrument
        \o message.origin
        \o message.typeOfValue
        \o message.issuingCompany
        \o message.issuance
        \o message.dateOfIssuance
        \o message.dateOfMaturity
        \o message.priceRateOfReference
        \o message.dateOfReference
        \o message.reference
        \o message.termDays
        \o message.couponPeriod
        \o message.isin
        \o message.market
        \o message.currentNominalValue
        \o message.originalNominalValue
        \o message.outstandingShares
        \o message.amountPlaced
        \o message.tradesRatePrice

DecodeCatalogueOfDebtAndMetalsInstrumentsMessage(bytes) ==
    LET numberOfTheInstrument == ReadBytes(bytes, 4) IN IF ~numberOfTheInstrument.ok THEN Fail ELSE
    LET origin == ReadBytes(numberOfTheInstrument.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET typeOfValue == ReadBytes(origin.rest, 2) IN IF ~typeOfValue.ok THEN Fail ELSE
    LET issuingCompany == ReadBytes(typeOfValue.rest, 7) IN IF ~issuingCompany.ok THEN Fail ELSE
    LET issuance == ReadBytes(issuingCompany.rest, 6) IN IF ~issuance.ok THEN Fail ELSE
    LET dateOfIssuance == ReadBytes(issuance.rest, 8) IN IF ~dateOfIssuance.ok THEN Fail ELSE
    LET dateOfMaturity == ReadBytes(dateOfIssuance.rest, 8) IN IF ~dateOfMaturity.ok THEN Fail ELSE
    LET priceRateOfReference == ReadBytes(dateOfMaturity.rest, 8) IN IF ~priceRateOfReference.ok THEN Fail ELSE
    LET dateOfReference == ReadBytes(priceRateOfReference.rest, 8) IN IF ~dateOfReference.ok THEN Fail ELSE
    LET reference == ReadBytes(dateOfReference.rest, 1) IN IF ~reference.ok THEN Fail ELSE
    LET termDays == ReadBytes(reference.rest, 2) IN IF ~termDays.ok THEN Fail ELSE
    LET couponPeriod == ReadBytes(termDays.rest, 2) IN IF ~couponPeriod.ok THEN Fail ELSE
    LET isin == ReadBytes(couponPeriod.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET market == ReadBytes(isin.rest, 1) IN IF ~market.ok THEN Fail ELSE
    LET currentNominalValue == ReadBytes(market.rest, 8) IN IF ~currentNominalValue.ok THEN Fail ELSE
    LET originalNominalValue == ReadBytes(currentNominalValue.rest, 8) IN IF ~originalNominalValue.ok THEN Fail ELSE
    LET outstandingShares == ReadBytes(originalNominalValue.rest, 8) IN IF ~outstandingShares.ok THEN Fail ELSE
    LET amountPlaced == ReadBytes(outstandingShares.rest, 8) IN IF ~amountPlaced.ok THEN Fail ELSE
    LET tradesRatePrice == ReadBytes(amountPlaced.rest, 1) IN IF ~tradesRatePrice.ok THEN Fail ELSE
    Ok([ numberOfTheInstrument |-> numberOfTheInstrument.value,
         origin                |-> origin.value,
         typeOfValue           |-> typeOfValue.value,
         issuingCompany        |-> issuingCompany.value,
         issuance              |-> issuance.value,
         dateOfIssuance        |-> dateOfIssuance.value,
         dateOfMaturity        |-> dateOfMaturity.value,
         priceRateOfReference  |-> priceRateOfReference.value,
         dateOfReference       |-> dateOfReference.value,
         reference             |-> reference.value,
         termDays              |-> termDays.value,
         couponPeriod          |-> couponPeriod.value,
         isin                  |-> isin.value,
         market                |-> market.value,
         currentNominalValue   |-> currentNominalValue.value,
         originalNominalValue  |-> originalNominalValue.value,
         outstandingShares     |-> outstandingShares.value,
         amountPlaced          |-> amountPlaced.value,
         tradesRatePrice       |-> tradesRatePrice.value ], tradesRatePrice.rest)

ZeroCatalogueOfDebtAndMetalsInstrumentsMessage ==
    [ numberOfTheInstrument |-> [i \in 1 .. 4 |-> 0],
      origin                |-> [i \in 1 .. 1 |-> 0],
      typeOfValue           |-> [i \in 1 .. 2 |-> 0],
      issuingCompany        |-> [i \in 1 .. 7 |-> 0],
      issuance              |-> [i \in 1 .. 6 |-> 0],
      dateOfIssuance        |-> [i \in 1 .. 8 |-> 0],
      dateOfMaturity        |-> [i \in 1 .. 8 |-> 0],
      priceRateOfReference  |-> [i \in 1 .. 8 |-> 0],
      dateOfReference       |-> [i \in 1 .. 8 |-> 0],
      reference             |-> [i \in 1 .. 1 |-> 0],
      termDays              |-> [i \in 1 .. 2 |-> 0],
      couponPeriod          |-> [i \in 1 .. 2 |-> 0],
      isin                  |-> [i \in 1 .. 12 |-> 0],
      market                |-> [i \in 1 .. 1 |-> 0],
      currentNominalValue   |-> [i \in 1 .. 8 |-> 0],
      originalNominalValue  |-> [i \in 1 .. 8 |-> 0],
      outstandingShares     |-> [i \in 1 .. 8 |-> 0],
      amountPlaced          |-> [i \in 1 .. 8 |-> 0],
      tradesRatePrice       |-> [i \in 1 .. 1 |-> 0] ]

(* Catalogue Of Debt And Metals Instruments Message at zero, then each field in turn at the values it is checked at *)
CheckedCatalogueOfDebtAndMetalsInstrumentsMessage ==
    { ZeroCatalogueOfDebtAndMetalsInstrumentsMessage }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.numberOfTheInstrument = one] : one \in Sample(4) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.typeOfValue = one] : one \in Sample(2) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.issuingCompany = one] : one \in Sample(7) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.issuance = one] : one \in Sample(6) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.dateOfIssuance = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.dateOfMaturity = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.priceRateOfReference = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.dateOfReference = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.reference = one] : one \in Sample(1) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.termDays = one] : one \in Sample(2) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.couponPeriod = one] : one \in Sample(2) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.market = one] : one \in Sample(1) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.currentNominalValue = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.originalNominalValue = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.outstandingShares = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.amountPlaced = one] : one \in Sample(8) }
        \cup { [ZeroCatalogueOfDebtAndMetalsInstrumentsMessage EXCEPT !.tradesRatePrice = one] : one \in Sample(1) }

(***************************************************************************)
(* Catalog Sent For Instruments Belonging To Mutual Funds Message: 78      *)
(* bytes                                                                   *)
(***************************************************************************)

CatalogSentForInstrumentsBelongingToMutualFundsMessage ==
    [ numberOfTheInstrument : Sample(4),
      origin                : Sample(1),
      typeOfValue           : Sample(2),
      issuingCompany        : Sample(7),
      series                : Sample(6),
      sector                : Sample(1),
      subSector             : Sample(1),
      industry              : Sample(1),
      subIndustry           : Sample(1),
      tradingCompany        : Sample(10),
      referencePrice        : Sample(8),
      referenceDate         : Sample(8),
      reference             : Sample(1),
      isin                  : Sample(12),
      rating                : Sample(15) ]

EncodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(message) ==
    message.numberOfTheInstrument
        \o message.origin
        \o message.typeOfValue
        \o message.issuingCompany
        \o message.series
        \o message.sector
        \o message.subSector
        \o message.industry
        \o message.subIndustry
        \o message.tradingCompany
        \o message.referencePrice
        \o message.referenceDate
        \o message.reference
        \o message.isin
        \o message.rating

DecodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(bytes) ==
    LET numberOfTheInstrument == ReadBytes(bytes, 4) IN IF ~numberOfTheInstrument.ok THEN Fail ELSE
    LET origin == ReadBytes(numberOfTheInstrument.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET typeOfValue == ReadBytes(origin.rest, 2) IN IF ~typeOfValue.ok THEN Fail ELSE
    LET issuingCompany == ReadBytes(typeOfValue.rest, 7) IN IF ~issuingCompany.ok THEN Fail ELSE
    LET series == ReadBytes(issuingCompany.rest, 6) IN IF ~series.ok THEN Fail ELSE
    LET sector == ReadBytes(series.rest, 1) IN IF ~sector.ok THEN Fail ELSE
    LET subSector == ReadBytes(sector.rest, 1) IN IF ~subSector.ok THEN Fail ELSE
    LET industry == ReadBytes(subSector.rest, 1) IN IF ~industry.ok THEN Fail ELSE
    LET subIndustry == ReadBytes(industry.rest, 1) IN IF ~subIndustry.ok THEN Fail ELSE
    LET tradingCompany == ReadBytes(subIndustry.rest, 10) IN IF ~tradingCompany.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(tradingCompany.rest, 8) IN IF ~referencePrice.ok THEN Fail ELSE
    LET referenceDate == ReadBytes(referencePrice.rest, 8) IN IF ~referenceDate.ok THEN Fail ELSE
    LET reference == ReadBytes(referenceDate.rest, 1) IN IF ~reference.ok THEN Fail ELSE
    LET isin == ReadBytes(reference.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET rating == ReadBytes(isin.rest, 15) IN IF ~rating.ok THEN Fail ELSE
    Ok([ numberOfTheInstrument |-> numberOfTheInstrument.value,
         origin                |-> origin.value,
         typeOfValue           |-> typeOfValue.value,
         issuingCompany        |-> issuingCompany.value,
         series                |-> series.value,
         sector                |-> sector.value,
         subSector             |-> subSector.value,
         industry              |-> industry.value,
         subIndustry           |-> subIndustry.value,
         tradingCompany        |-> tradingCompany.value,
         referencePrice        |-> referencePrice.value,
         referenceDate         |-> referenceDate.value,
         reference             |-> reference.value,
         isin                  |-> isin.value,
         rating                |-> rating.value ], rating.rest)

ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage ==
    [ numberOfTheInstrument |-> [i \in 1 .. 4 |-> 0],
      origin                |-> [i \in 1 .. 1 |-> 0],
      typeOfValue           |-> [i \in 1 .. 2 |-> 0],
      issuingCompany        |-> [i \in 1 .. 7 |-> 0],
      series                |-> [i \in 1 .. 6 |-> 0],
      sector                |-> [i \in 1 .. 1 |-> 0],
      subSector             |-> [i \in 1 .. 1 |-> 0],
      industry              |-> [i \in 1 .. 1 |-> 0],
      subIndustry           |-> [i \in 1 .. 1 |-> 0],
      tradingCompany        |-> [i \in 1 .. 10 |-> 0],
      referencePrice        |-> [i \in 1 .. 8 |-> 0],
      referenceDate         |-> [i \in 1 .. 8 |-> 0],
      reference             |-> [i \in 1 .. 1 |-> 0],
      isin                  |-> [i \in 1 .. 12 |-> 0],
      rating                |-> [i \in 1 .. 15 |-> 0] ]

(* Catalog Sent For Instruments Belonging To Mutual Funds Message at zero, then each field in turn at the values it is checked at *)
CheckedCatalogSentForInstrumentsBelongingToMutualFundsMessage ==
    { ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.numberOfTheInstrument = one] : one \in Sample(4) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.typeOfValue = one] : one \in Sample(2) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.issuingCompany = one] : one \in Sample(7) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.series = one] : one \in Sample(6) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.sector = one] : one \in Sample(1) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.subSector = one] : one \in Sample(1) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.industry = one] : one \in Sample(1) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.subIndustry = one] : one \in Sample(1) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.tradingCompany = one] : one \in Sample(10) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.referencePrice = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.referenceDate = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.reference = one] : one \in Sample(1) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage EXCEPT !.rating = one] : one \in Sample(15) }

(***************************************************************************)
(* Weighted Average Price Message: 21 bytes                                *)
(***************************************************************************)

WeightedAveragePriceMessage ==
    [ instrumentNumber     : Sample(4),
      origin               : Sample(1),
      weightedAveragePrice : Sample(8),
      volatility           : Sample(8) ]

EncodeWeightedAveragePriceMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.weightedAveragePrice
        \o message.volatility

DecodeWeightedAveragePriceMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET weightedAveragePrice == ReadBytes(origin.rest, 8) IN IF ~weightedAveragePrice.ok THEN Fail ELSE
    LET volatility == ReadBytes(weightedAveragePrice.rest, 8) IN IF ~volatility.ok THEN Fail ELSE
    Ok([ instrumentNumber     |-> instrumentNumber.value,
         origin               |-> origin.value,
         weightedAveragePrice |-> weightedAveragePrice.value,
         volatility           |-> volatility.value ], volatility.rest)

ZeroWeightedAveragePriceMessage ==
    [ instrumentNumber     |-> [i \in 1 .. 4 |-> 0],
      origin               |-> [i \in 1 .. 1 |-> 0],
      weightedAveragePrice |-> [i \in 1 .. 8 |-> 0],
      volatility           |-> [i \in 1 .. 8 |-> 0] ]

(* Weighted Average Price Message at zero, then each field in turn at the values it is checked at *)
CheckedWeightedAveragePriceMessage ==
    { ZeroWeightedAveragePriceMessage }
        \cup { [ZeroWeightedAveragePriceMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroWeightedAveragePriceMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroWeightedAveragePriceMessage EXCEPT !.weightedAveragePrice = one] : one \in Sample(8) }
        \cup { [ZeroWeightedAveragePriceMessage EXCEPT !.volatility = one] : one \in Sample(8) }

(***************************************************************************)
(* System Events Message: 31 bytes                                         *)
(***************************************************************************)

SystemEventsMessage ==
    [ instrumentNumber : Sample(4),
      origin           : Sample(1),
      codeOfEvent      : Sample(1),
      market           : Sample(1),
      sendTime         : Sample(8),
      endTime          : Sample(8),
      group            : Sample(8) ]

EncodeSystemEventsMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.codeOfEvent
        \o message.market
        \o message.sendTime
        \o message.endTime
        \o message.group

DecodeSystemEventsMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET codeOfEvent == ReadBytes(origin.rest, 1) IN IF ~codeOfEvent.ok THEN Fail ELSE
    LET market == ReadBytes(codeOfEvent.rest, 1) IN IF ~market.ok THEN Fail ELSE
    LET sendTime == ReadBytes(market.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET endTime == ReadBytes(sendTime.rest, 8) IN IF ~endTime.ok THEN Fail ELSE
    LET group == ReadBytes(endTime.rest, 8) IN IF ~group.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         origin           |-> origin.value,
         codeOfEvent      |-> codeOfEvent.value,
         market           |-> market.value,
         sendTime         |-> sendTime.value,
         endTime          |-> endTime.value,
         group            |-> group.value ], group.rest)

ZeroSystemEventsMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      origin           |-> [i \in 1 .. 1 |-> 0],
      codeOfEvent      |-> [i \in 1 .. 1 |-> 0],
      market           |-> [i \in 1 .. 1 |-> 0],
      sendTime         |-> [i \in 1 .. 8 |-> 0],
      endTime          |-> [i \in 1 .. 8 |-> 0],
      group            |-> [i \in 1 .. 8 |-> 0] ]

(* System Events Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventsMessage ==
    { ZeroSystemEventsMessage }
        \cup { [ZeroSystemEventsMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroSystemEventsMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventsMessage EXCEPT !.codeOfEvent = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventsMessage EXCEPT !.market = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventsMessage EXCEPT !.sendTime = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventsMessage EXCEPT !.endTime = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventsMessage EXCEPT !.group = one] : one \in Sample(8) }

(***************************************************************************)
(* Reference Price Message: 14 bytes                                       *)
(***************************************************************************)

ReferencePriceMessage ==
    [ instrumentNumber : Sample(4),
      origin           : Sample(1),
      price            : Sample(8),
      priceType        : Sample(1) ]

EncodeReferencePriceMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.price
        \o message.priceType

DecodeReferencePriceMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET price == ReadBytes(origin.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET priceType == ReadBytes(price.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         origin           |-> origin.value,
         price            |-> price.value,
         priceType        |-> priceType.value ], priceType.rest)

ZeroReferencePriceMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      origin           |-> [i \in 1 .. 1 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      priceType        |-> [i \in 1 .. 1 |-> 0] ]

(* Reference Price Message at zero, then each field in turn at the values it is checked at *)
CheckedReferencePriceMessage ==
    { ZeroReferencePriceMessage }
        \cup { [ZeroReferencePriceMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroReferencePriceMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroReferencePriceMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroReferencePriceMessage EXCEPT !.priceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Changes In Status Message: 7 bytes                                      *)
(***************************************************************************)

ChangesInStatusMessage ==
    [ instrumentNumber : Sample(4),
      origin           : Sample(1),
      status           : Sample(1),
      reason           : Sample(1) ]

EncodeChangesInStatusMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.status
        \o message.reason

DecodeChangesInStatusMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET status == ReadBytes(origin.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET reason == ReadBytes(status.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ instrumentNumber |-> instrumentNumber.value,
         origin           |-> origin.value,
         status           |-> status.value,
         reason           |-> reason.value ], reason.rest)

ZeroChangesInStatusMessage ==
    [ instrumentNumber |-> [i \in 1 .. 4 |-> 0],
      origin           |-> [i \in 1 .. 1 |-> 0],
      status           |-> [i \in 1 .. 1 |-> 0],
      reason           |-> [i \in 1 .. 1 |-> 0] ]

(* Changes In Status Message at zero, then each field in turn at the values it is checked at *)
CheckedChangesInStatusMessage ==
    { ZeroChangesInStatusMessage }
        \cup { [ZeroChangesInStatusMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroChangesInStatusMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroChangesInStatusMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroChangesInStatusMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Catalog For Instruments Belonging To The Capital Warrants Market        *)
(* Message: 66 bytes                                                       *)
(***************************************************************************)

CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage ==
    [ numberOfTheInstrument : Sample(4),
      origin                : Sample(1),
      typeOfValue           : Sample(2),
      issuingCompany        : Sample(7),
      series                : Sample(6),
      typeOfWarrant         : Sample(1),
      dateOfMaturity        : Sample(8),
      priceOfExercise       : Sample(8),
      referencePrice        : Sample(8),
      referenceDate         : Sample(8),
      reference             : Sample(1),
      isin                  : Sample(12) ]

EncodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(message) ==
    message.numberOfTheInstrument
        \o message.origin
        \o message.typeOfValue
        \o message.issuingCompany
        \o message.series
        \o message.typeOfWarrant
        \o message.dateOfMaturity
        \o message.priceOfExercise
        \o message.referencePrice
        \o message.referenceDate
        \o message.reference
        \o message.isin

DecodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(bytes) ==
    LET numberOfTheInstrument == ReadBytes(bytes, 4) IN IF ~numberOfTheInstrument.ok THEN Fail ELSE
    LET origin == ReadBytes(numberOfTheInstrument.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET typeOfValue == ReadBytes(origin.rest, 2) IN IF ~typeOfValue.ok THEN Fail ELSE
    LET issuingCompany == ReadBytes(typeOfValue.rest, 7) IN IF ~issuingCompany.ok THEN Fail ELSE
    LET series == ReadBytes(issuingCompany.rest, 6) IN IF ~series.ok THEN Fail ELSE
    LET typeOfWarrant == ReadBytes(series.rest, 1) IN IF ~typeOfWarrant.ok THEN Fail ELSE
    LET dateOfMaturity == ReadBytes(typeOfWarrant.rest, 8) IN IF ~dateOfMaturity.ok THEN Fail ELSE
    LET priceOfExercise == ReadBytes(dateOfMaturity.rest, 8) IN IF ~priceOfExercise.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(priceOfExercise.rest, 8) IN IF ~referencePrice.ok THEN Fail ELSE
    LET referenceDate == ReadBytes(referencePrice.rest, 8) IN IF ~referenceDate.ok THEN Fail ELSE
    LET reference == ReadBytes(referenceDate.rest, 1) IN IF ~reference.ok THEN Fail ELSE
    LET isin == ReadBytes(reference.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    Ok([ numberOfTheInstrument |-> numberOfTheInstrument.value,
         origin                |-> origin.value,
         typeOfValue           |-> typeOfValue.value,
         issuingCompany        |-> issuingCompany.value,
         series                |-> series.value,
         typeOfWarrant         |-> typeOfWarrant.value,
         dateOfMaturity        |-> dateOfMaturity.value,
         priceOfExercise       |-> priceOfExercise.value,
         referencePrice        |-> referencePrice.value,
         referenceDate         |-> referenceDate.value,
         reference             |-> reference.value,
         isin                  |-> isin.value ], isin.rest)

ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage ==
    [ numberOfTheInstrument |-> [i \in 1 .. 4 |-> 0],
      origin                |-> [i \in 1 .. 1 |-> 0],
      typeOfValue           |-> [i \in 1 .. 2 |-> 0],
      issuingCompany        |-> [i \in 1 .. 7 |-> 0],
      series                |-> [i \in 1 .. 6 |-> 0],
      typeOfWarrant         |-> [i \in 1 .. 1 |-> 0],
      dateOfMaturity        |-> [i \in 1 .. 8 |-> 0],
      priceOfExercise       |-> [i \in 1 .. 8 |-> 0],
      referencePrice        |-> [i \in 1 .. 8 |-> 0],
      referenceDate         |-> [i \in 1 .. 8 |-> 0],
      reference             |-> [i \in 1 .. 1 |-> 0],
      isin                  |-> [i \in 1 .. 12 |-> 0] ]

(* Catalog For Instruments Belonging To The Capital Warrants Market Message at zero, then each field in turn at the values it is checked at *)
CheckedCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage ==
    { ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.numberOfTheInstrument = one] : one \in Sample(4) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.typeOfValue = one] : one \in Sample(2) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.issuingCompany = one] : one \in Sample(7) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.series = one] : one \in Sample(6) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.typeOfWarrant = one] : one \in Sample(1) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.dateOfMaturity = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.priceOfExercise = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.referencePrice = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.referenceDate = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.reference = one] : one \in Sample(1) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage EXCEPT !.isin = one] : one \in Sample(12) }

(***************************************************************************)
(* Catalog Sent For Instruments Belonging To Capital Tracs Message: 82     *)
(* bytes                                                                   *)
(***************************************************************************)

CatalogSentForInstrumentsBelongingToCapitalTracsMessage ==
    [ numberOfTheTrac          : Sample(4),
      origin                   : Sample(1),
      nameOfTheTrac            : Sample(8),
      underlyingIssuingCompany : Sample(7),
      underlyingSeries         : Sample(6),
      securities               : Sample(8),
      excludedSecurities       : Sample(8),
      price                    : Sample(8),
      componentInCash          : Sample(8),
      excludedValue            : Sample(8),
      numberOfCertificates     : Sample(8),
      theoreticalPrice         : Sample(8) ]

EncodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(message) ==
    message.numberOfTheTrac
        \o message.origin
        \o message.nameOfTheTrac
        \o message.underlyingIssuingCompany
        \o message.underlyingSeries
        \o message.securities
        \o message.excludedSecurities
        \o message.price
        \o message.componentInCash
        \o message.excludedValue
        \o message.numberOfCertificates
        \o message.theoreticalPrice

DecodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(bytes) ==
    LET numberOfTheTrac == ReadBytes(bytes, 4) IN IF ~numberOfTheTrac.ok THEN Fail ELSE
    LET origin == ReadBytes(numberOfTheTrac.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET nameOfTheTrac == ReadBytes(origin.rest, 8) IN IF ~nameOfTheTrac.ok THEN Fail ELSE
    LET underlyingIssuingCompany == ReadBytes(nameOfTheTrac.rest, 7) IN IF ~underlyingIssuingCompany.ok THEN Fail ELSE
    LET underlyingSeries == ReadBytes(underlyingIssuingCompany.rest, 6) IN IF ~underlyingSeries.ok THEN Fail ELSE
    LET securities == ReadBytes(underlyingSeries.rest, 8) IN IF ~securities.ok THEN Fail ELSE
    LET excludedSecurities == ReadBytes(securities.rest, 8) IN IF ~excludedSecurities.ok THEN Fail ELSE
    LET price == ReadBytes(excludedSecurities.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET componentInCash == ReadBytes(price.rest, 8) IN IF ~componentInCash.ok THEN Fail ELSE
    LET excludedValue == ReadBytes(componentInCash.rest, 8) IN IF ~excludedValue.ok THEN Fail ELSE
    LET numberOfCertificates == ReadBytes(excludedValue.rest, 8) IN IF ~numberOfCertificates.ok THEN Fail ELSE
    LET theoreticalPrice == ReadBytes(numberOfCertificates.rest, 8) IN IF ~theoreticalPrice.ok THEN Fail ELSE
    Ok([ numberOfTheTrac          |-> numberOfTheTrac.value,
         origin                   |-> origin.value,
         nameOfTheTrac            |-> nameOfTheTrac.value,
         underlyingIssuingCompany |-> underlyingIssuingCompany.value,
         underlyingSeries         |-> underlyingSeries.value,
         securities               |-> securities.value,
         excludedSecurities       |-> excludedSecurities.value,
         price                    |-> price.value,
         componentInCash          |-> componentInCash.value,
         excludedValue            |-> excludedValue.value,
         numberOfCertificates     |-> numberOfCertificates.value,
         theoreticalPrice         |-> theoreticalPrice.value ], theoreticalPrice.rest)

ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage ==
    [ numberOfTheTrac          |-> [i \in 1 .. 4 |-> 0],
      origin                   |-> [i \in 1 .. 1 |-> 0],
      nameOfTheTrac            |-> [i \in 1 .. 8 |-> 0],
      underlyingIssuingCompany |-> [i \in 1 .. 7 |-> 0],
      underlyingSeries         |-> [i \in 1 .. 6 |-> 0],
      securities               |-> [i \in 1 .. 8 |-> 0],
      excludedSecurities       |-> [i \in 1 .. 8 |-> 0],
      price                    |-> [i \in 1 .. 8 |-> 0],
      componentInCash          |-> [i \in 1 .. 8 |-> 0],
      excludedValue            |-> [i \in 1 .. 8 |-> 0],
      numberOfCertificates     |-> [i \in 1 .. 8 |-> 0],
      theoreticalPrice         |-> [i \in 1 .. 8 |-> 0] ]

(* Catalog Sent For Instruments Belonging To Capital Tracs Message at zero, then each field in turn at the values it is checked at *)
CheckedCatalogSentForInstrumentsBelongingToCapitalTracsMessage ==
    { ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.numberOfTheTrac = one] : one \in Sample(4) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.nameOfTheTrac = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.underlyingIssuingCompany = one] : one \in Sample(7) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.underlyingSeries = one] : one \in Sample(6) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.securities = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.excludedSecurities = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.componentInCash = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.excludedValue = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.numberOfCertificates = one] : one \in Sample(8) }
        \cup { [ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage EXCEPT !.theoreticalPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Consolidated Inav Message: 13 bytes                                     *)
(***************************************************************************)

ConsolidatedInavMessage ==
    [ numberOfTheTrac         : Sample(4),
      origin                  : Sample(1),
      currentTheoreticalPrice : Sample(8) ]

EncodeConsolidatedInavMessage(message) ==
    message.numberOfTheTrac
        \o message.origin
        \o message.currentTheoreticalPrice

DecodeConsolidatedInavMessage(bytes) ==
    LET numberOfTheTrac == ReadBytes(bytes, 4) IN IF ~numberOfTheTrac.ok THEN Fail ELSE
    LET origin == ReadBytes(numberOfTheTrac.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET currentTheoreticalPrice == ReadBytes(origin.rest, 8) IN IF ~currentTheoreticalPrice.ok THEN Fail ELSE
    Ok([ numberOfTheTrac         |-> numberOfTheTrac.value,
         origin                  |-> origin.value,
         currentTheoreticalPrice |-> currentTheoreticalPrice.value ], currentTheoreticalPrice.rest)

ZeroConsolidatedInavMessage ==
    [ numberOfTheTrac         |-> [i \in 1 .. 4 |-> 0],
      origin                  |-> [i \in 1 .. 1 |-> 0],
      currentTheoreticalPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Consolidated Inav Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedInavMessage ==
    { ZeroConsolidatedInavMessage }
        \cup { [ZeroConsolidatedInavMessage EXCEPT !.numberOfTheTrac = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedInavMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedInavMessage EXCEPT !.currentTheoreticalPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Catalog For Instruments Belonging To The Local And Global Stock Market  *)
(* Message: 73 bytes                                                       *)
(***************************************************************************)

CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage ==
    [ mseInstrumentNumber     : Sample(4),
      valueOfType             : Sample(2),
      issuingCompany          : Sample(7),
      series                  : Sample(6),
      lastPrice               : Sample(8),
      pppWeightedAveragePrice : Sample(8),
      referenceDate           : Sample(8),
      reference               : Sample(1),
      couponInEffect          : Sample(2),
      marketability           : Sample(1),
      numericalMarketability  : Sample(4),
      isin                    : Sample(12),
      market                  : Sample(1),
      registeredValues        : Sample(8),
      exchange                : Sample(1) ]

EncodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(message) ==
    message.mseInstrumentNumber
        \o message.valueOfType
        \o message.issuingCompany
        \o message.series
        \o message.lastPrice
        \o message.pppWeightedAveragePrice
        \o message.referenceDate
        \o message.reference
        \o message.couponInEffect
        \o message.marketability
        \o message.numericalMarketability
        \o message.isin
        \o message.market
        \o message.registeredValues
        \o message.exchange

DecodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(bytes) ==
    LET mseInstrumentNumber == ReadBytes(bytes, 4) IN IF ~mseInstrumentNumber.ok THEN Fail ELSE
    LET valueOfType == ReadBytes(mseInstrumentNumber.rest, 2) IN IF ~valueOfType.ok THEN Fail ELSE
    LET issuingCompany == ReadBytes(valueOfType.rest, 7) IN IF ~issuingCompany.ok THEN Fail ELSE
    LET series == ReadBytes(issuingCompany.rest, 6) IN IF ~series.ok THEN Fail ELSE
    LET lastPrice == ReadBytes(series.rest, 8) IN IF ~lastPrice.ok THEN Fail ELSE
    LET pppWeightedAveragePrice == ReadBytes(lastPrice.rest, 8) IN IF ~pppWeightedAveragePrice.ok THEN Fail ELSE
    LET referenceDate == ReadBytes(pppWeightedAveragePrice.rest, 8) IN IF ~referenceDate.ok THEN Fail ELSE
    LET reference == ReadBytes(referenceDate.rest, 1) IN IF ~reference.ok THEN Fail ELSE
    LET couponInEffect == ReadBytes(reference.rest, 2) IN IF ~couponInEffect.ok THEN Fail ELSE
    LET marketability == ReadBytes(couponInEffect.rest, 1) IN IF ~marketability.ok THEN Fail ELSE
    LET numericalMarketability == ReadBytes(marketability.rest, 4) IN IF ~numericalMarketability.ok THEN Fail ELSE
    LET isin == ReadBytes(numericalMarketability.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET market == ReadBytes(isin.rest, 1) IN IF ~market.ok THEN Fail ELSE
    LET registeredValues == ReadBytes(market.rest, 8) IN IF ~registeredValues.ok THEN Fail ELSE
    LET exchange == ReadBytes(registeredValues.rest, 1) IN IF ~exchange.ok THEN Fail ELSE
    Ok([ mseInstrumentNumber     |-> mseInstrumentNumber.value,
         valueOfType             |-> valueOfType.value,
         issuingCompany          |-> issuingCompany.value,
         series                  |-> series.value,
         lastPrice               |-> lastPrice.value,
         pppWeightedAveragePrice |-> pppWeightedAveragePrice.value,
         referenceDate           |-> referenceDate.value,
         reference               |-> reference.value,
         couponInEffect          |-> couponInEffect.value,
         marketability           |-> marketability.value,
         numericalMarketability  |-> numericalMarketability.value,
         isin                    |-> isin.value,
         market                  |-> market.value,
         registeredValues        |-> registeredValues.value,
         exchange                |-> exchange.value ], exchange.rest)

ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage ==
    [ mseInstrumentNumber     |-> [i \in 1 .. 4 |-> 0],
      valueOfType             |-> [i \in 1 .. 2 |-> 0],
      issuingCompany          |-> [i \in 1 .. 7 |-> 0],
      series                  |-> [i \in 1 .. 6 |-> 0],
      lastPrice               |-> [i \in 1 .. 8 |-> 0],
      pppWeightedAveragePrice |-> [i \in 1 .. 8 |-> 0],
      referenceDate           |-> [i \in 1 .. 8 |-> 0],
      reference               |-> [i \in 1 .. 1 |-> 0],
      couponInEffect          |-> [i \in 1 .. 2 |-> 0],
      marketability           |-> [i \in 1 .. 1 |-> 0],
      numericalMarketability  |-> [i \in 1 .. 4 |-> 0],
      isin                    |-> [i \in 1 .. 12 |-> 0],
      market                  |-> [i \in 1 .. 1 |-> 0],
      registeredValues        |-> [i \in 1 .. 8 |-> 0],
      exchange                |-> [i \in 1 .. 1 |-> 0] ]

(* Catalog For Instruments Belonging To The Local And Global Stock Market Message at zero, then each field in turn at the values it is checked at *)
CheckedCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage ==
    { ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.mseInstrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.valueOfType = one] : one \in Sample(2) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.issuingCompany = one] : one \in Sample(7) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.series = one] : one \in Sample(6) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.lastPrice = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.pppWeightedAveragePrice = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.referenceDate = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.reference = one] : one \in Sample(1) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.couponInEffect = one] : one \in Sample(2) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.marketability = one] : one \in Sample(1) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.numericalMarketability = one] : one \in Sample(4) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.market = one] : one \in Sample(1) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.registeredValues = one] : one \in Sample(8) }
        \cup { [ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage EXCEPT !.exchange = one] : one \in Sample(1) }

(***************************************************************************)
(* Probable Price Of Allocation Message: 21 bytes                          *)
(***************************************************************************)

ProbablePriceOfAllocationMessage ==
    [ instrumentNumber          : Sample(4),
      origin                    : Sample(1),
      probablePriceOfAllocation : Sample(8),
      volume                    : Sample(8) ]

EncodeProbablePriceOfAllocationMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.probablePriceOfAllocation
        \o message.volume

DecodeProbablePriceOfAllocationMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET probablePriceOfAllocation == ReadBytes(origin.rest, 8) IN IF ~probablePriceOfAllocation.ok THEN Fail ELSE
    LET volume == ReadBytes(probablePriceOfAllocation.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    Ok([ instrumentNumber          |-> instrumentNumber.value,
         origin                    |-> origin.value,
         probablePriceOfAllocation |-> probablePriceOfAllocation.value,
         volume                    |-> volume.value ], volume.rest)

ZeroProbablePriceOfAllocationMessage ==
    [ instrumentNumber          |-> [i \in 1 .. 4 |-> 0],
      origin                    |-> [i \in 1 .. 1 |-> 0],
      probablePriceOfAllocation |-> [i \in 1 .. 8 |-> 0],
      volume                    |-> [i \in 1 .. 8 |-> 0] ]

(* Probable Price Of Allocation Message at zero, then each field in turn at the values it is checked at *)
CheckedProbablePriceOfAllocationMessage ==
    { ZeroProbablePriceOfAllocationMessage }
        \cup { [ZeroProbablePriceOfAllocationMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroProbablePriceOfAllocationMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroProbablePriceOfAllocationMessage EXCEPT !.probablePriceOfAllocation = one] : one \in Sample(8) }
        \cup { [ZeroProbablePriceOfAllocationMessage EXCEPT !.volume = one] : one \in Sample(8) }

(***************************************************************************)
(* Relation Between Bmvbiva Instruments Message: 9 bytes                   *)
(***************************************************************************)

RelationBetweenBmvbivaInstrumentsMessage ==
    [ numberOfTheBmvInstrument : Sample(4),
      bivaInstrument           : Sample(4),
      typeOfTrading            : Sample(1) ]

EncodeRelationBetweenBmvbivaInstrumentsMessage(message) ==
    message.numberOfTheBmvInstrument
        \o message.bivaInstrument
        \o message.typeOfTrading

DecodeRelationBetweenBmvbivaInstrumentsMessage(bytes) ==
    LET numberOfTheBmvInstrument == ReadBytes(bytes, 4) IN IF ~numberOfTheBmvInstrument.ok THEN Fail ELSE
    LET bivaInstrument == ReadBytes(numberOfTheBmvInstrument.rest, 4) IN IF ~bivaInstrument.ok THEN Fail ELSE
    LET typeOfTrading == ReadBytes(bivaInstrument.rest, 1) IN IF ~typeOfTrading.ok THEN Fail ELSE
    Ok([ numberOfTheBmvInstrument |-> numberOfTheBmvInstrument.value,
         bivaInstrument           |-> bivaInstrument.value,
         typeOfTrading            |-> typeOfTrading.value ], typeOfTrading.rest)

ZeroRelationBetweenBmvbivaInstrumentsMessage ==
    [ numberOfTheBmvInstrument |-> [i \in 1 .. 4 |-> 0],
      bivaInstrument           |-> [i \in 1 .. 4 |-> 0],
      typeOfTrading            |-> [i \in 1 .. 1 |-> 0] ]

(* Relation Between Bmvbiva Instruments Message at zero, then each field in turn at the values it is checked at *)
CheckedRelationBetweenBmvbivaInstrumentsMessage ==
    { ZeroRelationBetweenBmvbivaInstrumentsMessage }
        \cup { [ZeroRelationBetweenBmvbivaInstrumentsMessage EXCEPT !.numberOfTheBmvInstrument = one] : one \in Sample(4) }
        \cup { [ZeroRelationBetweenBmvbivaInstrumentsMessage EXCEPT !.bivaInstrument = one] : one \in Sample(4) }
        \cup { [ZeroRelationBetweenBmvbivaInstrumentsMessage EXCEPT !.typeOfTrading = one] : one \in Sample(1) }

(***************************************************************************)
(* Equities Market Trades Message: 61 bytes                                *)
(***************************************************************************)

EquitiesMarketTradesMessage ==
    [ instrumentNumber            : Sample(4),
      origin                      : Sample(1),
      timeOfTheTrade              : Sample(8),
      volume                      : Sample(8),
      price                       : Sample(8),
      typeOfAgreement             : Sample(1),
      consecutiveNumberOfTheTrade : Sample(8),
      setsPrice                   : Sample(1),
      typeOfTrading               : Sample(1),
      amount                      : Sample(8),
      purchases                   : Sample(5),
      sells                       : Sample(5),
      settlement                  : Sample(1),
      auctionIndicator            : Sample(1),
      indicator                   : Sample(1) ]

EncodeEquitiesMarketTradesMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.timeOfTheTrade
        \o message.volume
        \o message.price
        \o message.typeOfAgreement
        \o message.consecutiveNumberOfTheTrade
        \o message.setsPrice
        \o message.typeOfTrading
        \o message.amount
        \o message.purchases
        \o message.sells
        \o message.settlement
        \o message.auctionIndicator
        \o message.indicator

DecodeEquitiesMarketTradesMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET timeOfTheTrade == ReadBytes(origin.rest, 8) IN IF ~timeOfTheTrade.ok THEN Fail ELSE
    LET volume == ReadBytes(timeOfTheTrade.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET price == ReadBytes(volume.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET typeOfAgreement == ReadBytes(price.rest, 1) IN IF ~typeOfAgreement.ok THEN Fail ELSE
    LET consecutiveNumberOfTheTrade == ReadBytes(typeOfAgreement.rest, 8) IN IF ~consecutiveNumberOfTheTrade.ok THEN Fail ELSE
    LET setsPrice == ReadBytes(consecutiveNumberOfTheTrade.rest, 1) IN IF ~setsPrice.ok THEN Fail ELSE
    LET typeOfTrading == ReadBytes(setsPrice.rest, 1) IN IF ~typeOfTrading.ok THEN Fail ELSE
    LET amount == ReadBytes(typeOfTrading.rest, 8) IN IF ~amount.ok THEN Fail ELSE
    LET purchases == ReadBytes(amount.rest, 5) IN IF ~purchases.ok THEN Fail ELSE
    LET sells == ReadBytes(purchases.rest, 5) IN IF ~sells.ok THEN Fail ELSE
    LET settlement == ReadBytes(sells.rest, 1) IN IF ~settlement.ok THEN Fail ELSE
    LET auctionIndicator == ReadBytes(settlement.rest, 1) IN IF ~auctionIndicator.ok THEN Fail ELSE
    LET indicator == ReadBytes(auctionIndicator.rest, 1) IN IF ~indicator.ok THEN Fail ELSE
    Ok([ instrumentNumber            |-> instrumentNumber.value,
         origin                      |-> origin.value,
         timeOfTheTrade              |-> timeOfTheTrade.value,
         volume                      |-> volume.value,
         price                       |-> price.value,
         typeOfAgreement             |-> typeOfAgreement.value,
         consecutiveNumberOfTheTrade |-> consecutiveNumberOfTheTrade.value,
         setsPrice                   |-> setsPrice.value,
         typeOfTrading               |-> typeOfTrading.value,
         amount                      |-> amount.value,
         purchases                   |-> purchases.value,
         sells                       |-> sells.value,
         settlement                  |-> settlement.value,
         auctionIndicator            |-> auctionIndicator.value,
         indicator                   |-> indicator.value ], indicator.rest)

ZeroEquitiesMarketTradesMessage ==
    [ instrumentNumber            |-> [i \in 1 .. 4 |-> 0],
      origin                      |-> [i \in 1 .. 1 |-> 0],
      timeOfTheTrade              |-> [i \in 1 .. 8 |-> 0],
      volume                      |-> [i \in 1 .. 8 |-> 0],
      price                       |-> [i \in 1 .. 8 |-> 0],
      typeOfAgreement             |-> [i \in 1 .. 1 |-> 0],
      consecutiveNumberOfTheTrade |-> [i \in 1 .. 8 |-> 0],
      setsPrice                   |-> [i \in 1 .. 1 |-> 0],
      typeOfTrading               |-> [i \in 1 .. 1 |-> 0],
      amount                      |-> [i \in 1 .. 8 |-> 0],
      purchases                   |-> [i \in 1 .. 5 |-> 0],
      sells                       |-> [i \in 1 .. 5 |-> 0],
      settlement                  |-> [i \in 1 .. 1 |-> 0],
      auctionIndicator            |-> [i \in 1 .. 1 |-> 0],
      indicator                   |-> [i \in 1 .. 1 |-> 0] ]

(* Equities Market Trades Message at zero, then each field in turn at the values it is checked at *)
CheckedEquitiesMarketTradesMessage ==
    { ZeroEquitiesMarketTradesMessage }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.timeOfTheTrade = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.typeOfAgreement = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.consecutiveNumberOfTheTrade = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.setsPrice = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.typeOfTrading = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.amount = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.purchases = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.sells = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.settlement = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.auctionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesMarketTradesMessage EXCEPT !.indicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Consolidated Trade Cancellation Message: 13 bytes                       *)
(***************************************************************************)

ConsolidatedTradeCancellationMessage ==
    [ instrumentNumber            : Sample(4),
      origin                      : Sample(1),
      consecutiveNumberOfTheTrade : Sample(8) ]

EncodeConsolidatedTradeCancellationMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.consecutiveNumberOfTheTrade

DecodeConsolidatedTradeCancellationMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET consecutiveNumberOfTheTrade == ReadBytes(origin.rest, 8) IN IF ~consecutiveNumberOfTheTrade.ok THEN Fail ELSE
    Ok([ instrumentNumber            |-> instrumentNumber.value,
         origin                      |-> origin.value,
         consecutiveNumberOfTheTrade |-> consecutiveNumberOfTheTrade.value ], consecutiveNumberOfTheTrade.rest)

ZeroConsolidatedTradeCancellationMessage ==
    [ instrumentNumber            |-> [i \in 1 .. 4 |-> 0],
      origin                      |-> [i \in 1 .. 1 |-> 0],
      consecutiveNumberOfTheTrade |-> [i \in 1 .. 8 |-> 0] ]

(* Consolidated Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedTradeCancellationMessage ==
    { ZeroConsolidatedTradeCancellationMessage }
        \cup { [ZeroConsolidatedTradeCancellationMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedTradeCancellationMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedTradeCancellationMessage EXCEPT !.consecutiveNumberOfTheTrade = one] : one \in Sample(8) }

(***************************************************************************)
(* Pricevolume Indicator Message: 38 bytes                                 *)
(***************************************************************************)

PricevolumeIndicatorMessage ==
    [ instrumentNumber         : Sample(4),
      origin                   : Sample(1),
      probablePriceOfAllotment : Sample(8),
      volume                   : Sample(8),
      bestSellingPrice         : Sample(8),
      bestPurchasingPrice      : Sample(8),
      typeOfCrossTrading       : Sample(1) ]

EncodePricevolumeIndicatorMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.probablePriceOfAllotment
        \o message.volume
        \o message.bestSellingPrice
        \o message.bestPurchasingPrice
        \o message.typeOfCrossTrading

DecodePricevolumeIndicatorMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET probablePriceOfAllotment == ReadBytes(origin.rest, 8) IN IF ~probablePriceOfAllotment.ok THEN Fail ELSE
    LET volume == ReadBytes(probablePriceOfAllotment.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET bestSellingPrice == ReadBytes(volume.rest, 8) IN IF ~bestSellingPrice.ok THEN Fail ELSE
    LET bestPurchasingPrice == ReadBytes(bestSellingPrice.rest, 8) IN IF ~bestPurchasingPrice.ok THEN Fail ELSE
    LET typeOfCrossTrading == ReadBytes(bestPurchasingPrice.rest, 1) IN IF ~typeOfCrossTrading.ok THEN Fail ELSE
    Ok([ instrumentNumber         |-> instrumentNumber.value,
         origin                   |-> origin.value,
         probablePriceOfAllotment |-> probablePriceOfAllotment.value,
         volume                   |-> volume.value,
         bestSellingPrice         |-> bestSellingPrice.value,
         bestPurchasingPrice      |-> bestPurchasingPrice.value,
         typeOfCrossTrading       |-> typeOfCrossTrading.value ], typeOfCrossTrading.rest)

ZeroPricevolumeIndicatorMessage ==
    [ instrumentNumber         |-> [i \in 1 .. 4 |-> 0],
      origin                   |-> [i \in 1 .. 1 |-> 0],
      probablePriceOfAllotment |-> [i \in 1 .. 8 |-> 0],
      volume                   |-> [i \in 1 .. 8 |-> 0],
      bestSellingPrice         |-> [i \in 1 .. 8 |-> 0],
      bestPurchasingPrice      |-> [i \in 1 .. 8 |-> 0],
      typeOfCrossTrading       |-> [i \in 1 .. 1 |-> 0] ]

(* Pricevolume Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedPricevolumeIndicatorMessage ==
    { ZeroPricevolumeIndicatorMessage }
        \cup { [ZeroPricevolumeIndicatorMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroPricevolumeIndicatorMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroPricevolumeIndicatorMessage EXCEPT !.probablePriceOfAllotment = one] : one \in Sample(8) }
        \cup { [ZeroPricevolumeIndicatorMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroPricevolumeIndicatorMessage EXCEPT !.bestSellingPrice = one] : one \in Sample(8) }
        \cup { [ZeroPricevolumeIndicatorMessage EXCEPT !.bestPurchasingPrice = one] : one \in Sample(8) }
        \cup { [ZeroPricevolumeIndicatorMessage EXCEPT !.typeOfCrossTrading = one] : one \in Sample(1) }

(***************************************************************************)
(* Consolidated Execution Of Orders Message: 52 bytes                      *)
(***************************************************************************)

ConsolidatedExecutionOfOrdersMessage ==
    [ instrumentNumber            : Sample(4),
      origin                      : Sample(1),
      date                        : Sample(8),
      consecutiveNumber           : Sample(8),
      volume                      : Sample(8),
      consecutiveNumberOfTheTrade : Sample(8),
      executionPrice              : Sample(8),
      indicator                   : Sample(1),
      setsPrice                   : Sample(1),
      participant                 : Sample(5) ]

EncodeConsolidatedExecutionOfOrdersMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.date
        \o message.consecutiveNumber
        \o message.volume
        \o message.consecutiveNumberOfTheTrade
        \o message.executionPrice
        \o message.indicator
        \o message.setsPrice
        \o message.participant

DecodeConsolidatedExecutionOfOrdersMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET date == ReadBytes(origin.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET consecutiveNumber == ReadBytes(date.rest, 8) IN IF ~consecutiveNumber.ok THEN Fail ELSE
    LET volume == ReadBytes(consecutiveNumber.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET consecutiveNumberOfTheTrade == ReadBytes(volume.rest, 8) IN IF ~consecutiveNumberOfTheTrade.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(consecutiveNumberOfTheTrade.rest, 8) IN IF ~executionPrice.ok THEN Fail ELSE
    LET indicator == ReadBytes(executionPrice.rest, 1) IN IF ~indicator.ok THEN Fail ELSE
    LET setsPrice == ReadBytes(indicator.rest, 1) IN IF ~setsPrice.ok THEN Fail ELSE
    LET participant == ReadBytes(setsPrice.rest, 5) IN IF ~participant.ok THEN Fail ELSE
    Ok([ instrumentNumber            |-> instrumentNumber.value,
         origin                      |-> origin.value,
         date                        |-> date.value,
         consecutiveNumber           |-> consecutiveNumber.value,
         volume                      |-> volume.value,
         consecutiveNumberOfTheTrade |-> consecutiveNumberOfTheTrade.value,
         executionPrice              |-> executionPrice.value,
         indicator                   |-> indicator.value,
         setsPrice                   |-> setsPrice.value,
         participant                 |-> participant.value ], participant.rest)

ZeroConsolidatedExecutionOfOrdersMessage ==
    [ instrumentNumber            |-> [i \in 1 .. 4 |-> 0],
      origin                      |-> [i \in 1 .. 1 |-> 0],
      date                        |-> [i \in 1 .. 8 |-> 0],
      consecutiveNumber           |-> [i \in 1 .. 8 |-> 0],
      volume                      |-> [i \in 1 .. 8 |-> 0],
      consecutiveNumberOfTheTrade |-> [i \in 1 .. 8 |-> 0],
      executionPrice              |-> [i \in 1 .. 8 |-> 0],
      indicator                   |-> [i \in 1 .. 1 |-> 0],
      setsPrice                   |-> [i \in 1 .. 1 |-> 0],
      participant                 |-> [i \in 1 .. 5 |-> 0] ]

(* Consolidated Execution Of Orders Message at zero, then each field in turn at the values it is checked at *)
CheckedConsolidatedExecutionOfOrdersMessage ==
    { ZeroConsolidatedExecutionOfOrdersMessage }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.consecutiveNumber = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.consecutiveNumberOfTheTrade = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.executionPrice = one] : one \in Sample(8) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.indicator = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.setsPrice = one] : one \in Sample(1) }
        \cup { [ZeroConsolidatedExecutionOfOrdersMessage EXCEPT !.participant = one] : one \in Sample(5) }

(***************************************************************************)
(* Registration Of Order Message: 43 bytes                                 *)
(***************************************************************************)

RegistrationOfOrderMessage ==
    [ instrumentNumber  : Sample(4),
      origin            : Sample(1),
      dateAndTime       : Sample(8),
      consecutiveNumber : Sample(8),
      direction         : Sample(1),
      volume            : Sample(8),
      price             : Sample(8),
      participant       : Sample(5) ]

EncodeRegistrationOfOrderMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.dateAndTime
        \o message.consecutiveNumber
        \o message.direction
        \o message.volume
        \o message.price
        \o message.participant

DecodeRegistrationOfOrderMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET dateAndTime == ReadBytes(origin.rest, 8) IN IF ~dateAndTime.ok THEN Fail ELSE
    LET consecutiveNumber == ReadBytes(dateAndTime.rest, 8) IN IF ~consecutiveNumber.ok THEN Fail ELSE
    LET direction == ReadBytes(consecutiveNumber.rest, 1) IN IF ~direction.ok THEN Fail ELSE
    LET volume == ReadBytes(direction.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET price == ReadBytes(volume.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET participant == ReadBytes(price.rest, 5) IN IF ~participant.ok THEN Fail ELSE
    Ok([ instrumentNumber  |-> instrumentNumber.value,
         origin            |-> origin.value,
         dateAndTime       |-> dateAndTime.value,
         consecutiveNumber |-> consecutiveNumber.value,
         direction         |-> direction.value,
         volume            |-> volume.value,
         price             |-> price.value,
         participant       |-> participant.value ], participant.rest)

ZeroRegistrationOfOrderMessage ==
    [ instrumentNumber  |-> [i \in 1 .. 4 |-> 0],
      origin            |-> [i \in 1 .. 1 |-> 0],
      dateAndTime       |-> [i \in 1 .. 8 |-> 0],
      consecutiveNumber |-> [i \in 1 .. 8 |-> 0],
      direction         |-> [i \in 1 .. 1 |-> 0],
      volume            |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 8 |-> 0],
      participant       |-> [i \in 1 .. 5 |-> 0] ]

(* Registration Of Order Message at zero, then each field in turn at the values it is checked at *)
CheckedRegistrationOfOrderMessage ==
    { ZeroRegistrationOfOrderMessage }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.dateAndTime = one] : one \in Sample(8) }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.consecutiveNumber = one] : one \in Sample(8) }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.direction = one] : one \in Sample(1) }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroRegistrationOfOrderMessage EXCEPT !.participant = one] : one \in Sample(5) }

(***************************************************************************)
(* Cancellations Of Orders Message: 21 bytes                               *)
(***************************************************************************)

CancellationsOfOrdersMessage ==
    [ instrumentNumber  : Sample(4),
      origin            : Sample(1),
      date              : Sample(8),
      consecutiveNumber : Sample(8) ]

EncodeCancellationsOfOrdersMessage(message) ==
    message.instrumentNumber
        \o message.origin
        \o message.date
        \o message.consecutiveNumber

DecodeCancellationsOfOrdersMessage(bytes) ==
    LET instrumentNumber == ReadBytes(bytes, 4) IN IF ~instrumentNumber.ok THEN Fail ELSE
    LET origin == ReadBytes(instrumentNumber.rest, 1) IN IF ~origin.ok THEN Fail ELSE
    LET date == ReadBytes(origin.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET consecutiveNumber == ReadBytes(date.rest, 8) IN IF ~consecutiveNumber.ok THEN Fail ELSE
    Ok([ instrumentNumber  |-> instrumentNumber.value,
         origin            |-> origin.value,
         date              |-> date.value,
         consecutiveNumber |-> consecutiveNumber.value ], consecutiveNumber.rest)

ZeroCancellationsOfOrdersMessage ==
    [ instrumentNumber  |-> [i \in 1 .. 4 |-> 0],
      origin            |-> [i \in 1 .. 1 |-> 0],
      date              |-> [i \in 1 .. 8 |-> 0],
      consecutiveNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Cancellations Of Orders Message at zero, then each field in turn at the values it is checked at *)
CheckedCancellationsOfOrdersMessage ==
    { ZeroCancellationsOfOrdersMessage }
        \cup { [ZeroCancellationsOfOrdersMessage EXCEPT !.instrumentNumber = one] : one \in Sample(4) }
        \cup { [ZeroCancellationsOfOrdersMessage EXCEPT !.origin = one] : one \in Sample(1) }
        \cup { [ZeroCancellationsOfOrdersMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroCancellationsOfOrdersMessage EXCEPT !.consecutiveNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

MutualFundsTradesMessageCode == 40  \* 0x28
OpeningOfContinuousAuctionsMessageCode == 41  \* 0x29
ExistenceOfBidsAtMidPriceMessageCode == 44  \* 0x2c
CatalogueOfDebtAndMetalsInstrumentsMessageCode == 46  \* 0x2e
CatalogSentForInstrumentsBelongingToMutualFundsMessageCode == 48  \* 0x30
WeightedAveragePriceMessageCode == 54  \* 0x36
SystemEventsMessageCode == 55  \* 0x37
ReferencePriceMessageCode == 56  \* 0x38
ChangesInStatusMessageCode == 57  \* 0x39
CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessageCode == 84  \* 0x54
CatalogSentForInstrumentsBelongingToCapitalTracsMessageCode == 91  \* 0x5b
ConsolidatedInavMessageCode == 93  \* 0x5d
CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessageCode == 104  \* 0x68
ProbablePriceOfAllocationMessageCode == 105  \* 0x69
RelationBetweenBmvbivaInstrumentsMessageCode == 106  \* 0x6a
EquitiesMarketTradesMessageCode == 112  \* 0x70
ConsolidatedTradeCancellationMessageCode == 113  \* 0x71
PricevolumeIndicatorMessageCode == 92  \* 0x5c
ConsolidatedExecutionOfOrdersMessageCode == 107  \* 0x6b
RegistrationOfOrderMessageCode == 110  \* 0x6e
CancellationsOfOrdersMessageCode == 117  \* 0x75

Payload ==
    [ tag : {MutualFundsTradesMessageCode}, body : MutualFundsTradesMessage ]
        \cup [ tag : {OpeningOfContinuousAuctionsMessageCode}, body : OpeningOfContinuousAuctionsMessage ]
        \cup [ tag : {ExistenceOfBidsAtMidPriceMessageCode}, body : ExistenceOfBidsAtMidPriceMessage ]
        \cup [ tag : {CatalogueOfDebtAndMetalsInstrumentsMessageCode}, body : CatalogueOfDebtAndMetalsInstrumentsMessage ]
        \cup [ tag : {CatalogSentForInstrumentsBelongingToMutualFundsMessageCode}, body : CatalogSentForInstrumentsBelongingToMutualFundsMessage ]
        \cup [ tag : {WeightedAveragePriceMessageCode}, body : WeightedAveragePriceMessage ]
        \cup [ tag : {SystemEventsMessageCode}, body : SystemEventsMessage ]
        \cup [ tag : {ReferencePriceMessageCode}, body : ReferencePriceMessage ]
        \cup [ tag : {ChangesInStatusMessageCode}, body : ChangesInStatusMessage ]
        \cup [ tag : {CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessageCode}, body : CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage ]
        \cup [ tag : {CatalogSentForInstrumentsBelongingToCapitalTracsMessageCode}, body : CatalogSentForInstrumentsBelongingToCapitalTracsMessage ]
        \cup [ tag : {ConsolidatedInavMessageCode}, body : ConsolidatedInavMessage ]
        \cup [ tag : {CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessageCode}, body : CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage ]
        \cup [ tag : {ProbablePriceOfAllocationMessageCode}, body : ProbablePriceOfAllocationMessage ]
        \cup [ tag : {RelationBetweenBmvbivaInstrumentsMessageCode}, body : RelationBetweenBmvbivaInstrumentsMessage ]
        \cup [ tag : {EquitiesMarketTradesMessageCode}, body : EquitiesMarketTradesMessage ]
        \cup [ tag : {ConsolidatedTradeCancellationMessageCode}, body : ConsolidatedTradeCancellationMessage ]
        \cup [ tag : {PricevolumeIndicatorMessageCode}, body : PricevolumeIndicatorMessage ]
        \cup [ tag : {ConsolidatedExecutionOfOrdersMessageCode}, body : ConsolidatedExecutionOfOrdersMessage ]
        \cup [ tag : {RegistrationOfOrderMessageCode}, body : RegistrationOfOrderMessage ]
        \cup [ tag : {CancellationsOfOrdersMessageCode}, body : CancellationsOfOrdersMessage ]

EncodePayload(message) ==
    CASE message.tag = MutualFundsTradesMessageCode -> EncodeMutualFundsTradesMessage(message.body)
      [] message.tag = OpeningOfContinuousAuctionsMessageCode -> EncodeOpeningOfContinuousAuctionsMessage(message.body)
      [] message.tag = ExistenceOfBidsAtMidPriceMessageCode -> EncodeExistenceOfBidsAtMidPriceMessage(message.body)
      [] message.tag = CatalogueOfDebtAndMetalsInstrumentsMessageCode -> EncodeCatalogueOfDebtAndMetalsInstrumentsMessage(message.body)
      [] message.tag = CatalogSentForInstrumentsBelongingToMutualFundsMessageCode -> EncodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(message.body)
      [] message.tag = WeightedAveragePriceMessageCode -> EncodeWeightedAveragePriceMessage(message.body)
      [] message.tag = SystemEventsMessageCode -> EncodeSystemEventsMessage(message.body)
      [] message.tag = ReferencePriceMessageCode -> EncodeReferencePriceMessage(message.body)
      [] message.tag = ChangesInStatusMessageCode -> EncodeChangesInStatusMessage(message.body)
      [] message.tag = CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessageCode -> EncodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(message.body)
      [] message.tag = CatalogSentForInstrumentsBelongingToCapitalTracsMessageCode -> EncodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(message.body)
      [] message.tag = ConsolidatedInavMessageCode -> EncodeConsolidatedInavMessage(message.body)
      [] message.tag = CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessageCode -> EncodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(message.body)
      [] message.tag = ProbablePriceOfAllocationMessageCode -> EncodeProbablePriceOfAllocationMessage(message.body)
      [] message.tag = RelationBetweenBmvbivaInstrumentsMessageCode -> EncodeRelationBetweenBmvbivaInstrumentsMessage(message.body)
      [] message.tag = EquitiesMarketTradesMessageCode -> EncodeEquitiesMarketTradesMessage(message.body)
      [] message.tag = ConsolidatedTradeCancellationMessageCode -> EncodeConsolidatedTradeCancellationMessage(message.body)
      [] message.tag = PricevolumeIndicatorMessageCode -> EncodePricevolumeIndicatorMessage(message.body)
      [] message.tag = ConsolidatedExecutionOfOrdersMessageCode -> EncodeConsolidatedExecutionOfOrdersMessage(message.body)
      [] message.tag = RegistrationOfOrderMessageCode -> EncodeRegistrationOfOrderMessage(message.body)
      [] message.tag = CancellationsOfOrdersMessageCode -> EncodeCancellationsOfOrdersMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = MutualFundsTradesMessageCode -> DecodeMutualFundsTradesMessage(bytes)
              [] tag = OpeningOfContinuousAuctionsMessageCode -> DecodeOpeningOfContinuousAuctionsMessage(bytes)
              [] tag = ExistenceOfBidsAtMidPriceMessageCode -> DecodeExistenceOfBidsAtMidPriceMessage(bytes)
              [] tag = CatalogueOfDebtAndMetalsInstrumentsMessageCode -> DecodeCatalogueOfDebtAndMetalsInstrumentsMessage(bytes)
              [] tag = CatalogSentForInstrumentsBelongingToMutualFundsMessageCode -> DecodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(bytes)
              [] tag = WeightedAveragePriceMessageCode -> DecodeWeightedAveragePriceMessage(bytes)
              [] tag = SystemEventsMessageCode -> DecodeSystemEventsMessage(bytes)
              [] tag = ReferencePriceMessageCode -> DecodeReferencePriceMessage(bytes)
              [] tag = ChangesInStatusMessageCode -> DecodeChangesInStatusMessage(bytes)
              [] tag = CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessageCode -> DecodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(bytes)
              [] tag = CatalogSentForInstrumentsBelongingToCapitalTracsMessageCode -> DecodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(bytes)
              [] tag = ConsolidatedInavMessageCode -> DecodeConsolidatedInavMessage(bytes)
              [] tag = CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessageCode -> DecodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(bytes)
              [] tag = ProbablePriceOfAllocationMessageCode -> DecodeProbablePriceOfAllocationMessage(bytes)
              [] tag = RelationBetweenBmvbivaInstrumentsMessageCode -> DecodeRelationBetweenBmvbivaInstrumentsMessage(bytes)
              [] tag = EquitiesMarketTradesMessageCode -> DecodeEquitiesMarketTradesMessage(bytes)
              [] tag = ConsolidatedTradeCancellationMessageCode -> DecodeConsolidatedTradeCancellationMessage(bytes)
              [] tag = PricevolumeIndicatorMessageCode -> DecodePricevolumeIndicatorMessage(bytes)
              [] tag = ConsolidatedExecutionOfOrdersMessageCode -> DecodeConsolidatedExecutionOfOrdersMessage(bytes)
              [] tag = RegistrationOfOrderMessageCode -> DecodeRegistrationOfOrderMessage(bytes)
              [] tag = CancellationsOfOrdersMessageCode -> DecodeCancellationsOfOrdersMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> MutualFundsTradesMessageCode, body |-> ZeroMutualFundsTradesMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> MutualFundsTradesMessageCode, body |-> one] : one \in CheckedMutualFundsTradesMessage }
        \cup { [tag |-> OpeningOfContinuousAuctionsMessageCode, body |-> one] : one \in CheckedOpeningOfContinuousAuctionsMessage }
        \cup { [tag |-> ExistenceOfBidsAtMidPriceMessageCode, body |-> one] : one \in CheckedExistenceOfBidsAtMidPriceMessage }
        \cup { [tag |-> CatalogueOfDebtAndMetalsInstrumentsMessageCode, body |-> one] : one \in CheckedCatalogueOfDebtAndMetalsInstrumentsMessage }
        \cup { [tag |-> CatalogSentForInstrumentsBelongingToMutualFundsMessageCode, body |-> one] : one \in CheckedCatalogSentForInstrumentsBelongingToMutualFundsMessage }
        \cup { [tag |-> WeightedAveragePriceMessageCode, body |-> one] : one \in CheckedWeightedAveragePriceMessage }
        \cup { [tag |-> SystemEventsMessageCode, body |-> one] : one \in CheckedSystemEventsMessage }
        \cup { [tag |-> ReferencePriceMessageCode, body |-> one] : one \in CheckedReferencePriceMessage }
        \cup { [tag |-> ChangesInStatusMessageCode, body |-> one] : one \in CheckedChangesInStatusMessage }
        \cup { [tag |-> CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessageCode, body |-> one] : one \in CheckedCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage }
        \cup { [tag |-> CatalogSentForInstrumentsBelongingToCapitalTracsMessageCode, body |-> one] : one \in CheckedCatalogSentForInstrumentsBelongingToCapitalTracsMessage }
        \cup { [tag |-> ConsolidatedInavMessageCode, body |-> one] : one \in CheckedConsolidatedInavMessage }
        \cup { [tag |-> CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessageCode, body |-> one] : one \in CheckedCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage }
        \cup { [tag |-> ProbablePriceOfAllocationMessageCode, body |-> one] : one \in CheckedProbablePriceOfAllocationMessage }
        \cup { [tag |-> RelationBetweenBmvbivaInstrumentsMessageCode, body |-> one] : one \in CheckedRelationBetweenBmvbivaInstrumentsMessage }
        \cup { [tag |-> EquitiesMarketTradesMessageCode, body |-> one] : one \in CheckedEquitiesMarketTradesMessage }
        \cup { [tag |-> ConsolidatedTradeCancellationMessageCode, body |-> one] : one \in CheckedConsolidatedTradeCancellationMessage }
        \cup { [tag |-> PricevolumeIndicatorMessageCode, body |-> one] : one \in CheckedPricevolumeIndicatorMessage }
        \cup { [tag |-> ConsolidatedExecutionOfOrdersMessageCode, body |-> one] : one \in CheckedConsolidatedExecutionOfOrdersMessage }
        \cup { [tag |-> RegistrationOfOrderMessageCode, body |-> one] : one \in CheckedRegistrationOfOrderMessage }
        \cup { [tag |-> CancellationsOfOrdersMessageCode, body |-> one] : one \in CheckedCancellationsOfOrdersMessage }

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
    { [ZeroMessageBlock EXCEPT !.payload = [tag |-> MutualFundsTradesMessageCode, body |-> ZeroMutualFundsTradesMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> OpeningOfContinuousAuctionsMessageCode, body |-> ZeroOpeningOfContinuousAuctionsMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ExistenceOfBidsAtMidPriceMessageCode, body |-> ZeroExistenceOfBidsAtMidPriceMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> CatalogueOfDebtAndMetalsInstrumentsMessageCode, body |-> ZeroCatalogueOfDebtAndMetalsInstrumentsMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> CatalogSentForInstrumentsBelongingToMutualFundsMessageCode, body |-> ZeroCatalogSentForInstrumentsBelongingToMutualFundsMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> WeightedAveragePriceMessageCode, body |-> ZeroWeightedAveragePriceMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> SystemEventsMessageCode, body |-> ZeroSystemEventsMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ReferencePriceMessageCode, body |-> ZeroReferencePriceMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ChangesInStatusMessageCode, body |-> ZeroChangesInStatusMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessageCode, body |-> ZeroCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> CatalogSentForInstrumentsBelongingToCapitalTracsMessageCode, body |-> ZeroCatalogSentForInstrumentsBelongingToCapitalTracsMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ConsolidatedInavMessageCode, body |-> ZeroConsolidatedInavMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessageCode, body |-> ZeroCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ProbablePriceOfAllocationMessageCode, body |-> ZeroProbablePriceOfAllocationMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> RelationBetweenBmvbivaInstrumentsMessageCode, body |-> ZeroRelationBetweenBmvbivaInstrumentsMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> EquitiesMarketTradesMessageCode, body |-> ZeroEquitiesMarketTradesMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ConsolidatedTradeCancellationMessageCode, body |-> ZeroConsolidatedTradeCancellationMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> PricevolumeIndicatorMessageCode, body |-> ZeroPricevolumeIndicatorMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> ConsolidatedExecutionOfOrdersMessageCode, body |-> ZeroConsolidatedExecutionOfOrdersMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> RegistrationOfOrderMessageCode, body |-> ZeroRegistrationOfOrderMessage]],
      [ZeroMessageBlock EXCEPT !.payload = [tag |-> CancellationsOfOrdersMessageCode, body |-> ZeroCancellationsOfOrdersMessage]] }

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

(* Every Mutual Funds Trades Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMutualFundsTradesMessage ==
    \A message \in CheckedMutualFundsTradesMessage :
        LET read == DecodeMutualFundsTradesMessage(EncodeMutualFundsTradesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Opening Of Continuous Auctions Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpeningOfContinuousAuctionsMessage ==
    \A message \in CheckedOpeningOfContinuousAuctionsMessage :
        LET read == DecodeOpeningOfContinuousAuctionsMessage(EncodeOpeningOfContinuousAuctionsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Existence Of Bids At Mid Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExistenceOfBidsAtMidPriceMessage ==
    \A message \in CheckedExistenceOfBidsAtMidPriceMessage :
        LET read == DecodeExistenceOfBidsAtMidPriceMessage(EncodeExistenceOfBidsAtMidPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Catalogue Of Debt And Metals Instruments Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCatalogueOfDebtAndMetalsInstrumentsMessage ==
    \A message \in CheckedCatalogueOfDebtAndMetalsInstrumentsMessage :
        LET read == DecodeCatalogueOfDebtAndMetalsInstrumentsMessage(EncodeCatalogueOfDebtAndMetalsInstrumentsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Catalog Sent For Instruments Belonging To Mutual Funds Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCatalogSentForInstrumentsBelongingToMutualFundsMessage ==
    \A message \in CheckedCatalogSentForInstrumentsBelongingToMutualFundsMessage :
        LET read == DecodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(EncodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Weighted Average Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripWeightedAveragePriceMessage ==
    \A message \in CheckedWeightedAveragePriceMessage :
        LET read == DecodeWeightedAveragePriceMessage(EncodeWeightedAveragePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Events Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventsMessage ==
    \A message \in CheckedSystemEventsMessage :
        LET read == DecodeSystemEventsMessage(EncodeSystemEventsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reference Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReferencePriceMessage ==
    \A message \in CheckedReferencePriceMessage :
        LET read == DecodeReferencePriceMessage(EncodeReferencePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Changes In Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChangesInStatusMessage ==
    \A message \in CheckedChangesInStatusMessage :
        LET read == DecodeChangesInStatusMessage(EncodeChangesInStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Catalog For Instruments Belonging To The Capital Warrants Market Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage ==
    \A message \in CheckedCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage :
        LET read == DecodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(EncodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Catalog Sent For Instruments Belonging To Capital Tracs Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCatalogSentForInstrumentsBelongingToCapitalTracsMessage ==
    \A message \in CheckedCatalogSentForInstrumentsBelongingToCapitalTracsMessage :
        LET read == DecodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(EncodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Inav Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedInavMessage ==
    \A message \in CheckedConsolidatedInavMessage :
        LET read == DecodeConsolidatedInavMessage(EncodeConsolidatedInavMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Catalog For Instruments Belonging To The Local And Global Stock Market Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage ==
    \A message \in CheckedCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage :
        LET read == DecodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(EncodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Probable Price Of Allocation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripProbablePriceOfAllocationMessage ==
    \A message \in CheckedProbablePriceOfAllocationMessage :
        LET read == DecodeProbablePriceOfAllocationMessage(EncodeProbablePriceOfAllocationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Relation Between Bmvbiva Instruments Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRelationBetweenBmvbivaInstrumentsMessage ==
    \A message \in CheckedRelationBetweenBmvbivaInstrumentsMessage :
        LET read == DecodeRelationBetweenBmvbivaInstrumentsMessage(EncodeRelationBetweenBmvbivaInstrumentsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Equities Market Trades Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEquitiesMarketTradesMessage ==
    \A message \in CheckedEquitiesMarketTradesMessage :
        LET read == DecodeEquitiesMarketTradesMessage(EncodeEquitiesMarketTradesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedTradeCancellationMessage ==
    \A message \in CheckedConsolidatedTradeCancellationMessage :
        LET read == DecodeConsolidatedTradeCancellationMessage(EncodeConsolidatedTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Pricevolume Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPricevolumeIndicatorMessage ==
    \A message \in CheckedPricevolumeIndicatorMessage :
        LET read == DecodePricevolumeIndicatorMessage(EncodePricevolumeIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Consolidated Execution Of Orders Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConsolidatedExecutionOfOrdersMessage ==
    \A message \in CheckedConsolidatedExecutionOfOrdersMessage :
        LET read == DecodeConsolidatedExecutionOfOrdersMessage(EncodeConsolidatedExecutionOfOrdersMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Registration Of Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRegistrationOfOrderMessage ==
    \A message \in CheckedRegistrationOfOrderMessage :
        LET read == DecodeRegistrationOfOrderMessage(EncodeRegistrationOfOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancellations Of Orders Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancellationsOfOrdersMessage ==
    \A message \in CheckedCancellationsOfOrdersMessage :
        LET read == DecodeCancellationsOfOrdersMessage(EncodeCancellationsOfOrdersMessage(message))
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

(* Mutual Funds Trades Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMutualFundsTradesMessage ==
    << [ value |-> [ instrumentNumber       |-> Placed(1, 4),
                     origin                 |-> Placed(5, 1),
                     dateOfTheTrade         |-> Placed(6, 8),
                     price                  |-> Placed(14, 8),
                     bookValue              |-> Placed(22, 8),
                     numberOfSalesTrades    |-> Placed(30, 4),
                     salesVolume            |-> Placed(34, 8),
                     numberOfPurchaseTrades |-> Placed(42, 4),
                     purchaseVolume         |-> Placed(46, 8) ],
         sent  |-> Placed(1, 53) ] >>

(* Mutual Funds Trades Message writes every byte where the model places it, and reads it from there *)
LayoutMutualFundsTradesMessage ==
    \A at \in DOMAIN LaidMutualFundsTradesMessage :
        LET laid == LaidMutualFundsTradesMessage[at]
            read == DecodeMutualFundsTradesMessage(laid.sent)
        IN  /\ EncodeMutualFundsTradesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Opening Of Continuous Auctions Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpeningOfContinuousAuctionsMessage ==
    << [ value |-> [ instrumentNumber          |-> Placed(1, 4),
                     origin                    |-> Placed(5, 1),
                     auctionSessionStartupTime |-> Placed(6, 8),
                     auctionSessionEndTime     |-> Placed(14, 8) ],
         sent  |-> Placed(1, 21) ] >>

(* Opening Of Continuous Auctions Message writes every byte where the model places it, and reads it from there *)
LayoutOpeningOfContinuousAuctionsMessage ==
    \A at \in DOMAIN LaidOpeningOfContinuousAuctionsMessage :
        LET laid == LaidOpeningOfContinuousAuctionsMessage[at]
            read == DecodeOpeningOfContinuousAuctionsMessage(laid.sent)
        IN  /\ EncodeOpeningOfContinuousAuctionsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Existence Of Bids At Mid Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExistenceOfBidsAtMidPriceMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     origin           |-> Placed(5, 1),
                     bidsExisting     |-> Placed(6, 1) ],
         sent  |-> Placed(1, 6) ] >>

(* Existence Of Bids At Mid Price Message writes every byte where the model places it, and reads it from there *)
LayoutExistenceOfBidsAtMidPriceMessage ==
    \A at \in DOMAIN LaidExistenceOfBidsAtMidPriceMessage :
        LET laid == LaidExistenceOfBidsAtMidPriceMessage[at]
            read == DecodeExistenceOfBidsAtMidPriceMessage(laid.sent)
        IN  /\ EncodeExistenceOfBidsAtMidPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Catalogue Of Debt And Metals Instruments Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCatalogueOfDebtAndMetalsInstrumentsMessage ==
    << [ value |-> [ numberOfTheInstrument |-> Placed(1, 4),
                     origin                |-> Placed(5, 1),
                     typeOfValue           |-> Placed(6, 2),
                     issuingCompany        |-> Placed(8, 7),
                     issuance              |-> Placed(15, 6),
                     dateOfIssuance        |-> Placed(21, 8),
                     dateOfMaturity        |-> Placed(29, 8),
                     priceRateOfReference  |-> Placed(37, 8),
                     dateOfReference       |-> Placed(45, 8),
                     reference             |-> Placed(53, 1),
                     termDays              |-> Placed(54, 2),
                     couponPeriod          |-> Placed(56, 2),
                     isin                  |-> Placed(58, 12),
                     market                |-> Placed(70, 1),
                     currentNominalValue   |-> Placed(71, 8),
                     originalNominalValue  |-> Placed(79, 8),
                     outstandingShares     |-> Placed(87, 8),
                     amountPlaced          |-> Placed(95, 8),
                     tradesRatePrice       |-> Placed(103, 1) ],
         sent  |-> Placed(1, 103) ] >>

(* Catalogue Of Debt And Metals Instruments Message writes every byte where the model places it, and reads it from there *)
LayoutCatalogueOfDebtAndMetalsInstrumentsMessage ==
    \A at \in DOMAIN LaidCatalogueOfDebtAndMetalsInstrumentsMessage :
        LET laid == LaidCatalogueOfDebtAndMetalsInstrumentsMessage[at]
            read == DecodeCatalogueOfDebtAndMetalsInstrumentsMessage(laid.sent)
        IN  /\ EncodeCatalogueOfDebtAndMetalsInstrumentsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Catalog Sent For Instruments Belonging To Mutual Funds Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCatalogSentForInstrumentsBelongingToMutualFundsMessage ==
    << [ value |-> [ numberOfTheInstrument |-> Placed(1, 4),
                     origin                |-> Placed(5, 1),
                     typeOfValue           |-> Placed(6, 2),
                     issuingCompany        |-> Placed(8, 7),
                     series                |-> Placed(15, 6),
                     sector                |-> Placed(21, 1),
                     subSector             |-> Placed(22, 1),
                     industry              |-> Placed(23, 1),
                     subIndustry           |-> Placed(24, 1),
                     tradingCompany        |-> Placed(25, 10),
                     referencePrice        |-> Placed(35, 8),
                     referenceDate         |-> Placed(43, 8),
                     reference             |-> Placed(51, 1),
                     isin                  |-> Placed(52, 12),
                     rating                |-> Placed(64, 15) ],
         sent  |-> Placed(1, 78) ] >>

(* Catalog Sent For Instruments Belonging To Mutual Funds Message writes every byte where the model places it, and reads it from there *)
LayoutCatalogSentForInstrumentsBelongingToMutualFundsMessage ==
    \A at \in DOMAIN LaidCatalogSentForInstrumentsBelongingToMutualFundsMessage :
        LET laid == LaidCatalogSentForInstrumentsBelongingToMutualFundsMessage[at]
            read == DecodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(laid.sent)
        IN  /\ EncodeCatalogSentForInstrumentsBelongingToMutualFundsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Weighted Average Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidWeightedAveragePriceMessage ==
    << [ value |-> [ instrumentNumber     |-> Placed(1, 4),
                     origin               |-> Placed(5, 1),
                     weightedAveragePrice |-> Placed(6, 8),
                     volatility           |-> Placed(14, 8) ],
         sent  |-> Placed(1, 21) ] >>

(* Weighted Average Price Message writes every byte where the model places it, and reads it from there *)
LayoutWeightedAveragePriceMessage ==
    \A at \in DOMAIN LaidWeightedAveragePriceMessage :
        LET laid == LaidWeightedAveragePriceMessage[at]
            read == DecodeWeightedAveragePriceMessage(laid.sent)
        IN  /\ EncodeWeightedAveragePriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Events Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventsMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     origin           |-> Placed(5, 1),
                     codeOfEvent      |-> Placed(6, 1),
                     market           |-> Placed(7, 1),
                     sendTime         |-> Placed(8, 8),
                     endTime          |-> Placed(16, 8),
                     group            |-> Placed(24, 8) ],
         sent  |-> Placed(1, 31) ] >>

(* System Events Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventsMessage ==
    \A at \in DOMAIN LaidSystemEventsMessage :
        LET laid == LaidSystemEventsMessage[at]
            read == DecodeSystemEventsMessage(laid.sent)
        IN  /\ EncodeSystemEventsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reference Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReferencePriceMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     origin           |-> Placed(5, 1),
                     price            |-> Placed(6, 8),
                     priceType        |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Reference Price Message writes every byte where the model places it, and reads it from there *)
LayoutReferencePriceMessage ==
    \A at \in DOMAIN LaidReferencePriceMessage :
        LET laid == LaidReferencePriceMessage[at]
            read == DecodeReferencePriceMessage(laid.sent)
        IN  /\ EncodeReferencePriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Changes In Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidChangesInStatusMessage ==
    << [ value |-> [ instrumentNumber |-> Placed(1, 4),
                     origin           |-> Placed(5, 1),
                     status           |-> Placed(6, 1),
                     reason           |-> Placed(7, 1) ],
         sent  |-> Placed(1, 7) ] >>

(* Changes In Status Message writes every byte where the model places it, and reads it from there *)
LayoutChangesInStatusMessage ==
    \A at \in DOMAIN LaidChangesInStatusMessage :
        LET laid == LaidChangesInStatusMessage[at]
            read == DecodeChangesInStatusMessage(laid.sent)
        IN  /\ EncodeChangesInStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Catalog For Instruments Belonging To The Capital Warrants Market Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage ==
    << [ value |-> [ numberOfTheInstrument |-> Placed(1, 4),
                     origin                |-> Placed(5, 1),
                     typeOfValue           |-> Placed(6, 2),
                     issuingCompany        |-> Placed(8, 7),
                     series                |-> Placed(15, 6),
                     typeOfWarrant         |-> Placed(21, 1),
                     dateOfMaturity        |-> Placed(22, 8),
                     priceOfExercise       |-> Placed(30, 8),
                     referencePrice        |-> Placed(38, 8),
                     referenceDate         |-> Placed(46, 8),
                     reference             |-> Placed(54, 1),
                     isin                  |-> Placed(55, 12) ],
         sent  |-> Placed(1, 66) ] >>

(* Catalog For Instruments Belonging To The Capital Warrants Market Message writes every byte where the model places it, and reads it from there *)
LayoutCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage ==
    \A at \in DOMAIN LaidCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage :
        LET laid == LaidCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage[at]
            read == DecodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(laid.sent)
        IN  /\ EncodeCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Catalog Sent For Instruments Belonging To Capital Tracs Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCatalogSentForInstrumentsBelongingToCapitalTracsMessage ==
    << [ value |-> [ numberOfTheTrac          |-> Placed(1, 4),
                     origin                   |-> Placed(5, 1),
                     nameOfTheTrac            |-> Placed(6, 8),
                     underlyingIssuingCompany |-> Placed(14, 7),
                     underlyingSeries         |-> Placed(21, 6),
                     securities               |-> Placed(27, 8),
                     excludedSecurities       |-> Placed(35, 8),
                     price                    |-> Placed(43, 8),
                     componentInCash          |-> Placed(51, 8),
                     excludedValue            |-> Placed(59, 8),
                     numberOfCertificates     |-> Placed(67, 8),
                     theoreticalPrice         |-> Placed(75, 8) ],
         sent  |-> Placed(1, 82) ] >>

(* Catalog Sent For Instruments Belonging To Capital Tracs Message writes every byte where the model places it, and reads it from there *)
LayoutCatalogSentForInstrumentsBelongingToCapitalTracsMessage ==
    \A at \in DOMAIN LaidCatalogSentForInstrumentsBelongingToCapitalTracsMessage :
        LET laid == LaidCatalogSentForInstrumentsBelongingToCapitalTracsMessage[at]
            read == DecodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(laid.sent)
        IN  /\ EncodeCatalogSentForInstrumentsBelongingToCapitalTracsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Inav Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedInavMessage ==
    << [ value |-> [ numberOfTheTrac         |-> Placed(1, 4),
                     origin                  |-> Placed(5, 1),
                     currentTheoreticalPrice |-> Placed(6, 8) ],
         sent  |-> Placed(1, 13) ] >>

(* Consolidated Inav Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedInavMessage ==
    \A at \in DOMAIN LaidConsolidatedInavMessage :
        LET laid == LaidConsolidatedInavMessage[at]
            read == DecodeConsolidatedInavMessage(laid.sent)
        IN  /\ EncodeConsolidatedInavMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Catalog For Instruments Belonging To The Local And Global Stock Market Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage ==
    << [ value |-> [ mseInstrumentNumber     |-> Placed(1, 4),
                     valueOfType             |-> Placed(5, 2),
                     issuingCompany          |-> Placed(7, 7),
                     series                  |-> Placed(14, 6),
                     lastPrice               |-> Placed(20, 8),
                     pppWeightedAveragePrice |-> Placed(28, 8),
                     referenceDate           |-> Placed(36, 8),
                     reference               |-> Placed(44, 1),
                     couponInEffect          |-> Placed(45, 2),
                     marketability           |-> Placed(47, 1),
                     numericalMarketability  |-> Placed(48, 4),
                     isin                    |-> Placed(52, 12),
                     market                  |-> Placed(64, 1),
                     registeredValues        |-> Placed(65, 8),
                     exchange                |-> Placed(73, 1) ],
         sent  |-> Placed(1, 73) ] >>

(* Catalog For Instruments Belonging To The Local And Global Stock Market Message writes every byte where the model places it, and reads it from there *)
LayoutCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage ==
    \A at \in DOMAIN LaidCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage :
        LET laid == LaidCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage[at]
            read == DecodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(laid.sent)
        IN  /\ EncodeCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Probable Price Of Allocation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidProbablePriceOfAllocationMessage ==
    << [ value |-> [ instrumentNumber          |-> Placed(1, 4),
                     origin                    |-> Placed(5, 1),
                     probablePriceOfAllocation |-> Placed(6, 8),
                     volume                    |-> Placed(14, 8) ],
         sent  |-> Placed(1, 21) ] >>

(* Probable Price Of Allocation Message writes every byte where the model places it, and reads it from there *)
LayoutProbablePriceOfAllocationMessage ==
    \A at \in DOMAIN LaidProbablePriceOfAllocationMessage :
        LET laid == LaidProbablePriceOfAllocationMessage[at]
            read == DecodeProbablePriceOfAllocationMessage(laid.sent)
        IN  /\ EncodeProbablePriceOfAllocationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Relation Between Bmvbiva Instruments Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRelationBetweenBmvbivaInstrumentsMessage ==
    << [ value |-> [ numberOfTheBmvInstrument |-> Placed(1, 4),
                     bivaInstrument           |-> Placed(5, 4),
                     typeOfTrading            |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Relation Between Bmvbiva Instruments Message writes every byte where the model places it, and reads it from there *)
LayoutRelationBetweenBmvbivaInstrumentsMessage ==
    \A at \in DOMAIN LaidRelationBetweenBmvbivaInstrumentsMessage :
        LET laid == LaidRelationBetweenBmvbivaInstrumentsMessage[at]
            read == DecodeRelationBetweenBmvbivaInstrumentsMessage(laid.sent)
        IN  /\ EncodeRelationBetweenBmvbivaInstrumentsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Equities Market Trades Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEquitiesMarketTradesMessage ==
    << [ value |-> [ instrumentNumber            |-> Placed(1, 4),
                     origin                      |-> Placed(5, 1),
                     timeOfTheTrade              |-> Placed(6, 8),
                     volume                      |-> Placed(14, 8),
                     price                       |-> Placed(22, 8),
                     typeOfAgreement             |-> Placed(30, 1),
                     consecutiveNumberOfTheTrade |-> Placed(31, 8),
                     setsPrice                   |-> Placed(39, 1),
                     typeOfTrading               |-> Placed(40, 1),
                     amount                      |-> Placed(41, 8),
                     purchases                   |-> Placed(49, 5),
                     sells                       |-> Placed(54, 5),
                     settlement                  |-> Placed(59, 1),
                     auctionIndicator            |-> Placed(60, 1),
                     indicator                   |-> Placed(61, 1) ],
         sent  |-> Placed(1, 61) ] >>

(* Equities Market Trades Message writes every byte where the model places it, and reads it from there *)
LayoutEquitiesMarketTradesMessage ==
    \A at \in DOMAIN LaidEquitiesMarketTradesMessage :
        LET laid == LaidEquitiesMarketTradesMessage[at]
            read == DecodeEquitiesMarketTradesMessage(laid.sent)
        IN  /\ EncodeEquitiesMarketTradesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedTradeCancellationMessage ==
    << [ value |-> [ instrumentNumber            |-> Placed(1, 4),
                     origin                      |-> Placed(5, 1),
                     consecutiveNumberOfTheTrade |-> Placed(6, 8) ],
         sent  |-> Placed(1, 13) ] >>

(* Consolidated Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedTradeCancellationMessage ==
    \A at \in DOMAIN LaidConsolidatedTradeCancellationMessage :
        LET laid == LaidConsolidatedTradeCancellationMessage[at]
            read == DecodeConsolidatedTradeCancellationMessage(laid.sent)
        IN  /\ EncodeConsolidatedTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Pricevolume Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPricevolumeIndicatorMessage ==
    << [ value |-> [ instrumentNumber         |-> Placed(1, 4),
                     origin                   |-> Placed(5, 1),
                     probablePriceOfAllotment |-> Placed(6, 8),
                     volume                   |-> Placed(14, 8),
                     bestSellingPrice         |-> Placed(22, 8),
                     bestPurchasingPrice      |-> Placed(30, 8),
                     typeOfCrossTrading       |-> Placed(38, 1) ],
         sent  |-> Placed(1, 38) ] >>

(* Pricevolume Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutPricevolumeIndicatorMessage ==
    \A at \in DOMAIN LaidPricevolumeIndicatorMessage :
        LET laid == LaidPricevolumeIndicatorMessage[at]
            read == DecodePricevolumeIndicatorMessage(laid.sent)
        IN  /\ EncodePricevolumeIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Consolidated Execution Of Orders Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConsolidatedExecutionOfOrdersMessage ==
    << [ value |-> [ instrumentNumber            |-> Placed(1, 4),
                     origin                      |-> Placed(5, 1),
                     date                        |-> Placed(6, 8),
                     consecutiveNumber           |-> Placed(14, 8),
                     volume                      |-> Placed(22, 8),
                     consecutiveNumberOfTheTrade |-> Placed(30, 8),
                     executionPrice              |-> Placed(38, 8),
                     indicator                   |-> Placed(46, 1),
                     setsPrice                   |-> Placed(47, 1),
                     participant                 |-> Placed(48, 5) ],
         sent  |-> Placed(1, 52) ] >>

(* Consolidated Execution Of Orders Message writes every byte where the model places it, and reads it from there *)
LayoutConsolidatedExecutionOfOrdersMessage ==
    \A at \in DOMAIN LaidConsolidatedExecutionOfOrdersMessage :
        LET laid == LaidConsolidatedExecutionOfOrdersMessage[at]
            read == DecodeConsolidatedExecutionOfOrdersMessage(laid.sent)
        IN  /\ EncodeConsolidatedExecutionOfOrdersMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Registration Of Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegistrationOfOrderMessage ==
    << [ value |-> [ instrumentNumber  |-> Placed(1, 4),
                     origin            |-> Placed(5, 1),
                     dateAndTime       |-> Placed(6, 8),
                     consecutiveNumber |-> Placed(14, 8),
                     direction         |-> Placed(22, 1),
                     volume            |-> Placed(23, 8),
                     price             |-> Placed(31, 8),
                     participant       |-> Placed(39, 5) ],
         sent  |-> Placed(1, 43) ] >>

(* Registration Of Order Message writes every byte where the model places it, and reads it from there *)
LayoutRegistrationOfOrderMessage ==
    \A at \in DOMAIN LaidRegistrationOfOrderMessage :
        LET laid == LaidRegistrationOfOrderMessage[at]
            read == DecodeRegistrationOfOrderMessage(laid.sent)
        IN  /\ EncodeRegistrationOfOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancellations Of Orders Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancellationsOfOrdersMessage ==
    << [ value |-> [ instrumentNumber  |-> Placed(1, 4),
                     origin            |-> Placed(5, 1),
                     date              |-> Placed(6, 8),
                     consecutiveNumber |-> Placed(14, 8) ],
         sent  |-> Placed(1, 21) ] >>

(* Cancellations Of Orders Message writes every byte where the model places it, and reads it from there *)
LayoutCancellationsOfOrdersMessage ==
    \A at \in DOMAIN LaidCancellationsOfOrdersMessage :
        LET laid == LaidCancellationsOfOrdersMessage[at]
            read == DecodeCancellationsOfOrdersMessage(laid.sent)
        IN  /\ EncodeCancellationsOfOrdersMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Block laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageBlock ==
    << [ value |-> [ payload |-> [tag |-> MutualFundsTradesMessageCode, body |-> LaidMutualFundsTradesMessage[1].value] ],
         sent  |-> <<0, 54, 40>> \o LaidMutualFundsTradesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OpeningOfContinuousAuctionsMessageCode, body |-> LaidOpeningOfContinuousAuctionsMessage[1].value] ],
         sent  |-> <<0, 22, 41>> \o LaidOpeningOfContinuousAuctionsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExistenceOfBidsAtMidPriceMessageCode, body |-> LaidExistenceOfBidsAtMidPriceMessage[1].value] ],
         sent  |-> <<0, 7, 44>> \o LaidExistenceOfBidsAtMidPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CatalogueOfDebtAndMetalsInstrumentsMessageCode, body |-> LaidCatalogueOfDebtAndMetalsInstrumentsMessage[1].value] ],
         sent  |-> <<0, 104, 46>> \o LaidCatalogueOfDebtAndMetalsInstrumentsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CatalogSentForInstrumentsBelongingToMutualFundsMessageCode, body |-> LaidCatalogSentForInstrumentsBelongingToMutualFundsMessage[1].value] ],
         sent  |-> <<0, 79, 48>> \o LaidCatalogSentForInstrumentsBelongingToMutualFundsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> WeightedAveragePriceMessageCode, body |-> LaidWeightedAveragePriceMessage[1].value] ],
         sent  |-> <<0, 22, 54>> \o LaidWeightedAveragePriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SystemEventsMessageCode, body |-> LaidSystemEventsMessage[1].value] ],
         sent  |-> <<0, 32, 55>> \o LaidSystemEventsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReferencePriceMessageCode, body |-> LaidReferencePriceMessage[1].value] ],
         sent  |-> <<0, 15, 56>> \o LaidReferencePriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ChangesInStatusMessageCode, body |-> LaidChangesInStatusMessage[1].value] ],
         sent  |-> <<0, 8, 57>> \o LaidChangesInStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessageCode, body |-> LaidCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage[1].value] ],
         sent  |-> <<0, 67, 84>> \o LaidCatalogForInstrumentsBelongingToTheCapitalWarrantsMarketMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CatalogSentForInstrumentsBelongingToCapitalTracsMessageCode, body |-> LaidCatalogSentForInstrumentsBelongingToCapitalTracsMessage[1].value] ],
         sent  |-> <<0, 83, 91>> \o LaidCatalogSentForInstrumentsBelongingToCapitalTracsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedInavMessageCode, body |-> LaidConsolidatedInavMessage[1].value] ],
         sent  |-> <<0, 14, 93>> \o LaidConsolidatedInavMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessageCode, body |-> LaidCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage[1].value] ],
         sent  |-> <<0, 74, 104>> \o LaidCatalogForInstrumentsBelongingToTheLocalAndGlobalStockMarketMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProbablePriceOfAllocationMessageCode, body |-> LaidProbablePriceOfAllocationMessage[1].value] ],
         sent  |-> <<0, 22, 105>> \o LaidProbablePriceOfAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RelationBetweenBmvbivaInstrumentsMessageCode, body |-> LaidRelationBetweenBmvbivaInstrumentsMessage[1].value] ],
         sent  |-> <<0, 10, 106>> \o LaidRelationBetweenBmvbivaInstrumentsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquitiesMarketTradesMessageCode, body |-> LaidEquitiesMarketTradesMessage[1].value] ],
         sent  |-> <<0, 62, 112>> \o LaidEquitiesMarketTradesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedTradeCancellationMessageCode, body |-> LaidConsolidatedTradeCancellationMessage[1].value] ],
         sent  |-> <<0, 14, 113>> \o LaidConsolidatedTradeCancellationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PricevolumeIndicatorMessageCode, body |-> LaidPricevolumeIndicatorMessage[1].value] ],
         sent  |-> <<0, 39, 92>> \o LaidPricevolumeIndicatorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ConsolidatedExecutionOfOrdersMessageCode, body |-> LaidConsolidatedExecutionOfOrdersMessage[1].value] ],
         sent  |-> <<0, 53, 107>> \o LaidConsolidatedExecutionOfOrdersMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RegistrationOfOrderMessageCode, body |-> LaidRegistrationOfOrderMessage[1].value] ],
         sent  |-> <<0, 44, 110>> \o LaidRegistrationOfOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CancellationsOfOrdersMessageCode, body |-> LaidCancellationsOfOrdersMessage[1].value] ],
         sent  |-> <<0, 22, 117>> \o LaidCancellationsOfOrdersMessage[1].sent ] >>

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

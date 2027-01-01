------------------ MODULE Turquoise_Mifid2PostTrade_v24_4 ------------------
(***************************************************************************)
(* London Stock Exchange MiFID II Post Trade v24.4                         *)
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
(* System Event Message: 11 bytes                                          *)
(***************************************************************************)

SystemEventMessage ==
    [ timestamp   : Sample(8),
      eventCode   : Sample(1),
      sourceVenue : Sample(2) ]

EncodeSystemEventMessage(message) ==
    message.timestamp
        \o message.eventCode
        \o message.sourceVenue

DecodeSystemEventMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(eventCode.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    Ok([ timestamp   |-> timestamp.value,
         eventCode   |-> eventCode.value,
         sourceVenue |-> sourceVenue.value ], sourceVenue.rest)

ZeroSystemEventMessage ==
    [ timestamp   |-> [i \in 1 .. 8 |-> 0],
      eventCode   |-> [i \in 1 .. 1 |-> 0],
      sourceVenue |-> [i \in 1 .. 2 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }

(***************************************************************************)
(* Instrument Directory Message: 138 bytes                                 *)
(***************************************************************************)

InstrumentDirectoryMessage ==
    [ timestamp                       : Sample(8),
      instrument                      : Sample(8),
      isin                            : Sample(12),
      allowedBookTypes                : Sample(1),
      sourceVenue                     : Sample(2),
      venueInstrumentId               : Sample(11),
      tickId                          : Sample(2),
      priceBandTolerances             : Sample(8),
      dynamicCircuitBreakerTolerances : Sample(8),
      staticCircuitBreakerTolerances  : Sample(8),
      segment                         : Sample(6),
      reserved12                      : Sample(12),
      reserved11                      : Sample(11),
      currency                        : Sample(3),
      reserved1                       : Sample(1),
      reserved4                       : Sample(4),
      averageDailyTurnoverAdt         : Sample(8),
      reserved8                       : Sample(8),
      secondReserved1                 : Sample(1),
      secondReserved8                 : Sample(8),
      thirdReserved8                  : Sample(8) ]

EncodeInstrumentDirectoryMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.isin
        \o message.allowedBookTypes
        \o message.sourceVenue
        \o message.venueInstrumentId
        \o message.tickId
        \o message.priceBandTolerances
        \o message.dynamicCircuitBreakerTolerances
        \o message.staticCircuitBreakerTolerances
        \o message.segment
        \o message.reserved12
        \o message.reserved11
        \o message.currency
        \o message.reserved1
        \o message.reserved4
        \o message.averageDailyTurnoverAdt
        \o message.reserved8
        \o message.secondReserved1
        \o message.secondReserved8
        \o message.thirdReserved8

DecodeInstrumentDirectoryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET isin == ReadBytes(instrument.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET allowedBookTypes == ReadBytes(isin.rest, 1) IN IF ~allowedBookTypes.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(allowedBookTypes.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET venueInstrumentId == ReadBytes(sourceVenue.rest, 11) IN IF ~venueInstrumentId.ok THEN Fail ELSE
    LET tickId == ReadBytes(venueInstrumentId.rest, 2) IN IF ~tickId.ok THEN Fail ELSE
    LET priceBandTolerances == ReadBytes(tickId.rest, 8) IN IF ~priceBandTolerances.ok THEN Fail ELSE
    LET dynamicCircuitBreakerTolerances == ReadBytes(priceBandTolerances.rest, 8) IN IF ~dynamicCircuitBreakerTolerances.ok THEN Fail ELSE
    LET staticCircuitBreakerTolerances == ReadBytes(dynamicCircuitBreakerTolerances.rest, 8) IN IF ~staticCircuitBreakerTolerances.ok THEN Fail ELSE
    LET segment == ReadBytes(staticCircuitBreakerTolerances.rest, 6) IN IF ~segment.ok THEN Fail ELSE
    LET reserved12 == ReadBytes(segment.rest, 12) IN IF ~reserved12.ok THEN Fail ELSE
    LET reserved11 == ReadBytes(reserved12.rest, 11) IN IF ~reserved11.ok THEN Fail ELSE
    LET currency == ReadBytes(reserved11.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(currency.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(reserved1.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET averageDailyTurnoverAdt == ReadBytes(reserved4.rest, 8) IN IF ~averageDailyTurnoverAdt.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(averageDailyTurnoverAdt.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(reserved8.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET secondReserved8 == ReadBytes(secondReserved1.rest, 8) IN IF ~secondReserved8.ok THEN Fail ELSE
    LET thirdReserved8 == ReadBytes(secondReserved8.rest, 8) IN IF ~thirdReserved8.ok THEN Fail ELSE
    Ok([ timestamp                       |-> timestamp.value,
         instrument                      |-> instrument.value,
         isin                            |-> isin.value,
         allowedBookTypes                |-> allowedBookTypes.value,
         sourceVenue                     |-> sourceVenue.value,
         venueInstrumentId               |-> venueInstrumentId.value,
         tickId                          |-> tickId.value,
         priceBandTolerances             |-> priceBandTolerances.value,
         dynamicCircuitBreakerTolerances |-> dynamicCircuitBreakerTolerances.value,
         staticCircuitBreakerTolerances  |-> staticCircuitBreakerTolerances.value,
         segment                         |-> segment.value,
         reserved12                      |-> reserved12.value,
         reserved11                      |-> reserved11.value,
         currency                        |-> currency.value,
         reserved1                       |-> reserved1.value,
         reserved4                       |-> reserved4.value,
         averageDailyTurnoverAdt         |-> averageDailyTurnoverAdt.value,
         reserved8                       |-> reserved8.value,
         secondReserved1                 |-> secondReserved1.value,
         secondReserved8                 |-> secondReserved8.value,
         thirdReserved8                  |-> thirdReserved8.value ], thirdReserved8.rest)

ZeroInstrumentDirectoryMessage ==
    [ timestamp                       |-> [i \in 1 .. 8 |-> 0],
      instrument                      |-> [i \in 1 .. 8 |-> 0],
      isin                            |-> [i \in 1 .. 12 |-> 0],
      allowedBookTypes                |-> [i \in 1 .. 1 |-> 0],
      sourceVenue                     |-> [i \in 1 .. 2 |-> 0],
      venueInstrumentId               |-> [i \in 1 .. 11 |-> 0],
      tickId                          |-> [i \in 1 .. 2 |-> 0],
      priceBandTolerances             |-> [i \in 1 .. 8 |-> 0],
      dynamicCircuitBreakerTolerances |-> [i \in 1 .. 8 |-> 0],
      staticCircuitBreakerTolerances  |-> [i \in 1 .. 8 |-> 0],
      segment                         |-> [i \in 1 .. 6 |-> 0],
      reserved12                      |-> [i \in 1 .. 12 |-> 0],
      reserved11                      |-> [i \in 1 .. 11 |-> 0],
      currency                        |-> [i \in 1 .. 3 |-> 0],
      reserved1                       |-> [i \in 1 .. 1 |-> 0],
      reserved4                       |-> [i \in 1 .. 4 |-> 0],
      averageDailyTurnoverAdt         |-> [i \in 1 .. 8 |-> 0],
      reserved8                       |-> [i \in 1 .. 8 |-> 0],
      secondReserved1                 |-> [i \in 1 .. 1 |-> 0],
      secondReserved8                 |-> [i \in 1 .. 8 |-> 0],
      thirdReserved8                  |-> [i \in 1 .. 8 |-> 0] ]

(* Instrument Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDirectoryMessage ==
    { ZeroInstrumentDirectoryMessage }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.allowedBookTypes = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.venueInstrumentId = one] : one \in Sample(11) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.tickId = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.priceBandTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.dynamicCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.staticCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.segment = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved12 = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved11 = one] : one \in Sample(11) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.averageDailyTurnoverAdt = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.secondReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.thirdReserved8 = one] : one \in Sample(8) }

(***************************************************************************)
(* Instrument Status Message: 27 bytes                                     *)
(***************************************************************************)

InstrumentStatusMessage ==
    [ timestamp           : Sample(8),
      instrument          : Sample(8),
      sourceVenue         : Sample(2),
      tradingStatus       : Sample(1),
      sessionChangeReason : Sample(1),
      newEndTime          : Sample(6),
      orderBookType       : Sample(1) ]

EncodeInstrumentStatusMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.sourceVenue
        \o message.tradingStatus
        \o message.sessionChangeReason
        \o message.newEndTime
        \o message.orderBookType

DecodeInstrumentStatusMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(instrument.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(sourceVenue.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET sessionChangeReason == ReadBytes(tradingStatus.rest, 1) IN IF ~sessionChangeReason.ok THEN Fail ELSE
    LET newEndTime == ReadBytes(sessionChangeReason.rest, 6) IN IF ~newEndTime.ok THEN Fail ELSE
    LET orderBookType == ReadBytes(newEndTime.rest, 1) IN IF ~orderBookType.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         instrument          |-> instrument.value,
         sourceVenue         |-> sourceVenue.value,
         tradingStatus       |-> tradingStatus.value,
         sessionChangeReason |-> sessionChangeReason.value,
         newEndTime          |-> newEndTime.value,
         orderBookType       |-> orderBookType.value ], orderBookType.rest)

ZeroInstrumentStatusMessage ==
    [ timestamp           |-> [i \in 1 .. 8 |-> 0],
      instrument          |-> [i \in 1 .. 8 |-> 0],
      sourceVenue         |-> [i \in 1 .. 2 |-> 0],
      tradingStatus       |-> [i \in 1 .. 1 |-> 0],
      sessionChangeReason |-> [i \in 1 .. 1 |-> 0],
      newEndTime          |-> [i \in 1 .. 6 |-> 0],
      orderBookType       |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Status Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentStatusMessage ==
    { ZeroInstrumentStatusMessage }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.sessionChangeReason = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.newEndTime = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.orderBookType = one] : one \in Sample(1) }

(***************************************************************************)
(* Mifid Ii Trade Message: 283 bytes                                       *)
(***************************************************************************)

MifidIiTradeMessage ==
    [ timestamp                        : Sample(8),
      sourceVenue                      : Sample(2),
      instrument                       : Sample(8),
      transactionIdentificationCode    : Sample(52),
      tradeType                        : Sample(1),
      auctionType                      : Sample(1),
      miFidPrice                       : Sample(20),
      miFidQuantity                    : Sample(20),
      tradingDateAndTime               : Sample(27),
      instrumentIdentificationCodeType : Sample(4),
      instrumentIdentificationCode     : Sample(12),
      priceNotation                    : Sample(4),
      priceMajorCurrency               : Sample(3),
      notionalAmount                   : Sample(20),
      notionalCurrency                 : Sample(3),
      venueOfExecution                 : Sample(4),
      publicationDateAndTime           : Sample(27),
      ptRefPriceWaiverFlag             : Sample(4),
      reserved4                        : Sample(4),
      marketClosingPriceFlag           : Sample(4),
      ptAlgoTrade                      : Sample(4),
      ptCancellationFlag               : Sample(4),
      ptAmendmentFlag                  : Sample(4),
      reserved1                        : Sample(1),
      reserved3                        : Sample(3),
      reserved20                       : Sample(20),
      secondReserved4                  : Sample(4),
      tradeQualifier                   : Sample(1),
      marketMechanism                  : Sample(1),
      tradingMode                      : Sample(1),
      transactionCategory              : Sample(1),
      negotiationIndicator             : Sample(1),
      agencyCrossIndicator             : Sample(1),
      modificationIndicator            : Sample(1),
      referencePriceIndicator          : Sample(1),
      specialDividendIndicator         : Sample(1),
      offBookAutomatedIndicator        : Sample(1),
      priceFormationIndicator          : Sample(1),
      algorithmicIndicator             : Sample(1),
      postTradeDeferralReason          : Sample(1),
      deferralEnrichmentType           : Sample(1),
      duplicativeIndicator             : Sample(1) ]

EncodeMifidIiTradeMessage(message) ==
    message.timestamp
        \o message.sourceVenue
        \o message.instrument
        \o message.transactionIdentificationCode
        \o message.tradeType
        \o message.auctionType
        \o message.miFidPrice
        \o message.miFidQuantity
        \o message.tradingDateAndTime
        \o message.instrumentIdentificationCodeType
        \o message.instrumentIdentificationCode
        \o message.priceNotation
        \o message.priceMajorCurrency
        \o message.notionalAmount
        \o message.notionalCurrency
        \o message.venueOfExecution
        \o message.publicationDateAndTime
        \o message.ptRefPriceWaiverFlag
        \o message.reserved4
        \o message.marketClosingPriceFlag
        \o message.ptAlgoTrade
        \o message.ptCancellationFlag
        \o message.ptAmendmentFlag
        \o message.reserved1
        \o message.reserved3
        \o message.reserved20
        \o message.secondReserved4
        \o message.tradeQualifier
        \o message.marketMechanism
        \o message.tradingMode
        \o message.transactionCategory
        \o message.negotiationIndicator
        \o message.agencyCrossIndicator
        \o message.modificationIndicator
        \o message.referencePriceIndicator
        \o message.specialDividendIndicator
        \o message.offBookAutomatedIndicator
        \o message.priceFormationIndicator
        \o message.algorithmicIndicator
        \o message.postTradeDeferralReason
        \o message.deferralEnrichmentType
        \o message.duplicativeIndicator

DecodeMifidIiTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(timestamp.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET instrument == ReadBytes(sourceVenue.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET transactionIdentificationCode == ReadBytes(instrument.rest, 52) IN IF ~transactionIdentificationCode.ok THEN Fail ELSE
    LET tradeType == ReadBytes(transactionIdentificationCode.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET auctionType == ReadBytes(tradeType.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET miFidPrice == ReadBytes(auctionType.rest, 20) IN IF ~miFidPrice.ok THEN Fail ELSE
    LET miFidQuantity == ReadBytes(miFidPrice.rest, 20) IN IF ~miFidQuantity.ok THEN Fail ELSE
    LET tradingDateAndTime == ReadBytes(miFidQuantity.rest, 27) IN IF ~tradingDateAndTime.ok THEN Fail ELSE
    LET instrumentIdentificationCodeType == ReadBytes(tradingDateAndTime.rest, 4) IN IF ~instrumentIdentificationCodeType.ok THEN Fail ELSE
    LET instrumentIdentificationCode == ReadBytes(instrumentIdentificationCodeType.rest, 12) IN IF ~instrumentIdentificationCode.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(instrumentIdentificationCode.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET priceMajorCurrency == ReadBytes(priceNotation.rest, 3) IN IF ~priceMajorCurrency.ok THEN Fail ELSE
    LET notionalAmount == ReadBytes(priceMajorCurrency.rest, 20) IN IF ~notionalAmount.ok THEN Fail ELSE
    LET notionalCurrency == ReadBytes(notionalAmount.rest, 3) IN IF ~notionalCurrency.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(notionalCurrency.rest, 4) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET publicationDateAndTime == ReadBytes(venueOfExecution.rest, 27) IN IF ~publicationDateAndTime.ok THEN Fail ELSE
    LET ptRefPriceWaiverFlag == ReadBytes(publicationDateAndTime.rest, 4) IN IF ~ptRefPriceWaiverFlag.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(ptRefPriceWaiverFlag.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET marketClosingPriceFlag == ReadBytes(reserved4.rest, 4) IN IF ~marketClosingPriceFlag.ok THEN Fail ELSE
    LET ptAlgoTrade == ReadBytes(marketClosingPriceFlag.rest, 4) IN IF ~ptAlgoTrade.ok THEN Fail ELSE
    LET ptCancellationFlag == ReadBytes(ptAlgoTrade.rest, 4) IN IF ~ptCancellationFlag.ok THEN Fail ELSE
    LET ptAmendmentFlag == ReadBytes(ptCancellationFlag.rest, 4) IN IF ~ptAmendmentFlag.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(ptAmendmentFlag.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(reserved1.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    LET reserved20 == ReadBytes(reserved3.rest, 20) IN IF ~reserved20.ok THEN Fail ELSE
    LET secondReserved4 == ReadBytes(reserved20.rest, 4) IN IF ~secondReserved4.ok THEN Fail ELSE
    LET tradeQualifier == ReadBytes(secondReserved4.rest, 1) IN IF ~tradeQualifier.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(tradeQualifier.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET tradingMode == ReadBytes(marketMechanism.rest, 1) IN IF ~tradingMode.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(tradingMode.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET negotiationIndicator == ReadBytes(transactionCategory.rest, 1) IN IF ~negotiationIndicator.ok THEN Fail ELSE
    LET agencyCrossIndicator == ReadBytes(negotiationIndicator.rest, 1) IN IF ~agencyCrossIndicator.ok THEN Fail ELSE
    LET modificationIndicator == ReadBytes(agencyCrossIndicator.rest, 1) IN IF ~modificationIndicator.ok THEN Fail ELSE
    LET referencePriceIndicator == ReadBytes(modificationIndicator.rest, 1) IN IF ~referencePriceIndicator.ok THEN Fail ELSE
    LET specialDividendIndicator == ReadBytes(referencePriceIndicator.rest, 1) IN IF ~specialDividendIndicator.ok THEN Fail ELSE
    LET offBookAutomatedIndicator == ReadBytes(specialDividendIndicator.rest, 1) IN IF ~offBookAutomatedIndicator.ok THEN Fail ELSE
    LET priceFormationIndicator == ReadBytes(offBookAutomatedIndicator.rest, 1) IN IF ~priceFormationIndicator.ok THEN Fail ELSE
    LET algorithmicIndicator == ReadBytes(priceFormationIndicator.rest, 1) IN IF ~algorithmicIndicator.ok THEN Fail ELSE
    LET postTradeDeferralReason == ReadBytes(algorithmicIndicator.rest, 1) IN IF ~postTradeDeferralReason.ok THEN Fail ELSE
    LET deferralEnrichmentType == ReadBytes(postTradeDeferralReason.rest, 1) IN IF ~deferralEnrichmentType.ok THEN Fail ELSE
    LET duplicativeIndicator == ReadBytes(deferralEnrichmentType.rest, 1) IN IF ~duplicativeIndicator.ok THEN Fail ELSE
    Ok([ timestamp                        |-> timestamp.value,
         sourceVenue                      |-> sourceVenue.value,
         instrument                       |-> instrument.value,
         transactionIdentificationCode    |-> transactionIdentificationCode.value,
         tradeType                        |-> tradeType.value,
         auctionType                      |-> auctionType.value,
         miFidPrice                       |-> miFidPrice.value,
         miFidQuantity                    |-> miFidQuantity.value,
         tradingDateAndTime               |-> tradingDateAndTime.value,
         instrumentIdentificationCodeType |-> instrumentIdentificationCodeType.value,
         instrumentIdentificationCode     |-> instrumentIdentificationCode.value,
         priceNotation                    |-> priceNotation.value,
         priceMajorCurrency               |-> priceMajorCurrency.value,
         notionalAmount                   |-> notionalAmount.value,
         notionalCurrency                 |-> notionalCurrency.value,
         venueOfExecution                 |-> venueOfExecution.value,
         publicationDateAndTime           |-> publicationDateAndTime.value,
         ptRefPriceWaiverFlag             |-> ptRefPriceWaiverFlag.value,
         reserved4                        |-> reserved4.value,
         marketClosingPriceFlag           |-> marketClosingPriceFlag.value,
         ptAlgoTrade                      |-> ptAlgoTrade.value,
         ptCancellationFlag               |-> ptCancellationFlag.value,
         ptAmendmentFlag                  |-> ptAmendmentFlag.value,
         reserved1                        |-> reserved1.value,
         reserved3                        |-> reserved3.value,
         reserved20                       |-> reserved20.value,
         secondReserved4                  |-> secondReserved4.value,
         tradeQualifier                   |-> tradeQualifier.value,
         marketMechanism                  |-> marketMechanism.value,
         tradingMode                      |-> tradingMode.value,
         transactionCategory              |-> transactionCategory.value,
         negotiationIndicator             |-> negotiationIndicator.value,
         agencyCrossIndicator             |-> agencyCrossIndicator.value,
         modificationIndicator            |-> modificationIndicator.value,
         referencePriceIndicator          |-> referencePriceIndicator.value,
         specialDividendIndicator         |-> specialDividendIndicator.value,
         offBookAutomatedIndicator        |-> offBookAutomatedIndicator.value,
         priceFormationIndicator          |-> priceFormationIndicator.value,
         algorithmicIndicator             |-> algorithmicIndicator.value,
         postTradeDeferralReason          |-> postTradeDeferralReason.value,
         deferralEnrichmentType           |-> deferralEnrichmentType.value,
         duplicativeIndicator             |-> duplicativeIndicator.value ], duplicativeIndicator.rest)

ZeroMifidIiTradeMessage ==
    [ timestamp                        |-> [i \in 1 .. 8 |-> 0],
      sourceVenue                      |-> [i \in 1 .. 2 |-> 0],
      instrument                       |-> [i \in 1 .. 8 |-> 0],
      transactionIdentificationCode    |-> [i \in 1 .. 52 |-> 0],
      tradeType                        |-> [i \in 1 .. 1 |-> 0],
      auctionType                      |-> [i \in 1 .. 1 |-> 0],
      miFidPrice                       |-> [i \in 1 .. 20 |-> 0],
      miFidQuantity                    |-> [i \in 1 .. 20 |-> 0],
      tradingDateAndTime               |-> [i \in 1 .. 27 |-> 0],
      instrumentIdentificationCodeType |-> [i \in 1 .. 4 |-> 0],
      instrumentIdentificationCode     |-> [i \in 1 .. 12 |-> 0],
      priceNotation                    |-> [i \in 1 .. 4 |-> 0],
      priceMajorCurrency               |-> [i \in 1 .. 3 |-> 0],
      notionalAmount                   |-> [i \in 1 .. 20 |-> 0],
      notionalCurrency                 |-> [i \in 1 .. 3 |-> 0],
      venueOfExecution                 |-> [i \in 1 .. 4 |-> 0],
      publicationDateAndTime           |-> [i \in 1 .. 27 |-> 0],
      ptRefPriceWaiverFlag             |-> [i \in 1 .. 4 |-> 0],
      reserved4                        |-> [i \in 1 .. 4 |-> 0],
      marketClosingPriceFlag           |-> [i \in 1 .. 4 |-> 0],
      ptAlgoTrade                      |-> [i \in 1 .. 4 |-> 0],
      ptCancellationFlag               |-> [i \in 1 .. 4 |-> 0],
      ptAmendmentFlag                  |-> [i \in 1 .. 4 |-> 0],
      reserved1                        |-> [i \in 1 .. 1 |-> 0],
      reserved3                        |-> [i \in 1 .. 3 |-> 0],
      reserved20                       |-> [i \in 1 .. 20 |-> 0],
      secondReserved4                  |-> [i \in 1 .. 4 |-> 0],
      tradeQualifier                   |-> [i \in 1 .. 1 |-> 0],
      marketMechanism                  |-> [i \in 1 .. 1 |-> 0],
      tradingMode                      |-> [i \in 1 .. 1 |-> 0],
      transactionCategory              |-> [i \in 1 .. 1 |-> 0],
      negotiationIndicator             |-> [i \in 1 .. 1 |-> 0],
      agencyCrossIndicator             |-> [i \in 1 .. 1 |-> 0],
      modificationIndicator            |-> [i \in 1 .. 1 |-> 0],
      referencePriceIndicator          |-> [i \in 1 .. 1 |-> 0],
      specialDividendIndicator         |-> [i \in 1 .. 1 |-> 0],
      offBookAutomatedIndicator        |-> [i \in 1 .. 1 |-> 0],
      priceFormationIndicator          |-> [i \in 1 .. 1 |-> 0],
      algorithmicIndicator             |-> [i \in 1 .. 1 |-> 0],
      postTradeDeferralReason          |-> [i \in 1 .. 1 |-> 0],
      deferralEnrichmentType           |-> [i \in 1 .. 1 |-> 0],
      duplicativeIndicator             |-> [i \in 1 .. 1 |-> 0] ]

(* Mifid Ii Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedMifidIiTradeMessage ==
    { ZeroMifidIiTradeMessage }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.transactionIdentificationCode = one] : one \in Sample(52) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.miFidPrice = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.miFidQuantity = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.tradingDateAndTime = one] : one \in Sample(27) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.instrumentIdentificationCodeType = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.instrumentIdentificationCode = one] : one \in Sample(12) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.priceMajorCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.notionalAmount = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.notionalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.venueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.publicationDateAndTime = one] : one \in Sample(27) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.ptRefPriceWaiverFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.marketClosingPriceFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.ptAlgoTrade = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.ptCancellationFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.ptAmendmentFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.reserved20 = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.secondReserved4 = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.tradeQualifier = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.tradingMode = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.negotiationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.agencyCrossIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.modificationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.referencePriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.specialDividendIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.offBookAutomatedIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.priceFormationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.algorithmicIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.postTradeDeferralReason = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.deferralEnrichmentType = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeMessage EXCEPT !.duplicativeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Mi Fid Ii Trade Cross Message: 301 bytes                                *)
(***************************************************************************)

MiFidIiTradeCrossMessage ==
    [ timestamp                        : Sample(8),
      sourceVenue                      : Sample(2),
      instrument                       : Sample(8),
      transactionIdentificationCode    : Sample(52),
      crossId                          : Sample(20),
      crossType                        : Sample(1),
      miFidPrice                       : Sample(20),
      miFidQuantity                    : Sample(20),
      tradingDateAndTime               : Sample(27),
      instrumentIdentificationCodeType : Sample(4),
      instrumentIdentificationCode     : Sample(12),
      priceNotation                    : Sample(4),
      priceMajorCurrency               : Sample(3),
      notionalAmount                   : Sample(20),
      notionalCurrency                 : Sample(3),
      venueOfExecution                 : Sample(4),
      publicationDateAndTime           : Sample(27),
      reserved4                        : Sample(4),
      ntPreTradeWaiverFlag             : Sample(4),
      ptAlgoTrade                      : Sample(4),
      secondReserved4                  : Sample(4),
      ptCancellationFlag               : Sample(4),
      ptAmendmentFlag                  : Sample(4),
      reserved1                        : Sample(1),
      reserved3                        : Sample(3),
      reserved20                       : Sample(20),
      thirdReserved4                   : Sample(4),
      marketMechanism                  : Sample(1),
      tradingMode                      : Sample(1),
      transactionCategory              : Sample(1),
      negotiationIndicator             : Sample(1),
      agencyCrossIndicator             : Sample(1),
      modificationIndicator            : Sample(1),
      referencePriceIndicator          : Sample(1),
      specialDividendIndicator         : Sample(1),
      offBookAutomatedIndicator        : Sample(1),
      priceFormationIndicator          : Sample(1),
      algorithmicIndicator             : Sample(1),
      postTradeDeferralReason          : Sample(1),
      deferralEnrichmentType           : Sample(1),
      duplicativeIndicator             : Sample(1) ]

EncodeMiFidIiTradeCrossMessage(message) ==
    message.timestamp
        \o message.sourceVenue
        \o message.instrument
        \o message.transactionIdentificationCode
        \o message.crossId
        \o message.crossType
        \o message.miFidPrice
        \o message.miFidQuantity
        \o message.tradingDateAndTime
        \o message.instrumentIdentificationCodeType
        \o message.instrumentIdentificationCode
        \o message.priceNotation
        \o message.priceMajorCurrency
        \o message.notionalAmount
        \o message.notionalCurrency
        \o message.venueOfExecution
        \o message.publicationDateAndTime
        \o message.reserved4
        \o message.ntPreTradeWaiverFlag
        \o message.ptAlgoTrade
        \o message.secondReserved4
        \o message.ptCancellationFlag
        \o message.ptAmendmentFlag
        \o message.reserved1
        \o message.reserved3
        \o message.reserved20
        \o message.thirdReserved4
        \o message.marketMechanism
        \o message.tradingMode
        \o message.transactionCategory
        \o message.negotiationIndicator
        \o message.agencyCrossIndicator
        \o message.modificationIndicator
        \o message.referencePriceIndicator
        \o message.specialDividendIndicator
        \o message.offBookAutomatedIndicator
        \o message.priceFormationIndicator
        \o message.algorithmicIndicator
        \o message.postTradeDeferralReason
        \o message.deferralEnrichmentType
        \o message.duplicativeIndicator

DecodeMiFidIiTradeCrossMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(timestamp.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET instrument == ReadBytes(sourceVenue.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET transactionIdentificationCode == ReadBytes(instrument.rest, 52) IN IF ~transactionIdentificationCode.ok THEN Fail ELSE
    LET crossId == ReadBytes(transactionIdentificationCode.rest, 20) IN IF ~crossId.ok THEN Fail ELSE
    LET crossType == ReadBytes(crossId.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET miFidPrice == ReadBytes(crossType.rest, 20) IN IF ~miFidPrice.ok THEN Fail ELSE
    LET miFidQuantity == ReadBytes(miFidPrice.rest, 20) IN IF ~miFidQuantity.ok THEN Fail ELSE
    LET tradingDateAndTime == ReadBytes(miFidQuantity.rest, 27) IN IF ~tradingDateAndTime.ok THEN Fail ELSE
    LET instrumentIdentificationCodeType == ReadBytes(tradingDateAndTime.rest, 4) IN IF ~instrumentIdentificationCodeType.ok THEN Fail ELSE
    LET instrumentIdentificationCode == ReadBytes(instrumentIdentificationCodeType.rest, 12) IN IF ~instrumentIdentificationCode.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(instrumentIdentificationCode.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET priceMajorCurrency == ReadBytes(priceNotation.rest, 3) IN IF ~priceMajorCurrency.ok THEN Fail ELSE
    LET notionalAmount == ReadBytes(priceMajorCurrency.rest, 20) IN IF ~notionalAmount.ok THEN Fail ELSE
    LET notionalCurrency == ReadBytes(notionalAmount.rest, 3) IN IF ~notionalCurrency.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(notionalCurrency.rest, 4) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET publicationDateAndTime == ReadBytes(venueOfExecution.rest, 27) IN IF ~publicationDateAndTime.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(publicationDateAndTime.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET ntPreTradeWaiverFlag == ReadBytes(reserved4.rest, 4) IN IF ~ntPreTradeWaiverFlag.ok THEN Fail ELSE
    LET ptAlgoTrade == ReadBytes(ntPreTradeWaiverFlag.rest, 4) IN IF ~ptAlgoTrade.ok THEN Fail ELSE
    LET secondReserved4 == ReadBytes(ptAlgoTrade.rest, 4) IN IF ~secondReserved4.ok THEN Fail ELSE
    LET ptCancellationFlag == ReadBytes(secondReserved4.rest, 4) IN IF ~ptCancellationFlag.ok THEN Fail ELSE
    LET ptAmendmentFlag == ReadBytes(ptCancellationFlag.rest, 4) IN IF ~ptAmendmentFlag.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(ptAmendmentFlag.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(reserved1.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    LET reserved20 == ReadBytes(reserved3.rest, 20) IN IF ~reserved20.ok THEN Fail ELSE
    LET thirdReserved4 == ReadBytes(reserved20.rest, 4) IN IF ~thirdReserved4.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(thirdReserved4.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET tradingMode == ReadBytes(marketMechanism.rest, 1) IN IF ~tradingMode.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(tradingMode.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET negotiationIndicator == ReadBytes(transactionCategory.rest, 1) IN IF ~negotiationIndicator.ok THEN Fail ELSE
    LET agencyCrossIndicator == ReadBytes(negotiationIndicator.rest, 1) IN IF ~agencyCrossIndicator.ok THEN Fail ELSE
    LET modificationIndicator == ReadBytes(agencyCrossIndicator.rest, 1) IN IF ~modificationIndicator.ok THEN Fail ELSE
    LET referencePriceIndicator == ReadBytes(modificationIndicator.rest, 1) IN IF ~referencePriceIndicator.ok THEN Fail ELSE
    LET specialDividendIndicator == ReadBytes(referencePriceIndicator.rest, 1) IN IF ~specialDividendIndicator.ok THEN Fail ELSE
    LET offBookAutomatedIndicator == ReadBytes(specialDividendIndicator.rest, 1) IN IF ~offBookAutomatedIndicator.ok THEN Fail ELSE
    LET priceFormationIndicator == ReadBytes(offBookAutomatedIndicator.rest, 1) IN IF ~priceFormationIndicator.ok THEN Fail ELSE
    LET algorithmicIndicator == ReadBytes(priceFormationIndicator.rest, 1) IN IF ~algorithmicIndicator.ok THEN Fail ELSE
    LET postTradeDeferralReason == ReadBytes(algorithmicIndicator.rest, 1) IN IF ~postTradeDeferralReason.ok THEN Fail ELSE
    LET deferralEnrichmentType == ReadBytes(postTradeDeferralReason.rest, 1) IN IF ~deferralEnrichmentType.ok THEN Fail ELSE
    LET duplicativeIndicator == ReadBytes(deferralEnrichmentType.rest, 1) IN IF ~duplicativeIndicator.ok THEN Fail ELSE
    Ok([ timestamp                        |-> timestamp.value,
         sourceVenue                      |-> sourceVenue.value,
         instrument                       |-> instrument.value,
         transactionIdentificationCode    |-> transactionIdentificationCode.value,
         crossId                          |-> crossId.value,
         crossType                        |-> crossType.value,
         miFidPrice                       |-> miFidPrice.value,
         miFidQuantity                    |-> miFidQuantity.value,
         tradingDateAndTime               |-> tradingDateAndTime.value,
         instrumentIdentificationCodeType |-> instrumentIdentificationCodeType.value,
         instrumentIdentificationCode     |-> instrumentIdentificationCode.value,
         priceNotation                    |-> priceNotation.value,
         priceMajorCurrency               |-> priceMajorCurrency.value,
         notionalAmount                   |-> notionalAmount.value,
         notionalCurrency                 |-> notionalCurrency.value,
         venueOfExecution                 |-> venueOfExecution.value,
         publicationDateAndTime           |-> publicationDateAndTime.value,
         reserved4                        |-> reserved4.value,
         ntPreTradeWaiverFlag             |-> ntPreTradeWaiverFlag.value,
         ptAlgoTrade                      |-> ptAlgoTrade.value,
         secondReserved4                  |-> secondReserved4.value,
         ptCancellationFlag               |-> ptCancellationFlag.value,
         ptAmendmentFlag                  |-> ptAmendmentFlag.value,
         reserved1                        |-> reserved1.value,
         reserved3                        |-> reserved3.value,
         reserved20                       |-> reserved20.value,
         thirdReserved4                   |-> thirdReserved4.value,
         marketMechanism                  |-> marketMechanism.value,
         tradingMode                      |-> tradingMode.value,
         transactionCategory              |-> transactionCategory.value,
         negotiationIndicator             |-> negotiationIndicator.value,
         agencyCrossIndicator             |-> agencyCrossIndicator.value,
         modificationIndicator            |-> modificationIndicator.value,
         referencePriceIndicator          |-> referencePriceIndicator.value,
         specialDividendIndicator         |-> specialDividendIndicator.value,
         offBookAutomatedIndicator        |-> offBookAutomatedIndicator.value,
         priceFormationIndicator          |-> priceFormationIndicator.value,
         algorithmicIndicator             |-> algorithmicIndicator.value,
         postTradeDeferralReason          |-> postTradeDeferralReason.value,
         deferralEnrichmentType           |-> deferralEnrichmentType.value,
         duplicativeIndicator             |-> duplicativeIndicator.value ], duplicativeIndicator.rest)

ZeroMiFidIiTradeCrossMessage ==
    [ timestamp                        |-> [i \in 1 .. 8 |-> 0],
      sourceVenue                      |-> [i \in 1 .. 2 |-> 0],
      instrument                       |-> [i \in 1 .. 8 |-> 0],
      transactionIdentificationCode    |-> [i \in 1 .. 52 |-> 0],
      crossId                          |-> [i \in 1 .. 20 |-> 0],
      crossType                        |-> [i \in 1 .. 1 |-> 0],
      miFidPrice                       |-> [i \in 1 .. 20 |-> 0],
      miFidQuantity                    |-> [i \in 1 .. 20 |-> 0],
      tradingDateAndTime               |-> [i \in 1 .. 27 |-> 0],
      instrumentIdentificationCodeType |-> [i \in 1 .. 4 |-> 0],
      instrumentIdentificationCode     |-> [i \in 1 .. 12 |-> 0],
      priceNotation                    |-> [i \in 1 .. 4 |-> 0],
      priceMajorCurrency               |-> [i \in 1 .. 3 |-> 0],
      notionalAmount                   |-> [i \in 1 .. 20 |-> 0],
      notionalCurrency                 |-> [i \in 1 .. 3 |-> 0],
      venueOfExecution                 |-> [i \in 1 .. 4 |-> 0],
      publicationDateAndTime           |-> [i \in 1 .. 27 |-> 0],
      reserved4                        |-> [i \in 1 .. 4 |-> 0],
      ntPreTradeWaiverFlag             |-> [i \in 1 .. 4 |-> 0],
      ptAlgoTrade                      |-> [i \in 1 .. 4 |-> 0],
      secondReserved4                  |-> [i \in 1 .. 4 |-> 0],
      ptCancellationFlag               |-> [i \in 1 .. 4 |-> 0],
      ptAmendmentFlag                  |-> [i \in 1 .. 4 |-> 0],
      reserved1                        |-> [i \in 1 .. 1 |-> 0],
      reserved3                        |-> [i \in 1 .. 3 |-> 0],
      reserved20                       |-> [i \in 1 .. 20 |-> 0],
      thirdReserved4                   |-> [i \in 1 .. 4 |-> 0],
      marketMechanism                  |-> [i \in 1 .. 1 |-> 0],
      tradingMode                      |-> [i \in 1 .. 1 |-> 0],
      transactionCategory              |-> [i \in 1 .. 1 |-> 0],
      negotiationIndicator             |-> [i \in 1 .. 1 |-> 0],
      agencyCrossIndicator             |-> [i \in 1 .. 1 |-> 0],
      modificationIndicator            |-> [i \in 1 .. 1 |-> 0],
      referencePriceIndicator          |-> [i \in 1 .. 1 |-> 0],
      specialDividendIndicator         |-> [i \in 1 .. 1 |-> 0],
      offBookAutomatedIndicator        |-> [i \in 1 .. 1 |-> 0],
      priceFormationIndicator          |-> [i \in 1 .. 1 |-> 0],
      algorithmicIndicator             |-> [i \in 1 .. 1 |-> 0],
      postTradeDeferralReason          |-> [i \in 1 .. 1 |-> 0],
      deferralEnrichmentType           |-> [i \in 1 .. 1 |-> 0],
      duplicativeIndicator             |-> [i \in 1 .. 1 |-> 0] ]

(* Mi Fid Ii Trade Cross Message at zero, then each field in turn at the values it is checked at *)
CheckedMiFidIiTradeCrossMessage ==
    { ZeroMiFidIiTradeCrossMessage }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.transactionIdentificationCode = one] : one \in Sample(52) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.crossId = one] : one \in Sample(20) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.miFidPrice = one] : one \in Sample(20) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.miFidQuantity = one] : one \in Sample(20) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.tradingDateAndTime = one] : one \in Sample(27) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.instrumentIdentificationCodeType = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.instrumentIdentificationCode = one] : one \in Sample(12) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.priceMajorCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.notionalAmount = one] : one \in Sample(20) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.notionalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.venueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.publicationDateAndTime = one] : one \in Sample(27) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.ntPreTradeWaiverFlag = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.ptAlgoTrade = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.secondReserved4 = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.ptCancellationFlag = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.ptAmendmentFlag = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.reserved20 = one] : one \in Sample(20) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.thirdReserved4 = one] : one \in Sample(4) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.tradingMode = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.negotiationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.agencyCrossIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.modificationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.referencePriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.specialDividendIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.offBookAutomatedIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.priceFormationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.algorithmicIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.postTradeDeferralReason = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.deferralEnrichmentType = one] : one \in Sample(1) }
        \cup { [ZeroMiFidIiTradeCrossMessage EXCEPT !.duplicativeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SystemEventMessageCode == 83  \* 0x53
InstrumentDirectoryMessageCode == 112  \* 0x70
InstrumentStatusMessageCode == 72  \* 0x48
MifidIiTradeMessageCode == 81  \* 0x51
MiFidIiTradeCrossMessageCode == 86  \* 0x56

Payload ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {InstrumentDirectoryMessageCode}, body : InstrumentDirectoryMessage ]
        \cup [ tag : {InstrumentStatusMessageCode}, body : InstrumentStatusMessage ]
        \cup [ tag : {MifidIiTradeMessageCode}, body : MifidIiTradeMessage ]
        \cup [ tag : {MiFidIiTradeCrossMessageCode}, body : MiFidIiTradeCrossMessage ]

EncodePayload(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = InstrumentDirectoryMessageCode -> EncodeInstrumentDirectoryMessage(message.body)
      [] message.tag = InstrumentStatusMessageCode -> EncodeInstrumentStatusMessage(message.body)
      [] message.tag = MifidIiTradeMessageCode -> EncodeMifidIiTradeMessage(message.body)
      [] message.tag = MiFidIiTradeCrossMessageCode -> EncodeMiFidIiTradeCrossMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = InstrumentDirectoryMessageCode -> DecodeInstrumentDirectoryMessage(bytes)
              [] tag = InstrumentStatusMessageCode -> DecodeInstrumentStatusMessage(bytes)
              [] tag = MifidIiTradeMessageCode -> DecodeMifidIiTradeMessage(bytes)
              [] tag = MiFidIiTradeCrossMessageCode -> DecodeMiFidIiTradeCrossMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> InstrumentDirectoryMessageCode, body |-> one] : one \in CheckedInstrumentDirectoryMessage }
        \cup { [tag |-> InstrumentStatusMessageCode, body |-> one] : one \in CheckedInstrumentStatusMessage }
        \cup { [tag |-> MifidIiTradeMessageCode, body |-> one] : one \in CheckedMifidIiTradeMessage }
        \cup { [tag |-> MiFidIiTradeCrossMessageCode, body |-> one] : one \in CheckedMiFidIiTradeCrossMessage }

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
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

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
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDirectoryMessageCode, body |-> ZeroInstrumentDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentStatusMessageCode, body |-> ZeroInstrumentStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MifidIiTradeMessageCode, body |-> ZeroMifidIiTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MiFidIiTradeCrossMessageCode, body |-> ZeroMiFidIiTradeCrossMessage]] }

(***************************************************************************)
(* Packet, framed by Length                                                *)
(***************************************************************************)

Packet ==
    [ marketDataGroup : Sample(1),
      sequenceNumber  : Sample(4),
      message         : SampleLists(OneMessage) ]

EncodePacketBody(message) ==
    EncodeUIntBE(Len(message.message), 1)
        \o message.marketDataGroup
        \o message.sequenceNumber
        \o EncodeMessageList(message.message)

(* Length counts the bytes it frames, so it is written from them *)
EncodePacket(message) ==
    LET body == EncodePacketBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodePacketBody(bytes) ==
    LET messageCount == ReadUIntBE(bytes, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET marketDataGroup == ReadBytes(messageCount.rest, 1) IN IF ~marketDataGroup.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(marketDataGroup.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET message == ReadMessageList(sequenceNumber.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ marketDataGroup |-> marketDataGroup.value,
         sequenceNumber  |-> sequenceNumber.value,
         message         |-> message.value ], message.rest)

DecodePacket(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodePacketBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroPacket ==
    [ marketDataGroup |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber  |-> [i \in 1 .. 4 |-> 0],
      message         |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.marketDataGroup = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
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

(* Every Instrument Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDirectoryMessage ==
    \A message \in CheckedInstrumentDirectoryMessage :
        LET read == DecodeInstrumentDirectoryMessage(EncodeInstrumentDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentStatusMessage ==
    \A message \in CheckedInstrumentStatusMessage :
        LET read == DecodeInstrumentStatusMessage(EncodeInstrumentStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Ii Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidIiTradeMessage ==
    \A message \in CheckedMifidIiTradeMessage :
        LET read == DecodeMifidIiTradeMessage(EncodeMifidIiTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mi Fid Ii Trade Cross Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMiFidIiTradeCrossMessage ==
    \A message \in CheckedMiFidIiTradeCrossMessage :
        LET read == DecodeMiFidIiTradeCrossMessage(EncodeMiFidIiTradeCrossMessage(message))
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
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Length is written from the bytes it frames *)
FramesPacket ==
    \A message \in CheckedPacket :
        LET bytes == EncodePacket(message)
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

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ timestamp   |-> Placed(1, 8),
                     eventCode   |-> Placed(9, 1),
                     sourceVenue |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDirectoryMessage ==
    << [ value |-> [ timestamp                       |-> Placed(1, 8),
                     instrument                      |-> Placed(9, 8),
                     isin                            |-> Placed(17, 12),
                     allowedBookTypes                |-> Placed(29, 1),
                     sourceVenue                     |-> Placed(30, 2),
                     venueInstrumentId               |-> Placed(32, 11),
                     tickId                          |-> Placed(43, 2),
                     priceBandTolerances             |-> Placed(45, 8),
                     dynamicCircuitBreakerTolerances |-> Placed(53, 8),
                     staticCircuitBreakerTolerances  |-> Placed(61, 8),
                     segment                         |-> Placed(69, 6),
                     reserved12                      |-> Placed(75, 12),
                     reserved11                      |-> Placed(87, 11),
                     currency                        |-> Placed(98, 3),
                     reserved1                       |-> Placed(101, 1),
                     reserved4                       |-> Placed(102, 4),
                     averageDailyTurnoverAdt         |-> Placed(106, 8),
                     reserved8                       |-> Placed(114, 8),
                     secondReserved1                 |-> Placed(122, 1),
                     secondReserved8                 |-> Placed(123, 8),
                     thirdReserved8                  |-> Placed(131, 8) ],
         sent  |-> Placed(1, 138) ] >>

(* Instrument Directory Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDirectoryMessage ==
    \A at \in DOMAIN LaidInstrumentDirectoryMessage :
        LET laid == LaidInstrumentDirectoryMessage[at]
            read == DecodeInstrumentDirectoryMessage(laid.sent)
        IN  /\ EncodeInstrumentDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentStatusMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 8),
                     instrument          |-> Placed(9, 8),
                     sourceVenue         |-> Placed(17, 2),
                     tradingStatus       |-> Placed(19, 1),
                     sessionChangeReason |-> Placed(20, 1),
                     newEndTime          |-> Placed(21, 6),
                     orderBookType       |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Instrument Status Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentStatusMessage ==
    \A at \in DOMAIN LaidInstrumentStatusMessage :
        LET laid == LaidInstrumentStatusMessage[at]
            read == DecodeInstrumentStatusMessage(laid.sent)
        IN  /\ EncodeInstrumentStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Ii Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidIiTradeMessage ==
    LET first ==
            [ timestamp                        |-> Placed(1, 8),
              sourceVenue                      |-> Placed(9, 2),
              instrument                       |-> Placed(11, 8),
              transactionIdentificationCode    |-> Placed(19, 52),
              tradeType                        |-> Placed(71, 1),
              auctionType                      |-> Placed(72, 1),
              miFidPrice                       |-> Placed(73, 20),
              miFidQuantity                    |-> Placed(93, 20),
              tradingDateAndTime               |-> Placed(113, 27),
              instrumentIdentificationCodeType |-> Placed(140, 4),
              instrumentIdentificationCode     |-> Placed(144, 12),
              priceNotation                    |-> Placed(156, 4),
              priceMajorCurrency               |-> Placed(160, 3),
              notionalAmount                   |-> Placed(163, 20),
              notionalCurrency                 |-> Placed(183, 3),
              venueOfExecution                 |-> Placed(186, 4),
              publicationDateAndTime           |-> Placed(190, 27),
              ptRefPriceWaiverFlag             |-> Placed(217, 4),
              reserved4                        |-> Placed(221, 4),
              marketClosingPriceFlag           |-> Placed(225, 4),
              ptAlgoTrade                      |-> Placed(229, 4),
              ptCancellationFlag               |-> Placed(233, 4),
              ptAmendmentFlag                  |-> Placed(237, 4),
              reserved1                        |-> Placed(241, 1),
              reserved3                        |-> Placed(242, 3),
              reserved20                       |-> Placed(245, 20),
              secondReserved4                  |-> Placed(265, 4),
              tradeQualifier                   |-> Placed(269, 1),
              marketMechanism                  |-> Placed(270, 1),
              tradingMode                      |-> Placed(271, 1),
              transactionCategory              |-> Placed(272, 1),
              negotiationIndicator             |-> Placed(273, 1),
              agencyCrossIndicator             |-> Placed(274, 1),
              modificationIndicator            |-> Placed(275, 1),
              referencePriceIndicator          |-> Placed(276, 1),
              specialDividendIndicator         |-> Placed(277, 1),
              offBookAutomatedIndicator        |-> Placed(278, 1),
              priceFormationIndicator          |-> Placed(279, 1),
              algorithmicIndicator             |-> Placed(280, 1),
              postTradeDeferralReason          |-> Placed(281, 1),
              deferralEnrichmentType           |-> Placed(282, 1),
              duplicativeIndicator             |-> Placed(283, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 283) ],
       [ value |-> [first EXCEPT !.timestamp = Paged(1, 8), !.sourceVenue = Paged(9, 2), !.instrument = Paged(11, 8), !.transactionIdentificationCode = Paged(19, 52), !.tradeType = Paged(71, 1), !.auctionType = Paged(72, 1), !.miFidPrice = Paged(73, 20), !.miFidQuantity = Paged(93, 20), !.tradingDateAndTime = Paged(113, 27), !.instrumentIdentificationCodeType = Paged(140, 4), !.instrumentIdentificationCode = Paged(144, 12), !.priceNotation = Paged(156, 4), !.priceMajorCurrency = Paged(160, 3), !.notionalAmount = Paged(163, 20), !.notionalCurrency = Paged(183, 3), !.venueOfExecution = Paged(186, 4), !.publicationDateAndTime = Paged(190, 27), !.ptRefPriceWaiverFlag = Paged(217, 4), !.reserved4 = Paged(221, 4), !.marketClosingPriceFlag = Paged(225, 4), !.ptAlgoTrade = Paged(229, 4), !.ptCancellationFlag = Paged(233, 4), !.ptAmendmentFlag = Paged(237, 4), !.reserved1 = Paged(241, 1), !.reserved3 = Paged(242, 3), !.reserved20 = Paged(245, 20), !.secondReserved4 = Paged(265, 4), !.tradeQualifier = Paged(269, 1), !.marketMechanism = Paged(270, 1), !.tradingMode = Paged(271, 1), !.transactionCategory = Paged(272, 1), !.negotiationIndicator = Paged(273, 1), !.agencyCrossIndicator = Paged(274, 1), !.modificationIndicator = Paged(275, 1), !.referencePriceIndicator = Paged(276, 1), !.specialDividendIndicator = Paged(277, 1), !.offBookAutomatedIndicator = Paged(278, 1), !.priceFormationIndicator = Paged(279, 1), !.algorithmicIndicator = Paged(280, 1), !.postTradeDeferralReason = Paged(281, 1), !.deferralEnrichmentType = Paged(282, 1), !.duplicativeIndicator = Paged(283, 1)],
         sent  |-> Paged(1, 283) ] >>

(* Mifid Ii Trade Message writes every byte where the model places it, and reads it from there *)
LayoutMifidIiTradeMessage ==
    \A at \in DOMAIN LaidMifidIiTradeMessage :
        LET laid == LaidMifidIiTradeMessage[at]
            read == DecodeMifidIiTradeMessage(laid.sent)
        IN  /\ EncodeMifidIiTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mi Fid Ii Trade Cross Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMiFidIiTradeCrossMessage ==
    LET first ==
            [ timestamp                        |-> Placed(1, 8),
              sourceVenue                      |-> Placed(9, 2),
              instrument                       |-> Placed(11, 8),
              transactionIdentificationCode    |-> Placed(19, 52),
              crossId                          |-> Placed(71, 20),
              crossType                        |-> Placed(91, 1),
              miFidPrice                       |-> Placed(92, 20),
              miFidQuantity                    |-> Placed(112, 20),
              tradingDateAndTime               |-> Placed(132, 27),
              instrumentIdentificationCodeType |-> Placed(159, 4),
              instrumentIdentificationCode     |-> Placed(163, 12),
              priceNotation                    |-> Placed(175, 4),
              priceMajorCurrency               |-> Placed(179, 3),
              notionalAmount                   |-> Placed(182, 20),
              notionalCurrency                 |-> Placed(202, 3),
              venueOfExecution                 |-> Placed(205, 4),
              publicationDateAndTime           |-> Placed(209, 27),
              reserved4                        |-> Placed(236, 4),
              ntPreTradeWaiverFlag             |-> Placed(240, 4),
              ptAlgoTrade                      |-> Placed(244, 4),
              secondReserved4                  |-> Placed(248, 4),
              ptCancellationFlag               |-> Placed(252, 4),
              ptAmendmentFlag                  |-> Placed(256, 4),
              reserved1                        |-> Placed(260, 1),
              reserved3                        |-> Placed(261, 3),
              reserved20                       |-> Placed(264, 20),
              thirdReserved4                   |-> Placed(284, 4),
              marketMechanism                  |-> Placed(288, 1),
              tradingMode                      |-> Placed(289, 1),
              transactionCategory              |-> Placed(290, 1),
              negotiationIndicator             |-> Placed(291, 1),
              agencyCrossIndicator             |-> Placed(292, 1),
              modificationIndicator            |-> Placed(293, 1),
              referencePriceIndicator          |-> Placed(294, 1),
              specialDividendIndicator         |-> Placed(295, 1),
              offBookAutomatedIndicator        |-> Placed(296, 1),
              priceFormationIndicator          |-> Placed(297, 1),
              algorithmicIndicator             |-> Placed(298, 1),
              postTradeDeferralReason          |-> Placed(299, 1),
              deferralEnrichmentType           |-> Placed(300, 1),
              duplicativeIndicator             |-> Placed(301, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 301) ],
       [ value |-> [first EXCEPT !.timestamp = Paged(1, 8), !.sourceVenue = Paged(9, 2), !.instrument = Paged(11, 8), !.transactionIdentificationCode = Paged(19, 52), !.crossId = Paged(71, 20), !.crossType = Paged(91, 1), !.miFidPrice = Paged(92, 20), !.miFidQuantity = Paged(112, 20), !.tradingDateAndTime = Paged(132, 27), !.instrumentIdentificationCodeType = Paged(159, 4), !.instrumentIdentificationCode = Paged(163, 12), !.priceNotation = Paged(175, 4), !.priceMajorCurrency = Paged(179, 3), !.notionalAmount = Paged(182, 20), !.notionalCurrency = Paged(202, 3), !.venueOfExecution = Paged(205, 4), !.publicationDateAndTime = Paged(209, 27), !.reserved4 = Paged(236, 4), !.ntPreTradeWaiverFlag = Paged(240, 4), !.ptAlgoTrade = Paged(244, 4), !.secondReserved4 = Paged(248, 4), !.ptCancellationFlag = Paged(252, 4), !.ptAmendmentFlag = Paged(256, 4), !.reserved1 = Paged(260, 1), !.reserved3 = Paged(261, 3), !.reserved20 = Paged(264, 20), !.thirdReserved4 = Paged(284, 4), !.marketMechanism = Paged(288, 1), !.tradingMode = Paged(289, 1), !.transactionCategory = Paged(290, 1), !.negotiationIndicator = Paged(291, 1), !.agencyCrossIndicator = Paged(292, 1), !.modificationIndicator = Paged(293, 1), !.referencePriceIndicator = Paged(294, 1), !.specialDividendIndicator = Paged(295, 1), !.offBookAutomatedIndicator = Paged(296, 1), !.priceFormationIndicator = Paged(297, 1), !.algorithmicIndicator = Paged(298, 1), !.postTradeDeferralReason = Paged(299, 1), !.deferralEnrichmentType = Paged(300, 1), !.duplicativeIndicator = Paged(301, 1)],
         sent  |-> Paged(1, 301) ] >>

(* Mi Fid Ii Trade Cross Message writes every byte where the model places it, and reads it from there *)
LayoutMiFidIiTradeCrossMessage ==
    \A at \in DOMAIN LaidMiFidIiTradeCrossMessage :
        LET laid == LaidMiFidIiTradeCrossMessage[at]
            read == DecodeMiFidIiTradeCrossMessage(laid.sent)
        IN  /\ EncodeMiFidIiTradeCrossMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<14, 0, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDirectoryMessageCode, body |-> LaidInstrumentDirectoryMessage[1].value] ],
         sent  |-> <<141, 0, 112>> \o LaidInstrumentDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentStatusMessageCode, body |-> LaidInstrumentStatusMessage[1].value] ],
         sent  |-> <<30, 0, 72>> \o LaidInstrumentStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MifidIiTradeMessageCode, body |-> LaidMifidIiTradeMessage[1].value] ],
         sent  |-> <<30, 1, 81>> \o LaidMifidIiTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MiFidIiTradeCrossMessageCode, body |-> LaidMiFidIiTradeCrossMessage[1].value] ],
         sent  |-> <<48, 1, 86>> \o LaidMiFidIiTradeCrossMessage[1].sent ] >>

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
    << [ value |-> [ marketDataGroup |-> Placed(4, 1),
                     sequenceNumber  |-> Placed(5, 4),
                     message         |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> <<163, 0, 2>> \o Placed(4, 5) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

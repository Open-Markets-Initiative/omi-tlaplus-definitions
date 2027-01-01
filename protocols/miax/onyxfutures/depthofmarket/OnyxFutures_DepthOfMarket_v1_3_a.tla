----------------- MODULE OnyxFutures_DepthOfMarket_v1_3_a ------------------
(***************************************************************************)
(* Miami International Holdings Depth Of Market v1.3.a                     *)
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
(* Note: Application Message fills what is left of the frame Packet Length *)
(* states, which is what it is read from.                                  *)
(*                                                                         *)
(* Note: a Mach Message that ends the session is the last of its Packet:   *)
(* nothing may follow it.                                                  *)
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
(* Simple Instrument Definition Message: 138 bytes                         *)
(***************************************************************************)

SimpleInstrumentDefinitionMessage ==
    [ timestamp                     : Sample(8),
      instrumentId                  : Sample(4),
      underlyingAssetType           : Sample(1),
      underlyingAssetAlphanumeric4  : Sample(4),
      productGroupCodeAlphanumeric6 : Sample(6),
      exchange                      : Sample(4),
      instrumentIdSource            : Sample(1),
      instrumentType                : Sample(1),
      instrumentListingStatus       : Sample(1),
      reserved3                     : Sample(3),
      currency                      : Sample(1),
      settlementCurrency            : Sample(1),
      matchAlgorithm                : Sample(1),
      minimumSize                   : Sample(4),
      maximumSize                   : Sample(4),
      tick                          : Sample(8),
      unitOfMeasure                 : Sample(5),
      unitOfMeasureQuantity         : Sample(4),
      settlementPrice               : Sample(8),
      settlementPriceTypeCalcMethod : Sample(1),
      totalVolume                   : Sample(4),
      openInterestQuantity          : Sample(4),
      highLimitPrice                : Sample(8),
      lowLimitPrice                 : Sample(8),
      tradingCollarVariationType    : Sample(1),
      tradingCollarVariation        : Sample(8),
      contractDate                  : Sample(4),
      maturityDate                  : Sample(2),
      valuationDate                 : Sample(2),
      firstTradeDate                : Sample(2),
      lastTradeDate                 : Sample(2),
      firstNoticeDate               : Sample(2),
      lastNoticeDate                : Sample(2),
      firstDeliveryDate             : Sample(2),
      lastDeliveryDate              : Sample(2),
      optionStrikePrice             : Sample(8),
      optionStrikeCurrency          : Sample(1),
      optionType                    : Sample(1),
      optionExpirationType          : Sample(1),
      underlyingFutureInstrumentId  : Sample(4) ]

EncodeSimpleInstrumentDefinitionMessage(message) ==
    message.timestamp
        \o message.instrumentId
        \o message.underlyingAssetType
        \o message.underlyingAssetAlphanumeric4
        \o message.productGroupCodeAlphanumeric6
        \o message.exchange
        \o message.instrumentIdSource
        \o message.instrumentType
        \o message.instrumentListingStatus
        \o message.reserved3
        \o message.currency
        \o message.settlementCurrency
        \o message.matchAlgorithm
        \o message.minimumSize
        \o message.maximumSize
        \o message.tick
        \o message.unitOfMeasure
        \o message.unitOfMeasureQuantity
        \o message.settlementPrice
        \o message.settlementPriceTypeCalcMethod
        \o message.totalVolume
        \o message.openInterestQuantity
        \o message.highLimitPrice
        \o message.lowLimitPrice
        \o message.tradingCollarVariationType
        \o message.tradingCollarVariation
        \o message.contractDate
        \o message.maturityDate
        \o message.valuationDate
        \o message.firstTradeDate
        \o message.lastTradeDate
        \o message.firstNoticeDate
        \o message.lastNoticeDate
        \o message.firstDeliveryDate
        \o message.lastDeliveryDate
        \o message.optionStrikePrice
        \o message.optionStrikeCurrency
        \o message.optionType
        \o message.optionExpirationType
        \o message.underlyingFutureInstrumentId

DecodeSimpleInstrumentDefinitionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET underlyingAssetType == ReadBytes(instrumentId.rest, 1) IN IF ~underlyingAssetType.ok THEN Fail ELSE
    LET underlyingAssetAlphanumeric4 == ReadBytes(underlyingAssetType.rest, 4) IN IF ~underlyingAssetAlphanumeric4.ok THEN Fail ELSE
    LET productGroupCodeAlphanumeric6 == ReadBytes(underlyingAssetAlphanumeric4.rest, 6) IN IF ~productGroupCodeAlphanumeric6.ok THEN Fail ELSE
    LET exchange == ReadBytes(productGroupCodeAlphanumeric6.rest, 4) IN IF ~exchange.ok THEN Fail ELSE
    LET instrumentIdSource == ReadBytes(exchange.rest, 1) IN IF ~instrumentIdSource.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(instrumentIdSource.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET instrumentListingStatus == ReadBytes(instrumentType.rest, 1) IN IF ~instrumentListingStatus.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(instrumentListingStatus.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    LET currency == ReadBytes(reserved3.rest, 1) IN IF ~currency.ok THEN Fail ELSE
    LET settlementCurrency == ReadBytes(currency.rest, 1) IN IF ~settlementCurrency.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(settlementCurrency.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minimumSize == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minimumSize.ok THEN Fail ELSE
    LET maximumSize == ReadBytes(minimumSize.rest, 4) IN IF ~maximumSize.ok THEN Fail ELSE
    LET tick == ReadBytes(maximumSize.rest, 8) IN IF ~tick.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(tick.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQuantity == ReadBytes(unitOfMeasure.rest, 4) IN IF ~unitOfMeasureQuantity.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(unitOfMeasureQuantity.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET settlementPriceTypeCalcMethod == ReadBytes(settlementPrice.rest, 1) IN IF ~settlementPriceTypeCalcMethod.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(settlementPriceTypeCalcMethod.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET openInterestQuantity == ReadBytes(totalVolume.rest, 4) IN IF ~openInterestQuantity.ok THEN Fail ELSE
    LET highLimitPrice == ReadBytes(openInterestQuantity.rest, 8) IN IF ~highLimitPrice.ok THEN Fail ELSE
    LET lowLimitPrice == ReadBytes(highLimitPrice.rest, 8) IN IF ~lowLimitPrice.ok THEN Fail ELSE
    LET tradingCollarVariationType == ReadBytes(lowLimitPrice.rest, 1) IN IF ~tradingCollarVariationType.ok THEN Fail ELSE
    LET tradingCollarVariation == ReadBytes(tradingCollarVariationType.rest, 8) IN IF ~tradingCollarVariation.ok THEN Fail ELSE
    LET contractDate == ReadBytes(tradingCollarVariation.rest, 4) IN IF ~contractDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(contractDate.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET valuationDate == ReadBytes(maturityDate.rest, 2) IN IF ~valuationDate.ok THEN Fail ELSE
    LET firstTradeDate == ReadBytes(valuationDate.rest, 2) IN IF ~firstTradeDate.ok THEN Fail ELSE
    LET lastTradeDate == ReadBytes(firstTradeDate.rest, 2) IN IF ~lastTradeDate.ok THEN Fail ELSE
    LET firstNoticeDate == ReadBytes(lastTradeDate.rest, 2) IN IF ~firstNoticeDate.ok THEN Fail ELSE
    LET lastNoticeDate == ReadBytes(firstNoticeDate.rest, 2) IN IF ~lastNoticeDate.ok THEN Fail ELSE
    LET firstDeliveryDate == ReadBytes(lastNoticeDate.rest, 2) IN IF ~firstDeliveryDate.ok THEN Fail ELSE
    LET lastDeliveryDate == ReadBytes(firstDeliveryDate.rest, 2) IN IF ~lastDeliveryDate.ok THEN Fail ELSE
    LET optionStrikePrice == ReadBytes(lastDeliveryDate.rest, 8) IN IF ~optionStrikePrice.ok THEN Fail ELSE
    LET optionStrikeCurrency == ReadBytes(optionStrikePrice.rest, 1) IN IF ~optionStrikeCurrency.ok THEN Fail ELSE
    LET optionType == ReadBytes(optionStrikeCurrency.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET optionExpirationType == ReadBytes(optionType.rest, 1) IN IF ~optionExpirationType.ok THEN Fail ELSE
    LET underlyingFutureInstrumentId == ReadBytes(optionExpirationType.rest, 4) IN IF ~underlyingFutureInstrumentId.ok THEN Fail ELSE
    Ok([ timestamp                     |-> timestamp.value,
         instrumentId                  |-> instrumentId.value,
         underlyingAssetType           |-> underlyingAssetType.value,
         underlyingAssetAlphanumeric4  |-> underlyingAssetAlphanumeric4.value,
         productGroupCodeAlphanumeric6 |-> productGroupCodeAlphanumeric6.value,
         exchange                      |-> exchange.value,
         instrumentIdSource            |-> instrumentIdSource.value,
         instrumentType                |-> instrumentType.value,
         instrumentListingStatus       |-> instrumentListingStatus.value,
         reserved3                     |-> reserved3.value,
         currency                      |-> currency.value,
         settlementCurrency            |-> settlementCurrency.value,
         matchAlgorithm                |-> matchAlgorithm.value,
         minimumSize                   |-> minimumSize.value,
         maximumSize                   |-> maximumSize.value,
         tick                          |-> tick.value,
         unitOfMeasure                 |-> unitOfMeasure.value,
         unitOfMeasureQuantity         |-> unitOfMeasureQuantity.value,
         settlementPrice               |-> settlementPrice.value,
         settlementPriceTypeCalcMethod |-> settlementPriceTypeCalcMethod.value,
         totalVolume                   |-> totalVolume.value,
         openInterestQuantity          |-> openInterestQuantity.value,
         highLimitPrice                |-> highLimitPrice.value,
         lowLimitPrice                 |-> lowLimitPrice.value,
         tradingCollarVariationType    |-> tradingCollarVariationType.value,
         tradingCollarVariation        |-> tradingCollarVariation.value,
         contractDate                  |-> contractDate.value,
         maturityDate                  |-> maturityDate.value,
         valuationDate                 |-> valuationDate.value,
         firstTradeDate                |-> firstTradeDate.value,
         lastTradeDate                 |-> lastTradeDate.value,
         firstNoticeDate               |-> firstNoticeDate.value,
         lastNoticeDate                |-> lastNoticeDate.value,
         firstDeliveryDate             |-> firstDeliveryDate.value,
         lastDeliveryDate              |-> lastDeliveryDate.value,
         optionStrikePrice             |-> optionStrikePrice.value,
         optionStrikeCurrency          |-> optionStrikeCurrency.value,
         optionType                    |-> optionType.value,
         optionExpirationType          |-> optionExpirationType.value,
         underlyingFutureInstrumentId  |-> underlyingFutureInstrumentId.value ], underlyingFutureInstrumentId.rest)

ZeroSimpleInstrumentDefinitionMessage ==
    [ timestamp                     |-> [i \in 1 .. 8 |-> 0],
      instrumentId                  |-> [i \in 1 .. 4 |-> 0],
      underlyingAssetType           |-> [i \in 1 .. 1 |-> 0],
      underlyingAssetAlphanumeric4  |-> [i \in 1 .. 4 |-> 0],
      productGroupCodeAlphanumeric6 |-> [i \in 1 .. 6 |-> 0],
      exchange                      |-> [i \in 1 .. 4 |-> 0],
      instrumentIdSource            |-> [i \in 1 .. 1 |-> 0],
      instrumentType                |-> [i \in 1 .. 1 |-> 0],
      instrumentListingStatus       |-> [i \in 1 .. 1 |-> 0],
      reserved3                     |-> [i \in 1 .. 3 |-> 0],
      currency                      |-> [i \in 1 .. 1 |-> 0],
      settlementCurrency            |-> [i \in 1 .. 1 |-> 0],
      matchAlgorithm                |-> [i \in 1 .. 1 |-> 0],
      minimumSize                   |-> [i \in 1 .. 4 |-> 0],
      maximumSize                   |-> [i \in 1 .. 4 |-> 0],
      tick                          |-> [i \in 1 .. 8 |-> 0],
      unitOfMeasure                 |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureQuantity         |-> [i \in 1 .. 4 |-> 0],
      settlementPrice               |-> [i \in 1 .. 8 |-> 0],
      settlementPriceTypeCalcMethod |-> [i \in 1 .. 1 |-> 0],
      totalVolume                   |-> [i \in 1 .. 4 |-> 0],
      openInterestQuantity          |-> [i \in 1 .. 4 |-> 0],
      highLimitPrice                |-> [i \in 1 .. 8 |-> 0],
      lowLimitPrice                 |-> [i \in 1 .. 8 |-> 0],
      tradingCollarVariationType    |-> [i \in 1 .. 1 |-> 0],
      tradingCollarVariation        |-> [i \in 1 .. 8 |-> 0],
      contractDate                  |-> [i \in 1 .. 4 |-> 0],
      maturityDate                  |-> [i \in 1 .. 2 |-> 0],
      valuationDate                 |-> [i \in 1 .. 2 |-> 0],
      firstTradeDate                |-> [i \in 1 .. 2 |-> 0],
      lastTradeDate                 |-> [i \in 1 .. 2 |-> 0],
      firstNoticeDate               |-> [i \in 1 .. 2 |-> 0],
      lastNoticeDate                |-> [i \in 1 .. 2 |-> 0],
      firstDeliveryDate             |-> [i \in 1 .. 2 |-> 0],
      lastDeliveryDate              |-> [i \in 1 .. 2 |-> 0],
      optionStrikePrice             |-> [i \in 1 .. 8 |-> 0],
      optionStrikeCurrency          |-> [i \in 1 .. 1 |-> 0],
      optionType                    |-> [i \in 1 .. 1 |-> 0],
      optionExpirationType          |-> [i \in 1 .. 1 |-> 0],
      underlyingFutureInstrumentId  |-> [i \in 1 .. 4 |-> 0] ]

(* Simple Instrument Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedSimpleInstrumentDefinitionMessage ==
    { ZeroSimpleInstrumentDefinitionMessage }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.underlyingAssetType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.underlyingAssetAlphanumeric4 = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.productGroupCodeAlphanumeric6 = one] : one \in Sample(6) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.exchange = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.instrumentIdSource = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.instrumentListingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.currency = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.settlementCurrency = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.minimumSize = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.maximumSize = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.tick = one] : one \in Sample(8) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.unitOfMeasureQuantity = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.settlementPriceTypeCalcMethod = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.openInterestQuantity = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.highLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.lowLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.tradingCollarVariationType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.tradingCollarVariation = one] : one \in Sample(8) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.contractDate = one] : one \in Sample(4) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.valuationDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.firstTradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.lastTradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.firstNoticeDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.lastNoticeDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.firstDeliveryDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.lastDeliveryDate = one] : one \in Sample(2) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.optionStrikePrice = one] : one \in Sample(8) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.optionStrikeCurrency = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.optionExpirationType = one] : one \in Sample(1) }
        \cup { [ZeroSimpleInstrumentDefinitionMessage EXCEPT !.underlyingFutureInstrumentId = one] : one \in Sample(4) }

(***************************************************************************)
(* Instrument Leg: 42 bytes                                                *)
(***************************************************************************)

InstrumentLeg ==
    [ instrumentId    : Sample(4),
      legRatioAndSide : Sample(4),
      maturityDate    : Sample(2),
      reserved32      : Sample(32) ]

EncodeInstrumentLeg(message) ==
    message.instrumentId
        \o message.legRatioAndSide
        \o message.maturityDate
        \o message.reserved32

DecodeInstrumentLeg(bytes) ==
    LET instrumentId == ReadBytes(bytes, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET legRatioAndSide == ReadBytes(instrumentId.rest, 4) IN IF ~legRatioAndSide.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(legRatioAndSide.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET reserved32 == ReadBytes(maturityDate.rest, 32) IN IF ~reserved32.ok THEN Fail ELSE
    Ok([ instrumentId    |-> instrumentId.value,
         legRatioAndSide |-> legRatioAndSide.value,
         maturityDate    |-> maturityDate.value,
         reserved32      |-> reserved32.value ], reserved32.rest)

ZeroInstrumentLeg ==
    [ instrumentId    |-> [i \in 1 .. 4 |-> 0],
      legRatioAndSide |-> [i \in 1 .. 4 |-> 0],
      maturityDate    |-> [i \in 1 .. 2 |-> 0],
      reserved32      |-> [i \in 1 .. 32 |-> 0] ]

(* Instrument Leg at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentLeg ==
    { ZeroInstrumentLeg }
        \cup { [ZeroInstrumentLeg EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentLeg EXCEPT !.legRatioAndSide = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentLeg EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentLeg EXCEPT !.reserved32 = one] : one \in Sample(32) }

(* A run of Instrument Leg, written one after another *)
RECURSIVE EncodeInstrumentLegList(_)
EncodeInstrumentLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentLeg(Head(messages)) \o EncodeInstrumentLegList(Tail(messages))

(* As many Instrument Leg as the field that counts them says *)
RECURSIVE ReadInstrumentLegList(_, _)
ReadInstrumentLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Leg of each kind, for the lists that carry them *)
OneInstrumentLeg == { ZeroInstrumentLeg }

(***************************************************************************)
(* Complex Instrument Definition Message                                   *)
(***************************************************************************)

ComplexInstrumentDefinitionMessage ==
    [ timestamp                      : Sample(8),
      instrumentId                   : Sample(4),
      underlyingAssetType            : Sample(1),
      underlyingAssetAlphanumeric9   : Sample(9),
      productGroupCodeAlphanumeric13 : Sample(13),
      spreadType                     : Sample(1),
      exchange                       : Sample(4),
      instrumentIdSource             : Sample(1),
      instrumentType                 : Sample(1),
      currency                       : Sample(1),
      settlementCurrency             : Sample(1),
      matchAlgorithm                 : Sample(1),
      minimumSize                    : Sample(4),
      maximumSize                    : Sample(4),
      tick                           : Sample(8),
      unitOfMeasure                  : Sample(5),
      unitOfMeasureQuantity          : Sample(4),
      settlementPrice                : Sample(8),
      settlementPriceTypeCalcMethod  : Sample(1),
      tradingCollarVariationType     : Sample(1),
      tradingCollarVariation         : Sample(8),
      instrumentListingStatus        : Sample(1),
      firstTradeDate                 : Sample(2),
      reserved64                     : Sample(64),
      instrumentLeg                  : SampleLists(OneInstrumentLeg) ]

EncodeComplexInstrumentDefinitionMessage(message) ==
    message.timestamp
        \o message.instrumentId
        \o message.underlyingAssetType
        \o message.underlyingAssetAlphanumeric9
        \o message.productGroupCodeAlphanumeric13
        \o message.spreadType
        \o message.exchange
        \o message.instrumentIdSource
        \o message.instrumentType
        \o message.currency
        \o message.settlementCurrency
        \o message.matchAlgorithm
        \o message.minimumSize
        \o message.maximumSize
        \o message.tick
        \o message.unitOfMeasure
        \o message.unitOfMeasureQuantity
        \o message.settlementPrice
        \o message.settlementPriceTypeCalcMethod
        \o message.tradingCollarVariationType
        \o message.tradingCollarVariation
        \o message.instrumentListingStatus
        \o message.firstTradeDate
        \o message.reserved64
        \o EncodeUIntBE(Len(message.instrumentLeg), 1)
        \o EncodeInstrumentLegList(message.instrumentLeg)

DecodeComplexInstrumentDefinitionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET underlyingAssetType == ReadBytes(instrumentId.rest, 1) IN IF ~underlyingAssetType.ok THEN Fail ELSE
    LET underlyingAssetAlphanumeric9 == ReadBytes(underlyingAssetType.rest, 9) IN IF ~underlyingAssetAlphanumeric9.ok THEN Fail ELSE
    LET productGroupCodeAlphanumeric13 == ReadBytes(underlyingAssetAlphanumeric9.rest, 13) IN IF ~productGroupCodeAlphanumeric13.ok THEN Fail ELSE
    LET spreadType == ReadBytes(productGroupCodeAlphanumeric13.rest, 1) IN IF ~spreadType.ok THEN Fail ELSE
    LET exchange == ReadBytes(spreadType.rest, 4) IN IF ~exchange.ok THEN Fail ELSE
    LET instrumentIdSource == ReadBytes(exchange.rest, 1) IN IF ~instrumentIdSource.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(instrumentIdSource.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET currency == ReadBytes(instrumentType.rest, 1) IN IF ~currency.ok THEN Fail ELSE
    LET settlementCurrency == ReadBytes(currency.rest, 1) IN IF ~settlementCurrency.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(settlementCurrency.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minimumSize == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minimumSize.ok THEN Fail ELSE
    LET maximumSize == ReadBytes(minimumSize.rest, 4) IN IF ~maximumSize.ok THEN Fail ELSE
    LET tick == ReadBytes(maximumSize.rest, 8) IN IF ~tick.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(tick.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQuantity == ReadBytes(unitOfMeasure.rest, 4) IN IF ~unitOfMeasureQuantity.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(unitOfMeasureQuantity.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET settlementPriceTypeCalcMethod == ReadBytes(settlementPrice.rest, 1) IN IF ~settlementPriceTypeCalcMethod.ok THEN Fail ELSE
    LET tradingCollarVariationType == ReadBytes(settlementPriceTypeCalcMethod.rest, 1) IN IF ~tradingCollarVariationType.ok THEN Fail ELSE
    LET tradingCollarVariation == ReadBytes(tradingCollarVariationType.rest, 8) IN IF ~tradingCollarVariation.ok THEN Fail ELSE
    LET instrumentListingStatus == ReadBytes(tradingCollarVariation.rest, 1) IN IF ~instrumentListingStatus.ok THEN Fail ELSE
    LET firstTradeDate == ReadBytes(instrumentListingStatus.rest, 2) IN IF ~firstTradeDate.ok THEN Fail ELSE
    LET reserved64 == ReadBytes(firstTradeDate.rest, 64) IN IF ~reserved64.ok THEN Fail ELSE
    LET numberOfLegs == ReadUIntBE(reserved64.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET instrumentLeg == ReadInstrumentLegList(numberOfLegs.rest, numberOfLegs.value) IN IF ~instrumentLeg.ok THEN Fail ELSE
    Ok([ timestamp                      |-> timestamp.value,
         instrumentId                   |-> instrumentId.value,
         underlyingAssetType            |-> underlyingAssetType.value,
         underlyingAssetAlphanumeric9   |-> underlyingAssetAlphanumeric9.value,
         productGroupCodeAlphanumeric13 |-> productGroupCodeAlphanumeric13.value,
         spreadType                     |-> spreadType.value,
         exchange                       |-> exchange.value,
         instrumentIdSource             |-> instrumentIdSource.value,
         instrumentType                 |-> instrumentType.value,
         currency                       |-> currency.value,
         settlementCurrency             |-> settlementCurrency.value,
         matchAlgorithm                 |-> matchAlgorithm.value,
         minimumSize                    |-> minimumSize.value,
         maximumSize                    |-> maximumSize.value,
         tick                           |-> tick.value,
         unitOfMeasure                  |-> unitOfMeasure.value,
         unitOfMeasureQuantity          |-> unitOfMeasureQuantity.value,
         settlementPrice                |-> settlementPrice.value,
         settlementPriceTypeCalcMethod  |-> settlementPriceTypeCalcMethod.value,
         tradingCollarVariationType     |-> tradingCollarVariationType.value,
         tradingCollarVariation         |-> tradingCollarVariation.value,
         instrumentListingStatus        |-> instrumentListingStatus.value,
         firstTradeDate                 |-> firstTradeDate.value,
         reserved64                     |-> reserved64.value,
         instrumentLeg                  |-> instrumentLeg.value ], instrumentLeg.rest)

ZeroComplexInstrumentDefinitionMessage ==
    [ timestamp                      |-> [i \in 1 .. 8 |-> 0],
      instrumentId                   |-> [i \in 1 .. 4 |-> 0],
      underlyingAssetType            |-> [i \in 1 .. 1 |-> 0],
      underlyingAssetAlphanumeric9   |-> [i \in 1 .. 9 |-> 0],
      productGroupCodeAlphanumeric13 |-> [i \in 1 .. 13 |-> 0],
      spreadType                     |-> [i \in 1 .. 1 |-> 0],
      exchange                       |-> [i \in 1 .. 4 |-> 0],
      instrumentIdSource             |-> [i \in 1 .. 1 |-> 0],
      instrumentType                 |-> [i \in 1 .. 1 |-> 0],
      currency                       |-> [i \in 1 .. 1 |-> 0],
      settlementCurrency             |-> [i \in 1 .. 1 |-> 0],
      matchAlgorithm                 |-> [i \in 1 .. 1 |-> 0],
      minimumSize                    |-> [i \in 1 .. 4 |-> 0],
      maximumSize                    |-> [i \in 1 .. 4 |-> 0],
      tick                           |-> [i \in 1 .. 8 |-> 0],
      unitOfMeasure                  |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureQuantity          |-> [i \in 1 .. 4 |-> 0],
      settlementPrice                |-> [i \in 1 .. 8 |-> 0],
      settlementPriceTypeCalcMethod  |-> [i \in 1 .. 1 |-> 0],
      tradingCollarVariationType     |-> [i \in 1 .. 1 |-> 0],
      tradingCollarVariation         |-> [i \in 1 .. 8 |-> 0],
      instrumentListingStatus        |-> [i \in 1 .. 1 |-> 0],
      firstTradeDate                 |-> [i \in 1 .. 2 |-> 0],
      reserved64                     |-> [i \in 1 .. 64 |-> 0],
      instrumentLeg                  |-> << >> ]

(* Complex Instrument Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexInstrumentDefinitionMessage ==
    { ZeroComplexInstrumentDefinitionMessage }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.underlyingAssetType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.underlyingAssetAlphanumeric9 = one] : one \in Sample(9) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.productGroupCodeAlphanumeric13 = one] : one \in Sample(13) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.spreadType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.exchange = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.instrumentIdSource = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.currency = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.settlementCurrency = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.minimumSize = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.maximumSize = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.tick = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.unitOfMeasureQuantity = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.settlementPriceTypeCalcMethod = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.tradingCollarVariationType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.tradingCollarVariation = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.instrumentListingStatus = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.firstTradeDate = one] : one \in Sample(2) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.reserved64 = one] : one \in Sample(64) }
        \cup { [ZeroComplexInstrumentDefinitionMessage EXCEPT !.instrumentLeg = one] : one \in SampleLists(OneInstrumentLeg) }

(***************************************************************************)
(* Deprecated Instrument Leg: 20 bytes                                     *)
(***************************************************************************)

DeprecatedInstrumentLeg ==
    [ instrumentId    : Sample(4),
      legRatioAndSide : Sample(4),
      reserved4       : Sample(4),
      maturityDate    : Sample(2),
      reserved6       : Sample(6) ]

EncodeDeprecatedInstrumentLeg(message) ==
    message.instrumentId
        \o message.legRatioAndSide
        \o message.reserved4
        \o message.maturityDate
        \o message.reserved6

DecodeDeprecatedInstrumentLeg(bytes) ==
    LET instrumentId == ReadBytes(bytes, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET legRatioAndSide == ReadBytes(instrumentId.rest, 4) IN IF ~legRatioAndSide.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(legRatioAndSide.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(reserved4.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET reserved6 == ReadBytes(maturityDate.rest, 6) IN IF ~reserved6.ok THEN Fail ELSE
    Ok([ instrumentId    |-> instrumentId.value,
         legRatioAndSide |-> legRatioAndSide.value,
         reserved4       |-> reserved4.value,
         maturityDate    |-> maturityDate.value,
         reserved6       |-> reserved6.value ], reserved6.rest)

ZeroDeprecatedInstrumentLeg ==
    [ instrumentId    |-> [i \in 1 .. 4 |-> 0],
      legRatioAndSide |-> [i \in 1 .. 4 |-> 0],
      reserved4       |-> [i \in 1 .. 4 |-> 0],
      maturityDate    |-> [i \in 1 .. 2 |-> 0],
      reserved6       |-> [i \in 1 .. 6 |-> 0] ]

(* Deprecated Instrument Leg at zero, then each field in turn at the values it is checked at *)
CheckedDeprecatedInstrumentLeg ==
    { ZeroDeprecatedInstrumentLeg }
        \cup { [ZeroDeprecatedInstrumentLeg EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedInstrumentLeg EXCEPT !.legRatioAndSide = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedInstrumentLeg EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroDeprecatedInstrumentLeg EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroDeprecatedInstrumentLeg EXCEPT !.reserved6 = one] : one \in Sample(6) }

(* A run of Deprecated Instrument Leg, written one after another *)
RECURSIVE EncodeDeprecatedInstrumentLegList(_)
EncodeDeprecatedInstrumentLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDeprecatedInstrumentLeg(Head(messages)) \o EncodeDeprecatedInstrumentLegList(Tail(messages))

(* As many Deprecated Instrument Leg as the field that counts them says *)
RECURSIVE ReadDeprecatedInstrumentLegList(_, _)
ReadDeprecatedInstrumentLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeDeprecatedInstrumentLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDeprecatedInstrumentLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Deprecated Instrument Leg of each kind, for the lists that carry them *)
OneDeprecatedInstrumentLeg == { ZeroDeprecatedInstrumentLeg }

(***************************************************************************)
(* Complex Instrument Definition Deprecated Message                        *)
(***************************************************************************)

ComplexInstrumentDefinitionDeprecatedMessage ==
    [ timestamp                             : Sample(8),
      instrumentIdFormerlyKnownAsStrategyId : Sample(4),
      underlyingAssetType                   : Sample(1),
      underlyingAssetAlphanumeric4          : Sample(4),
      productGroupCodeAlphanumeric6         : Sample(6),
      spreadType                            : Sample(1),
      exchange                              : Sample(4),
      instrumentIdSource                    : Sample(1),
      instrumentType                        : Sample(1),
      currency                              : Sample(1),
      settlementCurrency                    : Sample(1),
      matchAlgorithm                        : Sample(1),
      minimumSize                           : Sample(4),
      maximumSize                           : Sample(4),
      tick                                  : Sample(8),
      unitOfMeasure                         : Sample(5),
      unitOfMeasureQuantity                 : Sample(4),
      tradingCollarVariationType            : Sample(1),
      tradingCollarVariation                : Sample(8),
      reserved16                            : Sample(16),
      deprecatedInstrumentLeg               : SampleLists(OneDeprecatedInstrumentLeg) ]

EncodeComplexInstrumentDefinitionDeprecatedMessage(message) ==
    message.timestamp
        \o message.instrumentIdFormerlyKnownAsStrategyId
        \o message.underlyingAssetType
        \o message.underlyingAssetAlphanumeric4
        \o message.productGroupCodeAlphanumeric6
        \o message.spreadType
        \o message.exchange
        \o message.instrumentIdSource
        \o message.instrumentType
        \o message.currency
        \o message.settlementCurrency
        \o message.matchAlgorithm
        \o message.minimumSize
        \o message.maximumSize
        \o message.tick
        \o message.unitOfMeasure
        \o message.unitOfMeasureQuantity
        \o message.tradingCollarVariationType
        \o message.tradingCollarVariation
        \o message.reserved16
        \o EncodeUIntBE(Len(message.deprecatedInstrumentLeg), 1)
        \o EncodeDeprecatedInstrumentLegList(message.deprecatedInstrumentLeg)

DecodeComplexInstrumentDefinitionDeprecatedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentIdFormerlyKnownAsStrategyId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentIdFormerlyKnownAsStrategyId.ok THEN Fail ELSE
    LET underlyingAssetType == ReadBytes(instrumentIdFormerlyKnownAsStrategyId.rest, 1) IN IF ~underlyingAssetType.ok THEN Fail ELSE
    LET underlyingAssetAlphanumeric4 == ReadBytes(underlyingAssetType.rest, 4) IN IF ~underlyingAssetAlphanumeric4.ok THEN Fail ELSE
    LET productGroupCodeAlphanumeric6 == ReadBytes(underlyingAssetAlphanumeric4.rest, 6) IN IF ~productGroupCodeAlphanumeric6.ok THEN Fail ELSE
    LET spreadType == ReadBytes(productGroupCodeAlphanumeric6.rest, 1) IN IF ~spreadType.ok THEN Fail ELSE
    LET exchange == ReadBytes(spreadType.rest, 4) IN IF ~exchange.ok THEN Fail ELSE
    LET instrumentIdSource == ReadBytes(exchange.rest, 1) IN IF ~instrumentIdSource.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(instrumentIdSource.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET currency == ReadBytes(instrumentType.rest, 1) IN IF ~currency.ok THEN Fail ELSE
    LET settlementCurrency == ReadBytes(currency.rest, 1) IN IF ~settlementCurrency.ok THEN Fail ELSE
    LET matchAlgorithm == ReadBytes(settlementCurrency.rest, 1) IN IF ~matchAlgorithm.ok THEN Fail ELSE
    LET minimumSize == ReadBytes(matchAlgorithm.rest, 4) IN IF ~minimumSize.ok THEN Fail ELSE
    LET maximumSize == ReadBytes(minimumSize.rest, 4) IN IF ~maximumSize.ok THEN Fail ELSE
    LET tick == ReadBytes(maximumSize.rest, 8) IN IF ~tick.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(tick.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureQuantity == ReadBytes(unitOfMeasure.rest, 4) IN IF ~unitOfMeasureQuantity.ok THEN Fail ELSE
    LET tradingCollarVariationType == ReadBytes(unitOfMeasureQuantity.rest, 1) IN IF ~tradingCollarVariationType.ok THEN Fail ELSE
    LET tradingCollarVariation == ReadBytes(tradingCollarVariationType.rest, 8) IN IF ~tradingCollarVariation.ok THEN Fail ELSE
    LET reserved16 == ReadBytes(tradingCollarVariation.rest, 16) IN IF ~reserved16.ok THEN Fail ELSE
    LET numberOfLegs == ReadUIntBE(reserved16.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET deprecatedInstrumentLeg == ReadDeprecatedInstrumentLegList(numberOfLegs.rest, numberOfLegs.value) IN IF ~deprecatedInstrumentLeg.ok THEN Fail ELSE
    Ok([ timestamp                             |-> timestamp.value,
         instrumentIdFormerlyKnownAsStrategyId |-> instrumentIdFormerlyKnownAsStrategyId.value,
         underlyingAssetType                   |-> underlyingAssetType.value,
         underlyingAssetAlphanumeric4          |-> underlyingAssetAlphanumeric4.value,
         productGroupCodeAlphanumeric6         |-> productGroupCodeAlphanumeric6.value,
         spreadType                            |-> spreadType.value,
         exchange                              |-> exchange.value,
         instrumentIdSource                    |-> instrumentIdSource.value,
         instrumentType                        |-> instrumentType.value,
         currency                              |-> currency.value,
         settlementCurrency                    |-> settlementCurrency.value,
         matchAlgorithm                        |-> matchAlgorithm.value,
         minimumSize                           |-> minimumSize.value,
         maximumSize                           |-> maximumSize.value,
         tick                                  |-> tick.value,
         unitOfMeasure                         |-> unitOfMeasure.value,
         unitOfMeasureQuantity                 |-> unitOfMeasureQuantity.value,
         tradingCollarVariationType            |-> tradingCollarVariationType.value,
         tradingCollarVariation                |-> tradingCollarVariation.value,
         reserved16                            |-> reserved16.value,
         deprecatedInstrumentLeg               |-> deprecatedInstrumentLeg.value ], deprecatedInstrumentLeg.rest)

ZeroComplexInstrumentDefinitionDeprecatedMessage ==
    [ timestamp                             |-> [i \in 1 .. 8 |-> 0],
      instrumentIdFormerlyKnownAsStrategyId |-> [i \in 1 .. 4 |-> 0],
      underlyingAssetType                   |-> [i \in 1 .. 1 |-> 0],
      underlyingAssetAlphanumeric4          |-> [i \in 1 .. 4 |-> 0],
      productGroupCodeAlphanumeric6         |-> [i \in 1 .. 6 |-> 0],
      spreadType                            |-> [i \in 1 .. 1 |-> 0],
      exchange                              |-> [i \in 1 .. 4 |-> 0],
      instrumentIdSource                    |-> [i \in 1 .. 1 |-> 0],
      instrumentType                        |-> [i \in 1 .. 1 |-> 0],
      currency                              |-> [i \in 1 .. 1 |-> 0],
      settlementCurrency                    |-> [i \in 1 .. 1 |-> 0],
      matchAlgorithm                        |-> [i \in 1 .. 1 |-> 0],
      minimumSize                           |-> [i \in 1 .. 4 |-> 0],
      maximumSize                           |-> [i \in 1 .. 4 |-> 0],
      tick                                  |-> [i \in 1 .. 8 |-> 0],
      unitOfMeasure                         |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureQuantity                 |-> [i \in 1 .. 4 |-> 0],
      tradingCollarVariationType            |-> [i \in 1 .. 1 |-> 0],
      tradingCollarVariation                |-> [i \in 1 .. 8 |-> 0],
      reserved16                            |-> [i \in 1 .. 16 |-> 0],
      deprecatedInstrumentLeg               |-> << >> ]

(* Complex Instrument Definition Deprecated Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexInstrumentDefinitionDeprecatedMessage ==
    { ZeroComplexInstrumentDefinitionDeprecatedMessage }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.instrumentIdFormerlyKnownAsStrategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.underlyingAssetType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.underlyingAssetAlphanumeric4 = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.productGroupCodeAlphanumeric6 = one] : one \in Sample(6) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.spreadType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.exchange = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.instrumentIdSource = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.currency = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.settlementCurrency = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.matchAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.minimumSize = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.maximumSize = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.tick = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.unitOfMeasureQuantity = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.tradingCollarVariationType = one] : one \in Sample(1) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.tradingCollarVariation = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.reserved16 = one] : one \in Sample(16) }
        \cup { [ZeroComplexInstrumentDefinitionDeprecatedMessage EXCEPT !.deprecatedInstrumentLeg = one] : one \in SampleLists(OneDeprecatedInstrumentLeg) }

(***************************************************************************)
(* System State Message: 18 bytes                                          *)
(***************************************************************************)

SystemStateMessage ==
    [ timestamp    : Sample(8),
      doMVersion   : Sample(8),
      sessionId    : Sample(1),
      systemStatus : Sample(1) ]

EncodeSystemStateMessage(message) ==
    message.timestamp
        \o message.doMVersion
        \o message.sessionId
        \o message.systemStatus

DecodeSystemStateMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET doMVersion == ReadBytes(timestamp.rest, 8) IN IF ~doMVersion.ok THEN Fail ELSE
    LET sessionId == ReadBytes(doMVersion.rest, 1) IN IF ~sessionId.ok THEN Fail ELSE
    LET systemStatus == ReadBytes(sessionId.rest, 1) IN IF ~systemStatus.ok THEN Fail ELSE
    Ok([ timestamp    |-> timestamp.value,
         doMVersion   |-> doMVersion.value,
         sessionId    |-> sessionId.value,
         systemStatus |-> systemStatus.value ], systemStatus.rest)

ZeroSystemStateMessage ==
    [ timestamp    |-> [i \in 1 .. 8 |-> 0],
      doMVersion   |-> [i \in 1 .. 8 |-> 0],
      sessionId    |-> [i \in 1 .. 1 |-> 0],
      systemStatus |-> [i \in 1 .. 1 |-> 0] ]

(* System State Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemStateMessage ==
    { ZeroSystemStateMessage }
        \cup { [ZeroSystemStateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSystemStateMessage EXCEPT !.doMVersion = one] : one \in Sample(8) }
        \cup { [ZeroSystemStateMessage EXCEPT !.sessionId = one] : one \in Sample(1) }
        \cup { [ZeroSystemStateMessage EXCEPT !.systemStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Instrument Trading Status Notification Message: 14 bytes                *)
(***************************************************************************)

InstrumentTradingStatusNotificationMessage ==
    [ timestamp     : Sample(8),
      instrumentId  : Sample(4),
      tradingStatus : Sample(1),
      marketState   : Sample(1) ]

EncodeInstrumentTradingStatusNotificationMessage(message) ==
    message.timestamp
        \o message.instrumentId
        \o message.tradingStatus
        \o message.marketState

DecodeInstrumentTradingStatusNotificationMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(instrumentId.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET marketState == ReadBytes(tradingStatus.rest, 1) IN IF ~marketState.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         instrumentId  |-> instrumentId.value,
         tradingStatus |-> tradingStatus.value,
         marketState   |-> marketState.value ], marketState.rest)

ZeroInstrumentTradingStatusNotificationMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      instrumentId  |-> [i \in 1 .. 4 |-> 0],
      tradingStatus |-> [i \in 1 .. 1 |-> 0],
      marketState   |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Trading Status Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentTradingStatusNotificationMessage ==
    { ZeroInstrumentTradingStatusNotificationMessage }
        \cup { [ZeroInstrumentTradingStatusNotificationMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentTradingStatusNotificationMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentTradingStatusNotificationMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentTradingStatusNotificationMessage EXCEPT !.marketState = one] : one \in Sample(1) }

(***************************************************************************)
(* Anticipated Opening Price Message: 25 bytes                             *)
(***************************************************************************)

AnticipatedOpeningPriceMessage ==
    [ timestamp               : Sample(8),
      instrumentId            : Sample(4),
      anticipatedOpeningPrice : Sample(8),
      openingMatchQuantity    : Sample(4),
      instrumentType          : Sample(1) ]

EncodeAnticipatedOpeningPriceMessage(message) ==
    message.timestamp
        \o message.instrumentId
        \o message.anticipatedOpeningPrice
        \o message.openingMatchQuantity
        \o message.instrumentType

DecodeAnticipatedOpeningPriceMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET anticipatedOpeningPrice == ReadBytes(instrumentId.rest, 8) IN IF ~anticipatedOpeningPrice.ok THEN Fail ELSE
    LET openingMatchQuantity == ReadBytes(anticipatedOpeningPrice.rest, 4) IN IF ~openingMatchQuantity.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(openingMatchQuantity.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    Ok([ timestamp               |-> timestamp.value,
         instrumentId            |-> instrumentId.value,
         anticipatedOpeningPrice |-> anticipatedOpeningPrice.value,
         openingMatchQuantity    |-> openingMatchQuantity.value,
         instrumentType          |-> instrumentType.value ], instrumentType.rest)

ZeroAnticipatedOpeningPriceMessage ==
    [ timestamp               |-> [i \in 1 .. 8 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      anticipatedOpeningPrice |-> [i \in 1 .. 8 |-> 0],
      openingMatchQuantity    |-> [i \in 1 .. 4 |-> 0],
      instrumentType          |-> [i \in 1 .. 1 |-> 0] ]

(* Anticipated Opening Price Message at zero, then each field in turn at the values it is checked at *)
CheckedAnticipatedOpeningPriceMessage ==
    { ZeroAnticipatedOpeningPriceMessage }
        \cup { [ZeroAnticipatedOpeningPriceMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAnticipatedOpeningPriceMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroAnticipatedOpeningPriceMessage EXCEPT !.anticipatedOpeningPrice = one] : one \in Sample(8) }
        \cup { [ZeroAnticipatedOpeningPriceMessage EXCEPT !.openingMatchQuantity = one] : one \in Sample(4) }
        \cup { [ZeroAnticipatedOpeningPriceMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }

(***************************************************************************)
(* Settlement Price Update Message: 24 bytes                               *)
(***************************************************************************)

SettlementPriceUpdateMessage ==
    [ timestamp                     : Sample(8),
      tradeDate                     : Sample(2),
      instrumentId                  : Sample(4),
      settlementPrice               : Sample(8),
      settlementPriceType           : Sample(1),
      settlementPriceTypeCalcMethod : Sample(1) ]

EncodeSettlementPriceUpdateMessage(message) ==
    message.timestamp
        \o message.tradeDate
        \o message.instrumentId
        \o message.settlementPrice
        \o message.settlementPriceType
        \o message.settlementPriceTypeCalcMethod

DecodeSettlementPriceUpdateMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timestamp.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(tradeDate.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(instrumentId.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET settlementPriceType == ReadBytes(settlementPrice.rest, 1) IN IF ~settlementPriceType.ok THEN Fail ELSE
    LET settlementPriceTypeCalcMethod == ReadBytes(settlementPriceType.rest, 1) IN IF ~settlementPriceTypeCalcMethod.ok THEN Fail ELSE
    Ok([ timestamp                     |-> timestamp.value,
         tradeDate                     |-> tradeDate.value,
         instrumentId                  |-> instrumentId.value,
         settlementPrice               |-> settlementPrice.value,
         settlementPriceType           |-> settlementPriceType.value,
         settlementPriceTypeCalcMethod |-> settlementPriceTypeCalcMethod.value ], settlementPriceTypeCalcMethod.rest)

ZeroSettlementPriceUpdateMessage ==
    [ timestamp                     |-> [i \in 1 .. 8 |-> 0],
      tradeDate                     |-> [i \in 1 .. 2 |-> 0],
      instrumentId                  |-> [i \in 1 .. 4 |-> 0],
      settlementPrice               |-> [i \in 1 .. 8 |-> 0],
      settlementPriceType           |-> [i \in 1 .. 1 |-> 0],
      settlementPriceTypeCalcMethod |-> [i \in 1 .. 1 |-> 0] ]

(* Settlement Price Update Message at zero, then each field in turn at the values it is checked at *)
CheckedSettlementPriceUpdateMessage ==
    { ZeroSettlementPriceUpdateMessage }
        \cup { [ZeroSettlementPriceUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceUpdateMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroSettlementPriceUpdateMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroSettlementPriceUpdateMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceUpdateMessage EXCEPT !.settlementPriceType = one] : one \in Sample(1) }
        \cup { [ZeroSettlementPriceUpdateMessage EXCEPT !.settlementPriceTypeCalcMethod = one] : one \in Sample(1) }

(***************************************************************************)
(* Open Interest Update Message: 18 bytes                                  *)
(***************************************************************************)

OpenInterestUpdateMessage ==
    [ timestamp            : Sample(8),
      tradeDate            : Sample(2),
      instrumentId         : Sample(4),
      openInterestQuantity : Sample(4) ]

EncodeOpenInterestUpdateMessage(message) ==
    message.timestamp
        \o message.tradeDate
        \o message.instrumentId
        \o message.openInterestQuantity

DecodeOpenInterestUpdateMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timestamp.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(tradeDate.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET openInterestQuantity == ReadBytes(instrumentId.rest, 4) IN IF ~openInterestQuantity.ok THEN Fail ELSE
    Ok([ timestamp            |-> timestamp.value,
         tradeDate            |-> tradeDate.value,
         instrumentId         |-> instrumentId.value,
         openInterestQuantity |-> openInterestQuantity.value ], openInterestQuantity.rest)

ZeroOpenInterestUpdateMessage ==
    [ timestamp            |-> [i \in 1 .. 8 |-> 0],
      tradeDate            |-> [i \in 1 .. 2 |-> 0],
      instrumentId         |-> [i \in 1 .. 4 |-> 0],
      openInterestQuantity |-> [i \in 1 .. 4 |-> 0] ]

(* Open Interest Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestUpdateMessage ==
    { ZeroOpenInterestUpdateMessage }
        \cup { [ZeroOpenInterestUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOpenInterestUpdateMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroOpenInterestUpdateMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestUpdateMessage EXCEPT !.openInterestQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Total Volume Update Message: 18 bytes                                   *)
(***************************************************************************)

TotalVolumeUpdateMessage ==
    [ timestamp    : Sample(8),
      tradeDate    : Sample(2),
      instrumentId : Sample(4),
      totalVolume  : Sample(4) ]

EncodeTotalVolumeUpdateMessage(message) ==
    message.timestamp
        \o message.tradeDate
        \o message.instrumentId
        \o message.totalVolume

DecodeTotalVolumeUpdateMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timestamp.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(tradeDate.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(instrumentId.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    Ok([ timestamp    |-> timestamp.value,
         tradeDate    |-> tradeDate.value,
         instrumentId |-> instrumentId.value,
         totalVolume  |-> totalVolume.value ], totalVolume.rest)

ZeroTotalVolumeUpdateMessage ==
    [ timestamp    |-> [i \in 1 .. 8 |-> 0],
      tradeDate    |-> [i \in 1 .. 2 |-> 0],
      instrumentId |-> [i \in 1 .. 4 |-> 0],
      totalVolume  |-> [i \in 1 .. 4 |-> 0] ]

(* Total Volume Update Message at zero, then each field in turn at the values it is checked at *)
CheckedTotalVolumeUpdateMessage ==
    { ZeroTotalVolumeUpdateMessage }
        \cup { [ZeroTotalVolumeUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTotalVolumeUpdateMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroTotalVolumeUpdateMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroTotalVolumeUpdateMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }

(***************************************************************************)
(* Instrument Clear Message: 12 bytes                                      *)
(***************************************************************************)

InstrumentClearMessage ==
    [ timestamp    : Sample(8),
      instrumentId : Sample(4) ]

EncodeInstrumentClearMessage(message) ==
    message.timestamp
        \o message.instrumentId

DecodeInstrumentClearMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    Ok([ timestamp    |-> timestamp.value,
         instrumentId |-> instrumentId.value ], instrumentId.rest)

ZeroInstrumentClearMessage ==
    [ timestamp    |-> [i \in 1 .. 8 |-> 0],
      instrumentId |-> [i \in 1 .. 4 |-> 0] ]

(* Instrument Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentClearMessage ==
    { ZeroInstrumentClearMessage }
        \cup { [ZeroInstrumentClearMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentClearMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Order Message: 35 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ timestamp      : Sample(8),
      instrumentId   : Sample(4),
      orderType      : Sample(1),
      orderId        : Sample(8),
      orderSide      : Sample(1),
      price          : Sample(8),
      size           : Sample(4),
      instrumentType : Sample(1) ]

EncodeAddOrderMessage(message) ==
    message.timestamp
        \o message.instrumentId
        \o message.orderType
        \o message.orderId
        \o message.orderSide
        \o message.price
        \o message.size
        \o message.instrumentType

DecodeAddOrderMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderType == ReadBytes(instrumentId.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderType.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderSide == ReadBytes(orderId.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET price == ReadBytes(orderSide.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET size == ReadBytes(price.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(size.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         instrumentId   |-> instrumentId.value,
         orderType      |-> orderType.value,
         orderId        |-> orderId.value,
         orderSide      |-> orderSide.value,
         price          |-> price.value,
         size           |-> size.value,
         instrumentType |-> instrumentType.value ], instrumentType.rest)

ZeroAddOrderMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      instrumentId   |-> [i \in 1 .. 4 |-> 0],
      orderType      |-> [i \in 1 .. 1 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      orderSide      |-> [i \in 1 .. 1 |-> 0],
      price          |-> [i \in 1 .. 8 |-> 0],
      size           |-> [i \in 1 .. 4 |-> 0],
      instrumentType |-> [i \in 1 .. 1 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }

(***************************************************************************)
(* Modify Order Message: 34 bytes                                          *)
(***************************************************************************)

ModifyOrderMessage ==
    [ timestamp      : Sample(8),
      instrumentId   : Sample(4),
      orderId        : Sample(8),
      price          : Sample(8),
      sizeFlags      : Sample(4),
      orderSide      : Sample(1),
      instrumentType : Sample(1) ]

EncodeModifyOrderMessage(message) ==
    message.timestamp
        \o message.instrumentId
        \o message.orderId
        \o message.price
        \o message.sizeFlags
        \o message.orderSide
        \o message.instrumentType

DecodeModifyOrderMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderId == ReadBytes(instrumentId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET sizeFlags == ReadBytes(price.rest, 4) IN IF ~sizeFlags.ok THEN Fail ELSE
    LET orderSide == ReadBytes(sizeFlags.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(orderSide.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         instrumentId   |-> instrumentId.value,
         orderId        |-> orderId.value,
         price          |-> price.value,
         sizeFlags      |-> sizeFlags.value,
         orderSide      |-> orderSide.value,
         instrumentType |-> instrumentType.value ], instrumentType.rest)

ZeroModifyOrderMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      instrumentId   |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      price          |-> [i \in 1 .. 8 |-> 0],
      sizeFlags      |-> [i \in 1 .. 4 |-> 0],
      orderSide      |-> [i \in 1 .. 1 |-> 0],
      instrumentType |-> [i \in 1 .. 1 |-> 0] ]

(* Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderMessage ==
    { ZeroModifyOrderMessage }
        \cup { [ZeroModifyOrderMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.sizeFlags = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }

(***************************************************************************)
(* Delete Order Message: 22 bytes                                          *)
(***************************************************************************)

DeleteOrderMessage ==
    [ timestamp      : Sample(8),
      instrumentId   : Sample(4),
      orderId        : Sample(8),
      orderSide      : Sample(1),
      instrumentType : Sample(1) ]

EncodeDeleteOrderMessage(message) ==
    message.timestamp
        \o message.instrumentId
        \o message.orderId
        \o message.orderSide
        \o message.instrumentType

DecodeDeleteOrderMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderId == ReadBytes(instrumentId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderSide == ReadBytes(orderId.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(orderSide.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         instrumentId   |-> instrumentId.value,
         orderId        |-> orderId.value,
         orderSide      |-> orderSide.value,
         instrumentType |-> instrumentType.value ], instrumentType.rest)

ZeroDeleteOrderMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      instrumentId   |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      orderSide      |-> [i \in 1 .. 1 |-> 0],
      instrumentType |-> [i \in 1 .. 1 |-> 0] ]

(* Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMessage ==
    { ZeroDeleteOrderMessage }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Execution Message: 62 bytes                                       *)
(***************************************************************************)

OrderExecutionMessage ==
    [ timestamp        : Sample(8),
      tradeDate        : Sample(2),
      instrumentId     : Sample(4),
      buyOrderId       : Sample(8),
      sellOrderId      : Sample(8),
      aggressorSide    : Sample(1),
      tradeId          : Sample(8),
      correctionNumber : Sample(1),
      price            : Sample(8),
      size             : Sample(4),
      tradeType        : Sample(1),
      complexTradeId   : Sample(8),
      instrumentType   : Sample(1) ]

EncodeOrderExecutionMessage(message) ==
    message.timestamp
        \o message.tradeDate
        \o message.instrumentId
        \o message.buyOrderId
        \o message.sellOrderId
        \o message.aggressorSide
        \o message.tradeId
        \o message.correctionNumber
        \o message.price
        \o message.size
        \o message.tradeType
        \o message.complexTradeId
        \o message.instrumentType

DecodeOrderExecutionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timestamp.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(tradeDate.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET buyOrderId == ReadBytes(instrumentId.rest, 8) IN IF ~buyOrderId.ok THEN Fail ELSE
    LET sellOrderId == ReadBytes(buyOrderId.rest, 8) IN IF ~sellOrderId.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(sellOrderId.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET tradeId == ReadBytes(aggressorSide.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET correctionNumber == ReadBytes(tradeId.rest, 1) IN IF ~correctionNumber.ok THEN Fail ELSE
    LET price == ReadBytes(correctionNumber.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET size == ReadBytes(price.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET tradeType == ReadBytes(size.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET complexTradeId == ReadBytes(tradeType.rest, 8) IN IF ~complexTradeId.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(complexTradeId.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         tradeDate        |-> tradeDate.value,
         instrumentId     |-> instrumentId.value,
         buyOrderId       |-> buyOrderId.value,
         sellOrderId      |-> sellOrderId.value,
         aggressorSide    |-> aggressorSide.value,
         tradeId          |-> tradeId.value,
         correctionNumber |-> correctionNumber.value,
         price            |-> price.value,
         size             |-> size.value,
         tradeType        |-> tradeType.value,
         complexTradeId   |-> complexTradeId.value,
         instrumentType   |-> instrumentType.value ], instrumentType.rest)

ZeroOrderExecutionMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      tradeDate        |-> [i \in 1 .. 2 |-> 0],
      instrumentId     |-> [i \in 1 .. 4 |-> 0],
      buyOrderId       |-> [i \in 1 .. 8 |-> 0],
      sellOrderId      |-> [i \in 1 .. 8 |-> 0],
      aggressorSide    |-> [i \in 1 .. 1 |-> 0],
      tradeId          |-> [i \in 1 .. 8 |-> 0],
      correctionNumber |-> [i \in 1 .. 1 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      size             |-> [i \in 1 .. 4 |-> 0],
      tradeType        |-> [i \in 1 .. 1 |-> 0],
      complexTradeId   |-> [i \in 1 .. 8 |-> 0],
      instrumentType   |-> [i \in 1 .. 1 |-> 0] ]

(* Order Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutionMessage ==
    { ZeroOrderExecutionMessage }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.buyOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.sellOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.correctionNumber = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.complexTradeId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Cancel Message: 36 bytes                                          *)
(***************************************************************************)

TradeCancelMessage ==
    [ timestamp        : Sample(8),
      tradeDate        : Sample(2),
      instrumentId     : Sample(4),
      tradeId          : Sample(8),
      correctionNumber : Sample(1),
      price            : Sample(8),
      size             : Sample(4),
      instrumentType   : Sample(1) ]

EncodeTradeCancelMessage(message) ==
    message.timestamp
        \o message.tradeDate
        \o message.instrumentId
        \o message.tradeId
        \o message.correctionNumber
        \o message.price
        \o message.size
        \o message.instrumentType

DecodeTradeCancelMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timestamp.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(tradeDate.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(instrumentId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET correctionNumber == ReadBytes(tradeId.rest, 1) IN IF ~correctionNumber.ok THEN Fail ELSE
    LET price == ReadBytes(correctionNumber.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET size == ReadBytes(price.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(size.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         tradeDate        |-> tradeDate.value,
         instrumentId     |-> instrumentId.value,
         tradeId          |-> tradeId.value,
         correctionNumber |-> correctionNumber.value,
         price            |-> price.value,
         size             |-> size.value,
         instrumentType   |-> instrumentType.value ], instrumentType.rest)

ZeroTradeCancelMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      tradeDate        |-> [i \in 1 .. 2 |-> 0],
      instrumentId     |-> [i \in 1 .. 4 |-> 0],
      tradeId          |-> [i \in 1 .. 8 |-> 0],
      correctionNumber |-> [i \in 1 .. 1 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      size             |-> [i \in 1 .. 4 |-> 0],
      instrumentType   |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelMessage ==
    { ZeroTradeCancelMessage }
        \cup { [ZeroTradeCancelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.correctionNumber = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }

(***************************************************************************)
(* Data, selected by Message Type                                          *)
(***************************************************************************)

SimpleInstrumentDefinitionMessageCode == 1  \* 0x01
ComplexInstrumentDefinitionMessageCode == 17  \* 0x11
ComplexInstrumentDefinitionDeprecatedMessageCode == 2  \* 0x02
SystemStateMessageCode == 3  \* 0x03
InstrumentTradingStatusNotificationMessageCode == 4  \* 0x04
AnticipatedOpeningPriceMessageCode == 5  \* 0x05
SettlementPriceUpdateMessageCode == 6  \* 0x06
OpenInterestUpdateMessageCode == 7  \* 0x07
TotalVolumeUpdateMessageCode == 8  \* 0x08
InstrumentClearMessageCode == 9  \* 0x09
AddOrderMessageCode == 10  \* 0x0a
ModifyOrderMessageCode == 11  \* 0x0b
DeleteOrderMessageCode == 12  \* 0x0c
OrderExecutionMessageCode == 13  \* 0x0d
TradeCancelMessageCode == 14  \* 0x0e

Data ==
    [ tag : {SimpleInstrumentDefinitionMessageCode}, body : SimpleInstrumentDefinitionMessage ]
        \cup [ tag : {ComplexInstrumentDefinitionMessageCode}, body : ComplexInstrumentDefinitionMessage ]
        \cup [ tag : {ComplexInstrumentDefinitionDeprecatedMessageCode}, body : ComplexInstrumentDefinitionDeprecatedMessage ]
        \cup [ tag : {SystemStateMessageCode}, body : SystemStateMessage ]
        \cup [ tag : {InstrumentTradingStatusNotificationMessageCode}, body : InstrumentTradingStatusNotificationMessage ]
        \cup [ tag : {AnticipatedOpeningPriceMessageCode}, body : AnticipatedOpeningPriceMessage ]
        \cup [ tag : {SettlementPriceUpdateMessageCode}, body : SettlementPriceUpdateMessage ]
        \cup [ tag : {OpenInterestUpdateMessageCode}, body : OpenInterestUpdateMessage ]
        \cup [ tag : {TotalVolumeUpdateMessageCode}, body : TotalVolumeUpdateMessage ]
        \cup [ tag : {InstrumentClearMessageCode}, body : InstrumentClearMessage ]
        \cup [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {ModifyOrderMessageCode}, body : ModifyOrderMessage ]
        \cup [ tag : {DeleteOrderMessageCode}, body : DeleteOrderMessage ]
        \cup [ tag : {OrderExecutionMessageCode}, body : OrderExecutionMessage ]
        \cup [ tag : {TradeCancelMessageCode}, body : TradeCancelMessage ]

EncodeData(message) ==
    CASE message.tag = SimpleInstrumentDefinitionMessageCode -> EncodeSimpleInstrumentDefinitionMessage(message.body)
      [] message.tag = ComplexInstrumentDefinitionMessageCode -> EncodeComplexInstrumentDefinitionMessage(message.body)
      [] message.tag = ComplexInstrumentDefinitionDeprecatedMessageCode -> EncodeComplexInstrumentDefinitionDeprecatedMessage(message.body)
      [] message.tag = SystemStateMessageCode -> EncodeSystemStateMessage(message.body)
      [] message.tag = InstrumentTradingStatusNotificationMessageCode -> EncodeInstrumentTradingStatusNotificationMessage(message.body)
      [] message.tag = AnticipatedOpeningPriceMessageCode -> EncodeAnticipatedOpeningPriceMessage(message.body)
      [] message.tag = SettlementPriceUpdateMessageCode -> EncodeSettlementPriceUpdateMessage(message.body)
      [] message.tag = OpenInterestUpdateMessageCode -> EncodeOpenInterestUpdateMessage(message.body)
      [] message.tag = TotalVolumeUpdateMessageCode -> EncodeTotalVolumeUpdateMessage(message.body)
      [] message.tag = InstrumentClearMessageCode -> EncodeInstrumentClearMessage(message.body)
      [] message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = ModifyOrderMessageCode -> EncodeModifyOrderMessage(message.body)
      [] message.tag = DeleteOrderMessageCode -> EncodeDeleteOrderMessage(message.body)
      [] message.tag = OrderExecutionMessageCode -> EncodeOrderExecutionMessage(message.body)
      [] message.tag = TradeCancelMessageCode -> EncodeTradeCancelMessage(message.body)

DecodeData(tag, bytes) ==
    LET read ==
            CASE tag = SimpleInstrumentDefinitionMessageCode -> DecodeSimpleInstrumentDefinitionMessage(bytes)
              [] tag = ComplexInstrumentDefinitionMessageCode -> DecodeComplexInstrumentDefinitionMessage(bytes)
              [] tag = ComplexInstrumentDefinitionDeprecatedMessageCode -> DecodeComplexInstrumentDefinitionDeprecatedMessage(bytes)
              [] tag = SystemStateMessageCode -> DecodeSystemStateMessage(bytes)
              [] tag = InstrumentTradingStatusNotificationMessageCode -> DecodeInstrumentTradingStatusNotificationMessage(bytes)
              [] tag = AnticipatedOpeningPriceMessageCode -> DecodeAnticipatedOpeningPriceMessage(bytes)
              [] tag = SettlementPriceUpdateMessageCode -> DecodeSettlementPriceUpdateMessage(bytes)
              [] tag = OpenInterestUpdateMessageCode -> DecodeOpenInterestUpdateMessage(bytes)
              [] tag = TotalVolumeUpdateMessageCode -> DecodeTotalVolumeUpdateMessage(bytes)
              [] tag = InstrumentClearMessageCode -> DecodeInstrumentClearMessage(bytes)
              [] tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = ModifyOrderMessageCode -> DecodeModifyOrderMessage(bytes)
              [] tag = DeleteOrderMessageCode -> DecodeDeleteOrderMessage(bytes)
              [] tag = OrderExecutionMessageCode -> DecodeOrderExecutionMessage(bytes)
              [] tag = TradeCancelMessageCode -> DecodeTradeCancelMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroData == [tag |-> SimpleInstrumentDefinitionMessageCode, body |-> ZeroSimpleInstrumentDefinitionMessage]

(* Each Data in turn, at the values the message it names is checked at *)
CheckedData ==
    { [tag |-> SimpleInstrumentDefinitionMessageCode, body |-> one] : one \in CheckedSimpleInstrumentDefinitionMessage }
        \cup { [tag |-> ComplexInstrumentDefinitionMessageCode, body |-> one] : one \in CheckedComplexInstrumentDefinitionMessage }
        \cup { [tag |-> ComplexInstrumentDefinitionDeprecatedMessageCode, body |-> one] : one \in CheckedComplexInstrumentDefinitionDeprecatedMessage }
        \cup { [tag |-> SystemStateMessageCode, body |-> one] : one \in CheckedSystemStateMessage }
        \cup { [tag |-> InstrumentTradingStatusNotificationMessageCode, body |-> one] : one \in CheckedInstrumentTradingStatusNotificationMessage }
        \cup { [tag |-> AnticipatedOpeningPriceMessageCode, body |-> one] : one \in CheckedAnticipatedOpeningPriceMessage }
        \cup { [tag |-> SettlementPriceUpdateMessageCode, body |-> one] : one \in CheckedSettlementPriceUpdateMessage }
        \cup { [tag |-> OpenInterestUpdateMessageCode, body |-> one] : one \in CheckedOpenInterestUpdateMessage }
        \cup { [tag |-> TotalVolumeUpdateMessageCode, body |-> one] : one \in CheckedTotalVolumeUpdateMessage }
        \cup { [tag |-> InstrumentClearMessageCode, body |-> one] : one \in CheckedInstrumentClearMessage }
        \cup { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> ModifyOrderMessageCode, body |-> one] : one \in CheckedModifyOrderMessage }
        \cup { [tag |-> DeleteOrderMessageCode, body |-> one] : one \in CheckedDeleteOrderMessage }
        \cup { [tag |-> OrderExecutionMessageCode, body |-> one] : one \in CheckedOrderExecutionMessage }
        \cup { [tag |-> TradeCancelMessageCode, body |-> one] : one \in CheckedTradeCancelMessage }

(***************************************************************************)
(* Application Message                                                     *)
(***************************************************************************)

ApplicationMessage ==
    [ data : Data ]

EncodeApplicationMessage(message) ==
    EncodeUIntBE(message.data.tag, 1)
        \o EncodeData(message.data)

DecodeApplicationMessage(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET data == DecodeData(messageType.value, messageType.rest) IN IF ~data.ok THEN Fail ELSE
    Ok([ data |-> data.value ], data.rest)

ZeroApplicationMessage ==
    [ data |-> ZeroData ]

(* Application Message at zero, then each field in turn at the values it is checked at *)
CheckedApplicationMessage ==
    { ZeroApplicationMessage }
        \cup { [ZeroApplicationMessage EXCEPT !.data = one] : one \in CheckedData }

(***************************************************************************)
(* Payload, selected by Packet Type                                        *)
(***************************************************************************)

ApplicationMessageCode == 3  \* 0x03
HeartbeatCode == 0  \* 0x00
StartOfSessionCode == 1  \* 0x01
EndOfSessionCode == 2  \* 0x02

Payload ==
    [ tag : {ApplicationMessageCode}, body : ApplicationMessage ]
        \cup [ tag : {HeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {StartOfSessionCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {EndOfSessionCode}, body : {[empty |-> 0]} ]

EncodePayload(message) ==
    CASE message.tag = ApplicationMessageCode -> EncodeApplicationMessage(message.body)
      [] message.tag = HeartbeatCode -> << >>
      [] message.tag = StartOfSessionCode -> << >>
      [] message.tag = EndOfSessionCode -> << >>

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = ApplicationMessageCode -> DecodeApplicationMessage(bytes)
              [] tag = HeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = StartOfSessionCode -> Ok([empty |-> 0], bytes)
              [] tag = EndOfSessionCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> ApplicationMessageCode, body |-> ZeroApplicationMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> ApplicationMessageCode, body |-> one] : one \in CheckedApplicationMessage }
        \cup { [tag |-> HeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> StartOfSessionCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Mach Message, framed by Packet Length                                   *)
(***************************************************************************)

MachMessage ==
    [ sequenceNumber : Sample(8),
      sessionNumber  : Sample(1),
      payload        : Payload ]

EncodeMachMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o message.sessionNumber
        \o EncodePayload(message.payload)

(* Packet Length counts the bytes it frames, so it is written from them *)
EncodeMachMessage(message) ==
    LET body == EncodeMachMessageBody(message)
    IN  message.sequenceNumber \o EncodeUIntLE(Len(body) + 10, 2) \o body

DecodeMachMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET length == ReadUIntLE(sequenceNumber.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 10 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET packetType == ReadUIntBE(framed, 1) IN IF ~packetType.ok THEN Fail ELSE
    LET sessionNumber == ReadBytes(packetType.rest, 1) IN IF ~sessionNumber.ok THEN Fail ELSE
    LET payload == DecodePayload(packetType.value, sessionNumber.rest) IN IF ~payload.ok THEN Fail ELSE
    IF payload.rest # << >> THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value,
         sessionNumber  |-> sessionNumber.value,
         payload        |-> payload.value ], beyond)

ZeroMachMessage ==
    [ sequenceNumber |-> [i \in 1 .. 8 |-> 0],
      sessionNumber  |-> [i \in 1 .. 1 |-> 0],
      payload        |-> ZeroPayload ]

(* Mach Message at zero, then each field in turn at the values it is checked at *)
CheckedMachMessage ==
    { ZeroMachMessage }
        \cup { [ZeroMachMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMachMessage EXCEPT !.sessionNumber = one] : one \in Sample(1) }
        \cup { [ZeroMachMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(* Does a Mach Message end the session? Nothing may follow one that does *)
EndsSessionMachMessage(message) == message.payload.tag \in {EndOfSessionCode}

(* A run of Mach Message, written one after another *)
RECURSIVE EncodeMachMessageList(_)
EncodeMachMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMachMessage(Head(messages)) \o EncodeMachMessageList(Tail(messages))

(* As many Mach Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
(* Only the last of them may end the session, so one that does with bytes left fails *)
RECURSIVE ReadMachMessageAll(_)
ReadMachMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMachMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE IF EndsSessionMachMessage(one.value) /\ one.rest # << >> THEN Fail
             ELSE LET more == ReadMachMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mach Message of each kind, for the lists that carry them *)
OneMachMessage ==
    { [ZeroMachMessage EXCEPT !.payload = [tag |-> ApplicationMessageCode, body |-> ZeroApplicationMessage]],
      [ZeroMachMessage EXCEPT !.payload = [tag |-> HeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroMachMessage EXCEPT !.payload = [tag |-> StartOfSessionCode, body |-> [empty |-> 0]]],
      [ZeroMachMessage EXCEPT !.payload = [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]] }

(* The runs of Mach Message checked: none, one, two of a kind and each kind followed by *)
(* another, keeping those in which only the last may end the session *)
SampleMachMessageLists ==
    { run \in SampleLists(OneMachMessage) \cup { <<one, other>> : one \in OneMachMessage, other \in OneMachMessage } :
          \A at \in 1 .. Len(run) - 1 : ~EndsSessionMachMessage(run[at]) }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ machMessage : SampleMachMessageLists ]

EncodePacket(message) ==
    EncodeMachMessageList(message.machMessage)

DecodePacket(bytes) ==
    LET machMessage == ReadMachMessageAll(bytes) IN IF ~machMessage.ok THEN Fail ELSE
    Ok([ machMessage |-> machMessage.value ], machMessage.rest)

ZeroPacket ==
    [ machMessage |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.machMessage = one] : one \in SampleMachMessageLists }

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

(* Every Simple Instrument Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSimpleInstrumentDefinitionMessage ==
    \A message \in CheckedSimpleInstrumentDefinitionMessage :
        LET read == DecodeSimpleInstrumentDefinitionMessage(EncodeSimpleInstrumentDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentLeg ==
    \A message \in CheckedInstrumentLeg :
        LET read == DecodeInstrumentLeg(EncodeInstrumentLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Instrument Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexInstrumentDefinitionMessage ==
    \A message \in CheckedComplexInstrumentDefinitionMessage :
        LET read == DecodeComplexInstrumentDefinitionMessage(EncodeComplexInstrumentDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Deprecated Instrument Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripDeprecatedInstrumentLeg ==
    \A message \in CheckedDeprecatedInstrumentLeg :
        LET read == DecodeDeprecatedInstrumentLeg(EncodeDeprecatedInstrumentLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Instrument Definition Deprecated Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexInstrumentDefinitionDeprecatedMessage ==
    \A message \in CheckedComplexInstrumentDefinitionDeprecatedMessage :
        LET read == DecodeComplexInstrumentDefinitionDeprecatedMessage(EncodeComplexInstrumentDefinitionDeprecatedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemStateMessage ==
    \A message \in CheckedSystemStateMessage :
        LET read == DecodeSystemStateMessage(EncodeSystemStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Trading Status Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentTradingStatusNotificationMessage ==
    \A message \in CheckedInstrumentTradingStatusNotificationMessage :
        LET read == DecodeInstrumentTradingStatusNotificationMessage(EncodeInstrumentTradingStatusNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Anticipated Opening Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAnticipatedOpeningPriceMessage ==
    \A message \in CheckedAnticipatedOpeningPriceMessage :
        LET read == DecodeAnticipatedOpeningPriceMessage(EncodeAnticipatedOpeningPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Price Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementPriceUpdateMessage ==
    \A message \in CheckedSettlementPriceUpdateMessage :
        LET read == DecodeSettlementPriceUpdateMessage(EncodeSettlementPriceUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open Interest Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenInterestUpdateMessage ==
    \A message \in CheckedOpenInterestUpdateMessage :
        LET read == DecodeOpenInterestUpdateMessage(EncodeOpenInterestUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Volume Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalVolumeUpdateMessage ==
    \A message \in CheckedTotalVolumeUpdateMessage :
        LET read == DecodeTotalVolumeUpdateMessage(EncodeTotalVolumeUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentClearMessage ==
    \A message \in CheckedInstrumentClearMessage :
        LET read == DecodeInstrumentClearMessage(EncodeInstrumentClearMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessage ==
    \A message \in CheckedAddOrderMessage :
        LET read == DecodeAddOrderMessage(EncodeAddOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderMessage ==
    \A message \in CheckedModifyOrderMessage :
        LET read == DecodeModifyOrderMessage(EncodeModifyOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrderMessage ==
    \A message \in CheckedDeleteOrderMessage :
        LET read == DecodeDeleteOrderMessage(EncodeDeleteOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutionMessage ==
    \A message \in CheckedOrderExecutionMessage :
        LET read == DecodeOrderExecutionMessage(EncodeOrderExecutionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelMessage ==
    \A message \in CheckedTradeCancelMessage :
        LET read == DecodeTradeCancelMessage(EncodeTradeCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Application Message decodes back to what was encoded, and leaves nothing over *)
RoundTripApplicationMessage ==
    \A message \in CheckedApplicationMessage :
        LET read == DecodeApplicationMessage(EncodeApplicationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mach Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMachMessage ==
    \A message \in CheckedMachMessage :
        LET read == DecodeMachMessage(EncodeMachMessage(message))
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

(* A Data is selected by the Message Type it is written under *)
SelectsData ==
    \A message \in CheckedData :
        LET sent == EncodeData(message)
            read == DecodeData(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Payload is selected by the Packet Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Packet Length is written from the bytes it frames *)
FramesMachMessage ==
    \A message \in CheckedMachMessage :
        LET bytes == EncodeMachMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 9, 10)) = Len(bytes) - 0

(* A Mach Message that ends the session is the last of its Packet: a run with one after it does not decode *)
EndsSessionLastMachMessage ==
    \A last \in { one \in OneMachMessage : EndsSessionMachMessage(one) } :
        \A after \in OneMachMessage :
            ~ReadMachMessageAll(EncodeMachMessageList(<<last, after>>)).ok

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

(* Simple Instrument Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSimpleInstrumentDefinitionMessage ==
    << [ value |-> [ timestamp                     |-> Placed(1, 8),
                     instrumentId                  |-> Placed(9, 4),
                     underlyingAssetType           |-> Placed(13, 1),
                     underlyingAssetAlphanumeric4  |-> Placed(14, 4),
                     productGroupCodeAlphanumeric6 |-> Placed(18, 6),
                     exchange                      |-> Placed(24, 4),
                     instrumentIdSource            |-> Placed(28, 1),
                     instrumentType                |-> Placed(29, 1),
                     instrumentListingStatus       |-> Placed(30, 1),
                     reserved3                     |-> Placed(31, 3),
                     currency                      |-> Placed(34, 1),
                     settlementCurrency            |-> Placed(35, 1),
                     matchAlgorithm                |-> Placed(36, 1),
                     minimumSize                   |-> Placed(37, 4),
                     maximumSize                   |-> Placed(41, 4),
                     tick                          |-> Placed(45, 8),
                     unitOfMeasure                 |-> Placed(53, 5),
                     unitOfMeasureQuantity         |-> Placed(58, 4),
                     settlementPrice               |-> Placed(62, 8),
                     settlementPriceTypeCalcMethod |-> Placed(70, 1),
                     totalVolume                   |-> Placed(71, 4),
                     openInterestQuantity          |-> Placed(75, 4),
                     highLimitPrice                |-> Placed(79, 8),
                     lowLimitPrice                 |-> Placed(87, 8),
                     tradingCollarVariationType    |-> Placed(95, 1),
                     tradingCollarVariation        |-> Placed(96, 8),
                     contractDate                  |-> Placed(104, 4),
                     maturityDate                  |-> Placed(108, 2),
                     valuationDate                 |-> Placed(110, 2),
                     firstTradeDate                |-> Placed(112, 2),
                     lastTradeDate                 |-> Placed(114, 2),
                     firstNoticeDate               |-> Placed(116, 2),
                     lastNoticeDate                |-> Placed(118, 2),
                     firstDeliveryDate             |-> Placed(120, 2),
                     lastDeliveryDate              |-> Placed(122, 2),
                     optionStrikePrice             |-> Placed(124, 8),
                     optionStrikeCurrency          |-> Placed(132, 1),
                     optionType                    |-> Placed(133, 1),
                     optionExpirationType          |-> Placed(134, 1),
                     underlyingFutureInstrumentId  |-> Placed(135, 4) ],
         sent  |-> Placed(1, 138) ] >>

(* Simple Instrument Definition Message writes every byte where the model places it, and reads it from there *)
LayoutSimpleInstrumentDefinitionMessage ==
    \A at \in DOMAIN LaidSimpleInstrumentDefinitionMessage :
        LET laid == LaidSimpleInstrumentDefinitionMessage[at]
            read == DecodeSimpleInstrumentDefinitionMessage(laid.sent)
        IN  /\ EncodeSimpleInstrumentDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentLeg ==
    << [ value |-> [ instrumentId    |-> Placed(1, 4),
                     legRatioAndSide |-> Placed(5, 4),
                     maturityDate    |-> Placed(9, 2),
                     reserved32      |-> Placed(11, 32) ],
         sent  |-> Placed(1, 42) ] >>

(* Instrument Leg writes every byte where the model places it, and reads it from there *)
LayoutInstrumentLeg ==
    \A at \in DOMAIN LaidInstrumentLeg :
        LET laid == LaidInstrumentLeg[at]
            read == DecodeInstrumentLeg(laid.sent)
        IN  /\ EncodeInstrumentLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Instrument Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexInstrumentDefinitionMessage ==
    << [ value |-> [ timestamp                      |-> Placed(1, 8),
                     instrumentId                   |-> Placed(9, 4),
                     underlyingAssetType            |-> Placed(13, 1),
                     underlyingAssetAlphanumeric9   |-> Placed(14, 9),
                     productGroupCodeAlphanumeric13 |-> Placed(23, 13),
                     spreadType                     |-> Placed(36, 1),
                     exchange                       |-> Placed(37, 4),
                     instrumentIdSource             |-> Placed(41, 1),
                     instrumentType                 |-> Placed(42, 1),
                     currency                       |-> Placed(43, 1),
                     settlementCurrency             |-> Placed(44, 1),
                     matchAlgorithm                 |-> Placed(45, 1),
                     minimumSize                    |-> Placed(46, 4),
                     maximumSize                    |-> Placed(50, 4),
                     tick                           |-> Placed(54, 8),
                     unitOfMeasure                  |-> Placed(62, 5),
                     unitOfMeasureQuantity          |-> Placed(67, 4),
                     settlementPrice                |-> Placed(71, 8),
                     settlementPriceTypeCalcMethod  |-> Placed(79, 1),
                     tradingCollarVariationType     |-> Placed(80, 1),
                     tradingCollarVariation         |-> Placed(81, 8),
                     instrumentListingStatus        |-> Placed(89, 1),
                     firstTradeDate                 |-> Placed(90, 2),
                     reserved64                     |-> Placed(92, 64),
                     instrumentLeg                  |-> <<LaidInstrumentLeg[1].value, LaidInstrumentLeg[1].value>> ],
         sent  |-> Placed(1, 155) \o <<2>> \o LaidInstrumentLeg[1].sent \o LaidInstrumentLeg[1].sent ] >>

(* Complex Instrument Definition Message writes every byte where the model places it, and reads it from there *)
LayoutComplexInstrumentDefinitionMessage ==
    \A at \in DOMAIN LaidComplexInstrumentDefinitionMessage :
        LET laid == LaidComplexInstrumentDefinitionMessage[at]
            read == DecodeComplexInstrumentDefinitionMessage(laid.sent)
        IN  /\ EncodeComplexInstrumentDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Deprecated Instrument Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidDeprecatedInstrumentLeg ==
    << [ value |-> [ instrumentId    |-> Placed(1, 4),
                     legRatioAndSide |-> Placed(5, 4),
                     reserved4       |-> Placed(9, 4),
                     maturityDate    |-> Placed(13, 2),
                     reserved6       |-> Placed(15, 6) ],
         sent  |-> Placed(1, 20) ] >>

(* Deprecated Instrument Leg writes every byte where the model places it, and reads it from there *)
LayoutDeprecatedInstrumentLeg ==
    \A at \in DOMAIN LaidDeprecatedInstrumentLeg :
        LET laid == LaidDeprecatedInstrumentLeg[at]
            read == DecodeDeprecatedInstrumentLeg(laid.sent)
        IN  /\ EncodeDeprecatedInstrumentLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Instrument Definition Deprecated Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexInstrumentDefinitionDeprecatedMessage ==
    << [ value |-> [ timestamp                             |-> Placed(1, 8),
                     instrumentIdFormerlyKnownAsStrategyId |-> Placed(9, 4),
                     underlyingAssetType                   |-> Placed(13, 1),
                     underlyingAssetAlphanumeric4          |-> Placed(14, 4),
                     productGroupCodeAlphanumeric6         |-> Placed(18, 6),
                     spreadType                            |-> Placed(24, 1),
                     exchange                              |-> Placed(25, 4),
                     instrumentIdSource                    |-> Placed(29, 1),
                     instrumentType                        |-> Placed(30, 1),
                     currency                              |-> Placed(31, 1),
                     settlementCurrency                    |-> Placed(32, 1),
                     matchAlgorithm                        |-> Placed(33, 1),
                     minimumSize                           |-> Placed(34, 4),
                     maximumSize                           |-> Placed(38, 4),
                     tick                                  |-> Placed(42, 8),
                     unitOfMeasure                         |-> Placed(50, 5),
                     unitOfMeasureQuantity                 |-> Placed(55, 4),
                     tradingCollarVariationType            |-> Placed(59, 1),
                     tradingCollarVariation                |-> Placed(60, 8),
                     reserved16                            |-> Placed(68, 16),
                     deprecatedInstrumentLeg               |-> <<LaidDeprecatedInstrumentLeg[1].value, LaidDeprecatedInstrumentLeg[1].value>> ],
         sent  |-> Placed(1, 83) \o <<2>> \o LaidDeprecatedInstrumentLeg[1].sent \o LaidDeprecatedInstrumentLeg[1].sent ] >>

(* Complex Instrument Definition Deprecated Message writes every byte where the model places it, and reads it from there *)
LayoutComplexInstrumentDefinitionDeprecatedMessage ==
    \A at \in DOMAIN LaidComplexInstrumentDefinitionDeprecatedMessage :
        LET laid == LaidComplexInstrumentDefinitionDeprecatedMessage[at]
            read == DecodeComplexInstrumentDefinitionDeprecatedMessage(laid.sent)
        IN  /\ EncodeComplexInstrumentDefinitionDeprecatedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemStateMessage ==
    << [ value |-> [ timestamp    |-> Placed(1, 8),
                     doMVersion   |-> Placed(9, 8),
                     sessionId    |-> Placed(17, 1),
                     systemStatus |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* System State Message writes every byte where the model places it, and reads it from there *)
LayoutSystemStateMessage ==
    \A at \in DOMAIN LaidSystemStateMessage :
        LET laid == LaidSystemStateMessage[at]
            read == DecodeSystemStateMessage(laid.sent)
        IN  /\ EncodeSystemStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Trading Status Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentTradingStatusNotificationMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     instrumentId  |-> Placed(9, 4),
                     tradingStatus |-> Placed(13, 1),
                     marketState   |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Instrument Trading Status Notification Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentTradingStatusNotificationMessage ==
    \A at \in DOMAIN LaidInstrumentTradingStatusNotificationMessage :
        LET laid == LaidInstrumentTradingStatusNotificationMessage[at]
            read == DecodeInstrumentTradingStatusNotificationMessage(laid.sent)
        IN  /\ EncodeInstrumentTradingStatusNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Anticipated Opening Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAnticipatedOpeningPriceMessage ==
    << [ value |-> [ timestamp               |-> Placed(1, 8),
                     instrumentId            |-> Placed(9, 4),
                     anticipatedOpeningPrice |-> Placed(13, 8),
                     openingMatchQuantity    |-> Placed(21, 4),
                     instrumentType          |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Anticipated Opening Price Message writes every byte where the model places it, and reads it from there *)
LayoutAnticipatedOpeningPriceMessage ==
    \A at \in DOMAIN LaidAnticipatedOpeningPriceMessage :
        LET laid == LaidAnticipatedOpeningPriceMessage[at]
            read == DecodeAnticipatedOpeningPriceMessage(laid.sent)
        IN  /\ EncodeAnticipatedOpeningPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Price Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementPriceUpdateMessage ==
    << [ value |-> [ timestamp                     |-> Placed(1, 8),
                     tradeDate                     |-> Placed(9, 2),
                     instrumentId                  |-> Placed(11, 4),
                     settlementPrice               |-> Placed(15, 8),
                     settlementPriceType           |-> Placed(23, 1),
                     settlementPriceTypeCalcMethod |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

(* Settlement Price Update Message writes every byte where the model places it, and reads it from there *)
LayoutSettlementPriceUpdateMessage ==
    \A at \in DOMAIN LaidSettlementPriceUpdateMessage :
        LET laid == LaidSettlementPriceUpdateMessage[at]
            read == DecodeSettlementPriceUpdateMessage(laid.sent)
        IN  /\ EncodeSettlementPriceUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Interest Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenInterestUpdateMessage ==
    << [ value |-> [ timestamp            |-> Placed(1, 8),
                     tradeDate            |-> Placed(9, 2),
                     instrumentId         |-> Placed(11, 4),
                     openInterestQuantity |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* Open Interest Update Message writes every byte where the model places it, and reads it from there *)
LayoutOpenInterestUpdateMessage ==
    \A at \in DOMAIN LaidOpenInterestUpdateMessage :
        LET laid == LaidOpenInterestUpdateMessage[at]
            read == DecodeOpenInterestUpdateMessage(laid.sent)
        IN  /\ EncodeOpenInterestUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Volume Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalVolumeUpdateMessage ==
    << [ value |-> [ timestamp    |-> Placed(1, 8),
                     tradeDate    |-> Placed(9, 2),
                     instrumentId |-> Placed(11, 4),
                     totalVolume  |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* Total Volume Update Message writes every byte where the model places it, and reads it from there *)
LayoutTotalVolumeUpdateMessage ==
    \A at \in DOMAIN LaidTotalVolumeUpdateMessage :
        LET laid == LaidTotalVolumeUpdateMessage[at]
            read == DecodeTotalVolumeUpdateMessage(laid.sent)
        IN  /\ EncodeTotalVolumeUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentClearMessage ==
    << [ value |-> [ timestamp    |-> Placed(1, 8),
                     instrumentId |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Instrument Clear Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentClearMessage ==
    \A at \in DOMAIN LaidInstrumentClearMessage :
        LET laid == LaidInstrumentClearMessage[at]
            read == DecodeInstrumentClearMessage(laid.sent)
        IN  /\ EncodeInstrumentClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     instrumentId   |-> Placed(9, 4),
                     orderType      |-> Placed(13, 1),
                     orderId        |-> Placed(14, 8),
                     orderSide      |-> Placed(22, 1),
                     price          |-> Placed(23, 8),
                     size           |-> Placed(31, 4),
                     instrumentType |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessage ==
    \A at \in DOMAIN LaidAddOrderMessage :
        LET laid == LaidAddOrderMessage[at]
            read == DecodeAddOrderMessage(laid.sent)
        IN  /\ EncodeAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     instrumentId   |-> Placed(9, 4),
                     orderId        |-> Placed(13, 8),
                     price          |-> Placed(21, 8),
                     sizeFlags      |-> Placed(29, 4),
                     orderSide      |-> Placed(33, 1),
                     instrumentType |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderMessage ==
    \A at \in DOMAIN LaidModifyOrderMessage :
        LET laid == LaidModifyOrderMessage[at]
            read == DecodeModifyOrderMessage(laid.sent)
        IN  /\ EncodeModifyOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     instrumentId   |-> Placed(9, 4),
                     orderId        |-> Placed(13, 8),
                     orderSide      |-> Placed(21, 1),
                     instrumentType |-> Placed(22, 1) ],
         sent  |-> Placed(1, 22) ] >>

(* Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderMessage ==
    \A at \in DOMAIN LaidDeleteOrderMessage :
        LET laid == LaidDeleteOrderMessage[at]
            read == DecodeDeleteOrderMessage(laid.sent)
        IN  /\ EncodeDeleteOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutionMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     tradeDate        |-> Placed(9, 2),
                     instrumentId     |-> Placed(11, 4),
                     buyOrderId       |-> Placed(15, 8),
                     sellOrderId      |-> Placed(23, 8),
                     aggressorSide    |-> Placed(31, 1),
                     tradeId          |-> Placed(32, 8),
                     correctionNumber |-> Placed(40, 1),
                     price            |-> Placed(41, 8),
                     size             |-> Placed(49, 4),
                     tradeType        |-> Placed(53, 1),
                     complexTradeId   |-> Placed(54, 8),
                     instrumentType   |-> Placed(62, 1) ],
         sent  |-> Placed(1, 62) ] >>

(* Order Execution Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutionMessage ==
    \A at \in DOMAIN LaidOrderExecutionMessage :
        LET laid == LaidOrderExecutionMessage[at]
            read == DecodeOrderExecutionMessage(laid.sent)
        IN  /\ EncodeOrderExecutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     tradeDate        |-> Placed(9, 2),
                     instrumentId     |-> Placed(11, 4),
                     tradeId          |-> Placed(15, 8),
                     correctionNumber |-> Placed(23, 1),
                     price            |-> Placed(24, 8),
                     size             |-> Placed(32, 4),
                     instrumentType   |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Trade Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelMessage ==
    \A at \in DOMAIN LaidTradeCancelMessage :
        LET laid == LaidTradeCancelMessage[at]
            read == DecodeTradeCancelMessage(laid.sent)
        IN  /\ EncodeTradeCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Application Message laid out: what each field holds, and the bytes the model sends it as *)
LaidApplicationMessage ==
    << [ value |-> [ data |-> [tag |-> SimpleInstrumentDefinitionMessageCode, body |-> LaidSimpleInstrumentDefinitionMessage[1].value] ],
         sent  |-> <<1>> \o LaidSimpleInstrumentDefinitionMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexInstrumentDefinitionMessageCode, body |-> LaidComplexInstrumentDefinitionMessage[1].value] ],
         sent  |-> <<17>> \o LaidComplexInstrumentDefinitionMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ComplexInstrumentDefinitionDeprecatedMessageCode, body |-> LaidComplexInstrumentDefinitionDeprecatedMessage[1].value] ],
         sent  |-> <<2>> \o LaidComplexInstrumentDefinitionDeprecatedMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> SystemStateMessageCode, body |-> LaidSystemStateMessage[1].value] ],
         sent  |-> <<3>> \o LaidSystemStateMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> InstrumentTradingStatusNotificationMessageCode, body |-> LaidInstrumentTradingStatusNotificationMessage[1].value] ],
         sent  |-> <<4>> \o LaidInstrumentTradingStatusNotificationMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> AnticipatedOpeningPriceMessageCode, body |-> LaidAnticipatedOpeningPriceMessage[1].value] ],
         sent  |-> <<5>> \o LaidAnticipatedOpeningPriceMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> SettlementPriceUpdateMessageCode, body |-> LaidSettlementPriceUpdateMessage[1].value] ],
         sent  |-> <<6>> \o LaidSettlementPriceUpdateMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> OpenInterestUpdateMessageCode, body |-> LaidOpenInterestUpdateMessage[1].value] ],
         sent  |-> <<7>> \o LaidOpenInterestUpdateMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> TotalVolumeUpdateMessageCode, body |-> LaidTotalVolumeUpdateMessage[1].value] ],
         sent  |-> <<8>> \o LaidTotalVolumeUpdateMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> InstrumentClearMessageCode, body |-> LaidInstrumentClearMessage[1].value] ],
         sent  |-> <<9>> \o LaidInstrumentClearMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value] ],
         sent  |-> <<10>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> ModifyOrderMessageCode, body |-> LaidModifyOrderMessage[1].value] ],
         sent  |-> <<11>> \o LaidModifyOrderMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> DeleteOrderMessageCode, body |-> LaidDeleteOrderMessage[1].value] ],
         sent  |-> <<12>> \o LaidDeleteOrderMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> OrderExecutionMessageCode, body |-> LaidOrderExecutionMessage[1].value] ],
         sent  |-> <<13>> \o LaidOrderExecutionMessage[1].sent ],
       [ value |-> [ data |-> [tag |-> TradeCancelMessageCode, body |-> LaidTradeCancelMessage[1].value] ],
         sent  |-> <<14>> \o LaidTradeCancelMessage[1].sent ] >>

(* Application Message writes every byte where the model places it, and reads it from there *)
LayoutApplicationMessage ==
    \A at \in DOMAIN LaidApplicationMessage :
        LET laid == LaidApplicationMessage[at]
            read == DecodeApplicationMessage(laid.sent)
        IN  /\ EncodeApplicationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mach Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMachMessage ==
    LET first ==
            [ sequenceNumber |-> Placed(1, 8),
              sessionNumber  |-> Placed(12, 1),
              payload        |-> [tag |-> ApplicationMessageCode, body |-> LaidApplicationMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 8) \o <<151, 0, 3>> \o Placed(12, 1) \o LaidApplicationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 8) \o <<12, 0, 0>> \o Placed(12, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> StartOfSessionCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 8) \o <<12, 0, 1>> \o Placed(12, 1) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 8) \o <<12, 0, 2>> \o Placed(12, 1) ] >>

(* Mach Message writes every byte where the model places it, and reads it from there *)
LayoutMachMessage ==
    \A at \in DOMAIN LaidMachMessage :
        LET laid == LaidMachMessage[at]
            read == DecodeMachMessage(laid.sent)
        IN  /\ EncodeMachMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ machMessage |-> <<LaidMachMessage[1].value, LaidMachMessage[2].value>> ],
         sent  |-> LaidMachMessage[1].sent \o LaidMachMessage[2].sent ] >>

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

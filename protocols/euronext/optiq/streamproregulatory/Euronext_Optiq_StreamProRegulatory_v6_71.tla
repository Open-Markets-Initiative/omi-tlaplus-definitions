------------- MODULE Euronext_Optiq_StreamProRegulatory_v6_71 --------------
(***************************************************************************)
(* Euronext Stream Pro Regulatory v6.71                                    *)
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
(* Note: a Compression of any value but 1 says nothing transformed Optiq   *)
(* Message, which is then read as it stands.                               *)
(*                                                                         *)
(* Note: Compression is one bit of Packet Flags, which is read as the      *)
(* number it is: the bit says whether Optiq Message was transformed, so it *)
(* is the choice's own, and the record keeps the rest of the bits. The     *)
(* byte is written from the two together, so every bit of it is stated     *)
(* once.                                                                   *)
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
(* Optiq Message                                                           *)
(***************************************************************************)

OptiqMessageLz4 ==
    [ transformed : SampleBytes ]

EncodeOptiqMessageLz4(message) ==
    message.transformed

DecodeOptiqMessageLz4(bytes) ==
    LET transformed == Ok(bytes, << >>) IN IF ~transformed.ok THEN Fail ELSE
    Ok([ transformed |-> transformed.value ], transformed.rest)

ZeroOptiqMessageLz4 ==
    [ transformed |-> << >> ]

(* Optiq Message at zero, then each field in turn at the values it is checked at *)
CheckedOptiqMessageLz4 ==
    { ZeroOptiqMessageLz4 }
        \cup { [ZeroOptiqMessageLz4 EXCEPT !.transformed = one] : one \in SampleBytes }

(***************************************************************************)
(* Rts 1 Pre Trade Transparency Message: 172 bytes                         *)
(***************************************************************************)

Rts1PreTradeTransparencyMessage ==
    [ updateDateAndTime                 : Sample(28),
      instrumentIdentificationCode      : Sample(12),
      side                              : Sample(4),
      marketMaker                       : Sample(20),
      price                             : Sample(20),
      priceCurrency                     : Sample(3),
      priceNotation                     : Sample(4),
      quantity                          : Sample(20),
      quantityCurrency                  : Sample(3),
      aggregatedNumberOfOrdersAndQuotes : Sample(18),
      venue                             : Sample(4),
      tradingSystemType                 : Sample(4),
      tradingPhase                      : Sample(4),
      publicationDateAndTime            : Sample(28) ]

EncodeRts1PreTradeTransparencyMessage(message) ==
    message.updateDateAndTime
        \o message.instrumentIdentificationCode
        \o message.side
        \o message.marketMaker
        \o message.price
        \o message.priceCurrency
        \o message.priceNotation
        \o message.quantity
        \o message.quantityCurrency
        \o message.aggregatedNumberOfOrdersAndQuotes
        \o message.venue
        \o message.tradingSystemType
        \o message.tradingPhase
        \o message.publicationDateAndTime

DecodeRts1PreTradeTransparencyMessage(bytes) ==
    LET updateDateAndTime == ReadBytes(bytes, 28) IN IF ~updateDateAndTime.ok THEN Fail ELSE
    LET instrumentIdentificationCode == ReadBytes(updateDateAndTime.rest, 12) IN IF ~instrumentIdentificationCode.ok THEN Fail ELSE
    LET side == ReadBytes(instrumentIdentificationCode.rest, 4) IN IF ~side.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(side.rest, 20) IN IF ~marketMaker.ok THEN Fail ELSE
    LET price == ReadBytes(marketMaker.rest, 20) IN IF ~price.ok THEN Fail ELSE
    LET priceCurrency == ReadBytes(price.rest, 3) IN IF ~priceCurrency.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(priceCurrency.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET quantity == ReadBytes(priceNotation.rest, 20) IN IF ~quantity.ok THEN Fail ELSE
    LET quantityCurrency == ReadBytes(quantity.rest, 3) IN IF ~quantityCurrency.ok THEN Fail ELSE
    LET aggregatedNumberOfOrdersAndQuotes == ReadBytes(quantityCurrency.rest, 18) IN IF ~aggregatedNumberOfOrdersAndQuotes.ok THEN Fail ELSE
    LET venue == ReadBytes(aggregatedNumberOfOrdersAndQuotes.rest, 4) IN IF ~venue.ok THEN Fail ELSE
    LET tradingSystemType == ReadBytes(venue.rest, 4) IN IF ~tradingSystemType.ok THEN Fail ELSE
    LET tradingPhase == ReadBytes(tradingSystemType.rest, 4) IN IF ~tradingPhase.ok THEN Fail ELSE
    LET publicationDateAndTime == ReadBytes(tradingPhase.rest, 28) IN IF ~publicationDateAndTime.ok THEN Fail ELSE
    Ok([ updateDateAndTime                 |-> updateDateAndTime.value,
         instrumentIdentificationCode      |-> instrumentIdentificationCode.value,
         side                              |-> side.value,
         marketMaker                       |-> marketMaker.value,
         price                             |-> price.value,
         priceCurrency                     |-> priceCurrency.value,
         priceNotation                     |-> priceNotation.value,
         quantity                          |-> quantity.value,
         quantityCurrency                  |-> quantityCurrency.value,
         aggregatedNumberOfOrdersAndQuotes |-> aggregatedNumberOfOrdersAndQuotes.value,
         venue                             |-> venue.value,
         tradingSystemType                 |-> tradingSystemType.value,
         tradingPhase                      |-> tradingPhase.value,
         publicationDateAndTime            |-> publicationDateAndTime.value ], publicationDateAndTime.rest)

ZeroRts1PreTradeTransparencyMessage ==
    [ updateDateAndTime                 |-> [i \in 1 .. 28 |-> 0],
      instrumentIdentificationCode      |-> [i \in 1 .. 12 |-> 0],
      side                              |-> [i \in 1 .. 4 |-> 0],
      marketMaker                       |-> [i \in 1 .. 20 |-> 0],
      price                             |-> [i \in 1 .. 20 |-> 0],
      priceCurrency                     |-> [i \in 1 .. 3 |-> 0],
      priceNotation                     |-> [i \in 1 .. 4 |-> 0],
      quantity                          |-> [i \in 1 .. 20 |-> 0],
      quantityCurrency                  |-> [i \in 1 .. 3 |-> 0],
      aggregatedNumberOfOrdersAndQuotes |-> [i \in 1 .. 18 |-> 0],
      venue                             |-> [i \in 1 .. 4 |-> 0],
      tradingSystemType                 |-> [i \in 1 .. 4 |-> 0],
      tradingPhase                      |-> [i \in 1 .. 4 |-> 0],
      publicationDateAndTime            |-> [i \in 1 .. 28 |-> 0] ]

(* Rts 1 Pre Trade Transparency Message at zero, then each field in turn at the values it is checked at *)
CheckedRts1PreTradeTransparencyMessage ==
    { ZeroRts1PreTradeTransparencyMessage }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.updateDateAndTime = one] : one \in Sample(28) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.instrumentIdentificationCode = one] : one \in Sample(12) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.side = one] : one \in Sample(4) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.marketMaker = one] : one \in Sample(20) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.price = one] : one \in Sample(20) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.priceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.quantity = one] : one \in Sample(20) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.quantityCurrency = one] : one \in Sample(3) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.aggregatedNumberOfOrdersAndQuotes = one] : one \in Sample(18) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.venue = one] : one \in Sample(4) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.tradingSystemType = one] : one \in Sample(4) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.tradingPhase = one] : one \in Sample(4) }
        \cup { [ZeroRts1PreTradeTransparencyMessage EXCEPT !.publicationDateAndTime = one] : one \in Sample(28) }

(***************************************************************************)
(* Rts 1 Post Trade Transparency Message: 287 bytes                        *)
(***************************************************************************)

Rts1PostTradeTransparencyMessage ==
    [ tradingDateAndTime                : Sample(28),
      instrumentIdentificationCode      : Sample(12),
      price                             : Sample(20),
      missingPrice                      : Sample(4),
      priceCurrency                     : Sample(3),
      priceNotation                     : Sample(4),
      quantity                          : Sample(20),
      venueOfExecution                  : Sample(4),
      thirdCountryTradingVenueExecution : Sample(4),
      tradingSystemType                 : Sample(4),
      publicationDateAndTime            : Sample(28),
      venueOfPublication                : Sample(4),
      transactionIdentificationCode     : Sample(52),
      flags                             : Sample(100) ]

EncodeRts1PostTradeTransparencyMessage(message) ==
    message.tradingDateAndTime
        \o message.instrumentIdentificationCode
        \o message.price
        \o message.missingPrice
        \o message.priceCurrency
        \o message.priceNotation
        \o message.quantity
        \o message.venueOfExecution
        \o message.thirdCountryTradingVenueExecution
        \o message.tradingSystemType
        \o message.publicationDateAndTime
        \o message.venueOfPublication
        \o message.transactionIdentificationCode
        \o message.flags

DecodeRts1PostTradeTransparencyMessage(bytes) ==
    LET tradingDateAndTime == ReadBytes(bytes, 28) IN IF ~tradingDateAndTime.ok THEN Fail ELSE
    LET instrumentIdentificationCode == ReadBytes(tradingDateAndTime.rest, 12) IN IF ~instrumentIdentificationCode.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentIdentificationCode.rest, 20) IN IF ~price.ok THEN Fail ELSE
    LET missingPrice == ReadBytes(price.rest, 4) IN IF ~missingPrice.ok THEN Fail ELSE
    LET priceCurrency == ReadBytes(missingPrice.rest, 3) IN IF ~priceCurrency.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(priceCurrency.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET quantity == ReadBytes(priceNotation.rest, 20) IN IF ~quantity.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(quantity.rest, 4) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET thirdCountryTradingVenueExecution == ReadBytes(venueOfExecution.rest, 4) IN IF ~thirdCountryTradingVenueExecution.ok THEN Fail ELSE
    LET tradingSystemType == ReadBytes(thirdCountryTradingVenueExecution.rest, 4) IN IF ~tradingSystemType.ok THEN Fail ELSE
    LET publicationDateAndTime == ReadBytes(tradingSystemType.rest, 28) IN IF ~publicationDateAndTime.ok THEN Fail ELSE
    LET venueOfPublication == ReadBytes(publicationDateAndTime.rest, 4) IN IF ~venueOfPublication.ok THEN Fail ELSE
    LET transactionIdentificationCode == ReadBytes(venueOfPublication.rest, 52) IN IF ~transactionIdentificationCode.ok THEN Fail ELSE
    LET flags == ReadBytes(transactionIdentificationCode.rest, 100) IN IF ~flags.ok THEN Fail ELSE
    Ok([ tradingDateAndTime                |-> tradingDateAndTime.value,
         instrumentIdentificationCode      |-> instrumentIdentificationCode.value,
         price                             |-> price.value,
         missingPrice                      |-> missingPrice.value,
         priceCurrency                     |-> priceCurrency.value,
         priceNotation                     |-> priceNotation.value,
         quantity                          |-> quantity.value,
         venueOfExecution                  |-> venueOfExecution.value,
         thirdCountryTradingVenueExecution |-> thirdCountryTradingVenueExecution.value,
         tradingSystemType                 |-> tradingSystemType.value,
         publicationDateAndTime            |-> publicationDateAndTime.value,
         venueOfPublication                |-> venueOfPublication.value,
         transactionIdentificationCode     |-> transactionIdentificationCode.value,
         flags                             |-> flags.value ], flags.rest)

ZeroRts1PostTradeTransparencyMessage ==
    [ tradingDateAndTime                |-> [i \in 1 .. 28 |-> 0],
      instrumentIdentificationCode      |-> [i \in 1 .. 12 |-> 0],
      price                             |-> [i \in 1 .. 20 |-> 0],
      missingPrice                      |-> [i \in 1 .. 4 |-> 0],
      priceCurrency                     |-> [i \in 1 .. 3 |-> 0],
      priceNotation                     |-> [i \in 1 .. 4 |-> 0],
      quantity                          |-> [i \in 1 .. 20 |-> 0],
      venueOfExecution                  |-> [i \in 1 .. 4 |-> 0],
      thirdCountryTradingVenueExecution |-> [i \in 1 .. 4 |-> 0],
      tradingSystemType                 |-> [i \in 1 .. 4 |-> 0],
      publicationDateAndTime            |-> [i \in 1 .. 28 |-> 0],
      venueOfPublication                |-> [i \in 1 .. 4 |-> 0],
      transactionIdentificationCode     |-> [i \in 1 .. 52 |-> 0],
      flags                             |-> [i \in 1 .. 100 |-> 0] ]

(* Rts 1 Post Trade Transparency Message at zero, then each field in turn at the values it is checked at *)
CheckedRts1PostTradeTransparencyMessage ==
    { ZeroRts1PostTradeTransparencyMessage }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.tradingDateAndTime = one] : one \in Sample(28) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.instrumentIdentificationCode = one] : one \in Sample(12) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.price = one] : one \in Sample(20) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.missingPrice = one] : one \in Sample(4) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.priceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.quantity = one] : one \in Sample(20) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.venueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.thirdCountryTradingVenueExecution = one] : one \in Sample(4) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.tradingSystemType = one] : one \in Sample(4) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.publicationDateAndTime = one] : one \in Sample(28) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.venueOfPublication = one] : one \in Sample(4) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.transactionIdentificationCode = one] : one \in Sample(52) }
        \cup { [ZeroRts1PostTradeTransparencyMessage EXCEPT !.flags = one] : one \in Sample(100) }

(***************************************************************************)
(* Rts 2 Post Trade Transparency Message: 359 bytes                        *)
(***************************************************************************)

Rts2PostTradeTransparencyMessage ==
    [ tradingDateAndTime                     : Sample(28),
      instrumentIdentificationCode           : Sample(12),
      price                                  : Sample(20),
      missingPrice                           : Sample(4),
      priceCurrency                          : Sample(3),
      priceNotation                          : Sample(4),
      quantity                               : Sample(20),
      quantityInMeasurementUnit              : Sample(20),
      notationOfTheQuantityInMeasurementUnit : Sample(4),
      notionalAmount                         : Sample(20),
      notionalCurrency                       : Sample(3),
      venueOfExecution                       : Sample(4),
      thirdCountryTradingVenueExecution      : Sample(4),
      publicationDateAndTime                 : Sample(28),
      venueOfPublication                     : Sample(4),
      transactionIdentificationCode          : Sample(52),
      transactionToBeCleared                 : Sample(5),
      flags                                  : Sample(100),
      tradingSystem                          : Sample(4),
      numberOfTransactions                   : Sample(20) ]

EncodeRts2PostTradeTransparencyMessage(message) ==
    message.tradingDateAndTime
        \o message.instrumentIdentificationCode
        \o message.price
        \o message.missingPrice
        \o message.priceCurrency
        \o message.priceNotation
        \o message.quantity
        \o message.quantityInMeasurementUnit
        \o message.notationOfTheQuantityInMeasurementUnit
        \o message.notionalAmount
        \o message.notionalCurrency
        \o message.venueOfExecution
        \o message.thirdCountryTradingVenueExecution
        \o message.publicationDateAndTime
        \o message.venueOfPublication
        \o message.transactionIdentificationCode
        \o message.transactionToBeCleared
        \o message.flags
        \o message.tradingSystem
        \o message.numberOfTransactions

DecodeRts2PostTradeTransparencyMessage(bytes) ==
    LET tradingDateAndTime == ReadBytes(bytes, 28) IN IF ~tradingDateAndTime.ok THEN Fail ELSE
    LET instrumentIdentificationCode == ReadBytes(tradingDateAndTime.rest, 12) IN IF ~instrumentIdentificationCode.ok THEN Fail ELSE
    LET price == ReadBytes(instrumentIdentificationCode.rest, 20) IN IF ~price.ok THEN Fail ELSE
    LET missingPrice == ReadBytes(price.rest, 4) IN IF ~missingPrice.ok THEN Fail ELSE
    LET priceCurrency == ReadBytes(missingPrice.rest, 3) IN IF ~priceCurrency.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(priceCurrency.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET quantity == ReadBytes(priceNotation.rest, 20) IN IF ~quantity.ok THEN Fail ELSE
    LET quantityInMeasurementUnit == ReadBytes(quantity.rest, 20) IN IF ~quantityInMeasurementUnit.ok THEN Fail ELSE
    LET notationOfTheQuantityInMeasurementUnit == ReadBytes(quantityInMeasurementUnit.rest, 4) IN IF ~notationOfTheQuantityInMeasurementUnit.ok THEN Fail ELSE
    LET notionalAmount == ReadBytes(notationOfTheQuantityInMeasurementUnit.rest, 20) IN IF ~notionalAmount.ok THEN Fail ELSE
    LET notionalCurrency == ReadBytes(notionalAmount.rest, 3) IN IF ~notionalCurrency.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(notionalCurrency.rest, 4) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET thirdCountryTradingVenueExecution == ReadBytes(venueOfExecution.rest, 4) IN IF ~thirdCountryTradingVenueExecution.ok THEN Fail ELSE
    LET publicationDateAndTime == ReadBytes(thirdCountryTradingVenueExecution.rest, 28) IN IF ~publicationDateAndTime.ok THEN Fail ELSE
    LET venueOfPublication == ReadBytes(publicationDateAndTime.rest, 4) IN IF ~venueOfPublication.ok THEN Fail ELSE
    LET transactionIdentificationCode == ReadBytes(venueOfPublication.rest, 52) IN IF ~transactionIdentificationCode.ok THEN Fail ELSE
    LET transactionToBeCleared == ReadBytes(transactionIdentificationCode.rest, 5) IN IF ~transactionToBeCleared.ok THEN Fail ELSE
    LET flags == ReadBytes(transactionToBeCleared.rest, 100) IN IF ~flags.ok THEN Fail ELSE
    LET tradingSystem == ReadBytes(flags.rest, 4) IN IF ~tradingSystem.ok THEN Fail ELSE
    LET numberOfTransactions == ReadBytes(tradingSystem.rest, 20) IN IF ~numberOfTransactions.ok THEN Fail ELSE
    Ok([ tradingDateAndTime                     |-> tradingDateAndTime.value,
         instrumentIdentificationCode           |-> instrumentIdentificationCode.value,
         price                                  |-> price.value,
         missingPrice                           |-> missingPrice.value,
         priceCurrency                          |-> priceCurrency.value,
         priceNotation                          |-> priceNotation.value,
         quantity                               |-> quantity.value,
         quantityInMeasurementUnit              |-> quantityInMeasurementUnit.value,
         notationOfTheQuantityInMeasurementUnit |-> notationOfTheQuantityInMeasurementUnit.value,
         notionalAmount                         |-> notionalAmount.value,
         notionalCurrency                       |-> notionalCurrency.value,
         venueOfExecution                       |-> venueOfExecution.value,
         thirdCountryTradingVenueExecution      |-> thirdCountryTradingVenueExecution.value,
         publicationDateAndTime                 |-> publicationDateAndTime.value,
         venueOfPublication                     |-> venueOfPublication.value,
         transactionIdentificationCode          |-> transactionIdentificationCode.value,
         transactionToBeCleared                 |-> transactionToBeCleared.value,
         flags                                  |-> flags.value,
         tradingSystem                          |-> tradingSystem.value,
         numberOfTransactions                   |-> numberOfTransactions.value ], numberOfTransactions.rest)

ZeroRts2PostTradeTransparencyMessage ==
    [ tradingDateAndTime                     |-> [i \in 1 .. 28 |-> 0],
      instrumentIdentificationCode           |-> [i \in 1 .. 12 |-> 0],
      price                                  |-> [i \in 1 .. 20 |-> 0],
      missingPrice                           |-> [i \in 1 .. 4 |-> 0],
      priceCurrency                          |-> [i \in 1 .. 3 |-> 0],
      priceNotation                          |-> [i \in 1 .. 4 |-> 0],
      quantity                               |-> [i \in 1 .. 20 |-> 0],
      quantityInMeasurementUnit              |-> [i \in 1 .. 20 |-> 0],
      notationOfTheQuantityInMeasurementUnit |-> [i \in 1 .. 4 |-> 0],
      notionalAmount                         |-> [i \in 1 .. 20 |-> 0],
      notionalCurrency                       |-> [i \in 1 .. 3 |-> 0],
      venueOfExecution                       |-> [i \in 1 .. 4 |-> 0],
      thirdCountryTradingVenueExecution      |-> [i \in 1 .. 4 |-> 0],
      publicationDateAndTime                 |-> [i \in 1 .. 28 |-> 0],
      venueOfPublication                     |-> [i \in 1 .. 4 |-> 0],
      transactionIdentificationCode          |-> [i \in 1 .. 52 |-> 0],
      transactionToBeCleared                 |-> [i \in 1 .. 5 |-> 0],
      flags                                  |-> [i \in 1 .. 100 |-> 0],
      tradingSystem                          |-> [i \in 1 .. 4 |-> 0],
      numberOfTransactions                   |-> [i \in 1 .. 20 |-> 0] ]

(* Rts 2 Post Trade Transparency Message at zero, then each field in turn at the values it is checked at *)
CheckedRts2PostTradeTransparencyMessage ==
    { ZeroRts2PostTradeTransparencyMessage }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.tradingDateAndTime = one] : one \in Sample(28) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.instrumentIdentificationCode = one] : one \in Sample(12) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.price = one] : one \in Sample(20) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.missingPrice = one] : one \in Sample(4) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.priceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.quantity = one] : one \in Sample(20) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.quantityInMeasurementUnit = one] : one \in Sample(20) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.notationOfTheQuantityInMeasurementUnit = one] : one \in Sample(4) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.notionalAmount = one] : one \in Sample(20) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.notionalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.venueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.thirdCountryTradingVenueExecution = one] : one \in Sample(4) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.publicationDateAndTime = one] : one \in Sample(28) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.venueOfPublication = one] : one \in Sample(4) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.transactionIdentificationCode = one] : one \in Sample(52) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.transactionToBeCleared = one] : one \in Sample(5) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.flags = one] : one \in Sample(100) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.tradingSystem = one] : one \in Sample(4) }
        \cup { [ZeroRts2PostTradeTransparencyMessage EXCEPT !.numberOfTransactions = one] : one \in Sample(20) }

(***************************************************************************)
(* Channels Configuration Message: 793 bytes                               *)
(***************************************************************************)

ChannelsConfigurationMessage ==
    [ messageName            : Sample(255),
      sessionTradingDay      : Sample(2),
      kafkaTopicName         : Sample(20),
      kafkaTopicContentLabel : Sample(255),
      dataSetFamily          : Sample(255),
      environment            : Sample(1),
      partitionNumber        : Sample(1),
      optiqSegment           : Sample(1),
      subsegment             : Sample(1),
      channelType            : Sample(1),
      emitterType            : Sample(1) ]

EncodeChannelsConfigurationMessage(message) ==
    message.messageName
        \o message.sessionTradingDay
        \o message.kafkaTopicName
        \o message.kafkaTopicContentLabel
        \o message.dataSetFamily
        \o message.environment
        \o message.partitionNumber
        \o message.optiqSegment
        \o message.subsegment
        \o message.channelType
        \o message.emitterType

DecodeChannelsConfigurationMessage(bytes) ==
    LET messageName == ReadBytes(bytes, 255) IN IF ~messageName.ok THEN Fail ELSE
    LET sessionTradingDay == ReadBytes(messageName.rest, 2) IN IF ~sessionTradingDay.ok THEN Fail ELSE
    LET kafkaTopicName == ReadBytes(sessionTradingDay.rest, 20) IN IF ~kafkaTopicName.ok THEN Fail ELSE
    LET kafkaTopicContentLabel == ReadBytes(kafkaTopicName.rest, 255) IN IF ~kafkaTopicContentLabel.ok THEN Fail ELSE
    LET dataSetFamily == ReadBytes(kafkaTopicContentLabel.rest, 255) IN IF ~dataSetFamily.ok THEN Fail ELSE
    LET environment == ReadBytes(dataSetFamily.rest, 1) IN IF ~environment.ok THEN Fail ELSE
    LET partitionNumber == ReadBytes(environment.rest, 1) IN IF ~partitionNumber.ok THEN Fail ELSE
    LET optiqSegment == ReadBytes(partitionNumber.rest, 1) IN IF ~optiqSegment.ok THEN Fail ELSE
    LET subsegment == ReadBytes(optiqSegment.rest, 1) IN IF ~subsegment.ok THEN Fail ELSE
    LET channelType == ReadBytes(subsegment.rest, 1) IN IF ~channelType.ok THEN Fail ELSE
    LET emitterType == ReadBytes(channelType.rest, 1) IN IF ~emitterType.ok THEN Fail ELSE
    Ok([ messageName            |-> messageName.value,
         sessionTradingDay      |-> sessionTradingDay.value,
         kafkaTopicName         |-> kafkaTopicName.value,
         kafkaTopicContentLabel |-> kafkaTopicContentLabel.value,
         dataSetFamily          |-> dataSetFamily.value,
         environment            |-> environment.value,
         partitionNumber        |-> partitionNumber.value,
         optiqSegment           |-> optiqSegment.value,
         subsegment             |-> subsegment.value,
         channelType            |-> channelType.value,
         emitterType            |-> emitterType.value ], emitterType.rest)

ZeroChannelsConfigurationMessage ==
    [ messageName            |-> [i \in 1 .. 255 |-> 0],
      sessionTradingDay      |-> [i \in 1 .. 2 |-> 0],
      kafkaTopicName         |-> [i \in 1 .. 20 |-> 0],
      kafkaTopicContentLabel |-> [i \in 1 .. 255 |-> 0],
      dataSetFamily          |-> [i \in 1 .. 255 |-> 0],
      environment            |-> [i \in 1 .. 1 |-> 0],
      partitionNumber        |-> [i \in 1 .. 1 |-> 0],
      optiqSegment           |-> [i \in 1 .. 1 |-> 0],
      subsegment             |-> [i \in 1 .. 1 |-> 0],
      channelType            |-> [i \in 1 .. 1 |-> 0],
      emitterType            |-> [i \in 1 .. 1 |-> 0] ]

(* Channels Configuration Message at zero, then each field in turn at the values it is checked at *)
CheckedChannelsConfigurationMessage ==
    { ZeroChannelsConfigurationMessage }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.messageName = one] : one \in Sample(255) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.sessionTradingDay = one] : one \in Sample(2) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.kafkaTopicName = one] : one \in Sample(20) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.kafkaTopicContentLabel = one] : one \in Sample(255) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.dataSetFamily = one] : one \in Sample(255) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.environment = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.partitionNumber = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.optiqSegment = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.subsegment = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.channelType = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.emitterType = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

Rts1PreTradeTransparencyMessageCode == 802  \* 0x322
Rts1PostTradeTransparencyMessageCode == 803  \* 0x323
Rts2PostTradeTransparencyMessageCode == 804  \* 0x324
ChannelsConfigurationMessageCode == 805  \* 0x325

Payload ==
    [ tag : {Rts1PreTradeTransparencyMessageCode}, body : Rts1PreTradeTransparencyMessage ]
        \cup [ tag : {Rts1PostTradeTransparencyMessageCode}, body : Rts1PostTradeTransparencyMessage ]
        \cup [ tag : {Rts2PostTradeTransparencyMessageCode}, body : Rts2PostTradeTransparencyMessage ]
        \cup [ tag : {ChannelsConfigurationMessageCode}, body : ChannelsConfigurationMessage ]

EncodePayload(message) ==
    CASE message.tag = Rts1PreTradeTransparencyMessageCode -> EncodeRts1PreTradeTransparencyMessage(message.body)
      [] message.tag = Rts1PostTradeTransparencyMessageCode -> EncodeRts1PostTradeTransparencyMessage(message.body)
      [] message.tag = Rts2PostTradeTransparencyMessageCode -> EncodeRts2PostTradeTransparencyMessage(message.body)
      [] message.tag = ChannelsConfigurationMessageCode -> EncodeChannelsConfigurationMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = Rts1PreTradeTransparencyMessageCode -> DecodeRts1PreTradeTransparencyMessage(bytes)
              [] tag = Rts1PostTradeTransparencyMessageCode -> DecodeRts1PostTradeTransparencyMessage(bytes)
              [] tag = Rts2PostTradeTransparencyMessageCode -> DecodeRts2PostTradeTransparencyMessage(bytes)
              [] tag = ChannelsConfigurationMessageCode -> DecodeChannelsConfigurationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> Rts1PreTradeTransparencyMessageCode, body |-> ZeroRts1PreTradeTransparencyMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> Rts1PreTradeTransparencyMessageCode, body |-> one] : one \in CheckedRts1PreTradeTransparencyMessage }
        \cup { [tag |-> Rts1PostTradeTransparencyMessageCode, body |-> one] : one \in CheckedRts1PostTradeTransparencyMessage }
        \cup { [tag |-> Rts2PostTradeTransparencyMessageCode, body |-> one] : one \in CheckedRts2PostTradeTransparencyMessage }
        \cup { [tag |-> ChannelsConfigurationMessageCode, body |-> one] : one \in CheckedChannelsConfigurationMessage }

(***************************************************************************)
(* Optiq Message, framed by Frame                                          *)
(***************************************************************************)

OptiqMessage ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeOptiqMessageBody(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

(* Frame counts the bytes it frames, so it is written from them *)
EncodeOptiqMessage(message) ==
    LET body == EncodeOptiqMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeOptiqMessageBody(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

DecodeOptiqMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeOptiqMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroOptiqMessage ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Optiq Message at zero, then each field in turn at the values it is checked at *)
CheckedOptiqMessage ==
    { ZeroOptiqMessage }
        \cup { [ZeroOptiqMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOptiqMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroOptiqMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroOptiqMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(***************************************************************************)
(* Optiq Message, selected by Compression                                  *)
(***************************************************************************)

(* Compression is the lowest bit of Packet Flags, read as the number that set is. *)
(* CompressionOf is the key, PacketFlagsBeyond the bits beside it, PacketFlagsWith the two together. *)
CompressionOf(packetFlags) == packetFlags % 2
PacketFlagsBeyond(packetFlags) == packetFlags - CompressionOf(packetFlags)
PacketFlagsWith(beyond, compression) == beyond + compression

OptiqMessageLz4Code == 1  \* 0x01
OptiqMessagePlainCode == 0  \* stands for every value no other case names

OptiqMessageBody2 ==
    [ tag : {OptiqMessageLz4Code}, body : OptiqMessageLz4 ]
        \cup [ tag : (0 .. 1) \ {OptiqMessageLz4Code}, body : OptiqMessage ]

EncodeOptiqMessageBody2(message) ==
    CASE message.tag = OptiqMessageLz4Code -> EncodeOptiqMessageLz4(message.body)
      [] OTHER -> EncodeOptiqMessage(message.body)

DecodeOptiqMessageBody2(tag, bytes) ==
    LET read ==
            CASE tag = OptiqMessageLz4Code -> DecodeOptiqMessageLz4(bytes)
              [] OTHER -> DecodeOptiqMessage(bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOptiqMessageBody2 == [tag |-> OptiqMessageLz4Code, body |-> ZeroOptiqMessageLz4]

(* Each Optiq Message in turn, at the values the message it names is checked at *)
CheckedOptiqMessageBody2 ==
    { [tag |-> OptiqMessageLz4Code, body |-> one] : one \in CheckedOptiqMessageLz4 }
        \cup [ tag : {0, 1} \ {OptiqMessageLz4Code}, body : CheckedOptiqMessage ]

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ packetTime           : Sample(8),
      packetSequenceNumber : Sample(4),
      packetFlagsBeyond    : { PacketFlagsBeyond(bits) : bits \in 0 .. 255 },
      channelId            : Sample(2),
      optiqMessage         : OptiqMessageBody2 ]

EncodePacket(message) ==
    message.packetTime
        \o message.packetSequenceNumber
        \o EncodeUIntLE(PacketFlagsWith(message.packetFlagsBeyond, message.optiqMessage.tag), 2)
        \o message.channelId
        \o EncodeOptiqMessageBody2(message.optiqMessage)

DecodePacket(bytes) ==
    LET packetTime == ReadBytes(bytes, 8) IN IF ~packetTime.ok THEN Fail ELSE
    LET packetSequenceNumber == ReadBytes(packetTime.rest, 4) IN IF ~packetSequenceNumber.ok THEN Fail ELSE
    LET packetFlags == ReadUIntLE(packetSequenceNumber.rest, 2) IN IF ~packetFlags.ok THEN Fail ELSE
    LET channelId == ReadBytes(packetFlags.rest, 2) IN IF ~channelId.ok THEN Fail ELSE
    LET optiqMessage == DecodeOptiqMessageBody2(CompressionOf(packetFlags.value), channelId.rest) IN IF ~optiqMessage.ok THEN Fail ELSE
    Ok([ packetTime           |-> packetTime.value,
         packetSequenceNumber |-> packetSequenceNumber.value,
         packetFlagsBeyond    |-> PacketFlagsBeyond(packetFlags.value),
         channelId            |-> channelId.value,
         optiqMessage         |-> optiqMessage.value ], optiqMessage.rest)

ZeroPacket ==
    [ packetTime           |-> [i \in 1 .. 8 |-> 0],
      packetSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      packetFlagsBeyond    |-> 0,
      channelId            |-> [i \in 1 .. 2 |-> 0],
      optiqMessage         |-> ZeroOptiqMessageBody2 ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.packetTime = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.packetSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.packetFlagsBeyond = one] : one \in { PacketFlagsBeyond(bits) : bits \in {0, 1, 255} } }
        \cup { [ZeroPacket EXCEPT !.channelId = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.optiqMessage = one] : one \in CheckedOptiqMessageBody2 }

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

(* Every Optiq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptiqMessageLz4 ==
    \A message \in CheckedOptiqMessageLz4 :
        LET read == DecodeOptiqMessageLz4(EncodeOptiqMessageLz4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rts 1 Pre Trade Transparency Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRts1PreTradeTransparencyMessage ==
    \A message \in CheckedRts1PreTradeTransparencyMessage :
        LET read == DecodeRts1PreTradeTransparencyMessage(EncodeRts1PreTradeTransparencyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rts 1 Post Trade Transparency Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRts1PostTradeTransparencyMessage ==
    \A message \in CheckedRts1PostTradeTransparencyMessage :
        LET read == DecodeRts1PostTradeTransparencyMessage(EncodeRts1PostTradeTransparencyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rts 2 Post Trade Transparency Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRts2PostTradeTransparencyMessage ==
    \A message \in CheckedRts2PostTradeTransparencyMessage :
        LET read == DecodeRts2PostTradeTransparencyMessage(EncodeRts2PostTradeTransparencyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Channels Configuration Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChannelsConfigurationMessage ==
    \A message \in CheckedChannelsConfigurationMessage :
        LET read == DecodeChannelsConfigurationMessage(EncodeChannelsConfigurationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Optiq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptiqMessage ==
    \A message \in CheckedOptiqMessage :
        LET read == DecodeOptiqMessage(EncodeOptiqMessage(message))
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

(* A Optiq Message is selected by the Compression it is written under *)
SelectsOptiqMessageBody2 ==
    \A message \in CheckedOptiqMessageBody2 :
        LET sent == EncodeOptiqMessageBody2(message)
            read == DecodeOptiqMessageBody2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Frame is written from the bytes it frames *)
FramesOptiqMessage ==
    \A message \in CheckedOptiqMessage :
        LET bytes == EncodeOptiqMessage(message)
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

(* Optiq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptiqMessageLz4 ==
    << [ value |-> [ transformed |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Optiq Message writes every byte where the model places it, and reads it from there *)
LayoutOptiqMessageLz4 ==
    \A at \in DOMAIN LaidOptiqMessageLz4 :
        LET laid == LaidOptiqMessageLz4[at]
            read == DecodeOptiqMessageLz4(laid.sent)
        IN  /\ EncodeOptiqMessageLz4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rts 1 Pre Trade Transparency Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRts1PreTradeTransparencyMessage ==
    << [ value |-> [ updateDateAndTime                 |-> Placed(1, 28),
                     instrumentIdentificationCode      |-> Placed(29, 12),
                     side                              |-> Placed(41, 4),
                     marketMaker                       |-> Placed(45, 20),
                     price                             |-> Placed(65, 20),
                     priceCurrency                     |-> Placed(85, 3),
                     priceNotation                     |-> Placed(88, 4),
                     quantity                          |-> Placed(92, 20),
                     quantityCurrency                  |-> Placed(112, 3),
                     aggregatedNumberOfOrdersAndQuotes |-> Placed(115, 18),
                     venue                             |-> Placed(133, 4),
                     tradingSystemType                 |-> Placed(137, 4),
                     tradingPhase                      |-> Placed(141, 4),
                     publicationDateAndTime            |-> Placed(145, 28) ],
         sent  |-> Placed(1, 172) ] >>

(* Rts 1 Pre Trade Transparency Message writes every byte where the model places it, and reads it from there *)
LayoutRts1PreTradeTransparencyMessage ==
    \A at \in DOMAIN LaidRts1PreTradeTransparencyMessage :
        LET laid == LaidRts1PreTradeTransparencyMessage[at]
            read == DecodeRts1PreTradeTransparencyMessage(laid.sent)
        IN  /\ EncodeRts1PreTradeTransparencyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rts 1 Post Trade Transparency Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRts1PostTradeTransparencyMessage ==
    LET first ==
            [ tradingDateAndTime                |-> Placed(1, 28),
              instrumentIdentificationCode      |-> Placed(29, 12),
              price                             |-> Placed(41, 20),
              missingPrice                      |-> Placed(61, 4),
              priceCurrency                     |-> Placed(65, 3),
              priceNotation                     |-> Placed(68, 4),
              quantity                          |-> Placed(72, 20),
              venueOfExecution                  |-> Placed(92, 4),
              thirdCountryTradingVenueExecution |-> Placed(96, 4),
              tradingSystemType                 |-> Placed(100, 4),
              publicationDateAndTime            |-> Placed(104, 28),
              venueOfPublication                |-> Placed(132, 4),
              transactionIdentificationCode     |-> Placed(136, 52),
              flags                             |-> Placed(188, 100) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 287) ],
       [ value |-> [first EXCEPT !.tradingDateAndTime = Paged(1, 28), !.instrumentIdentificationCode = Paged(29, 12), !.price = Paged(41, 20), !.missingPrice = Paged(61, 4), !.priceCurrency = Paged(65, 3), !.priceNotation = Paged(68, 4), !.quantity = Paged(72, 20), !.venueOfExecution = Paged(92, 4), !.thirdCountryTradingVenueExecution = Paged(96, 4), !.tradingSystemType = Paged(100, 4), !.publicationDateAndTime = Paged(104, 28), !.venueOfPublication = Paged(132, 4), !.transactionIdentificationCode = Paged(136, 52), !.flags = Paged(188, 100)],
         sent  |-> Paged(1, 287) ] >>

(* Rts 1 Post Trade Transparency Message writes every byte where the model places it, and reads it from there *)
LayoutRts1PostTradeTransparencyMessage ==
    \A at \in DOMAIN LaidRts1PostTradeTransparencyMessage :
        LET laid == LaidRts1PostTradeTransparencyMessage[at]
            read == DecodeRts1PostTradeTransparencyMessage(laid.sent)
        IN  /\ EncodeRts1PostTradeTransparencyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rts 2 Post Trade Transparency Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRts2PostTradeTransparencyMessage ==
    LET first ==
            [ tradingDateAndTime                     |-> Placed(1, 28),
              instrumentIdentificationCode           |-> Placed(29, 12),
              price                                  |-> Placed(41, 20),
              missingPrice                           |-> Placed(61, 4),
              priceCurrency                          |-> Placed(65, 3),
              priceNotation                          |-> Placed(68, 4),
              quantity                               |-> Placed(72, 20),
              quantityInMeasurementUnit              |-> Placed(92, 20),
              notationOfTheQuantityInMeasurementUnit |-> Placed(112, 4),
              notionalAmount                         |-> Placed(116, 20),
              notionalCurrency                       |-> Placed(136, 3),
              venueOfExecution                       |-> Placed(139, 4),
              thirdCountryTradingVenueExecution      |-> Placed(143, 4),
              publicationDateAndTime                 |-> Placed(147, 28),
              venueOfPublication                     |-> Placed(175, 4),
              transactionIdentificationCode          |-> Placed(179, 52),
              transactionToBeCleared                 |-> Placed(231, 5),
              flags                                  |-> Placed(236, 100),
              tradingSystem                          |-> Placed(336, 4),
              numberOfTransactions                   |-> Placed(340, 20) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 359) ],
       [ value |-> [first EXCEPT !.tradingDateAndTime = Paged(1, 28), !.instrumentIdentificationCode = Paged(29, 12), !.price = Paged(41, 20), !.missingPrice = Paged(61, 4), !.priceCurrency = Paged(65, 3), !.priceNotation = Paged(68, 4), !.quantity = Paged(72, 20), !.quantityInMeasurementUnit = Paged(92, 20), !.notationOfTheQuantityInMeasurementUnit = Paged(112, 4), !.notionalAmount = Paged(116, 20), !.notionalCurrency = Paged(136, 3), !.venueOfExecution = Paged(139, 4), !.thirdCountryTradingVenueExecution = Paged(143, 4), !.publicationDateAndTime = Paged(147, 28), !.venueOfPublication = Paged(175, 4), !.transactionIdentificationCode = Paged(179, 52), !.transactionToBeCleared = Paged(231, 5), !.flags = Paged(236, 100), !.tradingSystem = Paged(336, 4), !.numberOfTransactions = Paged(340, 20)],
         sent  |-> Paged(1, 359) ] >>

(* Rts 2 Post Trade Transparency Message writes every byte where the model places it, and reads it from there *)
LayoutRts2PostTradeTransparencyMessage ==
    \A at \in DOMAIN LaidRts2PostTradeTransparencyMessage :
        LET laid == LaidRts2PostTradeTransparencyMessage[at]
            read == DecodeRts2PostTradeTransparencyMessage(laid.sent)
        IN  /\ EncodeRts2PostTradeTransparencyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Channels Configuration Message laid out: what each field holds, and the bytes the model sends it as *)
LaidChannelsConfigurationMessage ==
    LET first ==
            [ messageName            |-> Placed(1, 255),
              sessionTradingDay      |-> Placed(256, 2),
              kafkaTopicName         |-> Placed(258, 20),
              kafkaTopicContentLabel |-> Placed(278, 255),
              dataSetFamily          |-> Placed(533, 255),
              environment            |-> Placed(788, 1),
              partitionNumber        |-> Placed(789, 1),
              optiqSegment           |-> Placed(790, 1),
              subsegment             |-> Placed(791, 1),
              channelType            |-> Placed(792, 1),
              emitterType            |-> Placed(793, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 793) ],
       [ value |-> [first EXCEPT !.messageName = Paged(1, 255), !.sessionTradingDay = Paged(256, 2), !.kafkaTopicName = Paged(258, 20), !.kafkaTopicContentLabel = Paged(278, 255), !.dataSetFamily = Paged(533, 255), !.environment = Paged(788, 1), !.partitionNumber = Paged(789, 1), !.optiqSegment = Paged(790, 1), !.subsegment = Paged(791, 1), !.channelType = Paged(792, 1), !.emitterType = Paged(793, 1)],
         sent  |-> Paged(1, 793) ] >>

(* Channels Configuration Message writes every byte where the model places it, and reads it from there *)
LayoutChannelsConfigurationMessage ==
    \A at \in DOMAIN LaidChannelsConfigurationMessage :
        LET laid == LaidChannelsConfigurationMessage[at]
            read == DecodeChannelsConfigurationMessage(laid.sent)
        IN  /\ EncodeChannelsConfigurationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Optiq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptiqMessage ==
    LET first ==
            [ blockLength |-> Placed(3, 2),
              schemaId    |-> Placed(7, 2),
              version     |-> Placed(9, 2),
              payload     |-> [tag |-> Rts1PreTradeTransparencyMessageCode, body |-> LaidRts1PreTradeTransparencyMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<182, 0>> \o Placed(3, 2) \o <<34, 3>> \o Placed(7, 4) \o LaidRts1PreTradeTransparencyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Rts1PostTradeTransparencyMessageCode, body |-> LaidRts1PostTradeTransparencyMessage[1].value]],
         sent  |-> <<41, 1>> \o Placed(3, 2) \o <<35, 3>> \o Placed(7, 4) \o LaidRts1PostTradeTransparencyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> Rts2PostTradeTransparencyMessageCode, body |-> LaidRts2PostTradeTransparencyMessage[1].value]],
         sent  |-> <<113, 1>> \o Placed(3, 2) \o <<36, 3>> \o Placed(7, 4) \o LaidRts2PostTradeTransparencyMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ChannelsConfigurationMessageCode, body |-> LaidChannelsConfigurationMessage[1].value]],
         sent  |-> <<35, 3>> \o Placed(3, 2) \o <<37, 3>> \o Placed(7, 4) \o LaidChannelsConfigurationMessage[1].sent ] >>

(* Optiq Message writes every byte where the model places it, and reads it from there *)
LayoutOptiqMessage ==
    \A at \in DOMAIN LaidOptiqMessage :
        LET laid == LaidOptiqMessage[at]
            read == DecodeOptiqMessage(laid.sent)
        IN  /\ EncodeOptiqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    LET first ==
            [ packetTime           |-> Placed(1, 8),
              packetSequenceNumber |-> Placed(9, 4),
              packetFlagsBeyond    |-> 3596,
              channelId            |-> Placed(15, 2),
              optiqMessage         |-> [tag |-> OptiqMessageLz4Code, body |-> LaidOptiqMessageLz4[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 12) \o <<13, 14>> \o Placed(15, 2) \o LaidOptiqMessageLz4[1].sent ],
       [ value |-> [first EXCEPT !.optiqMessage = [tag |-> 0, body |-> LaidOptiqMessage[1].value]],
         sent  |-> Placed(1, 12) \o <<12, 14>> \o Placed(15, 2) \o LaidOptiqMessage[1].sent ] >>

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

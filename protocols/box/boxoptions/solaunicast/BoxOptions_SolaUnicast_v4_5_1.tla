------------------- MODULE BoxOptions_SolaUnicast_v4_5_1 -------------------
(***************************************************************************)
(* Box Options Market Sola Unicast v4.5.1                                  *)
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
(* Note: Message Body is the rest of Sola Frame bar what follows it, so it *)
(* is handed exactly those bytes and must take them all.                   *)
(*                                                                         *)
(* Note: Sola Frame is closed by Sola Message End, so its body is read as  *)
(* the bytes ahead of the first 3 and written back with that byte after    *)
(* it, which is what lets a run of them be told apart.                     *)
(*                                                                         *)
(* Note: Sola Frame is not framed: its size rule does not read a length    *)
(* field.                                                                  *)
(*                                                                         *)
(* Note: Sola Frame is of no one width: each is read by its own fields,    *)
(* and since every reading of it takes at least 14 bytes off the reader    *)
(* the run ends where the data does.                                       *)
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

(* A record closed by a terminator is the bytes ahead of the first one. Scanning for it *)
(* is how far the record reaches: the body is what lies before the byte, and what lies *)
(* after it is the next record's. A run of them with no terminator left is no record at *)
(* all, so the reader fails rather than taking the rest. *)
RECURSIVE Terminated(_, _)
Terminated(bytes, terminator) ==
    IF bytes = << >>
    THEN 0
    ELSE IF Head(bytes) = terminator
         THEN 1
         ELSE LET after == Terminated(Tail(bytes), terminator)
              IN  IF after = 0 THEN 0 ELSE after + 1

(* The body a terminator closes, and the bytes after the byte that closed it *)
ReadClosed(bytes, terminator) ==
    LET at == Terminated(bytes, terminator) IN
    IF at = 0
    THEN Fail
    ELSE Ok(SubSeq(bytes, 1, at - 1), SubSeq(bytes, at + 1, Len(bytes)))

(* The integer a rule depends on, in the byte order the field states *)
ReadUIntLE(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(DecodeUIntLE(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

ReadUIntBE(bytes, width) ==
    IF Len(bytes) < width
    THEN Fail
    ELSE Ok(DecodeUIntBE(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

(* The integer a text protocol writes as the characters of itself: a count of one is *)
(* the character "1", which is the byte 49. Read by its digits, and written back *)
(* zero filled to the width the field states, which is how such a field is filled. *)
Digit == 48 .. 57

RECURSIVE DecodeDigits(_)
DecodeDigits(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE DecodeDigits(SubSeq(bytes, 1, Len(bytes) - 1)) * 10 + (bytes[Len(bytes)] - 48)

RECURSIVE EncodeDigits(_, _)
EncodeDigits(value, width) ==
    IF width = 0
    THEN << >>
    ELSE EncodeDigits(value \div 10, width - 1) \o <<48 + (value % 10)>>

(* A field written as digits that holds anything else is no number, so it is not read: *)
(* the value would not be what the bytes say, and would not write back as them. *)
ReadDigits(bytes, width) ==
    IF Len(bytes) < width \/ \E i \in 1 .. width : bytes[i] \notin Digit
    THEN Fail
    ELSE Ok(DecodeDigits(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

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
(* Option Classes Requested: 6 bytes                                       *)
(***************************************************************************)

OptionClassesRequested ==
    [ rootSymbol : Sample(6) ]

EncodeOptionClassesRequested(message) ==
    message.rootSymbol

DecodeOptionClassesRequested(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    Ok([ rootSymbol |-> rootSymbol.value ], rootSymbol.rest)

ZeroOptionClassesRequested ==
    [ rootSymbol |-> [i \in 1 .. 6 |-> 0] ]

(* Option Classes Requested at zero, then each field in turn at the values it is checked at *)
CheckedOptionClassesRequested ==
    { ZeroOptionClassesRequested }
        \cup { [ZeroOptionClassesRequested EXCEPT !.rootSymbol = one] : one \in Sample(6) }

(* A run of Option Classes Requested, written one after another *)
RECURSIVE EncodeOptionClassesRequestedList(_)
EncodeOptionClassesRequestedList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOptionClassesRequested(Head(messages)) \o EncodeOptionClassesRequestedList(Tail(messages))

(* As many Option Classes Requested as the field that counts them says *)
RECURSIVE ReadOptionClassesRequestedList(_, _)
ReadOptionClassesRequestedList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOptionClassesRequested(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOptionClassesRequestedList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Option Classes Requested of each kind, for the lists that carry them *)
OneOptionClassesRequested == { ZeroOptionClassesRequested }

(***************************************************************************)
(* Connection Message                                                      *)
(***************************************************************************)

ConnectionMessage ==
    [ resetSequence          : Sample(10),
      systemDefault          : Sample(1),
      systemValue            : Sample(1),
      typeOfMarketData       : Sample(1),
      complexOrder           : Sample(1),
      marketSummaries        : Sample(1),
      gapControl             : Sample(1),
      hsvfProtocol           : Sample(2),
      optionClassesRequested : SampleLists(OneOptionClassesRequested) ]

EncodeConnectionMessage(message) ==
    message.resetSequence
        \o message.systemDefault
        \o message.systemValue
        \o message.typeOfMarketData
        \o message.complexOrder
        \o message.marketSummaries
        \o message.gapControl
        \o message.hsvfProtocol
        \o EncodeDigits(Len(message.optionClassesRequested), 3)
        \o EncodeOptionClassesRequestedList(message.optionClassesRequested)

DecodeConnectionMessage(bytes) ==
    LET resetSequence == ReadBytes(bytes, 10) IN IF ~resetSequence.ok THEN Fail ELSE
    LET systemDefault == ReadBytes(resetSequence.rest, 1) IN IF ~systemDefault.ok THEN Fail ELSE
    LET systemValue == ReadBytes(systemDefault.rest, 1) IN IF ~systemValue.ok THEN Fail ELSE
    LET typeOfMarketData == ReadBytes(systemValue.rest, 1) IN IF ~typeOfMarketData.ok THEN Fail ELSE
    LET complexOrder == ReadBytes(typeOfMarketData.rest, 1) IN IF ~complexOrder.ok THEN Fail ELSE
    LET marketSummaries == ReadBytes(complexOrder.rest, 1) IN IF ~marketSummaries.ok THEN Fail ELSE
    LET gapControl == ReadBytes(marketSummaries.rest, 1) IN IF ~gapControl.ok THEN Fail ELSE
    LET hsvfProtocol == ReadBytes(gapControl.rest, 2) IN IF ~hsvfProtocol.ok THEN Fail ELSE
    LET numberOfOptionClassesRequested == ReadDigits(hsvfProtocol.rest, 3) IN IF ~numberOfOptionClassesRequested.ok THEN Fail ELSE
    LET optionClassesRequested == ReadOptionClassesRequestedList(numberOfOptionClassesRequested.rest, numberOfOptionClassesRequested.value) IN IF ~optionClassesRequested.ok THEN Fail ELSE
    Ok([ resetSequence          |-> resetSequence.value,
         systemDefault          |-> systemDefault.value,
         systemValue            |-> systemValue.value,
         typeOfMarketData       |-> typeOfMarketData.value,
         complexOrder           |-> complexOrder.value,
         marketSummaries        |-> marketSummaries.value,
         gapControl             |-> gapControl.value,
         hsvfProtocol           |-> hsvfProtocol.value,
         optionClassesRequested |-> optionClassesRequested.value ], optionClassesRequested.rest)

ZeroConnectionMessage ==
    [ resetSequence          |-> [i \in 1 .. 10 |-> 0],
      systemDefault          |-> [i \in 1 .. 1 |-> 0],
      systemValue            |-> [i \in 1 .. 1 |-> 0],
      typeOfMarketData       |-> [i \in 1 .. 1 |-> 0],
      complexOrder           |-> [i \in 1 .. 1 |-> 0],
      marketSummaries        |-> [i \in 1 .. 1 |-> 0],
      gapControl             |-> [i \in 1 .. 1 |-> 0],
      hsvfProtocol           |-> [i \in 1 .. 2 |-> 0],
      optionClassesRequested |-> << >> ]

(* Connection Message at zero, then each field in turn at the values it is checked at *)
CheckedConnectionMessage ==
    { ZeroConnectionMessage }
        \cup { [ZeroConnectionMessage EXCEPT !.resetSequence = one] : one \in Sample(10) }
        \cup { [ZeroConnectionMessage EXCEPT !.systemDefault = one] : one \in Sample(1) }
        \cup { [ZeroConnectionMessage EXCEPT !.systemValue = one] : one \in Sample(1) }
        \cup { [ZeroConnectionMessage EXCEPT !.typeOfMarketData = one] : one \in Sample(1) }
        \cup { [ZeroConnectionMessage EXCEPT !.complexOrder = one] : one \in Sample(1) }
        \cup { [ZeroConnectionMessage EXCEPT !.marketSummaries = one] : one \in Sample(1) }
        \cup { [ZeroConnectionMessage EXCEPT !.gapControl = one] : one \in Sample(1) }
        \cup { [ZeroConnectionMessage EXCEPT !.hsvfProtocol = one] : one \in Sample(2) }
        \cup { [ZeroConnectionMessage EXCEPT !.optionClassesRequested = one] : one \in SampleLists(OneOptionClassesRequested) }

(***************************************************************************)
(* End Of Transmission Message: 7 bytes                                    *)
(***************************************************************************)

EndOfTransmissionMessage ==
    [ exchangeId : Sample(1),
      time       : Sample(6) ]

EncodeEndOfTransmissionMessage(message) ==
    message.exchangeId
        \o message.time

DecodeEndOfTransmissionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET time == ReadBytes(exchangeId.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value,
         time       |-> time.value ], time.rest)

ZeroEndOfTransmissionMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0],
      time       |-> [i \in 1 .. 6 |-> 0] ]

(* End Of Transmission Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTransmissionMessage ==
    { ZeroEndOfTransmissionMessage }
        \cup { [ZeroEndOfTransmissionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTransmissionMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Circuit Assurance Message: 6 bytes                                      *)
(***************************************************************************)

CircuitAssuranceMessage ==
    [ time : Sample(6) ]

EncodeCircuitAssuranceMessage(message) ==
    message.time

DecodeCircuitAssuranceMessage(bytes) ==
    LET time == ReadBytes(bytes, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ time |-> time.value ], time.rest)

ZeroCircuitAssuranceMessage ==
    [ time |-> [i \in 1 .. 6 |-> 0] ]

(* Circuit Assurance Message at zero, then each field in turn at the values it is checked at *)
CheckedCircuitAssuranceMessage ==
    { ZeroCircuitAssuranceMessage }
        \cup { [ZeroCircuitAssuranceMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Gap Sequence Message: 9 bytes                                           *)
(***************************************************************************)

GapSequenceMessage ==
    [ sequenceNumbersSkipped : Sample(9) ]

EncodeGapSequenceMessage(message) ==
    message.sequenceNumbersSkipped

DecodeGapSequenceMessage(bytes) ==
    LET sequenceNumbersSkipped == ReadBytes(bytes, 9) IN IF ~sequenceNumbersSkipped.ok THEN Fail ELSE
    Ok([ sequenceNumbersSkipped |-> sequenceNumbersSkipped.value ], sequenceNumbersSkipped.rest)

ZeroGapSequenceMessage ==
    [ sequenceNumbersSkipped |-> [i \in 1 .. 9 |-> 0] ]

(* Gap Sequence Message at zero, then each field in turn at the values it is checked at *)
CheckedGapSequenceMessage ==
    { ZeroGapSequenceMessage }
        \cup { [ZeroGapSequenceMessage EXCEPT !.sequenceNumbersSkipped = one] : one \in Sample(9) }

(***************************************************************************)
(* System Timestamp Message: 9 bytes                                       *)
(***************************************************************************)

SystemTimestampMessage ==
    [ tradingEngineTimestamp : Sample(9) ]

EncodeSystemTimestampMessage(message) ==
    message.tradingEngineTimestamp

DecodeSystemTimestampMessage(bytes) ==
    LET tradingEngineTimestamp == ReadBytes(bytes, 9) IN IF ~tradingEngineTimestamp.ok THEN Fail ELSE
    Ok([ tradingEngineTimestamp |-> tradingEngineTimestamp.value ], tradingEngineTimestamp.rest)

ZeroSystemTimestampMessage ==
    [ tradingEngineTimestamp |-> [i \in 1 .. 9 |-> 0] ]

(* System Timestamp Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemTimestampMessage ==
    { ZeroSystemTimestampMessage }
        \cup { [ZeroSystemTimestampMessage EXCEPT !.tradingEngineTimestamp = one] : one \in Sample(9) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription ==
    { ZeroInstrumentDescription }
        \cup { [ZeroInstrumentDescription EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Trade Message: 65 bytes                                          *)
(***************************************************************************)

OptionTradeMessage ==
    [ exchangeId                  : Sample(1),
      instrumentDescription       : InstrumentDescription,
      volume                      : Sample(8),
      tradePrice                  : Sample(6),
      tradePriceFractionIndicator : Sample(1),
      netChangeSign               : Sample(1),
      netChange                   : Sample(6),
      netChangeFractionIndicator  : Sample(1),
      filler6                     : Sample(6),
      timestamp                   : Sample(6),
      openInterest                : Sample(7),
      filler1                     : Sample(1),
      priceIndicatorMarker        : Sample(1) ]

EncodeOptionTradeMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription(message.instrumentDescription)
        \o message.volume
        \o message.tradePrice
        \o message.tradePriceFractionIndicator
        \o message.netChangeSign
        \o message.netChange
        \o message.netChangeFractionIndicator
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.filler1
        \o message.priceIndicatorMarker

DecodeOptionTradeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET volume == ReadBytes(instrumentDescription.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(volume.rest, 6) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradePriceFractionIndicator == ReadBytes(tradePrice.rest, 1) IN IF ~tradePriceFractionIndicator.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionIndicator.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChange == ReadBytes(netChangeSign.rest, 6) IN IF ~netChange.ok THEN Fail ELSE
    LET netChangeFractionIndicator == ReadBytes(netChange.rest, 1) IN IF ~netChangeFractionIndicator.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionIndicator.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET filler1 == ReadBytes(openInterest.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(filler1.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    Ok([ exchangeId                  |-> exchangeId.value,
         instrumentDescription       |-> instrumentDescription.value,
         volume                      |-> volume.value,
         tradePrice                  |-> tradePrice.value,
         tradePriceFractionIndicator |-> tradePriceFractionIndicator.value,
         netChangeSign               |-> netChangeSign.value,
         netChange                   |-> netChange.value,
         netChangeFractionIndicator  |-> netChangeFractionIndicator.value,
         filler6                     |-> filler6.value,
         timestamp                   |-> timestamp.value,
         openInterest                |-> openInterest.value,
         filler1                     |-> filler1.value,
         priceIndicatorMarker        |-> priceIndicatorMarker.value ], priceIndicatorMarker.rest)

ZeroOptionTradeMessage ==
    [ exchangeId                  |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription       |-> ZeroInstrumentDescription,
      volume                      |-> [i \in 1 .. 8 |-> 0],
      tradePrice                  |-> [i \in 1 .. 6 |-> 0],
      tradePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      netChangeSign               |-> [i \in 1 .. 1 |-> 0],
      netChange                   |-> [i \in 1 .. 6 |-> 0],
      netChangeFractionIndicator  |-> [i \in 1 .. 1 |-> 0],
      filler6                     |-> [i \in 1 .. 6 |-> 0],
      timestamp                   |-> [i \in 1 .. 6 |-> 0],
      openInterest                |-> [i \in 1 .. 7 |-> 0],
      filler1                     |-> [i \in 1 .. 1 |-> 0],
      priceIndicatorMarker        |-> [i \in 1 .. 1 |-> 0] ]

(* Option Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeMessage ==
    { ZeroOptionTradeMessage }
        \cup { [ZeroOptionTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription }
        \cup { [ZeroOptionTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradePrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.netChange = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.netChangeFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Order Instrument Trade Message: 68 bytes                        *)
(***************************************************************************)

ComplexOrderInstrumentTradeMessage ==
    [ exchangeId                   : Sample(1),
      complexOrderInstrumentSymbol : Sample(30),
      volume                       : Sample(8),
      tradePriceSign               : Sample(1),
      tradePrice                   : Sample(6),
      tradePriceFractionIndicator  : Sample(1),
      netChangeSign                : Sample(1),
      netChange                    : Sample(6),
      netChangeFractionIndicator   : Sample(1),
      filler6                      : Sample(6),
      timestamp                    : Sample(6),
      priceIndicatorMarker         : Sample(1) ]

EncodeComplexOrderInstrumentTradeMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.volume
        \o message.tradePriceSign
        \o message.tradePrice
        \o message.tradePriceFractionIndicator
        \o message.netChangeSign
        \o message.netChange
        \o message.netChangeFractionIndicator
        \o message.filler6
        \o message.timestamp
        \o message.priceIndicatorMarker

DecodeComplexOrderInstrumentTradeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET volume == ReadBytes(complexOrderInstrumentSymbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceSign == ReadBytes(volume.rest, 1) IN IF ~tradePriceSign.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradePriceSign.rest, 6) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradePriceFractionIndicator == ReadBytes(tradePrice.rest, 1) IN IF ~tradePriceFractionIndicator.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionIndicator.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChange == ReadBytes(netChangeSign.rest, 6) IN IF ~netChange.ok THEN Fail ELSE
    LET netChangeFractionIndicator == ReadBytes(netChange.rest, 1) IN IF ~netChangeFractionIndicator.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionIndicator.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    Ok([ exchangeId                   |-> exchangeId.value,
         complexOrderInstrumentSymbol |-> complexOrderInstrumentSymbol.value,
         volume                       |-> volume.value,
         tradePriceSign               |-> tradePriceSign.value,
         tradePrice                   |-> tradePrice.value,
         tradePriceFractionIndicator  |-> tradePriceFractionIndicator.value,
         netChangeSign                |-> netChangeSign.value,
         netChange                    |-> netChange.value,
         netChangeFractionIndicator   |-> netChangeFractionIndicator.value,
         filler6                      |-> filler6.value,
         timestamp                    |-> timestamp.value,
         priceIndicatorMarker         |-> priceIndicatorMarker.value ], priceIndicatorMarker.rest)

ZeroComplexOrderInstrumentTradeMessage ==
    [ exchangeId                   |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol |-> [i \in 1 .. 30 |-> 0],
      volume                       |-> [i \in 1 .. 8 |-> 0],
      tradePriceSign               |-> [i \in 1 .. 1 |-> 0],
      tradePrice                   |-> [i \in 1 .. 6 |-> 0],
      tradePriceFractionIndicator  |-> [i \in 1 .. 1 |-> 0],
      netChangeSign                |-> [i \in 1 .. 1 |-> 0],
      netChange                    |-> [i \in 1 .. 6 |-> 0],
      netChangeFractionIndicator   |-> [i \in 1 .. 1 |-> 0],
      filler6                      |-> [i \in 1 .. 6 |-> 0],
      timestamp                    |-> [i \in 1 .. 6 |-> 0],
      priceIndicatorMarker         |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Order Instrument Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderInstrumentTradeMessage ==
    { ZeroComplexOrderInstrumentTradeMessage }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.tradePriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.tradePrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.tradePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.netChange = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.netChangeFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription2 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription2(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription2(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription2 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription2 ==
    { ZeroInstrumentDescription2 }
        \cup { [ZeroInstrumentDescription2 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription2 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription2 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription2 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription2 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription2 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription2 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Request For Quote Message: 29 bytes                              *)
(***************************************************************************)

OptionRequestForQuoteMessage ==
    [ exchangeId            : Sample(1),
      instrumentDescription : InstrumentDescription2,
      requestedSize         : Sample(8) ]

EncodeOptionRequestForQuoteMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription2(message.instrumentDescription)
        \o message.requestedSize

DecodeOptionRequestForQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription2(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(instrumentDescription.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    Ok([ exchangeId            |-> exchangeId.value,
         instrumentDescription |-> instrumentDescription.value,
         requestedSize         |-> requestedSize.value ], requestedSize.rest)

ZeroOptionRequestForQuoteMessage ==
    [ exchangeId            |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription |-> ZeroInstrumentDescription2,
      requestedSize         |-> [i \in 1 .. 8 |-> 0] ]

(* Option Request For Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionRequestForQuoteMessage ==
    { ZeroOptionRequestForQuoteMessage }
        \cup { [ZeroOptionRequestForQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionRequestForQuoteMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription2 }
        \cup { [ZeroOptionRequestForQuoteMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription3 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription3(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription3(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription3 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription3 ==
    { ZeroInstrumentDescription3 }
        \cup { [ZeroInstrumentDescription3 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription3 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription3 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription3 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription3 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription3 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription3 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Quote Message: 57 bytes                                          *)
(***************************************************************************)

OptionQuoteMessage ==
    [ exchangeId                : Sample(1),
      instrumentDescription     : InstrumentDescription3,
      bidPriceQuoteNumeric      : Sample(6),
      bidPriceFractionIndicator : Sample(1),
      bidSize                   : Sample(5),
      askPriceQuoteNumeric      : Sample(6),
      askPriceFractionIndicator : Sample(1),
      askSize                   : Sample(5),
      filler1                   : Sample(1),
      instrumentStatusMarker    : Sample(1),
      publicCustomerBidSize     : Sample(5),
      publicCustomerAskSize     : Sample(5) ]

EncodeOptionQuoteMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription3(message.instrumentDescription)
        \o message.bidPriceQuoteNumeric
        \o message.bidPriceFractionIndicator
        \o message.bidSize
        \o message.askPriceQuoteNumeric
        \o message.askPriceFractionIndicator
        \o message.askSize
        \o message.filler1
        \o message.instrumentStatusMarker
        \o message.publicCustomerBidSize
        \o message.publicCustomerAskSize

DecodeOptionQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription3(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET bidPriceQuoteNumeric == ReadBytes(instrumentDescription.rest, 6) IN IF ~bidPriceQuoteNumeric.ok THEN Fail ELSE
    LET bidPriceFractionIndicator == ReadBytes(bidPriceQuoteNumeric.rest, 1) IN IF ~bidPriceFractionIndicator.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceFractionIndicator.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuoteNumeric == ReadBytes(bidSize.rest, 6) IN IF ~askPriceQuoteNumeric.ok THEN Fail ELSE
    LET askPriceFractionIndicator == ReadBytes(askPriceQuoteNumeric.rest, 1) IN IF ~askPriceFractionIndicator.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFractionIndicator.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET filler1 == ReadBytes(askSize.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(filler1.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET publicCustomerBidSize == ReadBytes(instrumentStatusMarker.rest, 5) IN IF ~publicCustomerBidSize.ok THEN Fail ELSE
    LET publicCustomerAskSize == ReadBytes(publicCustomerBidSize.rest, 5) IN IF ~publicCustomerAskSize.ok THEN Fail ELSE
    Ok([ exchangeId                |-> exchangeId.value,
         instrumentDescription     |-> instrumentDescription.value,
         bidPriceQuoteNumeric      |-> bidPriceQuoteNumeric.value,
         bidPriceFractionIndicator |-> bidPriceFractionIndicator.value,
         bidSize                   |-> bidSize.value,
         askPriceQuoteNumeric      |-> askPriceQuoteNumeric.value,
         askPriceFractionIndicator |-> askPriceFractionIndicator.value,
         askSize                   |-> askSize.value,
         filler1                   |-> filler1.value,
         instrumentStatusMarker    |-> instrumentStatusMarker.value,
         publicCustomerBidSize     |-> publicCustomerBidSize.value,
         publicCustomerAskSize     |-> publicCustomerAskSize.value ], publicCustomerAskSize.rest)

ZeroOptionQuoteMessage ==
    [ exchangeId                |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription     |-> ZeroInstrumentDescription3,
      bidPriceQuoteNumeric      |-> [i \in 1 .. 6 |-> 0],
      bidPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      bidSize                   |-> [i \in 1 .. 5 |-> 0],
      askPriceQuoteNumeric      |-> [i \in 1 .. 6 |-> 0],
      askPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      askSize                   |-> [i \in 1 .. 5 |-> 0],
      filler1                   |-> [i \in 1 .. 1 |-> 0],
      instrumentStatusMarker    |-> [i \in 1 .. 1 |-> 0],
      publicCustomerBidSize     |-> [i \in 1 .. 5 |-> 0],
      publicCustomerAskSize     |-> [i \in 1 .. 5 |-> 0] ]

(* Option Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionQuoteMessage ==
    { ZeroOptionQuoteMessage }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription3 }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.bidPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.bidPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.askPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.askPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.publicCustomerBidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.publicCustomerAskSize = one] : one \in Sample(5) }

(***************************************************************************)
(* Complex Order Quote Message: 68 bytes                                   *)
(***************************************************************************)

ComplexOrderQuoteMessage ==
    [ exchangeId                   : Sample(1),
      complexOrderInstrumentSymbol : Sample(30),
      bidPriceSign                 : Sample(1),
      bidPriceQuoteNumeric         : Sample(6),
      bidPriceFractionIndicator    : Sample(1),
      bidSize                      : Sample(5),
      askPriceSign                 : Sample(1),
      askPriceQuoteNumeric         : Sample(6),
      askPriceFractionIndicator    : Sample(1),
      askSize                      : Sample(5),
      instrumentStatusMarker       : Sample(1),
      publicCustomerBidSize        : Sample(5),
      publicCustomerAskSize        : Sample(5) ]

EncodeComplexOrderQuoteMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.bidPriceSign
        \o message.bidPriceQuoteNumeric
        \o message.bidPriceFractionIndicator
        \o message.bidSize
        \o message.askPriceSign
        \o message.askPriceQuoteNumeric
        \o message.askPriceFractionIndicator
        \o message.askSize
        \o message.instrumentStatusMarker
        \o message.publicCustomerBidSize
        \o message.publicCustomerAskSize

DecodeComplexOrderQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(complexOrderInstrumentSymbol.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceQuoteNumeric == ReadBytes(bidPriceSign.rest, 6) IN IF ~bidPriceQuoteNumeric.ok THEN Fail ELSE
    LET bidPriceFractionIndicator == ReadBytes(bidPriceQuoteNumeric.rest, 1) IN IF ~bidPriceFractionIndicator.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceFractionIndicator.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(bidSize.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceQuoteNumeric == ReadBytes(askPriceSign.rest, 6) IN IF ~askPriceQuoteNumeric.ok THEN Fail ELSE
    LET askPriceFractionIndicator == ReadBytes(askPriceQuoteNumeric.rest, 1) IN IF ~askPriceFractionIndicator.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFractionIndicator.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET publicCustomerBidSize == ReadBytes(instrumentStatusMarker.rest, 5) IN IF ~publicCustomerBidSize.ok THEN Fail ELSE
    LET publicCustomerAskSize == ReadBytes(publicCustomerBidSize.rest, 5) IN IF ~publicCustomerAskSize.ok THEN Fail ELSE
    Ok([ exchangeId                   |-> exchangeId.value,
         complexOrderInstrumentSymbol |-> complexOrderInstrumentSymbol.value,
         bidPriceSign                 |-> bidPriceSign.value,
         bidPriceQuoteNumeric         |-> bidPriceQuoteNumeric.value,
         bidPriceFractionIndicator    |-> bidPriceFractionIndicator.value,
         bidSize                      |-> bidSize.value,
         askPriceSign                 |-> askPriceSign.value,
         askPriceQuoteNumeric         |-> askPriceQuoteNumeric.value,
         askPriceFractionIndicator    |-> askPriceFractionIndicator.value,
         askSize                      |-> askSize.value,
         instrumentStatusMarker       |-> instrumentStatusMarker.value,
         publicCustomerBidSize        |-> publicCustomerBidSize.value,
         publicCustomerAskSize        |-> publicCustomerAskSize.value ], publicCustomerAskSize.rest)

ZeroComplexOrderQuoteMessage ==
    [ exchangeId                   |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol |-> [i \in 1 .. 30 |-> 0],
      bidPriceSign                 |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuoteNumeric         |-> [i \in 1 .. 6 |-> 0],
      bidPriceFractionIndicator    |-> [i \in 1 .. 1 |-> 0],
      bidSize                      |-> [i \in 1 .. 5 |-> 0],
      askPriceSign                 |-> [i \in 1 .. 1 |-> 0],
      askPriceQuoteNumeric         |-> [i \in 1 .. 6 |-> 0],
      askPriceFractionIndicator    |-> [i \in 1 .. 1 |-> 0],
      askSize                      |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker       |-> [i \in 1 .. 1 |-> 0],
      publicCustomerBidSize        |-> [i \in 1 .. 5 |-> 0],
      publicCustomerAskSize        |-> [i \in 1 .. 5 |-> 0] ]

(* Complex Order Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderQuoteMessage ==
    { ZeroComplexOrderQuoteMessage }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.bidPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.bidPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.askPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.askPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.publicCustomerBidSize = one] : one \in Sample(5) }
        \cup { [ZeroComplexOrderQuoteMessage EXCEPT !.publicCustomerAskSize = one] : one \in Sample(5) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription4 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription4(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription4(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription4 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription4 ==
    { ZeroInstrumentDescription4 }
        \cup { [ZeroInstrumentDescription4 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription4 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription4 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription4 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription4 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription4 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription4 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Market Depth Level: 29 bytes                                            *)
(***************************************************************************)

MarketDepthLevel ==
    [ levelOfMarketDepth        : Sample(1),
      bidPriceQuoteNumeric      : Sample(6),
      bidPriceFractionIndicator : Sample(1),
      bidSize                   : Sample(5),
      numberOfBidOrders         : Sample(2),
      askPriceQuoteNumeric      : Sample(6),
      askPriceFractionIndicator : Sample(1),
      askSize                   : Sample(5),
      numberOfAskOrders         : Sample(2) ]

EncodeMarketDepthLevel(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceQuoteNumeric
        \o message.bidPriceFractionIndicator
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceQuoteNumeric
        \o message.askPriceFractionIndicator
        \o message.askSize
        \o message.numberOfAskOrders

DecodeMarketDepthLevel(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceQuoteNumeric == ReadBytes(levelOfMarketDepth.rest, 6) IN IF ~bidPriceQuoteNumeric.ok THEN Fail ELSE
    LET bidPriceFractionIndicator == ReadBytes(bidPriceQuoteNumeric.rest, 1) IN IF ~bidPriceFractionIndicator.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceFractionIndicator.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceQuoteNumeric == ReadBytes(numberOfBidOrders.rest, 6) IN IF ~askPriceQuoteNumeric.ok THEN Fail ELSE
    LET askPriceFractionIndicator == ReadBytes(askPriceQuoteNumeric.rest, 1) IN IF ~askPriceFractionIndicator.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFractionIndicator.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth        |-> levelOfMarketDepth.value,
         bidPriceQuoteNumeric      |-> bidPriceQuoteNumeric.value,
         bidPriceFractionIndicator |-> bidPriceFractionIndicator.value,
         bidSize                   |-> bidSize.value,
         numberOfBidOrders         |-> numberOfBidOrders.value,
         askPriceQuoteNumeric      |-> askPriceQuoteNumeric.value,
         askPriceFractionIndicator |-> askPriceFractionIndicator.value,
         askSize                   |-> askSize.value,
         numberOfAskOrders         |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroMarketDepthLevel ==
    [ levelOfMarketDepth        |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuoteNumeric      |-> [i \in 1 .. 6 |-> 0],
      bidPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      bidSize                   |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders         |-> [i \in 1 .. 2 |-> 0],
      askPriceQuoteNumeric      |-> [i \in 1 .. 6 |-> 0],
      askPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      askSize                   |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders         |-> [i \in 1 .. 2 |-> 0] ]

(* Market Depth Level at zero, then each field in turn at the values it is checked at *)
CheckedMarketDepthLevel ==
    { ZeroMarketDepthLevel }
        \cup { [ZeroMarketDepthLevel EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.bidPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.bidPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.askPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.askPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Market Depth Level, written one after another *)
RECURSIVE EncodeMarketDepthLevelList(_)
EncodeMarketDepthLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDepthLevel(Head(messages)) \o EncodeMarketDepthLevelList(Tail(messages))

(* As many Market Depth Level as the field that counts them says *)
RECURSIVE ReadMarketDepthLevelList(_, _)
ReadMarketDepthLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDepthLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDepthLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Depth Level of each kind, for the lists that carry them *)
OneMarketDepthLevel == { ZeroMarketDepthLevel }

(***************************************************************************)
(* Option Market Depth Message                                             *)
(***************************************************************************)

OptionMarketDepthMessage ==
    [ exchangeId             : Sample(1),
      instrumentDescription  : InstrumentDescription4,
      instrumentStatusMarker : Sample(1),
      marketDepthLevel       : SampleLists(OneMarketDepthLevel) ]

EncodeOptionMarketDepthMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription4(message.instrumentDescription)
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.marketDepthLevel), 1)
        \o EncodeMarketDepthLevelList(message.marketDepthLevel)

DecodeOptionMarketDepthMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription4(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(instrumentDescription.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevels == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevels.ok THEN Fail ELSE
    LET marketDepthLevel == ReadMarketDepthLevelList(numberOfLevels.rest, numberOfLevels.value) IN IF ~marketDepthLevel.ok THEN Fail ELSE
    Ok([ exchangeId             |-> exchangeId.value,
         instrumentDescription  |-> instrumentDescription.value,
         instrumentStatusMarker |-> instrumentStatusMarker.value,
         marketDepthLevel       |-> marketDepthLevel.value ], marketDepthLevel.rest)

ZeroOptionMarketDepthMessage ==
    [ exchangeId             |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription  |-> ZeroInstrumentDescription4,
      instrumentStatusMarker |-> [i \in 1 .. 1 |-> 0],
      marketDepthLevel       |-> << >> ]

(* Option Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarketDepthMessage ==
    { ZeroOptionMarketDepthMessage }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription4 }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.marketDepthLevel = one] : one \in SampleLists(OneMarketDepthLevel) }

(***************************************************************************)
(* Complex Market Depth Level: 31 bytes                                    *)
(***************************************************************************)

ComplexMarketDepthLevel ==
    [ levelOfMarketDepth        : Sample(1),
      bidPriceSign              : Sample(1),
      bidPriceQuoteNumeric      : Sample(6),
      bidPriceFractionIndicator : Sample(1),
      bidSize                   : Sample(5),
      numberOfBidOrders         : Sample(2),
      askPriceSign              : Sample(1),
      askPriceQuoteNumeric      : Sample(6),
      askPriceFractionIndicator : Sample(1),
      askSize                   : Sample(5),
      numberOfAskOrders         : Sample(2) ]

EncodeComplexMarketDepthLevel(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceSign
        \o message.bidPriceQuoteNumeric
        \o message.bidPriceFractionIndicator
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceSign
        \o message.askPriceQuoteNumeric
        \o message.askPriceFractionIndicator
        \o message.askSize
        \o message.numberOfAskOrders

DecodeComplexMarketDepthLevel(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(levelOfMarketDepth.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceQuoteNumeric == ReadBytes(bidPriceSign.rest, 6) IN IF ~bidPriceQuoteNumeric.ok THEN Fail ELSE
    LET bidPriceFractionIndicator == ReadBytes(bidPriceQuoteNumeric.rest, 1) IN IF ~bidPriceFractionIndicator.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceFractionIndicator.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(numberOfBidOrders.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceQuoteNumeric == ReadBytes(askPriceSign.rest, 6) IN IF ~askPriceQuoteNumeric.ok THEN Fail ELSE
    LET askPriceFractionIndicator == ReadBytes(askPriceQuoteNumeric.rest, 1) IN IF ~askPriceFractionIndicator.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFractionIndicator.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth        |-> levelOfMarketDepth.value,
         bidPriceSign              |-> bidPriceSign.value,
         bidPriceQuoteNumeric      |-> bidPriceQuoteNumeric.value,
         bidPriceFractionIndicator |-> bidPriceFractionIndicator.value,
         bidSize                   |-> bidSize.value,
         numberOfBidOrders         |-> numberOfBidOrders.value,
         askPriceSign              |-> askPriceSign.value,
         askPriceQuoteNumeric      |-> askPriceQuoteNumeric.value,
         askPriceFractionIndicator |-> askPriceFractionIndicator.value,
         askSize                   |-> askSize.value,
         numberOfAskOrders         |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroComplexMarketDepthLevel ==
    [ levelOfMarketDepth        |-> [i \in 1 .. 1 |-> 0],
      bidPriceSign              |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuoteNumeric      |-> [i \in 1 .. 6 |-> 0],
      bidPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      bidSize                   |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders         |-> [i \in 1 .. 2 |-> 0],
      askPriceSign              |-> [i \in 1 .. 1 |-> 0],
      askPriceQuoteNumeric      |-> [i \in 1 .. 6 |-> 0],
      askPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      askSize                   |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders         |-> [i \in 1 .. 2 |-> 0] ]

(* Complex Market Depth Level at zero, then each field in turn at the values it is checked at *)
CheckedComplexMarketDepthLevel ==
    { ZeroComplexMarketDepthLevel }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.bidPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.bidPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.askPriceQuoteNumeric = one] : one \in Sample(6) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.askPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroComplexMarketDepthLevel EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Complex Market Depth Level, written one after another *)
RECURSIVE EncodeComplexMarketDepthLevelList(_)
EncodeComplexMarketDepthLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeComplexMarketDepthLevel(Head(messages)) \o EncodeComplexMarketDepthLevelList(Tail(messages))

(* As many Complex Market Depth Level as the field that counts them says *)
RECURSIVE ReadComplexMarketDepthLevelList(_, _)
ReadComplexMarketDepthLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeComplexMarketDepthLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadComplexMarketDepthLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Complex Market Depth Level of each kind, for the lists that carry them *)
OneComplexMarketDepthLevel == { ZeroComplexMarketDepthLevel }

(***************************************************************************)
(* Complex Order Market Depth Message                                      *)
(***************************************************************************)

ComplexOrderMarketDepthMessage ==
    [ exchangeId                   : Sample(1),
      complexOrderInstrumentSymbol : Sample(30),
      instrumentStatusMarker       : Sample(1),
      complexMarketDepthLevel      : SampleLists(OneComplexMarketDepthLevel) ]

EncodeComplexOrderMarketDepthMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.complexMarketDepthLevel), 1)
        \o EncodeComplexMarketDepthLevelList(message.complexMarketDepthLevel)

DecodeComplexOrderMarketDepthMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(complexOrderInstrumentSymbol.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevels == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevels.ok THEN Fail ELSE
    LET complexMarketDepthLevel == ReadComplexMarketDepthLevelList(numberOfLevels.rest, numberOfLevels.value) IN IF ~complexMarketDepthLevel.ok THEN Fail ELSE
    Ok([ exchangeId                   |-> exchangeId.value,
         complexOrderInstrumentSymbol |-> complexOrderInstrumentSymbol.value,
         instrumentStatusMarker       |-> instrumentStatusMarker.value,
         complexMarketDepthLevel      |-> complexMarketDepthLevel.value ], complexMarketDepthLevel.rest)

ZeroComplexOrderMarketDepthMessage ==
    [ exchangeId                   |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol |-> [i \in 1 .. 30 |-> 0],
      instrumentStatusMarker       |-> [i \in 1 .. 1 |-> 0],
      complexMarketDepthLevel      |-> << >> ]

(* Complex Order Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderMarketDepthMessage ==
    { ZeroComplexOrderMarketDepthMessage }
        \cup { [ZeroComplexOrderMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketDepthMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketDepthMessage EXCEPT !.complexMarketDepthLevel = one] : one \in SampleLists(OneComplexMarketDepthLevel) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription5 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription5(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription5(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription5 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription5 ==
    { ZeroInstrumentDescription5 }
        \cup { [ZeroInstrumentDescription5 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription5 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription5 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription5 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription5 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription5 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription5 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Trade Cancellation Message: 57 bytes                             *)
(***************************************************************************)

OptionTradeCancellationMessage ==
    [ exchangeId                  : Sample(1),
      instrumentDescription       : InstrumentDescription5,
      volume                      : Sample(8),
      tradePrice                  : Sample(6),
      tradePriceFractionIndicator : Sample(1),
      filler6                     : Sample(6),
      timestamp                   : Sample(6),
      openInterest                : Sample(7),
      filler1                     : Sample(1),
      priceIndicatorMarker        : Sample(1) ]

EncodeOptionTradeCancellationMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription5(message.instrumentDescription)
        \o message.volume
        \o message.tradePrice
        \o message.tradePriceFractionIndicator
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.filler1
        \o message.priceIndicatorMarker

DecodeOptionTradeCancellationMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription5(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET volume == ReadBytes(instrumentDescription.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(volume.rest, 6) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradePriceFractionIndicator == ReadBytes(tradePrice.rest, 1) IN IF ~tradePriceFractionIndicator.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionIndicator.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET filler1 == ReadBytes(openInterest.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(filler1.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    Ok([ exchangeId                  |-> exchangeId.value,
         instrumentDescription       |-> instrumentDescription.value,
         volume                      |-> volume.value,
         tradePrice                  |-> tradePrice.value,
         tradePriceFractionIndicator |-> tradePriceFractionIndicator.value,
         filler6                     |-> filler6.value,
         timestamp                   |-> timestamp.value,
         openInterest                |-> openInterest.value,
         filler1                     |-> filler1.value,
         priceIndicatorMarker        |-> priceIndicatorMarker.value ], priceIndicatorMarker.rest)

ZeroOptionTradeCancellationMessage ==
    [ exchangeId                  |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription       |-> ZeroInstrumentDescription5,
      volume                      |-> [i \in 1 .. 8 |-> 0],
      tradePrice                  |-> [i \in 1 .. 6 |-> 0],
      tradePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      filler6                     |-> [i \in 1 .. 6 |-> 0],
      timestamp                   |-> [i \in 1 .. 6 |-> 0],
      openInterest                |-> [i \in 1 .. 7 |-> 0],
      filler1                     |-> [i \in 1 .. 1 |-> 0],
      priceIndicatorMarker        |-> [i \in 1 .. 1 |-> 0] ]

(* Option Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeCancellationMessage ==
    { ZeroOptionTradeCancellationMessage }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription5 }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.tradePrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.tradePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Order Trade Cancellation Message: 60 bytes                      *)
(***************************************************************************)

ComplexOrderTradeCancellationMessage ==
    [ exchangeId                   : Sample(1),
      complexOrderInstrumentSymbol : Sample(30),
      volume                       : Sample(8),
      tradePriceSign               : Sample(1),
      tradePrice                   : Sample(6),
      tradePriceFractionIndicator  : Sample(1),
      filler6                      : Sample(6),
      timestamp                    : Sample(6),
      priceIndicatorMarker         : Sample(1) ]

EncodeComplexOrderTradeCancellationMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.volume
        \o message.tradePriceSign
        \o message.tradePrice
        \o message.tradePriceFractionIndicator
        \o message.filler6
        \o message.timestamp
        \o message.priceIndicatorMarker

DecodeComplexOrderTradeCancellationMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET volume == ReadBytes(complexOrderInstrumentSymbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceSign == ReadBytes(volume.rest, 1) IN IF ~tradePriceSign.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradePriceSign.rest, 6) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradePriceFractionIndicator == ReadBytes(tradePrice.rest, 1) IN IF ~tradePriceFractionIndicator.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionIndicator.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    Ok([ exchangeId                   |-> exchangeId.value,
         complexOrderInstrumentSymbol |-> complexOrderInstrumentSymbol.value,
         volume                       |-> volume.value,
         tradePriceSign               |-> tradePriceSign.value,
         tradePrice                   |-> tradePrice.value,
         tradePriceFractionIndicator  |-> tradePriceFractionIndicator.value,
         filler6                      |-> filler6.value,
         timestamp                    |-> timestamp.value,
         priceIndicatorMarker         |-> priceIndicatorMarker.value ], priceIndicatorMarker.rest)

ZeroComplexOrderTradeCancellationMessage ==
    [ exchangeId                   |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol |-> [i \in 1 .. 30 |-> 0],
      volume                       |-> [i \in 1 .. 8 |-> 0],
      tradePriceSign               |-> [i \in 1 .. 1 |-> 0],
      tradePrice                   |-> [i \in 1 .. 6 |-> 0],
      tradePriceFractionIndicator  |-> [i \in 1 .. 1 |-> 0],
      filler6                      |-> [i \in 1 .. 6 |-> 0],
      timestamp                    |-> [i \in 1 .. 6 |-> 0],
      priceIndicatorMarker         |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Order Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderTradeCancellationMessage ==
    { ZeroComplexOrderTradeCancellationMessage }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.tradePriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.tradePrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.tradePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription6 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription6(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription6(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription6 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription6 ==
    { ZeroInstrumentDescription6 }
        \cup { [ZeroInstrumentDescription6 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription6 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription6 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription6 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription6 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription6 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription6 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Market Flow Indicator: 2 bytes                                          *)
(***************************************************************************)

MarketFlowIndicator ==
    [ typeOfInstrument : Sample(1),
      typeOfUnderlying : Sample(1) ]

EncodeMarketFlowIndicator(message) ==
    message.typeOfInstrument
        \o message.typeOfUnderlying

DecodeMarketFlowIndicator(bytes) ==
    LET typeOfInstrument == ReadBytes(bytes, 1) IN IF ~typeOfInstrument.ok THEN Fail ELSE
    LET typeOfUnderlying == ReadBytes(typeOfInstrument.rest, 1) IN IF ~typeOfUnderlying.ok THEN Fail ELSE
    Ok([ typeOfInstrument |-> typeOfInstrument.value,
         typeOfUnderlying |-> typeOfUnderlying.value ], typeOfUnderlying.rest)

ZeroMarketFlowIndicator ==
    [ typeOfInstrument |-> [i \in 1 .. 1 |-> 0],
      typeOfUnderlying |-> [i \in 1 .. 1 |-> 0] ]

(* Market Flow Indicator at zero, then each field in turn at the values it is checked at *)
CheckedMarketFlowIndicator ==
    { ZeroMarketFlowIndicator }
        \cup { [ZeroMarketFlowIndicator EXCEPT !.typeOfInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMarketFlowIndicator EXCEPT !.typeOfUnderlying = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Marker: 2 bytes                                                  *)
(***************************************************************************)

OptionMarker ==
    [ typeOfMarket  : Sample(1),
      typeOfOptions : Sample(1) ]

EncodeOptionMarker(message) ==
    message.typeOfMarket
        \o message.typeOfOptions

DecodeOptionMarker(bytes) ==
    LET typeOfMarket == ReadBytes(bytes, 1) IN IF ~typeOfMarket.ok THEN Fail ELSE
    LET typeOfOptions == ReadBytes(typeOfMarket.rest, 1) IN IF ~typeOfOptions.ok THEN Fail ELSE
    Ok([ typeOfMarket  |-> typeOfMarket.value,
         typeOfOptions |-> typeOfOptions.value ], typeOfOptions.rest)

ZeroOptionMarker ==
    [ typeOfMarket  |-> [i \in 1 .. 1 |-> 0],
      typeOfOptions |-> [i \in 1 .. 1 |-> 0] ]

(* Option Marker at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarker ==
    { ZeroOptionMarker }
        \cup { [ZeroOptionMarker EXCEPT !.typeOfMarket = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarker EXCEPT !.typeOfOptions = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Instrument Keys Message: 108 bytes                               *)
(***************************************************************************)

OptionInstrumentKeysMessage ==
    [ exchangeId                             : Sample(1),
      instrumentDescription                  : InstrumentDescription6,
      strikePriceCurrency                    : Sample(3),
      maximumNumberOfContractsPerOrder       : Sample(6),
      minimumNumberOfContractsPerOrder       : Sample(6),
      maximumThresholdPrice                  : Sample(6),
      maximumThresholdPriceFractionIndicator : Sample(1),
      minimumThresholdPrice                  : Sample(6),
      minimumThresholdPriceFractionIndicator : Sample(1),
      tickIncrement                          : Sample(6),
      tickIncrementFractionIndicator         : Sample(1),
      optionType                             : Sample(1),
      marketFlowIndicator                    : MarketFlowIndicator,
      groupInstrument                        : Sample(2),
      instrument                             : Sample(4),
      instrumentExternalCode                 : Sample(30),
      optionMarker                           : OptionMarker,
      underlyingSymbolRoot                   : Sample(10) ]

EncodeOptionInstrumentKeysMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription6(message.instrumentDescription)
        \o message.strikePriceCurrency
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPrice
        \o message.maximumThresholdPriceFractionIndicator
        \o message.minimumThresholdPrice
        \o message.minimumThresholdPriceFractionIndicator
        \o message.tickIncrement
        \o message.tickIncrementFractionIndicator
        \o message.optionType
        \o EncodeMarketFlowIndicator(message.marketFlowIndicator)
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o EncodeOptionMarker(message.optionMarker)
        \o message.underlyingSymbolRoot

DecodeOptionInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription6(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET strikePriceCurrency == ReadBytes(instrumentDescription.rest, 3) IN IF ~strikePriceCurrency.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(strikePriceCurrency.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPrice == ReadBytes(minimumNumberOfContractsPerOrder.rest, 6) IN IF ~maximumThresholdPrice.ok THEN Fail ELSE
    LET maximumThresholdPriceFractionIndicator == ReadBytes(maximumThresholdPrice.rest, 1) IN IF ~maximumThresholdPriceFractionIndicator.ok THEN Fail ELSE
    LET minimumThresholdPrice == ReadBytes(maximumThresholdPriceFractionIndicator.rest, 6) IN IF ~minimumThresholdPrice.ok THEN Fail ELSE
    LET minimumThresholdPriceFractionIndicator == ReadBytes(minimumThresholdPrice.rest, 1) IN IF ~minimumThresholdPriceFractionIndicator.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceFractionIndicator.rest, 6) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET tickIncrementFractionIndicator == ReadBytes(tickIncrement.rest, 1) IN IF ~tickIncrementFractionIndicator.ok THEN Fail ELSE
    LET optionType == ReadBytes(tickIncrementFractionIndicator.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET marketFlowIndicator == DecodeMarketFlowIndicator(optionType.rest) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET optionMarker == DecodeOptionMarker(instrumentExternalCode.rest) IN IF ~optionMarker.ok THEN Fail ELSE
    LET underlyingSymbolRoot == ReadBytes(optionMarker.rest, 10) IN IF ~underlyingSymbolRoot.ok THEN Fail ELSE
    Ok([ exchangeId                             |-> exchangeId.value,
         instrumentDescription                  |-> instrumentDescription.value,
         strikePriceCurrency                    |-> strikePriceCurrency.value,
         maximumNumberOfContractsPerOrder       |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder       |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPrice                  |-> maximumThresholdPrice.value,
         maximumThresholdPriceFractionIndicator |-> maximumThresholdPriceFractionIndicator.value,
         minimumThresholdPrice                  |-> minimumThresholdPrice.value,
         minimumThresholdPriceFractionIndicator |-> minimumThresholdPriceFractionIndicator.value,
         tickIncrement                          |-> tickIncrement.value,
         tickIncrementFractionIndicator         |-> tickIncrementFractionIndicator.value,
         optionType                             |-> optionType.value,
         marketFlowIndicator                    |-> marketFlowIndicator.value,
         groupInstrument                        |-> groupInstrument.value,
         instrument                             |-> instrument.value,
         instrumentExternalCode                 |-> instrumentExternalCode.value,
         optionMarker                           |-> optionMarker.value,
         underlyingSymbolRoot                   |-> underlyingSymbolRoot.value ], underlyingSymbolRoot.rest)

ZeroOptionInstrumentKeysMessage ==
    [ exchangeId                             |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription                  |-> ZeroInstrumentDescription6,
      strikePriceCurrency                    |-> [i \in 1 .. 3 |-> 0],
      maximumNumberOfContractsPerOrder       |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder       |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPrice                  |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      minimumThresholdPrice                  |-> [i \in 1 .. 6 |-> 0],
      minimumThresholdPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      tickIncrement                          |-> [i \in 1 .. 6 |-> 0],
      tickIncrementFractionIndicator         |-> [i \in 1 .. 1 |-> 0],
      optionType                             |-> [i \in 1 .. 1 |-> 0],
      marketFlowIndicator                    |-> ZeroMarketFlowIndicator,
      groupInstrument                        |-> [i \in 1 .. 2 |-> 0],
      instrument                             |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode                 |-> [i \in 1 .. 30 |-> 0],
      optionMarker                           |-> ZeroOptionMarker,
      underlyingSymbolRoot                   |-> [i \in 1 .. 10 |-> 0] ]

(* Option Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionInstrumentKeysMessage ==
    { ZeroOptionInstrumentKeysMessage }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription6 }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.strikePriceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.maximumThresholdPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.maximumThresholdPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.minimumThresholdPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.minimumThresholdPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.tickIncrementFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in CheckedMarketFlowIndicator }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.optionMarker = one] : one \in CheckedOptionMarker }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.underlyingSymbolRoot = one] : one \in Sample(10) }

(***************************************************************************)
(* Instrument Leg: 39 bytes                                                *)
(***************************************************************************)

InstrumentLeg ==
    [ legRatioSign : Sample(1),
      legRatio     : Sample(8),
      legSymbol    : Sample(30) ]

EncodeInstrumentLeg(message) ==
    message.legRatioSign
        \o message.legRatio
        \o message.legSymbol

DecodeInstrumentLeg(bytes) ==
    LET legRatioSign == ReadBytes(bytes, 1) IN IF ~legRatioSign.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legRatioSign.rest, 8) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legRatio.rest, 30) IN IF ~legSymbol.ok THEN Fail ELSE
    Ok([ legRatioSign |-> legRatioSign.value,
         legRatio     |-> legRatio.value,
         legSymbol    |-> legSymbol.value ], legSymbol.rest)

ZeroInstrumentLeg ==
    [ legRatioSign |-> [i \in 1 .. 1 |-> 0],
      legRatio     |-> [i \in 1 .. 8 |-> 0],
      legSymbol    |-> [i \in 1 .. 30 |-> 0] ]

(* Instrument Leg at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentLeg ==
    { ZeroInstrumentLeg }
        \cup { [ZeroInstrumentLeg EXCEPT !.legRatioSign = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentLeg EXCEPT !.legRatio = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentLeg EXCEPT !.legSymbol = one] : one \in Sample(30) }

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
(* Complex Order Instrument Keys Message                                   *)
(***************************************************************************)

ComplexOrderInstrumentKeysMessage ==
    [ exchangeId                         : Sample(1),
      complexOrderInstrumentSymbol       : Sample(30),
      expiryYear                         : Sample(2),
      deliveryMonth                      : Sample(1),
      expiryDay                          : Sample(2),
      maxNumberOfContractsPerOrder       : Sample(6),
      minNumberOfContractsPerOrder       : Sample(6),
      maxThresholdPriceSign              : Sample(1),
      maxThresholdPrice                  : Sample(6),
      maxThresholdPriceFractionIndicator : Sample(1),
      minThresholdPriceSign              : Sample(1),
      minThresholdPrice                  : Sample(6),
      minThresholdPriceFractionIndicator : Sample(1),
      tickIncrement                      : Sample(6),
      tickIncrementFractionIndicator     : Sample(1),
      filler2                            : Sample(2),
      group                              : Sample(2),
      instrument                         : Sample(4),
      instrumentExternalCode             : Sample(30),
      complexOrderInstrumentAllowImplied : Sample(1),
      instrumentLeg                      : SampleLists(OneInstrumentLeg) ]

EncodeComplexOrderInstrumentKeysMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.expiryYear
        \o message.deliveryMonth
        \o message.expiryDay
        \o message.maxNumberOfContractsPerOrder
        \o message.minNumberOfContractsPerOrder
        \o message.maxThresholdPriceSign
        \o message.maxThresholdPrice
        \o message.maxThresholdPriceFractionIndicator
        \o message.minThresholdPriceSign
        \o message.minThresholdPrice
        \o message.minThresholdPriceFractionIndicator
        \o message.tickIncrement
        \o message.tickIncrementFractionIndicator
        \o message.filler2
        \o message.group
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.complexOrderInstrumentAllowImplied
        \o EncodeDigits(Len(message.instrumentLeg), 2)
        \o EncodeInstrumentLegList(message.instrumentLeg)

DecodeComplexOrderInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(complexOrderInstrumentSymbol.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(expiryYear.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(deliveryMonth.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET maxNumberOfContractsPerOrder == ReadBytes(expiryDay.rest, 6) IN IF ~maxNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minNumberOfContractsPerOrder == ReadBytes(maxNumberOfContractsPerOrder.rest, 6) IN IF ~minNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maxThresholdPriceSign == ReadBytes(minNumberOfContractsPerOrder.rest, 1) IN IF ~maxThresholdPriceSign.ok THEN Fail ELSE
    LET maxThresholdPrice == ReadBytes(maxThresholdPriceSign.rest, 6) IN IF ~maxThresholdPrice.ok THEN Fail ELSE
    LET maxThresholdPriceFractionIndicator == ReadBytes(maxThresholdPrice.rest, 1) IN IF ~maxThresholdPriceFractionIndicator.ok THEN Fail ELSE
    LET minThresholdPriceSign == ReadBytes(maxThresholdPriceFractionIndicator.rest, 1) IN IF ~minThresholdPriceSign.ok THEN Fail ELSE
    LET minThresholdPrice == ReadBytes(minThresholdPriceSign.rest, 6) IN IF ~minThresholdPrice.ok THEN Fail ELSE
    LET minThresholdPriceFractionIndicator == ReadBytes(minThresholdPrice.rest, 1) IN IF ~minThresholdPriceFractionIndicator.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minThresholdPriceFractionIndicator.rest, 6) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET tickIncrementFractionIndicator == ReadBytes(tickIncrement.rest, 1) IN IF ~tickIncrementFractionIndicator.ok THEN Fail ELSE
    LET filler2 == ReadBytes(tickIncrementFractionIndicator.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET group == ReadBytes(filler2.rest, 2) IN IF ~group.ok THEN Fail ELSE
    LET instrument == ReadBytes(group.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET complexOrderInstrumentAllowImplied == ReadBytes(instrumentExternalCode.rest, 1) IN IF ~complexOrderInstrumentAllowImplied.ok THEN Fail ELSE
    LET numberOfLegs == ReadDigits(complexOrderInstrumentAllowImplied.rest, 2) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET instrumentLeg == ReadInstrumentLegList(numberOfLegs.rest, numberOfLegs.value) IN IF ~instrumentLeg.ok THEN Fail ELSE
    Ok([ exchangeId                         |-> exchangeId.value,
         complexOrderInstrumentSymbol       |-> complexOrderInstrumentSymbol.value,
         expiryYear                         |-> expiryYear.value,
         deliveryMonth                      |-> deliveryMonth.value,
         expiryDay                          |-> expiryDay.value,
         maxNumberOfContractsPerOrder       |-> maxNumberOfContractsPerOrder.value,
         minNumberOfContractsPerOrder       |-> minNumberOfContractsPerOrder.value,
         maxThresholdPriceSign              |-> maxThresholdPriceSign.value,
         maxThresholdPrice                  |-> maxThresholdPrice.value,
         maxThresholdPriceFractionIndicator |-> maxThresholdPriceFractionIndicator.value,
         minThresholdPriceSign              |-> minThresholdPriceSign.value,
         minThresholdPrice                  |-> minThresholdPrice.value,
         minThresholdPriceFractionIndicator |-> minThresholdPriceFractionIndicator.value,
         tickIncrement                      |-> tickIncrement.value,
         tickIncrementFractionIndicator     |-> tickIncrementFractionIndicator.value,
         filler2                            |-> filler2.value,
         group                              |-> group.value,
         instrument                         |-> instrument.value,
         instrumentExternalCode             |-> instrumentExternalCode.value,
         complexOrderInstrumentAllowImplied |-> complexOrderInstrumentAllowImplied.value,
         instrumentLeg                      |-> instrumentLeg.value ], instrumentLeg.rest)

ZeroComplexOrderInstrumentKeysMessage ==
    [ exchangeId                         |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol       |-> [i \in 1 .. 30 |-> 0],
      expiryYear                         |-> [i \in 1 .. 2 |-> 0],
      deliveryMonth                      |-> [i \in 1 .. 1 |-> 0],
      expiryDay                          |-> [i \in 1 .. 2 |-> 0],
      maxNumberOfContractsPerOrder       |-> [i \in 1 .. 6 |-> 0],
      minNumberOfContractsPerOrder       |-> [i \in 1 .. 6 |-> 0],
      maxThresholdPriceSign              |-> [i \in 1 .. 1 |-> 0],
      maxThresholdPrice                  |-> [i \in 1 .. 6 |-> 0],
      maxThresholdPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      minThresholdPriceSign              |-> [i \in 1 .. 1 |-> 0],
      minThresholdPrice                  |-> [i \in 1 .. 6 |-> 0],
      minThresholdPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      tickIncrement                      |-> [i \in 1 .. 6 |-> 0],
      tickIncrementFractionIndicator     |-> [i \in 1 .. 1 |-> 0],
      filler2                            |-> [i \in 1 .. 2 |-> 0],
      group                              |-> [i \in 1 .. 2 |-> 0],
      instrument                         |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode             |-> [i \in 1 .. 30 |-> 0],
      complexOrderInstrumentAllowImplied |-> [i \in 1 .. 1 |-> 0],
      instrumentLeg                      |-> << >> ]

(* Complex Order Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderInstrumentKeysMessage ==
    { ZeroComplexOrderInstrumentKeysMessage }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.maxNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.minNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.maxThresholdPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.maxThresholdPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.maxThresholdPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.minThresholdPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.minThresholdPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.minThresholdPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.tickIncrementFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.group = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.complexOrderInstrumentAllowImplied = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInstrumentKeysMessage EXCEPT !.instrumentLeg = one] : one \in SampleLists(OneInstrumentLeg) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription7 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription7(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription7(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription7 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription7 ==
    { ZeroInstrumentDescription7 }
        \cup { [ZeroInstrumentDescription7 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription7 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription7 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription7 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription7 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription7 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription7 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Marker: 2 bytes                                                  *)
(***************************************************************************)

OptionMarker2 ==
    [ typeOfMarket  : Sample(1),
      typeOfOptions : Sample(1) ]

EncodeOptionMarker2(message) ==
    message.typeOfMarket
        \o message.typeOfOptions

DecodeOptionMarker2(bytes) ==
    LET typeOfMarket == ReadBytes(bytes, 1) IN IF ~typeOfMarket.ok THEN Fail ELSE
    LET typeOfOptions == ReadBytes(typeOfMarket.rest, 1) IN IF ~typeOfOptions.ok THEN Fail ELSE
    Ok([ typeOfMarket  |-> typeOfMarket.value,
         typeOfOptions |-> typeOfOptions.value ], typeOfOptions.rest)

ZeroOptionMarker2 ==
    [ typeOfMarket  |-> [i \in 1 .. 1 |-> 0],
      typeOfOptions |-> [i \in 1 .. 1 |-> 0] ]

(* Option Marker at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarker2 ==
    { ZeroOptionMarker2 }
        \cup { [ZeroOptionMarker2 EXCEPT !.typeOfMarket = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarker2 EXCEPT !.typeOfOptions = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Summary Message: 116 bytes                                       *)
(***************************************************************************)

OptionSummaryMessage ==
    [ exchangeId                      : Sample(1),
      instrumentDescription           : InstrumentDescription7,
      bidPrice                        : Sample(6),
      bidPriceFractionIndicator       : Sample(1),
      bidSize                         : Sample(5),
      askPrice                        : Sample(6),
      askPriceFractionIndicator       : Sample(1),
      askSize                         : Sample(5),
      lastPrice                       : Sample(6),
      lastPriceFractionIndicator      : Sample(1),
      openInterest                    : Sample(7),
      tick                            : Sample(1),
      volume                          : Sample(8),
      netChangeSign                   : Sample(1),
      netChange                       : Sample(6),
      netChangeFractionIndicator      : Sample(1),
      openPrice                       : Sample(6),
      openPriceFractionIndicator      : Sample(1),
      highPrice                       : Sample(6),
      highPriceFractionIndicator      : Sample(1),
      lowPrice                        : Sample(6),
      lowPriceFractionIndicator       : Sample(1),
      optionMarker                    : OptionMarker2,
      underlyingSymbol                : Sample(10),
      referencePrice                  : Sample(6),
      referencePriceFractionIndicator : Sample(1) ]

EncodeOptionSummaryMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription7(message.instrumentDescription)
        \o message.bidPrice
        \o message.bidPriceFractionIndicator
        \o message.bidSize
        \o message.askPrice
        \o message.askPriceFractionIndicator
        \o message.askSize
        \o message.lastPrice
        \o message.lastPriceFractionIndicator
        \o message.openInterest
        \o message.tick
        \o message.volume
        \o message.netChangeSign
        \o message.netChange
        \o message.netChangeFractionIndicator
        \o message.openPrice
        \o message.openPriceFractionIndicator
        \o message.highPrice
        \o message.highPriceFractionIndicator
        \o message.lowPrice
        \o message.lowPriceFractionIndicator
        \o EncodeOptionMarker2(message.optionMarker)
        \o message.underlyingSymbol
        \o message.referencePrice
        \o message.referencePriceFractionIndicator

DecodeOptionSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription7(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(instrumentDescription.rest, 6) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidPriceFractionIndicator == ReadBytes(bidPrice.rest, 1) IN IF ~bidPriceFractionIndicator.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceFractionIndicator.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidSize.rest, 6) IN IF ~askPrice.ok THEN Fail ELSE
    LET askPriceFractionIndicator == ReadBytes(askPrice.rest, 1) IN IF ~askPriceFractionIndicator.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFractionIndicator.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPrice == ReadBytes(askSize.rest, 6) IN IF ~lastPrice.ok THEN Fail ELSE
    LET lastPriceFractionIndicator == ReadBytes(lastPrice.rest, 1) IN IF ~lastPriceFractionIndicator.ok THEN Fail ELSE
    LET openInterest == ReadBytes(lastPriceFractionIndicator.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET tick == ReadBytes(openInterest.rest, 1) IN IF ~tick.ok THEN Fail ELSE
    LET volume == ReadBytes(tick.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(volume.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChange == ReadBytes(netChangeSign.rest, 6) IN IF ~netChange.ok THEN Fail ELSE
    LET netChangeFractionIndicator == ReadBytes(netChange.rest, 1) IN IF ~netChangeFractionIndicator.ok THEN Fail ELSE
    LET openPrice == ReadBytes(netChangeFractionIndicator.rest, 6) IN IF ~openPrice.ok THEN Fail ELSE
    LET openPriceFractionIndicator == ReadBytes(openPrice.rest, 1) IN IF ~openPriceFractionIndicator.ok THEN Fail ELSE
    LET highPrice == ReadBytes(openPriceFractionIndicator.rest, 6) IN IF ~highPrice.ok THEN Fail ELSE
    LET highPriceFractionIndicator == ReadBytes(highPrice.rest, 1) IN IF ~highPriceFractionIndicator.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPriceFractionIndicator.rest, 6) IN IF ~lowPrice.ok THEN Fail ELSE
    LET lowPriceFractionIndicator == ReadBytes(lowPrice.rest, 1) IN IF ~lowPriceFractionIndicator.ok THEN Fail ELSE
    LET optionMarker == DecodeOptionMarker2(lowPriceFractionIndicator.rest) IN IF ~optionMarker.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(optionMarker.rest, 10) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(underlyingSymbol.rest, 6) IN IF ~referencePrice.ok THEN Fail ELSE
    LET referencePriceFractionIndicator == ReadBytes(referencePrice.rest, 1) IN IF ~referencePriceFractionIndicator.ok THEN Fail ELSE
    Ok([ exchangeId                      |-> exchangeId.value,
         instrumentDescription           |-> instrumentDescription.value,
         bidPrice                        |-> bidPrice.value,
         bidPriceFractionIndicator       |-> bidPriceFractionIndicator.value,
         bidSize                         |-> bidSize.value,
         askPrice                        |-> askPrice.value,
         askPriceFractionIndicator       |-> askPriceFractionIndicator.value,
         askSize                         |-> askSize.value,
         lastPrice                       |-> lastPrice.value,
         lastPriceFractionIndicator      |-> lastPriceFractionIndicator.value,
         openInterest                    |-> openInterest.value,
         tick                            |-> tick.value,
         volume                          |-> volume.value,
         netChangeSign                   |-> netChangeSign.value,
         netChange                       |-> netChange.value,
         netChangeFractionIndicator      |-> netChangeFractionIndicator.value,
         openPrice                       |-> openPrice.value,
         openPriceFractionIndicator      |-> openPriceFractionIndicator.value,
         highPrice                       |-> highPrice.value,
         highPriceFractionIndicator      |-> highPriceFractionIndicator.value,
         lowPrice                        |-> lowPrice.value,
         lowPriceFractionIndicator       |-> lowPriceFractionIndicator.value,
         optionMarker                    |-> optionMarker.value,
         underlyingSymbol                |-> underlyingSymbol.value,
         referencePrice                  |-> referencePrice.value,
         referencePriceFractionIndicator |-> referencePriceFractionIndicator.value ], referencePriceFractionIndicator.rest)

ZeroOptionSummaryMessage ==
    [ exchangeId                      |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription           |-> ZeroInstrumentDescription7,
      bidPrice                        |-> [i \in 1 .. 6 |-> 0],
      bidPriceFractionIndicator       |-> [i \in 1 .. 1 |-> 0],
      bidSize                         |-> [i \in 1 .. 5 |-> 0],
      askPrice                        |-> [i \in 1 .. 6 |-> 0],
      askPriceFractionIndicator       |-> [i \in 1 .. 1 |-> 0],
      askSize                         |-> [i \in 1 .. 5 |-> 0],
      lastPrice                       |-> [i \in 1 .. 6 |-> 0],
      lastPriceFractionIndicator      |-> [i \in 1 .. 1 |-> 0],
      openInterest                    |-> [i \in 1 .. 7 |-> 0],
      tick                            |-> [i \in 1 .. 1 |-> 0],
      volume                          |-> [i \in 1 .. 8 |-> 0],
      netChangeSign                   |-> [i \in 1 .. 1 |-> 0],
      netChange                       |-> [i \in 1 .. 6 |-> 0],
      netChangeFractionIndicator      |-> [i \in 1 .. 1 |-> 0],
      openPrice                       |-> [i \in 1 .. 6 |-> 0],
      openPriceFractionIndicator      |-> [i \in 1 .. 1 |-> 0],
      highPrice                       |-> [i \in 1 .. 6 |-> 0],
      highPriceFractionIndicator      |-> [i \in 1 .. 1 |-> 0],
      lowPrice                        |-> [i \in 1 .. 6 |-> 0],
      lowPriceFractionIndicator       |-> [i \in 1 .. 1 |-> 0],
      optionMarker                    |-> ZeroOptionMarker2,
      underlyingSymbol                |-> [i \in 1 .. 10 |-> 0],
      referencePrice                  |-> [i \in 1 .. 6 |-> 0],
      referencePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Option Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionSummaryMessage ==
    { ZeroOptionSummaryMessage }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription7 }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.bidPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.bidPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.askPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.askPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lastPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lastPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.tick = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.netChange = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.netChangeFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.highPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.highPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lowPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lowPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.optionMarker = one] : one \in CheckedOptionMarker2 }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(10) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.referencePrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.referencePriceFractionIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Order Summary Message: 105 bytes                                *)
(***************************************************************************)

ComplexOrderSummaryMessage ==
    [ exchangeId                   : Sample(1),
      complexOrderInstrumentSymbol : Sample(30),
      bidPriceSign                 : Sample(1),
      bidPrice                     : Sample(6),
      bidPriceFractionIndicator    : Sample(1),
      bidSize                      : Sample(5),
      askPriceSign                 : Sample(1),
      askPrice                     : Sample(6),
      askPriceFractionIndicator    : Sample(1),
      askSize                      : Sample(5),
      lastPriceSign                : Sample(1),
      lastPrice                    : Sample(6),
      lastPriceFractionIndicator   : Sample(1),
      openPriceSign                : Sample(1),
      openPrice                    : Sample(6),
      openPriceFractionIndicator   : Sample(1),
      highPriceSign                : Sample(1),
      highPrice                    : Sample(6),
      highPriceFractionIndicator   : Sample(1),
      lowPriceSign                 : Sample(1),
      lowPrice                     : Sample(6),
      lowPriceFractionIndicator    : Sample(1),
      netChangeSign                : Sample(1),
      netChange                    : Sample(6),
      netChangeFractionIndicator   : Sample(1),
      volume                       : Sample(8) ]

EncodeComplexOrderSummaryMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.bidPriceSign
        \o message.bidPrice
        \o message.bidPriceFractionIndicator
        \o message.bidSize
        \o message.askPriceSign
        \o message.askPrice
        \o message.askPriceFractionIndicator
        \o message.askSize
        \o message.lastPriceSign
        \o message.lastPrice
        \o message.lastPriceFractionIndicator
        \o message.openPriceSign
        \o message.openPrice
        \o message.openPriceFractionIndicator
        \o message.highPriceSign
        \o message.highPrice
        \o message.highPriceFractionIndicator
        \o message.lowPriceSign
        \o message.lowPrice
        \o message.lowPriceFractionIndicator
        \o message.netChangeSign
        \o message.netChange
        \o message.netChangeFractionIndicator
        \o message.volume

DecodeComplexOrderSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(complexOrderInstrumentSymbol.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(bidPriceSign.rest, 6) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidPriceFractionIndicator == ReadBytes(bidPrice.rest, 1) IN IF ~bidPriceFractionIndicator.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceFractionIndicator.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(bidSize.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPrice == ReadBytes(askPriceSign.rest, 6) IN IF ~askPrice.ok THEN Fail ELSE
    LET askPriceFractionIndicator == ReadBytes(askPrice.rest, 1) IN IF ~askPriceFractionIndicator.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFractionIndicator.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceSign == ReadBytes(askSize.rest, 1) IN IF ~lastPriceSign.ok THEN Fail ELSE
    LET lastPrice == ReadBytes(lastPriceSign.rest, 6) IN IF ~lastPrice.ok THEN Fail ELSE
    LET lastPriceFractionIndicator == ReadBytes(lastPrice.rest, 1) IN IF ~lastPriceFractionIndicator.ok THEN Fail ELSE
    LET openPriceSign == ReadBytes(lastPriceFractionIndicator.rest, 1) IN IF ~openPriceSign.ok THEN Fail ELSE
    LET openPrice == ReadBytes(openPriceSign.rest, 6) IN IF ~openPrice.ok THEN Fail ELSE
    LET openPriceFractionIndicator == ReadBytes(openPrice.rest, 1) IN IF ~openPriceFractionIndicator.ok THEN Fail ELSE
    LET highPriceSign == ReadBytes(openPriceFractionIndicator.rest, 1) IN IF ~highPriceSign.ok THEN Fail ELSE
    LET highPrice == ReadBytes(highPriceSign.rest, 6) IN IF ~highPrice.ok THEN Fail ELSE
    LET highPriceFractionIndicator == ReadBytes(highPrice.rest, 1) IN IF ~highPriceFractionIndicator.ok THEN Fail ELSE
    LET lowPriceSign == ReadBytes(highPriceFractionIndicator.rest, 1) IN IF ~lowPriceSign.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(lowPriceSign.rest, 6) IN IF ~lowPrice.ok THEN Fail ELSE
    LET lowPriceFractionIndicator == ReadBytes(lowPrice.rest, 1) IN IF ~lowPriceFractionIndicator.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(lowPriceFractionIndicator.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChange == ReadBytes(netChangeSign.rest, 6) IN IF ~netChange.ok THEN Fail ELSE
    LET netChangeFractionIndicator == ReadBytes(netChange.rest, 1) IN IF ~netChangeFractionIndicator.ok THEN Fail ELSE
    LET volume == ReadBytes(netChangeFractionIndicator.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    Ok([ exchangeId                   |-> exchangeId.value,
         complexOrderInstrumentSymbol |-> complexOrderInstrumentSymbol.value,
         bidPriceSign                 |-> bidPriceSign.value,
         bidPrice                     |-> bidPrice.value,
         bidPriceFractionIndicator    |-> bidPriceFractionIndicator.value,
         bidSize                      |-> bidSize.value,
         askPriceSign                 |-> askPriceSign.value,
         askPrice                     |-> askPrice.value,
         askPriceFractionIndicator    |-> askPriceFractionIndicator.value,
         askSize                      |-> askSize.value,
         lastPriceSign                |-> lastPriceSign.value,
         lastPrice                    |-> lastPrice.value,
         lastPriceFractionIndicator   |-> lastPriceFractionIndicator.value,
         openPriceSign                |-> openPriceSign.value,
         openPrice                    |-> openPrice.value,
         openPriceFractionIndicator   |-> openPriceFractionIndicator.value,
         highPriceSign                |-> highPriceSign.value,
         highPrice                    |-> highPrice.value,
         highPriceFractionIndicator   |-> highPriceFractionIndicator.value,
         lowPriceSign                 |-> lowPriceSign.value,
         lowPrice                     |-> lowPrice.value,
         lowPriceFractionIndicator    |-> lowPriceFractionIndicator.value,
         netChangeSign                |-> netChangeSign.value,
         netChange                    |-> netChange.value,
         netChangeFractionIndicator   |-> netChangeFractionIndicator.value,
         volume                       |-> volume.value ], volume.rest)

ZeroComplexOrderSummaryMessage ==
    [ exchangeId                   |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol |-> [i \in 1 .. 30 |-> 0],
      bidPriceSign                 |-> [i \in 1 .. 1 |-> 0],
      bidPrice                     |-> [i \in 1 .. 6 |-> 0],
      bidPriceFractionIndicator    |-> [i \in 1 .. 1 |-> 0],
      bidSize                      |-> [i \in 1 .. 5 |-> 0],
      askPriceSign                 |-> [i \in 1 .. 1 |-> 0],
      askPrice                     |-> [i \in 1 .. 6 |-> 0],
      askPriceFractionIndicator    |-> [i \in 1 .. 1 |-> 0],
      askSize                      |-> [i \in 1 .. 5 |-> 0],
      lastPriceSign                |-> [i \in 1 .. 1 |-> 0],
      lastPrice                    |-> [i \in 1 .. 6 |-> 0],
      lastPriceFractionIndicator   |-> [i \in 1 .. 1 |-> 0],
      openPriceSign                |-> [i \in 1 .. 1 |-> 0],
      openPrice                    |-> [i \in 1 .. 6 |-> 0],
      openPriceFractionIndicator   |-> [i \in 1 .. 1 |-> 0],
      highPriceSign                |-> [i \in 1 .. 1 |-> 0],
      highPrice                    |-> [i \in 1 .. 6 |-> 0],
      highPriceFractionIndicator   |-> [i \in 1 .. 1 |-> 0],
      lowPriceSign                 |-> [i \in 1 .. 1 |-> 0],
      lowPrice                     |-> [i \in 1 .. 6 |-> 0],
      lowPriceFractionIndicator    |-> [i \in 1 .. 1 |-> 0],
      netChangeSign                |-> [i \in 1 .. 1 |-> 0],
      netChange                    |-> [i \in 1 .. 6 |-> 0],
      netChangeFractionIndicator   |-> [i \in 1 .. 1 |-> 0],
      volume                       |-> [i \in 1 .. 8 |-> 0] ]

(* Complex Order Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderSummaryMessage ==
    { ZeroComplexOrderSummaryMessage }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.bidPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.bidPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.askPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.askPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.lastPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.lastPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.lastPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.openPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.openPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.openPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.highPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.highPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.highPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.lowPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.lowPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.lowPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.netChange = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.netChangeFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }

(***************************************************************************)
(* Beginning Of Options Summary Message: 1 bytes                           *)
(***************************************************************************)

BeginningOfOptionsSummaryMessage ==
    [ exchangeId : Sample(1) ]

EncodeBeginningOfOptionsSummaryMessage(message) ==
    message.exchangeId

DecodeBeginningOfOptionsSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfOptionsSummaryMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Options Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfOptionsSummaryMessage ==
    { ZeroBeginningOfOptionsSummaryMessage }
        \cup { [ZeroBeginningOfOptionsSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Beginning Of Complex Order Summary Message: 1 bytes                     *)
(***************************************************************************)

BeginningOfComplexOrderSummaryMessage ==
    [ exchangeId : Sample(1) ]

EncodeBeginningOfComplexOrderSummaryMessage(message) ==
    message.exchangeId

DecodeBeginningOfComplexOrderSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfComplexOrderSummaryMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Complex Order Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfComplexOrderSummaryMessage ==
    { ZeroBeginningOfComplexOrderSummaryMessage }
        \cup { [ZeroBeginningOfComplexOrderSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Group Opening Time Message: 14 bytes                                    *)
(***************************************************************************)

GroupOpeningTimeMessage ==
    [ exchangeId    : Sample(1),
      rootSymbol    : Sample(6),
      groupStatus   : Sample(1),
      scheduledTime : Sample(6) ]

EncodeGroupOpeningTimeMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.groupStatus
        \o message.scheduledTime

DecodeGroupOpeningTimeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET groupStatus == ReadBytes(rootSymbol.rest, 1) IN IF ~groupStatus.ok THEN Fail ELSE
    LET scheduledTime == ReadBytes(groupStatus.rest, 6) IN IF ~scheduledTime.ok THEN Fail ELSE
    Ok([ exchangeId    |-> exchangeId.value,
         rootSymbol    |-> rootSymbol.value,
         groupStatus   |-> groupStatus.value,
         scheduledTime |-> scheduledTime.value ], scheduledTime.rest)

ZeroGroupOpeningTimeMessage ==
    [ exchangeId    |-> [i \in 1 .. 1 |-> 0],
      rootSymbol    |-> [i \in 1 .. 6 |-> 0],
      groupStatus   |-> [i \in 1 .. 1 |-> 0],
      scheduledTime |-> [i \in 1 .. 6 |-> 0] ]

(* Group Opening Time Message at zero, then each field in turn at the values it is checked at *)
CheckedGroupOpeningTimeMessage ==
    { ZeroGroupOpeningTimeMessage }
        \cup { [ZeroGroupOpeningTimeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroGroupOpeningTimeMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroGroupOpeningTimeMessage EXCEPT !.groupStatus = one] : one \in Sample(1) }
        \cup { [ZeroGroupOpeningTimeMessage EXCEPT !.scheduledTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Group Status Message: 8 bytes                                           *)
(***************************************************************************)

GroupStatusMessage ==
    [ exchangeId  : Sample(1),
      rootSymbol  : Sample(6),
      groupStatus : Sample(1) ]

EncodeGroupStatusMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.groupStatus

DecodeGroupStatusMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET groupStatus == ReadBytes(rootSymbol.rest, 1) IN IF ~groupStatus.ok THEN Fail ELSE
    Ok([ exchangeId  |-> exchangeId.value,
         rootSymbol  |-> rootSymbol.value,
         groupStatus |-> groupStatus.value ], groupStatus.rest)

ZeroGroupStatusMessage ==
    [ exchangeId  |-> [i \in 1 .. 1 |-> 0],
      rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      groupStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Group Status Message at zero, then each field in turn at the values it is checked at *)
CheckedGroupStatusMessage ==
    { ZeroGroupStatusMessage }
        \cup { [ZeroGroupStatusMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroGroupStatusMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroGroupStatusMessage EXCEPT !.groupStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Order Group Status Message: 4 bytes                             *)
(***************************************************************************)

ComplexOrderGroupStatusMessage ==
    [ exchangeId                       : Sample(1),
      groupOfTheComplexOrderInstrument : Sample(2),
      groupStatus                      : Sample(1) ]

EncodeComplexOrderGroupStatusMessage(message) ==
    message.exchangeId
        \o message.groupOfTheComplexOrderInstrument
        \o message.groupStatus

DecodeComplexOrderGroupStatusMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET groupOfTheComplexOrderInstrument == ReadBytes(exchangeId.rest, 2) IN IF ~groupOfTheComplexOrderInstrument.ok THEN Fail ELSE
    LET groupStatus == ReadBytes(groupOfTheComplexOrderInstrument.rest, 1) IN IF ~groupStatus.ok THEN Fail ELSE
    Ok([ exchangeId                       |-> exchangeId.value,
         groupOfTheComplexOrderInstrument |-> groupOfTheComplexOrderInstrument.value,
         groupStatus                      |-> groupStatus.value ], groupStatus.rest)

ZeroComplexOrderGroupStatusMessage ==
    [ exchangeId                       |-> [i \in 1 .. 1 |-> 0],
      groupOfTheComplexOrderInstrument |-> [i \in 1 .. 2 |-> 0],
      groupStatus                      |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Order Group Status Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderGroupStatusMessage ==
    { ZeroComplexOrderGroupStatusMessage }
        \cup { [ZeroComplexOrderGroupStatusMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderGroupStatusMessage EXCEPT !.groupOfTheComplexOrderInstrument = one] : one \in Sample(2) }
        \cup { [ZeroComplexOrderGroupStatusMessage EXCEPT !.groupStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Bulletins Message: 82 bytes                                             *)
(***************************************************************************)

BulletinsMessage ==
    [ filler1          : Sample(1),
      bulletinType     : Sample(1),
      bulletinContents : Sample(79),
      continueMarker   : Sample(1) ]

EncodeBulletinsMessage(message) ==
    message.filler1
        \o message.bulletinType
        \o message.bulletinContents
        \o message.continueMarker

DecodeBulletinsMessage(bytes) ==
    LET filler1 == ReadBytes(bytes, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET bulletinType == ReadBytes(filler1.rest, 1) IN IF ~bulletinType.ok THEN Fail ELSE
    LET bulletinContents == ReadBytes(bulletinType.rest, 79) IN IF ~bulletinContents.ok THEN Fail ELSE
    LET continueMarker == ReadBytes(bulletinContents.rest, 1) IN IF ~continueMarker.ok THEN Fail ELSE
    Ok([ filler1          |-> filler1.value,
         bulletinType     |-> bulletinType.value,
         bulletinContents |-> bulletinContents.value,
         continueMarker   |-> continueMarker.value ], continueMarker.rest)

ZeroBulletinsMessage ==
    [ filler1          |-> [i \in 1 .. 1 |-> 0],
      bulletinType     |-> [i \in 1 .. 1 |-> 0],
      bulletinContents |-> [i \in 1 .. 79 |-> 0],
      continueMarker   |-> [i \in 1 .. 1 |-> 0] ]

(* Bulletins Message at zero, then each field in turn at the values it is checked at *)
CheckedBulletinsMessage ==
    { ZeroBulletinsMessage }
        \cup { [ZeroBulletinsMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroBulletinsMessage EXCEPT !.bulletinType = one] : one \in Sample(1) }
        \cup { [ZeroBulletinsMessage EXCEPT !.bulletinContents = one] : one \in Sample(79) }
        \cup { [ZeroBulletinsMessage EXCEPT !.continueMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* End Of Sales Message: 7 bytes                                           *)
(***************************************************************************)

EndOfSalesMessage ==
    [ reserved : Sample(1),
      time     : Sample(6) ]

EncodeEndOfSalesMessage(message) ==
    message.reserved
        \o message.time

DecodeEndOfSalesMessage(bytes) ==
    LET reserved == ReadBytes(bytes, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET time == ReadBytes(reserved.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ reserved |-> reserved.value,
         time     |-> time.value ], time.rest)

ZeroEndOfSalesMessage ==
    [ reserved |-> [i \in 1 .. 1 |-> 0],
      time     |-> [i \in 1 .. 6 |-> 0] ]

(* End Of Sales Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSalesMessage ==
    { ZeroEndOfSalesMessage }
        \cup { [ZeroEndOfSalesMessage EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroEndOfSalesMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription8 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription8(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription8(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription8 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription8 ==
    { ZeroInstrumentDescription8 }
        \cup { [ZeroInstrumentDescription8 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription8 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription8 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription8 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription8 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription8 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription8 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Improvement Process Beginning Message: 73 bytes                  *)
(***************************************************************************)

OptionImprovementProcessBeginningMessage ==
    [ exchangeId                         : Sample(1),
      instrumentDescription              : InstrumentDescription8,
      improvementPhaseSequentialNumber   : Sample(6),
      initialOrderPrice                  : Sample(6),
      initialOrderPriceFractionIndicator : Sample(1),
      initialOrderQuantity               : Sample(8),
      initialOrderSide                   : Sample(1),
      improvementPhaseExpiryTime         : Sample(8),
      improvementProcessExpiryDuration   : Sample(4),
      minimumQuantityForImprovementOrder : Sample(8),
      percentageAssuredToInitialOrder    : Sample(8),
      auctionType                        : Sample(1),
      filler1                            : Sample(1) ]

EncodeOptionImprovementProcessBeginningMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription8(message.instrumentDescription)
        \o message.improvementPhaseSequentialNumber
        \o message.initialOrderPrice
        \o message.initialOrderPriceFractionIndicator
        \o message.initialOrderQuantity
        \o message.initialOrderSide
        \o message.improvementPhaseExpiryTime
        \o message.improvementProcessExpiryDuration
        \o message.minimumQuantityForImprovementOrder
        \o message.percentageAssuredToInitialOrder
        \o message.auctionType
        \o message.filler1

DecodeOptionImprovementProcessBeginningMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription8(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET improvementPhaseSequentialNumber == ReadBytes(instrumentDescription.rest, 6) IN IF ~improvementPhaseSequentialNumber.ok THEN Fail ELSE
    LET initialOrderPrice == ReadBytes(improvementPhaseSequentialNumber.rest, 6) IN IF ~initialOrderPrice.ok THEN Fail ELSE
    LET initialOrderPriceFractionIndicator == ReadBytes(initialOrderPrice.rest, 1) IN IF ~initialOrderPriceFractionIndicator.ok THEN Fail ELSE
    LET initialOrderQuantity == ReadBytes(initialOrderPriceFractionIndicator.rest, 8) IN IF ~initialOrderQuantity.ok THEN Fail ELSE
    LET initialOrderSide == ReadBytes(initialOrderQuantity.rest, 1) IN IF ~initialOrderSide.ok THEN Fail ELSE
    LET improvementPhaseExpiryTime == ReadBytes(initialOrderSide.rest, 8) IN IF ~improvementPhaseExpiryTime.ok THEN Fail ELSE
    LET improvementProcessExpiryDuration == ReadBytes(improvementPhaseExpiryTime.rest, 4) IN IF ~improvementProcessExpiryDuration.ok THEN Fail ELSE
    LET minimumQuantityForImprovementOrder == ReadBytes(improvementProcessExpiryDuration.rest, 8) IN IF ~minimumQuantityForImprovementOrder.ok THEN Fail ELSE
    LET percentageAssuredToInitialOrder == ReadBytes(minimumQuantityForImprovementOrder.rest, 8) IN IF ~percentageAssuredToInitialOrder.ok THEN Fail ELSE
    LET auctionType == ReadBytes(percentageAssuredToInitialOrder.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET filler1 == ReadBytes(auctionType.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ exchangeId                         |-> exchangeId.value,
         instrumentDescription              |-> instrumentDescription.value,
         improvementPhaseSequentialNumber   |-> improvementPhaseSequentialNumber.value,
         initialOrderPrice                  |-> initialOrderPrice.value,
         initialOrderPriceFractionIndicator |-> initialOrderPriceFractionIndicator.value,
         initialOrderQuantity               |-> initialOrderQuantity.value,
         initialOrderSide                   |-> initialOrderSide.value,
         improvementPhaseExpiryTime         |-> improvementPhaseExpiryTime.value,
         improvementProcessExpiryDuration   |-> improvementProcessExpiryDuration.value,
         minimumQuantityForImprovementOrder |-> minimumQuantityForImprovementOrder.value,
         percentageAssuredToInitialOrder    |-> percentageAssuredToInitialOrder.value,
         auctionType                        |-> auctionType.value,
         filler1                            |-> filler1.value ], filler1.rest)

ZeroOptionImprovementProcessBeginningMessage ==
    [ exchangeId                         |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription              |-> ZeroInstrumentDescription8,
      improvementPhaseSequentialNumber   |-> [i \in 1 .. 6 |-> 0],
      initialOrderPrice                  |-> [i \in 1 .. 6 |-> 0],
      initialOrderPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      initialOrderQuantity               |-> [i \in 1 .. 8 |-> 0],
      initialOrderSide                   |-> [i \in 1 .. 1 |-> 0],
      improvementPhaseExpiryTime         |-> [i \in 1 .. 8 |-> 0],
      improvementProcessExpiryDuration   |-> [i \in 1 .. 4 |-> 0],
      minimumQuantityForImprovementOrder |-> [i \in 1 .. 8 |-> 0],
      percentageAssuredToInitialOrder    |-> [i \in 1 .. 8 |-> 0],
      auctionType                        |-> [i \in 1 .. 1 |-> 0],
      filler1                            |-> [i \in 1 .. 1 |-> 0] ]

(* Option Improvement Process Beginning Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionImprovementProcessBeginningMessage ==
    { ZeroOptionImprovementProcessBeginningMessage }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription8 }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.improvementPhaseSequentialNumber = one] : one \in Sample(6) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.initialOrderPrice = one] : one \in Sample(6) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.initialOrderPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.initialOrderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.initialOrderSide = one] : one \in Sample(1) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.improvementPhaseExpiryTime = one] : one \in Sample(8) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.improvementProcessExpiryDuration = one] : one \in Sample(4) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.minimumQuantityForImprovementOrder = one] : one \in Sample(8) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.percentageAssuredToInitialOrder = one] : one \in Sample(8) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionImprovementProcessBeginningMessage EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Order Improvement Process Beginning Message Message: 83 bytes   *)
(***************************************************************************)

ComplexOrderImprovementProcessBeginningMessageMessage ==
    [ exchangeId                         : Sample(1),
      complexOrderInstrumentSymbol       : Sample(30),
      improvementPhaseSequentialNumber   : Sample(6),
      initialOrderPriceSign              : Sample(1),
      initialOrderPrice                  : Sample(6),
      initialOrderPriceFractionIndicator : Sample(1),
      initialOrderQuantity               : Sample(8),
      initialOrderSide                   : Sample(1),
      improvementPhaseExpiryTime         : Sample(8),
      improvementProcessExpiryDuration   : Sample(4),
      minimumQuantityForImprovementOrder : Sample(8),
      percentageAssuredToInitialOrder    : Sample(8),
      auctionType                        : Sample(1) ]

EncodeComplexOrderImprovementProcessBeginningMessageMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.improvementPhaseSequentialNumber
        \o message.initialOrderPriceSign
        \o message.initialOrderPrice
        \o message.initialOrderPriceFractionIndicator
        \o message.initialOrderQuantity
        \o message.initialOrderSide
        \o message.improvementPhaseExpiryTime
        \o message.improvementProcessExpiryDuration
        \o message.minimumQuantityForImprovementOrder
        \o message.percentageAssuredToInitialOrder
        \o message.auctionType

DecodeComplexOrderImprovementProcessBeginningMessageMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET improvementPhaseSequentialNumber == ReadBytes(complexOrderInstrumentSymbol.rest, 6) IN IF ~improvementPhaseSequentialNumber.ok THEN Fail ELSE
    LET initialOrderPriceSign == ReadBytes(improvementPhaseSequentialNumber.rest, 1) IN IF ~initialOrderPriceSign.ok THEN Fail ELSE
    LET initialOrderPrice == ReadBytes(initialOrderPriceSign.rest, 6) IN IF ~initialOrderPrice.ok THEN Fail ELSE
    LET initialOrderPriceFractionIndicator == ReadBytes(initialOrderPrice.rest, 1) IN IF ~initialOrderPriceFractionIndicator.ok THEN Fail ELSE
    LET initialOrderQuantity == ReadBytes(initialOrderPriceFractionIndicator.rest, 8) IN IF ~initialOrderQuantity.ok THEN Fail ELSE
    LET initialOrderSide == ReadBytes(initialOrderQuantity.rest, 1) IN IF ~initialOrderSide.ok THEN Fail ELSE
    LET improvementPhaseExpiryTime == ReadBytes(initialOrderSide.rest, 8) IN IF ~improvementPhaseExpiryTime.ok THEN Fail ELSE
    LET improvementProcessExpiryDuration == ReadBytes(improvementPhaseExpiryTime.rest, 4) IN IF ~improvementProcessExpiryDuration.ok THEN Fail ELSE
    LET minimumQuantityForImprovementOrder == ReadBytes(improvementProcessExpiryDuration.rest, 8) IN IF ~minimumQuantityForImprovementOrder.ok THEN Fail ELSE
    LET percentageAssuredToInitialOrder == ReadBytes(minimumQuantityForImprovementOrder.rest, 8) IN IF ~percentageAssuredToInitialOrder.ok THEN Fail ELSE
    LET auctionType == ReadBytes(percentageAssuredToInitialOrder.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    Ok([ exchangeId                         |-> exchangeId.value,
         complexOrderInstrumentSymbol       |-> complexOrderInstrumentSymbol.value,
         improvementPhaseSequentialNumber   |-> improvementPhaseSequentialNumber.value,
         initialOrderPriceSign              |-> initialOrderPriceSign.value,
         initialOrderPrice                  |-> initialOrderPrice.value,
         initialOrderPriceFractionIndicator |-> initialOrderPriceFractionIndicator.value,
         initialOrderQuantity               |-> initialOrderQuantity.value,
         initialOrderSide                   |-> initialOrderSide.value,
         improvementPhaseExpiryTime         |-> improvementPhaseExpiryTime.value,
         improvementProcessExpiryDuration   |-> improvementProcessExpiryDuration.value,
         minimumQuantityForImprovementOrder |-> minimumQuantityForImprovementOrder.value,
         percentageAssuredToInitialOrder    |-> percentageAssuredToInitialOrder.value,
         auctionType                        |-> auctionType.value ], auctionType.rest)

ZeroComplexOrderImprovementProcessBeginningMessageMessage ==
    [ exchangeId                         |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol       |-> [i \in 1 .. 30 |-> 0],
      improvementPhaseSequentialNumber   |-> [i \in 1 .. 6 |-> 0],
      initialOrderPriceSign              |-> [i \in 1 .. 1 |-> 0],
      initialOrderPrice                  |-> [i \in 1 .. 6 |-> 0],
      initialOrderPriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      initialOrderQuantity               |-> [i \in 1 .. 8 |-> 0],
      initialOrderSide                   |-> [i \in 1 .. 1 |-> 0],
      improvementPhaseExpiryTime         |-> [i \in 1 .. 8 |-> 0],
      improvementProcessExpiryDuration   |-> [i \in 1 .. 4 |-> 0],
      minimumQuantityForImprovementOrder |-> [i \in 1 .. 8 |-> 0],
      percentageAssuredToInitialOrder    |-> [i \in 1 .. 8 |-> 0],
      auctionType                        |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Order Improvement Process Beginning Message Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderImprovementProcessBeginningMessageMessage ==
    { ZeroComplexOrderImprovementProcessBeginningMessageMessage }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.improvementPhaseSequentialNumber = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.initialOrderPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.initialOrderPrice = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.initialOrderPriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.initialOrderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.initialOrderSide = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.improvementPhaseExpiryTime = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.improvementProcessExpiryDuration = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.minimumQuantityForImprovementOrder = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.percentageAssuredToInitialOrder = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderImprovementProcessBeginningMessageMessage EXCEPT !.auctionType = one] : one \in Sample(1) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription9 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription9(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription9(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription9 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription9 ==
    { ZeroInstrumentDescription9 }
        \cup { [ZeroInstrumentDescription9 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription9 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription9 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription9 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription9 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription9 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription9 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Market Sheet Initial And Improvement Order Message: 69 bytes            *)
(***************************************************************************)

MarketSheetInitialAndImprovementOrderMessage ==
    [ exchangeId                       : Sample(1),
      instrumentDescription            : InstrumentDescription9,
      orderSide                        : Sample(1),
      typeOfOrder                      : Sample(1),
      limitEnteredForAnOrder           : Sample(6),
      limitFractionIndicator           : Sample(1),
      orderQuantity                    : Sample(8),
      orderSequenceNumber              : Sample(6),
      improvementPhaseSequentialNumber : Sample(6),
      typeOfClearingAccount            : Sample(1),
      filler1                          : Sample(1),
      endOfTheExposition               : Sample(8),
      auctionType                      : Sample(1),
      firmId                           : Sample(4),
      cmta                             : Sample(4) ]

EncodeMarketSheetInitialAndImprovementOrderMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription9(message.instrumentDescription)
        \o message.orderSide
        \o message.typeOfOrder
        \o message.limitEnteredForAnOrder
        \o message.limitFractionIndicator
        \o message.orderQuantity
        \o message.orderSequenceNumber
        \o message.improvementPhaseSequentialNumber
        \o message.typeOfClearingAccount
        \o message.filler1
        \o message.endOfTheExposition
        \o message.auctionType
        \o message.firmId
        \o message.cmta

DecodeMarketSheetInitialAndImprovementOrderMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription9(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET orderSide == ReadBytes(instrumentDescription.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET typeOfOrder == ReadBytes(orderSide.rest, 1) IN IF ~typeOfOrder.ok THEN Fail ELSE
    LET limitEnteredForAnOrder == ReadBytes(typeOfOrder.rest, 6) IN IF ~limitEnteredForAnOrder.ok THEN Fail ELSE
    LET limitFractionIndicator == ReadBytes(limitEnteredForAnOrder.rest, 1) IN IF ~limitFractionIndicator.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(limitFractionIndicator.rest, 8) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET orderSequenceNumber == ReadBytes(orderQuantity.rest, 6) IN IF ~orderSequenceNumber.ok THEN Fail ELSE
    LET improvementPhaseSequentialNumber == ReadBytes(orderSequenceNumber.rest, 6) IN IF ~improvementPhaseSequentialNumber.ok THEN Fail ELSE
    LET typeOfClearingAccount == ReadBytes(improvementPhaseSequentialNumber.rest, 1) IN IF ~typeOfClearingAccount.ok THEN Fail ELSE
    LET filler1 == ReadBytes(typeOfClearingAccount.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endOfTheExposition == ReadBytes(filler1.rest, 8) IN IF ~endOfTheExposition.ok THEN Fail ELSE
    LET auctionType == ReadBytes(endOfTheExposition.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET firmId == ReadBytes(auctionType.rest, 4) IN IF ~firmId.ok THEN Fail ELSE
    LET cmta == ReadBytes(firmId.rest, 4) IN IF ~cmta.ok THEN Fail ELSE
    Ok([ exchangeId                       |-> exchangeId.value,
         instrumentDescription            |-> instrumentDescription.value,
         orderSide                        |-> orderSide.value,
         typeOfOrder                      |-> typeOfOrder.value,
         limitEnteredForAnOrder           |-> limitEnteredForAnOrder.value,
         limitFractionIndicator           |-> limitFractionIndicator.value,
         orderQuantity                    |-> orderQuantity.value,
         orderSequenceNumber              |-> orderSequenceNumber.value,
         improvementPhaseSequentialNumber |-> improvementPhaseSequentialNumber.value,
         typeOfClearingAccount            |-> typeOfClearingAccount.value,
         filler1                          |-> filler1.value,
         endOfTheExposition               |-> endOfTheExposition.value,
         auctionType                      |-> auctionType.value,
         firmId                           |-> firmId.value,
         cmta                             |-> cmta.value ], cmta.rest)

ZeroMarketSheetInitialAndImprovementOrderMessage ==
    [ exchangeId                       |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription            |-> ZeroInstrumentDescription9,
      orderSide                        |-> [i \in 1 .. 1 |-> 0],
      typeOfOrder                      |-> [i \in 1 .. 1 |-> 0],
      limitEnteredForAnOrder           |-> [i \in 1 .. 6 |-> 0],
      limitFractionIndicator           |-> [i \in 1 .. 1 |-> 0],
      orderQuantity                    |-> [i \in 1 .. 8 |-> 0],
      orderSequenceNumber              |-> [i \in 1 .. 6 |-> 0],
      improvementPhaseSequentialNumber |-> [i \in 1 .. 6 |-> 0],
      typeOfClearingAccount            |-> [i \in 1 .. 1 |-> 0],
      filler1                          |-> [i \in 1 .. 1 |-> 0],
      endOfTheExposition               |-> [i \in 1 .. 8 |-> 0],
      auctionType                      |-> [i \in 1 .. 1 |-> 0],
      firmId                           |-> [i \in 1 .. 4 |-> 0],
      cmta                             |-> [i \in 1 .. 4 |-> 0] ]

(* Market Sheet Initial And Improvement Order Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSheetInitialAndImprovementOrderMessage ==
    { ZeroMarketSheetInitialAndImprovementOrderMessage }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription9 }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.typeOfOrder = one] : one \in Sample(1) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.limitEnteredForAnOrder = one] : one \in Sample(6) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.limitFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.orderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.orderSequenceNumber = one] : one \in Sample(6) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.improvementPhaseSequentialNumber = one] : one \in Sample(6) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.typeOfClearingAccount = one] : one \in Sample(1) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.endOfTheExposition = one] : one \in Sample(8) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.firmId = one] : one \in Sample(4) }
        \cup { [ZeroMarketSheetInitialAndImprovementOrderMessage EXCEPT !.cmta = one] : one \in Sample(4) }

(***************************************************************************)
(* Complex Order Market Sheet Initial And Improvement Order Message: 80    *)
(* bytes                                                                   *)
(***************************************************************************)

ComplexOrderMarketSheetInitialAndImprovementOrderMessage ==
    [ exchangeId                       : Sample(1),
      complexOrderInstrumentSymbol     : Sample(30),
      orderSide                        : Sample(1),
      typeOfOrder                      : Sample(1),
      limitEnteredForAnOrderSign       : Sample(1),
      limitEnteredForAnOrder           : Sample(6),
      limitFractionIndicator           : Sample(1),
      orderQuantity                    : Sample(8),
      orderSequenceNumber              : Sample(6),
      improvementPhaseSequentialNumber : Sample(6),
      typeOfClearingAccount            : Sample(1),
      filler1                          : Sample(1),
      endOfTheExposition               : Sample(8),
      auctionType                      : Sample(1),
      firmId                           : Sample(4),
      cmta                             : Sample(4) ]

EncodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.orderSide
        \o message.typeOfOrder
        \o message.limitEnteredForAnOrderSign
        \o message.limitEnteredForAnOrder
        \o message.limitFractionIndicator
        \o message.orderQuantity
        \o message.orderSequenceNumber
        \o message.improvementPhaseSequentialNumber
        \o message.typeOfClearingAccount
        \o message.filler1
        \o message.endOfTheExposition
        \o message.auctionType
        \o message.firmId
        \o message.cmta

DecodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET orderSide == ReadBytes(complexOrderInstrumentSymbol.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET typeOfOrder == ReadBytes(orderSide.rest, 1) IN IF ~typeOfOrder.ok THEN Fail ELSE
    LET limitEnteredForAnOrderSign == ReadBytes(typeOfOrder.rest, 1) IN IF ~limitEnteredForAnOrderSign.ok THEN Fail ELSE
    LET limitEnteredForAnOrder == ReadBytes(limitEnteredForAnOrderSign.rest, 6) IN IF ~limitEnteredForAnOrder.ok THEN Fail ELSE
    LET limitFractionIndicator == ReadBytes(limitEnteredForAnOrder.rest, 1) IN IF ~limitFractionIndicator.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(limitFractionIndicator.rest, 8) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET orderSequenceNumber == ReadBytes(orderQuantity.rest, 6) IN IF ~orderSequenceNumber.ok THEN Fail ELSE
    LET improvementPhaseSequentialNumber == ReadBytes(orderSequenceNumber.rest, 6) IN IF ~improvementPhaseSequentialNumber.ok THEN Fail ELSE
    LET typeOfClearingAccount == ReadBytes(improvementPhaseSequentialNumber.rest, 1) IN IF ~typeOfClearingAccount.ok THEN Fail ELSE
    LET filler1 == ReadBytes(typeOfClearingAccount.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endOfTheExposition == ReadBytes(filler1.rest, 8) IN IF ~endOfTheExposition.ok THEN Fail ELSE
    LET auctionType == ReadBytes(endOfTheExposition.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET firmId == ReadBytes(auctionType.rest, 4) IN IF ~firmId.ok THEN Fail ELSE
    LET cmta == ReadBytes(firmId.rest, 4) IN IF ~cmta.ok THEN Fail ELSE
    Ok([ exchangeId                       |-> exchangeId.value,
         complexOrderInstrumentSymbol     |-> complexOrderInstrumentSymbol.value,
         orderSide                        |-> orderSide.value,
         typeOfOrder                      |-> typeOfOrder.value,
         limitEnteredForAnOrderSign       |-> limitEnteredForAnOrderSign.value,
         limitEnteredForAnOrder           |-> limitEnteredForAnOrder.value,
         limitFractionIndicator           |-> limitFractionIndicator.value,
         orderQuantity                    |-> orderQuantity.value,
         orderSequenceNumber              |-> orderSequenceNumber.value,
         improvementPhaseSequentialNumber |-> improvementPhaseSequentialNumber.value,
         typeOfClearingAccount            |-> typeOfClearingAccount.value,
         filler1                          |-> filler1.value,
         endOfTheExposition               |-> endOfTheExposition.value,
         auctionType                      |-> auctionType.value,
         firmId                           |-> firmId.value,
         cmta                             |-> cmta.value ], cmta.rest)

ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage ==
    [ exchangeId                       |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol     |-> [i \in 1 .. 30 |-> 0],
      orderSide                        |-> [i \in 1 .. 1 |-> 0],
      typeOfOrder                      |-> [i \in 1 .. 1 |-> 0],
      limitEnteredForAnOrderSign       |-> [i \in 1 .. 1 |-> 0],
      limitEnteredForAnOrder           |-> [i \in 1 .. 6 |-> 0],
      limitFractionIndicator           |-> [i \in 1 .. 1 |-> 0],
      orderQuantity                    |-> [i \in 1 .. 8 |-> 0],
      orderSequenceNumber              |-> [i \in 1 .. 6 |-> 0],
      improvementPhaseSequentialNumber |-> [i \in 1 .. 6 |-> 0],
      typeOfClearingAccount            |-> [i \in 1 .. 1 |-> 0],
      filler1                          |-> [i \in 1 .. 1 |-> 0],
      endOfTheExposition               |-> [i \in 1 .. 8 |-> 0],
      auctionType                      |-> [i \in 1 .. 1 |-> 0],
      firmId                           |-> [i \in 1 .. 4 |-> 0],
      cmta                             |-> [i \in 1 .. 4 |-> 0] ]

(* Complex Order Market Sheet Initial And Improvement Order Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderMarketSheetInitialAndImprovementOrderMessage ==
    { ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.typeOfOrder = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.limitEnteredForAnOrderSign = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.limitEnteredForAnOrder = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.limitFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.orderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.orderSequenceNumber = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.improvementPhaseSequentialNumber = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.typeOfClearingAccount = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.endOfTheExposition = one] : one \in Sample(8) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.firmId = one] : one \in Sample(4) }
        \cup { [ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage EXCEPT !.cmta = one] : one \in Sample(4) }

(***************************************************************************)
(* Instrument Description: 20 bytes                                        *)
(***************************************************************************)

InstrumentDescription10 ==
    [ rootSymbol                   : Sample(6),
      expiryMonthCode              : Sample(1),
      filler1                      : Sample(1),
      strikePrice                  : Sample(7),
      strikePriceFractionIndicator : Sample(1),
      expiryYear                   : Sample(2),
      expiryDay                    : Sample(2) ]

EncodeInstrumentDescription10(message) ==
    message.rootSymbol
        \o message.expiryMonthCode
        \o message.filler1
        \o message.strikePrice
        \o message.strikePriceFractionIndicator
        \o message.expiryYear
        \o message.expiryDay

DecodeInstrumentDescription10(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthCode.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonthCode.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(filler1.rest, 7) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikePriceFractionIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~strikePriceFractionIndicator.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionIndicator.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                   |-> rootSymbol.value,
         expiryMonthCode              |-> expiryMonthCode.value,
         filler1                      |-> filler1.value,
         strikePrice                  |-> strikePrice.value,
         strikePriceFractionIndicator |-> strikePriceFractionIndicator.value,
         expiryYear                   |-> expiryYear.value,
         expiryDay                    |-> expiryDay.value ], expiryDay.rest)

ZeroInstrumentDescription10 ==
    [ rootSymbol                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthCode              |-> [i \in 1 .. 1 |-> 0],
      filler1                      |-> [i \in 1 .. 1 |-> 0],
      strikePrice                  |-> [i \in 1 .. 7 |-> 0],
      strikePriceFractionIndicator |-> [i \in 1 .. 1 |-> 0],
      expiryYear                   |-> [i \in 1 .. 2 |-> 0],
      expiryDay                    |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Description at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDescription10 ==
    { ZeroInstrumentDescription10 }
        \cup { [ZeroInstrumentDescription10 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDescription10 EXCEPT !.expiryMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription10 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription10 EXCEPT !.strikePrice = one] : one \in Sample(7) }
        \cup { [ZeroInstrumentDescription10 EXCEPT !.strikePriceFractionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDescription10 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDescription10 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Initial And Improvement Order Message: 36 bytes                         *)
(***************************************************************************)

InitialAndImprovementOrderMessage ==
    [ exchangeId                       : Sample(1),
      instrumentDescription            : InstrumentDescription10,
      deletionType                     : Sample(1),
      orderSequenceNumber              : Sample(6),
      improvementOrderSide             : Sample(1),
      improvementPhaseSequentialNumber : Sample(6),
      auctionType                      : Sample(1) ]

EncodeInitialAndImprovementOrderMessage(message) ==
    message.exchangeId
        \o EncodeInstrumentDescription10(message.instrumentDescription)
        \o message.deletionType
        \o message.orderSequenceNumber
        \o message.improvementOrderSide
        \o message.improvementPhaseSequentialNumber
        \o message.auctionType

DecodeInitialAndImprovementOrderMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET instrumentDescription == DecodeInstrumentDescription10(exchangeId.rest) IN IF ~instrumentDescription.ok THEN Fail ELSE
    LET deletionType == ReadBytes(instrumentDescription.rest, 1) IN IF ~deletionType.ok THEN Fail ELSE
    LET orderSequenceNumber == ReadBytes(deletionType.rest, 6) IN IF ~orderSequenceNumber.ok THEN Fail ELSE
    LET improvementOrderSide == ReadBytes(orderSequenceNumber.rest, 1) IN IF ~improvementOrderSide.ok THEN Fail ELSE
    LET improvementPhaseSequentialNumber == ReadBytes(improvementOrderSide.rest, 6) IN IF ~improvementPhaseSequentialNumber.ok THEN Fail ELSE
    LET auctionType == ReadBytes(improvementPhaseSequentialNumber.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    Ok([ exchangeId                       |-> exchangeId.value,
         instrumentDescription            |-> instrumentDescription.value,
         deletionType                     |-> deletionType.value,
         orderSequenceNumber              |-> orderSequenceNumber.value,
         improvementOrderSide             |-> improvementOrderSide.value,
         improvementPhaseSequentialNumber |-> improvementPhaseSequentialNumber.value,
         auctionType                      |-> auctionType.value ], auctionType.rest)

ZeroInitialAndImprovementOrderMessage ==
    [ exchangeId                       |-> [i \in 1 .. 1 |-> 0],
      instrumentDescription            |-> ZeroInstrumentDescription10,
      deletionType                     |-> [i \in 1 .. 1 |-> 0],
      orderSequenceNumber              |-> [i \in 1 .. 6 |-> 0],
      improvementOrderSide             |-> [i \in 1 .. 1 |-> 0],
      improvementPhaseSequentialNumber |-> [i \in 1 .. 6 |-> 0],
      auctionType                      |-> [i \in 1 .. 1 |-> 0] ]

(* Initial And Improvement Order Message at zero, then each field in turn at the values it is checked at *)
CheckedInitialAndImprovementOrderMessage ==
    { ZeroInitialAndImprovementOrderMessage }
        \cup { [ZeroInitialAndImprovementOrderMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInitialAndImprovementOrderMessage EXCEPT !.instrumentDescription = one] : one \in CheckedInstrumentDescription10 }
        \cup { [ZeroInitialAndImprovementOrderMessage EXCEPT !.deletionType = one] : one \in Sample(1) }
        \cup { [ZeroInitialAndImprovementOrderMessage EXCEPT !.orderSequenceNumber = one] : one \in Sample(6) }
        \cup { [ZeroInitialAndImprovementOrderMessage EXCEPT !.improvementOrderSide = one] : one \in Sample(1) }
        \cup { [ZeroInitialAndImprovementOrderMessage EXCEPT !.improvementPhaseSequentialNumber = one] : one \in Sample(6) }
        \cup { [ZeroInitialAndImprovementOrderMessage EXCEPT !.auctionType = one] : one \in Sample(1) }

(***************************************************************************)
(* Complex Order Initial And Improvement Order Message: 46 bytes           *)
(***************************************************************************)

ComplexOrderInitialAndImprovementOrderMessage ==
    [ exchangeId                       : Sample(1),
      complexOrderInstrumentSymbol     : Sample(30),
      deletionType                     : Sample(1),
      orderSequenceNumber              : Sample(6),
      orderSide                        : Sample(1),
      improvementPhaseSequentialNumber : Sample(6),
      auctionType                      : Sample(1) ]

EncodeComplexOrderInitialAndImprovementOrderMessage(message) ==
    message.exchangeId
        \o message.complexOrderInstrumentSymbol
        \o message.deletionType
        \o message.orderSequenceNumber
        \o message.orderSide
        \o message.improvementPhaseSequentialNumber
        \o message.auctionType

DecodeComplexOrderInitialAndImprovementOrderMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET complexOrderInstrumentSymbol == ReadBytes(exchangeId.rest, 30) IN IF ~complexOrderInstrumentSymbol.ok THEN Fail ELSE
    LET deletionType == ReadBytes(complexOrderInstrumentSymbol.rest, 1) IN IF ~deletionType.ok THEN Fail ELSE
    LET orderSequenceNumber == ReadBytes(deletionType.rest, 6) IN IF ~orderSequenceNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(orderSequenceNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET improvementPhaseSequentialNumber == ReadBytes(orderSide.rest, 6) IN IF ~improvementPhaseSequentialNumber.ok THEN Fail ELSE
    LET auctionType == ReadBytes(improvementPhaseSequentialNumber.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    Ok([ exchangeId                       |-> exchangeId.value,
         complexOrderInstrumentSymbol     |-> complexOrderInstrumentSymbol.value,
         deletionType                     |-> deletionType.value,
         orderSequenceNumber              |-> orderSequenceNumber.value,
         orderSide                        |-> orderSide.value,
         improvementPhaseSequentialNumber |-> improvementPhaseSequentialNumber.value,
         auctionType                      |-> auctionType.value ], auctionType.rest)

ZeroComplexOrderInitialAndImprovementOrderMessage ==
    [ exchangeId                       |-> [i \in 1 .. 1 |-> 0],
      complexOrderInstrumentSymbol     |-> [i \in 1 .. 30 |-> 0],
      deletionType                     |-> [i \in 1 .. 1 |-> 0],
      orderSequenceNumber              |-> [i \in 1 .. 6 |-> 0],
      orderSide                        |-> [i \in 1 .. 1 |-> 0],
      improvementPhaseSequentialNumber |-> [i \in 1 .. 6 |-> 0],
      auctionType                      |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Order Initial And Improvement Order Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOrderInitialAndImprovementOrderMessage ==
    { ZeroComplexOrderInitialAndImprovementOrderMessage }
        \cup { [ZeroComplexOrderInitialAndImprovementOrderMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInitialAndImprovementOrderMessage EXCEPT !.complexOrderInstrumentSymbol = one] : one \in Sample(30) }
        \cup { [ZeroComplexOrderInitialAndImprovementOrderMessage EXCEPT !.deletionType = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInitialAndImprovementOrderMessage EXCEPT !.orderSequenceNumber = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInitialAndImprovementOrderMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroComplexOrderInitialAndImprovementOrderMessage EXCEPT !.improvementPhaseSequentialNumber = one] : one \in Sample(6) }
        \cup { [ZeroComplexOrderInitialAndImprovementOrderMessage EXCEPT !.auctionType = one] : one \in Sample(1) }

(***************************************************************************)
(* Message Body, selected by Message Type                                  *)
(***************************************************************************)

ConnectionMessageCode == 21075  \* "RS"
EndOfTransmissionMessageCode == 21792  \* "U "
CircuitAssuranceMessageCode == 22048  \* "V "
GapSequenceMessageCode == 22304  \* "W "
SystemTimestampMessageCode == 23072  \* "Z "
OptionTradeMessageCode == 17184  \* "C "
ComplexOrderInstrumentTradeMessageCode == 17235  \* "CS"
OptionRequestForQuoteMessageCode == 17440  \* "D "
OptionQuoteMessageCode == 17952  \* "F "
ComplexOrderQuoteMessageCode == 18003  \* "FS"
OptionMarketDepthMessageCode == 18464  \* "H "
ComplexOrderMarketDepthMessageCode == 18515  \* "HS"
OptionTradeCancellationMessageCode == 18720  \* "I "
ComplexOrderTradeCancellationMessageCode == 18771  \* "IS"
OptionInstrumentKeysMessageCode == 18976  \* "J "
ComplexOrderInstrumentKeysMessageCode == 19027  \* "JS"
OptionSummaryMessageCode == 20000  \* "N "
ComplexOrderSummaryMessageCode == 20051  \* "NS"
BeginningOfOptionsSummaryMessageCode == 20768  \* "Q "
BeginningOfComplexOrderSummaryMessageCode == 20819  \* "QS"
GroupOpeningTimeMessageCode == 18243  \* "GC"
GroupStatusMessageCode == 18258  \* "GR"
ComplexOrderGroupStatusMessageCode == 18259  \* "GS"
BulletinsMessageCode == 19488  \* "L "
EndOfSalesMessageCode == 21280  \* "S "
OptionImprovementProcessBeginningMessageCode == 19744  \* "M "
ComplexOrderImprovementProcessBeginningMessageMessageCode == 19795  \* "MS"
MarketSheetInitialAndImprovementOrderMessageCode == 20256  \* "O "
ComplexOrderMarketSheetInitialAndImprovementOrderMessageCode == 20307  \* "OS"
InitialAndImprovementOrderMessageCode == 21536  \* "T "
ComplexOrderInitialAndImprovementOrderMessageCode == 21587  \* "TS"

MessageBody ==
    [ tag : {ConnectionMessageCode}, body : ConnectionMessage ]
        \cup [ tag : {EndOfTransmissionMessageCode}, body : EndOfTransmissionMessage ]
        \cup [ tag : {CircuitAssuranceMessageCode}, body : CircuitAssuranceMessage ]
        \cup [ tag : {GapSequenceMessageCode}, body : GapSequenceMessage ]
        \cup [ tag : {SystemTimestampMessageCode}, body : SystemTimestampMessage ]
        \cup [ tag : {OptionTradeMessageCode}, body : OptionTradeMessage ]
        \cup [ tag : {ComplexOrderInstrumentTradeMessageCode}, body : ComplexOrderInstrumentTradeMessage ]
        \cup [ tag : {OptionRequestForQuoteMessageCode}, body : OptionRequestForQuoteMessage ]
        \cup [ tag : {OptionQuoteMessageCode}, body : OptionQuoteMessage ]
        \cup [ tag : {ComplexOrderQuoteMessageCode}, body : ComplexOrderQuoteMessage ]
        \cup [ tag : {OptionMarketDepthMessageCode}, body : OptionMarketDepthMessage ]
        \cup [ tag : {ComplexOrderMarketDepthMessageCode}, body : ComplexOrderMarketDepthMessage ]
        \cup [ tag : {OptionTradeCancellationMessageCode}, body : OptionTradeCancellationMessage ]
        \cup [ tag : {ComplexOrderTradeCancellationMessageCode}, body : ComplexOrderTradeCancellationMessage ]
        \cup [ tag : {OptionInstrumentKeysMessageCode}, body : OptionInstrumentKeysMessage ]
        \cup [ tag : {ComplexOrderInstrumentKeysMessageCode}, body : ComplexOrderInstrumentKeysMessage ]
        \cup [ tag : {OptionSummaryMessageCode}, body : OptionSummaryMessage ]
        \cup [ tag : {ComplexOrderSummaryMessageCode}, body : ComplexOrderSummaryMessage ]
        \cup [ tag : {BeginningOfOptionsSummaryMessageCode}, body : BeginningOfOptionsSummaryMessage ]
        \cup [ tag : {BeginningOfComplexOrderSummaryMessageCode}, body : BeginningOfComplexOrderSummaryMessage ]
        \cup [ tag : {GroupOpeningTimeMessageCode}, body : GroupOpeningTimeMessage ]
        \cup [ tag : {GroupStatusMessageCode}, body : GroupStatusMessage ]
        \cup [ tag : {ComplexOrderGroupStatusMessageCode}, body : ComplexOrderGroupStatusMessage ]
        \cup [ tag : {BulletinsMessageCode}, body : BulletinsMessage ]
        \cup [ tag : {EndOfSalesMessageCode}, body : EndOfSalesMessage ]
        \cup [ tag : {OptionImprovementProcessBeginningMessageCode}, body : OptionImprovementProcessBeginningMessage ]
        \cup [ tag : {ComplexOrderImprovementProcessBeginningMessageMessageCode}, body : ComplexOrderImprovementProcessBeginningMessageMessage ]
        \cup [ tag : {MarketSheetInitialAndImprovementOrderMessageCode}, body : MarketSheetInitialAndImprovementOrderMessage ]
        \cup [ tag : {ComplexOrderMarketSheetInitialAndImprovementOrderMessageCode}, body : ComplexOrderMarketSheetInitialAndImprovementOrderMessage ]
        \cup [ tag : {InitialAndImprovementOrderMessageCode}, body : InitialAndImprovementOrderMessage ]
        \cup [ tag : {ComplexOrderInitialAndImprovementOrderMessageCode}, body : ComplexOrderInitialAndImprovementOrderMessage ]

EncodeMessageBody(message) ==
    CASE message.tag = ConnectionMessageCode -> EncodeConnectionMessage(message.body)
      [] message.tag = EndOfTransmissionMessageCode -> EncodeEndOfTransmissionMessage(message.body)
      [] message.tag = CircuitAssuranceMessageCode -> EncodeCircuitAssuranceMessage(message.body)
      [] message.tag = GapSequenceMessageCode -> EncodeGapSequenceMessage(message.body)
      [] message.tag = SystemTimestampMessageCode -> EncodeSystemTimestampMessage(message.body)
      [] message.tag = OptionTradeMessageCode -> EncodeOptionTradeMessage(message.body)
      [] message.tag = ComplexOrderInstrumentTradeMessageCode -> EncodeComplexOrderInstrumentTradeMessage(message.body)
      [] message.tag = OptionRequestForQuoteMessageCode -> EncodeOptionRequestForQuoteMessage(message.body)
      [] message.tag = OptionQuoteMessageCode -> EncodeOptionQuoteMessage(message.body)
      [] message.tag = ComplexOrderQuoteMessageCode -> EncodeComplexOrderQuoteMessage(message.body)
      [] message.tag = OptionMarketDepthMessageCode -> EncodeOptionMarketDepthMessage(message.body)
      [] message.tag = ComplexOrderMarketDepthMessageCode -> EncodeComplexOrderMarketDepthMessage(message.body)
      [] message.tag = OptionTradeCancellationMessageCode -> EncodeOptionTradeCancellationMessage(message.body)
      [] message.tag = ComplexOrderTradeCancellationMessageCode -> EncodeComplexOrderTradeCancellationMessage(message.body)
      [] message.tag = OptionInstrumentKeysMessageCode -> EncodeOptionInstrumentKeysMessage(message.body)
      [] message.tag = ComplexOrderInstrumentKeysMessageCode -> EncodeComplexOrderInstrumentKeysMessage(message.body)
      [] message.tag = OptionSummaryMessageCode -> EncodeOptionSummaryMessage(message.body)
      [] message.tag = ComplexOrderSummaryMessageCode -> EncodeComplexOrderSummaryMessage(message.body)
      [] message.tag = BeginningOfOptionsSummaryMessageCode -> EncodeBeginningOfOptionsSummaryMessage(message.body)
      [] message.tag = BeginningOfComplexOrderSummaryMessageCode -> EncodeBeginningOfComplexOrderSummaryMessage(message.body)
      [] message.tag = GroupOpeningTimeMessageCode -> EncodeGroupOpeningTimeMessage(message.body)
      [] message.tag = GroupStatusMessageCode -> EncodeGroupStatusMessage(message.body)
      [] message.tag = ComplexOrderGroupStatusMessageCode -> EncodeComplexOrderGroupStatusMessage(message.body)
      [] message.tag = BulletinsMessageCode -> EncodeBulletinsMessage(message.body)
      [] message.tag = EndOfSalesMessageCode -> EncodeEndOfSalesMessage(message.body)
      [] message.tag = OptionImprovementProcessBeginningMessageCode -> EncodeOptionImprovementProcessBeginningMessage(message.body)
      [] message.tag = ComplexOrderImprovementProcessBeginningMessageMessageCode -> EncodeComplexOrderImprovementProcessBeginningMessageMessage(message.body)
      [] message.tag = MarketSheetInitialAndImprovementOrderMessageCode -> EncodeMarketSheetInitialAndImprovementOrderMessage(message.body)
      [] message.tag = ComplexOrderMarketSheetInitialAndImprovementOrderMessageCode -> EncodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(message.body)
      [] message.tag = InitialAndImprovementOrderMessageCode -> EncodeInitialAndImprovementOrderMessage(message.body)
      [] message.tag = ComplexOrderInitialAndImprovementOrderMessageCode -> EncodeComplexOrderInitialAndImprovementOrderMessage(message.body)

DecodeMessageBody(tag, bytes) ==
    LET read ==
            CASE tag = ConnectionMessageCode -> DecodeConnectionMessage(bytes)
              [] tag = EndOfTransmissionMessageCode -> DecodeEndOfTransmissionMessage(bytes)
              [] tag = CircuitAssuranceMessageCode -> DecodeCircuitAssuranceMessage(bytes)
              [] tag = GapSequenceMessageCode -> DecodeGapSequenceMessage(bytes)
              [] tag = SystemTimestampMessageCode -> DecodeSystemTimestampMessage(bytes)
              [] tag = OptionTradeMessageCode -> DecodeOptionTradeMessage(bytes)
              [] tag = ComplexOrderInstrumentTradeMessageCode -> DecodeComplexOrderInstrumentTradeMessage(bytes)
              [] tag = OptionRequestForQuoteMessageCode -> DecodeOptionRequestForQuoteMessage(bytes)
              [] tag = OptionQuoteMessageCode -> DecodeOptionQuoteMessage(bytes)
              [] tag = ComplexOrderQuoteMessageCode -> DecodeComplexOrderQuoteMessage(bytes)
              [] tag = OptionMarketDepthMessageCode -> DecodeOptionMarketDepthMessage(bytes)
              [] tag = ComplexOrderMarketDepthMessageCode -> DecodeComplexOrderMarketDepthMessage(bytes)
              [] tag = OptionTradeCancellationMessageCode -> DecodeOptionTradeCancellationMessage(bytes)
              [] tag = ComplexOrderTradeCancellationMessageCode -> DecodeComplexOrderTradeCancellationMessage(bytes)
              [] tag = OptionInstrumentKeysMessageCode -> DecodeOptionInstrumentKeysMessage(bytes)
              [] tag = ComplexOrderInstrumentKeysMessageCode -> DecodeComplexOrderInstrumentKeysMessage(bytes)
              [] tag = OptionSummaryMessageCode -> DecodeOptionSummaryMessage(bytes)
              [] tag = ComplexOrderSummaryMessageCode -> DecodeComplexOrderSummaryMessage(bytes)
              [] tag = BeginningOfOptionsSummaryMessageCode -> DecodeBeginningOfOptionsSummaryMessage(bytes)
              [] tag = BeginningOfComplexOrderSummaryMessageCode -> DecodeBeginningOfComplexOrderSummaryMessage(bytes)
              [] tag = GroupOpeningTimeMessageCode -> DecodeGroupOpeningTimeMessage(bytes)
              [] tag = GroupStatusMessageCode -> DecodeGroupStatusMessage(bytes)
              [] tag = ComplexOrderGroupStatusMessageCode -> DecodeComplexOrderGroupStatusMessage(bytes)
              [] tag = BulletinsMessageCode -> DecodeBulletinsMessage(bytes)
              [] tag = EndOfSalesMessageCode -> DecodeEndOfSalesMessage(bytes)
              [] tag = OptionImprovementProcessBeginningMessageCode -> DecodeOptionImprovementProcessBeginningMessage(bytes)
              [] tag = ComplexOrderImprovementProcessBeginningMessageMessageCode -> DecodeComplexOrderImprovementProcessBeginningMessageMessage(bytes)
              [] tag = MarketSheetInitialAndImprovementOrderMessageCode -> DecodeMarketSheetInitialAndImprovementOrderMessage(bytes)
              [] tag = ComplexOrderMarketSheetInitialAndImprovementOrderMessageCode -> DecodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(bytes)
              [] tag = InitialAndImprovementOrderMessageCode -> DecodeInitialAndImprovementOrderMessage(bytes)
              [] tag = ComplexOrderInitialAndImprovementOrderMessageCode -> DecodeComplexOrderInitialAndImprovementOrderMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageBody == [tag |-> ConnectionMessageCode, body |-> ZeroConnectionMessage]

(* Each Message Body in turn, at the values the message it names is checked at *)
CheckedMessageBody ==
    { [tag |-> ConnectionMessageCode, body |-> one] : one \in CheckedConnectionMessage }
        \cup { [tag |-> EndOfTransmissionMessageCode, body |-> one] : one \in CheckedEndOfTransmissionMessage }
        \cup { [tag |-> CircuitAssuranceMessageCode, body |-> one] : one \in CheckedCircuitAssuranceMessage }
        \cup { [tag |-> GapSequenceMessageCode, body |-> one] : one \in CheckedGapSequenceMessage }
        \cup { [tag |-> SystemTimestampMessageCode, body |-> one] : one \in CheckedSystemTimestampMessage }
        \cup { [tag |-> OptionTradeMessageCode, body |-> one] : one \in CheckedOptionTradeMessage }
        \cup { [tag |-> ComplexOrderInstrumentTradeMessageCode, body |-> one] : one \in CheckedComplexOrderInstrumentTradeMessage }
        \cup { [tag |-> OptionRequestForQuoteMessageCode, body |-> one] : one \in CheckedOptionRequestForQuoteMessage }
        \cup { [tag |-> OptionQuoteMessageCode, body |-> one] : one \in CheckedOptionQuoteMessage }
        \cup { [tag |-> ComplexOrderQuoteMessageCode, body |-> one] : one \in CheckedComplexOrderQuoteMessage }
        \cup { [tag |-> OptionMarketDepthMessageCode, body |-> one] : one \in CheckedOptionMarketDepthMessage }
        \cup { [tag |-> ComplexOrderMarketDepthMessageCode, body |-> one] : one \in CheckedComplexOrderMarketDepthMessage }
        \cup { [tag |-> OptionTradeCancellationMessageCode, body |-> one] : one \in CheckedOptionTradeCancellationMessage }
        \cup { [tag |-> ComplexOrderTradeCancellationMessageCode, body |-> one] : one \in CheckedComplexOrderTradeCancellationMessage }
        \cup { [tag |-> OptionInstrumentKeysMessageCode, body |-> one] : one \in CheckedOptionInstrumentKeysMessage }
        \cup { [tag |-> ComplexOrderInstrumentKeysMessageCode, body |-> one] : one \in CheckedComplexOrderInstrumentKeysMessage }
        \cup { [tag |-> OptionSummaryMessageCode, body |-> one] : one \in CheckedOptionSummaryMessage }
        \cup { [tag |-> ComplexOrderSummaryMessageCode, body |-> one] : one \in CheckedComplexOrderSummaryMessage }
        \cup { [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfOptionsSummaryMessage }
        \cup { [tag |-> BeginningOfComplexOrderSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfComplexOrderSummaryMessage }
        \cup { [tag |-> GroupOpeningTimeMessageCode, body |-> one] : one \in CheckedGroupOpeningTimeMessage }
        \cup { [tag |-> GroupStatusMessageCode, body |-> one] : one \in CheckedGroupStatusMessage }
        \cup { [tag |-> ComplexOrderGroupStatusMessageCode, body |-> one] : one \in CheckedComplexOrderGroupStatusMessage }
        \cup { [tag |-> BulletinsMessageCode, body |-> one] : one \in CheckedBulletinsMessage }
        \cup { [tag |-> EndOfSalesMessageCode, body |-> one] : one \in CheckedEndOfSalesMessage }
        \cup { [tag |-> OptionImprovementProcessBeginningMessageCode, body |-> one] : one \in CheckedOptionImprovementProcessBeginningMessage }
        \cup { [tag |-> ComplexOrderImprovementProcessBeginningMessageMessageCode, body |-> one] : one \in CheckedComplexOrderImprovementProcessBeginningMessageMessage }
        \cup { [tag |-> MarketSheetInitialAndImprovementOrderMessageCode, body |-> one] : one \in CheckedMarketSheetInitialAndImprovementOrderMessage }
        \cup { [tag |-> ComplexOrderMarketSheetInitialAndImprovementOrderMessageCode, body |-> one] : one \in CheckedComplexOrderMarketSheetInitialAndImprovementOrderMessage }
        \cup { [tag |-> InitialAndImprovementOrderMessageCode, body |-> one] : one \in CheckedInitialAndImprovementOrderMessage }
        \cup { [tag |-> ComplexOrderInitialAndImprovementOrderMessageCode, body |-> one] : one \in CheckedComplexOrderInitialAndImprovementOrderMessage }

(***************************************************************************)
(* Sola Frame, closed by Sola Message End                                  *)
(***************************************************************************)

SolaFrame ==
    [ solaMessageStart : Sample(1),
      sequenceNumber   : Sample(9),
      messageBody      : MessageBody ]

EncodeSolaFrameBody(message) ==
    message.solaMessageStart
        \o message.sequenceNumber
        \o EncodeUIntBE(message.messageBody.tag, 2)
        \o EncodeMessageBody(message.messageBody)

(* Sola Message End closes the record, so it is written after the body it closes *)
EncodeSolaFrame(message) == EncodeSolaFrameBody(message) \o <<3>>

DecodeSolaFrameBody(bytes) ==
    LET solaMessageStart == ReadBytes(bytes, 1) IN IF ~solaMessageStart.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(solaMessageStart.rest, 9) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageType == ReadUIntBE(sequenceNumber.rest, 2) IN IF ~messageType.ok THEN Fail ELSE
    LET messageBody == DecodeMessageBody(messageType.value, messageType.rest) IN IF ~messageBody.ok THEN Fail ELSE
    Ok([ solaMessageStart |-> solaMessageStart.value,
         sequenceNumber   |-> sequenceNumber.value,
         messageBody      |-> messageBody.value ], messageBody.rest)

(* Sola Message End closes the record, so the body is the bytes ahead of the first one *)
DecodeSolaFrame(bytes) ==
    LET closed == ReadClosed(bytes, 3) IN IF ~closed.ok THEN Fail ELSE
    LET body == DecodeSolaFrameBody(closed.value)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, closed.rest)

ZeroSolaFrame ==
    [ solaMessageStart |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber   |-> [i \in 1 .. 9 |-> 0],
      messageBody      |-> ZeroMessageBody ]

(* Sola Frame at zero, then each field in turn at the values it is checked at *)
CheckedSolaFrame ==
    { ZeroSolaFrame }
        \cup { [ZeroSolaFrame EXCEPT !.solaMessageStart = one] : one \in Sample(1) }
        \cup { [ZeroSolaFrame EXCEPT !.sequenceNumber = one] : one \in Sample(9) }
        \cup { [ZeroSolaFrame EXCEPT !.messageBody = one] : one \in CheckedMessageBody }

(* A run of Sola Frame, written one after another *)
RECURSIVE EncodeSolaFrameList(_)
EncodeSolaFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSolaFrame(Head(messages)) \o EncodeSolaFrameList(Tail(messages))

(* As many Sola Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadSolaFrameAll(_)
ReadSolaFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeSolaFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSolaFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Sola Frame of each kind, for the lists that carry them *)
OneSolaFrame ==
    { [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ConnectionMessageCode, body |-> ZeroConnectionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> EndOfTransmissionMessageCode, body |-> ZeroEndOfTransmissionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> CircuitAssuranceMessageCode, body |-> ZeroCircuitAssuranceMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> GapSequenceMessageCode, body |-> ZeroGapSequenceMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SystemTimestampMessageCode, body |-> ZeroSystemTimestampMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionTradeMessageCode, body |-> ZeroOptionTradeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderInstrumentTradeMessageCode, body |-> ZeroComplexOrderInstrumentTradeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionRequestForQuoteMessageCode, body |-> ZeroOptionRequestForQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionQuoteMessageCode, body |-> ZeroOptionQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderQuoteMessageCode, body |-> ZeroComplexOrderQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionMarketDepthMessageCode, body |-> ZeroOptionMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderMarketDepthMessageCode, body |-> ZeroComplexOrderMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionTradeCancellationMessageCode, body |-> ZeroOptionTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderTradeCancellationMessageCode, body |-> ZeroComplexOrderTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionInstrumentKeysMessageCode, body |-> ZeroOptionInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderInstrumentKeysMessageCode, body |-> ZeroComplexOrderInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionSummaryMessageCode, body |-> ZeroOptionSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderSummaryMessageCode, body |-> ZeroComplexOrderSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> ZeroBeginningOfOptionsSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfComplexOrderSummaryMessageCode, body |-> ZeroBeginningOfComplexOrderSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> GroupOpeningTimeMessageCode, body |-> ZeroGroupOpeningTimeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> GroupStatusMessageCode, body |-> ZeroGroupStatusMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderGroupStatusMessageCode, body |-> ZeroComplexOrderGroupStatusMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BulletinsMessageCode, body |-> ZeroBulletinsMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> EndOfSalesMessageCode, body |-> ZeroEndOfSalesMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionImprovementProcessBeginningMessageCode, body |-> ZeroOptionImprovementProcessBeginningMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderImprovementProcessBeginningMessageMessageCode, body |-> ZeroComplexOrderImprovementProcessBeginningMessageMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> MarketSheetInitialAndImprovementOrderMessageCode, body |-> ZeroMarketSheetInitialAndImprovementOrderMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderMarketSheetInitialAndImprovementOrderMessageCode, body |-> ZeroComplexOrderMarketSheetInitialAndImprovementOrderMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InitialAndImprovementOrderMessageCode, body |-> ZeroInitialAndImprovementOrderMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> ComplexOrderInitialAndImprovementOrderMessageCode, body |-> ZeroComplexOrderInitialAndImprovementOrderMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ solaFrame : SampleLists(OneSolaFrame) ]

EncodePacket(message) ==
    EncodeSolaFrameList(message.solaFrame)

DecodePacket(bytes) ==
    LET solaFrame == ReadSolaFrameAll(bytes) IN IF ~solaFrame.ok THEN Fail ELSE
    Ok([ solaFrame |-> solaFrame.value ], solaFrame.rest)

ZeroPacket ==
    [ solaFrame |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.solaFrame = one] : one \in SampleLists(OneSolaFrame) }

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

(* Every Option Classes Requested decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionClassesRequested ==
    \A message \in CheckedOptionClassesRequested :
        LET read == DecodeOptionClassesRequested(EncodeOptionClassesRequested(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Connection Message decodes back to what was encoded, and leaves nothing over *)
RoundTripConnectionMessage ==
    \A message \in CheckedConnectionMessage :
        LET read == DecodeConnectionMessage(EncodeConnectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Transmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTransmissionMessage ==
    \A message \in CheckedEndOfTransmissionMessage :
        LET read == DecodeEndOfTransmissionMessage(EncodeEndOfTransmissionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Circuit Assurance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCircuitAssuranceMessage ==
    \A message \in CheckedCircuitAssuranceMessage :
        LET read == DecodeCircuitAssuranceMessage(EncodeCircuitAssuranceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Gap Sequence Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGapSequenceMessage ==
    \A message \in CheckedGapSequenceMessage :
        LET read == DecodeGapSequenceMessage(EncodeGapSequenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Timestamp Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemTimestampMessage ==
    \A message \in CheckedSystemTimestampMessage :
        LET read == DecodeSystemTimestampMessage(EncodeSystemTimestampMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription ==
    \A message \in CheckedInstrumentDescription :
        LET read == DecodeInstrumentDescription(EncodeInstrumentDescription(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeMessage ==
    \A message \in CheckedOptionTradeMessage :
        LET read == DecodeOptionTradeMessage(EncodeOptionTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Instrument Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderInstrumentTradeMessage ==
    \A message \in CheckedComplexOrderInstrumentTradeMessage :
        LET read == DecodeComplexOrderInstrumentTradeMessage(EncodeComplexOrderInstrumentTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription2 ==
    \A message \in CheckedInstrumentDescription2 :
        LET read == DecodeInstrumentDescription2(EncodeInstrumentDescription2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Request For Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionRequestForQuoteMessage ==
    \A message \in CheckedOptionRequestForQuoteMessage :
        LET read == DecodeOptionRequestForQuoteMessage(EncodeOptionRequestForQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription3 ==
    \A message \in CheckedInstrumentDescription3 :
        LET read == DecodeInstrumentDescription3(EncodeInstrumentDescription3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionQuoteMessage ==
    \A message \in CheckedOptionQuoteMessage :
        LET read == DecodeOptionQuoteMessage(EncodeOptionQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderQuoteMessage ==
    \A message \in CheckedComplexOrderQuoteMessage :
        LET read == DecodeComplexOrderQuoteMessage(EncodeComplexOrderQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription4 ==
    \A message \in CheckedInstrumentDescription4 :
        LET read == DecodeInstrumentDescription4(EncodeInstrumentDescription4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Depth Level decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDepthLevel ==
    \A message \in CheckedMarketDepthLevel :
        LET read == DecodeMarketDepthLevel(EncodeMarketDepthLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Market Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionMarketDepthMessage ==
    \A message \in CheckedOptionMarketDepthMessage :
        LET read == DecodeOptionMarketDepthMessage(EncodeOptionMarketDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Market Depth Level decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexMarketDepthLevel ==
    \A message \in CheckedComplexMarketDepthLevel :
        LET read == DecodeComplexMarketDepthLevel(EncodeComplexMarketDepthLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Market Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderMarketDepthMessage ==
    \A message \in CheckedComplexOrderMarketDepthMessage :
        LET read == DecodeComplexOrderMarketDepthMessage(EncodeComplexOrderMarketDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription5 ==
    \A message \in CheckedInstrumentDescription5 :
        LET read == DecodeInstrumentDescription5(EncodeInstrumentDescription5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeCancellationMessage ==
    \A message \in CheckedOptionTradeCancellationMessage :
        LET read == DecodeOptionTradeCancellationMessage(EncodeOptionTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderTradeCancellationMessage ==
    \A message \in CheckedComplexOrderTradeCancellationMessage :
        LET read == DecodeComplexOrderTradeCancellationMessage(EncodeComplexOrderTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription6 ==
    \A message \in CheckedInstrumentDescription6 :
        LET read == DecodeInstrumentDescription6(EncodeInstrumentDescription6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Flow Indicator decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketFlowIndicator ==
    \A message \in CheckedMarketFlowIndicator :
        LET read == DecodeMarketFlowIndicator(EncodeMarketFlowIndicator(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Marker decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionMarker ==
    \A message \in CheckedOptionMarker :
        LET read == DecodeOptionMarker(EncodeOptionMarker(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionInstrumentKeysMessage ==
    \A message \in CheckedOptionInstrumentKeysMessage :
        LET read == DecodeOptionInstrumentKeysMessage(EncodeOptionInstrumentKeysMessage(message))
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

(* Every Complex Order Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderInstrumentKeysMessage ==
    \A message \in CheckedComplexOrderInstrumentKeysMessage :
        LET read == DecodeComplexOrderInstrumentKeysMessage(EncodeComplexOrderInstrumentKeysMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription7 ==
    \A message \in CheckedInstrumentDescription7 :
        LET read == DecodeInstrumentDescription7(EncodeInstrumentDescription7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Marker decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionMarker2 ==
    \A message \in CheckedOptionMarker2 :
        LET read == DecodeOptionMarker2(EncodeOptionMarker2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSummaryMessage ==
    \A message \in CheckedOptionSummaryMessage :
        LET read == DecodeOptionSummaryMessage(EncodeOptionSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderSummaryMessage ==
    \A message \in CheckedComplexOrderSummaryMessage :
        LET read == DecodeComplexOrderSummaryMessage(EncodeComplexOrderSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Beginning Of Options Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfOptionsSummaryMessage ==
    \A message \in CheckedBeginningOfOptionsSummaryMessage :
        LET read == DecodeBeginningOfOptionsSummaryMessage(EncodeBeginningOfOptionsSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Beginning Of Complex Order Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfComplexOrderSummaryMessage ==
    \A message \in CheckedBeginningOfComplexOrderSummaryMessage :
        LET read == DecodeBeginningOfComplexOrderSummaryMessage(EncodeBeginningOfComplexOrderSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Group Opening Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupOpeningTimeMessage ==
    \A message \in CheckedGroupOpeningTimeMessage :
        LET read == DecodeGroupOpeningTimeMessage(EncodeGroupOpeningTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Group Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupStatusMessage ==
    \A message \in CheckedGroupStatusMessage :
        LET read == DecodeGroupStatusMessage(EncodeGroupStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Group Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderGroupStatusMessage ==
    \A message \in CheckedComplexOrderGroupStatusMessage :
        LET read == DecodeComplexOrderGroupStatusMessage(EncodeComplexOrderGroupStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulletins Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBulletinsMessage ==
    \A message \in CheckedBulletinsMessage :
        LET read == DecodeBulletinsMessage(EncodeBulletinsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Sales Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSalesMessage ==
    \A message \in CheckedEndOfSalesMessage :
        LET read == DecodeEndOfSalesMessage(EncodeEndOfSalesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription8 ==
    \A message \in CheckedInstrumentDescription8 :
        LET read == DecodeInstrumentDescription8(EncodeInstrumentDescription8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Improvement Process Beginning Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionImprovementProcessBeginningMessage ==
    \A message \in CheckedOptionImprovementProcessBeginningMessage :
        LET read == DecodeOptionImprovementProcessBeginningMessage(EncodeOptionImprovementProcessBeginningMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Improvement Process Beginning Message Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderImprovementProcessBeginningMessageMessage ==
    \A message \in CheckedComplexOrderImprovementProcessBeginningMessageMessage :
        LET read == DecodeComplexOrderImprovementProcessBeginningMessageMessage(EncodeComplexOrderImprovementProcessBeginningMessageMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription9 ==
    \A message \in CheckedInstrumentDescription9 :
        LET read == DecodeInstrumentDescription9(EncodeInstrumentDescription9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Sheet Initial And Improvement Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSheetInitialAndImprovementOrderMessage ==
    \A message \in CheckedMarketSheetInitialAndImprovementOrderMessage :
        LET read == DecodeMarketSheetInitialAndImprovementOrderMessage(EncodeMarketSheetInitialAndImprovementOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Market Sheet Initial And Improvement Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderMarketSheetInitialAndImprovementOrderMessage ==
    \A message \in CheckedComplexOrderMarketSheetInitialAndImprovementOrderMessage :
        LET read == DecodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(EncodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Description decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDescription10 ==
    \A message \in CheckedInstrumentDescription10 :
        LET read == DecodeInstrumentDescription10(EncodeInstrumentDescription10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Initial And Improvement Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInitialAndImprovementOrderMessage ==
    \A message \in CheckedInitialAndImprovementOrderMessage :
        LET read == DecodeInitialAndImprovementOrderMessage(EncodeInitialAndImprovementOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Order Initial And Improvement Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOrderInitialAndImprovementOrderMessage ==
    \A message \in CheckedComplexOrderInitialAndImprovementOrderMessage :
        LET read == DecodeComplexOrderInitialAndImprovementOrderMessage(EncodeComplexOrderInitialAndImprovementOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sola Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripSolaFrame ==
    \A message \in CheckedSolaFrame :
        LET read == DecodeSolaFrame(EncodeSolaFrame(message))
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

(* A Message Body is selected by the Message Type it is written under *)
SelectsMessageBody ==
    \A message \in CheckedMessageBody :
        LET sent == EncodeMessageBody(message)
            read == DecodeMessageBody(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* No Sola Frame writes the Sola Message End that closes it inside its own body, so *)
(* the first one found is the end of the record. Checked over the messages below, which *)
(* is weaker than a proof that none could. *)
ClosesSolaFrame ==
    \A message \in CheckedSolaFrame :
        LET body == EncodeSolaFrameBody(message)
        IN  \A i \in 1 .. Len(body) : body[i] # 3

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
(* A byte of 3 would end what holds it, so it is written 128 further round *)
Placed(first, width) ==
    [index \in 1 .. width |->
        LET held == (first + index - 1) % 256
        IN  IF held \in {3} THEN (held + 128) % 256 ELSE held]

(* Option Classes Requested laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionClassesRequested ==
    << [ value |-> [ rootSymbol |-> Placed(1, 6) ],
         sent  |-> Placed(1, 6) ] >>

(* Option Classes Requested writes every byte where the model places it, and reads it from there *)
LayoutOptionClassesRequested ==
    \A at \in DOMAIN LaidOptionClassesRequested :
        LET laid == LaidOptionClassesRequested[at]
            read == DecodeOptionClassesRequested(laid.sent)
        IN  /\ EncodeOptionClassesRequested(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Connection Message laid out: what each field holds, and the bytes the model sends it as *)
LaidConnectionMessage ==
    << [ value |-> [ resetSequence          |-> Placed(1, 10),
                     systemDefault          |-> Placed(11, 1),
                     systemValue            |-> Placed(12, 1),
                     typeOfMarketData       |-> Placed(13, 1),
                     complexOrder           |-> Placed(14, 1),
                     marketSummaries        |-> Placed(15, 1),
                     gapControl             |-> Placed(16, 1),
                     hsvfProtocol           |-> Placed(17, 2),
                     optionClassesRequested |-> <<LaidOptionClassesRequested[1].value, LaidOptionClassesRequested[1].value>> ],
         sent  |-> Placed(1, 18) \o <<48, 48, 50>> \o LaidOptionClassesRequested[1].sent \o LaidOptionClassesRequested[1].sent ] >>

(* Connection Message writes every byte where the model places it, and reads it from there *)
LayoutConnectionMessage ==
    \A at \in DOMAIN LaidConnectionMessage :
        LET laid == LaidConnectionMessage[at]
            read == DecodeConnectionMessage(laid.sent)
        IN  /\ EncodeConnectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Transmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTransmissionMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1),
                     time       |-> Placed(2, 6) ],
         sent  |-> Placed(1, 7) ] >>

(* End Of Transmission Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTransmissionMessage ==
    \A at \in DOMAIN LaidEndOfTransmissionMessage :
        LET laid == LaidEndOfTransmissionMessage[at]
            read == DecodeEndOfTransmissionMessage(laid.sent)
        IN  /\ EncodeEndOfTransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Circuit Assurance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCircuitAssuranceMessage ==
    << [ value |-> [ time |-> Placed(1, 6) ],
         sent  |-> Placed(1, 6) ] >>

(* Circuit Assurance Message writes every byte where the model places it, and reads it from there *)
LayoutCircuitAssuranceMessage ==
    \A at \in DOMAIN LaidCircuitAssuranceMessage :
        LET laid == LaidCircuitAssuranceMessage[at]
            read == DecodeCircuitAssuranceMessage(laid.sent)
        IN  /\ EncodeCircuitAssuranceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Gap Sequence Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGapSequenceMessage ==
    << [ value |-> [ sequenceNumbersSkipped |-> Placed(1, 9) ],
         sent  |-> Placed(1, 9) ] >>

(* Gap Sequence Message writes every byte where the model places it, and reads it from there *)
LayoutGapSequenceMessage ==
    \A at \in DOMAIN LaidGapSequenceMessage :
        LET laid == LaidGapSequenceMessage[at]
            read == DecodeGapSequenceMessage(laid.sent)
        IN  /\ EncodeGapSequenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Timestamp Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemTimestampMessage ==
    << [ value |-> [ tradingEngineTimestamp |-> Placed(1, 9) ],
         sent  |-> Placed(1, 9) ] >>

(* System Timestamp Message writes every byte where the model places it, and reads it from there *)
LayoutSystemTimestampMessage ==
    \A at \in DOMAIN LaidSystemTimestampMessage :
        LET laid == LaidSystemTimestampMessage[at]
            read == DecodeSystemTimestampMessage(laid.sent)
        IN  /\ EncodeSystemTimestampMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription ==
    \A at \in DOMAIN LaidInstrumentDescription :
        LET laid == LaidInstrumentDescription[at]
            read == DecodeInstrumentDescription(laid.sent)
        IN  /\ EncodeInstrumentDescription(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeMessage ==
    << [ value |-> [ exchangeId                  |-> Placed(1, 1),
                     instrumentDescription       |-> LaidInstrumentDescription[1].value,
                     volume                      |-> Placed(22, 8),
                     tradePrice                  |-> Placed(30, 6),
                     tradePriceFractionIndicator |-> Placed(36, 1),
                     netChangeSign               |-> Placed(37, 1),
                     netChange                   |-> Placed(38, 6),
                     netChangeFractionIndicator  |-> Placed(44, 1),
                     filler6                     |-> Placed(45, 6),
                     timestamp                   |-> Placed(51, 6),
                     openInterest                |-> Placed(57, 7),
                     filler1                     |-> Placed(64, 1),
                     priceIndicatorMarker        |-> Placed(65, 1) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription[1].sent \o Placed(22, 44) ] >>

(* Option Trade Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeMessage ==
    \A at \in DOMAIN LaidOptionTradeMessage :
        LET laid == LaidOptionTradeMessage[at]
            read == DecodeOptionTradeMessage(laid.sent)
        IN  /\ EncodeOptionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Instrument Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderInstrumentTradeMessage ==
    << [ value |-> [ exchangeId                   |-> Placed(1, 1),
                     complexOrderInstrumentSymbol |-> Placed(2, 30),
                     volume                       |-> Placed(32, 8),
                     tradePriceSign               |-> Placed(40, 1),
                     tradePrice                   |-> Placed(41, 6),
                     tradePriceFractionIndicator  |-> Placed(47, 1),
                     netChangeSign                |-> Placed(48, 1),
                     netChange                    |-> Placed(49, 6),
                     netChangeFractionIndicator   |-> Placed(55, 1),
                     filler6                      |-> Placed(56, 6),
                     timestamp                    |-> Placed(62, 6),
                     priceIndicatorMarker         |-> Placed(68, 1) ],
         sent  |-> Placed(1, 68) ] >>

(* Complex Order Instrument Trade Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderInstrumentTradeMessage ==
    \A at \in DOMAIN LaidComplexOrderInstrumentTradeMessage :
        LET laid == LaidComplexOrderInstrumentTradeMessage[at]
            read == DecodeComplexOrderInstrumentTradeMessage(laid.sent)
        IN  /\ EncodeComplexOrderInstrumentTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription2 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription2 ==
    \A at \in DOMAIN LaidInstrumentDescription2 :
        LET laid == LaidInstrumentDescription2[at]
            read == DecodeInstrumentDescription2(laid.sent)
        IN  /\ EncodeInstrumentDescription2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Request For Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionRequestForQuoteMessage ==
    << [ value |-> [ exchangeId            |-> Placed(1, 1),
                     instrumentDescription |-> LaidInstrumentDescription2[1].value,
                     requestedSize         |-> Placed(22, 8) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription2[1].sent \o Placed(22, 8) ] >>

(* Option Request For Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOptionRequestForQuoteMessage ==
    \A at \in DOMAIN LaidOptionRequestForQuoteMessage :
        LET laid == LaidOptionRequestForQuoteMessage[at]
            read == DecodeOptionRequestForQuoteMessage(laid.sent)
        IN  /\ EncodeOptionRequestForQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription3 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription3 ==
    \A at \in DOMAIN LaidInstrumentDescription3 :
        LET laid == LaidInstrumentDescription3[at]
            read == DecodeInstrumentDescription3(laid.sent)
        IN  /\ EncodeInstrumentDescription3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionQuoteMessage ==
    << [ value |-> [ exchangeId                |-> Placed(1, 1),
                     instrumentDescription     |-> LaidInstrumentDescription3[1].value,
                     bidPriceQuoteNumeric      |-> Placed(22, 6),
                     bidPriceFractionIndicator |-> Placed(28, 1),
                     bidSize                   |-> Placed(29, 5),
                     askPriceQuoteNumeric      |-> Placed(34, 6),
                     askPriceFractionIndicator |-> Placed(40, 1),
                     askSize                   |-> Placed(41, 5),
                     filler1                   |-> Placed(46, 1),
                     instrumentStatusMarker    |-> Placed(47, 1),
                     publicCustomerBidSize     |-> Placed(48, 5),
                     publicCustomerAskSize     |-> Placed(53, 5) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription3[1].sent \o Placed(22, 36) ] >>

(* Option Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOptionQuoteMessage ==
    \A at \in DOMAIN LaidOptionQuoteMessage :
        LET laid == LaidOptionQuoteMessage[at]
            read == DecodeOptionQuoteMessage(laid.sent)
        IN  /\ EncodeOptionQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderQuoteMessage ==
    << [ value |-> [ exchangeId                   |-> Placed(1, 1),
                     complexOrderInstrumentSymbol |-> Placed(2, 30),
                     bidPriceSign                 |-> Placed(32, 1),
                     bidPriceQuoteNumeric         |-> Placed(33, 6),
                     bidPriceFractionIndicator    |-> Placed(39, 1),
                     bidSize                      |-> Placed(40, 5),
                     askPriceSign                 |-> Placed(45, 1),
                     askPriceQuoteNumeric         |-> Placed(46, 6),
                     askPriceFractionIndicator    |-> Placed(52, 1),
                     askSize                      |-> Placed(53, 5),
                     instrumentStatusMarker       |-> Placed(58, 1),
                     publicCustomerBidSize        |-> Placed(59, 5),
                     publicCustomerAskSize        |-> Placed(64, 5) ],
         sent  |-> Placed(1, 68) ] >>

(* Complex Order Quote Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderQuoteMessage ==
    \A at \in DOMAIN LaidComplexOrderQuoteMessage :
        LET laid == LaidComplexOrderQuoteMessage[at]
            read == DecodeComplexOrderQuoteMessage(laid.sent)
        IN  /\ EncodeComplexOrderQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription4 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription4 ==
    \A at \in DOMAIN LaidInstrumentDescription4 :
        LET laid == LaidInstrumentDescription4[at]
            read == DecodeInstrumentDescription4(laid.sent)
        IN  /\ EncodeInstrumentDescription4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Depth Level laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDepthLevel ==
    << [ value |-> [ levelOfMarketDepth        |-> Placed(1, 1),
                     bidPriceQuoteNumeric      |-> Placed(2, 6),
                     bidPriceFractionIndicator |-> Placed(8, 1),
                     bidSize                   |-> Placed(9, 5),
                     numberOfBidOrders         |-> Placed(14, 2),
                     askPriceQuoteNumeric      |-> Placed(16, 6),
                     askPriceFractionIndicator |-> Placed(22, 1),
                     askSize                   |-> Placed(23, 5),
                     numberOfAskOrders         |-> Placed(28, 2) ],
         sent  |-> Placed(1, 29) ] >>

(* Market Depth Level writes every byte where the model places it, and reads it from there *)
LayoutMarketDepthLevel ==
    \A at \in DOMAIN LaidMarketDepthLevel :
        LET laid == LaidMarketDepthLevel[at]
            read == DecodeMarketDepthLevel(laid.sent)
        IN  /\ EncodeMarketDepthLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarketDepthMessage ==
    << [ value |-> [ exchangeId             |-> Placed(1, 1),
                     instrumentDescription  |-> LaidInstrumentDescription4[1].value,
                     instrumentStatusMarker |-> Placed(22, 1),
                     marketDepthLevel       |-> <<LaidMarketDepthLevel[1].value, LaidMarketDepthLevel[1].value>> ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription4[1].sent \o Placed(22, 1) \o <<50>> \o LaidMarketDepthLevel[1].sent \o LaidMarketDepthLevel[1].sent ] >>

(* Option Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutOptionMarketDepthMessage ==
    \A at \in DOMAIN LaidOptionMarketDepthMessage :
        LET laid == LaidOptionMarketDepthMessage[at]
            read == DecodeOptionMarketDepthMessage(laid.sent)
        IN  /\ EncodeOptionMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Market Depth Level laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexMarketDepthLevel ==
    << [ value |-> [ levelOfMarketDepth        |-> Placed(1, 1),
                     bidPriceSign              |-> Placed(2, 1),
                     bidPriceQuoteNumeric      |-> Placed(3, 6),
                     bidPriceFractionIndicator |-> Placed(9, 1),
                     bidSize                   |-> Placed(10, 5),
                     numberOfBidOrders         |-> Placed(15, 2),
                     askPriceSign              |-> Placed(17, 1),
                     askPriceQuoteNumeric      |-> Placed(18, 6),
                     askPriceFractionIndicator |-> Placed(24, 1),
                     askSize                   |-> Placed(25, 5),
                     numberOfAskOrders         |-> Placed(30, 2) ],
         sent  |-> Placed(1, 31) ] >>

(* Complex Market Depth Level writes every byte where the model places it, and reads it from there *)
LayoutComplexMarketDepthLevel ==
    \A at \in DOMAIN LaidComplexMarketDepthLevel :
        LET laid == LaidComplexMarketDepthLevel[at]
            read == DecodeComplexMarketDepthLevel(laid.sent)
        IN  /\ EncodeComplexMarketDepthLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderMarketDepthMessage ==
    << [ value |-> [ exchangeId                   |-> Placed(1, 1),
                     complexOrderInstrumentSymbol |-> Placed(2, 30),
                     instrumentStatusMarker       |-> Placed(32, 1),
                     complexMarketDepthLevel      |-> <<LaidComplexMarketDepthLevel[1].value, LaidComplexMarketDepthLevel[1].value>> ],
         sent  |-> Placed(1, 32) \o <<50>> \o LaidComplexMarketDepthLevel[1].sent \o LaidComplexMarketDepthLevel[1].sent ] >>

(* Complex Order Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderMarketDepthMessage ==
    \A at \in DOMAIN LaidComplexOrderMarketDepthMessage :
        LET laid == LaidComplexOrderMarketDepthMessage[at]
            read == DecodeComplexOrderMarketDepthMessage(laid.sent)
        IN  /\ EncodeComplexOrderMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription5 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription5 ==
    \A at \in DOMAIN LaidInstrumentDescription5 :
        LET laid == LaidInstrumentDescription5[at]
            read == DecodeInstrumentDescription5(laid.sent)
        IN  /\ EncodeInstrumentDescription5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeCancellationMessage ==
    << [ value |-> [ exchangeId                  |-> Placed(1, 1),
                     instrumentDescription       |-> LaidInstrumentDescription5[1].value,
                     volume                      |-> Placed(22, 8),
                     tradePrice                  |-> Placed(30, 6),
                     tradePriceFractionIndicator |-> Placed(36, 1),
                     filler6                     |-> Placed(37, 6),
                     timestamp                   |-> Placed(43, 6),
                     openInterest                |-> Placed(49, 7),
                     filler1                     |-> Placed(56, 1),
                     priceIndicatorMarker        |-> Placed(57, 1) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription5[1].sent \o Placed(22, 36) ] >>

(* Option Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeCancellationMessage ==
    \A at \in DOMAIN LaidOptionTradeCancellationMessage :
        LET laid == LaidOptionTradeCancellationMessage[at]
            read == DecodeOptionTradeCancellationMessage(laid.sent)
        IN  /\ EncodeOptionTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderTradeCancellationMessage ==
    << [ value |-> [ exchangeId                   |-> Placed(1, 1),
                     complexOrderInstrumentSymbol |-> Placed(2, 30),
                     volume                       |-> Placed(32, 8),
                     tradePriceSign               |-> Placed(40, 1),
                     tradePrice                   |-> Placed(41, 6),
                     tradePriceFractionIndicator  |-> Placed(47, 1),
                     filler6                      |-> Placed(48, 6),
                     timestamp                    |-> Placed(54, 6),
                     priceIndicatorMarker         |-> Placed(60, 1) ],
         sent  |-> Placed(1, 60) ] >>

(* Complex Order Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderTradeCancellationMessage ==
    \A at \in DOMAIN LaidComplexOrderTradeCancellationMessage :
        LET laid == LaidComplexOrderTradeCancellationMessage[at]
            read == DecodeComplexOrderTradeCancellationMessage(laid.sent)
        IN  /\ EncodeComplexOrderTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription6 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription6 ==
    \A at \in DOMAIN LaidInstrumentDescription6 :
        LET laid == LaidInstrumentDescription6[at]
            read == DecodeInstrumentDescription6(laid.sent)
        IN  /\ EncodeInstrumentDescription6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Flow Indicator laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketFlowIndicator ==
    << [ value |-> [ typeOfInstrument |-> Placed(1, 1),
                     typeOfUnderlying |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* Market Flow Indicator writes every byte where the model places it, and reads it from there *)
LayoutMarketFlowIndicator ==
    \A at \in DOMAIN LaidMarketFlowIndicator :
        LET laid == LaidMarketFlowIndicator[at]
            read == DecodeMarketFlowIndicator(laid.sent)
        IN  /\ EncodeMarketFlowIndicator(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Marker laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarker ==
    << [ value |-> [ typeOfMarket  |-> Placed(1, 1),
                     typeOfOptions |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* Option Marker writes every byte where the model places it, and reads it from there *)
LayoutOptionMarker ==
    \A at \in DOMAIN LaidOptionMarker :
        LET laid == LaidOptionMarker[at]
            read == DecodeOptionMarker(laid.sent)
        IN  /\ EncodeOptionMarker(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionInstrumentKeysMessage ==
    << [ value |-> [ exchangeId                             |-> Placed(1, 1),
                     instrumentDescription                  |-> LaidInstrumentDescription6[1].value,
                     strikePriceCurrency                    |-> Placed(22, 3),
                     maximumNumberOfContractsPerOrder       |-> Placed(25, 6),
                     minimumNumberOfContractsPerOrder       |-> Placed(31, 6),
                     maximumThresholdPrice                  |-> Placed(37, 6),
                     maximumThresholdPriceFractionIndicator |-> Placed(43, 1),
                     minimumThresholdPrice                  |-> Placed(44, 6),
                     minimumThresholdPriceFractionIndicator |-> Placed(50, 1),
                     tickIncrement                          |-> Placed(51, 6),
                     tickIncrementFractionIndicator         |-> Placed(57, 1),
                     optionType                             |-> Placed(58, 1),
                     marketFlowIndicator                    |-> LaidMarketFlowIndicator[1].value,
                     groupInstrument                        |-> Placed(61, 2),
                     instrument                             |-> Placed(63, 4),
                     instrumentExternalCode                 |-> Placed(67, 30),
                     optionMarker                           |-> LaidOptionMarker[1].value,
                     underlyingSymbolRoot                   |-> Placed(99, 10) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription6[1].sent \o Placed(22, 37) \o LaidMarketFlowIndicator[1].sent \o Placed(61, 36) \o LaidOptionMarker[1].sent \o Placed(99, 10) ] >>

(* Option Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutOptionInstrumentKeysMessage ==
    \A at \in DOMAIN LaidOptionInstrumentKeysMessage :
        LET laid == LaidOptionInstrumentKeysMessage[at]
            read == DecodeOptionInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeOptionInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentLeg ==
    << [ value |-> [ legRatioSign |-> Placed(1, 1),
                     legRatio     |-> Placed(2, 8),
                     legSymbol    |-> Placed(10, 30) ],
         sent  |-> Placed(1, 39) ] >>

(* Instrument Leg writes every byte where the model places it, and reads it from there *)
LayoutInstrumentLeg ==
    \A at \in DOMAIN LaidInstrumentLeg :
        LET laid == LaidInstrumentLeg[at]
            read == DecodeInstrumentLeg(laid.sent)
        IN  /\ EncodeInstrumentLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderInstrumentKeysMessage ==
    << [ value |-> [ exchangeId                         |-> Placed(1, 1),
                     complexOrderInstrumentSymbol       |-> Placed(2, 30),
                     expiryYear                         |-> Placed(32, 2),
                     deliveryMonth                      |-> Placed(34, 1),
                     expiryDay                          |-> Placed(35, 2),
                     maxNumberOfContractsPerOrder       |-> Placed(37, 6),
                     minNumberOfContractsPerOrder       |-> Placed(43, 6),
                     maxThresholdPriceSign              |-> Placed(49, 1),
                     maxThresholdPrice                  |-> Placed(50, 6),
                     maxThresholdPriceFractionIndicator |-> Placed(56, 1),
                     minThresholdPriceSign              |-> Placed(57, 1),
                     minThresholdPrice                  |-> Placed(58, 6),
                     minThresholdPriceFractionIndicator |-> Placed(64, 1),
                     tickIncrement                      |-> Placed(65, 6),
                     tickIncrementFractionIndicator     |-> Placed(71, 1),
                     filler2                            |-> Placed(72, 2),
                     group                              |-> Placed(74, 2),
                     instrument                         |-> Placed(76, 4),
                     instrumentExternalCode             |-> Placed(80, 30),
                     complexOrderInstrumentAllowImplied |-> Placed(110, 1),
                     instrumentLeg                      |-> <<LaidInstrumentLeg[1].value, LaidInstrumentLeg[1].value>> ],
         sent  |-> Placed(1, 110) \o <<48, 50>> \o LaidInstrumentLeg[1].sent \o LaidInstrumentLeg[1].sent ] >>

(* Complex Order Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderInstrumentKeysMessage ==
    \A at \in DOMAIN LaidComplexOrderInstrumentKeysMessage :
        LET laid == LaidComplexOrderInstrumentKeysMessage[at]
            read == DecodeComplexOrderInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeComplexOrderInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription7 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription7 ==
    \A at \in DOMAIN LaidInstrumentDescription7 :
        LET laid == LaidInstrumentDescription7[at]
            read == DecodeInstrumentDescription7(laid.sent)
        IN  /\ EncodeInstrumentDescription7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Marker laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarker2 ==
    << [ value |-> [ typeOfMarket  |-> Placed(1, 1),
                     typeOfOptions |-> Placed(2, 1) ],
         sent  |-> Placed(1, 2) ] >>

(* Option Marker writes every byte where the model places it, and reads it from there *)
LayoutOptionMarker2 ==
    \A at \in DOMAIN LaidOptionMarker2 :
        LET laid == LaidOptionMarker2[at]
            read == DecodeOptionMarker2(laid.sent)
        IN  /\ EncodeOptionMarker2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSummaryMessage ==
    << [ value |-> [ exchangeId                      |-> Placed(1, 1),
                     instrumentDescription           |-> LaidInstrumentDescription7[1].value,
                     bidPrice                        |-> Placed(22, 6),
                     bidPriceFractionIndicator       |-> Placed(28, 1),
                     bidSize                         |-> Placed(29, 5),
                     askPrice                        |-> Placed(34, 6),
                     askPriceFractionIndicator       |-> Placed(40, 1),
                     askSize                         |-> Placed(41, 5),
                     lastPrice                       |-> Placed(46, 6),
                     lastPriceFractionIndicator      |-> Placed(52, 1),
                     openInterest                    |-> Placed(53, 7),
                     tick                            |-> Placed(60, 1),
                     volume                          |-> Placed(61, 8),
                     netChangeSign                   |-> Placed(69, 1),
                     netChange                       |-> Placed(70, 6),
                     netChangeFractionIndicator      |-> Placed(76, 1),
                     openPrice                       |-> Placed(77, 6),
                     openPriceFractionIndicator      |-> Placed(83, 1),
                     highPrice                       |-> Placed(84, 6),
                     highPriceFractionIndicator      |-> Placed(90, 1),
                     lowPrice                        |-> Placed(91, 6),
                     lowPriceFractionIndicator       |-> Placed(97, 1),
                     optionMarker                    |-> LaidOptionMarker2[1].value,
                     underlyingSymbol                |-> Placed(100, 10),
                     referencePrice                  |-> Placed(110, 6),
                     referencePriceFractionIndicator |-> Placed(116, 1) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription7[1].sent \o Placed(22, 76) \o LaidOptionMarker2[1].sent \o Placed(100, 17) ] >>

(* Option Summary Message writes every byte where the model places it, and reads it from there *)
LayoutOptionSummaryMessage ==
    \A at \in DOMAIN LaidOptionSummaryMessage :
        LET laid == LaidOptionSummaryMessage[at]
            read == DecodeOptionSummaryMessage(laid.sent)
        IN  /\ EncodeOptionSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderSummaryMessage ==
    << [ value |-> [ exchangeId                   |-> Placed(1, 1),
                     complexOrderInstrumentSymbol |-> Placed(2, 30),
                     bidPriceSign                 |-> Placed(32, 1),
                     bidPrice                     |-> Placed(33, 6),
                     bidPriceFractionIndicator    |-> Placed(39, 1),
                     bidSize                      |-> Placed(40, 5),
                     askPriceSign                 |-> Placed(45, 1),
                     askPrice                     |-> Placed(46, 6),
                     askPriceFractionIndicator    |-> Placed(52, 1),
                     askSize                      |-> Placed(53, 5),
                     lastPriceSign                |-> Placed(58, 1),
                     lastPrice                    |-> Placed(59, 6),
                     lastPriceFractionIndicator   |-> Placed(65, 1),
                     openPriceSign                |-> Placed(66, 1),
                     openPrice                    |-> Placed(67, 6),
                     openPriceFractionIndicator   |-> Placed(73, 1),
                     highPriceSign                |-> Placed(74, 1),
                     highPrice                    |-> Placed(75, 6),
                     highPriceFractionIndicator   |-> Placed(81, 1),
                     lowPriceSign                 |-> Placed(82, 1),
                     lowPrice                     |-> Placed(83, 6),
                     lowPriceFractionIndicator    |-> Placed(89, 1),
                     netChangeSign                |-> Placed(90, 1),
                     netChange                    |-> Placed(91, 6),
                     netChangeFractionIndicator   |-> Placed(97, 1),
                     volume                       |-> Placed(98, 8) ],
         sent  |-> Placed(1, 105) ] >>

(* Complex Order Summary Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderSummaryMessage ==
    \A at \in DOMAIN LaidComplexOrderSummaryMessage :
        LET laid == LaidComplexOrderSummaryMessage[at]
            read == DecodeComplexOrderSummaryMessage(laid.sent)
        IN  /\ EncodeComplexOrderSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Options Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfOptionsSummaryMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Beginning Of Options Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfOptionsSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfOptionsSummaryMessage :
        LET laid == LaidBeginningOfOptionsSummaryMessage[at]
            read == DecodeBeginningOfOptionsSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfOptionsSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Complex Order Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfComplexOrderSummaryMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Beginning Of Complex Order Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfComplexOrderSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfComplexOrderSummaryMessage :
        LET laid == LaidBeginningOfComplexOrderSummaryMessage[at]
            read == DecodeBeginningOfComplexOrderSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfComplexOrderSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Opening Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupOpeningTimeMessage ==
    << [ value |-> [ exchangeId    |-> Placed(1, 1),
                     rootSymbol    |-> Placed(2, 6),
                     groupStatus   |-> Placed(8, 1),
                     scheduledTime |-> Placed(9, 6) ],
         sent  |-> Placed(1, 14) ] >>

(* Group Opening Time Message writes every byte where the model places it, and reads it from there *)
LayoutGroupOpeningTimeMessage ==
    \A at \in DOMAIN LaidGroupOpeningTimeMessage :
        LET laid == LaidGroupOpeningTimeMessage[at]
            read == DecodeGroupOpeningTimeMessage(laid.sent)
        IN  /\ EncodeGroupOpeningTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupStatusMessage ==
    << [ value |-> [ exchangeId  |-> Placed(1, 1),
                     rootSymbol  |-> Placed(2, 6),
                     groupStatus |-> Placed(8, 1) ],
         sent  |-> Placed(1, 8) ] >>

(* Group Status Message writes every byte where the model places it, and reads it from there *)
LayoutGroupStatusMessage ==
    \A at \in DOMAIN LaidGroupStatusMessage :
        LET laid == LaidGroupStatusMessage[at]
            read == DecodeGroupStatusMessage(laid.sent)
        IN  /\ EncodeGroupStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Group Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderGroupStatusMessage ==
    << [ value |-> [ exchangeId                       |-> Placed(1, 1),
                     groupOfTheComplexOrderInstrument |-> Placed(2, 2),
                     groupStatus                      |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Complex Order Group Status Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderGroupStatusMessage ==
    \A at \in DOMAIN LaidComplexOrderGroupStatusMessage :
        LET laid == LaidComplexOrderGroupStatusMessage[at]
            read == DecodeComplexOrderGroupStatusMessage(laid.sent)
        IN  /\ EncodeComplexOrderGroupStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulletins Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBulletinsMessage ==
    << [ value |-> [ filler1          |-> Placed(1, 1),
                     bulletinType     |-> Placed(2, 1),
                     bulletinContents |-> Placed(3, 79),
                     continueMarker   |-> Placed(82, 1) ],
         sent  |-> Placed(1, 82) ] >>

(* Bulletins Message writes every byte where the model places it, and reads it from there *)
LayoutBulletinsMessage ==
    \A at \in DOMAIN LaidBulletinsMessage :
        LET laid == LaidBulletinsMessage[at]
            read == DecodeBulletinsMessage(laid.sent)
        IN  /\ EncodeBulletinsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Sales Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfSalesMessage ==
    << [ value |-> [ reserved |-> Placed(1, 1),
                     time     |-> Placed(2, 6) ],
         sent  |-> Placed(1, 7) ] >>

(* End Of Sales Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfSalesMessage ==
    \A at \in DOMAIN LaidEndOfSalesMessage :
        LET laid == LaidEndOfSalesMessage[at]
            read == DecodeEndOfSalesMessage(laid.sent)
        IN  /\ EncodeEndOfSalesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription8 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription8 ==
    \A at \in DOMAIN LaidInstrumentDescription8 :
        LET laid == LaidInstrumentDescription8[at]
            read == DecodeInstrumentDescription8(laid.sent)
        IN  /\ EncodeInstrumentDescription8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Improvement Process Beginning Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionImprovementProcessBeginningMessage ==
    << [ value |-> [ exchangeId                         |-> Placed(1, 1),
                     instrumentDescription              |-> LaidInstrumentDescription8[1].value,
                     improvementPhaseSequentialNumber   |-> Placed(22, 6),
                     initialOrderPrice                  |-> Placed(28, 6),
                     initialOrderPriceFractionIndicator |-> Placed(34, 1),
                     initialOrderQuantity               |-> Placed(35, 8),
                     initialOrderSide                   |-> Placed(43, 1),
                     improvementPhaseExpiryTime         |-> Placed(44, 8),
                     improvementProcessExpiryDuration   |-> Placed(52, 4),
                     minimumQuantityForImprovementOrder |-> Placed(56, 8),
                     percentageAssuredToInitialOrder    |-> Placed(64, 8),
                     auctionType                        |-> Placed(72, 1),
                     filler1                            |-> Placed(73, 1) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription8[1].sent \o Placed(22, 52) ] >>

(* Option Improvement Process Beginning Message writes every byte where the model places it, and reads it from there *)
LayoutOptionImprovementProcessBeginningMessage ==
    \A at \in DOMAIN LaidOptionImprovementProcessBeginningMessage :
        LET laid == LaidOptionImprovementProcessBeginningMessage[at]
            read == DecodeOptionImprovementProcessBeginningMessage(laid.sent)
        IN  /\ EncodeOptionImprovementProcessBeginningMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Improvement Process Beginning Message Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderImprovementProcessBeginningMessageMessage ==
    << [ value |-> [ exchangeId                         |-> Placed(1, 1),
                     complexOrderInstrumentSymbol       |-> Placed(2, 30),
                     improvementPhaseSequentialNumber   |-> Placed(32, 6),
                     initialOrderPriceSign              |-> Placed(38, 1),
                     initialOrderPrice                  |-> Placed(39, 6),
                     initialOrderPriceFractionIndicator |-> Placed(45, 1),
                     initialOrderQuantity               |-> Placed(46, 8),
                     initialOrderSide                   |-> Placed(54, 1),
                     improvementPhaseExpiryTime         |-> Placed(55, 8),
                     improvementProcessExpiryDuration   |-> Placed(63, 4),
                     minimumQuantityForImprovementOrder |-> Placed(67, 8),
                     percentageAssuredToInitialOrder    |-> Placed(75, 8),
                     auctionType                        |-> Placed(83, 1) ],
         sent  |-> Placed(1, 83) ] >>

(* Complex Order Improvement Process Beginning Message Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderImprovementProcessBeginningMessageMessage ==
    \A at \in DOMAIN LaidComplexOrderImprovementProcessBeginningMessageMessage :
        LET laid == LaidComplexOrderImprovementProcessBeginningMessageMessage[at]
            read == DecodeComplexOrderImprovementProcessBeginningMessageMessage(laid.sent)
        IN  /\ EncodeComplexOrderImprovementProcessBeginningMessageMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription9 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription9 ==
    \A at \in DOMAIN LaidInstrumentDescription9 :
        LET laid == LaidInstrumentDescription9[at]
            read == DecodeInstrumentDescription9(laid.sent)
        IN  /\ EncodeInstrumentDescription9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Sheet Initial And Improvement Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSheetInitialAndImprovementOrderMessage ==
    << [ value |-> [ exchangeId                       |-> Placed(1, 1),
                     instrumentDescription            |-> LaidInstrumentDescription9[1].value,
                     orderSide                        |-> Placed(22, 1),
                     typeOfOrder                      |-> Placed(23, 1),
                     limitEnteredForAnOrder           |-> Placed(24, 6),
                     limitFractionIndicator           |-> Placed(30, 1),
                     orderQuantity                    |-> Placed(31, 8),
                     orderSequenceNumber              |-> Placed(39, 6),
                     improvementPhaseSequentialNumber |-> Placed(45, 6),
                     typeOfClearingAccount            |-> Placed(51, 1),
                     filler1                          |-> Placed(52, 1),
                     endOfTheExposition               |-> Placed(53, 8),
                     auctionType                      |-> Placed(61, 1),
                     firmId                           |-> Placed(62, 4),
                     cmta                             |-> Placed(66, 4) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription9[1].sent \o Placed(22, 48) ] >>

(* Market Sheet Initial And Improvement Order Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSheetInitialAndImprovementOrderMessage ==
    \A at \in DOMAIN LaidMarketSheetInitialAndImprovementOrderMessage :
        LET laid == LaidMarketSheetInitialAndImprovementOrderMessage[at]
            read == DecodeMarketSheetInitialAndImprovementOrderMessage(laid.sent)
        IN  /\ EncodeMarketSheetInitialAndImprovementOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Market Sheet Initial And Improvement Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderMarketSheetInitialAndImprovementOrderMessage ==
    << [ value |-> [ exchangeId                       |-> Placed(1, 1),
                     complexOrderInstrumentSymbol     |-> Placed(2, 30),
                     orderSide                        |-> Placed(32, 1),
                     typeOfOrder                      |-> Placed(33, 1),
                     limitEnteredForAnOrderSign       |-> Placed(34, 1),
                     limitEnteredForAnOrder           |-> Placed(35, 6),
                     limitFractionIndicator           |-> Placed(41, 1),
                     orderQuantity                    |-> Placed(42, 8),
                     orderSequenceNumber              |-> Placed(50, 6),
                     improvementPhaseSequentialNumber |-> Placed(56, 6),
                     typeOfClearingAccount            |-> Placed(62, 1),
                     filler1                          |-> Placed(63, 1),
                     endOfTheExposition               |-> Placed(64, 8),
                     auctionType                      |-> Placed(72, 1),
                     firmId                           |-> Placed(73, 4),
                     cmta                             |-> Placed(77, 4) ],
         sent  |-> Placed(1, 80) ] >>

(* Complex Order Market Sheet Initial And Improvement Order Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderMarketSheetInitialAndImprovementOrderMessage ==
    \A at \in DOMAIN LaidComplexOrderMarketSheetInitialAndImprovementOrderMessage :
        LET laid == LaidComplexOrderMarketSheetInitialAndImprovementOrderMessage[at]
            read == DecodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(laid.sent)
        IN  /\ EncodeComplexOrderMarketSheetInitialAndImprovementOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Description laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDescription10 ==
    << [ value |-> [ rootSymbol                   |-> Placed(1, 6),
                     expiryMonthCode              |-> Placed(7, 1),
                     filler1                      |-> Placed(8, 1),
                     strikePrice                  |-> Placed(9, 7),
                     strikePriceFractionIndicator |-> Placed(16, 1),
                     expiryYear                   |-> Placed(17, 2),
                     expiryDay                    |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Instrument Description writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDescription10 ==
    \A at \in DOMAIN LaidInstrumentDescription10 :
        LET laid == LaidInstrumentDescription10[at]
            read == DecodeInstrumentDescription10(laid.sent)
        IN  /\ EncodeInstrumentDescription10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Initial And Improvement Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInitialAndImprovementOrderMessage ==
    << [ value |-> [ exchangeId                       |-> Placed(1, 1),
                     instrumentDescription            |-> LaidInstrumentDescription10[1].value,
                     deletionType                     |-> Placed(22, 1),
                     orderSequenceNumber              |-> Placed(23, 6),
                     improvementOrderSide             |-> Placed(29, 1),
                     improvementPhaseSequentialNumber |-> Placed(30, 6),
                     auctionType                      |-> Placed(36, 1) ],
         sent  |-> Placed(1, 1) \o LaidInstrumentDescription10[1].sent \o Placed(22, 15) ] >>

(* Initial And Improvement Order Message writes every byte where the model places it, and reads it from there *)
LayoutInitialAndImprovementOrderMessage ==
    \A at \in DOMAIN LaidInitialAndImprovementOrderMessage :
        LET laid == LaidInitialAndImprovementOrderMessage[at]
            read == DecodeInitialAndImprovementOrderMessage(laid.sent)
        IN  /\ EncodeInitialAndImprovementOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Order Initial And Improvement Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOrderInitialAndImprovementOrderMessage ==
    << [ value |-> [ exchangeId                       |-> Placed(1, 1),
                     complexOrderInstrumentSymbol     |-> Placed(2, 30),
                     deletionType                     |-> Placed(32, 1),
                     orderSequenceNumber              |-> Placed(33, 6),
                     orderSide                        |-> Placed(39, 1),
                     improvementPhaseSequentialNumber |-> Placed(40, 6),
                     auctionType                      |-> Placed(46, 1) ],
         sent  |-> Placed(1, 46) ] >>

(* Complex Order Initial And Improvement Order Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOrderInitialAndImprovementOrderMessage ==
    \A at \in DOMAIN LaidComplexOrderInitialAndImprovementOrderMessage :
        LET laid == LaidComplexOrderInitialAndImprovementOrderMessage[at]
            read == DecodeComplexOrderInitialAndImprovementOrderMessage(laid.sent)
        IN  /\ EncodeComplexOrderInitialAndImprovementOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sola Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidSolaFrame ==
    LET first ==
            [ solaMessageStart |-> Placed(1, 1),
              sequenceNumber   |-> Placed(2, 9),
              messageBody      |-> [tag |-> ConnectionMessageCode, body |-> LaidConnectionMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o <<82, 83>> \o LaidConnectionMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> EndOfTransmissionMessageCode, body |-> LaidEndOfTransmissionMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<85, 32>> \o LaidEndOfTransmissionMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> CircuitAssuranceMessageCode, body |-> LaidCircuitAssuranceMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<86, 32>> \o LaidCircuitAssuranceMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> GapSequenceMessageCode, body |-> LaidGapSequenceMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<87, 32>> \o LaidGapSequenceMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SystemTimestampMessageCode, body |-> LaidSystemTimestampMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<90, 32>> \o LaidSystemTimestampMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionTradeMessageCode, body |-> LaidOptionTradeMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<67, 32>> \o LaidOptionTradeMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderInstrumentTradeMessageCode, body |-> LaidComplexOrderInstrumentTradeMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<67, 83>> \o LaidComplexOrderInstrumentTradeMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionRequestForQuoteMessageCode, body |-> LaidOptionRequestForQuoteMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<68, 32>> \o LaidOptionRequestForQuoteMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionQuoteMessageCode, body |-> LaidOptionQuoteMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<70, 32>> \o LaidOptionQuoteMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderQuoteMessageCode, body |-> LaidComplexOrderQuoteMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<70, 83>> \o LaidComplexOrderQuoteMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionMarketDepthMessageCode, body |-> LaidOptionMarketDepthMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<72, 32>> \o LaidOptionMarketDepthMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderMarketDepthMessageCode, body |-> LaidComplexOrderMarketDepthMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<72, 83>> \o LaidComplexOrderMarketDepthMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionTradeCancellationMessageCode, body |-> LaidOptionTradeCancellationMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<73, 32>> \o LaidOptionTradeCancellationMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderTradeCancellationMessageCode, body |-> LaidComplexOrderTradeCancellationMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<73, 83>> \o LaidComplexOrderTradeCancellationMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionInstrumentKeysMessageCode, body |-> LaidOptionInstrumentKeysMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<74, 32>> \o LaidOptionInstrumentKeysMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderInstrumentKeysMessageCode, body |-> LaidComplexOrderInstrumentKeysMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<74, 83>> \o LaidComplexOrderInstrumentKeysMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionSummaryMessageCode, body |-> LaidOptionSummaryMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<78, 32>> \o LaidOptionSummaryMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderSummaryMessageCode, body |-> LaidComplexOrderSummaryMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<78, 83>> \o LaidComplexOrderSummaryMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> LaidBeginningOfOptionsSummaryMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<81, 32>> \o LaidBeginningOfOptionsSummaryMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfComplexOrderSummaryMessageCode, body |-> LaidBeginningOfComplexOrderSummaryMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<81, 83>> \o LaidBeginningOfComplexOrderSummaryMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> GroupOpeningTimeMessageCode, body |-> LaidGroupOpeningTimeMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<71, 67>> \o LaidGroupOpeningTimeMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> GroupStatusMessageCode, body |-> LaidGroupStatusMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<71, 82>> \o LaidGroupStatusMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderGroupStatusMessageCode, body |-> LaidComplexOrderGroupStatusMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<71, 83>> \o LaidComplexOrderGroupStatusMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BulletinsMessageCode, body |-> LaidBulletinsMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<76, 32>> \o LaidBulletinsMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> EndOfSalesMessageCode, body |-> LaidEndOfSalesMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<83, 32>> \o LaidEndOfSalesMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionImprovementProcessBeginningMessageCode, body |-> LaidOptionImprovementProcessBeginningMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<77, 32>> \o LaidOptionImprovementProcessBeginningMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderImprovementProcessBeginningMessageMessageCode, body |-> LaidComplexOrderImprovementProcessBeginningMessageMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<77, 83>> \o LaidComplexOrderImprovementProcessBeginningMessageMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> MarketSheetInitialAndImprovementOrderMessageCode, body |-> LaidMarketSheetInitialAndImprovementOrderMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<79, 32>> \o LaidMarketSheetInitialAndImprovementOrderMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderMarketSheetInitialAndImprovementOrderMessageCode, body |-> LaidComplexOrderMarketSheetInitialAndImprovementOrderMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<79, 83>> \o LaidComplexOrderMarketSheetInitialAndImprovementOrderMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InitialAndImprovementOrderMessageCode, body |-> LaidInitialAndImprovementOrderMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<84, 32>> \o LaidInitialAndImprovementOrderMessage[1].sent \o <<3>> ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> ComplexOrderInitialAndImprovementOrderMessageCode, body |-> LaidComplexOrderInitialAndImprovementOrderMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<84, 83>> \o LaidComplexOrderInitialAndImprovementOrderMessage[1].sent \o <<3>> ] >>

(* Sola Frame writes every byte where the model places it, and reads it from there *)
LayoutSolaFrame ==
    \A at \in DOMAIN LaidSolaFrame :
        LET laid == LaidSolaFrame[at]
            read == DecodeSolaFrame(laid.sent)
        IN  /\ EncodeSolaFrame(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ solaFrame |-> <<LaidSolaFrame[1].value, LaidSolaFrame[2].value>> ],
         sent  |-> LaidSolaFrame[1].sent \o LaidSolaFrame[2].sent ] >>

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

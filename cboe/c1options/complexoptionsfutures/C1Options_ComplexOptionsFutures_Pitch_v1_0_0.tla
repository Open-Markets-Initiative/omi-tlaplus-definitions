----------- MODULE C1Options_ComplexOptionsFutures_Pitch_v1_0_0 ------------
(***************************************************************************)
(* Chicago Board Options Exchange Complex Options Futures v1.0.0           *)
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
(* Time Reference Message: 16 bytes                                        *)
(***************************************************************************)

TimeReferenceMessage ==
    [ midnightReference : Sample(4),
      time              : Sample(4),
      timeOffset        : Sample(4),
      tradeDate         : Sample(4) ]

EncodeTimeReferenceMessage(message) ==
    message.midnightReference
        \o message.time
        \o message.timeOffset
        \o message.tradeDate

DecodeTimeReferenceMessage(bytes) ==
    LET midnightReference == ReadBytes(bytes, 4) IN IF ~midnightReference.ok THEN Fail ELSE
    LET time == ReadBytes(midnightReference.rest, 4) IN IF ~time.ok THEN Fail ELSE
    LET timeOffset == ReadBytes(time.rest, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timeOffset.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    Ok([ midnightReference |-> midnightReference.value,
         time              |-> time.value,
         timeOffset        |-> timeOffset.value,
         tradeDate         |-> tradeDate.value ], tradeDate.rest)

ZeroTimeReferenceMessage ==
    [ midnightReference |-> [i \in 1 .. 4 |-> 0],
      time              |-> [i \in 1 .. 4 |-> 0],
      timeOffset        |-> [i \in 1 .. 4 |-> 0],
      tradeDate         |-> [i \in 1 .. 4 |-> 0] ]

(* Time Reference Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeReferenceMessage ==
    { ZeroTimeReferenceMessage }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.midnightReference = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }

(***************************************************************************)
(* Time Message: 8 bytes                                                   *)
(***************************************************************************)

TimeMessage ==
    [ time      : Sample(4),
      epochTime : Sample(4) ]

EncodeTimeMessage(message) ==
    message.time
        \o message.epochTime

DecodeTimeMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET epochTime == ReadBytes(time.rest, 4) IN IF ~epochTime.ok THEN Fail ELSE
    Ok([ time      |-> time.value,
         epochTime |-> epochTime.value ], epochTime.rest)

ZeroTimeMessage ==
    [ time      |-> [i \in 1 .. 4 |-> 0],
      epochTime |-> [i \in 1 .. 4 |-> 0] ]

(* Time Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeMessage ==
    { ZeroTimeMessage }
        \cup { [ZeroTimeMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroTimeMessage EXCEPT !.epochTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Unit Clear Message: 4 bytes                                             *)
(***************************************************************************)

UnitClearMessage ==
    [ timeOffset : Sample(4) ]

EncodeUnitClearMessage(message) ==
    message.timeOffset

DecodeUnitClearMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroUnitClearMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Unit Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedUnitClearMessage ==
    { ZeroUnitClearMessage }
        \cup { [ZeroUnitClearMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Transaction Begin Message: 4 bytes                                      *)
(***************************************************************************)

TransactionBeginMessage ==
    [ timeOffset : Sample(4) ]

EncodeTransactionBeginMessage(message) ==
    message.timeOffset

DecodeTransactionBeginMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroTransactionBeginMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Transaction Begin Message at zero, then each field in turn at the values it is checked at *)
CheckedTransactionBeginMessage ==
    { ZeroTransactionBeginMessage }
        \cup { [ZeroTransactionBeginMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Transaction End Message: 4 bytes                                        *)
(***************************************************************************)

TransactionEndMessage ==
    [ timeOffset : Sample(4) ]

EncodeTransactionEndMessage(message) ==
    message.timeOffset

DecodeTransactionEndMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroTransactionEndMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Transaction End Message at zero, then each field in turn at the values it is checked at *)
CheckedTransactionEndMessage ==
    { ZeroTransactionEndMessage }
        \cup { [ZeroTransactionEndMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Complex Leg: 11 bytes                                                   *)
(***************************************************************************)

ComplexLeg ==
    [ legSymbol       : Sample(6),
      legRatio        : Sample(4),
      legSecurityType : Sample(1) ]

EncodeComplexLeg(message) ==
    message.legSymbol
        \o message.legRatio
        \o message.legSecurityType

DecodeComplexLeg(bytes) ==
    LET legSymbol == ReadBytes(bytes, 6) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legSymbol.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legRatio.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    Ok([ legSymbol       |-> legSymbol.value,
         legRatio        |-> legRatio.value,
         legSecurityType |-> legSecurityType.value ], legSecurityType.rest)

ZeroComplexLeg ==
    [ legSymbol       |-> [i \in 1 .. 6 |-> 0],
      legRatio        |-> [i \in 1 .. 4 |-> 0],
      legSecurityType |-> [i \in 1 .. 1 |-> 0] ]

(* Complex Leg at zero, then each field in turn at the values it is checked at *)
CheckedComplexLeg ==
    { ZeroComplexLeg }
        \cup { [ZeroComplexLeg EXCEPT !.legSymbol = one] : one \in Sample(6) }
        \cup { [ZeroComplexLeg EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroComplexLeg EXCEPT !.legSecurityType = one] : one \in Sample(1) }

(* A run of Complex Leg, written one after another *)
RECURSIVE EncodeComplexLegList(_)
EncodeComplexLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeComplexLeg(Head(messages)) \o EncodeComplexLegList(Tail(messages))

(* As many Complex Leg as the field that counts them says *)
RECURSIVE ReadComplexLegList(_, _)
ReadComplexLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeComplexLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadComplexLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Complex Leg of each kind, for the lists that carry them *)
OneComplexLeg == { ZeroComplexLeg }

(***************************************************************************)
(* Futures Price Leg: 9 bytes                                              *)
(***************************************************************************)

FuturesPriceLeg ==
    [ legIndex        : Sample(1),
      futuresLegPrice : Sample(8) ]

EncodeFuturesPriceLeg(message) ==
    message.legIndex
        \o message.futuresLegPrice

DecodeFuturesPriceLeg(bytes) ==
    LET legIndex == ReadBytes(bytes, 1) IN IF ~legIndex.ok THEN Fail ELSE
    LET futuresLegPrice == ReadBytes(legIndex.rest, 8) IN IF ~futuresLegPrice.ok THEN Fail ELSE
    Ok([ legIndex        |-> legIndex.value,
         futuresLegPrice |-> futuresLegPrice.value ], futuresLegPrice.rest)

ZeroFuturesPriceLeg ==
    [ legIndex        |-> [i \in 1 .. 1 |-> 0],
      futuresLegPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Price Leg at zero, then each field in turn at the values it is checked at *)
CheckedFuturesPriceLeg ==
    { ZeroFuturesPriceLeg }
        \cup { [ZeroFuturesPriceLeg EXCEPT !.legIndex = one] : one \in Sample(1) }
        \cup { [ZeroFuturesPriceLeg EXCEPT !.futuresLegPrice = one] : one \in Sample(8) }

(* A run of Futures Price Leg, written one after another *)
RECURSIVE EncodeFuturesPriceLegList(_)
EncodeFuturesPriceLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFuturesPriceLeg(Head(messages)) \o EncodeFuturesPriceLegList(Tail(messages))

(* As many Futures Price Leg as the field that counts them says *)
RECURSIVE ReadFuturesPriceLegList(_, _)
ReadFuturesPriceLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFuturesPriceLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFuturesPriceLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Futures Price Leg of each kind, for the lists that carry them *)
OneFuturesPriceLeg == { ZeroFuturesPriceLeg }

(***************************************************************************)
(* Complex Options Futures Instrument Definition Message                   *)
(***************************************************************************)

ComplexOptionsFuturesInstrumentDefinitionMessage ==
    [ timeOffset                  : Sample(4),
      complexInstrumentIdShort    : Sample(6),
      complexInstrumentUnderlying : Sample(8),
      complexInstrumentType       : Sample(1),
      reserved3                   : Sample(3),
      complexLeg                  : SampleLists(OneComplexLeg),
      futuresPriceLeg             : SampleLists(OneFuturesPriceLeg) ]

EncodeComplexOptionsFuturesInstrumentDefinitionMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentIdShort
        \o message.complexInstrumentUnderlying
        \o message.complexInstrumentType
        \o message.reserved3
        \o EncodeUIntBE(Len(message.complexLeg), 1)
        \o EncodeUIntBE(Len(message.futuresPriceLeg), 1)
        \o EncodeComplexLegList(message.complexLeg)
        \o EncodeFuturesPriceLegList(message.futuresPriceLeg)

DecodeComplexOptionsFuturesInstrumentDefinitionMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentIdShort == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentIdShort.ok THEN Fail ELSE
    LET complexInstrumentUnderlying == ReadBytes(complexInstrumentIdShort.rest, 8) IN IF ~complexInstrumentUnderlying.ok THEN Fail ELSE
    LET complexInstrumentType == ReadBytes(complexInstrumentUnderlying.rest, 1) IN IF ~complexInstrumentType.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(complexInstrumentType.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    LET legCount == ReadUIntBE(reserved3.rest, 1) IN IF ~legCount.ok THEN Fail ELSE
    LET futuresPriceLegCount == ReadUIntBE(legCount.rest, 1) IN IF ~futuresPriceLegCount.ok THEN Fail ELSE
    LET complexLeg == ReadComplexLegList(futuresPriceLegCount.rest, legCount.value) IN IF ~complexLeg.ok THEN Fail ELSE
    LET futuresPriceLeg == ReadFuturesPriceLegList(complexLeg.rest, futuresPriceLegCount.value) IN IF ~futuresPriceLeg.ok THEN Fail ELSE
    Ok([ timeOffset                  |-> timeOffset.value,
         complexInstrumentIdShort    |-> complexInstrumentIdShort.value,
         complexInstrumentUnderlying |-> complexInstrumentUnderlying.value,
         complexInstrumentType       |-> complexInstrumentType.value,
         reserved3                   |-> reserved3.value,
         complexLeg                  |-> complexLeg.value,
         futuresPriceLeg             |-> futuresPriceLeg.value ], futuresPriceLeg.rest)

ZeroComplexOptionsFuturesInstrumentDefinitionMessage ==
    [ timeOffset                  |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdShort    |-> [i \in 1 .. 6 |-> 0],
      complexInstrumentUnderlying |-> [i \in 1 .. 8 |-> 0],
      complexInstrumentType       |-> [i \in 1 .. 1 |-> 0],
      reserved3                   |-> [i \in 1 .. 3 |-> 0],
      complexLeg                  |-> << >>,
      futuresPriceLeg             |-> << >> ]

(* Complex Options Futures Instrument Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexOptionsFuturesInstrumentDefinitionMessage ==
    { ZeroComplexOptionsFuturesInstrumentDefinitionMessage }
        \cup { [ZeroComplexOptionsFuturesInstrumentDefinitionMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroComplexOptionsFuturesInstrumentDefinitionMessage EXCEPT !.complexInstrumentIdShort = one] : one \in Sample(6) }
        \cup { [ZeroComplexOptionsFuturesInstrumentDefinitionMessage EXCEPT !.complexInstrumentUnderlying = one] : one \in Sample(8) }
        \cup { [ZeroComplexOptionsFuturesInstrumentDefinitionMessage EXCEPT !.complexInstrumentType = one] : one \in Sample(1) }
        \cup { [ZeroComplexOptionsFuturesInstrumentDefinitionMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }
        \cup { [ZeroComplexOptionsFuturesInstrumentDefinitionMessage EXCEPT !.complexLeg = one] : one \in SampleLists(OneComplexLeg) }
        \cup { [ZeroComplexOptionsFuturesInstrumentDefinitionMessage EXCEPT !.futuresPriceLeg = one] : one \in SampleLists(OneFuturesPriceLeg) }

(***************************************************************************)
(* Symbol Mapping Message: 36 bytes                                        *)
(***************************************************************************)

SymbolMappingMessage ==
    [ feedSymbol      : Sample(6),
      osiSymbol       : Sample(21),
      symbolCondition : Sample(1),
      underlying      : Sample(8) ]

EncodeSymbolMappingMessage(message) ==
    message.feedSymbol
        \o message.osiSymbol
        \o message.symbolCondition
        \o message.underlying

DecodeSymbolMappingMessage(bytes) ==
    LET feedSymbol == ReadBytes(bytes, 6) IN IF ~feedSymbol.ok THEN Fail ELSE
    LET osiSymbol == ReadBytes(feedSymbol.rest, 21) IN IF ~osiSymbol.ok THEN Fail ELSE
    LET symbolCondition == ReadBytes(osiSymbol.rest, 1) IN IF ~symbolCondition.ok THEN Fail ELSE
    LET underlying == ReadBytes(symbolCondition.rest, 8) IN IF ~underlying.ok THEN Fail ELSE
    Ok([ feedSymbol      |-> feedSymbol.value,
         osiSymbol       |-> osiSymbol.value,
         symbolCondition |-> symbolCondition.value,
         underlying      |-> underlying.value ], underlying.rest)

ZeroSymbolMappingMessage ==
    [ feedSymbol      |-> [i \in 1 .. 6 |-> 0],
      osiSymbol       |-> [i \in 1 .. 21 |-> 0],
      symbolCondition |-> [i \in 1 .. 1 |-> 0],
      underlying      |-> [i \in 1 .. 8 |-> 0] ]

(* Symbol Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolMappingMessage ==
    { ZeroSymbolMappingMessage }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.feedSymbol = one] : one \in Sample(6) }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.osiSymbol = one] : one \in Sample(21) }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.symbolCondition = one] : one \in Sample(1) }
        \cup { [ZeroSymbolMappingMessage EXCEPT !.underlying = one] : one \in Sample(8) }

(***************************************************************************)
(* Add Order Long Message: 32 bytes                                        *)
(***************************************************************************)

AddOrderLongMessage ==
    [ timeOffset               : Sample(4),
      orderId                  : Sample(8),
      sideIndicator            : Sample(1),
      quantityLong             : Sample(4),
      complexInstrumentIdShort : Sample(6),
      signedPriceLong          : Sample(8),
      reserved1                : Sample(1) ]

EncodeAddOrderLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.complexInstrumentIdShort
        \o message.signedPriceLong
        \o message.reserved1

DecodeAddOrderLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET complexInstrumentIdShort == ReadBytes(quantityLong.rest, 6) IN IF ~complexInstrumentIdShort.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(complexInstrumentIdShort.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(signedPriceLong.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ timeOffset               |-> timeOffset.value,
         orderId                  |-> orderId.value,
         sideIndicator            |-> sideIndicator.value,
         quantityLong             |-> quantityLong.value,
         complexInstrumentIdShort |-> complexInstrumentIdShort.value,
         signedPriceLong          |-> signedPriceLong.value,
         reserved1                |-> reserved1.value ], reserved1.rest)

ZeroAddOrderLongMessage ==
    [ timeOffset               |-> [i \in 1 .. 4 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      sideIndicator            |-> [i \in 1 .. 1 |-> 0],
      quantityLong             |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdShort |-> [i \in 1 .. 6 |-> 0],
      signedPriceLong          |-> [i \in 1 .. 8 |-> 0],
      reserved1                |-> [i \in 1 .. 1 |-> 0] ]

(* Add Order Long Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderLongMessage ==
    { ZeroAddOrderLongMessage }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.complexInstrumentIdShort = one] : one \in Sample(6) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Short Message: 24 bytes                                       *)
(***************************************************************************)

AddOrderShortMessage ==
    [ timeOffset               : Sample(4),
      orderId                  : Sample(8),
      sideIndicator            : Sample(1),
      quantityShort            : Sample(2),
      complexInstrumentIdShort : Sample(6),
      signedPriceShort         : Sample(2),
      reserved1                : Sample(1) ]

EncodeAddOrderShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityShort
        \o message.complexInstrumentIdShort
        \o message.signedPriceShort
        \o message.reserved1

DecodeAddOrderShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(sideIndicator.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    LET complexInstrumentIdShort == ReadBytes(quantityShort.rest, 6) IN IF ~complexInstrumentIdShort.ok THEN Fail ELSE
    LET signedPriceShort == ReadBytes(complexInstrumentIdShort.rest, 2) IN IF ~signedPriceShort.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(signedPriceShort.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ timeOffset               |-> timeOffset.value,
         orderId                  |-> orderId.value,
         sideIndicator            |-> sideIndicator.value,
         quantityShort            |-> quantityShort.value,
         complexInstrumentIdShort |-> complexInstrumentIdShort.value,
         signedPriceShort         |-> signedPriceShort.value,
         reserved1                |-> reserved1.value ], reserved1.rest)

ZeroAddOrderShortMessage ==
    [ timeOffset               |-> [i \in 1 .. 4 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      sideIndicator            |-> [i \in 1 .. 1 |-> 0],
      quantityShort            |-> [i \in 1 .. 2 |-> 0],
      complexInstrumentIdShort |-> [i \in 1 .. 6 |-> 0],
      signedPriceShort         |-> [i \in 1 .. 2 |-> 0],
      reserved1                |-> [i \in 1 .. 1 |-> 0] ]

(* Add Order Short Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderShortMessage ==
    { ZeroAddOrderShortMessage }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.complexInstrumentIdShort = one] : one \in Sample(6) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.signedPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Expanded Message: 48 bytes                                    *)
(***************************************************************************)

AddOrderExpandedMessage ==
    [ timeOffset              : Sample(4),
      orderId                 : Sample(8),
      sideIndicator           : Sample(1),
      quantityLong            : Sample(4),
      complexInstrumentIdLong : Sample(8),
      signedPriceLong         : Sample(8),
      reserved1               : Sample(1),
      participantId           : Sample(4),
      customerIndicator       : Sample(1),
      clientId                : Sample(4),
      reserved5               : Sample(5) ]

EncodeAddOrderExpandedMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.complexInstrumentIdLong
        \o message.signedPriceLong
        \o message.reserved1
        \o message.participantId
        \o message.customerIndicator
        \o message.clientId
        \o message.reserved5

DecodeAddOrderExpandedMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET complexInstrumentIdLong == ReadBytes(quantityLong.rest, 8) IN IF ~complexInstrumentIdLong.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(complexInstrumentIdLong.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(signedPriceLong.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET participantId == ReadBytes(reserved1.rest, 4) IN IF ~participantId.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(participantId.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(customerIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET reserved5 == ReadBytes(clientId.rest, 5) IN IF ~reserved5.ok THEN Fail ELSE
    Ok([ timeOffset              |-> timeOffset.value,
         orderId                 |-> orderId.value,
         sideIndicator           |-> sideIndicator.value,
         quantityLong            |-> quantityLong.value,
         complexInstrumentIdLong |-> complexInstrumentIdLong.value,
         signedPriceLong         |-> signedPriceLong.value,
         reserved1               |-> reserved1.value,
         participantId           |-> participantId.value,
         customerIndicator       |-> customerIndicator.value,
         clientId                |-> clientId.value,
         reserved5               |-> reserved5.value ], reserved5.rest)

ZeroAddOrderExpandedMessage ==
    [ timeOffset              |-> [i \in 1 .. 4 |-> 0],
      orderId                 |-> [i \in 1 .. 8 |-> 0],
      sideIndicator           |-> [i \in 1 .. 1 |-> 0],
      quantityLong            |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdLong |-> [i \in 1 .. 8 |-> 0],
      signedPriceLong         |-> [i \in 1 .. 8 |-> 0],
      reserved1               |-> [i \in 1 .. 1 |-> 0],
      participantId           |-> [i \in 1 .. 4 |-> 0],
      customerIndicator       |-> [i \in 1 .. 1 |-> 0],
      clientId                |-> [i \in 1 .. 4 |-> 0],
      reserved5               |-> [i \in 1 .. 5 |-> 0] ]

(* Add Order Expanded Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderExpandedMessage ==
    { ZeroAddOrderExpandedMessage }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.complexInstrumentIdLong = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.participantId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderExpandedMessage EXCEPT !.reserved5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Order Executed Message: 25 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ timeOffset       : Sample(4),
      orderId          : Sample(8),
      executedQuantity : Sample(4),
      executionId      : Sample(8),
      tradeCondition   : Sample(1) ]

EncodeOrderExecutedMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.executedQuantity
        \o message.executionId
        \o message.tradeCondition

DecodeOrderExecutedMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderId.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET executionId == ReadBytes(executedQuantity.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset       |-> timeOffset.value,
         orderId          |-> orderId.value,
         executedQuantity |-> executedQuantity.value,
         executionId      |-> executionId.value,
         tradeCondition   |-> tradeCondition.value ], tradeCondition.rest)

ZeroOrderExecutedMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 4 |-> 0],
      executionId      |-> [i \in 1 .. 8 |-> 0],
      tradeCondition   |-> [i \in 1 .. 1 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Executed At Price Size Message: 37 bytes                          *)
(***************************************************************************)

OrderExecutedAtPriceSizeMessage ==
    [ timeOffset        : Sample(4),
      orderId           : Sample(8),
      executedQuantity  : Sample(4),
      remainingQuantity : Sample(4),
      executionId       : Sample(8),
      signedPriceLong   : Sample(8),
      tradeCondition    : Sample(1) ]

EncodeOrderExecutedAtPriceSizeMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.executedQuantity
        \o message.remainingQuantity
        \o message.executionId
        \o message.signedPriceLong
        \o message.tradeCondition

DecodeOrderExecutedAtPriceSizeMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderId.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET remainingQuantity == ReadBytes(executedQuantity.rest, 4) IN IF ~remainingQuantity.ok THEN Fail ELSE
    LET executionId == ReadBytes(remainingQuantity.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(executionId.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(signedPriceLong.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset        |-> timeOffset.value,
         orderId           |-> orderId.value,
         executedQuantity  |-> executedQuantity.value,
         remainingQuantity |-> remainingQuantity.value,
         executionId       |-> executionId.value,
         signedPriceLong   |-> signedPriceLong.value,
         tradeCondition    |-> tradeCondition.value ], tradeCondition.rest)

ZeroOrderExecutedAtPriceSizeMessage ==
    [ timeOffset        |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      executedQuantity  |-> [i \in 1 .. 4 |-> 0],
      remainingQuantity |-> [i \in 1 .. 4 |-> 0],
      executionId       |-> [i \in 1 .. 8 |-> 0],
      signedPriceLong   |-> [i \in 1 .. 8 |-> 0],
      tradeCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Order Executed At Price Size Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedAtPriceSizeMessage ==
    { ZeroOrderExecutedAtPriceSizeMessage }
        \cup { [ZeroOrderExecutedAtPriceSizeMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedAtPriceSizeMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedAtPriceSizeMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedAtPriceSizeMessage EXCEPT !.remainingQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedAtPriceSizeMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedAtPriceSizeMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedAtPriceSizeMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Reduce Size Long Message: 16 bytes                                      *)
(***************************************************************************)

ReduceSizeLongMessage ==
    [ timeOffset           : Sample(4),
      orderId              : Sample(8),
      canceledQuantityLong : Sample(4) ]

EncodeReduceSizeLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.canceledQuantityLong

DecodeReduceSizeLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET canceledQuantityLong == ReadBytes(orderId.rest, 4) IN IF ~canceledQuantityLong.ok THEN Fail ELSE
    Ok([ timeOffset           |-> timeOffset.value,
         orderId              |-> orderId.value,
         canceledQuantityLong |-> canceledQuantityLong.value ], canceledQuantityLong.rest)

ZeroReduceSizeLongMessage ==
    [ timeOffset           |-> [i \in 1 .. 4 |-> 0],
      orderId              |-> [i \in 1 .. 8 |-> 0],
      canceledQuantityLong |-> [i \in 1 .. 4 |-> 0] ]

(* Reduce Size Long Message at zero, then each field in turn at the values it is checked at *)
CheckedReduceSizeLongMessage ==
    { ZeroReduceSizeLongMessage }
        \cup { [ZeroReduceSizeLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroReduceSizeLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroReduceSizeLongMessage EXCEPT !.canceledQuantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Reduce Size Short Message: 14 bytes                                     *)
(***************************************************************************)

ReduceSizeShortMessage ==
    [ timeOffset            : Sample(4),
      orderId               : Sample(8),
      canceledQuantityShort : Sample(2) ]

EncodeReduceSizeShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.canceledQuantityShort

DecodeReduceSizeShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET canceledQuantityShort == ReadBytes(orderId.rest, 2) IN IF ~canceledQuantityShort.ok THEN Fail ELSE
    Ok([ timeOffset            |-> timeOffset.value,
         orderId               |-> orderId.value,
         canceledQuantityShort |-> canceledQuantityShort.value ], canceledQuantityShort.rest)

ZeroReduceSizeShortMessage ==
    [ timeOffset            |-> [i \in 1 .. 4 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      canceledQuantityShort |-> [i \in 1 .. 2 |-> 0] ]

(* Reduce Size Short Message at zero, then each field in turn at the values it is checked at *)
CheckedReduceSizeShortMessage ==
    { ZeroReduceSizeShortMessage }
        \cup { [ZeroReduceSizeShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroReduceSizeShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroReduceSizeShortMessage EXCEPT !.canceledQuantityShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Modify Order Long Message: 25 bytes                                     *)
(***************************************************************************)

ModifyOrderLongMessage ==
    [ timeOffset      : Sample(4),
      orderId         : Sample(8),
      quantityLong    : Sample(4),
      signedPriceLong : Sample(8),
      reserved1       : Sample(1) ]

EncodeModifyOrderLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.quantityLong
        \o message.signedPriceLong
        \o message.reserved1

DecodeModifyOrderLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(orderId.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(quantityLong.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(signedPriceLong.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ timeOffset      |-> timeOffset.value,
         orderId         |-> orderId.value,
         quantityLong    |-> quantityLong.value,
         signedPriceLong |-> signedPriceLong.value,
         reserved1       |-> reserved1.value ], reserved1.rest)

ZeroModifyOrderLongMessage ==
    [ timeOffset      |-> [i \in 1 .. 4 |-> 0],
      orderId         |-> [i \in 1 .. 8 |-> 0],
      quantityLong    |-> [i \in 1 .. 4 |-> 0],
      signedPriceLong |-> [i \in 1 .. 8 |-> 0],
      reserved1       |-> [i \in 1 .. 1 |-> 0] ]

(* Modify Order Long Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderLongMessage ==
    { ZeroModifyOrderLongMessage }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Modify Order Short Message: 17 bytes                                    *)
(***************************************************************************)

ModifyOrderShortMessage ==
    [ timeOffset       : Sample(4),
      orderId          : Sample(8),
      quantityShort    : Sample(2),
      signedPriceShort : Sample(2),
      reserved1        : Sample(1) ]

EncodeModifyOrderShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.quantityShort
        \o message.signedPriceShort
        \o message.reserved1

DecodeModifyOrderShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(orderId.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    LET signedPriceShort == ReadBytes(quantityShort.rest, 2) IN IF ~signedPriceShort.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(signedPriceShort.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    Ok([ timeOffset       |-> timeOffset.value,
         orderId          |-> orderId.value,
         quantityShort    |-> quantityShort.value,
         signedPriceShort |-> signedPriceShort.value,
         reserved1        |-> reserved1.value ], reserved1.rest)

ZeroModifyOrderShortMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      quantityShort    |-> [i \in 1 .. 2 |-> 0],
      signedPriceShort |-> [i \in 1 .. 2 |-> 0],
      reserved1        |-> [i \in 1 .. 1 |-> 0] ]

(* Modify Order Short Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderShortMessage ==
    { ZeroModifyOrderShortMessage }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.signedPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Delete Order Message: 12 bytes                                          *)
(***************************************************************************)

DeleteOrderMessage ==
    [ timeOffset : Sample(4),
      orderId    : Sample(8) ]

EncodeDeleteOrderMessage(message) ==
    message.timeOffset
        \o message.orderId

DecodeDeleteOrderMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value,
         orderId    |-> orderId.value ], orderId.rest)

ZeroDeleteOrderMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0],
      orderId    |-> [i \in 1 .. 8 |-> 0] ]

(* Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMessage ==
    { ZeroDeleteOrderMessage }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Long Message: 40 bytes                                            *)
(***************************************************************************)

TradeLongMessage ==
    [ timeOffset               : Sample(4),
      orderId                  : Sample(8),
      sideIndicator            : Sample(1),
      quantityLong             : Sample(4),
      complexInstrumentIdShort : Sample(6),
      signedPriceLong          : Sample(8),
      executionId              : Sample(8),
      tradeCondition           : Sample(1) ]

EncodeTradeLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.complexInstrumentIdShort
        \o message.signedPriceLong
        \o message.executionId
        \o message.tradeCondition

DecodeTradeLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET complexInstrumentIdShort == ReadBytes(quantityLong.rest, 6) IN IF ~complexInstrumentIdShort.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(complexInstrumentIdShort.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET executionId == ReadBytes(signedPriceLong.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset               |-> timeOffset.value,
         orderId                  |-> orderId.value,
         sideIndicator            |-> sideIndicator.value,
         quantityLong             |-> quantityLong.value,
         complexInstrumentIdShort |-> complexInstrumentIdShort.value,
         signedPriceLong          |-> signedPriceLong.value,
         executionId              |-> executionId.value,
         tradeCondition           |-> tradeCondition.value ], tradeCondition.rest)

ZeroTradeLongMessage ==
    [ timeOffset               |-> [i \in 1 .. 4 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      sideIndicator            |-> [i \in 1 .. 1 |-> 0],
      quantityLong             |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdShort |-> [i \in 1 .. 6 |-> 0],
      signedPriceLong          |-> [i \in 1 .. 8 |-> 0],
      executionId              |-> [i \in 1 .. 8 |-> 0],
      tradeCondition           |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Long Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeLongMessage ==
    { ZeroTradeLongMessage }
        \cup { [ZeroTradeLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradeLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeLongMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTradeLongMessage EXCEPT !.complexInstrumentIdShort = one] : one \in Sample(6) }
        \cup { [ZeroTradeLongMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroTradeLongMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTradeLongMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Short Message: 32 bytes                                           *)
(***************************************************************************)

TradeShortMessage ==
    [ timeOffset               : Sample(4),
      orderId                  : Sample(8),
      sideIndicator            : Sample(1),
      quantityShort            : Sample(2),
      complexInstrumentIdShort : Sample(6),
      signedPriceShort         : Sample(2),
      executionId              : Sample(8),
      tradeCondition           : Sample(1) ]

EncodeTradeShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityShort
        \o message.complexInstrumentIdShort
        \o message.signedPriceShort
        \o message.executionId
        \o message.tradeCondition

DecodeTradeShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(sideIndicator.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    LET complexInstrumentIdShort == ReadBytes(quantityShort.rest, 6) IN IF ~complexInstrumentIdShort.ok THEN Fail ELSE
    LET signedPriceShort == ReadBytes(complexInstrumentIdShort.rest, 2) IN IF ~signedPriceShort.ok THEN Fail ELSE
    LET executionId == ReadBytes(signedPriceShort.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset               |-> timeOffset.value,
         orderId                  |-> orderId.value,
         sideIndicator            |-> sideIndicator.value,
         quantityShort            |-> quantityShort.value,
         complexInstrumentIdShort |-> complexInstrumentIdShort.value,
         signedPriceShort         |-> signedPriceShort.value,
         executionId              |-> executionId.value,
         tradeCondition           |-> tradeCondition.value ], tradeCondition.rest)

ZeroTradeShortMessage ==
    [ timeOffset               |-> [i \in 1 .. 4 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      sideIndicator            |-> [i \in 1 .. 1 |-> 0],
      quantityShort            |-> [i \in 1 .. 2 |-> 0],
      complexInstrumentIdShort |-> [i \in 1 .. 6 |-> 0],
      signedPriceShort         |-> [i \in 1 .. 2 |-> 0],
      executionId              |-> [i \in 1 .. 8 |-> 0],
      tradeCondition           |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Short Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeShortMessage ==
    { ZeroTradeShortMessage }
        \cup { [ZeroTradeShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradeShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeShortMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }
        \cup { [ZeroTradeShortMessage EXCEPT !.complexInstrumentIdShort = one] : one \in Sample(6) }
        \cup { [ZeroTradeShortMessage EXCEPT !.signedPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroTradeShortMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTradeShortMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Futures Options Message: 40 bytes                                 *)
(***************************************************************************)

TradeFuturesOptionsMessage ==
    [ timeOffset               : Sample(4),
      orderId                  : Sample(8),
      sideIndicator            : Sample(1),
      quantityLong             : Sample(4),
      complexInstrumentIdShort : Sample(6),
      totalPrice               : Sample(8),
      executionId              : Sample(8),
      tradeCondition           : Sample(1) ]

EncodeTradeFuturesOptionsMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.complexInstrumentIdShort
        \o message.totalPrice
        \o message.executionId
        \o message.tradeCondition

DecodeTradeFuturesOptionsMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET complexInstrumentIdShort == ReadBytes(quantityLong.rest, 6) IN IF ~complexInstrumentIdShort.ok THEN Fail ELSE
    LET totalPrice == ReadBytes(complexInstrumentIdShort.rest, 8) IN IF ~totalPrice.ok THEN Fail ELSE
    LET executionId == ReadBytes(totalPrice.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset               |-> timeOffset.value,
         orderId                  |-> orderId.value,
         sideIndicator            |-> sideIndicator.value,
         quantityLong             |-> quantityLong.value,
         complexInstrumentIdShort |-> complexInstrumentIdShort.value,
         totalPrice               |-> totalPrice.value,
         executionId              |-> executionId.value,
         tradeCondition           |-> tradeCondition.value ], tradeCondition.rest)

ZeroTradeFuturesOptionsMessage ==
    [ timeOffset               |-> [i \in 1 .. 4 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      sideIndicator            |-> [i \in 1 .. 1 |-> 0],
      quantityLong             |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdShort |-> [i \in 1 .. 6 |-> 0],
      totalPrice               |-> [i \in 1 .. 8 |-> 0],
      executionId              |-> [i \in 1 .. 8 |-> 0],
      tradeCondition           |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Futures Options Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeFuturesOptionsMessage ==
    { ZeroTradeFuturesOptionsMessage }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.complexInstrumentIdShort = one] : one \in Sample(6) }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.totalPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTradeFuturesOptionsMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Auction Notification Message: 45 bytes                                  *)
(***************************************************************************)

AuctionNotificationMessage ==
    [ timeOffset               : Sample(4),
      complexInstrumentIdShort : Sample(6),
      auctionId                : Sample(8),
      auctionType              : Sample(1),
      side                     : Sample(1),
      signedPriceLong          : Sample(8),
      quantityLong             : Sample(4),
      customerIndicator        : Sample(1),
      participantId            : Sample(4),
      auctionEndOffset         : Sample(4),
      clientId                 : Sample(4) ]

EncodeAuctionNotificationMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentIdShort
        \o message.auctionId
        \o message.auctionType
        \o message.side
        \o message.signedPriceLong
        \o message.quantityLong
        \o message.customerIndicator
        \o message.participantId
        \o message.auctionEndOffset
        \o message.clientId

DecodeAuctionNotificationMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentIdShort == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentIdShort.ok THEN Fail ELSE
    LET auctionId == ReadBytes(complexInstrumentIdShort.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET auctionType == ReadBytes(auctionId.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET side == ReadBytes(auctionType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(side.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(signedPriceLong.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(quantityLong.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET participantId == ReadBytes(customerIndicator.rest, 4) IN IF ~participantId.ok THEN Fail ELSE
    LET auctionEndOffset == ReadBytes(participantId.rest, 4) IN IF ~auctionEndOffset.ok THEN Fail ELSE
    LET clientId == ReadBytes(auctionEndOffset.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    Ok([ timeOffset               |-> timeOffset.value,
         complexInstrumentIdShort |-> complexInstrumentIdShort.value,
         auctionId                |-> auctionId.value,
         auctionType              |-> auctionType.value,
         side                     |-> side.value,
         signedPriceLong          |-> signedPriceLong.value,
         quantityLong             |-> quantityLong.value,
         customerIndicator        |-> customerIndicator.value,
         participantId            |-> participantId.value,
         auctionEndOffset         |-> auctionEndOffset.value,
         clientId                 |-> clientId.value ], clientId.rest)

ZeroAuctionNotificationMessage ==
    [ timeOffset               |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdShort |-> [i \in 1 .. 6 |-> 0],
      auctionId                |-> [i \in 1 .. 8 |-> 0],
      auctionType              |-> [i \in 1 .. 1 |-> 0],
      side                     |-> [i \in 1 .. 1 |-> 0],
      signedPriceLong          |-> [i \in 1 .. 8 |-> 0],
      quantityLong             |-> [i \in 1 .. 4 |-> 0],
      customerIndicator        |-> [i \in 1 .. 1 |-> 0],
      participantId            |-> [i \in 1 .. 4 |-> 0],
      auctionEndOffset         |-> [i \in 1 .. 4 |-> 0],
      clientId                 |-> [i \in 1 .. 4 |-> 0] ]

(* Auction Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionNotificationMessage ==
    { ZeroAuctionNotificationMessage }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.complexInstrumentIdShort = one] : one \in Sample(6) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.participantId = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.auctionEndOffset = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.clientId = one] : one \in Sample(4) }

(***************************************************************************)
(* Auction Cancel Message: 12 bytes                                        *)
(***************************************************************************)

AuctionCancelMessage ==
    [ timeOffset : Sample(4),
      auctionId  : Sample(8) ]

EncodeAuctionCancelMessage(message) ==
    message.timeOffset
        \o message.auctionId

DecodeAuctionCancelMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET auctionId == ReadBytes(timeOffset.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value,
         auctionId  |-> auctionId.value ], auctionId.rest)

ZeroAuctionCancelMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0],
      auctionId  |-> [i \in 1 .. 8 |-> 0] ]

(* Auction Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionCancelMessage ==
    { ZeroAuctionCancelMessage }
        \cup { [ZeroAuctionCancelMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAuctionCancelMessage EXCEPT !.auctionId = one] : one \in Sample(8) }

(***************************************************************************)
(* Auction Trade Message: 32 bytes                                         *)
(***************************************************************************)

AuctionTradeMessage ==
    [ timeOffset      : Sample(4),
      auctionId       : Sample(8),
      executionId     : Sample(8),
      signedPriceLong : Sample(8),
      quantityLong    : Sample(4) ]

EncodeAuctionTradeMessage(message) ==
    message.timeOffset
        \o message.auctionId
        \o message.executionId
        \o message.signedPriceLong
        \o message.quantityLong

DecodeAuctionTradeMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET auctionId == ReadBytes(timeOffset.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET executionId == ReadBytes(auctionId.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(executionId.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(signedPriceLong.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    Ok([ timeOffset      |-> timeOffset.value,
         auctionId       |-> auctionId.value,
         executionId     |-> executionId.value,
         signedPriceLong |-> signedPriceLong.value,
         quantityLong    |-> quantityLong.value ], quantityLong.rest)

ZeroAuctionTradeMessage ==
    [ timeOffset      |-> [i \in 1 .. 4 |-> 0],
      auctionId       |-> [i \in 1 .. 8 |-> 0],
      executionId     |-> [i \in 1 .. 8 |-> 0],
      signedPriceLong |-> [i \in 1 .. 8 |-> 0],
      quantityLong    |-> [i \in 1 .. 4 |-> 0] ]

(* Auction Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionTradeMessage ==
    { ZeroAuctionTradeMessage }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Trading Status Message: 16 bytes                                        *)
(***************************************************************************)

TradingStatusMessage ==
    [ timeOffset       : Sample(4),
      complexSymbolId  : Sample(6),
      reserved2        : Sample(2),
      tradingStatus    : Sample(1),
      reserved1        : Sample(1),
      gthTradingStatus : Sample(1),
      secondReserved1  : Sample(1) ]

EncodeTradingStatusMessage(message) ==
    message.timeOffset
        \o message.complexSymbolId
        \o message.reserved2
        \o message.tradingStatus
        \o message.reserved1
        \o message.gthTradingStatus
        \o message.secondReserved1

DecodeTradingStatusMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexSymbolId == ReadBytes(timeOffset.rest, 6) IN IF ~complexSymbolId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(complexSymbolId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(reserved2.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(tradingStatus.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET gthTradingStatus == ReadBytes(reserved1.rest, 1) IN IF ~gthTradingStatus.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(gthTradingStatus.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    Ok([ timeOffset       |-> timeOffset.value,
         complexSymbolId  |-> complexSymbolId.value,
         reserved2        |-> reserved2.value,
         tradingStatus    |-> tradingStatus.value,
         reserved1        |-> reserved1.value,
         gthTradingStatus |-> gthTradingStatus.value,
         secondReserved1  |-> secondReserved1.value ], secondReserved1.rest)

ZeroTradingStatusMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      complexSymbolId  |-> [i \in 1 .. 6 |-> 0],
      reserved2        |-> [i \in 1 .. 2 |-> 0],
      tradingStatus    |-> [i \in 1 .. 1 |-> 0],
      reserved1        |-> [i \in 1 .. 1 |-> 0],
      gthTradingStatus |-> [i \in 1 .. 1 |-> 0],
      secondReserved1  |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingStatusMessage ==
    { ZeroTradingStatusMessage }
        \cup { [ZeroTradingStatusMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.complexSymbolId = one] : one \in Sample(6) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.gthTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Options Auction Update Message: 62 bytes                                *)
(***************************************************************************)

OptionsAuctionUpdateMessage ==
    [ timeOffset                : Sample(4),
      complexInstrumentIdLong   : Sample(8),
      auctionType               : Sample(1),
      referencePrice            : Sample(8),
      buyContracts              : Sample(4),
      sellContracts             : Sample(4),
      indicativePrice           : Sample(8),
      auctionOnlyPrice          : Sample(8),
      openingCondition          : Sample(1),
      compositeMarketBidPrice   : Sample(8),
      compositeMarketOfferPrice : Sample(8) ]

EncodeOptionsAuctionUpdateMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentIdLong
        \o message.auctionType
        \o message.referencePrice
        \o message.buyContracts
        \o message.sellContracts
        \o message.indicativePrice
        \o message.auctionOnlyPrice
        \o message.openingCondition
        \o message.compositeMarketBidPrice
        \o message.compositeMarketOfferPrice

DecodeOptionsAuctionUpdateMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentIdLong == ReadBytes(timeOffset.rest, 8) IN IF ~complexInstrumentIdLong.ok THEN Fail ELSE
    LET auctionType == ReadBytes(complexInstrumentIdLong.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(auctionType.rest, 8) IN IF ~referencePrice.ok THEN Fail ELSE
    LET buyContracts == ReadBytes(referencePrice.rest, 4) IN IF ~buyContracts.ok THEN Fail ELSE
    LET sellContracts == ReadBytes(buyContracts.rest, 4) IN IF ~sellContracts.ok THEN Fail ELSE
    LET indicativePrice == ReadBytes(sellContracts.rest, 8) IN IF ~indicativePrice.ok THEN Fail ELSE
    LET auctionOnlyPrice == ReadBytes(indicativePrice.rest, 8) IN IF ~auctionOnlyPrice.ok THEN Fail ELSE
    LET openingCondition == ReadBytes(auctionOnlyPrice.rest, 1) IN IF ~openingCondition.ok THEN Fail ELSE
    LET compositeMarketBidPrice == ReadBytes(openingCondition.rest, 8) IN IF ~compositeMarketBidPrice.ok THEN Fail ELSE
    LET compositeMarketOfferPrice == ReadBytes(compositeMarketBidPrice.rest, 8) IN IF ~compositeMarketOfferPrice.ok THEN Fail ELSE
    Ok([ timeOffset                |-> timeOffset.value,
         complexInstrumentIdLong   |-> complexInstrumentIdLong.value,
         auctionType               |-> auctionType.value,
         referencePrice            |-> referencePrice.value,
         buyContracts              |-> buyContracts.value,
         sellContracts             |-> sellContracts.value,
         indicativePrice           |-> indicativePrice.value,
         auctionOnlyPrice          |-> auctionOnlyPrice.value,
         openingCondition          |-> openingCondition.value,
         compositeMarketBidPrice   |-> compositeMarketBidPrice.value,
         compositeMarketOfferPrice |-> compositeMarketOfferPrice.value ], compositeMarketOfferPrice.rest)

ZeroOptionsAuctionUpdateMessage ==
    [ timeOffset                |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdLong   |-> [i \in 1 .. 8 |-> 0],
      auctionType               |-> [i \in 1 .. 1 |-> 0],
      referencePrice            |-> [i \in 1 .. 8 |-> 0],
      buyContracts              |-> [i \in 1 .. 4 |-> 0],
      sellContracts             |-> [i \in 1 .. 4 |-> 0],
      indicativePrice           |-> [i \in 1 .. 8 |-> 0],
      auctionOnlyPrice          |-> [i \in 1 .. 8 |-> 0],
      openingCondition          |-> [i \in 1 .. 1 |-> 0],
      compositeMarketBidPrice   |-> [i \in 1 .. 8 |-> 0],
      compositeMarketOfferPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Options Auction Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsAuctionUpdateMessage ==
    { ZeroOptionsAuctionUpdateMessage }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.complexInstrumentIdLong = one] : one \in Sample(8) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.referencePrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.buyContracts = one] : one \in Sample(4) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.sellContracts = one] : one \in Sample(4) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.indicativePrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.auctionOnlyPrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.openingCondition = one] : one \in Sample(1) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.compositeMarketBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionsAuctionUpdateMessage EXCEPT !.compositeMarketOfferPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Auction Summary Message: 25 bytes                                       *)
(***************************************************************************)

AuctionSummaryMessage ==
    [ timeOffset              : Sample(4),
      complexInstrumentIdLong : Sample(8),
      auctionType             : Sample(1),
      signedPriceLong         : Sample(8),
      quantityLong            : Sample(4) ]

EncodeAuctionSummaryMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentIdLong
        \o message.auctionType
        \o message.signedPriceLong
        \o message.quantityLong

DecodeAuctionSummaryMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentIdLong == ReadBytes(timeOffset.rest, 8) IN IF ~complexInstrumentIdLong.ok THEN Fail ELSE
    LET auctionType == ReadBytes(complexInstrumentIdLong.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET signedPriceLong == ReadBytes(auctionType.rest, 8) IN IF ~signedPriceLong.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(signedPriceLong.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    Ok([ timeOffset              |-> timeOffset.value,
         complexInstrumentIdLong |-> complexInstrumentIdLong.value,
         auctionType             |-> auctionType.value,
         signedPriceLong         |-> signedPriceLong.value,
         quantityLong            |-> quantityLong.value ], quantityLong.rest)

ZeroAuctionSummaryMessage ==
    [ timeOffset              |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentIdLong |-> [i \in 1 .. 8 |-> 0],
      auctionType             |-> [i \in 1 .. 1 |-> 0],
      signedPriceLong         |-> [i \in 1 .. 8 |-> 0],
      quantityLong            |-> [i \in 1 .. 4 |-> 0] ]

(* Auction Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionSummaryMessage ==
    { ZeroAuctionSummaryMessage }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.complexInstrumentIdLong = one] : one \in Sample(8) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.signedPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroAuctionSummaryMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* End Of Session Message: 4 bytes                                         *)
(***************************************************************************)

EndOfSessionMessage ==
    [ timeOffset : Sample(4) ]

EncodeEndOfSessionMessage(message) ==
    message.timeOffset

DecodeEndOfSessionMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroEndOfSessionMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* End Of Session Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSessionMessage ==
    { ZeroEndOfSessionMessage }
        \cup { [ZeroEndOfSessionMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

TimeReferenceMessageCode == 177  \* 0xb1
TimeMessageCode == 32  \* 0x20
UnitClearMessageCode == 151  \* 0x97
TransactionBeginMessageCode == 188  \* 0xbc
TransactionEndMessageCode == 189  \* 0xbd
ComplexOptionsFuturesInstrumentDefinitionMessageCode == 252  \* 0xfc
SymbolMappingMessageCode == 46  \* 0x2e
AddOrderLongMessageCode == 33  \* 0x21
AddOrderShortMessageCode == 34  \* 0x22
AddOrderExpandedMessageCode == 47  \* 0x2f
OrderExecutedMessageCode == 35  \* 0x23
OrderExecutedAtPriceSizeMessageCode == 36  \* 0x24
ReduceSizeLongMessageCode == 37  \* 0x25
ReduceSizeShortMessageCode == 38  \* 0x26
ModifyOrderLongMessageCode == 39  \* 0x27
ModifyOrderShortMessageCode == 40  \* 0x28
DeleteOrderMessageCode == 41  \* 0x29
TradeLongMessageCode == 42  \* 0x2a
TradeShortMessageCode == 43  \* 0x2b
TradeFuturesOptionsMessageCode == 253  \* 0xfd
AuctionNotificationMessageCode == 173  \* 0xad
AuctionCancelMessageCode == 174  \* 0xae
AuctionTradeMessageCode == 175  \* 0xaf
TradingStatusMessageCode == 49  \* 0x31
OptionsAuctionUpdateMessageCode == 209  \* 0xd1
AuctionSummaryMessageCode == 150  \* 0x96
EndOfSessionMessageCode == 45  \* 0x2d

Payload ==
    [ tag : {TimeReferenceMessageCode}, body : TimeReferenceMessage ]
        \cup [ tag : {TimeMessageCode}, body : TimeMessage ]
        \cup [ tag : {UnitClearMessageCode}, body : UnitClearMessage ]
        \cup [ tag : {TransactionBeginMessageCode}, body : TransactionBeginMessage ]
        \cup [ tag : {TransactionEndMessageCode}, body : TransactionEndMessage ]
        \cup [ tag : {ComplexOptionsFuturesInstrumentDefinitionMessageCode}, body : ComplexOptionsFuturesInstrumentDefinitionMessage ]
        \cup [ tag : {SymbolMappingMessageCode}, body : SymbolMappingMessage ]
        \cup [ tag : {AddOrderLongMessageCode}, body : AddOrderLongMessage ]
        \cup [ tag : {AddOrderShortMessageCode}, body : AddOrderShortMessage ]
        \cup [ tag : {AddOrderExpandedMessageCode}, body : AddOrderExpandedMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]
        \cup [ tag : {OrderExecutedAtPriceSizeMessageCode}, body : OrderExecutedAtPriceSizeMessage ]
        \cup [ tag : {ReduceSizeLongMessageCode}, body : ReduceSizeLongMessage ]
        \cup [ tag : {ReduceSizeShortMessageCode}, body : ReduceSizeShortMessage ]
        \cup [ tag : {ModifyOrderLongMessageCode}, body : ModifyOrderLongMessage ]
        \cup [ tag : {ModifyOrderShortMessageCode}, body : ModifyOrderShortMessage ]
        \cup [ tag : {DeleteOrderMessageCode}, body : DeleteOrderMessage ]
        \cup [ tag : {TradeLongMessageCode}, body : TradeLongMessage ]
        \cup [ tag : {TradeShortMessageCode}, body : TradeShortMessage ]
        \cup [ tag : {TradeFuturesOptionsMessageCode}, body : TradeFuturesOptionsMessage ]
        \cup [ tag : {AuctionNotificationMessageCode}, body : AuctionNotificationMessage ]
        \cup [ tag : {AuctionCancelMessageCode}, body : AuctionCancelMessage ]
        \cup [ tag : {AuctionTradeMessageCode}, body : AuctionTradeMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]
        \cup [ tag : {OptionsAuctionUpdateMessageCode}, body : OptionsAuctionUpdateMessage ]
        \cup [ tag : {AuctionSummaryMessageCode}, body : AuctionSummaryMessage ]
        \cup [ tag : {EndOfSessionMessageCode}, body : EndOfSessionMessage ]

EncodePayload(message) ==
    CASE message.tag = TimeReferenceMessageCode -> EncodeTimeReferenceMessage(message.body)
      [] message.tag = TimeMessageCode -> EncodeTimeMessage(message.body)
      [] message.tag = UnitClearMessageCode -> EncodeUnitClearMessage(message.body)
      [] message.tag = TransactionBeginMessageCode -> EncodeTransactionBeginMessage(message.body)
      [] message.tag = TransactionEndMessageCode -> EncodeTransactionEndMessage(message.body)
      [] message.tag = ComplexOptionsFuturesInstrumentDefinitionMessageCode -> EncodeComplexOptionsFuturesInstrumentDefinitionMessage(message.body)
      [] message.tag = SymbolMappingMessageCode -> EncodeSymbolMappingMessage(message.body)
      [] message.tag = AddOrderLongMessageCode -> EncodeAddOrderLongMessage(message.body)
      [] message.tag = AddOrderShortMessageCode -> EncodeAddOrderShortMessage(message.body)
      [] message.tag = AddOrderExpandedMessageCode -> EncodeAddOrderExpandedMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)
      [] message.tag = OrderExecutedAtPriceSizeMessageCode -> EncodeOrderExecutedAtPriceSizeMessage(message.body)
      [] message.tag = ReduceSizeLongMessageCode -> EncodeReduceSizeLongMessage(message.body)
      [] message.tag = ReduceSizeShortMessageCode -> EncodeReduceSizeShortMessage(message.body)
      [] message.tag = ModifyOrderLongMessageCode -> EncodeModifyOrderLongMessage(message.body)
      [] message.tag = ModifyOrderShortMessageCode -> EncodeModifyOrderShortMessage(message.body)
      [] message.tag = DeleteOrderMessageCode -> EncodeDeleteOrderMessage(message.body)
      [] message.tag = TradeLongMessageCode -> EncodeTradeLongMessage(message.body)
      [] message.tag = TradeShortMessageCode -> EncodeTradeShortMessage(message.body)
      [] message.tag = TradeFuturesOptionsMessageCode -> EncodeTradeFuturesOptionsMessage(message.body)
      [] message.tag = AuctionNotificationMessageCode -> EncodeAuctionNotificationMessage(message.body)
      [] message.tag = AuctionCancelMessageCode -> EncodeAuctionCancelMessage(message.body)
      [] message.tag = AuctionTradeMessageCode -> EncodeAuctionTradeMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)
      [] message.tag = OptionsAuctionUpdateMessageCode -> EncodeOptionsAuctionUpdateMessage(message.body)
      [] message.tag = AuctionSummaryMessageCode -> EncodeAuctionSummaryMessage(message.body)
      [] message.tag = EndOfSessionMessageCode -> EncodeEndOfSessionMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TimeReferenceMessageCode -> DecodeTimeReferenceMessage(bytes)
              [] tag = TimeMessageCode -> DecodeTimeMessage(bytes)
              [] tag = UnitClearMessageCode -> DecodeUnitClearMessage(bytes)
              [] tag = TransactionBeginMessageCode -> DecodeTransactionBeginMessage(bytes)
              [] tag = TransactionEndMessageCode -> DecodeTransactionEndMessage(bytes)
              [] tag = ComplexOptionsFuturesInstrumentDefinitionMessageCode -> DecodeComplexOptionsFuturesInstrumentDefinitionMessage(bytes)
              [] tag = SymbolMappingMessageCode -> DecodeSymbolMappingMessage(bytes)
              [] tag = AddOrderLongMessageCode -> DecodeAddOrderLongMessage(bytes)
              [] tag = AddOrderShortMessageCode -> DecodeAddOrderShortMessage(bytes)
              [] tag = AddOrderExpandedMessageCode -> DecodeAddOrderExpandedMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] tag = OrderExecutedAtPriceSizeMessageCode -> DecodeOrderExecutedAtPriceSizeMessage(bytes)
              [] tag = ReduceSizeLongMessageCode -> DecodeReduceSizeLongMessage(bytes)
              [] tag = ReduceSizeShortMessageCode -> DecodeReduceSizeShortMessage(bytes)
              [] tag = ModifyOrderLongMessageCode -> DecodeModifyOrderLongMessage(bytes)
              [] tag = ModifyOrderShortMessageCode -> DecodeModifyOrderShortMessage(bytes)
              [] tag = DeleteOrderMessageCode -> DecodeDeleteOrderMessage(bytes)
              [] tag = TradeLongMessageCode -> DecodeTradeLongMessage(bytes)
              [] tag = TradeShortMessageCode -> DecodeTradeShortMessage(bytes)
              [] tag = TradeFuturesOptionsMessageCode -> DecodeTradeFuturesOptionsMessage(bytes)
              [] tag = AuctionNotificationMessageCode -> DecodeAuctionNotificationMessage(bytes)
              [] tag = AuctionCancelMessageCode -> DecodeAuctionCancelMessage(bytes)
              [] tag = AuctionTradeMessageCode -> DecodeAuctionTradeMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] tag = OptionsAuctionUpdateMessageCode -> DecodeOptionsAuctionUpdateMessage(bytes)
              [] tag = AuctionSummaryMessageCode -> DecodeAuctionSummaryMessage(bytes)
              [] tag = EndOfSessionMessageCode -> DecodeEndOfSessionMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TimeReferenceMessageCode, body |-> ZeroTimeReferenceMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TimeReferenceMessageCode, body |-> one] : one \in CheckedTimeReferenceMessage }
        \cup { [tag |-> TimeMessageCode, body |-> one] : one \in CheckedTimeMessage }
        \cup { [tag |-> UnitClearMessageCode, body |-> one] : one \in CheckedUnitClearMessage }
        \cup { [tag |-> TransactionBeginMessageCode, body |-> one] : one \in CheckedTransactionBeginMessage }
        \cup { [tag |-> TransactionEndMessageCode, body |-> one] : one \in CheckedTransactionEndMessage }
        \cup { [tag |-> ComplexOptionsFuturesInstrumentDefinitionMessageCode, body |-> one] : one \in CheckedComplexOptionsFuturesInstrumentDefinitionMessage }
        \cup { [tag |-> SymbolMappingMessageCode, body |-> one] : one \in CheckedSymbolMappingMessage }
        \cup { [tag |-> AddOrderLongMessageCode, body |-> one] : one \in CheckedAddOrderLongMessage }
        \cup { [tag |-> AddOrderShortMessageCode, body |-> one] : one \in CheckedAddOrderShortMessage }
        \cup { [tag |-> AddOrderExpandedMessageCode, body |-> one] : one \in CheckedAddOrderExpandedMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }
        \cup { [tag |-> OrderExecutedAtPriceSizeMessageCode, body |-> one] : one \in CheckedOrderExecutedAtPriceSizeMessage }
        \cup { [tag |-> ReduceSizeLongMessageCode, body |-> one] : one \in CheckedReduceSizeLongMessage }
        \cup { [tag |-> ReduceSizeShortMessageCode, body |-> one] : one \in CheckedReduceSizeShortMessage }
        \cup { [tag |-> ModifyOrderLongMessageCode, body |-> one] : one \in CheckedModifyOrderLongMessage }
        \cup { [tag |-> ModifyOrderShortMessageCode, body |-> one] : one \in CheckedModifyOrderShortMessage }
        \cup { [tag |-> DeleteOrderMessageCode, body |-> one] : one \in CheckedDeleteOrderMessage }
        \cup { [tag |-> TradeLongMessageCode, body |-> one] : one \in CheckedTradeLongMessage }
        \cup { [tag |-> TradeShortMessageCode, body |-> one] : one \in CheckedTradeShortMessage }
        \cup { [tag |-> TradeFuturesOptionsMessageCode, body |-> one] : one \in CheckedTradeFuturesOptionsMessage }
        \cup { [tag |-> AuctionNotificationMessageCode, body |-> one] : one \in CheckedAuctionNotificationMessage }
        \cup { [tag |-> AuctionCancelMessageCode, body |-> one] : one \in CheckedAuctionCancelMessage }
        \cup { [tag |-> AuctionTradeMessageCode, body |-> one] : one \in CheckedAuctionTradeMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }
        \cup { [tag |-> OptionsAuctionUpdateMessageCode, body |-> one] : one \in CheckedOptionsAuctionUpdateMessage }
        \cup { [tag |-> AuctionSummaryMessageCode, body |-> one] : one \in CheckedAuctionSummaryMessage }
        \cup { [tag |-> EndOfSessionMessageCode, body |-> one] : one \in CheckedEndOfSessionMessage }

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
    IN  EncodeUIntBE(Len(body) + 1, 1) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 1 IN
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> TimeReferenceMessageCode, body |-> ZeroTimeReferenceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TimeMessageCode, body |-> ZeroTimeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> UnitClearMessageCode, body |-> ZeroUnitClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TransactionBeginMessageCode, body |-> ZeroTransactionBeginMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TransactionEndMessageCode, body |-> ZeroTransactionEndMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexOptionsFuturesInstrumentDefinitionMessageCode, body |-> ZeroComplexOptionsFuturesInstrumentDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SymbolMappingMessageCode, body |-> ZeroSymbolMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderLongMessageCode, body |-> ZeroAddOrderLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderShortMessageCode, body |-> ZeroAddOrderShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderExpandedMessageCode, body |-> ZeroAddOrderExpandedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedMessageCode, body |-> ZeroOrderExecutedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedAtPriceSizeMessageCode, body |-> ZeroOrderExecutedAtPriceSizeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReduceSizeLongMessageCode, body |-> ZeroReduceSizeLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReduceSizeShortMessageCode, body |-> ZeroReduceSizeShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderLongMessageCode, body |-> ZeroModifyOrderLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderShortMessageCode, body |-> ZeroModifyOrderShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderMessageCode, body |-> ZeroDeleteOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeLongMessageCode, body |-> ZeroTradeLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeShortMessageCode, body |-> ZeroTradeShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeFuturesOptionsMessageCode, body |-> ZeroTradeFuturesOptionsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AuctionNotificationMessageCode, body |-> ZeroAuctionNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AuctionCancelMessageCode, body |-> ZeroAuctionCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AuctionTradeMessageCode, body |-> ZeroAuctionTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionsAuctionUpdateMessageCode, body |-> ZeroOptionsAuctionUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AuctionSummaryMessageCode, body |-> ZeroAuctionSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfSessionMessageCode, body |-> ZeroEndOfSessionMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ length   : Sample(2),
      unit     : Sample(1),
      sequence : Sample(4),
      message  : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.length
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.unit
        \o message.sequence
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET length == ReadBytes(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(length.rest, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET unit == ReadBytes(messageCount.rest, 1) IN IF ~unit.ok THEN Fail ELSE
    LET sequence == ReadBytes(unit.rest, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET message == ReadMessageList(sequence.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ length   |-> length.value,
         unit     |-> unit.value,
         sequence |-> sequence.value,
         message  |-> message.value ], message.rest)

ZeroPacket ==
    [ length   |-> [i \in 1 .. 2 |-> 0],
      unit     |-> [i \in 1 .. 1 |-> 0],
      sequence |-> [i \in 1 .. 4 |-> 0],
      message  |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.length = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.unit = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sequence = one] : one \in Sample(4) }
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

(* Every Time Reference Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimeReferenceMessage ==
    \A message \in CheckedTimeReferenceMessage :
        LET read == DecodeTimeReferenceMessage(EncodeTimeReferenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimeMessage ==
    \A message \in CheckedTimeMessage :
        LET read == DecodeTimeMessage(EncodeTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitClearMessage ==
    \A message \in CheckedUnitClearMessage :
        LET read == DecodeUnitClearMessage(EncodeUnitClearMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transaction Begin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactionBeginMessage ==
    \A message \in CheckedTransactionBeginMessage :
        LET read == DecodeTransactionBeginMessage(EncodeTransactionBeginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transaction End Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactionEndMessage ==
    \A message \in CheckedTransactionEndMessage :
        LET read == DecodeTransactionEndMessage(EncodeTransactionEndMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexLeg ==
    \A message \in CheckedComplexLeg :
        LET read == DecodeComplexLeg(EncodeComplexLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Price Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesPriceLeg ==
    \A message \in CheckedFuturesPriceLeg :
        LET read == DecodeFuturesPriceLeg(EncodeFuturesPriceLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Options Futures Instrument Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexOptionsFuturesInstrumentDefinitionMessage ==
    \A message \in CheckedComplexOptionsFuturesInstrumentDefinitionMessage :
        LET read == DecodeComplexOptionsFuturesInstrumentDefinitionMessage(EncodeComplexOptionsFuturesInstrumentDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolMappingMessage ==
    \A message \in CheckedSymbolMappingMessage :
        LET read == DecodeSymbolMappingMessage(EncodeSymbolMappingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderLongMessage ==
    \A message \in CheckedAddOrderLongMessage :
        LET read == DecodeAddOrderLongMessage(EncodeAddOrderLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderShortMessage ==
    \A message \in CheckedAddOrderShortMessage :
        LET read == DecodeAddOrderShortMessage(EncodeAddOrderShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Expanded Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderExpandedMessage ==
    \A message \in CheckedAddOrderExpandedMessage :
        LET read == DecodeAddOrderExpandedMessage(EncodeAddOrderExpandedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedMessage ==
    \A message \in CheckedOrderExecutedMessage :
        LET read == DecodeOrderExecutedMessage(EncodeOrderExecutedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Executed At Price Size Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedAtPriceSizeMessage ==
    \A message \in CheckedOrderExecutedAtPriceSizeMessage :
        LET read == DecodeOrderExecutedAtPriceSizeMessage(EncodeOrderExecutedAtPriceSizeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reduce Size Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReduceSizeLongMessage ==
    \A message \in CheckedReduceSizeLongMessage :
        LET read == DecodeReduceSizeLongMessage(EncodeReduceSizeLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reduce Size Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReduceSizeShortMessage ==
    \A message \in CheckedReduceSizeShortMessage :
        LET read == DecodeReduceSizeShortMessage(EncodeReduceSizeShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderLongMessage ==
    \A message \in CheckedModifyOrderLongMessage :
        LET read == DecodeModifyOrderLongMessage(EncodeModifyOrderLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderShortMessage ==
    \A message \in CheckedModifyOrderShortMessage :
        LET read == DecodeModifyOrderShortMessage(EncodeModifyOrderShortMessage(message))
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

(* Every Trade Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeLongMessage ==
    \A message \in CheckedTradeLongMessage :
        LET read == DecodeTradeLongMessage(EncodeTradeLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeShortMessage ==
    \A message \in CheckedTradeShortMessage :
        LET read == DecodeTradeShortMessage(EncodeTradeShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Futures Options Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeFuturesOptionsMessage ==
    \A message \in CheckedTradeFuturesOptionsMessage :
        LET read == DecodeTradeFuturesOptionsMessage(EncodeTradeFuturesOptionsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionNotificationMessage ==
    \A message \in CheckedAuctionNotificationMessage :
        LET read == DecodeAuctionNotificationMessage(EncodeAuctionNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionCancelMessage ==
    \A message \in CheckedAuctionCancelMessage :
        LET read == DecodeAuctionCancelMessage(EncodeAuctionCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionTradeMessage ==
    \A message \in CheckedAuctionTradeMessage :
        LET read == DecodeAuctionTradeMessage(EncodeAuctionTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingStatusMessage ==
    \A message \in CheckedTradingStatusMessage :
        LET read == DecodeTradingStatusMessage(EncodeTradingStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Options Auction Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsAuctionUpdateMessage ==
    \A message \in CheckedOptionsAuctionUpdateMessage :
        LET read == DecodeOptionsAuctionUpdateMessage(EncodeOptionsAuctionUpdateMessage(message))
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

(* Every End Of Session Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSessionMessage ==
    \A message \in CheckedEndOfSessionMessage :
        LET read == DecodeEndOfSessionMessage(EncodeEndOfSessionMessage(message))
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
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 0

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

(* Time Reference Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimeReferenceMessage ==
    << [ value |-> [ midnightReference |-> Placed(1, 4),
                     time              |-> Placed(5, 4),
                     timeOffset        |-> Placed(9, 4),
                     tradeDate         |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Time Reference Message writes every byte where the model places it, and reads it from there *)
LayoutTimeReferenceMessage ==
    \A at \in DOMAIN LaidTimeReferenceMessage :
        LET laid == LaidTimeReferenceMessage[at]
            read == DecodeTimeReferenceMessage(laid.sent)
        IN  /\ EncodeTimeReferenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimeMessage ==
    << [ value |-> [ time      |-> Placed(1, 4),
                     epochTime |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Time Message writes every byte where the model places it, and reads it from there *)
LayoutTimeMessage ==
    \A at \in DOMAIN LaidTimeMessage :
        LET laid == LaidTimeMessage[at]
            read == DecodeTimeMessage(laid.sent)
        IN  /\ EncodeTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitClearMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Unit Clear Message writes every byte where the model places it, and reads it from there *)
LayoutUnitClearMessage ==
    \A at \in DOMAIN LaidUnitClearMessage :
        LET laid == LaidUnitClearMessage[at]
            read == DecodeUnitClearMessage(laid.sent)
        IN  /\ EncodeUnitClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transaction Begin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactionBeginMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Transaction Begin Message writes every byte where the model places it, and reads it from there *)
LayoutTransactionBeginMessage ==
    \A at \in DOMAIN LaidTransactionBeginMessage :
        LET laid == LaidTransactionBeginMessage[at]
            read == DecodeTransactionBeginMessage(laid.sent)
        IN  /\ EncodeTransactionBeginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transaction End Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactionEndMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Transaction End Message writes every byte where the model places it, and reads it from there *)
LayoutTransactionEndMessage ==
    \A at \in DOMAIN LaidTransactionEndMessage :
        LET laid == LaidTransactionEndMessage[at]
            read == DecodeTransactionEndMessage(laid.sent)
        IN  /\ EncodeTransactionEndMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexLeg ==
    << [ value |-> [ legSymbol       |-> Placed(1, 6),
                     legRatio        |-> Placed(7, 4),
                     legSecurityType |-> Placed(11, 1) ],
         sent  |-> Placed(1, 11) ] >>

(* Complex Leg writes every byte where the model places it, and reads it from there *)
LayoutComplexLeg ==
    \A at \in DOMAIN LaidComplexLeg :
        LET laid == LaidComplexLeg[at]
            read == DecodeComplexLeg(laid.sent)
        IN  /\ EncodeComplexLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Price Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesPriceLeg ==
    << [ value |-> [ legIndex        |-> Placed(1, 1),
                     futuresLegPrice |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Futures Price Leg writes every byte where the model places it, and reads it from there *)
LayoutFuturesPriceLeg ==
    \A at \in DOMAIN LaidFuturesPriceLeg :
        LET laid == LaidFuturesPriceLeg[at]
            read == DecodeFuturesPriceLeg(laid.sent)
        IN  /\ EncodeFuturesPriceLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Options Futures Instrument Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexOptionsFuturesInstrumentDefinitionMessage ==
    << [ value |-> [ timeOffset                  |-> Placed(1, 4),
                     complexInstrumentIdShort    |-> Placed(5, 6),
                     complexInstrumentUnderlying |-> Placed(11, 8),
                     complexInstrumentType       |-> Placed(19, 1),
                     reserved3                   |-> Placed(20, 3),
                     complexLeg                  |-> <<LaidComplexLeg[1].value, LaidComplexLeg[1].value>>,
                     futuresPriceLeg             |-> <<LaidFuturesPriceLeg[1].value, LaidFuturesPriceLeg[1].value>> ],
         sent  |-> Placed(1, 22) \o <<2, 2>> \o LaidComplexLeg[1].sent \o LaidComplexLeg[1].sent \o LaidFuturesPriceLeg[1].sent \o LaidFuturesPriceLeg[1].sent ] >>

(* Complex Options Futures Instrument Definition Message writes every byte where the model places it, and reads it from there *)
LayoutComplexOptionsFuturesInstrumentDefinitionMessage ==
    \A at \in DOMAIN LaidComplexOptionsFuturesInstrumentDefinitionMessage :
        LET laid == LaidComplexOptionsFuturesInstrumentDefinitionMessage[at]
            read == DecodeComplexOptionsFuturesInstrumentDefinitionMessage(laid.sent)
        IN  /\ EncodeComplexOptionsFuturesInstrumentDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolMappingMessage ==
    << [ value |-> [ feedSymbol      |-> Placed(1, 6),
                     osiSymbol       |-> Placed(7, 21),
                     symbolCondition |-> Placed(28, 1),
                     underlying      |-> Placed(29, 8) ],
         sent  |-> Placed(1, 36) ] >>

(* Symbol Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolMappingMessage ==
    \A at \in DOMAIN LaidSymbolMappingMessage :
        LET laid == LaidSymbolMappingMessage[at]
            read == DecodeSymbolMappingMessage(laid.sent)
        IN  /\ EncodeSymbolMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderLongMessage ==
    << [ value |-> [ timeOffset               |-> Placed(1, 4),
                     orderId                  |-> Placed(5, 8),
                     sideIndicator            |-> Placed(13, 1),
                     quantityLong             |-> Placed(14, 4),
                     complexInstrumentIdShort |-> Placed(18, 6),
                     signedPriceLong          |-> Placed(24, 8),
                     reserved1                |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Add Order Long Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderLongMessage ==
    \A at \in DOMAIN LaidAddOrderLongMessage :
        LET laid == LaidAddOrderLongMessage[at]
            read == DecodeAddOrderLongMessage(laid.sent)
        IN  /\ EncodeAddOrderLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderShortMessage ==
    << [ value |-> [ timeOffset               |-> Placed(1, 4),
                     orderId                  |-> Placed(5, 8),
                     sideIndicator            |-> Placed(13, 1),
                     quantityShort            |-> Placed(14, 2),
                     complexInstrumentIdShort |-> Placed(16, 6),
                     signedPriceShort         |-> Placed(22, 2),
                     reserved1                |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

(* Add Order Short Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderShortMessage ==
    \A at \in DOMAIN LaidAddOrderShortMessage :
        LET laid == LaidAddOrderShortMessage[at]
            read == DecodeAddOrderShortMessage(laid.sent)
        IN  /\ EncodeAddOrderShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Expanded Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderExpandedMessage ==
    << [ value |-> [ timeOffset              |-> Placed(1, 4),
                     orderId                 |-> Placed(5, 8),
                     sideIndicator           |-> Placed(13, 1),
                     quantityLong            |-> Placed(14, 4),
                     complexInstrumentIdLong |-> Placed(18, 8),
                     signedPriceLong         |-> Placed(26, 8),
                     reserved1               |-> Placed(34, 1),
                     participantId           |-> Placed(35, 4),
                     customerIndicator       |-> Placed(39, 1),
                     clientId                |-> Placed(40, 4),
                     reserved5               |-> Placed(44, 5) ],
         sent  |-> Placed(1, 48) ] >>

(* Add Order Expanded Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderExpandedMessage ==
    \A at \in DOMAIN LaidAddOrderExpandedMessage :
        LET laid == LaidAddOrderExpandedMessage[at]
            read == DecodeAddOrderExpandedMessage(laid.sent)
        IN  /\ EncodeAddOrderExpandedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     orderId          |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 4),
                     executionId      |-> Placed(17, 8),
                     tradeCondition   |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedMessage ==
    \A at \in DOMAIN LaidOrderExecutedMessage :
        LET laid == LaidOrderExecutedMessage[at]
            read == DecodeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed At Price Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedAtPriceSizeMessage ==
    << [ value |-> [ timeOffset        |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     executedQuantity  |-> Placed(13, 4),
                     remainingQuantity |-> Placed(17, 4),
                     executionId       |-> Placed(21, 8),
                     signedPriceLong   |-> Placed(29, 8),
                     tradeCondition    |-> Placed(37, 1) ],
         sent  |-> Placed(1, 37) ] >>

(* Order Executed At Price Size Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedAtPriceSizeMessage ==
    \A at \in DOMAIN LaidOrderExecutedAtPriceSizeMessage :
        LET laid == LaidOrderExecutedAtPriceSizeMessage[at]
            read == DecodeOrderExecutedAtPriceSizeMessage(laid.sent)
        IN  /\ EncodeOrderExecutedAtPriceSizeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reduce Size Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReduceSizeLongMessage ==
    << [ value |-> [ timeOffset           |-> Placed(1, 4),
                     orderId              |-> Placed(5, 8),
                     canceledQuantityLong |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Reduce Size Long Message writes every byte where the model places it, and reads it from there *)
LayoutReduceSizeLongMessage ==
    \A at \in DOMAIN LaidReduceSizeLongMessage :
        LET laid == LaidReduceSizeLongMessage[at]
            read == DecodeReduceSizeLongMessage(laid.sent)
        IN  /\ EncodeReduceSizeLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reduce Size Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReduceSizeShortMessage ==
    << [ value |-> [ timeOffset            |-> Placed(1, 4),
                     orderId               |-> Placed(5, 8),
                     canceledQuantityShort |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Reduce Size Short Message writes every byte where the model places it, and reads it from there *)
LayoutReduceSizeShortMessage ==
    \A at \in DOMAIN LaidReduceSizeShortMessage :
        LET laid == LaidReduceSizeShortMessage[at]
            read == DecodeReduceSizeShortMessage(laid.sent)
        IN  /\ EncodeReduceSizeShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderLongMessage ==
    << [ value |-> [ timeOffset      |-> Placed(1, 4),
                     orderId         |-> Placed(5, 8),
                     quantityLong    |-> Placed(13, 4),
                     signedPriceLong |-> Placed(17, 8),
                     reserved1       |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Modify Order Long Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderLongMessage ==
    \A at \in DOMAIN LaidModifyOrderLongMessage :
        LET laid == LaidModifyOrderLongMessage[at]
            read == DecodeModifyOrderLongMessage(laid.sent)
        IN  /\ EncodeModifyOrderLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderShortMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     orderId          |-> Placed(5, 8),
                     quantityShort    |-> Placed(13, 2),
                     signedPriceShort |-> Placed(15, 2),
                     reserved1        |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Modify Order Short Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderShortMessage ==
    \A at \in DOMAIN LaidModifyOrderShortMessage :
        LET laid == LaidModifyOrderShortMessage[at]
            read == DecodeModifyOrderShortMessage(laid.sent)
        IN  /\ EncodeModifyOrderShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4),
                     orderId    |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderMessage ==
    \A at \in DOMAIN LaidDeleteOrderMessage :
        LET laid == LaidDeleteOrderMessage[at]
            read == DecodeDeleteOrderMessage(laid.sent)
        IN  /\ EncodeDeleteOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeLongMessage ==
    << [ value |-> [ timeOffset               |-> Placed(1, 4),
                     orderId                  |-> Placed(5, 8),
                     sideIndicator            |-> Placed(13, 1),
                     quantityLong             |-> Placed(14, 4),
                     complexInstrumentIdShort |-> Placed(18, 6),
                     signedPriceLong          |-> Placed(24, 8),
                     executionId              |-> Placed(32, 8),
                     tradeCondition           |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Trade Long Message writes every byte where the model places it, and reads it from there *)
LayoutTradeLongMessage ==
    \A at \in DOMAIN LaidTradeLongMessage :
        LET laid == LaidTradeLongMessage[at]
            read == DecodeTradeLongMessage(laid.sent)
        IN  /\ EncodeTradeLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeShortMessage ==
    << [ value |-> [ timeOffset               |-> Placed(1, 4),
                     orderId                  |-> Placed(5, 8),
                     sideIndicator            |-> Placed(13, 1),
                     quantityShort            |-> Placed(14, 2),
                     complexInstrumentIdShort |-> Placed(16, 6),
                     signedPriceShort         |-> Placed(22, 2),
                     executionId              |-> Placed(24, 8),
                     tradeCondition           |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Trade Short Message writes every byte where the model places it, and reads it from there *)
LayoutTradeShortMessage ==
    \A at \in DOMAIN LaidTradeShortMessage :
        LET laid == LaidTradeShortMessage[at]
            read == DecodeTradeShortMessage(laid.sent)
        IN  /\ EncodeTradeShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Futures Options Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeFuturesOptionsMessage ==
    << [ value |-> [ timeOffset               |-> Placed(1, 4),
                     orderId                  |-> Placed(5, 8),
                     sideIndicator            |-> Placed(13, 1),
                     quantityLong             |-> Placed(14, 4),
                     complexInstrumentIdShort |-> Placed(18, 6),
                     totalPrice               |-> Placed(24, 8),
                     executionId              |-> Placed(32, 8),
                     tradeCondition           |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Trade Futures Options Message writes every byte where the model places it, and reads it from there *)
LayoutTradeFuturesOptionsMessage ==
    \A at \in DOMAIN LaidTradeFuturesOptionsMessage :
        LET laid == LaidTradeFuturesOptionsMessage[at]
            read == DecodeTradeFuturesOptionsMessage(laid.sent)
        IN  /\ EncodeTradeFuturesOptionsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionNotificationMessage ==
    << [ value |-> [ timeOffset               |-> Placed(1, 4),
                     complexInstrumentIdShort |-> Placed(5, 6),
                     auctionId                |-> Placed(11, 8),
                     auctionType              |-> Placed(19, 1),
                     side                     |-> Placed(20, 1),
                     signedPriceLong          |-> Placed(21, 8),
                     quantityLong             |-> Placed(29, 4),
                     customerIndicator        |-> Placed(33, 1),
                     participantId            |-> Placed(34, 4),
                     auctionEndOffset         |-> Placed(38, 4),
                     clientId                 |-> Placed(42, 4) ],
         sent  |-> Placed(1, 45) ] >>

(* Auction Notification Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionNotificationMessage ==
    \A at \in DOMAIN LaidAuctionNotificationMessage :
        LET laid == LaidAuctionNotificationMessage[at]
            read == DecodeAuctionNotificationMessage(laid.sent)
        IN  /\ EncodeAuctionNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionCancelMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4),
                     auctionId  |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Auction Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionCancelMessage ==
    \A at \in DOMAIN LaidAuctionCancelMessage :
        LET laid == LaidAuctionCancelMessage[at]
            read == DecodeAuctionCancelMessage(laid.sent)
        IN  /\ EncodeAuctionCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionTradeMessage ==
    << [ value |-> [ timeOffset      |-> Placed(1, 4),
                     auctionId       |-> Placed(5, 8),
                     executionId     |-> Placed(13, 8),
                     signedPriceLong |-> Placed(21, 8),
                     quantityLong    |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Auction Trade Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionTradeMessage ==
    \A at \in DOMAIN LaidAuctionTradeMessage :
        LET laid == LaidAuctionTradeMessage[at]
            read == DecodeAuctionTradeMessage(laid.sent)
        IN  /\ EncodeAuctionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingStatusMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     complexSymbolId  |-> Placed(5, 6),
                     reserved2        |-> Placed(11, 2),
                     tradingStatus    |-> Placed(13, 1),
                     reserved1        |-> Placed(14, 1),
                     gthTradingStatus |-> Placed(15, 1),
                     secondReserved1  |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Trading Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingStatusMessage ==
    \A at \in DOMAIN LaidTradingStatusMessage :
        LET laid == LaidTradingStatusMessage[at]
            read == DecodeTradingStatusMessage(laid.sent)
        IN  /\ EncodeTradingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Auction Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsAuctionUpdateMessage ==
    << [ value |-> [ timeOffset                |-> Placed(1, 4),
                     complexInstrumentIdLong   |-> Placed(5, 8),
                     auctionType               |-> Placed(13, 1),
                     referencePrice            |-> Placed(14, 8),
                     buyContracts              |-> Placed(22, 4),
                     sellContracts             |-> Placed(26, 4),
                     indicativePrice           |-> Placed(30, 8),
                     auctionOnlyPrice          |-> Placed(38, 8),
                     openingCondition          |-> Placed(46, 1),
                     compositeMarketBidPrice   |-> Placed(47, 8),
                     compositeMarketOfferPrice |-> Placed(55, 8) ],
         sent  |-> Placed(1, 62) ] >>

(* Options Auction Update Message writes every byte where the model places it, and reads it from there *)
LayoutOptionsAuctionUpdateMessage ==
    \A at \in DOMAIN LaidOptionsAuctionUpdateMessage :
        LET laid == LaidOptionsAuctionUpdateMessage[at]
            read == DecodeOptionsAuctionUpdateMessage(laid.sent)
        IN  /\ EncodeOptionsAuctionUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionSummaryMessage ==
    << [ value |-> [ timeOffset              |-> Placed(1, 4),
                     complexInstrumentIdLong |-> Placed(5, 8),
                     auctionType             |-> Placed(13, 1),
                     signedPriceLong         |-> Placed(14, 8),
                     quantityLong            |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Auction Summary Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionSummaryMessage ==
    \A at \in DOMAIN LaidAuctionSummaryMessage :
        LET laid == LaidAuctionSummaryMessage[at]
            read == DecodeAuctionSummaryMessage(laid.sent)
        IN  /\ EncodeAuctionSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Session Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfSessionMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* End Of Session Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfSessionMessage ==
    \A at \in DOMAIN LaidEndOfSessionMessage :
        LET laid == LaidEndOfSessionMessage[at]
            read == DecodeEndOfSessionMessage(laid.sent)
        IN  /\ EncodeEndOfSessionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> TimeReferenceMessageCode, body |-> LaidTimeReferenceMessage[1].value] ],
         sent  |-> <<18, 177>> \o LaidTimeReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TimeMessageCode, body |-> LaidTimeMessage[1].value] ],
         sent  |-> <<10, 32>> \o LaidTimeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> UnitClearMessageCode, body |-> LaidUnitClearMessage[1].value] ],
         sent  |-> <<6, 151>> \o LaidUnitClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TransactionBeginMessageCode, body |-> LaidTransactionBeginMessage[1].value] ],
         sent  |-> <<6, 188>> \o LaidTransactionBeginMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TransactionEndMessageCode, body |-> LaidTransactionEndMessage[1].value] ],
         sent  |-> <<6, 189>> \o LaidTransactionEndMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ComplexOptionsFuturesInstrumentDefinitionMessageCode, body |-> LaidComplexOptionsFuturesInstrumentDefinitionMessage[1].value] ],
         sent  |-> <<66, 252>> \o LaidComplexOptionsFuturesInstrumentDefinitionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolMappingMessageCode, body |-> LaidSymbolMappingMessage[1].value] ],
         sent  |-> <<38, 46>> \o LaidSymbolMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderLongMessageCode, body |-> LaidAddOrderLongMessage[1].value] ],
         sent  |-> <<34, 33>> \o LaidAddOrderLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderShortMessageCode, body |-> LaidAddOrderShortMessage[1].value] ],
         sent  |-> <<26, 34>> \o LaidAddOrderShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderExpandedMessageCode, body |-> LaidAddOrderExpandedMessage[1].value] ],
         sent  |-> <<50, 47>> \o LaidAddOrderExpandedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value] ],
         sent  |-> <<27, 35>> \o LaidOrderExecutedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedAtPriceSizeMessageCode, body |-> LaidOrderExecutedAtPriceSizeMessage[1].value] ],
         sent  |-> <<39, 36>> \o LaidOrderExecutedAtPriceSizeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReduceSizeLongMessageCode, body |-> LaidReduceSizeLongMessage[1].value] ],
         sent  |-> <<18, 37>> \o LaidReduceSizeLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReduceSizeShortMessageCode, body |-> LaidReduceSizeShortMessage[1].value] ],
         sent  |-> <<16, 38>> \o LaidReduceSizeShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderLongMessageCode, body |-> LaidModifyOrderLongMessage[1].value] ],
         sent  |-> <<27, 39>> \o LaidModifyOrderLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderShortMessageCode, body |-> LaidModifyOrderShortMessage[1].value] ],
         sent  |-> <<19, 40>> \o LaidModifyOrderShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeleteOrderMessageCode, body |-> LaidDeleteOrderMessage[1].value] ],
         sent  |-> <<14, 41>> \o LaidDeleteOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeLongMessageCode, body |-> LaidTradeLongMessage[1].value] ],
         sent  |-> <<42, 42>> \o LaidTradeLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeShortMessageCode, body |-> LaidTradeShortMessage[1].value] ],
         sent  |-> <<34, 43>> \o LaidTradeShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeFuturesOptionsMessageCode, body |-> LaidTradeFuturesOptionsMessage[1].value] ],
         sent  |-> <<42, 253>> \o LaidTradeFuturesOptionsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AuctionNotificationMessageCode, body |-> LaidAuctionNotificationMessage[1].value] ],
         sent  |-> <<47, 173>> \o LaidAuctionNotificationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AuctionCancelMessageCode, body |-> LaidAuctionCancelMessage[1].value] ],
         sent  |-> <<14, 174>> \o LaidAuctionCancelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AuctionTradeMessageCode, body |-> LaidAuctionTradeMessage[1].value] ],
         sent  |-> <<34, 175>> \o LaidAuctionTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value] ],
         sent  |-> <<18, 49>> \o LaidTradingStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsAuctionUpdateMessageCode, body |-> LaidOptionsAuctionUpdateMessage[1].value] ],
         sent  |-> <<64, 209>> \o LaidOptionsAuctionUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AuctionSummaryMessageCode, body |-> LaidAuctionSummaryMessage[1].value] ],
         sent  |-> <<27, 150>> \o LaidAuctionSummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EndOfSessionMessageCode, body |-> LaidEndOfSessionMessage[1].value] ],
         sent  |-> <<6, 45>> \o LaidEndOfSessionMessage[1].sent ] >>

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
    << [ value |-> [ length   |-> Placed(1, 2),
                     unit     |-> Placed(4, 1),
                     sequence |-> Placed(5, 4),
                     message  |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o Placed(4, 5) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

-------------- MODULE CfeFutures_OofMulticastTop_Spin_v1_0_8 ---------------
(***************************************************************************)
(* Chicago Board Options Exchange OOF Multicast Top v1.0.8                 *)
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
      timeReference     : Sample(4),
      timeOffset        : Sample(4),
      tradeDate         : Sample(4) ]

EncodeTimeReferenceMessage(message) ==
    message.midnightReference
        \o message.timeReference
        \o message.timeOffset
        \o message.tradeDate

DecodeTimeReferenceMessage(bytes) ==
    LET midnightReference == ReadBytes(bytes, 4) IN IF ~midnightReference.ok THEN Fail ELSE
    LET timeReference == ReadBytes(midnightReference.rest, 4) IN IF ~timeReference.ok THEN Fail ELSE
    LET timeOffset == ReadBytes(timeReference.rest, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timeOffset.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    Ok([ midnightReference |-> midnightReference.value,
         timeReference     |-> timeReference.value,
         timeOffset        |-> timeOffset.value,
         tradeDate         |-> tradeDate.value ], tradeDate.rest)

ZeroTimeReferenceMessage ==
    [ midnightReference |-> [i \in 1 .. 4 |-> 0],
      timeReference     |-> [i \in 1 .. 4 |-> 0],
      timeOffset        |-> [i \in 1 .. 4 |-> 0],
      tradeDate         |-> [i \in 1 .. 4 |-> 0] ]

(* Time Reference Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeReferenceMessage ==
    { ZeroTimeReferenceMessage }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.midnightReference = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.timeReference = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTimeReferenceMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }

(***************************************************************************)
(* Time Message: 8 bytes                                                   *)
(***************************************************************************)

TimeMessage ==
    [ timeReference : Sample(4),
      epochTime     : Sample(4) ]

EncodeTimeMessage(message) ==
    message.timeReference
        \o message.epochTime

DecodeTimeMessage(bytes) ==
    LET timeReference == ReadBytes(bytes, 4) IN IF ~timeReference.ok THEN Fail ELSE
    LET epochTime == ReadBytes(timeReference.rest, 4) IN IF ~epochTime.ok THEN Fail ELSE
    Ok([ timeReference |-> timeReference.value,
         epochTime     |-> epochTime.value ], epochTime.rest)

ZeroTimeMessage ==
    [ timeReference |-> [i \in 1 .. 4 |-> 0],
      epochTime     |-> [i \in 1 .. 4 |-> 0] ]

(* Time Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeMessage ==
    { ZeroTimeMessage }
        \cup { [ZeroTimeMessage EXCEPT !.timeReference = one] : one \in Sample(4) }
        \cup { [ZeroTimeMessage EXCEPT !.epochTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Oof Symbol Mapping Message: 58 bytes                                    *)
(***************************************************************************)

OofSymbolMappingMessage ==
    [ timeOffset           : Sample(4),
      feedSymbol           : Sample(6),
      futuresProduct       : Sample(8),
      futuresExpiration    : Sample(4),
      futuresSymbol        : Sample(6),
      strikePrice          : Sample(8),
      callPutIndicator     : Sample(1),
      optionsExpiration    : Sample(4),
      optionsOnFuturesName : Sample(16),
      symbolCondition      : Sample(1) ]

EncodeOofSymbolMappingMessage(message) ==
    message.timeOffset
        \o message.feedSymbol
        \o message.futuresProduct
        \o message.futuresExpiration
        \o message.futuresSymbol
        \o message.strikePrice
        \o message.callPutIndicator
        \o message.optionsExpiration
        \o message.optionsOnFuturesName
        \o message.symbolCondition

DecodeOofSymbolMappingMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET feedSymbol == ReadBytes(timeOffset.rest, 6) IN IF ~feedSymbol.ok THEN Fail ELSE
    LET futuresProduct == ReadBytes(feedSymbol.rest, 8) IN IF ~futuresProduct.ok THEN Fail ELSE
    LET futuresExpiration == ReadBytes(futuresProduct.rest, 4) IN IF ~futuresExpiration.ok THEN Fail ELSE
    LET futuresSymbol == ReadBytes(futuresExpiration.rest, 6) IN IF ~futuresSymbol.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(futuresSymbol.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET callPutIndicator == ReadBytes(strikePrice.rest, 1) IN IF ~callPutIndicator.ok THEN Fail ELSE
    LET optionsExpiration == ReadBytes(callPutIndicator.rest, 4) IN IF ~optionsExpiration.ok THEN Fail ELSE
    LET optionsOnFuturesName == ReadBytes(optionsExpiration.rest, 16) IN IF ~optionsOnFuturesName.ok THEN Fail ELSE
    LET symbolCondition == ReadBytes(optionsOnFuturesName.rest, 1) IN IF ~symbolCondition.ok THEN Fail ELSE
    Ok([ timeOffset           |-> timeOffset.value,
         feedSymbol           |-> feedSymbol.value,
         futuresProduct       |-> futuresProduct.value,
         futuresExpiration    |-> futuresExpiration.value,
         futuresSymbol        |-> futuresSymbol.value,
         strikePrice          |-> strikePrice.value,
         callPutIndicator     |-> callPutIndicator.value,
         optionsExpiration    |-> optionsExpiration.value,
         optionsOnFuturesName |-> optionsOnFuturesName.value,
         symbolCondition      |-> symbolCondition.value ], symbolCondition.rest)

ZeroOofSymbolMappingMessage ==
    [ timeOffset           |-> [i \in 1 .. 4 |-> 0],
      feedSymbol           |-> [i \in 1 .. 6 |-> 0],
      futuresProduct       |-> [i \in 1 .. 8 |-> 0],
      futuresExpiration    |-> [i \in 1 .. 4 |-> 0],
      futuresSymbol        |-> [i \in 1 .. 6 |-> 0],
      strikePrice          |-> [i \in 1 .. 8 |-> 0],
      callPutIndicator     |-> [i \in 1 .. 1 |-> 0],
      optionsExpiration    |-> [i \in 1 .. 4 |-> 0],
      optionsOnFuturesName |-> [i \in 1 .. 16 |-> 0],
      symbolCondition      |-> [i \in 1 .. 1 |-> 0] ]

(* Oof Symbol Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedOofSymbolMappingMessage ==
    { ZeroOofSymbolMappingMessage }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.feedSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.futuresProduct = one] : one \in Sample(8) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.futuresExpiration = one] : one \in Sample(4) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.futuresSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.callPutIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.optionsExpiration = one] : one \in Sample(4) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.optionsOnFuturesName = one] : one \in Sample(16) }
        \cup { [ZeroOofSymbolMappingMessage EXCEPT !.symbolCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Leg: 13 bytes                                                    *)
(***************************************************************************)

OptionLeg ==
    [ legSymbol       : Sample(8),
      legRatio        : Sample(4),
      legSecurityType : Sample(1) ]

EncodeOptionLeg(message) ==
    message.legSymbol
        \o message.legRatio
        \o message.legSecurityType

DecodeOptionLeg(bytes) ==
    LET legSymbol == ReadBytes(bytes, 8) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legSymbol.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legRatio.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    Ok([ legSymbol       |-> legSymbol.value,
         legRatio        |-> legRatio.value,
         legSecurityType |-> legSecurityType.value ], legSecurityType.rest)

ZeroOptionLeg ==
    [ legSymbol       |-> [i \in 1 .. 8 |-> 0],
      legRatio        |-> [i \in 1 .. 4 |-> 0],
      legSecurityType |-> [i \in 1 .. 1 |-> 0] ]

(* Option Leg at zero, then each field in turn at the values it is checked at *)
CheckedOptionLeg ==
    { ZeroOptionLeg }
        \cup { [ZeroOptionLeg EXCEPT !.legSymbol = one] : one \in Sample(8) }
        \cup { [ZeroOptionLeg EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroOptionLeg EXCEPT !.legSecurityType = one] : one \in Sample(1) }

(* A run of Option Leg, written one after another *)
RECURSIVE EncodeOptionLegList(_)
EncodeOptionLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOptionLeg(Head(messages)) \o EncodeOptionLegList(Tail(messages))

(* As many Option Leg as the field that counts them says *)
RECURSIVE ReadOptionLegList(_, _)
ReadOptionLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOptionLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOptionLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Option Leg of each kind, for the lists that carry them *)
OneOptionLeg == { ZeroOptionLeg }

(***************************************************************************)
(* Complex Instrument Definition Expanded Message                          *)
(***************************************************************************)

ComplexInstrumentDefinitionExpandedMessage ==
    [ timeOffset                  : Sample(4),
      complexInstrumentId         : Sample(6),
      complexInstrumentUnderlying : Sample(8),
      complexInstrumentType       : Sample(4),
      optionLeg                   : SampleLists(OneOptionLeg) ]

EncodeComplexInstrumentDefinitionExpandedMessage(message) ==
    message.timeOffset
        \o message.complexInstrumentId
        \o message.complexInstrumentUnderlying
        \o message.complexInstrumentType
        \o EncodeUIntBE(Len(message.optionLeg), 1)
        \o EncodeOptionLegList(message.optionLeg)

DecodeComplexInstrumentDefinitionExpandedMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET complexInstrumentId == ReadBytes(timeOffset.rest, 6) IN IF ~complexInstrumentId.ok THEN Fail ELSE
    LET complexInstrumentUnderlying == ReadBytes(complexInstrumentId.rest, 8) IN IF ~complexInstrumentUnderlying.ok THEN Fail ELSE
    LET complexInstrumentType == ReadBytes(complexInstrumentUnderlying.rest, 4) IN IF ~complexInstrumentType.ok THEN Fail ELSE
    LET legCount == ReadUIntBE(complexInstrumentType.rest, 1) IN IF ~legCount.ok THEN Fail ELSE
    LET optionLeg == ReadOptionLegList(legCount.rest, legCount.value) IN IF ~optionLeg.ok THEN Fail ELSE
    Ok([ timeOffset                  |-> timeOffset.value,
         complexInstrumentId         |-> complexInstrumentId.value,
         complexInstrumentUnderlying |-> complexInstrumentUnderlying.value,
         complexInstrumentType       |-> complexInstrumentType.value,
         optionLeg                   |-> optionLeg.value ], optionLeg.rest)

ZeroComplexInstrumentDefinitionExpandedMessage ==
    [ timeOffset                  |-> [i \in 1 .. 4 |-> 0],
      complexInstrumentId         |-> [i \in 1 .. 6 |-> 0],
      complexInstrumentUnderlying |-> [i \in 1 .. 8 |-> 0],
      complexInstrumentType       |-> [i \in 1 .. 4 |-> 0],
      optionLeg                   |-> << >> ]

(* Complex Instrument Definition Expanded Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexInstrumentDefinitionExpandedMessage ==
    { ZeroComplexInstrumentDefinitionExpandedMessage }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.complexInstrumentId = one] : one \in Sample(6) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.complexInstrumentUnderlying = one] : one \in Sample(8) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.complexInstrumentType = one] : one \in Sample(4) }
        \cup { [ZeroComplexInstrumentDefinitionExpandedMessage EXCEPT !.optionLeg = one] : one \in SampleLists(OneOptionLeg) }

(***************************************************************************)
(* Trading Status Message: 16 bytes                                        *)
(***************************************************************************)

TradingStatusMessage ==
    [ timeOffset    : Sample(4),
      symbol        : Sample(6),
      reserved2     : Sample(2),
      tradingStatus : Sample(1),
      reserved3     : Sample(3) ]

EncodeTradingStatusMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.reserved2
        \o message.tradingStatus
        \o message.reserved3

DecodeTradingStatusMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(symbol.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(reserved2.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(tradingStatus.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         symbol        |-> symbol.value,
         reserved2     |-> reserved2.value,
         tradingStatus |-> tradingStatus.value,
         reserved3     |-> reserved3.value ], reserved3.rest)

ZeroTradingStatusMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      symbol        |-> [i \in 1 .. 6 |-> 0],
      reserved2     |-> [i \in 1 .. 2 |-> 0],
      tradingStatus |-> [i \in 1 .. 1 |-> 0],
      reserved3     |-> [i \in 1 .. 3 |-> 0] ]

(* Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingStatusMessage ==
    { ZeroTradingStatusMessage }
        \cup { [ZeroTradingStatusMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Single Side Update Short Message: 15 bytes                              *)
(***************************************************************************)

SingleSideUpdateShortMessage ==
    [ timeOffset    : Sample(4),
      symbol        : Sample(6),
      side          : Sample(1),
      priceShort    : Sample(2),
      quantityShort : Sample(2) ]

EncodeSingleSideUpdateShortMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.side
        \o message.priceShort
        \o message.quantityShort

DecodeSingleSideUpdateShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET side == ReadBytes(symbol.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceShort == ReadBytes(side.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(priceShort.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         symbol        |-> symbol.value,
         side          |-> side.value,
         priceShort    |-> priceShort.value,
         quantityShort |-> quantityShort.value ], quantityShort.rest)

ZeroSingleSideUpdateShortMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      symbol        |-> [i \in 1 .. 6 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      priceShort    |-> [i \in 1 .. 2 |-> 0],
      quantityShort |-> [i \in 1 .. 2 |-> 0] ]

(* Single Side Update Short Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideUpdateShortMessage ==
    { ZeroSingleSideUpdateShortMessage }
        \cup { [ZeroSingleSideUpdateShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateShortMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideUpdateShortMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideUpdateShortMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideUpdateShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Single Side Update Long Message: 23 bytes                               *)
(***************************************************************************)

SingleSideUpdateLongMessage ==
    [ timeOffset   : Sample(4),
      symbol       : Sample(6),
      side         : Sample(1),
      priceLong    : Sample(8),
      quantityLong : Sample(4) ]

EncodeSingleSideUpdateLongMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.side
        \o message.priceLong
        \o message.quantityLong

DecodeSingleSideUpdateLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET side == ReadBytes(symbol.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(priceLong.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    Ok([ timeOffset   |-> timeOffset.value,
         symbol       |-> symbol.value,
         side         |-> side.value,
         priceLong    |-> priceLong.value,
         quantityLong |-> quantityLong.value ], quantityLong.rest)

ZeroSingleSideUpdateLongMessage ==
    [ timeOffset   |-> [i \in 1 .. 4 |-> 0],
      symbol       |-> [i \in 1 .. 6 |-> 0],
      side         |-> [i \in 1 .. 1 |-> 0],
      priceLong    |-> [i \in 1 .. 8 |-> 0],
      quantityLong |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Update Long Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideUpdateLongMessage ==
    { ZeroSingleSideUpdateLongMessage }
        \cup { [ZeroSingleSideUpdateLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateLongMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideUpdateLongMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideUpdateLongMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideUpdateLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Two Side Update Short Message: 18 bytes                                 *)
(***************************************************************************)

TwoSideUpdateShortMessage ==
    [ timeOffset       : Sample(4),
      symbol           : Sample(6),
      bidPriceShort    : Sample(2),
      bidQuantityShort : Sample(2),
      askPriceShort    : Sample(2),
      askQuantityShort : Sample(2) ]

EncodeTwoSideUpdateShortMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.bidPriceShort
        \o message.bidQuantityShort
        \o message.askPriceShort
        \o message.askQuantityShort

DecodeTwoSideUpdateShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(symbol.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidQuantityShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidQuantityShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidQuantityShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askQuantityShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askQuantityShort.ok THEN Fail ELSE
    Ok([ timeOffset       |-> timeOffset.value,
         symbol           |-> symbol.value,
         bidPriceShort    |-> bidPriceShort.value,
         bidQuantityShort |-> bidQuantityShort.value,
         askPriceShort    |-> askPriceShort.value,
         askQuantityShort |-> askQuantityShort.value ], askQuantityShort.rest)

ZeroTwoSideUpdateShortMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      symbol           |-> [i \in 1 .. 6 |-> 0],
      bidPriceShort    |-> [i \in 1 .. 2 |-> 0],
      bidQuantityShort |-> [i \in 1 .. 2 |-> 0],
      askPriceShort    |-> [i \in 1 .. 2 |-> 0],
      askQuantityShort |-> [i \in 1 .. 2 |-> 0] ]

(* Two Side Update Short Message at zero, then each field in turn at the values it is checked at *)
CheckedTwoSideUpdateShortMessage ==
    { ZeroTwoSideUpdateShortMessage }
        \cup { [ZeroTwoSideUpdateShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateShortMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroTwoSideUpdateShortMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateShortMessage EXCEPT !.bidQuantityShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateShortMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroTwoSideUpdateShortMessage EXCEPT !.askQuantityShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Two Side Update Long Message: 34 bytes                                  *)
(***************************************************************************)

TwoSideUpdateLongMessage ==
    [ timeOffset      : Sample(4),
      symbol          : Sample(6),
      bidPriceLong    : Sample(8),
      bidQuantityLong : Sample(4),
      askPriceLong    : Sample(8),
      askQuantityLong : Sample(4) ]

EncodeTwoSideUpdateLongMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.bidPriceLong
        \o message.bidQuantityLong
        \o message.askPriceLong
        \o message.askQuantityLong

DecodeTwoSideUpdateLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(symbol.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidQuantityLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidQuantityLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidQuantityLong.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askQuantityLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askQuantityLong.ok THEN Fail ELSE
    Ok([ timeOffset      |-> timeOffset.value,
         symbol          |-> symbol.value,
         bidPriceLong    |-> bidPriceLong.value,
         bidQuantityLong |-> bidQuantityLong.value,
         askPriceLong    |-> askPriceLong.value,
         askQuantityLong |-> askQuantityLong.value ], askQuantityLong.rest)

ZeroTwoSideUpdateLongMessage ==
    [ timeOffset      |-> [i \in 1 .. 4 |-> 0],
      symbol          |-> [i \in 1 .. 6 |-> 0],
      bidPriceLong    |-> [i \in 1 .. 8 |-> 0],
      bidQuantityLong |-> [i \in 1 .. 4 |-> 0],
      askPriceLong    |-> [i \in 1 .. 8 |-> 0],
      askQuantityLong |-> [i \in 1 .. 4 |-> 0] ]

(* Two Side Update Long Message at zero, then each field in turn at the values it is checked at *)
CheckedTwoSideUpdateLongMessage ==
    { ZeroTwoSideUpdateLongMessage }
        \cup { [ZeroTwoSideUpdateLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateLongMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroTwoSideUpdateLongMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroTwoSideUpdateLongMessage EXCEPT !.bidQuantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTwoSideUpdateLongMessage EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroTwoSideUpdateLongMessage EXCEPT !.askQuantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Settlement Message: 23 bytes                                            *)
(***************************************************************************)

SettlementMessage ==
    [ timeOffset      : Sample(4),
      symbol          : Sample(6),
      tradeDate       : Sample(4),
      settlementPrice : Sample(8),
      issue           : Sample(1) ]

EncodeSettlementMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.tradeDate
        \o message.settlementPrice
        \o message.issue

DecodeSettlementMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(symbol.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(tradeDate.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET issue == ReadBytes(settlementPrice.rest, 1) IN IF ~issue.ok THEN Fail ELSE
    Ok([ timeOffset      |-> timeOffset.value,
         symbol          |-> symbol.value,
         tradeDate       |-> tradeDate.value,
         settlementPrice |-> settlementPrice.value,
         issue           |-> issue.value ], issue.rest)

ZeroSettlementMessage ==
    [ timeOffset      |-> [i \in 1 .. 4 |-> 0],
      symbol          |-> [i \in 1 .. 6 |-> 0],
      tradeDate       |-> [i \in 1 .. 4 |-> 0],
      settlementPrice |-> [i \in 1 .. 8 |-> 0],
      issue           |-> [i \in 1 .. 1 |-> 0] ]

(* Settlement Message at zero, then each field in turn at the values it is checked at *)
CheckedSettlementMessage ==
    { ZeroSettlementMessage }
        \cup { [ZeroSettlementMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroSettlementMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroSettlementMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroSettlementMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }
        \cup { [ZeroSettlementMessage EXCEPT !.issue = one] : one \in Sample(1) }

(***************************************************************************)
(* End Of Day Summary Message: 63 bytes                                    *)
(***************************************************************************)

EndOfDaySummaryMessage ==
    [ timeOffset   : Sample(4),
      symbol       : Sample(6),
      tradeDate    : Sample(4),
      openInterest : Sample(4),
      highPrice    : Sample(8),
      lowPrice     : Sample(8),
      openPrice    : Sample(8),
      closePrice   : Sample(8),
      totalVolume  : Sample(4),
      blockVolume  : Sample(4),
      ecrpVolume   : Sample(4),
      summaryFlags : Sample(1) ]

EncodeEndOfDaySummaryMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.tradeDate
        \o message.openInterest
        \o message.highPrice
        \o message.lowPrice
        \o message.openPrice
        \o message.closePrice
        \o message.totalVolume
        \o message.blockVolume
        \o message.ecrpVolume
        \o message.summaryFlags

DecodeEndOfDaySummaryMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(symbol.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET openInterest == ReadBytes(tradeDate.rest, 4) IN IF ~openInterest.ok THEN Fail ELSE
    LET highPrice == ReadBytes(openInterest.rest, 8) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 8) IN IF ~lowPrice.ok THEN Fail ELSE
    LET openPrice == ReadBytes(lowPrice.rest, 8) IN IF ~openPrice.ok THEN Fail ELSE
    LET closePrice == ReadBytes(openPrice.rest, 8) IN IF ~closePrice.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(closePrice.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET blockVolume == ReadBytes(totalVolume.rest, 4) IN IF ~blockVolume.ok THEN Fail ELSE
    LET ecrpVolume == ReadBytes(blockVolume.rest, 4) IN IF ~ecrpVolume.ok THEN Fail ELSE
    LET summaryFlags == ReadBytes(ecrpVolume.rest, 1) IN IF ~summaryFlags.ok THEN Fail ELSE
    Ok([ timeOffset   |-> timeOffset.value,
         symbol       |-> symbol.value,
         tradeDate    |-> tradeDate.value,
         openInterest |-> openInterest.value,
         highPrice    |-> highPrice.value,
         lowPrice     |-> lowPrice.value,
         openPrice    |-> openPrice.value,
         closePrice   |-> closePrice.value,
         totalVolume  |-> totalVolume.value,
         blockVolume  |-> blockVolume.value,
         ecrpVolume   |-> ecrpVolume.value,
         summaryFlags |-> summaryFlags.value ], summaryFlags.rest)

ZeroEndOfDaySummaryMessage ==
    [ timeOffset   |-> [i \in 1 .. 4 |-> 0],
      symbol       |-> [i \in 1 .. 6 |-> 0],
      tradeDate    |-> [i \in 1 .. 4 |-> 0],
      openInterest |-> [i \in 1 .. 4 |-> 0],
      highPrice    |-> [i \in 1 .. 8 |-> 0],
      lowPrice     |-> [i \in 1 .. 8 |-> 0],
      openPrice    |-> [i \in 1 .. 8 |-> 0],
      closePrice   |-> [i \in 1 .. 8 |-> 0],
      totalVolume  |-> [i \in 1 .. 4 |-> 0],
      blockVolume  |-> [i \in 1 .. 4 |-> 0],
      ecrpVolume   |-> [i \in 1 .. 4 |-> 0],
      summaryFlags |-> [i \in 1 .. 1 |-> 0] ]

(* End Of Day Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfDaySummaryMessage ==
    { ZeroEndOfDaySummaryMessage }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.openInterest = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.highPrice = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.lowPrice = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.openPrice = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.closePrice = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.blockVolume = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.ecrpVolume = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDaySummaryMessage EXCEPT !.summaryFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Login Message: 20 bytes                                                 *)
(***************************************************************************)

LoginMessage ==
    [ sessionSubId : Sample(4),
      username     : Sample(4),
      filler       : Sample(2),
      password     : Sample(10) ]

EncodeLoginMessage(message) ==
    message.sessionSubId
        \o message.username
        \o message.filler
        \o message.password

DecodeLoginMessage(bytes) ==
    LET sessionSubId == ReadBytes(bytes, 4) IN IF ~sessionSubId.ok THEN Fail ELSE
    LET username == ReadBytes(sessionSubId.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET filler == ReadBytes(username.rest, 2) IN IF ~filler.ok THEN Fail ELSE
    LET password == ReadBytes(filler.rest, 10) IN IF ~password.ok THEN Fail ELSE
    Ok([ sessionSubId |-> sessionSubId.value,
         username     |-> username.value,
         filler       |-> filler.value,
         password     |-> password.value ], password.rest)

ZeroLoginMessage ==
    [ sessionSubId |-> [i \in 1 .. 4 |-> 0],
      username     |-> [i \in 1 .. 4 |-> 0],
      filler       |-> [i \in 1 .. 2 |-> 0],
      password     |-> [i \in 1 .. 10 |-> 0] ]

(* Login Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginMessage ==
    { ZeroLoginMessage }
        \cup { [ZeroLoginMessage EXCEPT !.sessionSubId = one] : one \in Sample(4) }
        \cup { [ZeroLoginMessage EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroLoginMessage EXCEPT !.filler = one] : one \in Sample(2) }
        \cup { [ZeroLoginMessage EXCEPT !.password = one] : one \in Sample(10) }

(***************************************************************************)
(* Login Response Message: 1 bytes                                         *)
(***************************************************************************)

LoginResponseMessage ==
    [ loginResponseStatus : Sample(1) ]

EncodeLoginResponseMessage(message) ==
    message.loginResponseStatus

DecodeLoginResponseMessage(bytes) ==
    LET loginResponseStatus == ReadBytes(bytes, 1) IN IF ~loginResponseStatus.ok THEN Fail ELSE
    Ok([ loginResponseStatus |-> loginResponseStatus.value ], loginResponseStatus.rest)

ZeroLoginResponseMessage ==
    [ loginResponseStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginResponseStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Spin Image Available Message: 4 bytes                                   *)
(***************************************************************************)

SpinImageAvailableMessage ==
    [ sequence : Sample(4) ]

EncodeSpinImageAvailableMessage(message) ==
    message.sequence

DecodeSpinImageAvailableMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroSpinImageAvailableMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Spin Image Available Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinImageAvailableMessage ==
    { ZeroSpinImageAvailableMessage }
        \cup { [ZeroSpinImageAvailableMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Spin Request Message: 4 bytes                                           *)
(***************************************************************************)

SpinRequestMessage ==
    [ sequence : Sample(4) ]

EncodeSpinRequestMessage(message) ==
    message.sequence

DecodeSpinRequestMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroSpinRequestMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Spin Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinRequestMessage ==
    { ZeroSpinRequestMessage }
        \cup { [ZeroSpinRequestMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Spin Response Message: 9 bytes                                          *)
(***************************************************************************)

SpinResponseMessage ==
    [ sequence           : Sample(4),
      orderCount         : Sample(4),
      spinResponseStatus : Sample(1) ]

EncodeSpinResponseMessage(message) ==
    message.sequence
        \o message.orderCount
        \o message.spinResponseStatus

DecodeSpinResponseMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET orderCount == ReadBytes(sequence.rest, 4) IN IF ~orderCount.ok THEN Fail ELSE
    LET spinResponseStatus == ReadBytes(orderCount.rest, 1) IN IF ~spinResponseStatus.ok THEN Fail ELSE
    Ok([ sequence           |-> sequence.value,
         orderCount         |-> orderCount.value,
         spinResponseStatus |-> spinResponseStatus.value ], spinResponseStatus.rest)

ZeroSpinResponseMessage ==
    [ sequence           |-> [i \in 1 .. 4 |-> 0],
      orderCount         |-> [i \in 1 .. 4 |-> 0],
      spinResponseStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Spin Response Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinResponseMessage ==
    { ZeroSpinResponseMessage }
        \cup { [ZeroSpinResponseMessage EXCEPT !.sequence = one] : one \in Sample(4) }
        \cup { [ZeroSpinResponseMessage EXCEPT !.orderCount = one] : one \in Sample(4) }
        \cup { [ZeroSpinResponseMessage EXCEPT !.spinResponseStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Spin Finished Message: 4 bytes                                          *)
(***************************************************************************)

SpinFinishedMessage ==
    [ sequence : Sample(4) ]

EncodeSpinFinishedMessage(message) ==
    message.sequence

DecodeSpinFinishedMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroSpinFinishedMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Spin Finished Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinFinishedMessage ==
    { ZeroSpinFinishedMessage }
        \cup { [ZeroSpinFinishedMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Instrument Definition Request Message: 4 bytes                          *)
(***************************************************************************)

InstrumentDefinitionRequestMessage ==
    [ sequence : Sample(4) ]

EncodeInstrumentDefinitionRequestMessage(message) ==
    message.sequence

DecodeInstrumentDefinitionRequestMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroInstrumentDefinitionRequestMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Instrument Definition Request Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDefinitionRequestMessage ==
    { ZeroInstrumentDefinitionRequestMessage }
        \cup { [ZeroInstrumentDefinitionRequestMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Instrument Definition Response Message: 9 bytes                         *)
(***************************************************************************)

InstrumentDefinitionResponseMessage ==
    [ sequence                           : Sample(4),
      instrumentCount                    : Sample(4),
      instrumentDefinitionResponseStatus : Sample(1) ]

EncodeInstrumentDefinitionResponseMessage(message) ==
    message.sequence
        \o message.instrumentCount
        \o message.instrumentDefinitionResponseStatus

DecodeInstrumentDefinitionResponseMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET instrumentCount == ReadBytes(sequence.rest, 4) IN IF ~instrumentCount.ok THEN Fail ELSE
    LET instrumentDefinitionResponseStatus == ReadBytes(instrumentCount.rest, 1) IN IF ~instrumentDefinitionResponseStatus.ok THEN Fail ELSE
    Ok([ sequence                           |-> sequence.value,
         instrumentCount                    |-> instrumentCount.value,
         instrumentDefinitionResponseStatus |-> instrumentDefinitionResponseStatus.value ], instrumentDefinitionResponseStatus.rest)

ZeroInstrumentDefinitionResponseMessage ==
    [ sequence                           |-> [i \in 1 .. 4 |-> 0],
      instrumentCount                    |-> [i \in 1 .. 4 |-> 0],
      instrumentDefinitionResponseStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Definition Response Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDefinitionResponseMessage ==
    { ZeroInstrumentDefinitionResponseMessage }
        \cup { [ZeroInstrumentDefinitionResponseMessage EXCEPT !.sequence = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinitionResponseMessage EXCEPT !.instrumentCount = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinitionResponseMessage EXCEPT !.instrumentDefinitionResponseStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

TimeReferenceMessageCode == 177  \* 0xb1
TimeMessageCode == 32  \* 0x20
OofSymbolMappingMessageCode == 249  \* 0xf9
ComplexInstrumentDefinitionExpandedMessageCode == 154  \* 0x9a
TradingStatusMessageCode == 49  \* 0x31
SingleSideUpdateShortMessageCode == 180  \* 0xb4
SingleSideUpdateLongMessageCode == 181  \* 0xb5
TwoSideUpdateShortMessageCode == 182  \* 0xb6
TwoSideUpdateLongMessageCode == 183  \* 0xb7
SettlementMessageCode == 185  \* 0xb9
EndOfDaySummaryMessageCode == 186  \* 0xba
LoginMessageCode == 1  \* 0x01
LoginResponseMessageCode == 2  \* 0x02
SpinImageAvailableMessageCode == 128  \* 0x80
SpinRequestMessageCode == 129  \* 0x81
SpinResponseMessageCode == 130  \* 0x82
SpinFinishedMessageCode == 131  \* 0x83
InstrumentDefinitionRequestMessageCode == 132  \* 0x84
InstrumentDefinitionResponseMessageCode == 133  \* 0x85
InstrumentDefinitionFinishedMessageCode == 134  \* 0x86

Payload ==
    [ tag : {TimeReferenceMessageCode}, body : TimeReferenceMessage ]
        \cup [ tag : {TimeMessageCode}, body : TimeMessage ]
        \cup [ tag : {OofSymbolMappingMessageCode}, body : OofSymbolMappingMessage ]
        \cup [ tag : {ComplexInstrumentDefinitionExpandedMessageCode}, body : ComplexInstrumentDefinitionExpandedMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]
        \cup [ tag : {SingleSideUpdateShortMessageCode}, body : SingleSideUpdateShortMessage ]
        \cup [ tag : {SingleSideUpdateLongMessageCode}, body : SingleSideUpdateLongMessage ]
        \cup [ tag : {TwoSideUpdateShortMessageCode}, body : TwoSideUpdateShortMessage ]
        \cup [ tag : {TwoSideUpdateLongMessageCode}, body : TwoSideUpdateLongMessage ]
        \cup [ tag : {SettlementMessageCode}, body : SettlementMessage ]
        \cup [ tag : {EndOfDaySummaryMessageCode}, body : EndOfDaySummaryMessage ]
        \cup [ tag : {LoginMessageCode}, body : LoginMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {SpinImageAvailableMessageCode}, body : SpinImageAvailableMessage ]
        \cup [ tag : {SpinRequestMessageCode}, body : SpinRequestMessage ]
        \cup [ tag : {SpinResponseMessageCode}, body : SpinResponseMessage ]
        \cup [ tag : {SpinFinishedMessageCode}, body : SpinFinishedMessage ]
        \cup [ tag : {InstrumentDefinitionRequestMessageCode}, body : InstrumentDefinitionRequestMessage ]
        \cup [ tag : {InstrumentDefinitionResponseMessageCode}, body : InstrumentDefinitionResponseMessage ]
        \cup [ tag : {InstrumentDefinitionFinishedMessageCode}, body : {[empty |-> 0]} ]

EncodePayload(message) ==
    CASE message.tag = TimeReferenceMessageCode -> EncodeTimeReferenceMessage(message.body)
      [] message.tag = TimeMessageCode -> EncodeTimeMessage(message.body)
      [] message.tag = OofSymbolMappingMessageCode -> EncodeOofSymbolMappingMessage(message.body)
      [] message.tag = ComplexInstrumentDefinitionExpandedMessageCode -> EncodeComplexInstrumentDefinitionExpandedMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)
      [] message.tag = SingleSideUpdateShortMessageCode -> EncodeSingleSideUpdateShortMessage(message.body)
      [] message.tag = SingleSideUpdateLongMessageCode -> EncodeSingleSideUpdateLongMessage(message.body)
      [] message.tag = TwoSideUpdateShortMessageCode -> EncodeTwoSideUpdateShortMessage(message.body)
      [] message.tag = TwoSideUpdateLongMessageCode -> EncodeTwoSideUpdateLongMessage(message.body)
      [] message.tag = SettlementMessageCode -> EncodeSettlementMessage(message.body)
      [] message.tag = EndOfDaySummaryMessageCode -> EncodeEndOfDaySummaryMessage(message.body)
      [] message.tag = LoginMessageCode -> EncodeLoginMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = SpinImageAvailableMessageCode -> EncodeSpinImageAvailableMessage(message.body)
      [] message.tag = SpinRequestMessageCode -> EncodeSpinRequestMessage(message.body)
      [] message.tag = SpinResponseMessageCode -> EncodeSpinResponseMessage(message.body)
      [] message.tag = SpinFinishedMessageCode -> EncodeSpinFinishedMessage(message.body)
      [] message.tag = InstrumentDefinitionRequestMessageCode -> EncodeInstrumentDefinitionRequestMessage(message.body)
      [] message.tag = InstrumentDefinitionResponseMessageCode -> EncodeInstrumentDefinitionResponseMessage(message.body)
      [] message.tag = InstrumentDefinitionFinishedMessageCode -> << >>

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TimeReferenceMessageCode -> DecodeTimeReferenceMessage(bytes)
              [] tag = TimeMessageCode -> DecodeTimeMessage(bytes)
              [] tag = OofSymbolMappingMessageCode -> DecodeOofSymbolMappingMessage(bytes)
              [] tag = ComplexInstrumentDefinitionExpandedMessageCode -> DecodeComplexInstrumentDefinitionExpandedMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] tag = SingleSideUpdateShortMessageCode -> DecodeSingleSideUpdateShortMessage(bytes)
              [] tag = SingleSideUpdateLongMessageCode -> DecodeSingleSideUpdateLongMessage(bytes)
              [] tag = TwoSideUpdateShortMessageCode -> DecodeTwoSideUpdateShortMessage(bytes)
              [] tag = TwoSideUpdateLongMessageCode -> DecodeTwoSideUpdateLongMessage(bytes)
              [] tag = SettlementMessageCode -> DecodeSettlementMessage(bytes)
              [] tag = EndOfDaySummaryMessageCode -> DecodeEndOfDaySummaryMessage(bytes)
              [] tag = LoginMessageCode -> DecodeLoginMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = SpinImageAvailableMessageCode -> DecodeSpinImageAvailableMessage(bytes)
              [] tag = SpinRequestMessageCode -> DecodeSpinRequestMessage(bytes)
              [] tag = SpinResponseMessageCode -> DecodeSpinResponseMessage(bytes)
              [] tag = SpinFinishedMessageCode -> DecodeSpinFinishedMessage(bytes)
              [] tag = InstrumentDefinitionRequestMessageCode -> DecodeInstrumentDefinitionRequestMessage(bytes)
              [] tag = InstrumentDefinitionResponseMessageCode -> DecodeInstrumentDefinitionResponseMessage(bytes)
              [] tag = InstrumentDefinitionFinishedMessageCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TimeReferenceMessageCode, body |-> ZeroTimeReferenceMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TimeReferenceMessageCode, body |-> one] : one \in CheckedTimeReferenceMessage }
        \cup { [tag |-> TimeMessageCode, body |-> one] : one \in CheckedTimeMessage }
        \cup { [tag |-> OofSymbolMappingMessageCode, body |-> one] : one \in CheckedOofSymbolMappingMessage }
        \cup { [tag |-> ComplexInstrumentDefinitionExpandedMessageCode, body |-> one] : one \in CheckedComplexInstrumentDefinitionExpandedMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }
        \cup { [tag |-> SingleSideUpdateShortMessageCode, body |-> one] : one \in CheckedSingleSideUpdateShortMessage }
        \cup { [tag |-> SingleSideUpdateLongMessageCode, body |-> one] : one \in CheckedSingleSideUpdateLongMessage }
        \cup { [tag |-> TwoSideUpdateShortMessageCode, body |-> one] : one \in CheckedTwoSideUpdateShortMessage }
        \cup { [tag |-> TwoSideUpdateLongMessageCode, body |-> one] : one \in CheckedTwoSideUpdateLongMessage }
        \cup { [tag |-> SettlementMessageCode, body |-> one] : one \in CheckedSettlementMessage }
        \cup { [tag |-> EndOfDaySummaryMessageCode, body |-> one] : one \in CheckedEndOfDaySummaryMessage }
        \cup { [tag |-> LoginMessageCode, body |-> one] : one \in CheckedLoginMessage }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> SpinImageAvailableMessageCode, body |-> one] : one \in CheckedSpinImageAvailableMessage }
        \cup { [tag |-> SpinRequestMessageCode, body |-> one] : one \in CheckedSpinRequestMessage }
        \cup { [tag |-> SpinResponseMessageCode, body |-> one] : one \in CheckedSpinResponseMessage }
        \cup { [tag |-> SpinFinishedMessageCode, body |-> one] : one \in CheckedSpinFinishedMessage }
        \cup { [tag |-> InstrumentDefinitionRequestMessageCode, body |-> one] : one \in CheckedInstrumentDefinitionRequestMessage }
        \cup { [tag |-> InstrumentDefinitionResponseMessageCode, body |-> one] : one \in CheckedInstrumentDefinitionResponseMessage }
        \cup { [tag |-> InstrumentDefinitionFinishedMessageCode, body |-> [empty |-> 0]] }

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
      [ZeroMessage EXCEPT !.payload = [tag |-> OofSymbolMappingMessageCode, body |-> ZeroOofSymbolMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ComplexInstrumentDefinitionExpandedMessageCode, body |-> ZeroComplexInstrumentDefinitionExpandedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideUpdateShortMessageCode, body |-> ZeroSingleSideUpdateShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideUpdateLongMessageCode, body |-> ZeroSingleSideUpdateLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TwoSideUpdateShortMessageCode, body |-> ZeroTwoSideUpdateShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TwoSideUpdateLongMessageCode, body |-> ZeroTwoSideUpdateLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SettlementMessageCode, body |-> ZeroSettlementMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfDaySummaryMessageCode, body |-> ZeroEndOfDaySummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginMessageCode, body |-> ZeroLoginMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinImageAvailableMessageCode, body |-> ZeroSpinImageAvailableMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinRequestMessageCode, body |-> ZeroSpinRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinResponseMessageCode, body |-> ZeroSpinResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinFinishedMessageCode, body |-> ZeroSpinFinishedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionRequestMessageCode, body |-> ZeroInstrumentDefinitionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionResponseMessageCode, body |-> ZeroInstrumentDefinitionResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionFinishedMessageCode, body |-> [empty |-> 0]]] }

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

(* Every Oof Symbol Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOofSymbolMappingMessage ==
    \A message \in CheckedOofSymbolMappingMessage :
        LET read == DecodeOofSymbolMappingMessage(EncodeOofSymbolMappingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionLeg ==
    \A message \in CheckedOptionLeg :
        LET read == DecodeOptionLeg(EncodeOptionLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Instrument Definition Expanded Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexInstrumentDefinitionExpandedMessage ==
    \A message \in CheckedComplexInstrumentDefinitionExpandedMessage :
        LET read == DecodeComplexInstrumentDefinitionExpandedMessage(EncodeComplexInstrumentDefinitionExpandedMessage(message))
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

(* Every Single Side Update Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideUpdateShortMessage ==
    \A message \in CheckedSingleSideUpdateShortMessage :
        LET read == DecodeSingleSideUpdateShortMessage(EncodeSingleSideUpdateShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Update Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideUpdateLongMessage ==
    \A message \in CheckedSingleSideUpdateLongMessage :
        LET read == DecodeSingleSideUpdateLongMessage(EncodeSingleSideUpdateLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Two Side Update Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTwoSideUpdateShortMessage ==
    \A message \in CheckedTwoSideUpdateShortMessage :
        LET read == DecodeTwoSideUpdateShortMessage(EncodeTwoSideUpdateShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Two Side Update Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTwoSideUpdateLongMessage ==
    \A message \in CheckedTwoSideUpdateLongMessage :
        LET read == DecodeTwoSideUpdateLongMessage(EncodeTwoSideUpdateLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementMessage ==
    \A message \in CheckedSettlementMessage :
        LET read == DecodeSettlementMessage(EncodeSettlementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Day Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfDaySummaryMessage ==
    \A message \in CheckedEndOfDaySummaryMessage :
        LET read == DecodeEndOfDaySummaryMessage(EncodeEndOfDaySummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginMessage ==
    \A message \in CheckedLoginMessage :
        LET read == DecodeLoginMessage(EncodeLoginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginResponseMessage ==
    \A message \in CheckedLoginResponseMessage :
        LET read == DecodeLoginResponseMessage(EncodeLoginResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spin Image Available Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinImageAvailableMessage ==
    \A message \in CheckedSpinImageAvailableMessage :
        LET read == DecodeSpinImageAvailableMessage(EncodeSpinImageAvailableMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spin Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinRequestMessage ==
    \A message \in CheckedSpinRequestMessage :
        LET read == DecodeSpinRequestMessage(EncodeSpinRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spin Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinResponseMessage ==
    \A message \in CheckedSpinResponseMessage :
        LET read == DecodeSpinResponseMessage(EncodeSpinResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spin Finished Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpinFinishedMessage ==
    \A message \in CheckedSpinFinishedMessage :
        LET read == DecodeSpinFinishedMessage(EncodeSpinFinishedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Definition Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDefinitionRequestMessage ==
    \A message \in CheckedInstrumentDefinitionRequestMessage :
        LET read == DecodeInstrumentDefinitionRequestMessage(EncodeInstrumentDefinitionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Definition Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDefinitionResponseMessage ==
    \A message \in CheckedInstrumentDefinitionResponseMessage :
        LET read == DecodeInstrumentDefinitionResponseMessage(EncodeInstrumentDefinitionResponseMessage(message))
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
                     timeReference     |-> Placed(5, 4),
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
    << [ value |-> [ timeReference |-> Placed(1, 4),
                     epochTime     |-> Placed(5, 4) ],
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

(* Oof Symbol Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOofSymbolMappingMessage ==
    << [ value |-> [ timeOffset           |-> Placed(1, 4),
                     feedSymbol           |-> Placed(5, 6),
                     futuresProduct       |-> Placed(11, 8),
                     futuresExpiration    |-> Placed(19, 4),
                     futuresSymbol        |-> Placed(23, 6),
                     strikePrice          |-> Placed(29, 8),
                     callPutIndicator     |-> Placed(37, 1),
                     optionsExpiration    |-> Placed(38, 4),
                     optionsOnFuturesName |-> Placed(42, 16),
                     symbolCondition      |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Oof Symbol Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutOofSymbolMappingMessage ==
    \A at \in DOMAIN LaidOofSymbolMappingMessage :
        LET laid == LaidOofSymbolMappingMessage[at]
            read == DecodeOofSymbolMappingMessage(laid.sent)
        IN  /\ EncodeOofSymbolMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionLeg ==
    << [ value |-> [ legSymbol       |-> Placed(1, 8),
                     legRatio        |-> Placed(9, 4),
                     legSecurityType |-> Placed(13, 1) ],
         sent  |-> Placed(1, 13) ] >>

(* Option Leg writes every byte where the model places it, and reads it from there *)
LayoutOptionLeg ==
    \A at \in DOMAIN LaidOptionLeg :
        LET laid == LaidOptionLeg[at]
            read == DecodeOptionLeg(laid.sent)
        IN  /\ EncodeOptionLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Instrument Definition Expanded Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexInstrumentDefinitionExpandedMessage ==
    << [ value |-> [ timeOffset                  |-> Placed(1, 4),
                     complexInstrumentId         |-> Placed(5, 6),
                     complexInstrumentUnderlying |-> Placed(11, 8),
                     complexInstrumentType       |-> Placed(19, 4),
                     optionLeg                   |-> <<LaidOptionLeg[1].value, LaidOptionLeg[1].value>> ],
         sent  |-> Placed(1, 22) \o <<2>> \o LaidOptionLeg[1].sent \o LaidOptionLeg[1].sent ] >>

(* Complex Instrument Definition Expanded Message writes every byte where the model places it, and reads it from there *)
LayoutComplexInstrumentDefinitionExpandedMessage ==
    \A at \in DOMAIN LaidComplexInstrumentDefinitionExpandedMessage :
        LET laid == LaidComplexInstrumentDefinitionExpandedMessage[at]
            read == DecodeComplexInstrumentDefinitionExpandedMessage(laid.sent)
        IN  /\ EncodeComplexInstrumentDefinitionExpandedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingStatusMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     symbol        |-> Placed(5, 6),
                     reserved2     |-> Placed(11, 2),
                     tradingStatus |-> Placed(13, 1),
                     reserved3     |-> Placed(14, 3) ],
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

(* Single Side Update Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideUpdateShortMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     symbol        |-> Placed(5, 6),
                     side          |-> Placed(11, 1),
                     priceShort    |-> Placed(12, 2),
                     quantityShort |-> Placed(14, 2) ],
         sent  |-> Placed(1, 15) ] >>

(* Single Side Update Short Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideUpdateShortMessage ==
    \A at \in DOMAIN LaidSingleSideUpdateShortMessage :
        LET laid == LaidSingleSideUpdateShortMessage[at]
            read == DecodeSingleSideUpdateShortMessage(laid.sent)
        IN  /\ EncodeSingleSideUpdateShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Update Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideUpdateLongMessage ==
    << [ value |-> [ timeOffset   |-> Placed(1, 4),
                     symbol       |-> Placed(5, 6),
                     side         |-> Placed(11, 1),
                     priceLong    |-> Placed(12, 8),
                     quantityLong |-> Placed(20, 4) ],
         sent  |-> Placed(1, 23) ] >>

(* Single Side Update Long Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideUpdateLongMessage ==
    \A at \in DOMAIN LaidSingleSideUpdateLongMessage :
        LET laid == LaidSingleSideUpdateLongMessage[at]
            read == DecodeSingleSideUpdateLongMessage(laid.sent)
        IN  /\ EncodeSingleSideUpdateLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Two Side Update Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTwoSideUpdateShortMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     symbol           |-> Placed(5, 6),
                     bidPriceShort    |-> Placed(11, 2),
                     bidQuantityShort |-> Placed(13, 2),
                     askPriceShort    |-> Placed(15, 2),
                     askQuantityShort |-> Placed(17, 2) ],
         sent  |-> Placed(1, 18) ] >>

(* Two Side Update Short Message writes every byte where the model places it, and reads it from there *)
LayoutTwoSideUpdateShortMessage ==
    \A at \in DOMAIN LaidTwoSideUpdateShortMessage :
        LET laid == LaidTwoSideUpdateShortMessage[at]
            read == DecodeTwoSideUpdateShortMessage(laid.sent)
        IN  /\ EncodeTwoSideUpdateShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Two Side Update Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTwoSideUpdateLongMessage ==
    << [ value |-> [ timeOffset      |-> Placed(1, 4),
                     symbol          |-> Placed(5, 6),
                     bidPriceLong    |-> Placed(11, 8),
                     bidQuantityLong |-> Placed(19, 4),
                     askPriceLong    |-> Placed(23, 8),
                     askQuantityLong |-> Placed(31, 4) ],
         sent  |-> Placed(1, 34) ] >>

(* Two Side Update Long Message writes every byte where the model places it, and reads it from there *)
LayoutTwoSideUpdateLongMessage ==
    \A at \in DOMAIN LaidTwoSideUpdateLongMessage :
        LET laid == LaidTwoSideUpdateLongMessage[at]
            read == DecodeTwoSideUpdateLongMessage(laid.sent)
        IN  /\ EncodeTwoSideUpdateLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementMessage ==
    << [ value |-> [ timeOffset      |-> Placed(1, 4),
                     symbol          |-> Placed(5, 6),
                     tradeDate       |-> Placed(11, 4),
                     settlementPrice |-> Placed(15, 8),
                     issue           |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Settlement Message writes every byte where the model places it, and reads it from there *)
LayoutSettlementMessage ==
    \A at \in DOMAIN LaidSettlementMessage :
        LET laid == LaidSettlementMessage[at]
            read == DecodeSettlementMessage(laid.sent)
        IN  /\ EncodeSettlementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Day Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfDaySummaryMessage ==
    << [ value |-> [ timeOffset   |-> Placed(1, 4),
                     symbol       |-> Placed(5, 6),
                     tradeDate    |-> Placed(11, 4),
                     openInterest |-> Placed(15, 4),
                     highPrice    |-> Placed(19, 8),
                     lowPrice     |-> Placed(27, 8),
                     openPrice    |-> Placed(35, 8),
                     closePrice   |-> Placed(43, 8),
                     totalVolume  |-> Placed(51, 4),
                     blockVolume  |-> Placed(55, 4),
                     ecrpVolume   |-> Placed(59, 4),
                     summaryFlags |-> Placed(63, 1) ],
         sent  |-> Placed(1, 63) ] >>

(* End Of Day Summary Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfDaySummaryMessage ==
    \A at \in DOMAIN LaidEndOfDaySummaryMessage :
        LET laid == LaidEndOfDaySummaryMessage[at]
            read == DecodeEndOfDaySummaryMessage(laid.sent)
        IN  /\ EncodeEndOfDaySummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginMessage ==
    << [ value |-> [ sessionSubId |-> Placed(1, 4),
                     username     |-> Placed(5, 4),
                     filler       |-> Placed(9, 2),
                     password     |-> Placed(11, 10) ],
         sent  |-> Placed(1, 20) ] >>

(* Login Message writes every byte where the model places it, and reads it from there *)
LayoutLoginMessage ==
    \A at \in DOMAIN LaidLoginMessage :
        LET laid == LaidLoginMessage[at]
            read == DecodeLoginMessage(laid.sent)
        IN  /\ EncodeLoginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponseMessage ==
    << [ value |-> [ loginResponseStatus |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Image Available Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinImageAvailableMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Spin Image Available Message writes every byte where the model places it, and reads it from there *)
LayoutSpinImageAvailableMessage ==
    \A at \in DOMAIN LaidSpinImageAvailableMessage :
        LET laid == LaidSpinImageAvailableMessage[at]
            read == DecodeSpinImageAvailableMessage(laid.sent)
        IN  /\ EncodeSpinImageAvailableMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinRequestMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Spin Request Message writes every byte where the model places it, and reads it from there *)
LayoutSpinRequestMessage ==
    \A at \in DOMAIN LaidSpinRequestMessage :
        LET laid == LaidSpinRequestMessage[at]
            read == DecodeSpinRequestMessage(laid.sent)
        IN  /\ EncodeSpinRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinResponseMessage ==
    << [ value |-> [ sequence           |-> Placed(1, 4),
                     orderCount         |-> Placed(5, 4),
                     spinResponseStatus |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Spin Response Message writes every byte where the model places it, and reads it from there *)
LayoutSpinResponseMessage ==
    \A at \in DOMAIN LaidSpinResponseMessage :
        LET laid == LaidSpinResponseMessage[at]
            read == DecodeSpinResponseMessage(laid.sent)
        IN  /\ EncodeSpinResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Finished Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinFinishedMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Spin Finished Message writes every byte where the model places it, and reads it from there *)
LayoutSpinFinishedMessage ==
    \A at \in DOMAIN LaidSpinFinishedMessage :
        LET laid == LaidSpinFinishedMessage[at]
            read == DecodeSpinFinishedMessage(laid.sent)
        IN  /\ EncodeSpinFinishedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Definition Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDefinitionRequestMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Instrument Definition Request Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDefinitionRequestMessage ==
    \A at \in DOMAIN LaidInstrumentDefinitionRequestMessage :
        LET laid == LaidInstrumentDefinitionRequestMessage[at]
            read == DecodeInstrumentDefinitionRequestMessage(laid.sent)
        IN  /\ EncodeInstrumentDefinitionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Definition Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDefinitionResponseMessage ==
    << [ value |-> [ sequence                           |-> Placed(1, 4),
                     instrumentCount                    |-> Placed(5, 4),
                     instrumentDefinitionResponseStatus |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Instrument Definition Response Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDefinitionResponseMessage ==
    \A at \in DOMAIN LaidInstrumentDefinitionResponseMessage :
        LET laid == LaidInstrumentDefinitionResponseMessage[at]
            read == DecodeInstrumentDefinitionResponseMessage(laid.sent)
        IN  /\ EncodeInstrumentDefinitionResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> TimeReferenceMessageCode, body |-> LaidTimeReferenceMessage[1].value] ],
         sent  |-> <<18, 177>> \o LaidTimeReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TimeMessageCode, body |-> LaidTimeMessage[1].value] ],
         sent  |-> <<10, 32>> \o LaidTimeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OofSymbolMappingMessageCode, body |-> LaidOofSymbolMappingMessage[1].value] ],
         sent  |-> <<60, 249>> \o LaidOofSymbolMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ComplexInstrumentDefinitionExpandedMessageCode, body |-> LaidComplexInstrumentDefinitionExpandedMessage[1].value] ],
         sent  |-> <<51, 154>> \o LaidComplexInstrumentDefinitionExpandedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value] ],
         sent  |-> <<18, 49>> \o LaidTradingStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideUpdateShortMessageCode, body |-> LaidSingleSideUpdateShortMessage[1].value] ],
         sent  |-> <<17, 180>> \o LaidSingleSideUpdateShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideUpdateLongMessageCode, body |-> LaidSingleSideUpdateLongMessage[1].value] ],
         sent  |-> <<25, 181>> \o LaidSingleSideUpdateLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TwoSideUpdateShortMessageCode, body |-> LaidTwoSideUpdateShortMessage[1].value] ],
         sent  |-> <<20, 182>> \o LaidTwoSideUpdateShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TwoSideUpdateLongMessageCode, body |-> LaidTwoSideUpdateLongMessage[1].value] ],
         sent  |-> <<36, 183>> \o LaidTwoSideUpdateLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SettlementMessageCode, body |-> LaidSettlementMessage[1].value] ],
         sent  |-> <<25, 185>> \o LaidSettlementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EndOfDaySummaryMessageCode, body |-> LaidEndOfDaySummaryMessage[1].value] ],
         sent  |-> <<65, 186>> \o LaidEndOfDaySummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginMessageCode, body |-> LaidLoginMessage[1].value] ],
         sent  |-> <<22, 1>> \o LaidLoginMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value] ],
         sent  |-> <<3, 2>> \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinImageAvailableMessageCode, body |-> LaidSpinImageAvailableMessage[1].value] ],
         sent  |-> <<6, 128>> \o LaidSpinImageAvailableMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinRequestMessageCode, body |-> LaidSpinRequestMessage[1].value] ],
         sent  |-> <<6, 129>> \o LaidSpinRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinResponseMessageCode, body |-> LaidSpinResponseMessage[1].value] ],
         sent  |-> <<11, 130>> \o LaidSpinResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinFinishedMessageCode, body |-> LaidSpinFinishedMessage[1].value] ],
         sent  |-> <<6, 131>> \o LaidSpinFinishedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDefinitionRequestMessageCode, body |-> LaidInstrumentDefinitionRequestMessage[1].value] ],
         sent  |-> <<6, 132>> \o LaidInstrumentDefinitionRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDefinitionResponseMessageCode, body |-> LaidInstrumentDefinitionResponseMessage[1].value] ],
         sent  |-> <<11, 133>> \o LaidInstrumentDefinitionResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDefinitionFinishedMessageCode, body |-> [empty |-> 0]] ],
         sent  |-> <<2, 134>> ] >>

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

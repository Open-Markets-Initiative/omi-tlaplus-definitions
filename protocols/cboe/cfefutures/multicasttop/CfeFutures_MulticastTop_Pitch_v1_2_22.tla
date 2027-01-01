--------------- MODULE CfeFutures_MulticastTop_Pitch_v1_2_22 ---------------
(***************************************************************************)
(* Chicago Board Options Exchange Futures Multicast Top v1.2.22            *)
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
(* Future Leg: 10 bytes                                                    *)
(***************************************************************************)

FutureLeg ==
    [ legRatio  : Sample(4),
      legSymbol : Sample(6) ]

EncodeFutureLeg(message) ==
    message.legRatio
        \o message.legSymbol

DecodeFutureLeg(bytes) ==
    LET legRatio == ReadBytes(bytes, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legRatio.rest, 6) IN IF ~legSymbol.ok THEN Fail ELSE
    Ok([ legRatio  |-> legRatio.value,
         legSymbol |-> legSymbol.value ], legSymbol.rest)

ZeroFutureLeg ==
    [ legRatio  |-> [i \in 1 .. 4 |-> 0],
      legSymbol |-> [i \in 1 .. 6 |-> 0] ]

(* Future Leg at zero, then each field in turn at the values it is checked at *)
CheckedFutureLeg ==
    { ZeroFutureLeg }
        \cup { [ZeroFutureLeg EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroFutureLeg EXCEPT !.legSymbol = one] : one \in Sample(6) }

(* A run of Future Leg, written one after another *)
RECURSIVE EncodeFutureLegList(_)
EncodeFutureLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFutureLeg(Head(messages)) \o EncodeFutureLegList(Tail(messages))

(* As many Future Leg as the field that counts them says *)
RECURSIVE ReadFutureLegList(_, _)
ReadFutureLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFutureLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFutureLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Future Leg of each kind, for the lists that carry them *)
OneFutureLeg == { ZeroFutureLeg }

(***************************************************************************)
(* Futures Instrument Definition Message                                   *)
(***************************************************************************)

FuturesInstrumentDefinitionMessage ==
    [ timeOffset     : Sample(4),
      symbol         : Sample(6),
      unitTimestamp  : Sample(4),
      reportSymbol   : Sample(6),
      futuresFlags   : Sample(1),
      expirationDate : Sample(4),
      contractSize   : Sample(2),
      listingState   : Sample(1),
      priceIncrement : Sample(8),
      legOffset      : Sample(1),
      reserved1      : Sample(1),
      contractDate   : Sample(4),
      futureLeg      : SampleLists(OneFutureLeg) ]

EncodeFuturesInstrumentDefinitionMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.unitTimestamp
        \o message.reportSymbol
        \o message.futuresFlags
        \o message.expirationDate
        \o message.contractSize
        \o message.listingState
        \o message.priceIncrement
        \o EncodeUIntBE(Len(message.futureLeg), 1)
        \o message.legOffset
        \o message.reserved1
        \o message.contractDate
        \o EncodeFutureLegList(message.futureLeg)

DecodeFuturesInstrumentDefinitionMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET unitTimestamp == ReadBytes(symbol.rest, 4) IN IF ~unitTimestamp.ok THEN Fail ELSE
    LET reportSymbol == ReadBytes(unitTimestamp.rest, 6) IN IF ~reportSymbol.ok THEN Fail ELSE
    LET futuresFlags == ReadBytes(reportSymbol.rest, 1) IN IF ~futuresFlags.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(futuresFlags.rest, 4) IN IF ~expirationDate.ok THEN Fail ELSE
    LET contractSize == ReadBytes(expirationDate.rest, 2) IN IF ~contractSize.ok THEN Fail ELSE
    LET listingState == ReadBytes(contractSize.rest, 1) IN IF ~listingState.ok THEN Fail ELSE
    LET priceIncrement == ReadBytes(listingState.rest, 8) IN IF ~priceIncrement.ok THEN Fail ELSE
    LET legCount == ReadUIntBE(priceIncrement.rest, 1) IN IF ~legCount.ok THEN Fail ELSE
    LET legOffset == ReadBytes(legCount.rest, 1) IN IF ~legOffset.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(legOffset.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET contractDate == ReadBytes(reserved1.rest, 4) IN IF ~contractDate.ok THEN Fail ELSE
    LET futureLeg == ReadFutureLegList(contractDate.rest, legCount.value) IN IF ~futureLeg.ok THEN Fail ELSE
    Ok([ timeOffset     |-> timeOffset.value,
         symbol         |-> symbol.value,
         unitTimestamp  |-> unitTimestamp.value,
         reportSymbol   |-> reportSymbol.value,
         futuresFlags   |-> futuresFlags.value,
         expirationDate |-> expirationDate.value,
         contractSize   |-> contractSize.value,
         listingState   |-> listingState.value,
         priceIncrement |-> priceIncrement.value,
         legOffset      |-> legOffset.value,
         reserved1      |-> reserved1.value,
         contractDate   |-> contractDate.value,
         futureLeg      |-> futureLeg.value ], futureLeg.rest)

ZeroFuturesInstrumentDefinitionMessage ==
    [ timeOffset     |-> [i \in 1 .. 4 |-> 0],
      symbol         |-> [i \in 1 .. 6 |-> 0],
      unitTimestamp  |-> [i \in 1 .. 4 |-> 0],
      reportSymbol   |-> [i \in 1 .. 6 |-> 0],
      futuresFlags   |-> [i \in 1 .. 1 |-> 0],
      expirationDate |-> [i \in 1 .. 4 |-> 0],
      contractSize   |-> [i \in 1 .. 2 |-> 0],
      listingState   |-> [i \in 1 .. 1 |-> 0],
      priceIncrement |-> [i \in 1 .. 8 |-> 0],
      legOffset      |-> [i \in 1 .. 1 |-> 0],
      reserved1      |-> [i \in 1 .. 1 |-> 0],
      contractDate   |-> [i \in 1 .. 4 |-> 0],
      futureLeg      |-> << >> ]

(* Futures Instrument Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesInstrumentDefinitionMessage ==
    { ZeroFuturesInstrumentDefinitionMessage }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.unitTimestamp = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.reportSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.futuresFlags = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.expirationDate = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.contractSize = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.listingState = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.priceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.legOffset = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.contractDate = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.futureLeg = one] : one \in SampleLists(OneFutureLeg) }

(***************************************************************************)
(* Futures Variance Symbol Mapping Message: 38 bytes                       *)
(***************************************************************************)

FuturesVarianceSymbolMappingMessage ==
    [ timeOffset         : Sample(4),
      unitTimestamp      : Sample(4),
      feedSymbol         : Sample(6),
      futuresSymbol      : Sample(12),
      accruedDayVariance : Sample(8),
      numFinalReturns    : Sample(2),
      numElapsedReturns  : Sample(2) ]

EncodeFuturesVarianceSymbolMappingMessage(message) ==
    message.timeOffset
        \o message.unitTimestamp
        \o message.feedSymbol
        \o message.futuresSymbol
        \o message.accruedDayVariance
        \o message.numFinalReturns
        \o message.numElapsedReturns

DecodeFuturesVarianceSymbolMappingMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET unitTimestamp == ReadBytes(timeOffset.rest, 4) IN IF ~unitTimestamp.ok THEN Fail ELSE
    LET feedSymbol == ReadBytes(unitTimestamp.rest, 6) IN IF ~feedSymbol.ok THEN Fail ELSE
    LET futuresSymbol == ReadBytes(feedSymbol.rest, 12) IN IF ~futuresSymbol.ok THEN Fail ELSE
    LET accruedDayVariance == ReadBytes(futuresSymbol.rest, 8) IN IF ~accruedDayVariance.ok THEN Fail ELSE
    LET numFinalReturns == ReadBytes(accruedDayVariance.rest, 2) IN IF ~numFinalReturns.ok THEN Fail ELSE
    LET numElapsedReturns == ReadBytes(numFinalReturns.rest, 2) IN IF ~numElapsedReturns.ok THEN Fail ELSE
    Ok([ timeOffset         |-> timeOffset.value,
         unitTimestamp      |-> unitTimestamp.value,
         feedSymbol         |-> feedSymbol.value,
         futuresSymbol      |-> futuresSymbol.value,
         accruedDayVariance |-> accruedDayVariance.value,
         numFinalReturns    |-> numFinalReturns.value,
         numElapsedReturns  |-> numElapsedReturns.value ], numElapsedReturns.rest)

ZeroFuturesVarianceSymbolMappingMessage ==
    [ timeOffset         |-> [i \in 1 .. 4 |-> 0],
      unitTimestamp      |-> [i \in 1 .. 4 |-> 0],
      feedSymbol         |-> [i \in 1 .. 6 |-> 0],
      futuresSymbol      |-> [i \in 1 .. 12 |-> 0],
      accruedDayVariance |-> [i \in 1 .. 8 |-> 0],
      numFinalReturns    |-> [i \in 1 .. 2 |-> 0],
      numElapsedReturns  |-> [i \in 1 .. 2 |-> 0] ]

(* Futures Variance Symbol Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesVarianceSymbolMappingMessage ==
    { ZeroFuturesVarianceSymbolMappingMessage }
        \cup { [ZeroFuturesVarianceSymbolMappingMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroFuturesVarianceSymbolMappingMessage EXCEPT !.unitTimestamp = one] : one \in Sample(4) }
        \cup { [ZeroFuturesVarianceSymbolMappingMessage EXCEPT !.feedSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesVarianceSymbolMappingMessage EXCEPT !.futuresSymbol = one] : one \in Sample(12) }
        \cup { [ZeroFuturesVarianceSymbolMappingMessage EXCEPT !.accruedDayVariance = one] : one \in Sample(8) }
        \cup { [ZeroFuturesVarianceSymbolMappingMessage EXCEPT !.numFinalReturns = one] : one \in Sample(2) }
        \cup { [ZeroFuturesVarianceSymbolMappingMessage EXCEPT !.numElapsedReturns = one] : one \in Sample(2) }

(***************************************************************************)
(* Price Limits Message: 26 bytes                                          *)
(***************************************************************************)

PriceLimitsMessage ==
    [ timeOffset      : Sample(4),
      symbol          : Sample(6),
      upperPriceLimit : Sample(8),
      lowerPriceLimit : Sample(8) ]

EncodePriceLimitsMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.upperPriceLimit
        \o message.lowerPriceLimit

DecodePriceLimitsMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET upperPriceLimit == ReadBytes(symbol.rest, 8) IN IF ~upperPriceLimit.ok THEN Fail ELSE
    LET lowerPriceLimit == ReadBytes(upperPriceLimit.rest, 8) IN IF ~lowerPriceLimit.ok THEN Fail ELSE
    Ok([ timeOffset      |-> timeOffset.value,
         symbol          |-> symbol.value,
         upperPriceLimit |-> upperPriceLimit.value,
         lowerPriceLimit |-> lowerPriceLimit.value ], lowerPriceLimit.rest)

ZeroPriceLimitsMessage ==
    [ timeOffset      |-> [i \in 1 .. 4 |-> 0],
      symbol          |-> [i \in 1 .. 6 |-> 0],
      upperPriceLimit |-> [i \in 1 .. 8 |-> 0],
      lowerPriceLimit |-> [i \in 1 .. 8 |-> 0] ]

(* Price Limits Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceLimitsMessage ==
    { ZeroPriceLimitsMessage }
        \cup { [ZeroPriceLimitsMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroPriceLimitsMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroPriceLimitsMessage EXCEPT !.upperPriceLimit = one] : one \in Sample(8) }
        \cup { [ZeroPriceLimitsMessage EXCEPT !.lowerPriceLimit = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Snapshot Short Message: 35 bytes                                 *)
(***************************************************************************)

MarketSnapshotShortMessage ==
    [ timeOffset          : Sample(4),
      symbol              : Sample(6),
      unitTimestamp       : Sample(4),
      bidPriceShort       : Sample(2),
      bidQuantityShort    : Sample(2),
      askPriceShort       : Sample(2),
      askQuantityShort    : Sample(2),
      lastTradePriceShort : Sample(2),
      lastTradeSizeShort  : Sample(2),
      lastTradeCondition  : Sample(1),
      totalVolume         : Sample(4),
      tradingStatus       : Sample(1),
      reserved3           : Sample(3) ]

EncodeMarketSnapshotShortMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.unitTimestamp
        \o message.bidPriceShort
        \o message.bidQuantityShort
        \o message.askPriceShort
        \o message.askQuantityShort
        \o message.lastTradePriceShort
        \o message.lastTradeSizeShort
        \o message.lastTradeCondition
        \o message.totalVolume
        \o message.tradingStatus
        \o message.reserved3

DecodeMarketSnapshotShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET unitTimestamp == ReadBytes(symbol.rest, 4) IN IF ~unitTimestamp.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(unitTimestamp.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidQuantityShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidQuantityShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidQuantityShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askQuantityShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askQuantityShort.ok THEN Fail ELSE
    LET lastTradePriceShort == ReadBytes(askQuantityShort.rest, 2) IN IF ~lastTradePriceShort.ok THEN Fail ELSE
    LET lastTradeSizeShort == ReadBytes(lastTradePriceShort.rest, 2) IN IF ~lastTradeSizeShort.ok THEN Fail ELSE
    LET lastTradeCondition == ReadBytes(lastTradeSizeShort.rest, 1) IN IF ~lastTradeCondition.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(lastTradeCondition.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(totalVolume.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(tradingStatus.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    Ok([ timeOffset          |-> timeOffset.value,
         symbol              |-> symbol.value,
         unitTimestamp       |-> unitTimestamp.value,
         bidPriceShort       |-> bidPriceShort.value,
         bidQuantityShort    |-> bidQuantityShort.value,
         askPriceShort       |-> askPriceShort.value,
         askQuantityShort    |-> askQuantityShort.value,
         lastTradePriceShort |-> lastTradePriceShort.value,
         lastTradeSizeShort  |-> lastTradeSizeShort.value,
         lastTradeCondition  |-> lastTradeCondition.value,
         totalVolume         |-> totalVolume.value,
         tradingStatus       |-> tradingStatus.value,
         reserved3           |-> reserved3.value ], reserved3.rest)

ZeroMarketSnapshotShortMessage ==
    [ timeOffset          |-> [i \in 1 .. 4 |-> 0],
      symbol              |-> [i \in 1 .. 6 |-> 0],
      unitTimestamp       |-> [i \in 1 .. 4 |-> 0],
      bidPriceShort       |-> [i \in 1 .. 2 |-> 0],
      bidQuantityShort    |-> [i \in 1 .. 2 |-> 0],
      askPriceShort       |-> [i \in 1 .. 2 |-> 0],
      askQuantityShort    |-> [i \in 1 .. 2 |-> 0],
      lastTradePriceShort |-> [i \in 1 .. 2 |-> 0],
      lastTradeSizeShort  |-> [i \in 1 .. 2 |-> 0],
      lastTradeCondition  |-> [i \in 1 .. 1 |-> 0],
      totalVolume         |-> [i \in 1 .. 4 |-> 0],
      tradingStatus       |-> [i \in 1 .. 1 |-> 0],
      reserved3           |-> [i \in 1 .. 3 |-> 0] ]

(* Market Snapshot Short Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSnapshotShortMessage ==
    { ZeroMarketSnapshotShortMessage }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.unitTimestamp = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.bidQuantityShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.askQuantityShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.lastTradePriceShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.lastTradeSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.lastTradeCondition = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotShortMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Market Snapshot Long Message: 59 bytes                                  *)
(***************************************************************************)

MarketSnapshotLongMessage ==
    [ timeOffset         : Sample(4),
      symbol             : Sample(6),
      unitTimestamp      : Sample(4),
      bidPriceLong       : Sample(8),
      bidQuantityLong    : Sample(4),
      askPriceLong       : Sample(8),
      askQuantityLong    : Sample(4),
      lastTradePriceLong : Sample(8),
      lastTradeSizeLong  : Sample(4),
      lastTradeCondition : Sample(1),
      totalVolume        : Sample(4),
      tradingStatus      : Sample(1),
      reserved3          : Sample(3) ]

EncodeMarketSnapshotLongMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.unitTimestamp
        \o message.bidPriceLong
        \o message.bidQuantityLong
        \o message.askPriceLong
        \o message.askQuantityLong
        \o message.lastTradePriceLong
        \o message.lastTradeSizeLong
        \o message.lastTradeCondition
        \o message.totalVolume
        \o message.tradingStatus
        \o message.reserved3

DecodeMarketSnapshotLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET unitTimestamp == ReadBytes(symbol.rest, 4) IN IF ~unitTimestamp.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(unitTimestamp.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidQuantityLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidQuantityLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidQuantityLong.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askQuantityLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askQuantityLong.ok THEN Fail ELSE
    LET lastTradePriceLong == ReadBytes(askQuantityLong.rest, 8) IN IF ~lastTradePriceLong.ok THEN Fail ELSE
    LET lastTradeSizeLong == ReadBytes(lastTradePriceLong.rest, 4) IN IF ~lastTradeSizeLong.ok THEN Fail ELSE
    LET lastTradeCondition == ReadBytes(lastTradeSizeLong.rest, 1) IN IF ~lastTradeCondition.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(lastTradeCondition.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(totalVolume.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(tradingStatus.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    Ok([ timeOffset         |-> timeOffset.value,
         symbol             |-> symbol.value,
         unitTimestamp      |-> unitTimestamp.value,
         bidPriceLong       |-> bidPriceLong.value,
         bidQuantityLong    |-> bidQuantityLong.value,
         askPriceLong       |-> askPriceLong.value,
         askQuantityLong    |-> askQuantityLong.value,
         lastTradePriceLong |-> lastTradePriceLong.value,
         lastTradeSizeLong  |-> lastTradeSizeLong.value,
         lastTradeCondition |-> lastTradeCondition.value,
         totalVolume        |-> totalVolume.value,
         tradingStatus      |-> tradingStatus.value,
         reserved3          |-> reserved3.value ], reserved3.rest)

ZeroMarketSnapshotLongMessage ==
    [ timeOffset         |-> [i \in 1 .. 4 |-> 0],
      symbol             |-> [i \in 1 .. 6 |-> 0],
      unitTimestamp      |-> [i \in 1 .. 4 |-> 0],
      bidPriceLong       |-> [i \in 1 .. 8 |-> 0],
      bidQuantityLong    |-> [i \in 1 .. 4 |-> 0],
      askPriceLong       |-> [i \in 1 .. 8 |-> 0],
      askQuantityLong    |-> [i \in 1 .. 4 |-> 0],
      lastTradePriceLong |-> [i \in 1 .. 8 |-> 0],
      lastTradeSizeLong  |-> [i \in 1 .. 4 |-> 0],
      lastTradeCondition |-> [i \in 1 .. 1 |-> 0],
      totalVolume        |-> [i \in 1 .. 4 |-> 0],
      tradingStatus      |-> [i \in 1 .. 1 |-> 0],
      reserved3          |-> [i \in 1 .. 3 |-> 0] ]

(* Market Snapshot Long Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSnapshotLongMessage ==
    { ZeroMarketSnapshotLongMessage }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.unitTimestamp = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.bidQuantityLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.askQuantityLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.lastTradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.lastTradeSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.lastTradeCondition = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotLongMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }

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
(* Top Trade Message: 35 bytes                                             *)
(***************************************************************************)

TopTradeMessage ==
    [ timeOffset     : Sample(4),
      symbol         : Sample(6),
      quantityLong   : Sample(4),
      priceLong      : Sample(8),
      executionId    : Sample(8),
      totalVolume    : Sample(4),
      tradeCondition : Sample(1) ]

EncodeTopTradeMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.quantityLong
        \o message.priceLong
        \o message.executionId
        \o message.totalVolume
        \o message.tradeCondition

DecodeTopTradeMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(symbol.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET priceLong == ReadBytes(quantityLong.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET executionId == ReadBytes(priceLong.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(executionId.rest, 4) IN IF ~totalVolume.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(totalVolume.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset     |-> timeOffset.value,
         symbol         |-> symbol.value,
         quantityLong   |-> quantityLong.value,
         priceLong      |-> priceLong.value,
         executionId    |-> executionId.value,
         totalVolume    |-> totalVolume.value,
         tradeCondition |-> tradeCondition.value ], tradeCondition.rest)

ZeroTopTradeMessage ==
    [ timeOffset     |-> [i \in 1 .. 4 |-> 0],
      symbol         |-> [i \in 1 .. 6 |-> 0],
      quantityLong   |-> [i \in 1 .. 4 |-> 0],
      priceLong      |-> [i \in 1 .. 8 |-> 0],
      executionId    |-> [i \in 1 .. 8 |-> 0],
      totalVolume    |-> [i \in 1 .. 4 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0] ]

(* Top Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTopTradeMessage ==
    { ZeroTopTradeMessage }
        \cup { [ZeroTopTradeMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTopTradeMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroTopTradeMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroTopTradeMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroTopTradeMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTopTradeMessage EXCEPT !.totalVolume = one] : one \in Sample(4) }
        \cup { [ZeroTopTradeMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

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
(* Open Interest Message: 18 bytes                                         *)
(***************************************************************************)

OpenInterestMessage ==
    [ timeOffset   : Sample(4),
      symbol       : Sample(6),
      tradeDate    : Sample(4),
      openInterest : Sample(4) ]

EncodeOpenInterestMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.tradeDate
        \o message.openInterest

DecodeOpenInterestMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(symbol.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET openInterest == ReadBytes(tradeDate.rest, 4) IN IF ~openInterest.ok THEN Fail ELSE
    Ok([ timeOffset   |-> timeOffset.value,
         symbol       |-> symbol.value,
         tradeDate    |-> tradeDate.value,
         openInterest |-> openInterest.value ], openInterest.rest)

ZeroOpenInterestMessage ==
    [ timeOffset   |-> [i \in 1 .. 4 |-> 0],
      symbol       |-> [i \in 1 .. 6 |-> 0],
      tradeDate    |-> [i \in 1 .. 4 |-> 0],
      openInterest |-> [i \in 1 .. 4 |-> 0] ]

(* Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestMessage ==
    { ZeroOpenInterestMessage }
        \cup { [ZeroOpenInterestMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.openInterest = one] : one \in Sample(4) }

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
FuturesInstrumentDefinitionMessageCode == 187  \* 0xbb
FuturesVarianceSymbolMappingMessageCode == 250  \* 0xfa
PriceLimitsMessageCode == 190  \* 0xbe
MarketSnapshotShortMessageCode == 178  \* 0xb2
MarketSnapshotLongMessageCode == 179  \* 0xb3
SingleSideUpdateShortMessageCode == 180  \* 0xb4
SingleSideUpdateLongMessageCode == 181  \* 0xb5
TwoSideUpdateShortMessageCode == 182  \* 0xb6
TwoSideUpdateLongMessageCode == 183  \* 0xb7
TopTradeMessageCode == 184  \* 0xb8
SettlementMessageCode == 185  \* 0xb9
EndOfDaySummaryMessageCode == 186  \* 0xba
TradingStatusMessageCode == 49  \* 0x31
OpenInterestMessageCode == 211  \* 0xd3
EndOfSessionMessageCode == 45  \* 0x2d

Payload ==
    [ tag : {TimeReferenceMessageCode}, body : TimeReferenceMessage ]
        \cup [ tag : {TimeMessageCode}, body : TimeMessage ]
        \cup [ tag : {UnitClearMessageCode}, body : UnitClearMessage ]
        \cup [ tag : {FuturesInstrumentDefinitionMessageCode}, body : FuturesInstrumentDefinitionMessage ]
        \cup [ tag : {FuturesVarianceSymbolMappingMessageCode}, body : FuturesVarianceSymbolMappingMessage ]
        \cup [ tag : {PriceLimitsMessageCode}, body : PriceLimitsMessage ]
        \cup [ tag : {MarketSnapshotShortMessageCode}, body : MarketSnapshotShortMessage ]
        \cup [ tag : {MarketSnapshotLongMessageCode}, body : MarketSnapshotLongMessage ]
        \cup [ tag : {SingleSideUpdateShortMessageCode}, body : SingleSideUpdateShortMessage ]
        \cup [ tag : {SingleSideUpdateLongMessageCode}, body : SingleSideUpdateLongMessage ]
        \cup [ tag : {TwoSideUpdateShortMessageCode}, body : TwoSideUpdateShortMessage ]
        \cup [ tag : {TwoSideUpdateLongMessageCode}, body : TwoSideUpdateLongMessage ]
        \cup [ tag : {TopTradeMessageCode}, body : TopTradeMessage ]
        \cup [ tag : {SettlementMessageCode}, body : SettlementMessage ]
        \cup [ tag : {EndOfDaySummaryMessageCode}, body : EndOfDaySummaryMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]
        \cup [ tag : {OpenInterestMessageCode}, body : OpenInterestMessage ]
        \cup [ tag : {EndOfSessionMessageCode}, body : EndOfSessionMessage ]

EncodePayload(message) ==
    CASE message.tag = TimeReferenceMessageCode -> EncodeTimeReferenceMessage(message.body)
      [] message.tag = TimeMessageCode -> EncodeTimeMessage(message.body)
      [] message.tag = UnitClearMessageCode -> EncodeUnitClearMessage(message.body)
      [] message.tag = FuturesInstrumentDefinitionMessageCode -> EncodeFuturesInstrumentDefinitionMessage(message.body)
      [] message.tag = FuturesVarianceSymbolMappingMessageCode -> EncodeFuturesVarianceSymbolMappingMessage(message.body)
      [] message.tag = PriceLimitsMessageCode -> EncodePriceLimitsMessage(message.body)
      [] message.tag = MarketSnapshotShortMessageCode -> EncodeMarketSnapshotShortMessage(message.body)
      [] message.tag = MarketSnapshotLongMessageCode -> EncodeMarketSnapshotLongMessage(message.body)
      [] message.tag = SingleSideUpdateShortMessageCode -> EncodeSingleSideUpdateShortMessage(message.body)
      [] message.tag = SingleSideUpdateLongMessageCode -> EncodeSingleSideUpdateLongMessage(message.body)
      [] message.tag = TwoSideUpdateShortMessageCode -> EncodeTwoSideUpdateShortMessage(message.body)
      [] message.tag = TwoSideUpdateLongMessageCode -> EncodeTwoSideUpdateLongMessage(message.body)
      [] message.tag = TopTradeMessageCode -> EncodeTopTradeMessage(message.body)
      [] message.tag = SettlementMessageCode -> EncodeSettlementMessage(message.body)
      [] message.tag = EndOfDaySummaryMessageCode -> EncodeEndOfDaySummaryMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)
      [] message.tag = OpenInterestMessageCode -> EncodeOpenInterestMessage(message.body)
      [] message.tag = EndOfSessionMessageCode -> EncodeEndOfSessionMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TimeReferenceMessageCode -> DecodeTimeReferenceMessage(bytes)
              [] tag = TimeMessageCode -> DecodeTimeMessage(bytes)
              [] tag = UnitClearMessageCode -> DecodeUnitClearMessage(bytes)
              [] tag = FuturesInstrumentDefinitionMessageCode -> DecodeFuturesInstrumentDefinitionMessage(bytes)
              [] tag = FuturesVarianceSymbolMappingMessageCode -> DecodeFuturesVarianceSymbolMappingMessage(bytes)
              [] tag = PriceLimitsMessageCode -> DecodePriceLimitsMessage(bytes)
              [] tag = MarketSnapshotShortMessageCode -> DecodeMarketSnapshotShortMessage(bytes)
              [] tag = MarketSnapshotLongMessageCode -> DecodeMarketSnapshotLongMessage(bytes)
              [] tag = SingleSideUpdateShortMessageCode -> DecodeSingleSideUpdateShortMessage(bytes)
              [] tag = SingleSideUpdateLongMessageCode -> DecodeSingleSideUpdateLongMessage(bytes)
              [] tag = TwoSideUpdateShortMessageCode -> DecodeTwoSideUpdateShortMessage(bytes)
              [] tag = TwoSideUpdateLongMessageCode -> DecodeTwoSideUpdateLongMessage(bytes)
              [] tag = TopTradeMessageCode -> DecodeTopTradeMessage(bytes)
              [] tag = SettlementMessageCode -> DecodeSettlementMessage(bytes)
              [] tag = EndOfDaySummaryMessageCode -> DecodeEndOfDaySummaryMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] tag = OpenInterestMessageCode -> DecodeOpenInterestMessage(bytes)
              [] tag = EndOfSessionMessageCode -> DecodeEndOfSessionMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TimeReferenceMessageCode, body |-> ZeroTimeReferenceMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TimeReferenceMessageCode, body |-> one] : one \in CheckedTimeReferenceMessage }
        \cup { [tag |-> TimeMessageCode, body |-> one] : one \in CheckedTimeMessage }
        \cup { [tag |-> UnitClearMessageCode, body |-> one] : one \in CheckedUnitClearMessage }
        \cup { [tag |-> FuturesInstrumentDefinitionMessageCode, body |-> one] : one \in CheckedFuturesInstrumentDefinitionMessage }
        \cup { [tag |-> FuturesVarianceSymbolMappingMessageCode, body |-> one] : one \in CheckedFuturesVarianceSymbolMappingMessage }
        \cup { [tag |-> PriceLimitsMessageCode, body |-> one] : one \in CheckedPriceLimitsMessage }
        \cup { [tag |-> MarketSnapshotShortMessageCode, body |-> one] : one \in CheckedMarketSnapshotShortMessage }
        \cup { [tag |-> MarketSnapshotLongMessageCode, body |-> one] : one \in CheckedMarketSnapshotLongMessage }
        \cup { [tag |-> SingleSideUpdateShortMessageCode, body |-> one] : one \in CheckedSingleSideUpdateShortMessage }
        \cup { [tag |-> SingleSideUpdateLongMessageCode, body |-> one] : one \in CheckedSingleSideUpdateLongMessage }
        \cup { [tag |-> TwoSideUpdateShortMessageCode, body |-> one] : one \in CheckedTwoSideUpdateShortMessage }
        \cup { [tag |-> TwoSideUpdateLongMessageCode, body |-> one] : one \in CheckedTwoSideUpdateLongMessage }
        \cup { [tag |-> TopTradeMessageCode, body |-> one] : one \in CheckedTopTradeMessage }
        \cup { [tag |-> SettlementMessageCode, body |-> one] : one \in CheckedSettlementMessage }
        \cup { [tag |-> EndOfDaySummaryMessageCode, body |-> one] : one \in CheckedEndOfDaySummaryMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }
        \cup { [tag |-> OpenInterestMessageCode, body |-> one] : one \in CheckedOpenInterestMessage }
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
      [ZeroMessage EXCEPT !.payload = [tag |-> FuturesInstrumentDefinitionMessageCode, body |-> ZeroFuturesInstrumentDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FuturesVarianceSymbolMappingMessageCode, body |-> ZeroFuturesVarianceSymbolMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PriceLimitsMessageCode, body |-> ZeroPriceLimitsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketSnapshotShortMessageCode, body |-> ZeroMarketSnapshotShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketSnapshotLongMessageCode, body |-> ZeroMarketSnapshotLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideUpdateShortMessageCode, body |-> ZeroSingleSideUpdateShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideUpdateLongMessageCode, body |-> ZeroSingleSideUpdateLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TwoSideUpdateShortMessageCode, body |-> ZeroTwoSideUpdateShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TwoSideUpdateLongMessageCode, body |-> ZeroTwoSideUpdateLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TopTradeMessageCode, body |-> ZeroTopTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SettlementMessageCode, body |-> ZeroSettlementMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfDaySummaryMessageCode, body |-> ZeroEndOfDaySummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> ZeroOpenInterestMessage]],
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

(* Every Future Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureLeg ==
    \A message \in CheckedFutureLeg :
        LET read == DecodeFutureLeg(EncodeFutureLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Instrument Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesInstrumentDefinitionMessage ==
    \A message \in CheckedFuturesInstrumentDefinitionMessage :
        LET read == DecodeFuturesInstrumentDefinitionMessage(EncodeFuturesInstrumentDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Variance Symbol Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesVarianceSymbolMappingMessage ==
    \A message \in CheckedFuturesVarianceSymbolMappingMessage :
        LET read == DecodeFuturesVarianceSymbolMappingMessage(EncodeFuturesVarianceSymbolMappingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Limits Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceLimitsMessage ==
    \A message \in CheckedPriceLimitsMessage :
        LET read == DecodePriceLimitsMessage(EncodePriceLimitsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Snapshot Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSnapshotShortMessage ==
    \A message \in CheckedMarketSnapshotShortMessage :
        LET read == DecodeMarketSnapshotShortMessage(EncodeMarketSnapshotShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Snapshot Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSnapshotLongMessage ==
    \A message \in CheckedMarketSnapshotLongMessage :
        LET read == DecodeMarketSnapshotLongMessage(EncodeMarketSnapshotLongMessage(message))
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

(* Every Top Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTopTradeMessage ==
    \A message \in CheckedTopTradeMessage :
        LET read == DecodeTopTradeMessage(EncodeTopTradeMessage(message))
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

(* Every Trading Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingStatusMessage ==
    \A message \in CheckedTradingStatusMessage :
        LET read == DecodeTradingStatusMessage(EncodeTradingStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open Interest Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenInterestMessage ==
    \A message \in CheckedOpenInterestMessage :
        LET read == DecodeOpenInterestMessage(EncodeOpenInterestMessage(message))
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

(* Future Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureLeg ==
    << [ value |-> [ legRatio  |-> Placed(1, 4),
                     legSymbol |-> Placed(5, 6) ],
         sent  |-> Placed(1, 10) ] >>

(* Future Leg writes every byte where the model places it, and reads it from there *)
LayoutFutureLeg ==
    \A at \in DOMAIN LaidFutureLeg :
        LET laid == LaidFutureLeg[at]
            read == DecodeFutureLeg(laid.sent)
        IN  /\ EncodeFutureLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Instrument Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesInstrumentDefinitionMessage ==
    << [ value |-> [ timeOffset     |-> Placed(1, 4),
                     symbol         |-> Placed(5, 6),
                     unitTimestamp  |-> Placed(11, 4),
                     reportSymbol   |-> Placed(15, 6),
                     futuresFlags   |-> Placed(21, 1),
                     expirationDate |-> Placed(22, 4),
                     contractSize   |-> Placed(26, 2),
                     listingState   |-> Placed(28, 1),
                     priceIncrement |-> Placed(29, 8),
                     legOffset      |-> Placed(38, 1),
                     reserved1      |-> Placed(39, 1),
                     contractDate   |-> Placed(40, 4),
                     futureLeg      |-> <<LaidFutureLeg[1].value, LaidFutureLeg[1].value>> ],
         sent  |-> Placed(1, 36) \o <<2>> \o Placed(38, 6) \o LaidFutureLeg[1].sent \o LaidFutureLeg[1].sent ] >>

(* Futures Instrument Definition Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesInstrumentDefinitionMessage ==
    \A at \in DOMAIN LaidFuturesInstrumentDefinitionMessage :
        LET laid == LaidFuturesInstrumentDefinitionMessage[at]
            read == DecodeFuturesInstrumentDefinitionMessage(laid.sent)
        IN  /\ EncodeFuturesInstrumentDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Variance Symbol Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesVarianceSymbolMappingMessage ==
    << [ value |-> [ timeOffset         |-> Placed(1, 4),
                     unitTimestamp      |-> Placed(5, 4),
                     feedSymbol         |-> Placed(9, 6),
                     futuresSymbol      |-> Placed(15, 12),
                     accruedDayVariance |-> Placed(27, 8),
                     numFinalReturns    |-> Placed(35, 2),
                     numElapsedReturns  |-> Placed(37, 2) ],
         sent  |-> Placed(1, 38) ] >>

(* Futures Variance Symbol Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesVarianceSymbolMappingMessage ==
    \A at \in DOMAIN LaidFuturesVarianceSymbolMappingMessage :
        LET laid == LaidFuturesVarianceSymbolMappingMessage[at]
            read == DecodeFuturesVarianceSymbolMappingMessage(laid.sent)
        IN  /\ EncodeFuturesVarianceSymbolMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Limits Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceLimitsMessage ==
    << [ value |-> [ timeOffset      |-> Placed(1, 4),
                     symbol          |-> Placed(5, 6),
                     upperPriceLimit |-> Placed(11, 8),
                     lowerPriceLimit |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Price Limits Message writes every byte where the model places it, and reads it from there *)
LayoutPriceLimitsMessage ==
    \A at \in DOMAIN LaidPriceLimitsMessage :
        LET laid == LaidPriceLimitsMessage[at]
            read == DecodePriceLimitsMessage(laid.sent)
        IN  /\ EncodePriceLimitsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Snapshot Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSnapshotShortMessage ==
    << [ value |-> [ timeOffset          |-> Placed(1, 4),
                     symbol              |-> Placed(5, 6),
                     unitTimestamp       |-> Placed(11, 4),
                     bidPriceShort       |-> Placed(15, 2),
                     bidQuantityShort    |-> Placed(17, 2),
                     askPriceShort       |-> Placed(19, 2),
                     askQuantityShort    |-> Placed(21, 2),
                     lastTradePriceShort |-> Placed(23, 2),
                     lastTradeSizeShort  |-> Placed(25, 2),
                     lastTradeCondition  |-> Placed(27, 1),
                     totalVolume         |-> Placed(28, 4),
                     tradingStatus       |-> Placed(32, 1),
                     reserved3           |-> Placed(33, 3) ],
         sent  |-> Placed(1, 35) ] >>

(* Market Snapshot Short Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSnapshotShortMessage ==
    \A at \in DOMAIN LaidMarketSnapshotShortMessage :
        LET laid == LaidMarketSnapshotShortMessage[at]
            read == DecodeMarketSnapshotShortMessage(laid.sent)
        IN  /\ EncodeMarketSnapshotShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Snapshot Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSnapshotLongMessage ==
    << [ value |-> [ timeOffset         |-> Placed(1, 4),
                     symbol             |-> Placed(5, 6),
                     unitTimestamp      |-> Placed(11, 4),
                     bidPriceLong       |-> Placed(15, 8),
                     bidQuantityLong    |-> Placed(23, 4),
                     askPriceLong       |-> Placed(27, 8),
                     askQuantityLong    |-> Placed(35, 4),
                     lastTradePriceLong |-> Placed(39, 8),
                     lastTradeSizeLong  |-> Placed(47, 4),
                     lastTradeCondition |-> Placed(51, 1),
                     totalVolume        |-> Placed(52, 4),
                     tradingStatus      |-> Placed(56, 1),
                     reserved3          |-> Placed(57, 3) ],
         sent  |-> Placed(1, 59) ] >>

(* Market Snapshot Long Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSnapshotLongMessage ==
    \A at \in DOMAIN LaidMarketSnapshotLongMessage :
        LET laid == LaidMarketSnapshotLongMessage[at]
            read == DecodeMarketSnapshotLongMessage(laid.sent)
        IN  /\ EncodeMarketSnapshotLongMessage(laid.value) = laid.sent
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

(* Top Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTopTradeMessage ==
    << [ value |-> [ timeOffset     |-> Placed(1, 4),
                     symbol         |-> Placed(5, 6),
                     quantityLong   |-> Placed(11, 4),
                     priceLong      |-> Placed(15, 8),
                     executionId    |-> Placed(23, 8),
                     totalVolume    |-> Placed(31, 4),
                     tradeCondition |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Top Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTopTradeMessage ==
    \A at \in DOMAIN LaidTopTradeMessage :
        LET laid == LaidTopTradeMessage[at]
            read == DecodeTopTradeMessage(laid.sent)
        IN  /\ EncodeTopTradeMessage(laid.value) = laid.sent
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

(* Open Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenInterestMessage ==
    << [ value |-> [ timeOffset   |-> Placed(1, 4),
                     symbol       |-> Placed(5, 6),
                     tradeDate    |-> Placed(11, 4),
                     openInterest |-> Placed(15, 4) ],
         sent  |-> Placed(1, 18) ] >>

(* Open Interest Message writes every byte where the model places it, and reads it from there *)
LayoutOpenInterestMessage ==
    \A at \in DOMAIN LaidOpenInterestMessage :
        LET laid == LaidOpenInterestMessage[at]
            read == DecodeOpenInterestMessage(laid.sent)
        IN  /\ EncodeOpenInterestMessage(laid.value) = laid.sent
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
       [ value |-> [ payload |-> [tag |-> FuturesInstrumentDefinitionMessageCode, body |-> LaidFuturesInstrumentDefinitionMessage[1].value] ],
         sent  |-> <<65, 187>> \o LaidFuturesInstrumentDefinitionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesVarianceSymbolMappingMessageCode, body |-> LaidFuturesVarianceSymbolMappingMessage[1].value] ],
         sent  |-> <<40, 250>> \o LaidFuturesVarianceSymbolMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PriceLimitsMessageCode, body |-> LaidPriceLimitsMessage[1].value] ],
         sent  |-> <<28, 190>> \o LaidPriceLimitsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketSnapshotShortMessageCode, body |-> LaidMarketSnapshotShortMessage[1].value] ],
         sent  |-> <<37, 178>> \o LaidMarketSnapshotShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketSnapshotLongMessageCode, body |-> LaidMarketSnapshotLongMessage[1].value] ],
         sent  |-> <<61, 179>> \o LaidMarketSnapshotLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideUpdateShortMessageCode, body |-> LaidSingleSideUpdateShortMessage[1].value] ],
         sent  |-> <<17, 180>> \o LaidSingleSideUpdateShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideUpdateLongMessageCode, body |-> LaidSingleSideUpdateLongMessage[1].value] ],
         sent  |-> <<25, 181>> \o LaidSingleSideUpdateLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TwoSideUpdateShortMessageCode, body |-> LaidTwoSideUpdateShortMessage[1].value] ],
         sent  |-> <<20, 182>> \o LaidTwoSideUpdateShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TwoSideUpdateLongMessageCode, body |-> LaidTwoSideUpdateLongMessage[1].value] ],
         sent  |-> <<36, 183>> \o LaidTwoSideUpdateLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TopTradeMessageCode, body |-> LaidTopTradeMessage[1].value] ],
         sent  |-> <<37, 184>> \o LaidTopTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SettlementMessageCode, body |-> LaidSettlementMessage[1].value] ],
         sent  |-> <<25, 185>> \o LaidSettlementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EndOfDaySummaryMessageCode, body |-> LaidEndOfDaySummaryMessage[1].value] ],
         sent  |-> <<65, 186>> \o LaidEndOfDaySummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value] ],
         sent  |-> <<18, 49>> \o LaidTradingStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OpenInterestMessageCode, body |-> LaidOpenInterestMessage[1].value] ],
         sent  |-> <<20, 211>> \o LaidOpenInterestMessage[1].sent ],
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

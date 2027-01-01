----------------- MODULE LmeSelect_RingDataSnapshot_v4_18 ------------------
(***************************************************************************)
(* The London Metal Exchange LMEsource RingData Refresh v4.18              *)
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
(* Sequence Reset Message: 4 bytes                                         *)
(***************************************************************************)

SequenceResetMessage ==
    [ newSeqNo : Sample(4) ]

EncodeSequenceResetMessage(message) ==
    message.newSeqNo

DecodeSequenceResetMessage(bytes) ==
    LET newSeqNo == ReadBytes(bytes, 4) IN IF ~newSeqNo.ok THEN Fail ELSE
    Ok([ newSeqNo |-> newSeqNo.value ], newSeqNo.rest)

ZeroSequenceResetMessage ==
    [ newSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceResetMessage ==
    { ZeroSequenceResetMessage }
        \cup { [ZeroSequenceResetMessage EXCEPT !.newSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Market State Product Message: 15 bytes                                  *)
(***************************************************************************)

MarketStateProductMessage ==
    [ tradingVenue : Sample(2),
      timeofEvent  : Sample(8),
      productCode  : Sample(2),
      tradingState : Sample(1),
      ringSession  : Sample(2) ]

EncodeMarketStateProductMessage(message) ==
    message.tradingVenue
        \o message.timeofEvent
        \o message.productCode
        \o message.tradingState
        \o message.ringSession

DecodeMarketStateProductMessage(bytes) ==
    LET tradingVenue == ReadBytes(bytes, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET timeofEvent == ReadBytes(tradingVenue.rest, 8) IN IF ~timeofEvent.ok THEN Fail ELSE
    LET productCode == ReadBytes(timeofEvent.rest, 2) IN IF ~productCode.ok THEN Fail ELSE
    LET tradingState == ReadBytes(productCode.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET ringSession == ReadBytes(tradingState.rest, 2) IN IF ~ringSession.ok THEN Fail ELSE
    Ok([ tradingVenue |-> tradingVenue.value,
         timeofEvent  |-> timeofEvent.value,
         productCode  |-> productCode.value,
         tradingState |-> tradingState.value,
         ringSession  |-> ringSession.value ], ringSession.rest)

ZeroMarketStateProductMessage ==
    [ tradingVenue |-> [i \in 1 .. 2 |-> 0],
      timeofEvent  |-> [i \in 1 .. 8 |-> 0],
      productCode  |-> [i \in 1 .. 2 |-> 0],
      tradingState |-> [i \in 1 .. 1 |-> 0],
      ringSession  |-> [i \in 1 .. 2 |-> 0] ]

(* Market State Product Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStateProductMessage ==
    { ZeroMarketStateProductMessage }
        \cup { [ZeroMarketStateProductMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroMarketStateProductMessage EXCEPT !.timeofEvent = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateProductMessage EXCEPT !.productCode = one] : one \in Sample(2) }
        \cup { [ZeroMarketStateProductMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateProductMessage EXCEPT !.ringSession = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Legs: 13 bytes                                                    *)
(***************************************************************************)

OrderLegs ==
    [ legBuySell : Sample(1),
      legPrice   : Sample(8),
      legVolume  : Sample(4) ]

EncodeOrderLegs(message) ==
    message.legBuySell
        \o message.legPrice
        \o message.legVolume

DecodeOrderLegs(bytes) ==
    LET legBuySell == ReadBytes(bytes, 1) IN IF ~legBuySell.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legBuySell.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legVolume == ReadBytes(legPrice.rest, 4) IN IF ~legVolume.ok THEN Fail ELSE
    Ok([ legBuySell |-> legBuySell.value,
         legPrice   |-> legPrice.value,
         legVolume  |-> legVolume.value ], legVolume.rest)

ZeroOrderLegs ==
    [ legBuySell |-> [i \in 1 .. 1 |-> 0],
      legPrice   |-> [i \in 1 .. 8 |-> 0],
      legVolume  |-> [i \in 1 .. 4 |-> 0] ]

(* Order Legs at zero, then each field in turn at the values it is checked at *)
CheckedOrderLegs ==
    { ZeroOrderLegs }
        \cup { [ZeroOrderLegs EXCEPT !.legBuySell = one] : one \in Sample(1) }
        \cup { [ZeroOrderLegs EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderLegs EXCEPT !.legVolume = one] : one \in Sample(4) }

(* A run of Order Legs, written one after another *)
RECURSIVE EncodeOrderLegsList(_)
EncodeOrderLegsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrderLegs(Head(messages)) \o EncodeOrderLegsList(Tail(messages))

(* As many Order Legs as the field that counts them says *)
RECURSIVE ReadOrderLegsList(_, _)
ReadOrderLegsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrderLegs(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrderLegsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Order Legs of each kind, for the lists that carry them *)
OneOrderLegs == { ZeroOrderLegs }

(***************************************************************************)
(* Market Data Order Message                                               *)
(***************************************************************************)

MarketDataOrderMessage ==
    [ timeofEvent          : Sample(8),
      tradableInstrumentId : Sample(8),
      tradingVenue         : Sample(2),
      ringSession          : Sample(2),
      cancellationReason   : Sample(2),
      productCode          : Sample(2),
      buySell              : Sample(1),
      price                : Sample(8),
      volume               : Sample(4),
      remainingRecords     : Sample(2),
      strategyLegCount     : Sample(4),
      orderLegs            : SampleLists(OneOrderLegs) ]

EncodeMarketDataOrderMessage(message) ==
    message.timeofEvent
        \o message.tradableInstrumentId
        \o message.tradingVenue
        \o message.ringSession
        \o message.cancellationReason
        \o message.productCode
        \o message.buySell
        \o message.price
        \o message.volume
        \o message.remainingRecords
        \o EncodeUIntLE(Len(message.orderLegs), 2)
        \o message.strategyLegCount
        \o EncodeOrderLegsList(message.orderLegs)

DecodeMarketDataOrderMessage(bytes) ==
    LET timeofEvent == ReadBytes(bytes, 8) IN IF ~timeofEvent.ok THEN Fail ELSE
    LET tradableInstrumentId == ReadBytes(timeofEvent.rest, 8) IN IF ~tradableInstrumentId.ok THEN Fail ELSE
    LET tradingVenue == ReadBytes(tradableInstrumentId.rest, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET ringSession == ReadBytes(tradingVenue.rest, 2) IN IF ~ringSession.ok THEN Fail ELSE
    LET cancellationReason == ReadBytes(ringSession.rest, 2) IN IF ~cancellationReason.ok THEN Fail ELSE
    LET productCode == ReadBytes(cancellationReason.rest, 2) IN IF ~productCode.ok THEN Fail ELSE
    LET buySell == ReadBytes(productCode.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET price == ReadBytes(buySell.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET remainingRecords == ReadBytes(volume.rest, 2) IN IF ~remainingRecords.ok THEN Fail ELSE
    LET recordCount == ReadUIntLE(remainingRecords.rest, 2) IN IF ~recordCount.ok THEN Fail ELSE
    LET strategyLegCount == ReadBytes(recordCount.rest, 4) IN IF ~strategyLegCount.ok THEN Fail ELSE
    LET orderLegs == ReadOrderLegsList(strategyLegCount.rest, recordCount.value) IN IF ~orderLegs.ok THEN Fail ELSE
    Ok([ timeofEvent          |-> timeofEvent.value,
         tradableInstrumentId |-> tradableInstrumentId.value,
         tradingVenue         |-> tradingVenue.value,
         ringSession          |-> ringSession.value,
         cancellationReason   |-> cancellationReason.value,
         productCode          |-> productCode.value,
         buySell              |-> buySell.value,
         price                |-> price.value,
         volume               |-> volume.value,
         remainingRecords     |-> remainingRecords.value,
         strategyLegCount     |-> strategyLegCount.value,
         orderLegs            |-> orderLegs.value ], orderLegs.rest)

ZeroMarketDataOrderMessage ==
    [ timeofEvent          |-> [i \in 1 .. 8 |-> 0],
      tradableInstrumentId |-> [i \in 1 .. 8 |-> 0],
      tradingVenue         |-> [i \in 1 .. 2 |-> 0],
      ringSession          |-> [i \in 1 .. 2 |-> 0],
      cancellationReason   |-> [i \in 1 .. 2 |-> 0],
      productCode          |-> [i \in 1 .. 2 |-> 0],
      buySell              |-> [i \in 1 .. 1 |-> 0],
      price                |-> [i \in 1 .. 8 |-> 0],
      volume               |-> [i \in 1 .. 4 |-> 0],
      remainingRecords     |-> [i \in 1 .. 2 |-> 0],
      strategyLegCount     |-> [i \in 1 .. 4 |-> 0],
      orderLegs            |-> << >> ]

(* Market Data Order Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataOrderMessage ==
    { ZeroMarketDataOrderMessage }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.timeofEvent = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.tradableInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.ringSession = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.cancellationReason = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.productCode = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.remainingRecords = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.strategyLegCount = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataOrderMessage EXCEPT !.orderLegs = one] : one \in SampleLists(OneOrderLegs) }

(***************************************************************************)
(* Indicative Trade Price Message: 29 bytes                                *)
(***************************************************************************)

IndicativeTradePriceMessage ==
    [ timeofEvent          : Sample(8),
      tradableInstrumentId : Sample(8),
      tradingVenue         : Sample(2),
      ringSession          : Sample(2),
      indicativePriceType  : Sample(1),
      indicativeTradePrice : Sample(8) ]

EncodeIndicativeTradePriceMessage(message) ==
    message.timeofEvent
        \o message.tradableInstrumentId
        \o message.tradingVenue
        \o message.ringSession
        \o message.indicativePriceType
        \o message.indicativeTradePrice

DecodeIndicativeTradePriceMessage(bytes) ==
    LET timeofEvent == ReadBytes(bytes, 8) IN IF ~timeofEvent.ok THEN Fail ELSE
    LET tradableInstrumentId == ReadBytes(timeofEvent.rest, 8) IN IF ~tradableInstrumentId.ok THEN Fail ELSE
    LET tradingVenue == ReadBytes(tradableInstrumentId.rest, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET ringSession == ReadBytes(tradingVenue.rest, 2) IN IF ~ringSession.ok THEN Fail ELSE
    LET indicativePriceType == ReadBytes(ringSession.rest, 1) IN IF ~indicativePriceType.ok THEN Fail ELSE
    LET indicativeTradePrice == ReadBytes(indicativePriceType.rest, 8) IN IF ~indicativeTradePrice.ok THEN Fail ELSE
    Ok([ timeofEvent          |-> timeofEvent.value,
         tradableInstrumentId |-> tradableInstrumentId.value,
         tradingVenue         |-> tradingVenue.value,
         ringSession          |-> ringSession.value,
         indicativePriceType  |-> indicativePriceType.value,
         indicativeTradePrice |-> indicativeTradePrice.value ], indicativeTradePrice.rest)

ZeroIndicativeTradePriceMessage ==
    [ timeofEvent          |-> [i \in 1 .. 8 |-> 0],
      tradableInstrumentId |-> [i \in 1 .. 8 |-> 0],
      tradingVenue         |-> [i \in 1 .. 2 |-> 0],
      ringSession          |-> [i \in 1 .. 2 |-> 0],
      indicativePriceType  |-> [i \in 1 .. 1 |-> 0],
      indicativeTradePrice |-> [i \in 1 .. 8 |-> 0] ]

(* Indicative Trade Price Message at zero, then each field in turn at the values it is checked at *)
CheckedIndicativeTradePriceMessage ==
    { ZeroIndicativeTradePriceMessage }
        \cup { [ZeroIndicativeTradePriceMessage EXCEPT !.timeofEvent = one] : one \in Sample(8) }
        \cup { [ZeroIndicativeTradePriceMessage EXCEPT !.tradableInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroIndicativeTradePriceMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroIndicativeTradePriceMessage EXCEPT !.ringSession = one] : one \in Sample(2) }
        \cup { [ZeroIndicativeTradePriceMessage EXCEPT !.indicativePriceType = one] : one \in Sample(1) }
        \cup { [ZeroIndicativeTradePriceMessage EXCEPT !.indicativeTradePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Legs: 21 bytes                                                    *)
(***************************************************************************)

TradeLegs ==
    [ legPrice                 : Sample(8),
      legVolume                : Sample(4),
      legMatchId               : Sample(8),
      legTradeAtReferencePrice : Sample(1) ]

EncodeTradeLegs(message) ==
    message.legPrice
        \o message.legVolume
        \o message.legMatchId
        \o message.legTradeAtReferencePrice

DecodeTradeLegs(bytes) ==
    LET legPrice == ReadBytes(bytes, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legVolume == ReadBytes(legPrice.rest, 4) IN IF ~legVolume.ok THEN Fail ELSE
    LET legMatchId == ReadBytes(legVolume.rest, 8) IN IF ~legMatchId.ok THEN Fail ELSE
    LET legTradeAtReferencePrice == ReadBytes(legMatchId.rest, 1) IN IF ~legTradeAtReferencePrice.ok THEN Fail ELSE
    Ok([ legPrice                 |-> legPrice.value,
         legVolume                |-> legVolume.value,
         legMatchId               |-> legMatchId.value,
         legTradeAtReferencePrice |-> legTradeAtReferencePrice.value ], legTradeAtReferencePrice.rest)

ZeroTradeLegs ==
    [ legPrice                 |-> [i \in 1 .. 8 |-> 0],
      legVolume                |-> [i \in 1 .. 4 |-> 0],
      legMatchId               |-> [i \in 1 .. 8 |-> 0],
      legTradeAtReferencePrice |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Legs at zero, then each field in turn at the values it is checked at *)
CheckedTradeLegs ==
    { ZeroTradeLegs }
        \cup { [ZeroTradeLegs EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeLegs EXCEPT !.legVolume = one] : one \in Sample(4) }
        \cup { [ZeroTradeLegs EXCEPT !.legMatchId = one] : one \in Sample(8) }
        \cup { [ZeroTradeLegs EXCEPT !.legTradeAtReferencePrice = one] : one \in Sample(1) }

(* A run of Trade Legs, written one after another *)
RECURSIVE EncodeTradeLegsList(_)
EncodeTradeLegsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeLegs(Head(messages)) \o EncodeTradeLegsList(Tail(messages))

(* As many Trade Legs as the field that counts them says *)
RECURSIVE ReadTradeLegsList(_, _)
ReadTradeLegsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeLegs(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeLegsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Legs of each kind, for the lists that carry them *)
OneTradeLegs == { ZeroTradeLegs }

(***************************************************************************)
(* Market Data Trade Message                                               *)
(***************************************************************************)

MarketDataTradeMessage ==
    [ timeofEvent               : Sample(8),
      tradableInstrumentId      : Sample(8),
      tradingVenue              : Sample(2),
      matchedTime               : Sample(8),
      ringSession               : Sample(2),
      tradeCancelFlag           : Sample(1),
      price                     : Sample(8),
      volume                    : Sample(4),
      matchId                   : Sample(8),
      tradeAtReferencePriceType : Sample(1),
      subTypeOfTrade            : Sample(1),
      remainingRecords          : Sample(2),
      strategyLegCount          : Sample(4),
      tradeLegs                 : SampleLists(OneTradeLegs) ]

EncodeMarketDataTradeMessage(message) ==
    message.timeofEvent
        \o message.tradableInstrumentId
        \o message.tradingVenue
        \o message.matchedTime
        \o message.ringSession
        \o message.tradeCancelFlag
        \o message.price
        \o message.volume
        \o message.matchId
        \o message.tradeAtReferencePriceType
        \o message.subTypeOfTrade
        \o message.remainingRecords
        \o EncodeUIntLE(Len(message.tradeLegs), 2)
        \o message.strategyLegCount
        \o EncodeTradeLegsList(message.tradeLegs)

DecodeMarketDataTradeMessage(bytes) ==
    LET timeofEvent == ReadBytes(bytes, 8) IN IF ~timeofEvent.ok THEN Fail ELSE
    LET tradableInstrumentId == ReadBytes(timeofEvent.rest, 8) IN IF ~tradableInstrumentId.ok THEN Fail ELSE
    LET tradingVenue == ReadBytes(tradableInstrumentId.rest, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET matchedTime == ReadBytes(tradingVenue.rest, 8) IN IF ~matchedTime.ok THEN Fail ELSE
    LET ringSession == ReadBytes(matchedTime.rest, 2) IN IF ~ringSession.ok THEN Fail ELSE
    LET tradeCancelFlag == ReadBytes(ringSession.rest, 1) IN IF ~tradeCancelFlag.ok THEN Fail ELSE
    LET price == ReadBytes(tradeCancelFlag.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET matchId == ReadBytes(volume.rest, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET tradeAtReferencePriceType == ReadBytes(matchId.rest, 1) IN IF ~tradeAtReferencePriceType.ok THEN Fail ELSE
    LET subTypeOfTrade == ReadBytes(tradeAtReferencePriceType.rest, 1) IN IF ~subTypeOfTrade.ok THEN Fail ELSE
    LET remainingRecords == ReadBytes(subTypeOfTrade.rest, 2) IN IF ~remainingRecords.ok THEN Fail ELSE
    LET recordCount == ReadUIntLE(remainingRecords.rest, 2) IN IF ~recordCount.ok THEN Fail ELSE
    LET strategyLegCount == ReadBytes(recordCount.rest, 4) IN IF ~strategyLegCount.ok THEN Fail ELSE
    LET tradeLegs == ReadTradeLegsList(strategyLegCount.rest, recordCount.value) IN IF ~tradeLegs.ok THEN Fail ELSE
    Ok([ timeofEvent               |-> timeofEvent.value,
         tradableInstrumentId      |-> tradableInstrumentId.value,
         tradingVenue              |-> tradingVenue.value,
         matchedTime               |-> matchedTime.value,
         ringSession               |-> ringSession.value,
         tradeCancelFlag           |-> tradeCancelFlag.value,
         price                     |-> price.value,
         volume                    |-> volume.value,
         matchId                   |-> matchId.value,
         tradeAtReferencePriceType |-> tradeAtReferencePriceType.value,
         subTypeOfTrade            |-> subTypeOfTrade.value,
         remainingRecords          |-> remainingRecords.value,
         strategyLegCount          |-> strategyLegCount.value,
         tradeLegs                 |-> tradeLegs.value ], tradeLegs.rest)

ZeroMarketDataTradeMessage ==
    [ timeofEvent               |-> [i \in 1 .. 8 |-> 0],
      tradableInstrumentId      |-> [i \in 1 .. 8 |-> 0],
      tradingVenue              |-> [i \in 1 .. 2 |-> 0],
      matchedTime               |-> [i \in 1 .. 8 |-> 0],
      ringSession               |-> [i \in 1 .. 2 |-> 0],
      tradeCancelFlag           |-> [i \in 1 .. 1 |-> 0],
      price                     |-> [i \in 1 .. 8 |-> 0],
      volume                    |-> [i \in 1 .. 4 |-> 0],
      matchId                   |-> [i \in 1 .. 8 |-> 0],
      tradeAtReferencePriceType |-> [i \in 1 .. 1 |-> 0],
      subTypeOfTrade            |-> [i \in 1 .. 1 |-> 0],
      remainingRecords          |-> [i \in 1 .. 2 |-> 0],
      strategyLegCount          |-> [i \in 1 .. 4 |-> 0],
      tradeLegs                 |-> << >> ]

(* Market Data Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataTradeMessage ==
    { ZeroMarketDataTradeMessage }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.timeofEvent = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.tradableInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.matchedTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.ringSession = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.tradeCancelFlag = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.tradeAtReferencePriceType = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.subTypeOfTrade = one] : one \in Sample(1) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.remainingRecords = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.strategyLegCount = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataTradeMessage EXCEPT !.tradeLegs = one] : one \in SampleLists(OneTradeLegs) }

(***************************************************************************)
(* Refresh Complete Message: 4 bytes                                       *)
(***************************************************************************)

RefreshCompleteMessage ==
    [ lastSeqNum : Sample(4) ]

EncodeRefreshCompleteMessage(message) ==
    message.lastSeqNum

DecodeRefreshCompleteMessage(bytes) ==
    LET lastSeqNum == ReadBytes(bytes, 4) IN IF ~lastSeqNum.ok THEN Fail ELSE
    Ok([ lastSeqNum |-> lastSeqNum.value ], lastSeqNum.rest)

ZeroRefreshCompleteMessage ==
    [ lastSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Refresh Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedRefreshCompleteMessage ==
    { ZeroRefreshCompleteMessage }
        \cup { [ZeroRefreshCompleteMessage EXCEPT !.lastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Msg Type                                           *)
(***************************************************************************)

SequenceResetMessageCode == 100  \* 0x64
MarketStateProductMessageCode == 310  \* 0x136
MarketDataOrderMessageCode == 328  \* 0x148
IndicativeTradePriceMessageCode == 340  \* 0x154
MarketDataTradeMessageCode == 341  \* 0x155
RefreshCompleteMessageCode == 203  \* 0xcb

Payload ==
    [ tag : {SequenceResetMessageCode}, body : SequenceResetMessage ]
        \cup [ tag : {MarketStateProductMessageCode}, body : MarketStateProductMessage ]
        \cup [ tag : {MarketDataOrderMessageCode}, body : MarketDataOrderMessage ]
        \cup [ tag : {IndicativeTradePriceMessageCode}, body : IndicativeTradePriceMessage ]
        \cup [ tag : {MarketDataTradeMessageCode}, body : MarketDataTradeMessage ]
        \cup [ tag : {RefreshCompleteMessageCode}, body : RefreshCompleteMessage ]

EncodePayload(message) ==
    CASE message.tag = SequenceResetMessageCode -> EncodeSequenceResetMessage(message.body)
      [] message.tag = MarketStateProductMessageCode -> EncodeMarketStateProductMessage(message.body)
      [] message.tag = MarketDataOrderMessageCode -> EncodeMarketDataOrderMessage(message.body)
      [] message.tag = IndicativeTradePriceMessageCode -> EncodeIndicativeTradePriceMessage(message.body)
      [] message.tag = MarketDataTradeMessageCode -> EncodeMarketDataTradeMessage(message.body)
      [] message.tag = RefreshCompleteMessageCode -> EncodeRefreshCompleteMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceResetMessageCode -> DecodeSequenceResetMessage(bytes)
              [] tag = MarketStateProductMessageCode -> DecodeMarketStateProductMessage(bytes)
              [] tag = MarketDataOrderMessageCode -> DecodeMarketDataOrderMessage(bytes)
              [] tag = IndicativeTradePriceMessageCode -> DecodeIndicativeTradePriceMessage(bytes)
              [] tag = MarketDataTradeMessageCode -> DecodeMarketDataTradeMessage(bytes)
              [] tag = RefreshCompleteMessageCode -> DecodeRefreshCompleteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SequenceResetMessageCode, body |-> one] : one \in CheckedSequenceResetMessage }
        \cup { [tag |-> MarketStateProductMessageCode, body |-> one] : one \in CheckedMarketStateProductMessage }
        \cup { [tag |-> MarketDataOrderMessageCode, body |-> one] : one \in CheckedMarketDataOrderMessage }
        \cup { [tag |-> IndicativeTradePriceMessageCode, body |-> one] : one \in CheckedIndicativeTradePriceMessage }
        \cup { [tag |-> MarketDataTradeMessageCode, body |-> one] : one \in CheckedMarketDataTradeMessage }
        \cup { [tag |-> RefreshCompleteMessageCode, body |-> one] : one \in CheckedRefreshCompleteMessage }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ msgSize : 0 .. 255,
      payload : Payload ]

EncodeMessage(message) ==
    EncodeUIntLE(message.msgSize, 2)
        \o EncodeUIntLE(message.payload.tag, 2)
        \o EncodePayload(message.payload)

DecodeMessage(bytes) ==
    LET msgSize == ReadUIntLE(bytes, 2) IN IF ~msgSize.ok THEN Fail ELSE
    LET msgType == ReadUIntLE(msgSize.rest, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET payload == DecodePayload(msgType.value, msgType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ msgSize |-> msgSize.value,
         payload |-> payload.value ], payload.rest)

ZeroMessage ==
    [ msgSize |-> 0,
      payload |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.msgSize = one] : one \in {0, 1, 255} }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketStateProductMessageCode, body |-> ZeroMarketStateProductMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataOrderMessageCode, body |-> ZeroMarketDataOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IndicativeTradePriceMessageCode, body |-> ZeroIndicativeTradePriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketDataTradeMessageCode, body |-> ZeroMarketDataTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshCompleteMessageCode, body |-> ZeroRefreshCompleteMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ pktSize  : Sample(2),
      filler   : Sample(1),
      seqNum   : Sample(4),
      sendTime : Sample(8),
      message  : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.pktSize
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.filler
        \o message.seqNum
        \o message.sendTime
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET pktSize == ReadBytes(bytes, 2) IN IF ~pktSize.ok THEN Fail ELSE
    LET msgCount == ReadUIntBE(pktSize.rest, 1) IN IF ~msgCount.ok THEN Fail ELSE
    LET filler == ReadBytes(msgCount.rest, 1) IN IF ~filler.ok THEN Fail ELSE
    LET seqNum == ReadBytes(filler.rest, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET sendTime == ReadBytes(seqNum.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET message == ReadMessageList(sendTime.rest, msgCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ pktSize  |-> pktSize.value,
         filler   |-> filler.value,
         seqNum   |-> seqNum.value,
         sendTime |-> sendTime.value,
         message  |-> message.value ], message.rest)

ZeroPacket ==
    [ pktSize  |-> [i \in 1 .. 2 |-> 0],
      filler   |-> [i \in 1 .. 1 |-> 0],
      seqNum   |-> [i \in 1 .. 4 |-> 0],
      sendTime |-> [i \in 1 .. 8 |-> 0],
      message  |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.pktSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.filler = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sendTime = one] : one \in Sample(8) }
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

(* Every Sequence Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceResetMessage ==
    \A message \in CheckedSequenceResetMessage :
        LET read == DecodeSequenceResetMessage(EncodeSequenceResetMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market State Product Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStateProductMessage ==
    \A message \in CheckedMarketStateProductMessage :
        LET read == DecodeMarketStateProductMessage(EncodeMarketStateProductMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Legs decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderLegs ==
    \A message \in CheckedOrderLegs :
        LET read == DecodeOrderLegs(EncodeOrderLegs(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataOrderMessage ==
    \A message \in CheckedMarketDataOrderMessage :
        LET read == DecodeMarketDataOrderMessage(EncodeMarketDataOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indicative Trade Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicativeTradePriceMessage ==
    \A message \in CheckedIndicativeTradePriceMessage :
        LET read == DecodeIndicativeTradePriceMessage(EncodeIndicativeTradePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Legs decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeLegs ==
    \A message \in CheckedTradeLegs :
        LET read == DecodeTradeLegs(EncodeTradeLegs(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Data Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataTradeMessage ==
    \A message \in CheckedMarketDataTradeMessage :
        LET read == DecodeMarketDataTradeMessage(EncodeMarketDataTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshCompleteMessage ==
    \A message \in CheckedRefreshCompleteMessage :
        LET read == DecodeRefreshCompleteMessage(EncodeRefreshCompleteMessage(message))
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

(* A Payload is selected by the Msg Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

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

(* Sequence Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceResetMessage ==
    << [ value |-> [ newSeqNo |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Sequence Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceResetMessage ==
    \A at \in DOMAIN LaidSequenceResetMessage :
        LET laid == LaidSequenceResetMessage[at]
            read == DecodeSequenceResetMessage(laid.sent)
        IN  /\ EncodeSequenceResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market State Product Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStateProductMessage ==
    << [ value |-> [ tradingVenue |-> Placed(1, 2),
                     timeofEvent  |-> Placed(3, 8),
                     productCode  |-> Placed(11, 2),
                     tradingState |-> Placed(13, 1),
                     ringSession  |-> Placed(14, 2) ],
         sent  |-> Placed(1, 15) ] >>

(* Market State Product Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStateProductMessage ==
    \A at \in DOMAIN LaidMarketStateProductMessage :
        LET laid == LaidMarketStateProductMessage[at]
            read == DecodeMarketStateProductMessage(laid.sent)
        IN  /\ EncodeMarketStateProductMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Legs laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderLegs ==
    << [ value |-> [ legBuySell |-> Placed(1, 1),
                     legPrice   |-> Placed(2, 8),
                     legVolume  |-> Placed(10, 4) ],
         sent  |-> Placed(1, 13) ] >>

(* Order Legs writes every byte where the model places it, and reads it from there *)
LayoutOrderLegs ==
    \A at \in DOMAIN LaidOrderLegs :
        LET laid == LaidOrderLegs[at]
            read == DecodeOrderLegs(laid.sent)
        IN  /\ EncodeOrderLegs(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataOrderMessage ==
    << [ value |-> [ timeofEvent          |-> Placed(1, 8),
                     tradableInstrumentId |-> Placed(9, 8),
                     tradingVenue         |-> Placed(17, 2),
                     ringSession          |-> Placed(19, 2),
                     cancellationReason   |-> Placed(21, 2),
                     productCode          |-> Placed(23, 2),
                     buySell              |-> Placed(25, 1),
                     price                |-> Placed(26, 8),
                     volume               |-> Placed(34, 4),
                     remainingRecords     |-> Placed(38, 2),
                     strategyLegCount     |-> Placed(42, 4),
                     orderLegs            |-> <<LaidOrderLegs[1].value, LaidOrderLegs[1].value>> ],
         sent  |-> Placed(1, 39) \o <<2, 0>> \o Placed(42, 4) \o LaidOrderLegs[1].sent \o LaidOrderLegs[1].sent ] >>

(* Market Data Order Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataOrderMessage ==
    \A at \in DOMAIN LaidMarketDataOrderMessage :
        LET laid == LaidMarketDataOrderMessage[at]
            read == DecodeMarketDataOrderMessage(laid.sent)
        IN  /\ EncodeMarketDataOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indicative Trade Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicativeTradePriceMessage ==
    << [ value |-> [ timeofEvent          |-> Placed(1, 8),
                     tradableInstrumentId |-> Placed(9, 8),
                     tradingVenue         |-> Placed(17, 2),
                     ringSession          |-> Placed(19, 2),
                     indicativePriceType  |-> Placed(21, 1),
                     indicativeTradePrice |-> Placed(22, 8) ],
         sent  |-> Placed(1, 29) ] >>

(* Indicative Trade Price Message writes every byte where the model places it, and reads it from there *)
LayoutIndicativeTradePriceMessage ==
    \A at \in DOMAIN LaidIndicativeTradePriceMessage :
        LET laid == LaidIndicativeTradePriceMessage[at]
            read == DecodeIndicativeTradePriceMessage(laid.sent)
        IN  /\ EncodeIndicativeTradePriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Legs laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeLegs ==
    << [ value |-> [ legPrice                 |-> Placed(1, 8),
                     legVolume                |-> Placed(9, 4),
                     legMatchId               |-> Placed(13, 8),
                     legTradeAtReferencePrice |-> Placed(21, 1) ],
         sent  |-> Placed(1, 21) ] >>

(* Trade Legs writes every byte where the model places it, and reads it from there *)
LayoutTradeLegs ==
    \A at \in DOMAIN LaidTradeLegs :
        LET laid == LaidTradeLegs[at]
            read == DecodeTradeLegs(laid.sent)
        IN  /\ EncodeTradeLegs(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Data Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataTradeMessage ==
    << [ value |-> [ timeofEvent               |-> Placed(1, 8),
                     tradableInstrumentId      |-> Placed(9, 8),
                     tradingVenue              |-> Placed(17, 2),
                     matchedTime               |-> Placed(19, 8),
                     ringSession               |-> Placed(27, 2),
                     tradeCancelFlag           |-> Placed(29, 1),
                     price                     |-> Placed(30, 8),
                     volume                    |-> Placed(38, 4),
                     matchId                   |-> Placed(42, 8),
                     tradeAtReferencePriceType |-> Placed(50, 1),
                     subTypeOfTrade            |-> Placed(51, 1),
                     remainingRecords          |-> Placed(52, 2),
                     strategyLegCount          |-> Placed(56, 4),
                     tradeLegs                 |-> <<LaidTradeLegs[1].value, LaidTradeLegs[1].value>> ],
         sent  |-> Placed(1, 53) \o <<2, 0>> \o Placed(56, 4) \o LaidTradeLegs[1].sent \o LaidTradeLegs[1].sent ] >>

(* Market Data Trade Message writes every byte where the model places it, and reads it from there *)
LayoutMarketDataTradeMessage ==
    \A at \in DOMAIN LaidMarketDataTradeMessage :
        LET laid == LaidMarketDataTradeMessage[at]
            read == DecodeMarketDataTradeMessage(laid.sent)
        IN  /\ EncodeMarketDataTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshCompleteMessage ==
    << [ value |-> [ lastSeqNum |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Refresh Complete Message writes every byte where the model places it, and reads it from there *)
LayoutRefreshCompleteMessage ==
    \A at \in DOMAIN LaidRefreshCompleteMessage :
        LET laid == LaidRefreshCompleteMessage[at]
            read == DecodeRefreshCompleteMessage(laid.sent)
        IN  /\ EncodeRefreshCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ msgSize |-> 513,
              payload |-> [tag |-> SequenceResetMessageCode, body |-> LaidSequenceResetMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<1, 2, 100, 0>> \o LaidSequenceResetMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketStateProductMessageCode, body |-> LaidMarketStateProductMessage[1].value]],
         sent  |-> <<1, 2, 54, 1>> \o LaidMarketStateProductMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataOrderMessageCode, body |-> LaidMarketDataOrderMessage[1].value]],
         sent  |-> <<1, 2, 72, 1>> \o LaidMarketDataOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IndicativeTradePriceMessageCode, body |-> LaidIndicativeTradePriceMessage[1].value]],
         sent  |-> <<1, 2, 84, 1>> \o LaidIndicativeTradePriceMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketDataTradeMessageCode, body |-> LaidMarketDataTradeMessage[1].value]],
         sent  |-> <<1, 2, 85, 1>> \o LaidMarketDataTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RefreshCompleteMessageCode, body |-> LaidRefreshCompleteMessage[1].value]],
         sent  |-> <<1, 2, 203, 0>> \o LaidRefreshCompleteMessage[1].sent ] >>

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
    << [ value |-> [ pktSize  |-> Placed(1, 2),
                     filler   |-> Placed(4, 1),
                     seqNum   |-> Placed(5, 4),
                     sendTime |-> Placed(9, 8),
                     message  |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o Placed(4, 13) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

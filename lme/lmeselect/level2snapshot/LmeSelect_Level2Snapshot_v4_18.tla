------------------ MODULE LmeSelect_Level2Snapshot_v4_18 -------------------
(***************************************************************************)
(* The London Metal Exchange LMEsource Level2 Refresh v4.18                *)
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
(* Market State Contract Message: 42 bytes                                 *)
(***************************************************************************)

MarketStateContractMessage ==
    [ tradingVenue          : Sample(2),
      timeOfEvent           : Sample(8),
      contractCode          : Sample(12),
      tradingState          : Sample(1),
      startTime             : Sample(8),
      endTime               : Sample(8),
      tradingStateCondition : Sample(1),
      fillerString2         : Sample(2) ]

EncodeMarketStateContractMessage(message) ==
    message.tradingVenue
        \o message.timeOfEvent
        \o message.contractCode
        \o message.tradingState
        \o message.startTime
        \o message.endTime
        \o message.tradingStateCondition
        \o message.fillerString2

DecodeMarketStateContractMessage(bytes) ==
    LET tradingVenue == ReadBytes(bytes, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET timeOfEvent == ReadBytes(tradingVenue.rest, 8) IN IF ~timeOfEvent.ok THEN Fail ELSE
    LET contractCode == ReadBytes(timeOfEvent.rest, 12) IN IF ~contractCode.ok THEN Fail ELSE
    LET tradingState == ReadBytes(contractCode.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET startTime == ReadBytes(tradingState.rest, 8) IN IF ~startTime.ok THEN Fail ELSE
    LET endTime == ReadBytes(startTime.rest, 8) IN IF ~endTime.ok THEN Fail ELSE
    LET tradingStateCondition == ReadBytes(endTime.rest, 1) IN IF ~tradingStateCondition.ok THEN Fail ELSE
    LET fillerString2 == ReadBytes(tradingStateCondition.rest, 2) IN IF ~fillerString2.ok THEN Fail ELSE
    Ok([ tradingVenue          |-> tradingVenue.value,
         timeOfEvent           |-> timeOfEvent.value,
         contractCode          |-> contractCode.value,
         tradingState          |-> tradingState.value,
         startTime             |-> startTime.value,
         endTime               |-> endTime.value,
         tradingStateCondition |-> tradingStateCondition.value,
         fillerString2         |-> fillerString2.value ], fillerString2.rest)

ZeroMarketStateContractMessage ==
    [ tradingVenue          |-> [i \in 1 .. 2 |-> 0],
      timeOfEvent           |-> [i \in 1 .. 8 |-> 0],
      contractCode          |-> [i \in 1 .. 12 |-> 0],
      tradingState          |-> [i \in 1 .. 1 |-> 0],
      startTime             |-> [i \in 1 .. 8 |-> 0],
      endTime               |-> [i \in 1 .. 8 |-> 0],
      tradingStateCondition |-> [i \in 1 .. 1 |-> 0],
      fillerString2         |-> [i \in 1 .. 2 |-> 0] ]

(* Market State Contract Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStateContractMessage ==
    { ZeroMarketStateContractMessage }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.timeOfEvent = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.contractCode = one] : one \in Sample(12) }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.startTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.endTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.tradingStateCondition = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateContractMessage EXCEPT !.fillerString2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Market State Instrument Message: 40 bytes                               *)
(***************************************************************************)

MarketStateInstrumentMessage ==
    [ tradingVenue          : Sample(2),
      timeOfEvent           : Sample(8),
      tradableInstrumentId  : Sample(8),
      timetableControlType  : Sample(1),
      tradingState          : Sample(1),
      startTime             : Sample(8),
      endTime               : Sample(8),
      tradingStateCondition : Sample(1),
      fillerString3         : Sample(3) ]

EncodeMarketStateInstrumentMessage(message) ==
    message.tradingVenue
        \o message.timeOfEvent
        \o message.tradableInstrumentId
        \o message.timetableControlType
        \o message.tradingState
        \o message.startTime
        \o message.endTime
        \o message.tradingStateCondition
        \o message.fillerString3

DecodeMarketStateInstrumentMessage(bytes) ==
    LET tradingVenue == ReadBytes(bytes, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET timeOfEvent == ReadBytes(tradingVenue.rest, 8) IN IF ~timeOfEvent.ok THEN Fail ELSE
    LET tradableInstrumentId == ReadBytes(timeOfEvent.rest, 8) IN IF ~tradableInstrumentId.ok THEN Fail ELSE
    LET timetableControlType == ReadBytes(tradableInstrumentId.rest, 1) IN IF ~timetableControlType.ok THEN Fail ELSE
    LET tradingState == ReadBytes(timetableControlType.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET startTime == ReadBytes(tradingState.rest, 8) IN IF ~startTime.ok THEN Fail ELSE
    LET endTime == ReadBytes(startTime.rest, 8) IN IF ~endTime.ok THEN Fail ELSE
    LET tradingStateCondition == ReadBytes(endTime.rest, 1) IN IF ~tradingStateCondition.ok THEN Fail ELSE
    LET fillerString3 == ReadBytes(tradingStateCondition.rest, 3) IN IF ~fillerString3.ok THEN Fail ELSE
    Ok([ tradingVenue          |-> tradingVenue.value,
         timeOfEvent           |-> timeOfEvent.value,
         tradableInstrumentId  |-> tradableInstrumentId.value,
         timetableControlType  |-> timetableControlType.value,
         tradingState          |-> tradingState.value,
         startTime             |-> startTime.value,
         endTime               |-> endTime.value,
         tradingStateCondition |-> tradingStateCondition.value,
         fillerString3         |-> fillerString3.value ], fillerString3.rest)

ZeroMarketStateInstrumentMessage ==
    [ tradingVenue          |-> [i \in 1 .. 2 |-> 0],
      timeOfEvent           |-> [i \in 1 .. 8 |-> 0],
      tradableInstrumentId  |-> [i \in 1 .. 8 |-> 0],
      timetableControlType  |-> [i \in 1 .. 1 |-> 0],
      tradingState          |-> [i \in 1 .. 1 |-> 0],
      startTime             |-> [i \in 1 .. 8 |-> 0],
      endTime               |-> [i \in 1 .. 8 |-> 0],
      tradingStateCondition |-> [i \in 1 .. 1 |-> 0],
      fillerString3         |-> [i \in 1 .. 3 |-> 0] ]

(* Market State Instrument Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStateInstrumentMessage ==
    { ZeroMarketStateInstrumentMessage }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.timeOfEvent = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.tradableInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.timetableControlType = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.startTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.endTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.tradingStateCondition = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateInstrumentMessage EXCEPT !.fillerString3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Indicative Opening Price Message: 40 bytes                              *)
(***************************************************************************)

IndicativeOpeningPriceMessage ==
    [ tradingVenue              : Sample(2),
      timeOfEvent               : Sample(8),
      tradableInstrumentId      : Sample(8),
      indicativeOpeningPrice    : Sample(8),
      indicativeOpeningVolume   : Sample(4),
      indicativeOpeningMidPrice : Sample(8),
      fillerString2             : Sample(2) ]

EncodeIndicativeOpeningPriceMessage(message) ==
    message.tradingVenue
        \o message.timeOfEvent
        \o message.tradableInstrumentId
        \o message.indicativeOpeningPrice
        \o message.indicativeOpeningVolume
        \o message.indicativeOpeningMidPrice
        \o message.fillerString2

DecodeIndicativeOpeningPriceMessage(bytes) ==
    LET tradingVenue == ReadBytes(bytes, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET timeOfEvent == ReadBytes(tradingVenue.rest, 8) IN IF ~timeOfEvent.ok THEN Fail ELSE
    LET tradableInstrumentId == ReadBytes(timeOfEvent.rest, 8) IN IF ~tradableInstrumentId.ok THEN Fail ELSE
    LET indicativeOpeningPrice == ReadBytes(tradableInstrumentId.rest, 8) IN IF ~indicativeOpeningPrice.ok THEN Fail ELSE
    LET indicativeOpeningVolume == ReadBytes(indicativeOpeningPrice.rest, 4) IN IF ~indicativeOpeningVolume.ok THEN Fail ELSE
    LET indicativeOpeningMidPrice == ReadBytes(indicativeOpeningVolume.rest, 8) IN IF ~indicativeOpeningMidPrice.ok THEN Fail ELSE
    LET fillerString2 == ReadBytes(indicativeOpeningMidPrice.rest, 2) IN IF ~fillerString2.ok THEN Fail ELSE
    Ok([ tradingVenue              |-> tradingVenue.value,
         timeOfEvent               |-> timeOfEvent.value,
         tradableInstrumentId      |-> tradableInstrumentId.value,
         indicativeOpeningPrice    |-> indicativeOpeningPrice.value,
         indicativeOpeningVolume   |-> indicativeOpeningVolume.value,
         indicativeOpeningMidPrice |-> indicativeOpeningMidPrice.value,
         fillerString2             |-> fillerString2.value ], fillerString2.rest)

ZeroIndicativeOpeningPriceMessage ==
    [ tradingVenue              |-> [i \in 1 .. 2 |-> 0],
      timeOfEvent               |-> [i \in 1 .. 8 |-> 0],
      tradableInstrumentId      |-> [i \in 1 .. 8 |-> 0],
      indicativeOpeningPrice    |-> [i \in 1 .. 8 |-> 0],
      indicativeOpeningVolume   |-> [i \in 1 .. 4 |-> 0],
      indicativeOpeningMidPrice |-> [i \in 1 .. 8 |-> 0],
      fillerString2             |-> [i \in 1 .. 2 |-> 0] ]

(* Indicative Opening Price Message at zero, then each field in turn at the values it is checked at *)
CheckedIndicativeOpeningPriceMessage ==
    { ZeroIndicativeOpeningPriceMessage }
        \cup { [ZeroIndicativeOpeningPriceMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroIndicativeOpeningPriceMessage EXCEPT !.timeOfEvent = one] : one \in Sample(8) }
        \cup { [ZeroIndicativeOpeningPriceMessage EXCEPT !.tradableInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroIndicativeOpeningPriceMessage EXCEPT !.indicativeOpeningPrice = one] : one \in Sample(8) }
        \cup { [ZeroIndicativeOpeningPriceMessage EXCEPT !.indicativeOpeningVolume = one] : one \in Sample(4) }
        \cup { [ZeroIndicativeOpeningPriceMessage EXCEPT !.indicativeOpeningMidPrice = one] : one \in Sample(8) }
        \cup { [ZeroIndicativeOpeningPriceMessage EXCEPT !.fillerString2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Quote Request Message: 26 bytes                                         *)
(***************************************************************************)

QuoteRequestMessage ==
    [ tradingVenue         : Sample(2),
      timeOfEvent          : Sample(8),
      tradableInstrumentId : Sample(8),
      quoteRequestType     : Sample(1),
      buySell              : Sample(1),
      volume               : Sample(4),
      fillerString2        : Sample(2) ]

EncodeQuoteRequestMessage(message) ==
    message.tradingVenue
        \o message.timeOfEvent
        \o message.tradableInstrumentId
        \o message.quoteRequestType
        \o message.buySell
        \o message.volume
        \o message.fillerString2

DecodeQuoteRequestMessage(bytes) ==
    LET tradingVenue == ReadBytes(bytes, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET timeOfEvent == ReadBytes(tradingVenue.rest, 8) IN IF ~timeOfEvent.ok THEN Fail ELSE
    LET tradableInstrumentId == ReadBytes(timeOfEvent.rest, 8) IN IF ~tradableInstrumentId.ok THEN Fail ELSE
    LET quoteRequestType == ReadBytes(tradableInstrumentId.rest, 1) IN IF ~quoteRequestType.ok THEN Fail ELSE
    LET buySell == ReadBytes(quoteRequestType.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET volume == ReadBytes(buySell.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET fillerString2 == ReadBytes(volume.rest, 2) IN IF ~fillerString2.ok THEN Fail ELSE
    Ok([ tradingVenue         |-> tradingVenue.value,
         timeOfEvent          |-> timeOfEvent.value,
         tradableInstrumentId |-> tradableInstrumentId.value,
         quoteRequestType     |-> quoteRequestType.value,
         buySell              |-> buySell.value,
         volume               |-> volume.value,
         fillerString2        |-> fillerString2.value ], fillerString2.rest)

ZeroQuoteRequestMessage ==
    [ tradingVenue         |-> [i \in 1 .. 2 |-> 0],
      timeOfEvent          |-> [i \in 1 .. 8 |-> 0],
      tradableInstrumentId |-> [i \in 1 .. 8 |-> 0],
      quoteRequestType     |-> [i \in 1 .. 1 |-> 0],
      buySell              |-> [i \in 1 .. 1 |-> 0],
      volume               |-> [i \in 1 .. 4 |-> 0],
      fillerString2        |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Request Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestMessage ==
    { ZeroQuoteRequestMessage }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.timeOfEvent = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.tradableInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.quoteRequestType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.fillerString2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Entries: 43 bytes                                                       *)
(***************************************************************************)

Entries ==
    [ aggregateVolume          : Sample(8),
      price                    : Sample(8),
      numberOfExplicitOrders   : Sample(4),
      totalQtyOfExplicitOrders : Sample(8),
      numberOfImpliedOrders    : Sample(4),
      totalQtyOfImpliedOrders  : Sample(8),
      buySell                  : Sample(1),
      priceLevel               : Sample(1),
      updateAction             : Sample(1) ]

EncodeEntries(message) ==
    message.aggregateVolume
        \o message.price
        \o message.numberOfExplicitOrders
        \o message.totalQtyOfExplicitOrders
        \o message.numberOfImpliedOrders
        \o message.totalQtyOfImpliedOrders
        \o message.buySell
        \o message.priceLevel
        \o message.updateAction

DecodeEntries(bytes) ==
    LET aggregateVolume == ReadBytes(bytes, 8) IN IF ~aggregateVolume.ok THEN Fail ELSE
    LET price == ReadBytes(aggregateVolume.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET numberOfExplicitOrders == ReadBytes(price.rest, 4) IN IF ~numberOfExplicitOrders.ok THEN Fail ELSE
    LET totalQtyOfExplicitOrders == ReadBytes(numberOfExplicitOrders.rest, 8) IN IF ~totalQtyOfExplicitOrders.ok THEN Fail ELSE
    LET numberOfImpliedOrders == ReadBytes(totalQtyOfExplicitOrders.rest, 4) IN IF ~numberOfImpliedOrders.ok THEN Fail ELSE
    LET totalQtyOfImpliedOrders == ReadBytes(numberOfImpliedOrders.rest, 8) IN IF ~totalQtyOfImpliedOrders.ok THEN Fail ELSE
    LET buySell == ReadBytes(totalQtyOfImpliedOrders.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET priceLevel == ReadBytes(buySell.rest, 1) IN IF ~priceLevel.ok THEN Fail ELSE
    LET updateAction == ReadBytes(priceLevel.rest, 1) IN IF ~updateAction.ok THEN Fail ELSE
    Ok([ aggregateVolume          |-> aggregateVolume.value,
         price                    |-> price.value,
         numberOfExplicitOrders   |-> numberOfExplicitOrders.value,
         totalQtyOfExplicitOrders |-> totalQtyOfExplicitOrders.value,
         numberOfImpliedOrders    |-> numberOfImpliedOrders.value,
         totalQtyOfImpliedOrders  |-> totalQtyOfImpliedOrders.value,
         buySell                  |-> buySell.value,
         priceLevel               |-> priceLevel.value,
         updateAction             |-> updateAction.value ], updateAction.rest)

ZeroEntries ==
    [ aggregateVolume          |-> [i \in 1 .. 8 |-> 0],
      price                    |-> [i \in 1 .. 8 |-> 0],
      numberOfExplicitOrders   |-> [i \in 1 .. 4 |-> 0],
      totalQtyOfExplicitOrders |-> [i \in 1 .. 8 |-> 0],
      numberOfImpliedOrders    |-> [i \in 1 .. 4 |-> 0],
      totalQtyOfImpliedOrders  |-> [i \in 1 .. 8 |-> 0],
      buySell                  |-> [i \in 1 .. 1 |-> 0],
      priceLevel               |-> [i \in 1 .. 1 |-> 0],
      updateAction             |-> [i \in 1 .. 1 |-> 0] ]

(* Entries at zero, then each field in turn at the values it is checked at *)
CheckedEntries ==
    { ZeroEntries }
        \cup { [ZeroEntries EXCEPT !.aggregateVolume = one] : one \in Sample(8) }
        \cup { [ZeroEntries EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroEntries EXCEPT !.numberOfExplicitOrders = one] : one \in Sample(4) }
        \cup { [ZeroEntries EXCEPT !.totalQtyOfExplicitOrders = one] : one \in Sample(8) }
        \cup { [ZeroEntries EXCEPT !.numberOfImpliedOrders = one] : one \in Sample(4) }
        \cup { [ZeroEntries EXCEPT !.totalQtyOfImpliedOrders = one] : one \in Sample(8) }
        \cup { [ZeroEntries EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroEntries EXCEPT !.priceLevel = one] : one \in Sample(1) }
        \cup { [ZeroEntries EXCEPT !.updateAction = one] : one \in Sample(1) }

(* A run of Entries, written one after another *)
RECURSIVE EncodeEntriesList(_)
EncodeEntriesList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEntries(Head(messages)) \o EncodeEntriesList(Tail(messages))

(* As many Entries as the field that counts them says *)
RECURSIVE ReadEntriesList(_, _)
ReadEntriesList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEntries(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEntriesList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Entries of each kind, for the lists that carry them *)
OneEntries == { ZeroEntries }

(***************************************************************************)
(* Aggregate Order Book Message                                            *)
(***************************************************************************)

AggregateOrderBookMessage ==
    [ tradingVenue         : Sample(2),
      timeOfEvent          : Sample(8),
      tradableInstrumentId : Sample(8),
      entries              : SampleLists(OneEntries) ]

EncodeAggregateOrderBookMessage(message) ==
    message.tradingVenue
        \o message.timeOfEvent
        \o message.tradableInstrumentId
        \o EncodeUIntBE(Len(message.entries), 1)
        \o EncodeEntriesList(message.entries)

DecodeAggregateOrderBookMessage(bytes) ==
    LET tradingVenue == ReadBytes(bytes, 2) IN IF ~tradingVenue.ok THEN Fail ELSE
    LET timeOfEvent == ReadBytes(tradingVenue.rest, 8) IN IF ~timeOfEvent.ok THEN Fail ELSE
    LET tradableInstrumentId == ReadBytes(timeOfEvent.rest, 8) IN IF ~tradableInstrumentId.ok THEN Fail ELSE
    LET noEntries == ReadUIntBE(tradableInstrumentId.rest, 1) IN IF ~noEntries.ok THEN Fail ELSE
    LET entries == ReadEntriesList(noEntries.rest, noEntries.value) IN IF ~entries.ok THEN Fail ELSE
    Ok([ tradingVenue         |-> tradingVenue.value,
         timeOfEvent          |-> timeOfEvent.value,
         tradableInstrumentId |-> tradableInstrumentId.value,
         entries              |-> entries.value ], entries.rest)

ZeroAggregateOrderBookMessage ==
    [ tradingVenue         |-> [i \in 1 .. 2 |-> 0],
      timeOfEvent          |-> [i \in 1 .. 8 |-> 0],
      tradableInstrumentId |-> [i \in 1 .. 8 |-> 0],
      entries              |-> << >> ]

(* Aggregate Order Book Message at zero, then each field in turn at the values it is checked at *)
CheckedAggregateOrderBookMessage ==
    { ZeroAggregateOrderBookMessage }
        \cup { [ZeroAggregateOrderBookMessage EXCEPT !.tradingVenue = one] : one \in Sample(2) }
        \cup { [ZeroAggregateOrderBookMessage EXCEPT !.timeOfEvent = one] : one \in Sample(8) }
        \cup { [ZeroAggregateOrderBookMessage EXCEPT !.tradableInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroAggregateOrderBookMessage EXCEPT !.entries = one] : one \in SampleLists(OneEntries) }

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
MarketStateContractMessageCode == 311  \* 0x137
MarketStateInstrumentMessageCode == 312  \* 0x138
IndicativeOpeningPriceMessageCode == 320  \* 0x140
QuoteRequestMessageCode == 329  \* 0x149
AggregateOrderBookMessageCode == 322  \* 0x142
RefreshCompleteMessageCode == 203  \* 0xcb

Payload ==
    [ tag : {SequenceResetMessageCode}, body : SequenceResetMessage ]
        \cup [ tag : {MarketStateContractMessageCode}, body : MarketStateContractMessage ]
        \cup [ tag : {MarketStateInstrumentMessageCode}, body : MarketStateInstrumentMessage ]
        \cup [ tag : {IndicativeOpeningPriceMessageCode}, body : IndicativeOpeningPriceMessage ]
        \cup [ tag : {QuoteRequestMessageCode}, body : QuoteRequestMessage ]
        \cup [ tag : {AggregateOrderBookMessageCode}, body : AggregateOrderBookMessage ]
        \cup [ tag : {RefreshCompleteMessageCode}, body : RefreshCompleteMessage ]

EncodePayload(message) ==
    CASE message.tag = SequenceResetMessageCode -> EncodeSequenceResetMessage(message.body)
      [] message.tag = MarketStateContractMessageCode -> EncodeMarketStateContractMessage(message.body)
      [] message.tag = MarketStateInstrumentMessageCode -> EncodeMarketStateInstrumentMessage(message.body)
      [] message.tag = IndicativeOpeningPriceMessageCode -> EncodeIndicativeOpeningPriceMessage(message.body)
      [] message.tag = QuoteRequestMessageCode -> EncodeQuoteRequestMessage(message.body)
      [] message.tag = AggregateOrderBookMessageCode -> EncodeAggregateOrderBookMessage(message.body)
      [] message.tag = RefreshCompleteMessageCode -> EncodeRefreshCompleteMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceResetMessageCode -> DecodeSequenceResetMessage(bytes)
              [] tag = MarketStateContractMessageCode -> DecodeMarketStateContractMessage(bytes)
              [] tag = MarketStateInstrumentMessageCode -> DecodeMarketStateInstrumentMessage(bytes)
              [] tag = IndicativeOpeningPriceMessageCode -> DecodeIndicativeOpeningPriceMessage(bytes)
              [] tag = QuoteRequestMessageCode -> DecodeQuoteRequestMessage(bytes)
              [] tag = AggregateOrderBookMessageCode -> DecodeAggregateOrderBookMessage(bytes)
              [] tag = RefreshCompleteMessageCode -> DecodeRefreshCompleteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SequenceResetMessageCode, body |-> one] : one \in CheckedSequenceResetMessage }
        \cup { [tag |-> MarketStateContractMessageCode, body |-> one] : one \in CheckedMarketStateContractMessage }
        \cup { [tag |-> MarketStateInstrumentMessageCode, body |-> one] : one \in CheckedMarketStateInstrumentMessage }
        \cup { [tag |-> IndicativeOpeningPriceMessageCode, body |-> one] : one \in CheckedIndicativeOpeningPriceMessage }
        \cup { [tag |-> QuoteRequestMessageCode, body |-> one] : one \in CheckedQuoteRequestMessage }
        \cup { [tag |-> AggregateOrderBookMessageCode, body |-> one] : one \in CheckedAggregateOrderBookMessage }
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
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketStateContractMessageCode, body |-> ZeroMarketStateContractMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketStateInstrumentMessageCode, body |-> ZeroMarketStateInstrumentMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IndicativeOpeningPriceMessageCode, body |-> ZeroIndicativeOpeningPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> ZeroQuoteRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AggregateOrderBookMessageCode, body |-> ZeroAggregateOrderBookMessage]],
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

(* Every Market State Contract Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStateContractMessage ==
    \A message \in CheckedMarketStateContractMessage :
        LET read == DecodeMarketStateContractMessage(EncodeMarketStateContractMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market State Instrument Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStateInstrumentMessage ==
    \A message \in CheckedMarketStateInstrumentMessage :
        LET read == DecodeMarketStateInstrumentMessage(EncodeMarketStateInstrumentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indicative Opening Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicativeOpeningPriceMessage ==
    \A message \in CheckedIndicativeOpeningPriceMessage :
        LET read == DecodeIndicativeOpeningPriceMessage(EncodeIndicativeOpeningPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestMessage ==
    \A message \in CheckedQuoteRequestMessage :
        LET read == DecodeQuoteRequestMessage(EncodeQuoteRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Entries decodes back to what was encoded, and leaves nothing over *)
RoundTripEntries ==
    \A message \in CheckedEntries :
        LET read == DecodeEntries(EncodeEntries(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aggregate Order Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAggregateOrderBookMessage ==
    \A message \in CheckedAggregateOrderBookMessage :
        LET read == DecodeAggregateOrderBookMessage(EncodeAggregateOrderBookMessage(message))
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

(* Market State Contract Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStateContractMessage ==
    << [ value |-> [ tradingVenue          |-> Placed(1, 2),
                     timeOfEvent           |-> Placed(3, 8),
                     contractCode          |-> Placed(11, 12),
                     tradingState          |-> Placed(23, 1),
                     startTime             |-> Placed(24, 8),
                     endTime               |-> Placed(32, 8),
                     tradingStateCondition |-> Placed(40, 1),
                     fillerString2         |-> Placed(41, 2) ],
         sent  |-> Placed(1, 42) ] >>

(* Market State Contract Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStateContractMessage ==
    \A at \in DOMAIN LaidMarketStateContractMessage :
        LET laid == LaidMarketStateContractMessage[at]
            read == DecodeMarketStateContractMessage(laid.sent)
        IN  /\ EncodeMarketStateContractMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market State Instrument Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStateInstrumentMessage ==
    << [ value |-> [ tradingVenue          |-> Placed(1, 2),
                     timeOfEvent           |-> Placed(3, 8),
                     tradableInstrumentId  |-> Placed(11, 8),
                     timetableControlType  |-> Placed(19, 1),
                     tradingState          |-> Placed(20, 1),
                     startTime             |-> Placed(21, 8),
                     endTime               |-> Placed(29, 8),
                     tradingStateCondition |-> Placed(37, 1),
                     fillerString3         |-> Placed(38, 3) ],
         sent  |-> Placed(1, 40) ] >>

(* Market State Instrument Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStateInstrumentMessage ==
    \A at \in DOMAIN LaidMarketStateInstrumentMessage :
        LET laid == LaidMarketStateInstrumentMessage[at]
            read == DecodeMarketStateInstrumentMessage(laid.sent)
        IN  /\ EncodeMarketStateInstrumentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indicative Opening Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicativeOpeningPriceMessage ==
    << [ value |-> [ tradingVenue              |-> Placed(1, 2),
                     timeOfEvent               |-> Placed(3, 8),
                     tradableInstrumentId      |-> Placed(11, 8),
                     indicativeOpeningPrice    |-> Placed(19, 8),
                     indicativeOpeningVolume   |-> Placed(27, 4),
                     indicativeOpeningMidPrice |-> Placed(31, 8),
                     fillerString2             |-> Placed(39, 2) ],
         sent  |-> Placed(1, 40) ] >>

(* Indicative Opening Price Message writes every byte where the model places it, and reads it from there *)
LayoutIndicativeOpeningPriceMessage ==
    \A at \in DOMAIN LaidIndicativeOpeningPriceMessage :
        LET laid == LaidIndicativeOpeningPriceMessage[at]
            read == DecodeIndicativeOpeningPriceMessage(laid.sent)
        IN  /\ EncodeIndicativeOpeningPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestMessage ==
    << [ value |-> [ tradingVenue         |-> Placed(1, 2),
                     timeOfEvent          |-> Placed(3, 8),
                     tradableInstrumentId |-> Placed(11, 8),
                     quoteRequestType     |-> Placed(19, 1),
                     buySell              |-> Placed(20, 1),
                     volume               |-> Placed(21, 4),
                     fillerString2        |-> Placed(25, 2) ],
         sent  |-> Placed(1, 26) ] >>

(* Quote Request Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestMessage ==
    \A at \in DOMAIN LaidQuoteRequestMessage :
        LET laid == LaidQuoteRequestMessage[at]
            read == DecodeQuoteRequestMessage(laid.sent)
        IN  /\ EncodeQuoteRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Entries laid out: what each field holds, and the bytes the model sends it as *)
LaidEntries ==
    << [ value |-> [ aggregateVolume          |-> Placed(1, 8),
                     price                    |-> Placed(9, 8),
                     numberOfExplicitOrders   |-> Placed(17, 4),
                     totalQtyOfExplicitOrders |-> Placed(21, 8),
                     numberOfImpliedOrders    |-> Placed(29, 4),
                     totalQtyOfImpliedOrders  |-> Placed(33, 8),
                     buySell                  |-> Placed(41, 1),
                     priceLevel               |-> Placed(42, 1),
                     updateAction             |-> Placed(43, 1) ],
         sent  |-> Placed(1, 43) ] >>

(* Entries writes every byte where the model places it, and reads it from there *)
LayoutEntries ==
    \A at \in DOMAIN LaidEntries :
        LET laid == LaidEntries[at]
            read == DecodeEntries(laid.sent)
        IN  /\ EncodeEntries(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aggregate Order Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAggregateOrderBookMessage ==
    << [ value |-> [ tradingVenue         |-> Placed(1, 2),
                     timeOfEvent          |-> Placed(3, 8),
                     tradableInstrumentId |-> Placed(11, 8),
                     entries              |-> <<LaidEntries[1].value, LaidEntries[1].value>> ],
         sent  |-> Placed(1, 18) \o <<2>> \o LaidEntries[1].sent \o LaidEntries[1].sent ] >>

(* Aggregate Order Book Message writes every byte where the model places it, and reads it from there *)
LayoutAggregateOrderBookMessage ==
    \A at \in DOMAIN LaidAggregateOrderBookMessage :
        LET laid == LaidAggregateOrderBookMessage[at]
            read == DecodeAggregateOrderBookMessage(laid.sent)
        IN  /\ EncodeAggregateOrderBookMessage(laid.value) = laid.sent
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
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketStateContractMessageCode, body |-> LaidMarketStateContractMessage[1].value]],
         sent  |-> <<1, 2, 55, 1>> \o LaidMarketStateContractMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketStateInstrumentMessageCode, body |-> LaidMarketStateInstrumentMessage[1].value]],
         sent  |-> <<1, 2, 56, 1>> \o LaidMarketStateInstrumentMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IndicativeOpeningPriceMessageCode, body |-> LaidIndicativeOpeningPriceMessage[1].value]],
         sent  |-> <<1, 2, 64, 1>> \o LaidIndicativeOpeningPriceMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> LaidQuoteRequestMessage[1].value]],
         sent  |-> <<1, 2, 73, 1>> \o LaidQuoteRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AggregateOrderBookMessageCode, body |-> LaidAggregateOrderBookMessage[1].value]],
         sent  |-> <<1, 2, 66, 1>> \o LaidAggregateOrderBookMessage[1].sent ],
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

---------------------- MODULE IceFutures_Mdf_v1_1_51 -----------------------
(***************************************************************************)
(* Intercontinental Exchange Multicast Data Feed v1.1.51                   *)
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
(* Note: Extra Data is as wide as what is left of Message: it is read as   *)
(* the bytes left of what its record was given, which the records above it *)
(* keep those bytes back from.                                             *)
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
(* Market Snapshot Message: 133 bytes                                      *)
(***************************************************************************)

MarketSnapshotMessage ==
    [ marketId                              : Sample(4),
      marketType                            : Sample(2),
      tradingStatus                         : Sample(1),
      volume                                : Sample(4),
      blockVolume                           : Sample(4),
      efsVolume                             : Sample(4),
      efpVolume                             : Sample(4),
      openInterest                          : Sample(4),
      openingPrice                          : Sample(8),
      settlementPriceWithDealPricePrecision : Sample(8),
      high                                  : Sample(8),
      low                                   : Sample(8),
      vwap                                  : Sample(8),
      numOfBookEntries                      : Sample(4),
      lastTradePrice                        : Sample(8),
      lastTradeQuantity                     : Sample(4),
      lastTradeDateTime                     : Sample(8),
      settlePriceDateTime                   : Sample(8),
      lastMessageSequenceId                 : Sample(4),
      reserved2                             : Sample(2),
      openInterestDate                      : Sample(10),
      isSettlePriceOfficial                 : Sample(1),
      settlementPrice                       : Sample(8),
      hasPreviousDaySettlementPrice         : Sample(1),
      previousDaySettlementPrice            : Sample(8) ]

EncodeMarketSnapshotMessage(message) ==
    message.marketId
        \o message.marketType
        \o message.tradingStatus
        \o message.volume
        \o message.blockVolume
        \o message.efsVolume
        \o message.efpVolume
        \o message.openInterest
        \o message.openingPrice
        \o message.settlementPriceWithDealPricePrecision
        \o message.high
        \o message.low
        \o message.vwap
        \o message.numOfBookEntries
        \o message.lastTradePrice
        \o message.lastTradeQuantity
        \o message.lastTradeDateTime
        \o message.settlePriceDateTime
        \o message.lastMessageSequenceId
        \o message.reserved2
        \o message.openInterestDate
        \o message.isSettlePriceOfficial
        \o message.settlementPrice
        \o message.hasPreviousDaySettlementPrice
        \o message.previousDaySettlementPrice

DecodeMarketSnapshotMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET marketType == ReadBytes(marketId.rest, 2) IN IF ~marketType.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(marketType.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET volume == ReadBytes(tradingStatus.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET blockVolume == ReadBytes(volume.rest, 4) IN IF ~blockVolume.ok THEN Fail ELSE
    LET efsVolume == ReadBytes(blockVolume.rest, 4) IN IF ~efsVolume.ok THEN Fail ELSE
    LET efpVolume == ReadBytes(efsVolume.rest, 4) IN IF ~efpVolume.ok THEN Fail ELSE
    LET openInterest == ReadBytes(efpVolume.rest, 4) IN IF ~openInterest.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(openInterest.rest, 8) IN IF ~openingPrice.ok THEN Fail ELSE
    LET settlementPriceWithDealPricePrecision == ReadBytes(openingPrice.rest, 8) IN IF ~settlementPriceWithDealPricePrecision.ok THEN Fail ELSE
    LET high == ReadBytes(settlementPriceWithDealPricePrecision.rest, 8) IN IF ~high.ok THEN Fail ELSE
    LET low == ReadBytes(high.rest, 8) IN IF ~low.ok THEN Fail ELSE
    LET vwap == ReadBytes(low.rest, 8) IN IF ~vwap.ok THEN Fail ELSE
    LET numOfBookEntries == ReadBytes(vwap.rest, 4) IN IF ~numOfBookEntries.ok THEN Fail ELSE
    LET lastTradePrice == ReadBytes(numOfBookEntries.rest, 8) IN IF ~lastTradePrice.ok THEN Fail ELSE
    LET lastTradeQuantity == ReadBytes(lastTradePrice.rest, 4) IN IF ~lastTradeQuantity.ok THEN Fail ELSE
    LET lastTradeDateTime == ReadBytes(lastTradeQuantity.rest, 8) IN IF ~lastTradeDateTime.ok THEN Fail ELSE
    LET settlePriceDateTime == ReadBytes(lastTradeDateTime.rest, 8) IN IF ~settlePriceDateTime.ok THEN Fail ELSE
    LET lastMessageSequenceId == ReadBytes(settlePriceDateTime.rest, 4) IN IF ~lastMessageSequenceId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(lastMessageSequenceId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET openInterestDate == ReadBytes(reserved2.rest, 10) IN IF ~openInterestDate.ok THEN Fail ELSE
    LET isSettlePriceOfficial == ReadBytes(openInterestDate.rest, 1) IN IF ~isSettlePriceOfficial.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(isSettlePriceOfficial.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET hasPreviousDaySettlementPrice == ReadBytes(settlementPrice.rest, 1) IN IF ~hasPreviousDaySettlementPrice.ok THEN Fail ELSE
    LET previousDaySettlementPrice == ReadBytes(hasPreviousDaySettlementPrice.rest, 8) IN IF ~previousDaySettlementPrice.ok THEN Fail ELSE
    Ok([ marketId                              |-> marketId.value,
         marketType                            |-> marketType.value,
         tradingStatus                         |-> tradingStatus.value,
         volume                                |-> volume.value,
         blockVolume                           |-> blockVolume.value,
         efsVolume                             |-> efsVolume.value,
         efpVolume                             |-> efpVolume.value,
         openInterest                          |-> openInterest.value,
         openingPrice                          |-> openingPrice.value,
         settlementPriceWithDealPricePrecision |-> settlementPriceWithDealPricePrecision.value,
         high                                  |-> high.value,
         low                                   |-> low.value,
         vwap                                  |-> vwap.value,
         numOfBookEntries                      |-> numOfBookEntries.value,
         lastTradePrice                        |-> lastTradePrice.value,
         lastTradeQuantity                     |-> lastTradeQuantity.value,
         lastTradeDateTime                     |-> lastTradeDateTime.value,
         settlePriceDateTime                   |-> settlePriceDateTime.value,
         lastMessageSequenceId                 |-> lastMessageSequenceId.value,
         reserved2                             |-> reserved2.value,
         openInterestDate                      |-> openInterestDate.value,
         isSettlePriceOfficial                 |-> isSettlePriceOfficial.value,
         settlementPrice                       |-> settlementPrice.value,
         hasPreviousDaySettlementPrice         |-> hasPreviousDaySettlementPrice.value,
         previousDaySettlementPrice            |-> previousDaySettlementPrice.value ], previousDaySettlementPrice.rest)

ZeroMarketSnapshotMessage ==
    [ marketId                              |-> [i \in 1 .. 4 |-> 0],
      marketType                            |-> [i \in 1 .. 2 |-> 0],
      tradingStatus                         |-> [i \in 1 .. 1 |-> 0],
      volume                                |-> [i \in 1 .. 4 |-> 0],
      blockVolume                           |-> [i \in 1 .. 4 |-> 0],
      efsVolume                             |-> [i \in 1 .. 4 |-> 0],
      efpVolume                             |-> [i \in 1 .. 4 |-> 0],
      openInterest                          |-> [i \in 1 .. 4 |-> 0],
      openingPrice                          |-> [i \in 1 .. 8 |-> 0],
      settlementPriceWithDealPricePrecision |-> [i \in 1 .. 8 |-> 0],
      high                                  |-> [i \in 1 .. 8 |-> 0],
      low                                   |-> [i \in 1 .. 8 |-> 0],
      vwap                                  |-> [i \in 1 .. 8 |-> 0],
      numOfBookEntries                      |-> [i \in 1 .. 4 |-> 0],
      lastTradePrice                        |-> [i \in 1 .. 8 |-> 0],
      lastTradeQuantity                     |-> [i \in 1 .. 4 |-> 0],
      lastTradeDateTime                     |-> [i \in 1 .. 8 |-> 0],
      settlePriceDateTime                   |-> [i \in 1 .. 8 |-> 0],
      lastMessageSequenceId                 |-> [i \in 1 .. 4 |-> 0],
      reserved2                             |-> [i \in 1 .. 2 |-> 0],
      openInterestDate                      |-> [i \in 1 .. 10 |-> 0],
      isSettlePriceOfficial                 |-> [i \in 1 .. 1 |-> 0],
      settlementPrice                       |-> [i \in 1 .. 8 |-> 0],
      hasPreviousDaySettlementPrice         |-> [i \in 1 .. 1 |-> 0],
      previousDaySettlementPrice            |-> [i \in 1 .. 8 |-> 0] ]

(* Market Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSnapshotMessage ==
    { ZeroMarketSnapshotMessage }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.marketType = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.blockVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.efsVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.efpVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.openInterest = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.openingPrice = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.settlementPriceWithDealPricePrecision = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.high = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.low = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.vwap = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.numOfBookEntries = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.lastTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.lastTradeQuantity = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.lastTradeDateTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.settlePriceDateTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.lastMessageSequenceId = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.openInterestDate = one] : one \in Sample(10) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.isSettlePriceOfficial = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.hasPreviousDaySettlementPrice = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotMessage EXCEPT !.previousDaySettlementPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Message: 54 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ marketId                              : Sample(4),
      tradeId                               : Sample(8),
      isSystemPricedLeg                     : Sample(1),
      price                                 : Sample(8),
      quantity                              : Sample(4),
      oldOffMarketTradeType                 : Sample(1),
      transactDateTime                      : Sample(8),
      systemPricedLegType                   : Sample(1),
      isImpliedSpreadAtMarketOpen           : Sample(1),
      isAdjustedTrade                       : Sample(1),
      aggressorSide                         : Sample(1),
      tradeFlags                            : Sample(1),
      offMarketTradeType                    : Sample(3),
      sequenceWithinMillis                  : Sample(4),
      requestTradingEngineReceivedTimestamp : Sample(8) ]

EncodeTradeMessage(message) ==
    message.marketId
        \o message.tradeId
        \o message.isSystemPricedLeg
        \o message.price
        \o message.quantity
        \o message.oldOffMarketTradeType
        \o message.transactDateTime
        \o message.systemPricedLegType
        \o message.isImpliedSpreadAtMarketOpen
        \o message.isAdjustedTrade
        \o message.aggressorSide
        \o message.tradeFlags
        \o message.offMarketTradeType
        \o message.sequenceWithinMillis
        \o message.requestTradingEngineReceivedTimestamp

DecodeTradeMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(marketId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET isSystemPricedLeg == ReadBytes(tradeId.rest, 1) IN IF ~isSystemPricedLeg.ok THEN Fail ELSE
    LET price == ReadBytes(isSystemPricedLeg.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET oldOffMarketTradeType == ReadBytes(quantity.rest, 1) IN IF ~oldOffMarketTradeType.ok THEN Fail ELSE
    LET transactDateTime == ReadBytes(oldOffMarketTradeType.rest, 8) IN IF ~transactDateTime.ok THEN Fail ELSE
    LET systemPricedLegType == ReadBytes(transactDateTime.rest, 1) IN IF ~systemPricedLegType.ok THEN Fail ELSE
    LET isImpliedSpreadAtMarketOpen == ReadBytes(systemPricedLegType.rest, 1) IN IF ~isImpliedSpreadAtMarketOpen.ok THEN Fail ELSE
    LET isAdjustedTrade == ReadBytes(isImpliedSpreadAtMarketOpen.rest, 1) IN IF ~isAdjustedTrade.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(isAdjustedTrade.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET tradeFlags == ReadBytes(aggressorSide.rest, 1) IN IF ~tradeFlags.ok THEN Fail ELSE
    LET offMarketTradeType == ReadBytes(tradeFlags.rest, 3) IN IF ~offMarketTradeType.ok THEN Fail ELSE
    LET sequenceWithinMillis == ReadBytes(offMarketTradeType.rest, 4) IN IF ~sequenceWithinMillis.ok THEN Fail ELSE
    LET requestTradingEngineReceivedTimestamp == ReadBytes(sequenceWithinMillis.rest, 8) IN IF ~requestTradingEngineReceivedTimestamp.ok THEN Fail ELSE
    Ok([ marketId                              |-> marketId.value,
         tradeId                               |-> tradeId.value,
         isSystemPricedLeg                     |-> isSystemPricedLeg.value,
         price                                 |-> price.value,
         quantity                              |-> quantity.value,
         oldOffMarketTradeType                 |-> oldOffMarketTradeType.value,
         transactDateTime                      |-> transactDateTime.value,
         systemPricedLegType                   |-> systemPricedLegType.value,
         isImpliedSpreadAtMarketOpen           |-> isImpliedSpreadAtMarketOpen.value,
         isAdjustedTrade                       |-> isAdjustedTrade.value,
         aggressorSide                         |-> aggressorSide.value,
         tradeFlags                            |-> tradeFlags.value,
         offMarketTradeType                    |-> offMarketTradeType.value,
         sequenceWithinMillis                  |-> sequenceWithinMillis.value,
         requestTradingEngineReceivedTimestamp |-> requestTradingEngineReceivedTimestamp.value ], requestTradingEngineReceivedTimestamp.rest)

ZeroTradeMessage ==
    [ marketId                              |-> [i \in 1 .. 4 |-> 0],
      tradeId                               |-> [i \in 1 .. 8 |-> 0],
      isSystemPricedLeg                     |-> [i \in 1 .. 1 |-> 0],
      price                                 |-> [i \in 1 .. 8 |-> 0],
      quantity                              |-> [i \in 1 .. 4 |-> 0],
      oldOffMarketTradeType                 |-> [i \in 1 .. 1 |-> 0],
      transactDateTime                      |-> [i \in 1 .. 8 |-> 0],
      systemPricedLegType                   |-> [i \in 1 .. 1 |-> 0],
      isImpliedSpreadAtMarketOpen           |-> [i \in 1 .. 1 |-> 0],
      isAdjustedTrade                       |-> [i \in 1 .. 1 |-> 0],
      aggressorSide                         |-> [i \in 1 .. 1 |-> 0],
      tradeFlags                            |-> [i \in 1 .. 1 |-> 0],
      offMarketTradeType                    |-> [i \in 1 .. 3 |-> 0],
      sequenceWithinMillis                  |-> [i \in 1 .. 4 |-> 0],
      requestTradingEngineReceivedTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.isSystemPricedLeg = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.oldOffMarketTradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.transactDateTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.systemPricedLegType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.isImpliedSpreadAtMarketOpen = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.isAdjustedTrade = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeFlags = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.offMarketTradeType = one] : one \in Sample(3) }
        \cup { [ZeroTradeMessage EXCEPT !.sequenceWithinMillis = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.requestTradingEngineReceivedTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Spot Market Trade Message: 50 bytes                                     *)
(***************************************************************************)

SpotMarketTradeMessage ==
    [ marketId              : Sample(4),
      tradeId               : Sample(8),
      price                 : Sample(8),
      quantity              : Sample(4),
      transactDateTime      : Sample(8),
      extraFlags            : Sample(1),
      deliveryBeginDateTime : Sample(8),
      deliveryEndDateTime   : Sample(8),
      isSystemPricedLeg     : Sample(1) ]

EncodeSpotMarketTradeMessage(message) ==
    message.marketId
        \o message.tradeId
        \o message.price
        \o message.quantity
        \o message.transactDateTime
        \o message.extraFlags
        \o message.deliveryBeginDateTime
        \o message.deliveryEndDateTime
        \o message.isSystemPricedLeg

DecodeSpotMarketTradeMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(marketId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET price == ReadBytes(tradeId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET transactDateTime == ReadBytes(quantity.rest, 8) IN IF ~transactDateTime.ok THEN Fail ELSE
    LET extraFlags == ReadBytes(transactDateTime.rest, 1) IN IF ~extraFlags.ok THEN Fail ELSE
    LET deliveryBeginDateTime == ReadBytes(extraFlags.rest, 8) IN IF ~deliveryBeginDateTime.ok THEN Fail ELSE
    LET deliveryEndDateTime == ReadBytes(deliveryBeginDateTime.rest, 8) IN IF ~deliveryEndDateTime.ok THEN Fail ELSE
    LET isSystemPricedLeg == ReadBytes(deliveryEndDateTime.rest, 1) IN IF ~isSystemPricedLeg.ok THEN Fail ELSE
    Ok([ marketId              |-> marketId.value,
         tradeId               |-> tradeId.value,
         price                 |-> price.value,
         quantity              |-> quantity.value,
         transactDateTime      |-> transactDateTime.value,
         extraFlags            |-> extraFlags.value,
         deliveryBeginDateTime |-> deliveryBeginDateTime.value,
         deliveryEndDateTime   |-> deliveryEndDateTime.value,
         isSystemPricedLeg     |-> isSystemPricedLeg.value ], isSystemPricedLeg.rest)

ZeroSpotMarketTradeMessage ==
    [ marketId              |-> [i \in 1 .. 4 |-> 0],
      tradeId               |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      quantity              |-> [i \in 1 .. 4 |-> 0],
      transactDateTime      |-> [i \in 1 .. 8 |-> 0],
      extraFlags            |-> [i \in 1 .. 1 |-> 0],
      deliveryBeginDateTime |-> [i \in 1 .. 8 |-> 0],
      deliveryEndDateTime   |-> [i \in 1 .. 8 |-> 0],
      isSystemPricedLeg     |-> [i \in 1 .. 1 |-> 0] ]

(* Spot Market Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedSpotMarketTradeMessage ==
    { ZeroSpotMarketTradeMessage }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.transactDateTime = one] : one \in Sample(8) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.extraFlags = one] : one \in Sample(1) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.deliveryBeginDateTime = one] : one \in Sample(8) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.deliveryEndDateTime = one] : one \in Sample(8) }
        \cup { [ZeroSpotMarketTradeMessage EXCEPT !.isSystemPricedLeg = one] : one \in Sample(1) }

(***************************************************************************)
(* Investigated Trade Message: 37 bytes                                    *)
(***************************************************************************)

InvestigatedTradeMessage ==
    [ marketId              : Sample(4),
      tradeId               : Sample(8),
      price                 : Sample(8),
      quantity              : Sample(4),
      oldOffMarketTradeType : Sample(1),
      messageDateTime       : Sample(8),
      investigationStatus   : Sample(1),
      offMarketTradeType    : Sample(3) ]

EncodeInvestigatedTradeMessage(message) ==
    message.marketId
        \o message.tradeId
        \o message.price
        \o message.quantity
        \o message.oldOffMarketTradeType
        \o message.messageDateTime
        \o message.investigationStatus
        \o message.offMarketTradeType

DecodeInvestigatedTradeMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(marketId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET price == ReadBytes(tradeId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET oldOffMarketTradeType == ReadBytes(quantity.rest, 1) IN IF ~oldOffMarketTradeType.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(oldOffMarketTradeType.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET investigationStatus == ReadBytes(messageDateTime.rest, 1) IN IF ~investigationStatus.ok THEN Fail ELSE
    LET offMarketTradeType == ReadBytes(investigationStatus.rest, 3) IN IF ~offMarketTradeType.ok THEN Fail ELSE
    Ok([ marketId              |-> marketId.value,
         tradeId               |-> tradeId.value,
         price                 |-> price.value,
         quantity              |-> quantity.value,
         oldOffMarketTradeType |-> oldOffMarketTradeType.value,
         messageDateTime       |-> messageDateTime.value,
         investigationStatus   |-> investigationStatus.value,
         offMarketTradeType    |-> offMarketTradeType.value ], offMarketTradeType.rest)

ZeroInvestigatedTradeMessage ==
    [ marketId              |-> [i \in 1 .. 4 |-> 0],
      tradeId               |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      quantity              |-> [i \in 1 .. 4 |-> 0],
      oldOffMarketTradeType |-> [i \in 1 .. 1 |-> 0],
      messageDateTime       |-> [i \in 1 .. 8 |-> 0],
      investigationStatus   |-> [i \in 1 .. 1 |-> 0],
      offMarketTradeType    |-> [i \in 1 .. 3 |-> 0] ]

(* Investigated Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedInvestigatedTradeMessage ==
    { ZeroInvestigatedTradeMessage }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.oldOffMarketTradeType = one] : one \in Sample(1) }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.investigationStatus = one] : one \in Sample(1) }
        \cup { [ZeroInvestigatedTradeMessage EXCEPT !.offMarketTradeType = one] : one \in Sample(3) }

(***************************************************************************)
(* Cancelled Trade Message: 36 bytes                                       *)
(***************************************************************************)

CancelledTradeMessage ==
    [ marketId              : Sample(4),
      tradeId               : Sample(8),
      price                 : Sample(8),
      quantity              : Sample(4),
      oldOffMarketTradeType : Sample(1),
      messageDateTime       : Sample(8),
      offMarketTradeType    : Sample(3) ]

EncodeCancelledTradeMessage(message) ==
    message.marketId
        \o message.tradeId
        \o message.price
        \o message.quantity
        \o message.oldOffMarketTradeType
        \o message.messageDateTime
        \o message.offMarketTradeType

DecodeCancelledTradeMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(marketId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET price == ReadBytes(tradeId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET oldOffMarketTradeType == ReadBytes(quantity.rest, 1) IN IF ~oldOffMarketTradeType.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(oldOffMarketTradeType.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET offMarketTradeType == ReadBytes(messageDateTime.rest, 3) IN IF ~offMarketTradeType.ok THEN Fail ELSE
    Ok([ marketId              |-> marketId.value,
         tradeId               |-> tradeId.value,
         price                 |-> price.value,
         quantity              |-> quantity.value,
         oldOffMarketTradeType |-> oldOffMarketTradeType.value,
         messageDateTime       |-> messageDateTime.value,
         offMarketTradeType    |-> offMarketTradeType.value ], offMarketTradeType.rest)

ZeroCancelledTradeMessage ==
    [ marketId              |-> [i \in 1 .. 4 |-> 0],
      tradeId               |-> [i \in 1 .. 8 |-> 0],
      price                 |-> [i \in 1 .. 8 |-> 0],
      quantity              |-> [i \in 1 .. 4 |-> 0],
      oldOffMarketTradeType |-> [i \in 1 .. 1 |-> 0],
      messageDateTime       |-> [i \in 1 .. 8 |-> 0],
      offMarketTradeType    |-> [i \in 1 .. 3 |-> 0] ]

(* Cancelled Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelledTradeMessage ==
    { ZeroCancelledTradeMessage }
        \cup { [ZeroCancelledTradeMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroCancelledTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroCancelledTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroCancelledTradeMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroCancelledTradeMessage EXCEPT !.oldOffMarketTradeType = one] : one \in Sample(1) }
        \cup { [ZeroCancelledTradeMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroCancelledTradeMessage EXCEPT !.offMarketTradeType = one] : one \in Sample(3) }

(***************************************************************************)
(* Market Statistics Message: 52 bytes                                     *)
(***************************************************************************)

MarketStatisticsMessage ==
    [ marketId        : Sample(4),
      volume          : Sample(4),
      blockVolume     : Sample(4),
      efsVolume       : Sample(4),
      efpVolume       : Sample(4),
      high            : Sample(8),
      low             : Sample(8),
      vwap            : Sample(8),
      messageDateTime : Sample(8) ]

EncodeMarketStatisticsMessage(message) ==
    message.marketId
        \o message.volume
        \o message.blockVolume
        \o message.efsVolume
        \o message.efpVolume
        \o message.high
        \o message.low
        \o message.vwap
        \o message.messageDateTime

DecodeMarketStatisticsMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET volume == ReadBytes(marketId.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET blockVolume == ReadBytes(volume.rest, 4) IN IF ~blockVolume.ok THEN Fail ELSE
    LET efsVolume == ReadBytes(blockVolume.rest, 4) IN IF ~efsVolume.ok THEN Fail ELSE
    LET efpVolume == ReadBytes(efsVolume.rest, 4) IN IF ~efpVolume.ok THEN Fail ELSE
    LET high == ReadBytes(efpVolume.rest, 8) IN IF ~high.ok THEN Fail ELSE
    LET low == ReadBytes(high.rest, 8) IN IF ~low.ok THEN Fail ELSE
    LET vwap == ReadBytes(low.rest, 8) IN IF ~vwap.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(vwap.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    Ok([ marketId        |-> marketId.value,
         volume          |-> volume.value,
         blockVolume     |-> blockVolume.value,
         efsVolume       |-> efsVolume.value,
         efpVolume       |-> efpVolume.value,
         high            |-> high.value,
         low             |-> low.value,
         vwap            |-> vwap.value,
         messageDateTime |-> messageDateTime.value ], messageDateTime.rest)

ZeroMarketStatisticsMessage ==
    [ marketId        |-> [i \in 1 .. 4 |-> 0],
      volume          |-> [i \in 1 .. 4 |-> 0],
      blockVolume     |-> [i \in 1 .. 4 |-> 0],
      efsVolume       |-> [i \in 1 .. 4 |-> 0],
      efpVolume       |-> [i \in 1 .. 4 |-> 0],
      high            |-> [i \in 1 .. 8 |-> 0],
      low             |-> [i \in 1 .. 8 |-> 0],
      vwap            |-> [i \in 1 .. 8 |-> 0],
      messageDateTime |-> [i \in 1 .. 8 |-> 0] ]

(* Market Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStatisticsMessage ==
    { ZeroMarketStatisticsMessage }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.blockVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.efsVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.efpVolume = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.high = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.low = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.vwap = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatisticsMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Market State Change Message: 13 bytes                                   *)
(***************************************************************************)

MarketStateChangeMessage ==
    [ marketId        : Sample(4),
      tradingStatus   : Sample(1),
      messageDateTime : Sample(8) ]

EncodeMarketStateChangeMessage(message) ==
    message.marketId
        \o message.tradingStatus
        \o message.messageDateTime

DecodeMarketStateChangeMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(marketId.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(tradingStatus.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    Ok([ marketId        |-> marketId.value,
         tradingStatus   |-> tradingStatus.value,
         messageDateTime |-> messageDateTime.value ], messageDateTime.rest)

ZeroMarketStateChangeMessage ==
    [ marketId        |-> [i \in 1 .. 4 |-> 0],
      tradingStatus   |-> [i \in 1 .. 1 |-> 0],
      messageDateTime |-> [i \in 1 .. 8 |-> 0] ]

(* Market State Change Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStateChangeMessage ==
    { ZeroMarketStateChangeMessage }
        \cup { [ZeroMarketStateChangeMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroMarketStateChangeMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateChangeMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }

(***************************************************************************)
(* System Text Message: 1008 bytes                                         *)
(***************************************************************************)

SystemTextMessage ==
    [ textMessage         : Sample(200),
      messageDateTime     : Sample(8),
      textMessageExtraFld : Sample(800) ]

EncodeSystemTextMessage(message) ==
    message.textMessage
        \o message.messageDateTime
        \o message.textMessageExtraFld

DecodeSystemTextMessage(bytes) ==
    LET textMessage == ReadBytes(bytes, 200) IN IF ~textMessage.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(textMessage.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET textMessageExtraFld == ReadBytes(messageDateTime.rest, 800) IN IF ~textMessageExtraFld.ok THEN Fail ELSE
    Ok([ textMessage         |-> textMessage.value,
         messageDateTime     |-> messageDateTime.value,
         textMessageExtraFld |-> textMessageExtraFld.value ], textMessageExtraFld.rest)

ZeroSystemTextMessage ==
    [ textMessage         |-> [i \in 1 .. 200 |-> 0],
      messageDateTime     |-> [i \in 1 .. 8 |-> 0],
      textMessageExtraFld |-> [i \in 1 .. 800 |-> 0] ]

(* System Text Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemTextMessage ==
    { ZeroSystemTextMessage }
        \cup { [ZeroSystemTextMessage EXCEPT !.textMessage = one] : one \in Sample(200) }
        \cup { [ZeroSystemTextMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroSystemTextMessage EXCEPT !.textMessageExtraFld = one] : one \in Sample(800) }

(***************************************************************************)
(* Open Interest Message: 30 bytes                                         *)
(***************************************************************************)

OpenInterestMessage ==
    [ marketId           : Sample(4),
      openInterest       : Sample(4),
      openInterestChange : Sample(4),
      messageDateTime    : Sample(8),
      openInterestDate   : Sample(10) ]

EncodeOpenInterestMessage(message) ==
    message.marketId
        \o message.openInterest
        \o message.openInterestChange
        \o message.messageDateTime
        \o message.openInterestDate

DecodeOpenInterestMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET openInterest == ReadBytes(marketId.rest, 4) IN IF ~openInterest.ok THEN Fail ELSE
    LET openInterestChange == ReadBytes(openInterest.rest, 4) IN IF ~openInterestChange.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(openInterestChange.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET openInterestDate == ReadBytes(messageDateTime.rest, 10) IN IF ~openInterestDate.ok THEN Fail ELSE
    Ok([ marketId           |-> marketId.value,
         openInterest       |-> openInterest.value,
         openInterestChange |-> openInterestChange.value,
         messageDateTime    |-> messageDateTime.value,
         openInterestDate   |-> openInterestDate.value ], openInterestDate.rest)

ZeroOpenInterestMessage ==
    [ marketId           |-> [i \in 1 .. 4 |-> 0],
      openInterest       |-> [i \in 1 .. 4 |-> 0],
      openInterestChange |-> [i \in 1 .. 4 |-> 0],
      messageDateTime    |-> [i \in 1 .. 8 |-> 0],
      openInterestDate   |-> [i \in 1 .. 10 |-> 0] ]

(* Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestMessage ==
    { ZeroOpenInterestMessage }
        \cup { [ZeroOpenInterestMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.openInterest = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.openInterestChange = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.openInterestDate = one] : one \in Sample(10) }

(***************************************************************************)
(* Open Price Message: 20 bytes                                            *)
(***************************************************************************)

OpenPriceMessage ==
    [ marketId        : Sample(4),
      openPrice       : Sample(8),
      messageDateTime : Sample(8) ]

EncodeOpenPriceMessage(message) ==
    message.marketId
        \o message.openPrice
        \o message.messageDateTime

DecodeOpenPriceMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET openPrice == ReadBytes(marketId.rest, 8) IN IF ~openPrice.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(openPrice.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    Ok([ marketId        |-> marketId.value,
         openPrice       |-> openPrice.value,
         messageDateTime |-> messageDateTime.value ], messageDateTime.rest)

ZeroOpenPriceMessage ==
    [ marketId        |-> [i \in 1 .. 4 |-> 0],
      openPrice       |-> [i \in 1 .. 8 |-> 0],
      messageDateTime |-> [i \in 1 .. 8 |-> 0] ]

(* Open Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenPriceMessage ==
    { ZeroOpenPriceMessage }
        \cup { [ZeroOpenPriceMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroOpenPriceMessage EXCEPT !.openPrice = one] : one \in Sample(8) }
        \cup { [ZeroOpenPriceMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Close Price Message: 20 bytes                                           *)
(***************************************************************************)

ClosePriceMessage ==
    [ marketId        : Sample(4),
      closePrice      : Sample(8),
      messageDateTime : Sample(8) ]

EncodeClosePriceMessage(message) ==
    message.marketId
        \o message.closePrice
        \o message.messageDateTime

DecodeClosePriceMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET closePrice == ReadBytes(marketId.rest, 8) IN IF ~closePrice.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(closePrice.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    Ok([ marketId        |-> marketId.value,
         closePrice      |-> closePrice.value,
         messageDateTime |-> messageDateTime.value ], messageDateTime.rest)

ZeroClosePriceMessage ==
    [ marketId        |-> [i \in 1 .. 4 |-> 0],
      closePrice      |-> [i \in 1 .. 8 |-> 0],
      messageDateTime |-> [i \in 1 .. 8 |-> 0] ]

(* Close Price Message at zero, then each field in turn at the values it is checked at *)
CheckedClosePriceMessage ==
    { ZeroClosePriceMessage }
        \cup { [ZeroClosePriceMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroClosePriceMessage EXCEPT !.closePrice = one] : one \in Sample(8) }
        \cup { [ZeroClosePriceMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Settlement Price Message: 37 bytes                                      *)
(***************************************************************************)

SettlementPriceMessage ==
    [ marketId                              : Sample(4),
      settlementPriceWithDealPricePrecision : Sample(8),
      messageDateTime                       : Sample(8),
      isOfficial                            : Sample(1),
      valuationDateTime                     : Sample(8),
      settlementPrice                       : Sample(8) ]

EncodeSettlementPriceMessage(message) ==
    message.marketId
        \o message.settlementPriceWithDealPricePrecision
        \o message.messageDateTime
        \o message.isOfficial
        \o message.valuationDateTime
        \o message.settlementPrice

DecodeSettlementPriceMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET settlementPriceWithDealPricePrecision == ReadBytes(marketId.rest, 8) IN IF ~settlementPriceWithDealPricePrecision.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(settlementPriceWithDealPricePrecision.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET isOfficial == ReadBytes(messageDateTime.rest, 1) IN IF ~isOfficial.ok THEN Fail ELSE
    LET valuationDateTime == ReadBytes(isOfficial.rest, 8) IN IF ~valuationDateTime.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(valuationDateTime.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    Ok([ marketId                              |-> marketId.value,
         settlementPriceWithDealPricePrecision |-> settlementPriceWithDealPricePrecision.value,
         messageDateTime                       |-> messageDateTime.value,
         isOfficial                            |-> isOfficial.value,
         valuationDateTime                     |-> valuationDateTime.value,
         settlementPrice                       |-> settlementPrice.value ], settlementPrice.rest)

ZeroSettlementPriceMessage ==
    [ marketId                              |-> [i \in 1 .. 4 |-> 0],
      settlementPriceWithDealPricePrecision |-> [i \in 1 .. 8 |-> 0],
      messageDateTime                       |-> [i \in 1 .. 8 |-> 0],
      isOfficial                            |-> [i \in 1 .. 1 |-> 0],
      valuationDateTime                     |-> [i \in 1 .. 8 |-> 0],
      settlementPrice                       |-> [i \in 1 .. 8 |-> 0] ]

(* Settlement Price Message at zero, then each field in turn at the values it is checked at *)
CheckedSettlementPriceMessage ==
    { ZeroSettlementPriceMessage }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.settlementPriceWithDealPricePrecision = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.isOfficial = one] : one \in Sample(1) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.valuationDateTime = one] : one \in Sample(8) }
        \cup { [ZeroSettlementPriceMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Index Prices Message: 66 bytes                                          *)
(***************************************************************************)

IndexPricesMessage ==
    [ marketId                  : Sample(4),
      price                     : Sample(8),
      shortName                 : Sample(30),
      publishedDateTime         : Sample(8),
      valuationDateApplyingDate : Sample(10),
      endexStatus               : Sample(1),
      altMarketId               : Sample(4),
      indexPriceDenominator     : Sample(1) ]

EncodeIndexPricesMessage(message) ==
    message.marketId
        \o message.price
        \o message.shortName
        \o message.publishedDateTime
        \o message.valuationDateApplyingDate
        \o message.endexStatus
        \o message.altMarketId
        \o message.indexPriceDenominator

DecodeIndexPricesMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET price == ReadBytes(marketId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET shortName == ReadBytes(price.rest, 30) IN IF ~shortName.ok THEN Fail ELSE
    LET publishedDateTime == ReadBytes(shortName.rest, 8) IN IF ~publishedDateTime.ok THEN Fail ELSE
    LET valuationDateApplyingDate == ReadBytes(publishedDateTime.rest, 10) IN IF ~valuationDateApplyingDate.ok THEN Fail ELSE
    LET endexStatus == ReadBytes(valuationDateApplyingDate.rest, 1) IN IF ~endexStatus.ok THEN Fail ELSE
    LET altMarketId == ReadBytes(endexStatus.rest, 4) IN IF ~altMarketId.ok THEN Fail ELSE
    LET indexPriceDenominator == ReadBytes(altMarketId.rest, 1) IN IF ~indexPriceDenominator.ok THEN Fail ELSE
    Ok([ marketId                  |-> marketId.value,
         price                     |-> price.value,
         shortName                 |-> shortName.value,
         publishedDateTime         |-> publishedDateTime.value,
         valuationDateApplyingDate |-> valuationDateApplyingDate.value,
         endexStatus               |-> endexStatus.value,
         altMarketId               |-> altMarketId.value,
         indexPriceDenominator     |-> indexPriceDenominator.value ], indexPriceDenominator.rest)

ZeroIndexPricesMessage ==
    [ marketId                  |-> [i \in 1 .. 4 |-> 0],
      price                     |-> [i \in 1 .. 8 |-> 0],
      shortName                 |-> [i \in 1 .. 30 |-> 0],
      publishedDateTime         |-> [i \in 1 .. 8 |-> 0],
      valuationDateApplyingDate |-> [i \in 1 .. 10 |-> 0],
      endexStatus               |-> [i \in 1 .. 1 |-> 0],
      altMarketId               |-> [i \in 1 .. 4 |-> 0],
      indexPriceDenominator     |-> [i \in 1 .. 1 |-> 0] ]

(* Index Prices Message at zero, then each field in turn at the values it is checked at *)
CheckedIndexPricesMessage ==
    { ZeroIndexPricesMessage }
        \cup { [ZeroIndexPricesMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroIndexPricesMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroIndexPricesMessage EXCEPT !.shortName = one] : one \in Sample(30) }
        \cup { [ZeroIndexPricesMessage EXCEPT !.publishedDateTime = one] : one \in Sample(8) }
        \cup { [ZeroIndexPricesMessage EXCEPT !.valuationDateApplyingDate = one] : one \in Sample(10) }
        \cup { [ZeroIndexPricesMessage EXCEPT !.endexStatus = one] : one \in Sample(1) }
        \cup { [ZeroIndexPricesMessage EXCEPT !.altMarketId = one] : one \in Sample(4) }
        \cup { [ZeroIndexPricesMessage EXCEPT !.indexPriceDenominator = one] : one \in Sample(1) }

(***************************************************************************)
(* End Of Day Market Summary Message: 80 bytes                             *)
(***************************************************************************)

EndOfDayMarketSummaryMessage ==
    [ marketId                                      : Sample(4),
      endOfDayVolume                                : Sample(4),
      blockVolume                                   : Sample(4),
      efsVolume                                     : Sample(4),
      efpVolume                                     : Sample(4),
      openingPrice                                  : Sample(8),
      high                                          : Sample(8),
      low                                           : Sample(8),
      endOfDayVwap                                  : Sample(8),
      endOfDaySettlementPriceWithDealPricePrecision : Sample(8),
      openInterest                                  : Sample(4),
      messageDateTime                               : Sample(8),
      settlementPrice                               : Sample(8) ]

EncodeEndOfDayMarketSummaryMessage(message) ==
    message.marketId
        \o message.endOfDayVolume
        \o message.blockVolume
        \o message.efsVolume
        \o message.efpVolume
        \o message.openingPrice
        \o message.high
        \o message.low
        \o message.endOfDayVwap
        \o message.endOfDaySettlementPriceWithDealPricePrecision
        \o message.openInterest
        \o message.messageDateTime
        \o message.settlementPrice

DecodeEndOfDayMarketSummaryMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET endOfDayVolume == ReadBytes(marketId.rest, 4) IN IF ~endOfDayVolume.ok THEN Fail ELSE
    LET blockVolume == ReadBytes(endOfDayVolume.rest, 4) IN IF ~blockVolume.ok THEN Fail ELSE
    LET efsVolume == ReadBytes(blockVolume.rest, 4) IN IF ~efsVolume.ok THEN Fail ELSE
    LET efpVolume == ReadBytes(efsVolume.rest, 4) IN IF ~efpVolume.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(efpVolume.rest, 8) IN IF ~openingPrice.ok THEN Fail ELSE
    LET high == ReadBytes(openingPrice.rest, 8) IN IF ~high.ok THEN Fail ELSE
    LET low == ReadBytes(high.rest, 8) IN IF ~low.ok THEN Fail ELSE
    LET endOfDayVwap == ReadBytes(low.rest, 8) IN IF ~endOfDayVwap.ok THEN Fail ELSE
    LET endOfDaySettlementPriceWithDealPricePrecision == ReadBytes(endOfDayVwap.rest, 8) IN IF ~endOfDaySettlementPriceWithDealPricePrecision.ok THEN Fail ELSE
    LET openInterest == ReadBytes(endOfDaySettlementPriceWithDealPricePrecision.rest, 4) IN IF ~openInterest.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(openInterest.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(messageDateTime.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    Ok([ marketId                                      |-> marketId.value,
         endOfDayVolume                                |-> endOfDayVolume.value,
         blockVolume                                   |-> blockVolume.value,
         efsVolume                                     |-> efsVolume.value,
         efpVolume                                     |-> efpVolume.value,
         openingPrice                                  |-> openingPrice.value,
         high                                          |-> high.value,
         low                                           |-> low.value,
         endOfDayVwap                                  |-> endOfDayVwap.value,
         endOfDaySettlementPriceWithDealPricePrecision |-> endOfDaySettlementPriceWithDealPricePrecision.value,
         openInterest                                  |-> openInterest.value,
         messageDateTime                               |-> messageDateTime.value,
         settlementPrice                               |-> settlementPrice.value ], settlementPrice.rest)

ZeroEndOfDayMarketSummaryMessage ==
    [ marketId                                      |-> [i \in 1 .. 4 |-> 0],
      endOfDayVolume                                |-> [i \in 1 .. 4 |-> 0],
      blockVolume                                   |-> [i \in 1 .. 4 |-> 0],
      efsVolume                                     |-> [i \in 1 .. 4 |-> 0],
      efpVolume                                     |-> [i \in 1 .. 4 |-> 0],
      openingPrice                                  |-> [i \in 1 .. 8 |-> 0],
      high                                          |-> [i \in 1 .. 8 |-> 0],
      low                                           |-> [i \in 1 .. 8 |-> 0],
      endOfDayVwap                                  |-> [i \in 1 .. 8 |-> 0],
      endOfDaySettlementPriceWithDealPricePrecision |-> [i \in 1 .. 8 |-> 0],
      openInterest                                  |-> [i \in 1 .. 4 |-> 0],
      messageDateTime                               |-> [i \in 1 .. 8 |-> 0],
      settlementPrice                               |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Day Market Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfDayMarketSummaryMessage ==
    { ZeroEndOfDayMarketSummaryMessage }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.endOfDayVolume = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.blockVolume = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.efsVolume = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.efpVolume = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.openingPrice = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.high = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.low = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.endOfDayVwap = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.endOfDaySettlementPriceWithDealPricePrecision = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(4) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMarketSummaryMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Event Message: 13 bytes                                          *)
(***************************************************************************)

MarketEventMessage ==
    [ marketId        : Sample(4),
      eventType       : Sample(1),
      messageDateTime : Sample(8) ]

EncodeMarketEventMessage(message) ==
    message.marketId
        \o message.eventType
        \o message.messageDateTime

DecodeMarketEventMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET eventType == ReadBytes(marketId.rest, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(eventType.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    Ok([ marketId        |-> marketId.value,
         eventType       |-> eventType.value,
         messageDateTime |-> messageDateTime.value ], messageDateTime.rest)

ZeroMarketEventMessage ==
    [ marketId        |-> [i \in 1 .. 4 |-> 0],
      eventType       |-> [i \in 1 .. 1 |-> 0],
      messageDateTime |-> [i \in 1 .. 8 |-> 0] ]

(* Market Event Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketEventMessage ==
    { ZeroMarketEventMessage }
        \cup { [ZeroMarketEventMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroMarketEventMessage EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroMarketEventMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Pre Open Price Indicator Message: 25 bytes                              *)
(***************************************************************************)

PreOpenPriceIndicatorMessage ==
    [ marketId         : Sample(4),
      preOpenPrice     : Sample(8),
      messageDateTime  : Sample(8),
      hasPreOpenVolume : Sample(1),
      preOpenVolume    : Sample(4) ]

EncodePreOpenPriceIndicatorMessage(message) ==
    message.marketId
        \o message.preOpenPrice
        \o message.messageDateTime
        \o message.hasPreOpenVolume
        \o message.preOpenVolume

DecodePreOpenPriceIndicatorMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET preOpenPrice == ReadBytes(marketId.rest, 8) IN IF ~preOpenPrice.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(preOpenPrice.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET hasPreOpenVolume == ReadBytes(messageDateTime.rest, 1) IN IF ~hasPreOpenVolume.ok THEN Fail ELSE
    LET preOpenVolume == ReadBytes(hasPreOpenVolume.rest, 4) IN IF ~preOpenVolume.ok THEN Fail ELSE
    Ok([ marketId         |-> marketId.value,
         preOpenPrice     |-> preOpenPrice.value,
         messageDateTime  |-> messageDateTime.value,
         hasPreOpenVolume |-> hasPreOpenVolume.value,
         preOpenVolume    |-> preOpenVolume.value ], preOpenVolume.rest)

ZeroPreOpenPriceIndicatorMessage ==
    [ marketId         |-> [i \in 1 .. 4 |-> 0],
      preOpenPrice     |-> [i \in 1 .. 8 |-> 0],
      messageDateTime  |-> [i \in 1 .. 8 |-> 0],
      hasPreOpenVolume |-> [i \in 1 .. 1 |-> 0],
      preOpenVolume    |-> [i \in 1 .. 4 |-> 0] ]

(* Pre Open Price Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedPreOpenPriceIndicatorMessage ==
    { ZeroPreOpenPriceIndicatorMessage }
        \cup { [ZeroPreOpenPriceIndicatorMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroPreOpenPriceIndicatorMessage EXCEPT !.preOpenPrice = one] : one \in Sample(8) }
        \cup { [ZeroPreOpenPriceIndicatorMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroPreOpenPriceIndicatorMessage EXCEPT !.hasPreOpenVolume = one] : one \in Sample(1) }
        \cup { [ZeroPreOpenPriceIndicatorMessage EXCEPT !.preOpenVolume = one] : one \in Sample(4) }

(***************************************************************************)
(* Strip Info Message: 88 bytes                                            *)
(***************************************************************************)

StripInfoMessage ==
    [ oldStripId : Sample(2),
      stripType  : Sample(20),
      beginYear  : Sample(2),
      beginMonth : Sample(2),
      beginDay   : Sample(2),
      endYear    : Sample(2),
      endMonth   : Sample(2),
      endDay     : Sample(2),
      stripInfo  : Sample(50),
      stripId    : Sample(4) ]

EncodeStripInfoMessage(message) ==
    message.oldStripId
        \o message.stripType
        \o message.beginYear
        \o message.beginMonth
        \o message.beginDay
        \o message.endYear
        \o message.endMonth
        \o message.endDay
        \o message.stripInfo
        \o message.stripId

DecodeStripInfoMessage(bytes) ==
    LET oldStripId == ReadBytes(bytes, 2) IN IF ~oldStripId.ok THEN Fail ELSE
    LET stripType == ReadBytes(oldStripId.rest, 20) IN IF ~stripType.ok THEN Fail ELSE
    LET beginYear == ReadBytes(stripType.rest, 2) IN IF ~beginYear.ok THEN Fail ELSE
    LET beginMonth == ReadBytes(beginYear.rest, 2) IN IF ~beginMonth.ok THEN Fail ELSE
    LET beginDay == ReadBytes(beginMonth.rest, 2) IN IF ~beginDay.ok THEN Fail ELSE
    LET endYear == ReadBytes(beginDay.rest, 2) IN IF ~endYear.ok THEN Fail ELSE
    LET endMonth == ReadBytes(endYear.rest, 2) IN IF ~endMonth.ok THEN Fail ELSE
    LET endDay == ReadBytes(endMonth.rest, 2) IN IF ~endDay.ok THEN Fail ELSE
    LET stripInfo == ReadBytes(endDay.rest, 50) IN IF ~stripInfo.ok THEN Fail ELSE
    LET stripId == ReadBytes(stripInfo.rest, 4) IN IF ~stripId.ok THEN Fail ELSE
    Ok([ oldStripId |-> oldStripId.value,
         stripType  |-> stripType.value,
         beginYear  |-> beginYear.value,
         beginMonth |-> beginMonth.value,
         beginDay   |-> beginDay.value,
         endYear    |-> endYear.value,
         endMonth   |-> endMonth.value,
         endDay     |-> endDay.value,
         stripInfo  |-> stripInfo.value,
         stripId    |-> stripId.value ], stripId.rest)

ZeroStripInfoMessage ==
    [ oldStripId |-> [i \in 1 .. 2 |-> 0],
      stripType  |-> [i \in 1 .. 20 |-> 0],
      beginYear  |-> [i \in 1 .. 2 |-> 0],
      beginMonth |-> [i \in 1 .. 2 |-> 0],
      beginDay   |-> [i \in 1 .. 2 |-> 0],
      endYear    |-> [i \in 1 .. 2 |-> 0],
      endMonth   |-> [i \in 1 .. 2 |-> 0],
      endDay     |-> [i \in 1 .. 2 |-> 0],
      stripInfo  |-> [i \in 1 .. 50 |-> 0],
      stripId    |-> [i \in 1 .. 4 |-> 0] ]

(* Strip Info Message at zero, then each field in turn at the values it is checked at *)
CheckedStripInfoMessage ==
    { ZeroStripInfoMessage }
        \cup { [ZeroStripInfoMessage EXCEPT !.oldStripId = one] : one \in Sample(2) }
        \cup { [ZeroStripInfoMessage EXCEPT !.stripType = one] : one \in Sample(20) }
        \cup { [ZeroStripInfoMessage EXCEPT !.beginYear = one] : one \in Sample(2) }
        \cup { [ZeroStripInfoMessage EXCEPT !.beginMonth = one] : one \in Sample(2) }
        \cup { [ZeroStripInfoMessage EXCEPT !.beginDay = one] : one \in Sample(2) }
        \cup { [ZeroStripInfoMessage EXCEPT !.endYear = one] : one \in Sample(2) }
        \cup { [ZeroStripInfoMessage EXCEPT !.endMonth = one] : one \in Sample(2) }
        \cup { [ZeroStripInfoMessage EXCEPT !.endDay = one] : one \in Sample(2) }
        \cup { [ZeroStripInfoMessage EXCEPT !.stripInfo = one] : one \in Sample(50) }
        \cup { [ZeroStripInfoMessage EXCEPT !.stripId = one] : one \in Sample(4) }

(***************************************************************************)
(* Interval Price Limit Notification Message: 35 bytes                     *)
(***************************************************************************)

IntervalPriceLimitNotificationMessage ==
    [ marketId             : Sample(4),
      iplTplHoldType       : Sample(1),
      notificationDateTime : Sample(8),
      isUp                 : Sample(1),
      iplTplHoldDuration   : Sample(4),
      iplTplUp             : Sample(8),
      iplTplDown           : Sample(8),
      iplTplType           : Sample(1) ]

EncodeIntervalPriceLimitNotificationMessage(message) ==
    message.marketId
        \o message.iplTplHoldType
        \o message.notificationDateTime
        \o message.isUp
        \o message.iplTplHoldDuration
        \o message.iplTplUp
        \o message.iplTplDown
        \o message.iplTplType

DecodeIntervalPriceLimitNotificationMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET iplTplHoldType == ReadBytes(marketId.rest, 1) IN IF ~iplTplHoldType.ok THEN Fail ELSE
    LET notificationDateTime == ReadBytes(iplTplHoldType.rest, 8) IN IF ~notificationDateTime.ok THEN Fail ELSE
    LET isUp == ReadBytes(notificationDateTime.rest, 1) IN IF ~isUp.ok THEN Fail ELSE
    LET iplTplHoldDuration == ReadBytes(isUp.rest, 4) IN IF ~iplTplHoldDuration.ok THEN Fail ELSE
    LET iplTplUp == ReadBytes(iplTplHoldDuration.rest, 8) IN IF ~iplTplUp.ok THEN Fail ELSE
    LET iplTplDown == ReadBytes(iplTplUp.rest, 8) IN IF ~iplTplDown.ok THEN Fail ELSE
    LET iplTplType == ReadBytes(iplTplDown.rest, 1) IN IF ~iplTplType.ok THEN Fail ELSE
    Ok([ marketId             |-> marketId.value,
         iplTplHoldType       |-> iplTplHoldType.value,
         notificationDateTime |-> notificationDateTime.value,
         isUp                 |-> isUp.value,
         iplTplHoldDuration   |-> iplTplHoldDuration.value,
         iplTplUp             |-> iplTplUp.value,
         iplTplDown           |-> iplTplDown.value,
         iplTplType           |-> iplTplType.value ], iplTplType.rest)

ZeroIntervalPriceLimitNotificationMessage ==
    [ marketId             |-> [i \in 1 .. 4 |-> 0],
      iplTplHoldType       |-> [i \in 1 .. 1 |-> 0],
      notificationDateTime |-> [i \in 1 .. 8 |-> 0],
      isUp                 |-> [i \in 1 .. 1 |-> 0],
      iplTplHoldDuration   |-> [i \in 1 .. 4 |-> 0],
      iplTplUp             |-> [i \in 1 .. 8 |-> 0],
      iplTplDown           |-> [i \in 1 .. 8 |-> 0],
      iplTplType           |-> [i \in 1 .. 1 |-> 0] ]

(* Interval Price Limit Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedIntervalPriceLimitNotificationMessage ==
    { ZeroIntervalPriceLimitNotificationMessage }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.iplTplHoldType = one] : one \in Sample(1) }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.notificationDateTime = one] : one \in Sample(8) }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.isUp = one] : one \in Sample(1) }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.iplTplHoldDuration = one] : one \in Sample(4) }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.iplTplUp = one] : one \in Sample(8) }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.iplTplDown = one] : one \in Sample(8) }
        \cup { [ZeroIntervalPriceLimitNotificationMessage EXCEPT !.iplTplType = one] : one \in Sample(1) }

(***************************************************************************)
(* Leg Definition: 26 bytes                                                *)
(***************************************************************************)

LegDefinition ==
    [ legBodyLength            : Sample(1),
      legMarketId              : Sample(4),
      legRatioObsolete         : Sample(2),
      legSide                  : Sample(1),
      legStrategyCode          : Sample(2),
      legRatioQtyNumerator     : Sample(4),
      legRatioQtyDenominator   : Sample(4),
      legRatioPriceNumerator   : Sample(4),
      legRatioPriceDenominator : Sample(4) ]

EncodeLegDefinition(message) ==
    message.legBodyLength
        \o message.legMarketId
        \o message.legRatioObsolete
        \o message.legSide
        \o message.legStrategyCode
        \o message.legRatioQtyNumerator
        \o message.legRatioQtyDenominator
        \o message.legRatioPriceNumerator
        \o message.legRatioPriceDenominator

DecodeLegDefinition(bytes) ==
    LET legBodyLength == ReadBytes(bytes, 1) IN IF ~legBodyLength.ok THEN Fail ELSE
    LET legMarketId == ReadBytes(legBodyLength.rest, 4) IN IF ~legMarketId.ok THEN Fail ELSE
    LET legRatioObsolete == ReadBytes(legMarketId.rest, 2) IN IF ~legRatioObsolete.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioObsolete.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legStrategyCode == ReadBytes(legSide.rest, 2) IN IF ~legStrategyCode.ok THEN Fail ELSE
    LET legRatioQtyNumerator == ReadBytes(legStrategyCode.rest, 4) IN IF ~legRatioQtyNumerator.ok THEN Fail ELSE
    LET legRatioQtyDenominator == ReadBytes(legRatioQtyNumerator.rest, 4) IN IF ~legRatioQtyDenominator.ok THEN Fail ELSE
    LET legRatioPriceNumerator == ReadBytes(legRatioQtyDenominator.rest, 4) IN IF ~legRatioPriceNumerator.ok THEN Fail ELSE
    LET legRatioPriceDenominator == ReadBytes(legRatioPriceNumerator.rest, 4) IN IF ~legRatioPriceDenominator.ok THEN Fail ELSE
    Ok([ legBodyLength            |-> legBodyLength.value,
         legMarketId              |-> legMarketId.value,
         legRatioObsolete         |-> legRatioObsolete.value,
         legSide                  |-> legSide.value,
         legStrategyCode          |-> legStrategyCode.value,
         legRatioQtyNumerator     |-> legRatioQtyNumerator.value,
         legRatioQtyDenominator   |-> legRatioQtyDenominator.value,
         legRatioPriceNumerator   |-> legRatioPriceNumerator.value,
         legRatioPriceDenominator |-> legRatioPriceDenominator.value ], legRatioPriceDenominator.rest)

ZeroLegDefinition ==
    [ legBodyLength            |-> [i \in 1 .. 1 |-> 0],
      legMarketId              |-> [i \in 1 .. 4 |-> 0],
      legRatioObsolete         |-> [i \in 1 .. 2 |-> 0],
      legSide                  |-> [i \in 1 .. 1 |-> 0],
      legStrategyCode          |-> [i \in 1 .. 2 |-> 0],
      legRatioQtyNumerator     |-> [i \in 1 .. 4 |-> 0],
      legRatioQtyDenominator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceNumerator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceDenominator |-> [i \in 1 .. 4 |-> 0] ]

(* Leg Definition at zero, then each field in turn at the values it is checked at *)
CheckedLegDefinition ==
    { ZeroLegDefinition }
        \cup { [ZeroLegDefinition EXCEPT !.legBodyLength = one] : one \in Sample(1) }
        \cup { [ZeroLegDefinition EXCEPT !.legMarketId = one] : one \in Sample(4) }
        \cup { [ZeroLegDefinition EXCEPT !.legRatioObsolete = one] : one \in Sample(2) }
        \cup { [ZeroLegDefinition EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroLegDefinition EXCEPT !.legStrategyCode = one] : one \in Sample(2) }
        \cup { [ZeroLegDefinition EXCEPT !.legRatioQtyNumerator = one] : one \in Sample(4) }
        \cup { [ZeroLegDefinition EXCEPT !.legRatioQtyDenominator = one] : one \in Sample(4) }
        \cup { [ZeroLegDefinition EXCEPT !.legRatioPriceNumerator = one] : one \in Sample(4) }
        \cup { [ZeroLegDefinition EXCEPT !.legRatioPriceDenominator = one] : one \in Sample(4) }

(* A run of Leg Definition, written one after another *)
RECURSIVE EncodeLegDefinitionList(_)
EncodeLegDefinitionList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegDefinition(Head(messages)) \o EncodeLegDefinitionList(Tail(messages))

(* As many Leg Definition as the field that counts them says *)
RECURSIVE ReadLegDefinitionList(_, _)
ReadLegDefinitionList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegDefinition(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegDefinitionList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Leg Definition of each kind, for the lists that carry them *)
OneLegDefinition == { ZeroLegDefinition }

(***************************************************************************)
(* Extra Leg Definition: 26 bytes                                          *)
(***************************************************************************)

ExtraLegDefinition ==
    [ legBodyLength            : Sample(1),
      legMarketId              : Sample(4),
      reserved2                : Sample(2),
      legSide                  : Sample(1),
      legStrategyCode          : Sample(2),
      legRatioQtyNumerator     : Sample(4),
      legRatioQtyDenominator   : Sample(4),
      legRatioPriceNumerator   : Sample(4),
      legRatioPriceDenominator : Sample(4) ]

EncodeExtraLegDefinition(message) ==
    message.legBodyLength
        \o message.legMarketId
        \o message.reserved2
        \o message.legSide
        \o message.legStrategyCode
        \o message.legRatioQtyNumerator
        \o message.legRatioQtyDenominator
        \o message.legRatioPriceNumerator
        \o message.legRatioPriceDenominator

DecodeExtraLegDefinition(bytes) ==
    LET legBodyLength == ReadBytes(bytes, 1) IN IF ~legBodyLength.ok THEN Fail ELSE
    LET legMarketId == ReadBytes(legBodyLength.rest, 4) IN IF ~legMarketId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(legMarketId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET legSide == ReadBytes(reserved2.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legStrategyCode == ReadBytes(legSide.rest, 2) IN IF ~legStrategyCode.ok THEN Fail ELSE
    LET legRatioQtyNumerator == ReadBytes(legStrategyCode.rest, 4) IN IF ~legRatioQtyNumerator.ok THEN Fail ELSE
    LET legRatioQtyDenominator == ReadBytes(legRatioQtyNumerator.rest, 4) IN IF ~legRatioQtyDenominator.ok THEN Fail ELSE
    LET legRatioPriceNumerator == ReadBytes(legRatioQtyDenominator.rest, 4) IN IF ~legRatioPriceNumerator.ok THEN Fail ELSE
    LET legRatioPriceDenominator == ReadBytes(legRatioPriceNumerator.rest, 4) IN IF ~legRatioPriceDenominator.ok THEN Fail ELSE
    Ok([ legBodyLength            |-> legBodyLength.value,
         legMarketId              |-> legMarketId.value,
         reserved2                |-> reserved2.value,
         legSide                  |-> legSide.value,
         legStrategyCode          |-> legStrategyCode.value,
         legRatioQtyNumerator     |-> legRatioQtyNumerator.value,
         legRatioQtyDenominator   |-> legRatioQtyDenominator.value,
         legRatioPriceNumerator   |-> legRatioPriceNumerator.value,
         legRatioPriceDenominator |-> legRatioPriceDenominator.value ], legRatioPriceDenominator.rest)

ZeroExtraLegDefinition ==
    [ legBodyLength            |-> [i \in 1 .. 1 |-> 0],
      legMarketId              |-> [i \in 1 .. 4 |-> 0],
      reserved2                |-> [i \in 1 .. 2 |-> 0],
      legSide                  |-> [i \in 1 .. 1 |-> 0],
      legStrategyCode          |-> [i \in 1 .. 2 |-> 0],
      legRatioQtyNumerator     |-> [i \in 1 .. 4 |-> 0],
      legRatioQtyDenominator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceNumerator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceDenominator |-> [i \in 1 .. 4 |-> 0] ]

(* Extra Leg Definition at zero, then each field in turn at the values it is checked at *)
CheckedExtraLegDefinition ==
    { ZeroExtraLegDefinition }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legBodyLength = one] : one \in Sample(1) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legMarketId = one] : one \in Sample(4) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legStrategyCode = one] : one \in Sample(2) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legRatioQtyNumerator = one] : one \in Sample(4) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legRatioQtyDenominator = one] : one \in Sample(4) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legRatioPriceNumerator = one] : one \in Sample(4) }
        \cup { [ZeroExtraLegDefinition EXCEPT !.legRatioPriceDenominator = one] : one \in Sample(4) }

(* A run of Extra Leg Definition, written one after another *)
RECURSIVE EncodeExtraLegDefinitionList(_)
EncodeExtraLegDefinitionList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeExtraLegDefinition(Head(messages)) \o EncodeExtraLegDefinitionList(Tail(messages))

(* As many Extra Leg Definition as the field that counts them says *)
RECURSIVE ReadExtraLegDefinitionList(_, _)
ReadExtraLegDefinitionList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeExtraLegDefinition(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadExtraLegDefinitionList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Extra Leg Definition of each kind, for the lists that carry them *)
OneExtraLegDefinition == { ZeroExtraLegDefinition }

(***************************************************************************)
(* New Futures Strategy Definition Message                                 *)
(***************************************************************************)

NewFuturesStrategyDefinitionMessage ==
    [ marketId                           : Sample(4),
      futuresContractSymbol              : Sample(70),
      tradingStatus                      : Sample(1),
      orderPriceDenominator              : Sample(1),
      incrementPrice                     : Sample(4),
      incrementQty                       : Sample(4),
      minQty                             : Sample(4),
      legDefinition                      : SampleLists(OneLegDefinition),
      securitySubType                    : Sample(2),
      isBlockOnly                        : Sample(1),
      strategySymbol                     : Sample(18),
      gtAllowed                          : Sample(1),
      reserved4                          : Sample(4),
      mifidRegulatedMarket               : Sample(1),
      marketDesc                         : Sample(120),
      maturityYear                       : Sample(2),
      maturityMonth                      : Sample(2),
      maturityDay                        : Sample(2),
      dealPriceDenominator               : Sample(1),
      unitQuantity                       : Sample(4),
      numDecimalsOptionsPrice            : Sample(1),
      allowOptions                       : Sample(1),
      clearedAlias                       : Sample(15),
      allowsImplied                      : Sample(1),
      minPrice                           : Sample(8),
      maxPrice                           : Sample(8),
      productName                        : Sample(62),
      hubAlias                           : Sample(80),
      stripName                          : Sample(39),
      isTradable                         : Sample(1),
      settlePriceDenominator             : Sample(1),
      micCode                            : Sample(4),
      unitQtyDenominator                 : Sample(1),
      hedgeOnly                          : Sample(1),
      exchangeSilo                       : Sample(1),
      offExchangeIncrementQtyDenominator : Sample(1),
      offExchangeIncrementQty            : Sample(4),
      offExchangeIncrementPrice          : Sample(4),
      offExchangeIncrementOptionPrice    : Sample(4),
      productId                          : Sample(4),
      hubId                              : Sample(4),
      stripId                            : Sample(4),
      underlyingIsin                     : Sample(12),
      testMarketIndicator                : Sample(1),
      legDealSuppressed                  : Sample(1),
      oldNumOfCycles                     : Sample(2),
      marketTypeId                       : Sample(2),
      overrideBlockMin                   : Sample(1),
      extraLegDefinition                 : SampleLists(OneExtraLegDefinition),
      numOfCycles                        : Sample(4),
      unitOfMeasure                      : Sample(30),
      currency                           : Sample(20) ]

EncodeNewFuturesStrategyDefinitionMessage(message) ==
    message.marketId
        \o message.futuresContractSymbol
        \o message.tradingStatus
        \o message.orderPriceDenominator
        \o message.incrementPrice
        \o message.incrementQty
        \o message.minQty
        \o EncodeUIntBE(Len(message.legDefinition), 1)
        \o EncodeLegDefinitionList(message.legDefinition)
        \o message.securitySubType
        \o message.isBlockOnly
        \o message.strategySymbol
        \o message.gtAllowed
        \o message.reserved4
        \o message.mifidRegulatedMarket
        \o message.marketDesc
        \o message.maturityYear
        \o message.maturityMonth
        \o message.maturityDay
        \o message.dealPriceDenominator
        \o message.unitQuantity
        \o message.numDecimalsOptionsPrice
        \o message.allowOptions
        \o message.clearedAlias
        \o message.allowsImplied
        \o message.minPrice
        \o message.maxPrice
        \o message.productName
        \o message.hubAlias
        \o message.stripName
        \o message.isTradable
        \o message.settlePriceDenominator
        \o message.micCode
        \o message.unitQtyDenominator
        \o message.hedgeOnly
        \o message.exchangeSilo
        \o message.offExchangeIncrementQtyDenominator
        \o message.offExchangeIncrementQty
        \o message.offExchangeIncrementPrice
        \o message.offExchangeIncrementOptionPrice
        \o message.productId
        \o message.hubId
        \o message.stripId
        \o message.underlyingIsin
        \o message.testMarketIndicator
        \o message.legDealSuppressed
        \o message.oldNumOfCycles
        \o message.marketTypeId
        \o message.overrideBlockMin
        \o EncodeUIntBE(Len(message.extraLegDefinition), 1)
        \o EncodeExtraLegDefinitionList(message.extraLegDefinition)
        \o message.numOfCycles
        \o message.unitOfMeasure
        \o message.currency

DecodeNewFuturesStrategyDefinitionMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET futuresContractSymbol == ReadBytes(marketId.rest, 70) IN IF ~futuresContractSymbol.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(futuresContractSymbol.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET orderPriceDenominator == ReadBytes(tradingStatus.rest, 1) IN IF ~orderPriceDenominator.ok THEN Fail ELSE
    LET incrementPrice == ReadBytes(orderPriceDenominator.rest, 4) IN IF ~incrementPrice.ok THEN Fail ELSE
    LET incrementQty == ReadBytes(incrementPrice.rest, 4) IN IF ~incrementQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(incrementQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET numberOfLegDefinitions == ReadUIntBE(minQty.rest, 1) IN IF ~numberOfLegDefinitions.ok THEN Fail ELSE
    LET legDefinition == ReadLegDefinitionList(numberOfLegDefinitions.rest, numberOfLegDefinitions.value) IN IF ~legDefinition.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(legDefinition.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET isBlockOnly == ReadBytes(securitySubType.rest, 1) IN IF ~isBlockOnly.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(isBlockOnly.rest, 18) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET gtAllowed == ReadBytes(strategySymbol.rest, 1) IN IF ~gtAllowed.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(gtAllowed.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET mifidRegulatedMarket == ReadBytes(reserved4.rest, 1) IN IF ~mifidRegulatedMarket.ok THEN Fail ELSE
    LET marketDesc == ReadBytes(mifidRegulatedMarket.rest, 120) IN IF ~marketDesc.ok THEN Fail ELSE
    LET maturityYear == ReadBytes(marketDesc.rest, 2) IN IF ~maturityYear.ok THEN Fail ELSE
    LET maturityMonth == ReadBytes(maturityYear.rest, 2) IN IF ~maturityMonth.ok THEN Fail ELSE
    LET maturityDay == ReadBytes(maturityMonth.rest, 2) IN IF ~maturityDay.ok THEN Fail ELSE
    LET dealPriceDenominator == ReadBytes(maturityDay.rest, 1) IN IF ~dealPriceDenominator.ok THEN Fail ELSE
    LET unitQuantity == ReadBytes(dealPriceDenominator.rest, 4) IN IF ~unitQuantity.ok THEN Fail ELSE
    LET numDecimalsOptionsPrice == ReadBytes(unitQuantity.rest, 1) IN IF ~numDecimalsOptionsPrice.ok THEN Fail ELSE
    LET allowOptions == ReadBytes(numDecimalsOptionsPrice.rest, 1) IN IF ~allowOptions.ok THEN Fail ELSE
    LET clearedAlias == ReadBytes(allowOptions.rest, 15) IN IF ~clearedAlias.ok THEN Fail ELSE
    LET allowsImplied == ReadBytes(clearedAlias.rest, 1) IN IF ~allowsImplied.ok THEN Fail ELSE
    LET minPrice == ReadBytes(allowsImplied.rest, 8) IN IF ~minPrice.ok THEN Fail ELSE
    LET maxPrice == ReadBytes(minPrice.rest, 8) IN IF ~maxPrice.ok THEN Fail ELSE
    LET productName == ReadBytes(maxPrice.rest, 62) IN IF ~productName.ok THEN Fail ELSE
    LET hubAlias == ReadBytes(productName.rest, 80) IN IF ~hubAlias.ok THEN Fail ELSE
    LET stripName == ReadBytes(hubAlias.rest, 39) IN IF ~stripName.ok THEN Fail ELSE
    LET isTradable == ReadBytes(stripName.rest, 1) IN IF ~isTradable.ok THEN Fail ELSE
    LET settlePriceDenominator == ReadBytes(isTradable.rest, 1) IN IF ~settlePriceDenominator.ok THEN Fail ELSE
    LET micCode == ReadBytes(settlePriceDenominator.rest, 4) IN IF ~micCode.ok THEN Fail ELSE
    LET unitQtyDenominator == ReadBytes(micCode.rest, 1) IN IF ~unitQtyDenominator.ok THEN Fail ELSE
    LET hedgeOnly == ReadBytes(unitQtyDenominator.rest, 1) IN IF ~hedgeOnly.ok THEN Fail ELSE
    LET exchangeSilo == ReadBytes(hedgeOnly.rest, 1) IN IF ~exchangeSilo.ok THEN Fail ELSE
    LET offExchangeIncrementQtyDenominator == ReadBytes(exchangeSilo.rest, 1) IN IF ~offExchangeIncrementQtyDenominator.ok THEN Fail ELSE
    LET offExchangeIncrementQty == ReadBytes(offExchangeIncrementQtyDenominator.rest, 4) IN IF ~offExchangeIncrementQty.ok THEN Fail ELSE
    LET offExchangeIncrementPrice == ReadBytes(offExchangeIncrementQty.rest, 4) IN IF ~offExchangeIncrementPrice.ok THEN Fail ELSE
    LET offExchangeIncrementOptionPrice == ReadBytes(offExchangeIncrementPrice.rest, 4) IN IF ~offExchangeIncrementOptionPrice.ok THEN Fail ELSE
    LET productId == ReadBytes(offExchangeIncrementOptionPrice.rest, 4) IN IF ~productId.ok THEN Fail ELSE
    LET hubId == ReadBytes(productId.rest, 4) IN IF ~hubId.ok THEN Fail ELSE
    LET stripId == ReadBytes(hubId.rest, 4) IN IF ~stripId.ok THEN Fail ELSE
    LET underlyingIsin == ReadBytes(stripId.rest, 12) IN IF ~underlyingIsin.ok THEN Fail ELSE
    LET testMarketIndicator == ReadBytes(underlyingIsin.rest, 1) IN IF ~testMarketIndicator.ok THEN Fail ELSE
    LET legDealSuppressed == ReadBytes(testMarketIndicator.rest, 1) IN IF ~legDealSuppressed.ok THEN Fail ELSE
    LET oldNumOfCycles == ReadBytes(legDealSuppressed.rest, 2) IN IF ~oldNumOfCycles.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(oldNumOfCycles.rest, 2) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET overrideBlockMin == ReadBytes(marketTypeId.rest, 1) IN IF ~overrideBlockMin.ok THEN Fail ELSE
    LET numberOfExtraLegDefinitions == ReadUIntBE(overrideBlockMin.rest, 1) IN IF ~numberOfExtraLegDefinitions.ok THEN Fail ELSE
    LET extraLegDefinition == ReadExtraLegDefinitionList(numberOfExtraLegDefinitions.rest, numberOfExtraLegDefinitions.value) IN IF ~extraLegDefinition.ok THEN Fail ELSE
    LET numOfCycles == ReadBytes(extraLegDefinition.rest, 4) IN IF ~numOfCycles.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(numOfCycles.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET currency == ReadBytes(unitOfMeasure.rest, 20) IN IF ~currency.ok THEN Fail ELSE
    Ok([ marketId                           |-> marketId.value,
         futuresContractSymbol              |-> futuresContractSymbol.value,
         tradingStatus                      |-> tradingStatus.value,
         orderPriceDenominator              |-> orderPriceDenominator.value,
         incrementPrice                     |-> incrementPrice.value,
         incrementQty                       |-> incrementQty.value,
         minQty                             |-> minQty.value,
         legDefinition                      |-> legDefinition.value,
         securitySubType                    |-> securitySubType.value,
         isBlockOnly                        |-> isBlockOnly.value,
         strategySymbol                     |-> strategySymbol.value,
         gtAllowed                          |-> gtAllowed.value,
         reserved4                          |-> reserved4.value,
         mifidRegulatedMarket               |-> mifidRegulatedMarket.value,
         marketDesc                         |-> marketDesc.value,
         maturityYear                       |-> maturityYear.value,
         maturityMonth                      |-> maturityMonth.value,
         maturityDay                        |-> maturityDay.value,
         dealPriceDenominator               |-> dealPriceDenominator.value,
         unitQuantity                       |-> unitQuantity.value,
         numDecimalsOptionsPrice            |-> numDecimalsOptionsPrice.value,
         allowOptions                       |-> allowOptions.value,
         clearedAlias                       |-> clearedAlias.value,
         allowsImplied                      |-> allowsImplied.value,
         minPrice                           |-> minPrice.value,
         maxPrice                           |-> maxPrice.value,
         productName                        |-> productName.value,
         hubAlias                           |-> hubAlias.value,
         stripName                          |-> stripName.value,
         isTradable                         |-> isTradable.value,
         settlePriceDenominator             |-> settlePriceDenominator.value,
         micCode                            |-> micCode.value,
         unitQtyDenominator                 |-> unitQtyDenominator.value,
         hedgeOnly                          |-> hedgeOnly.value,
         exchangeSilo                       |-> exchangeSilo.value,
         offExchangeIncrementQtyDenominator |-> offExchangeIncrementQtyDenominator.value,
         offExchangeIncrementQty            |-> offExchangeIncrementQty.value,
         offExchangeIncrementPrice          |-> offExchangeIncrementPrice.value,
         offExchangeIncrementOptionPrice    |-> offExchangeIncrementOptionPrice.value,
         productId                          |-> productId.value,
         hubId                              |-> hubId.value,
         stripId                            |-> stripId.value,
         underlyingIsin                     |-> underlyingIsin.value,
         testMarketIndicator                |-> testMarketIndicator.value,
         legDealSuppressed                  |-> legDealSuppressed.value,
         oldNumOfCycles                     |-> oldNumOfCycles.value,
         marketTypeId                       |-> marketTypeId.value,
         overrideBlockMin                   |-> overrideBlockMin.value,
         extraLegDefinition                 |-> extraLegDefinition.value,
         numOfCycles                        |-> numOfCycles.value,
         unitOfMeasure                      |-> unitOfMeasure.value,
         currency                           |-> currency.value ], currency.rest)

ZeroNewFuturesStrategyDefinitionMessage ==
    [ marketId                           |-> [i \in 1 .. 4 |-> 0],
      futuresContractSymbol              |-> [i \in 1 .. 70 |-> 0],
      tradingStatus                      |-> [i \in 1 .. 1 |-> 0],
      orderPriceDenominator              |-> [i \in 1 .. 1 |-> 0],
      incrementPrice                     |-> [i \in 1 .. 4 |-> 0],
      incrementQty                       |-> [i \in 1 .. 4 |-> 0],
      minQty                             |-> [i \in 1 .. 4 |-> 0],
      legDefinition                      |-> << >>,
      securitySubType                    |-> [i \in 1 .. 2 |-> 0],
      isBlockOnly                        |-> [i \in 1 .. 1 |-> 0],
      strategySymbol                     |-> [i \in 1 .. 18 |-> 0],
      gtAllowed                          |-> [i \in 1 .. 1 |-> 0],
      reserved4                          |-> [i \in 1 .. 4 |-> 0],
      mifidRegulatedMarket               |-> [i \in 1 .. 1 |-> 0],
      marketDesc                         |-> [i \in 1 .. 120 |-> 0],
      maturityYear                       |-> [i \in 1 .. 2 |-> 0],
      maturityMonth                      |-> [i \in 1 .. 2 |-> 0],
      maturityDay                        |-> [i \in 1 .. 2 |-> 0],
      dealPriceDenominator               |-> [i \in 1 .. 1 |-> 0],
      unitQuantity                       |-> [i \in 1 .. 4 |-> 0],
      numDecimalsOptionsPrice            |-> [i \in 1 .. 1 |-> 0],
      allowOptions                       |-> [i \in 1 .. 1 |-> 0],
      clearedAlias                       |-> [i \in 1 .. 15 |-> 0],
      allowsImplied                      |-> [i \in 1 .. 1 |-> 0],
      minPrice                           |-> [i \in 1 .. 8 |-> 0],
      maxPrice                           |-> [i \in 1 .. 8 |-> 0],
      productName                        |-> [i \in 1 .. 62 |-> 0],
      hubAlias                           |-> [i \in 1 .. 80 |-> 0],
      stripName                          |-> [i \in 1 .. 39 |-> 0],
      isTradable                         |-> [i \in 1 .. 1 |-> 0],
      settlePriceDenominator             |-> [i \in 1 .. 1 |-> 0],
      micCode                            |-> [i \in 1 .. 4 |-> 0],
      unitQtyDenominator                 |-> [i \in 1 .. 1 |-> 0],
      hedgeOnly                          |-> [i \in 1 .. 1 |-> 0],
      exchangeSilo                       |-> [i \in 1 .. 1 |-> 0],
      offExchangeIncrementQtyDenominator |-> [i \in 1 .. 1 |-> 0],
      offExchangeIncrementQty            |-> [i \in 1 .. 4 |-> 0],
      offExchangeIncrementPrice          |-> [i \in 1 .. 4 |-> 0],
      offExchangeIncrementOptionPrice    |-> [i \in 1 .. 4 |-> 0],
      productId                          |-> [i \in 1 .. 4 |-> 0],
      hubId                              |-> [i \in 1 .. 4 |-> 0],
      stripId                            |-> [i \in 1 .. 4 |-> 0],
      underlyingIsin                     |-> [i \in 1 .. 12 |-> 0],
      testMarketIndicator                |-> [i \in 1 .. 1 |-> 0],
      legDealSuppressed                  |-> [i \in 1 .. 1 |-> 0],
      oldNumOfCycles                     |-> [i \in 1 .. 2 |-> 0],
      marketTypeId                       |-> [i \in 1 .. 2 |-> 0],
      overrideBlockMin                   |-> [i \in 1 .. 1 |-> 0],
      extraLegDefinition                 |-> << >>,
      numOfCycles                        |-> [i \in 1 .. 4 |-> 0],
      unitOfMeasure                      |-> [i \in 1 .. 30 |-> 0],
      currency                           |-> [i \in 1 .. 20 |-> 0] ]

(* New Futures Strategy Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedNewFuturesStrategyDefinitionMessage ==
    { ZeroNewFuturesStrategyDefinitionMessage }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.futuresContractSymbol = one] : one \in Sample(70) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.orderPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.incrementPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.incrementQty = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.legDefinition = one] : one \in SampleLists(OneLegDefinition) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.isBlockOnly = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.strategySymbol = one] : one \in Sample(18) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.gtAllowed = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.mifidRegulatedMarket = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.marketDesc = one] : one \in Sample(120) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.maturityYear = one] : one \in Sample(2) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.maturityMonth = one] : one \in Sample(2) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.maturityDay = one] : one \in Sample(2) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.dealPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.unitQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.numDecimalsOptionsPrice = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.allowOptions = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.clearedAlias = one] : one \in Sample(15) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.allowsImplied = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.minPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.maxPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.productName = one] : one \in Sample(62) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.hubAlias = one] : one \in Sample(80) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.stripName = one] : one \in Sample(39) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.isTradable = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.settlePriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.micCode = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.unitQtyDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.hedgeOnly = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.exchangeSilo = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.offExchangeIncrementQtyDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.offExchangeIncrementQty = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.offExchangeIncrementPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.offExchangeIncrementOptionPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.hubId = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.stripId = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.underlyingIsin = one] : one \in Sample(12) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.testMarketIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.legDealSuppressed = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.oldNumOfCycles = one] : one \in Sample(2) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.marketTypeId = one] : one \in Sample(2) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.overrideBlockMin = one] : one \in Sample(1) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.extraLegDefinition = one] : one \in SampleLists(OneExtraLegDefinition) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.numOfCycles = one] : one \in Sample(4) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroNewFuturesStrategyDefinitionMessage EXCEPT !.currency = one] : one \in Sample(20) }

(***************************************************************************)
(* New Expiry Message: 515 bytes                                           *)
(***************************************************************************)

NewExpiryMessage ==
    [ marketId                           : Sample(4),
      marketTypeId                       : Sample(2),
      orderPriceDenominator              : Sample(1),
      incrementPrice                     : Sample(4),
      incrementQty                       : Sample(4),
      lotSize                            : Sample(4),
      marketDesc                         : Sample(120),
      maturityYear                       : Sample(2),
      maturityMonth                      : Sample(2),
      maturityDay                        : Sample(2),
      dealPriceDenominator               : Sample(1),
      minQty                             : Sample(4),
      unitQuantity                       : Sample(4),
      currency                           : Sample(20),
      clearedAlias                       : Sample(15),
      minPrice                           : Sample(8),
      maxPrice                           : Sample(8),
      productId                          : Sample(4),
      productName                        : Sample(62),
      hubId                              : Sample(4),
      hubAlias                           : Sample(80),
      stripId                            : Sample(4),
      stripName                          : Sample(39),
      settlePriceDenominator             : Sample(1),
      micCode                            : Sample(4),
      unitQtyDenominator                 : Sample(1),
      offExchangeIncrementQtyDenominator : Sample(1),
      offExchangeIncrementQty            : Sample(4),
      offExchangeIncrementPrice          : Sample(4),
      offExchangeIncrementOptionPrice    : Sample(4),
      contractSymbol                     : Sample(35),
      underlyingIsin                     : Sample(12),
      numDecimalsOptionsPrice            : Sample(1),
      hedgeMarketId                      : Sample(4),
      settlementType                     : Sample(1),
      gtAllowed                          : Sample(1),
      crossOrderSupported                : Sample(1),
      unitOfMeasure                      : Sample(30),
      mifidRegulatedMarket               : Sample(1),
      screenLastTradeYear                : Sample(2),
      screenLastTradeMonth               : Sample(2),
      screenLastTradeDay                 : Sample(2),
      oldNumOfCycles                     : Sample(2),
      numOfCycles                        : Sample(4) ]

EncodeNewExpiryMessage(message) ==
    message.marketId
        \o message.marketTypeId
        \o message.orderPriceDenominator
        \o message.incrementPrice
        \o message.incrementQty
        \o message.lotSize
        \o message.marketDesc
        \o message.maturityYear
        \o message.maturityMonth
        \o message.maturityDay
        \o message.dealPriceDenominator
        \o message.minQty
        \o message.unitQuantity
        \o message.currency
        \o message.clearedAlias
        \o message.minPrice
        \o message.maxPrice
        \o message.productId
        \o message.productName
        \o message.hubId
        \o message.hubAlias
        \o message.stripId
        \o message.stripName
        \o message.settlePriceDenominator
        \o message.micCode
        \o message.unitQtyDenominator
        \o message.offExchangeIncrementQtyDenominator
        \o message.offExchangeIncrementQty
        \o message.offExchangeIncrementPrice
        \o message.offExchangeIncrementOptionPrice
        \o message.contractSymbol
        \o message.underlyingIsin
        \o message.numDecimalsOptionsPrice
        \o message.hedgeMarketId
        \o message.settlementType
        \o message.gtAllowed
        \o message.crossOrderSupported
        \o message.unitOfMeasure
        \o message.mifidRegulatedMarket
        \o message.screenLastTradeYear
        \o message.screenLastTradeMonth
        \o message.screenLastTradeDay
        \o message.oldNumOfCycles
        \o message.numOfCycles

DecodeNewExpiryMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(marketId.rest, 2) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET orderPriceDenominator == ReadBytes(marketTypeId.rest, 1) IN IF ~orderPriceDenominator.ok THEN Fail ELSE
    LET incrementPrice == ReadBytes(orderPriceDenominator.rest, 4) IN IF ~incrementPrice.ok THEN Fail ELSE
    LET incrementQty == ReadBytes(incrementPrice.rest, 4) IN IF ~incrementQty.ok THEN Fail ELSE
    LET lotSize == ReadBytes(incrementQty.rest, 4) IN IF ~lotSize.ok THEN Fail ELSE
    LET marketDesc == ReadBytes(lotSize.rest, 120) IN IF ~marketDesc.ok THEN Fail ELSE
    LET maturityYear == ReadBytes(marketDesc.rest, 2) IN IF ~maturityYear.ok THEN Fail ELSE
    LET maturityMonth == ReadBytes(maturityYear.rest, 2) IN IF ~maturityMonth.ok THEN Fail ELSE
    LET maturityDay == ReadBytes(maturityMonth.rest, 2) IN IF ~maturityDay.ok THEN Fail ELSE
    LET dealPriceDenominator == ReadBytes(maturityDay.rest, 1) IN IF ~dealPriceDenominator.ok THEN Fail ELSE
    LET minQty == ReadBytes(dealPriceDenominator.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET unitQuantity == ReadBytes(minQty.rest, 4) IN IF ~unitQuantity.ok THEN Fail ELSE
    LET currency == ReadBytes(unitQuantity.rest, 20) IN IF ~currency.ok THEN Fail ELSE
    LET clearedAlias == ReadBytes(currency.rest, 15) IN IF ~clearedAlias.ok THEN Fail ELSE
    LET minPrice == ReadBytes(clearedAlias.rest, 8) IN IF ~minPrice.ok THEN Fail ELSE
    LET maxPrice == ReadBytes(minPrice.rest, 8) IN IF ~maxPrice.ok THEN Fail ELSE
    LET productId == ReadBytes(maxPrice.rest, 4) IN IF ~productId.ok THEN Fail ELSE
    LET productName == ReadBytes(productId.rest, 62) IN IF ~productName.ok THEN Fail ELSE
    LET hubId == ReadBytes(productName.rest, 4) IN IF ~hubId.ok THEN Fail ELSE
    LET hubAlias == ReadBytes(hubId.rest, 80) IN IF ~hubAlias.ok THEN Fail ELSE
    LET stripId == ReadBytes(hubAlias.rest, 4) IN IF ~stripId.ok THEN Fail ELSE
    LET stripName == ReadBytes(stripId.rest, 39) IN IF ~stripName.ok THEN Fail ELSE
    LET settlePriceDenominator == ReadBytes(stripName.rest, 1) IN IF ~settlePriceDenominator.ok THEN Fail ELSE
    LET micCode == ReadBytes(settlePriceDenominator.rest, 4) IN IF ~micCode.ok THEN Fail ELSE
    LET unitQtyDenominator == ReadBytes(micCode.rest, 1) IN IF ~unitQtyDenominator.ok THEN Fail ELSE
    LET offExchangeIncrementQtyDenominator == ReadBytes(unitQtyDenominator.rest, 1) IN IF ~offExchangeIncrementQtyDenominator.ok THEN Fail ELSE
    LET offExchangeIncrementQty == ReadBytes(offExchangeIncrementQtyDenominator.rest, 4) IN IF ~offExchangeIncrementQty.ok THEN Fail ELSE
    LET offExchangeIncrementPrice == ReadBytes(offExchangeIncrementQty.rest, 4) IN IF ~offExchangeIncrementPrice.ok THEN Fail ELSE
    LET offExchangeIncrementOptionPrice == ReadBytes(offExchangeIncrementPrice.rest, 4) IN IF ~offExchangeIncrementOptionPrice.ok THEN Fail ELSE
    LET contractSymbol == ReadBytes(offExchangeIncrementOptionPrice.rest, 35) IN IF ~contractSymbol.ok THEN Fail ELSE
    LET underlyingIsin == ReadBytes(contractSymbol.rest, 12) IN IF ~underlyingIsin.ok THEN Fail ELSE
    LET numDecimalsOptionsPrice == ReadBytes(underlyingIsin.rest, 1) IN IF ~numDecimalsOptionsPrice.ok THEN Fail ELSE
    LET hedgeMarketId == ReadBytes(numDecimalsOptionsPrice.rest, 4) IN IF ~hedgeMarketId.ok THEN Fail ELSE
    LET settlementType == ReadBytes(hedgeMarketId.rest, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET gtAllowed == ReadBytes(settlementType.rest, 1) IN IF ~gtAllowed.ok THEN Fail ELSE
    LET crossOrderSupported == ReadBytes(gtAllowed.rest, 1) IN IF ~crossOrderSupported.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(crossOrderSupported.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET mifidRegulatedMarket == ReadBytes(unitOfMeasure.rest, 1) IN IF ~mifidRegulatedMarket.ok THEN Fail ELSE
    LET screenLastTradeYear == ReadBytes(mifidRegulatedMarket.rest, 2) IN IF ~screenLastTradeYear.ok THEN Fail ELSE
    LET screenLastTradeMonth == ReadBytes(screenLastTradeYear.rest, 2) IN IF ~screenLastTradeMonth.ok THEN Fail ELSE
    LET screenLastTradeDay == ReadBytes(screenLastTradeMonth.rest, 2) IN IF ~screenLastTradeDay.ok THEN Fail ELSE
    LET oldNumOfCycles == ReadBytes(screenLastTradeDay.rest, 2) IN IF ~oldNumOfCycles.ok THEN Fail ELSE
    LET numOfCycles == ReadBytes(oldNumOfCycles.rest, 4) IN IF ~numOfCycles.ok THEN Fail ELSE
    Ok([ marketId                           |-> marketId.value,
         marketTypeId                       |-> marketTypeId.value,
         orderPriceDenominator              |-> orderPriceDenominator.value,
         incrementPrice                     |-> incrementPrice.value,
         incrementQty                       |-> incrementQty.value,
         lotSize                            |-> lotSize.value,
         marketDesc                         |-> marketDesc.value,
         maturityYear                       |-> maturityYear.value,
         maturityMonth                      |-> maturityMonth.value,
         maturityDay                        |-> maturityDay.value,
         dealPriceDenominator               |-> dealPriceDenominator.value,
         minQty                             |-> minQty.value,
         unitQuantity                       |-> unitQuantity.value,
         currency                           |-> currency.value,
         clearedAlias                       |-> clearedAlias.value,
         minPrice                           |-> minPrice.value,
         maxPrice                           |-> maxPrice.value,
         productId                          |-> productId.value,
         productName                        |-> productName.value,
         hubId                              |-> hubId.value,
         hubAlias                           |-> hubAlias.value,
         stripId                            |-> stripId.value,
         stripName                          |-> stripName.value,
         settlePriceDenominator             |-> settlePriceDenominator.value,
         micCode                            |-> micCode.value,
         unitQtyDenominator                 |-> unitQtyDenominator.value,
         offExchangeIncrementQtyDenominator |-> offExchangeIncrementQtyDenominator.value,
         offExchangeIncrementQty            |-> offExchangeIncrementQty.value,
         offExchangeIncrementPrice          |-> offExchangeIncrementPrice.value,
         offExchangeIncrementOptionPrice    |-> offExchangeIncrementOptionPrice.value,
         contractSymbol                     |-> contractSymbol.value,
         underlyingIsin                     |-> underlyingIsin.value,
         numDecimalsOptionsPrice            |-> numDecimalsOptionsPrice.value,
         hedgeMarketId                      |-> hedgeMarketId.value,
         settlementType                     |-> settlementType.value,
         gtAllowed                          |-> gtAllowed.value,
         crossOrderSupported                |-> crossOrderSupported.value,
         unitOfMeasure                      |-> unitOfMeasure.value,
         mifidRegulatedMarket               |-> mifidRegulatedMarket.value,
         screenLastTradeYear                |-> screenLastTradeYear.value,
         screenLastTradeMonth               |-> screenLastTradeMonth.value,
         screenLastTradeDay                 |-> screenLastTradeDay.value,
         oldNumOfCycles                     |-> oldNumOfCycles.value,
         numOfCycles                        |-> numOfCycles.value ], numOfCycles.rest)

ZeroNewExpiryMessage ==
    [ marketId                           |-> [i \in 1 .. 4 |-> 0],
      marketTypeId                       |-> [i \in 1 .. 2 |-> 0],
      orderPriceDenominator              |-> [i \in 1 .. 1 |-> 0],
      incrementPrice                     |-> [i \in 1 .. 4 |-> 0],
      incrementQty                       |-> [i \in 1 .. 4 |-> 0],
      lotSize                            |-> [i \in 1 .. 4 |-> 0],
      marketDesc                         |-> [i \in 1 .. 120 |-> 0],
      maturityYear                       |-> [i \in 1 .. 2 |-> 0],
      maturityMonth                      |-> [i \in 1 .. 2 |-> 0],
      maturityDay                        |-> [i \in 1 .. 2 |-> 0],
      dealPriceDenominator               |-> [i \in 1 .. 1 |-> 0],
      minQty                             |-> [i \in 1 .. 4 |-> 0],
      unitQuantity                       |-> [i \in 1 .. 4 |-> 0],
      currency                           |-> [i \in 1 .. 20 |-> 0],
      clearedAlias                       |-> [i \in 1 .. 15 |-> 0],
      minPrice                           |-> [i \in 1 .. 8 |-> 0],
      maxPrice                           |-> [i \in 1 .. 8 |-> 0],
      productId                          |-> [i \in 1 .. 4 |-> 0],
      productName                        |-> [i \in 1 .. 62 |-> 0],
      hubId                              |-> [i \in 1 .. 4 |-> 0],
      hubAlias                           |-> [i \in 1 .. 80 |-> 0],
      stripId                            |-> [i \in 1 .. 4 |-> 0],
      stripName                          |-> [i \in 1 .. 39 |-> 0],
      settlePriceDenominator             |-> [i \in 1 .. 1 |-> 0],
      micCode                            |-> [i \in 1 .. 4 |-> 0],
      unitQtyDenominator                 |-> [i \in 1 .. 1 |-> 0],
      offExchangeIncrementQtyDenominator |-> [i \in 1 .. 1 |-> 0],
      offExchangeIncrementQty            |-> [i \in 1 .. 4 |-> 0],
      offExchangeIncrementPrice          |-> [i \in 1 .. 4 |-> 0],
      offExchangeIncrementOptionPrice    |-> [i \in 1 .. 4 |-> 0],
      contractSymbol                     |-> [i \in 1 .. 35 |-> 0],
      underlyingIsin                     |-> [i \in 1 .. 12 |-> 0],
      numDecimalsOptionsPrice            |-> [i \in 1 .. 1 |-> 0],
      hedgeMarketId                      |-> [i \in 1 .. 4 |-> 0],
      settlementType                     |-> [i \in 1 .. 1 |-> 0],
      gtAllowed                          |-> [i \in 1 .. 1 |-> 0],
      crossOrderSupported                |-> [i \in 1 .. 1 |-> 0],
      unitOfMeasure                      |-> [i \in 1 .. 30 |-> 0],
      mifidRegulatedMarket               |-> [i \in 1 .. 1 |-> 0],
      screenLastTradeYear                |-> [i \in 1 .. 2 |-> 0],
      screenLastTradeMonth               |-> [i \in 1 .. 2 |-> 0],
      screenLastTradeDay                 |-> [i \in 1 .. 2 |-> 0],
      oldNumOfCycles                     |-> [i \in 1 .. 2 |-> 0],
      numOfCycles                        |-> [i \in 1 .. 4 |-> 0] ]

(* New Expiry Message at zero, then each field in turn at the values it is checked at *)
CheckedNewExpiryMessage ==
    { ZeroNewExpiryMessage }
        \cup { [ZeroNewExpiryMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.marketTypeId = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.orderPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.incrementPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.incrementQty = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.lotSize = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.marketDesc = one] : one \in Sample(120) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.maturityYear = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.maturityMonth = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.maturityDay = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.dealPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.unitQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.currency = one] : one \in Sample(20) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.clearedAlias = one] : one \in Sample(15) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.minPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.maxPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.productId = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.productName = one] : one \in Sample(62) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.hubId = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.hubAlias = one] : one \in Sample(80) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.stripId = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.stripName = one] : one \in Sample(39) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.settlePriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.micCode = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.unitQtyDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.offExchangeIncrementQtyDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.offExchangeIncrementQty = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.offExchangeIncrementPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.offExchangeIncrementOptionPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.contractSymbol = one] : one \in Sample(35) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.underlyingIsin = one] : one \in Sample(12) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.numDecimalsOptionsPrice = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.hedgeMarketId = one] : one \in Sample(4) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.gtAllowed = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.crossOrderSupported = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.mifidRegulatedMarket = one] : one \in Sample(1) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.screenLastTradeYear = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.screenLastTradeMonth = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.screenLastTradeDay = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.oldNumOfCycles = one] : one \in Sample(2) }
        \cup { [ZeroNewExpiryMessage EXCEPT !.numOfCycles = one] : one \in Sample(4) }

(***************************************************************************)
(* Alt Price: 8 bytes                                                      *)
(***************************************************************************)

AltPrice ==
    [ altPrice : Sample(8) ]

EncodeAltPrice(message) ==
    message.altPrice

DecodeAltPrice(bytes) ==
    LET altPrice == ReadBytes(bytes, 8) IN IF ~altPrice.ok THEN Fail ELSE
    Ok([ altPrice |-> altPrice.value ], altPrice.rest)

ZeroAltPrice ==
    [ altPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Alt Price at zero, then each field in turn at the values it is checked at *)
CheckedAltPrice ==
    { ZeroAltPrice }
        \cup { [ZeroAltPrice EXCEPT !.altPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Alt High Price: 8 bytes                                                 *)
(***************************************************************************)

AltHighPrice ==
    [ altHighPrice : Sample(8) ]

EncodeAltHighPrice(message) ==
    message.altHighPrice

DecodeAltHighPrice(bytes) ==
    LET altHighPrice == ReadBytes(bytes, 8) IN IF ~altHighPrice.ok THEN Fail ELSE
    Ok([ altHighPrice |-> altHighPrice.value ], altHighPrice.rest)

ZeroAltHighPrice ==
    [ altHighPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Alt High Price at zero, then each field in turn at the values it is checked at *)
CheckedAltHighPrice ==
    { ZeroAltHighPrice }
        \cup { [ZeroAltHighPrice EXCEPT !.altHighPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Alt Low Price: 8 bytes                                                  *)
(***************************************************************************)

AltLowPrice ==
    [ altLowPrice : Sample(8) ]

EncodeAltLowPrice(message) ==
    message.altLowPrice

DecodeAltLowPrice(bytes) ==
    LET altLowPrice == ReadBytes(bytes, 8) IN IF ~altLowPrice.ok THEN Fail ELSE
    Ok([ altLowPrice |-> altLowPrice.value ], altLowPrice.rest)

ZeroAltLowPrice ==
    [ altLowPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Alt Low Price at zero, then each field in turn at the values it is checked at *)
CheckedAltLowPrice ==
    { ZeroAltLowPrice }
        \cup { [ZeroAltLowPrice EXCEPT !.altLowPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Alt Vwap: 8 bytes                                                       *)
(***************************************************************************)

AltVwap ==
    [ altVwap : Sample(8) ]

EncodeAltVwap(message) ==
    message.altVwap

DecodeAltVwap(bytes) ==
    LET altVwap == ReadBytes(bytes, 8) IN IF ~altVwap.ok THEN Fail ELSE
    Ok([ altVwap |-> altVwap.value ], altVwap.rest)

ZeroAltVwap ==
    [ altVwap |-> [i \in 1 .. 8 |-> 0] ]

(* Alt Vwap at zero, then each field in turn at the values it is checked at *)
CheckedAltVwap ==
    { ZeroAltVwap }
        \cup { [ZeroAltVwap EXCEPT !.altVwap = one] : one \in Sample(8) }

(***************************************************************************)
(* Alt Last Trade Price: 8 bytes                                           *)
(***************************************************************************)

AltLastTradePrice ==
    [ altLastTradePrice : Sample(8) ]

EncodeAltLastTradePrice(message) ==
    message.altLastTradePrice

DecodeAltLastTradePrice(bytes) ==
    LET altLastTradePrice == ReadBytes(bytes, 8) IN IF ~altLastTradePrice.ok THEN Fail ELSE
    Ok([ altLastTradePrice |-> altLastTradePrice.value ], altLastTradePrice.rest)

ZeroAltLastTradePrice ==
    [ altLastTradePrice |-> [i \in 1 .. 8 |-> 0] ]

(* Alt Last Trade Price at zero, then each field in turn at the values it is checked at *)
CheckedAltLastTradePrice ==
    { ZeroAltLastTradePrice }
        \cup { [ZeroAltLastTradePrice EXCEPT !.altLastTradePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Aon: 1 bytes                                                            *)
(***************************************************************************)

Aon ==
    [ aon : Sample(1) ]

EncodeAon(message) ==
    message.aon

DecodeAon(bytes) ==
    LET aon == ReadBytes(bytes, 1) IN IF ~aon.ok THEN Fail ELSE
    Ok([ aon |-> aon.value ], aon.rest)

ZeroAon ==
    [ aon |-> [i \in 1 .. 1 |-> 0] ]

(* Aon at zero, then each field in turn at the values it is checked at *)
CheckedAon ==
    { ZeroAon }
        \cup { [ZeroAon EXCEPT !.aon = one] : one \in Sample(1) }

(***************************************************************************)
(* Accrued Distribution: 8 bytes                                           *)
(***************************************************************************)

AccruedDistribution ==
    [ accruedDistribution : Sample(8) ]

EncodeAccruedDistribution(message) ==
    message.accruedDistribution

DecodeAccruedDistribution(bytes) ==
    LET accruedDistribution == ReadBytes(bytes, 8) IN IF ~accruedDistribution.ok THEN Fail ELSE
    Ok([ accruedDistribution |-> accruedDistribution.value ], accruedDistribution.rest)

ZeroAccruedDistribution ==
    [ accruedDistribution |-> [i \in 1 .. 8 |-> 0] ]

(* Accrued Distribution at zero, then each field in turn at the values it is checked at *)
CheckedAccruedDistribution ==
    { ZeroAccruedDistribution }
        \cup { [ZeroAccruedDistribution EXCEPT !.accruedDistribution = one] : one \in Sample(8) }

(***************************************************************************)
(* Accrued Funding: 8 bytes                                                *)
(***************************************************************************)

AccruedFunding ==
    [ accruedFunding : Sample(8) ]

EncodeAccruedFunding(message) ==
    message.accruedFunding

DecodeAccruedFunding(bytes) ==
    LET accruedFunding == ReadBytes(bytes, 8) IN IF ~accruedFunding.ok THEN Fail ELSE
    Ok([ accruedFunding |-> accruedFunding.value ], accruedFunding.rest)

ZeroAccruedFunding ==
    [ accruedFunding |-> [i \in 1 .. 8 |-> 0] ]

(* Accrued Funding at zero, then each field in turn at the values it is checked at *)
CheckedAccruedFunding ==
    { ZeroAccruedFunding }
        \cup { [ZeroAccruedFunding EXCEPT !.accruedFunding = one] : one \in Sample(8) }

(***************************************************************************)
(* Annualization Factor: 4 bytes                                           *)
(***************************************************************************)

AnnualizationFactor ==
    [ annualizationFactor : Sample(4) ]

EncodeAnnualizationFactor(message) ==
    message.annualizationFactor

DecodeAnnualizationFactor(bytes) ==
    LET annualizationFactor == ReadBytes(bytes, 4) IN IF ~annualizationFactor.ok THEN Fail ELSE
    Ok([ annualizationFactor |-> annualizationFactor.value ], annualizationFactor.rest)

ZeroAnnualizationFactor ==
    [ annualizationFactor |-> [i \in 1 .. 4 |-> 0] ]

(* Annualization Factor at zero, then each field in turn at the values it is checked at *)
CheckedAnnualizationFactor ==
    { ZeroAnnualizationFactor }
        \cup { [ZeroAnnualizationFactor EXCEPT !.annualizationFactor = one] : one \in Sample(4) }

(***************************************************************************)
(* Trf Days To Maturity: 4 bytes                                           *)
(***************************************************************************)

TrfDaysToMaturity ==
    [ trfDaysToMaturity : Sample(4) ]

EncodeTrfDaysToMaturity(message) ==
    message.trfDaysToMaturity

DecodeTrfDaysToMaturity(bytes) ==
    LET trfDaysToMaturity == ReadBytes(bytes, 4) IN IF ~trfDaysToMaturity.ok THEN Fail ELSE
    Ok([ trfDaysToMaturity |-> trfDaysToMaturity.value ], trfDaysToMaturity.rest)

ZeroTrfDaysToMaturity ==
    [ trfDaysToMaturity |-> [i \in 1 .. 4 |-> 0] ]

(* Trf Days To Maturity at zero, then each field in turn at the values it is checked at *)
CheckedTrfDaysToMaturity ==
    { ZeroTrfDaysToMaturity }
        \cup { [ZeroTrfDaysToMaturity EXCEPT !.trfDaysToMaturity = one] : one \in Sample(4) }

(***************************************************************************)
(* Seconds To End Tpl Hold: 4 bytes                                        *)
(***************************************************************************)

SecondsToEndTplHold ==
    [ secondsToEndTplHold : Sample(4) ]

EncodeSecondsToEndTplHold(message) ==
    message.secondsToEndTplHold

DecodeSecondsToEndTplHold(bytes) ==
    LET secondsToEndTplHold == ReadBytes(bytes, 4) IN IF ~secondsToEndTplHold.ok THEN Fail ELSE
    Ok([ secondsToEndTplHold |-> secondsToEndTplHold.value ], secondsToEndTplHold.rest)

ZeroSecondsToEndTplHold ==
    [ secondsToEndTplHold |-> [i \in 1 .. 4 |-> 0] ]

(* Seconds To End Tpl Hold at zero, then each field in turn at the values it is checked at *)
CheckedSecondsToEndTplHold ==
    { ZeroSecondsToEndTplHold }
        \cup { [ZeroSecondsToEndTplHold EXCEPT !.secondsToEndTplHold = one] : one \in Sample(4) }

(***************************************************************************)
(* Variable Field, selected by Special Field Id                            *)
(***************************************************************************)

AltPriceCode == 1  \* 0x01
AltHighPriceCode == 2  \* 0x02
AltLowPriceCode == 3  \* 0x03
AltVwapCode == 4  \* 0x04
AltLastTradePriceCode == 5  \* 0x05
AonCode == 6  \* 0x06
AccruedDistributionCode == 18  \* 0x12
AccruedFundingCode == 19  \* 0x13
AnnualizationFactorCode == 20  \* 0x14
TrfDaysToMaturityCode == 21  \* 0x15
SecondsToEndTplHoldCode == 22  \* 0x16

VariableField ==
    [ tag : {AltPriceCode}, body : AltPrice ]
        \cup [ tag : {AltHighPriceCode}, body : AltHighPrice ]
        \cup [ tag : {AltLowPriceCode}, body : AltLowPrice ]
        \cup [ tag : {AltVwapCode}, body : AltVwap ]
        \cup [ tag : {AltLastTradePriceCode}, body : AltLastTradePrice ]
        \cup [ tag : {AonCode}, body : Aon ]
        \cup [ tag : {AccruedDistributionCode}, body : AccruedDistribution ]
        \cup [ tag : {AccruedFundingCode}, body : AccruedFunding ]
        \cup [ tag : {AnnualizationFactorCode}, body : AnnualizationFactor ]
        \cup [ tag : {TrfDaysToMaturityCode}, body : TrfDaysToMaturity ]
        \cup [ tag : {SecondsToEndTplHoldCode}, body : SecondsToEndTplHold ]

EncodeVariableField(message) ==
    CASE message.tag = AltPriceCode -> EncodeAltPrice(message.body)
      [] message.tag = AltHighPriceCode -> EncodeAltHighPrice(message.body)
      [] message.tag = AltLowPriceCode -> EncodeAltLowPrice(message.body)
      [] message.tag = AltVwapCode -> EncodeAltVwap(message.body)
      [] message.tag = AltLastTradePriceCode -> EncodeAltLastTradePrice(message.body)
      [] message.tag = AonCode -> EncodeAon(message.body)
      [] message.tag = AccruedDistributionCode -> EncodeAccruedDistribution(message.body)
      [] message.tag = AccruedFundingCode -> EncodeAccruedFunding(message.body)
      [] message.tag = AnnualizationFactorCode -> EncodeAnnualizationFactor(message.body)
      [] message.tag = TrfDaysToMaturityCode -> EncodeTrfDaysToMaturity(message.body)
      [] message.tag = SecondsToEndTplHoldCode -> EncodeSecondsToEndTplHold(message.body)

DecodeVariableField(tag, bytes) ==
    LET read ==
            CASE tag = AltPriceCode -> DecodeAltPrice(bytes)
              [] tag = AltHighPriceCode -> DecodeAltHighPrice(bytes)
              [] tag = AltLowPriceCode -> DecodeAltLowPrice(bytes)
              [] tag = AltVwapCode -> DecodeAltVwap(bytes)
              [] tag = AltLastTradePriceCode -> DecodeAltLastTradePrice(bytes)
              [] tag = AonCode -> DecodeAon(bytes)
              [] tag = AccruedDistributionCode -> DecodeAccruedDistribution(bytes)
              [] tag = AccruedFundingCode -> DecodeAccruedFunding(bytes)
              [] tag = AnnualizationFactorCode -> DecodeAnnualizationFactor(bytes)
              [] tag = TrfDaysToMaturityCode -> DecodeTrfDaysToMaturity(bytes)
              [] tag = SecondsToEndTplHoldCode -> DecodeSecondsToEndTplHold(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroVariableField == [tag |-> AltPriceCode, body |-> ZeroAltPrice]

(* Each Variable Field in turn, at the values the message it names is checked at *)
CheckedVariableField ==
    { [tag |-> AltPriceCode, body |-> one] : one \in CheckedAltPrice }
        \cup { [tag |-> AltHighPriceCode, body |-> one] : one \in CheckedAltHighPrice }
        \cup { [tag |-> AltLowPriceCode, body |-> one] : one \in CheckedAltLowPrice }
        \cup { [tag |-> AltVwapCode, body |-> one] : one \in CheckedAltVwap }
        \cup { [tag |-> AltLastTradePriceCode, body |-> one] : one \in CheckedAltLastTradePrice }
        \cup { [tag |-> AonCode, body |-> one] : one \in CheckedAon }
        \cup { [tag |-> AccruedDistributionCode, body |-> one] : one \in CheckedAccruedDistribution }
        \cup { [tag |-> AccruedFundingCode, body |-> one] : one \in CheckedAccruedFunding }
        \cup { [tag |-> AnnualizationFactorCode, body |-> one] : one \in CheckedAnnualizationFactor }
        \cup { [tag |-> TrfDaysToMaturityCode, body |-> one] : one \in CheckedTrfDaysToMaturity }
        \cup { [tag |-> SecondsToEndTplHoldCode, body |-> one] : one \in CheckedSecondsToEndTplHold }

(***************************************************************************)
(* Special Field                                                           *)
(***************************************************************************)

SpecialField ==
    [ specialFieldLength : 0 .. 255,
      variableField      : VariableField ]

EncodeSpecialField(message) ==
    EncodeUIntBE(message.variableField.tag, 1)
        \o EncodeUIntBE(message.specialFieldLength, 2)
        \o EncodeVariableField(message.variableField)

DecodeSpecialField(bytes) ==
    LET specialFieldId == ReadUIntBE(bytes, 1) IN IF ~specialFieldId.ok THEN Fail ELSE
    LET specialFieldLength == ReadUIntBE(specialFieldId.rest, 2) IN IF ~specialFieldLength.ok THEN Fail ELSE
    LET variableField == DecodeVariableField(specialFieldId.value, specialFieldLength.rest) IN IF ~variableField.ok THEN Fail ELSE
    Ok([ specialFieldLength |-> specialFieldLength.value,
         variableField      |-> variableField.value ], variableField.rest)

ZeroSpecialField ==
    [ specialFieldLength |-> 0,
      variableField      |-> ZeroVariableField ]

(* Special Field at zero, then each field in turn at the values it is checked at *)
CheckedSpecialField ==
    { ZeroSpecialField }
        \cup { [ZeroSpecialField EXCEPT !.specialFieldLength = one] : one \in {0, 1, 255} }
        \cup { [ZeroSpecialField EXCEPT !.variableField = one] : one \in CheckedVariableField }

(* A run of Special Field, written one after another *)
RECURSIVE EncodeSpecialFieldList(_)
EncodeSpecialFieldList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSpecialField(Head(messages)) \o EncodeSpecialFieldList(Tail(messages))

(* As many Special Field as the field that counts them says *)
RECURSIVE ReadSpecialFieldList(_, _)
ReadSpecialFieldList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSpecialField(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSpecialFieldList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Special Field of each kind, for the lists that carry them *)
OneSpecialField ==
    { [ZeroSpecialField EXCEPT !.variableField = [tag |-> AltPriceCode, body |-> ZeroAltPrice]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AltHighPriceCode, body |-> ZeroAltHighPrice]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AltLowPriceCode, body |-> ZeroAltLowPrice]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AltVwapCode, body |-> ZeroAltVwap]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AltLastTradePriceCode, body |-> ZeroAltLastTradePrice]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AonCode, body |-> ZeroAon]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AccruedDistributionCode, body |-> ZeroAccruedDistribution]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AccruedFundingCode, body |-> ZeroAccruedFunding]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> AnnualizationFactorCode, body |-> ZeroAnnualizationFactor]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> TrfDaysToMaturityCode, body |-> ZeroTrfDaysToMaturity]],
      [ZeroSpecialField EXCEPT !.variableField = [tag |-> SecondsToEndTplHoldCode, body |-> ZeroSecondsToEndTplHold]] }

(***************************************************************************)
(* Special Field Message                                                   *)
(***************************************************************************)

SpecialFieldMessage ==
    [ specialField : SampleLists(OneSpecialField) ]

EncodeSpecialFieldMessage(message) ==
    EncodeUIntBE(Len(message.specialField), 1)
        \o EncodeSpecialFieldList(message.specialField)

DecodeSpecialFieldMessage(bytes) ==
    LET numberOfSpecialFields == ReadUIntBE(bytes, 1) IN IF ~numberOfSpecialFields.ok THEN Fail ELSE
    LET specialField == ReadSpecialFieldList(numberOfSpecialFields.rest, numberOfSpecialFields.value) IN IF ~specialField.ok THEN Fail ELSE
    Ok([ specialField |-> specialField.value ], specialField.rest)

ZeroSpecialFieldMessage ==
    [ specialField |-> << >> ]

(* Special Field Message at zero, then each field in turn at the values it is checked at *)
CheckedSpecialFieldMessage ==
    { ZeroSpecialFieldMessage }
        \cup { [ZeroSpecialFieldMessage EXCEPT !.specialField = one] : one \in SampleLists(OneSpecialField) }

(***************************************************************************)
(* Fragment Wrapper Message                                                *)
(***************************************************************************)

FragmentWrapperMessage ==
    [ totalLength    : Sample(2),
      fragmentOffset : Sample(2),
      fragmentBytes  : SampleBytes ]

EncodeFragmentWrapperMessage(message) ==
    message.totalLength
        \o message.fragmentOffset
        \o EncodeUIntBE(Len(message.fragmentBytes), 2)
        \o message.fragmentBytes

DecodeFragmentWrapperMessage(bytes) ==
    LET totalLength == ReadBytes(bytes, 2) IN IF ~totalLength.ok THEN Fail ELSE
    LET fragmentOffset == ReadBytes(totalLength.rest, 2) IN IF ~fragmentOffset.ok THEN Fail ELSE
    LET fragmentLength == ReadUIntBE(fragmentOffset.rest, 2) IN IF ~fragmentLength.ok THEN Fail ELSE
    LET fragmentBytes == ReadBytes(fragmentLength.rest, fragmentLength.value) IN IF ~fragmentBytes.ok THEN Fail ELSE
    Ok([ totalLength    |-> totalLength.value,
         fragmentOffset |-> fragmentOffset.value,
         fragmentBytes  |-> fragmentBytes.value ], fragmentBytes.rest)

ZeroFragmentWrapperMessage ==
    [ totalLength    |-> [i \in 1 .. 2 |-> 0],
      fragmentOffset |-> [i \in 1 .. 2 |-> 0],
      fragmentBytes  |-> << >> ]

(* Fragment Wrapper Message at zero, then each field in turn at the values it is checked at *)
CheckedFragmentWrapperMessage ==
    { ZeroFragmentWrapperMessage }
        \cup { [ZeroFragmentWrapperMessage EXCEPT !.totalLength = one] : one \in Sample(2) }
        \cup { [ZeroFragmentWrapperMessage EXCEPT !.fragmentOffset = one] : one \in Sample(2) }
        \cup { [ZeroFragmentWrapperMessage EXCEPT !.fragmentBytes = one] : one \in SampleBytes }

(***************************************************************************)
(* Strategy Leg Definition: 30 bytes                                       *)
(***************************************************************************)

StrategyLegDefinition ==
    [ legBodyLength            : Sample(1),
      legMarketId              : Sample(4),
      legUnderlyingMarketId    : Sample(4),
      legRatioObsolete         : Sample(2),
      legSide                  : Sample(1),
      legStrategyCode          : Sample(2),
      legRatioQtyNumerator     : Sample(4),
      legRatioQtyDenominator   : Sample(4),
      legRatioPriceNumerator   : Sample(4),
      legRatioPriceDenominator : Sample(4) ]

EncodeStrategyLegDefinition(message) ==
    message.legBodyLength
        \o message.legMarketId
        \o message.legUnderlyingMarketId
        \o message.legRatioObsolete
        \o message.legSide
        \o message.legStrategyCode
        \o message.legRatioQtyNumerator
        \o message.legRatioQtyDenominator
        \o message.legRatioPriceNumerator
        \o message.legRatioPriceDenominator

DecodeStrategyLegDefinition(bytes) ==
    LET legBodyLength == ReadBytes(bytes, 1) IN IF ~legBodyLength.ok THEN Fail ELSE
    LET legMarketId == ReadBytes(legBodyLength.rest, 4) IN IF ~legMarketId.ok THEN Fail ELSE
    LET legUnderlyingMarketId == ReadBytes(legMarketId.rest, 4) IN IF ~legUnderlyingMarketId.ok THEN Fail ELSE
    LET legRatioObsolete == ReadBytes(legUnderlyingMarketId.rest, 2) IN IF ~legRatioObsolete.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioObsolete.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legStrategyCode == ReadBytes(legSide.rest, 2) IN IF ~legStrategyCode.ok THEN Fail ELSE
    LET legRatioQtyNumerator == ReadBytes(legStrategyCode.rest, 4) IN IF ~legRatioQtyNumerator.ok THEN Fail ELSE
    LET legRatioQtyDenominator == ReadBytes(legRatioQtyNumerator.rest, 4) IN IF ~legRatioQtyDenominator.ok THEN Fail ELSE
    LET legRatioPriceNumerator == ReadBytes(legRatioQtyDenominator.rest, 4) IN IF ~legRatioPriceNumerator.ok THEN Fail ELSE
    LET legRatioPriceDenominator == ReadBytes(legRatioPriceNumerator.rest, 4) IN IF ~legRatioPriceDenominator.ok THEN Fail ELSE
    Ok([ legBodyLength            |-> legBodyLength.value,
         legMarketId              |-> legMarketId.value,
         legUnderlyingMarketId    |-> legUnderlyingMarketId.value,
         legRatioObsolete         |-> legRatioObsolete.value,
         legSide                  |-> legSide.value,
         legStrategyCode          |-> legStrategyCode.value,
         legRatioQtyNumerator     |-> legRatioQtyNumerator.value,
         legRatioQtyDenominator   |-> legRatioQtyDenominator.value,
         legRatioPriceNumerator   |-> legRatioPriceNumerator.value,
         legRatioPriceDenominator |-> legRatioPriceDenominator.value ], legRatioPriceDenominator.rest)

ZeroStrategyLegDefinition ==
    [ legBodyLength            |-> [i \in 1 .. 1 |-> 0],
      legMarketId              |-> [i \in 1 .. 4 |-> 0],
      legUnderlyingMarketId    |-> [i \in 1 .. 4 |-> 0],
      legRatioObsolete         |-> [i \in 1 .. 2 |-> 0],
      legSide                  |-> [i \in 1 .. 1 |-> 0],
      legStrategyCode          |-> [i \in 1 .. 2 |-> 0],
      legRatioQtyNumerator     |-> [i \in 1 .. 4 |-> 0],
      legRatioQtyDenominator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceNumerator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceDenominator |-> [i \in 1 .. 4 |-> 0] ]

(* Strategy Leg Definition at zero, then each field in turn at the values it is checked at *)
CheckedStrategyLegDefinition ==
    { ZeroStrategyLegDefinition }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legBodyLength = one] : one \in Sample(1) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legMarketId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legUnderlyingMarketId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legRatioObsolete = one] : one \in Sample(2) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legStrategyCode = one] : one \in Sample(2) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legRatioQtyNumerator = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legRatioQtyDenominator = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legRatioPriceNumerator = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLegDefinition EXCEPT !.legRatioPriceDenominator = one] : one \in Sample(4) }

(* A run of Strategy Leg Definition, written one after another *)
RECURSIVE EncodeStrategyLegDefinitionList(_)
EncodeStrategyLegDefinitionList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStrategyLegDefinition(Head(messages)) \o EncodeStrategyLegDefinitionList(Tail(messages))

(* As many Strategy Leg Definition as the field that counts them says *)
RECURSIVE ReadStrategyLegDefinitionList(_, _)
ReadStrategyLegDefinitionList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStrategyLegDefinition(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStrategyLegDefinitionList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Strategy Leg Definition of each kind, for the lists that carry them *)
OneStrategyLegDefinition == { ZeroStrategyLegDefinition }

(***************************************************************************)
(* Hedge Definition: 24 bytes                                              *)
(***************************************************************************)

HedgeDefinition ==
    [ hedgeBodyLength       : Sample(1),
      hedgeMarketId         : Sample(4),
      hedgeSecurityType     : Sample(1),
      hedgeSide             : Sample(1),
      hedgePrice            : Sample(8),
      hedgePriceDenominator : Sample(1),
      hedgeDeltaObsolete    : Sample(2),
      hedgeStrategyCode     : Sample(2),
      hedgeDelta            : Sample(4) ]

EncodeHedgeDefinition(message) ==
    message.hedgeBodyLength
        \o message.hedgeMarketId
        \o message.hedgeSecurityType
        \o message.hedgeSide
        \o message.hedgePrice
        \o message.hedgePriceDenominator
        \o message.hedgeDeltaObsolete
        \o message.hedgeStrategyCode
        \o message.hedgeDelta

DecodeHedgeDefinition(bytes) ==
    LET hedgeBodyLength == ReadBytes(bytes, 1) IN IF ~hedgeBodyLength.ok THEN Fail ELSE
    LET hedgeMarketId == ReadBytes(hedgeBodyLength.rest, 4) IN IF ~hedgeMarketId.ok THEN Fail ELSE
    LET hedgeSecurityType == ReadBytes(hedgeMarketId.rest, 1) IN IF ~hedgeSecurityType.ok THEN Fail ELSE
    LET hedgeSide == ReadBytes(hedgeSecurityType.rest, 1) IN IF ~hedgeSide.ok THEN Fail ELSE
    LET hedgePrice == ReadBytes(hedgeSide.rest, 8) IN IF ~hedgePrice.ok THEN Fail ELSE
    LET hedgePriceDenominator == ReadBytes(hedgePrice.rest, 1) IN IF ~hedgePriceDenominator.ok THEN Fail ELSE
    LET hedgeDeltaObsolete == ReadBytes(hedgePriceDenominator.rest, 2) IN IF ~hedgeDeltaObsolete.ok THEN Fail ELSE
    LET hedgeStrategyCode == ReadBytes(hedgeDeltaObsolete.rest, 2) IN IF ~hedgeStrategyCode.ok THEN Fail ELSE
    LET hedgeDelta == ReadBytes(hedgeStrategyCode.rest, 4) IN IF ~hedgeDelta.ok THEN Fail ELSE
    Ok([ hedgeBodyLength       |-> hedgeBodyLength.value,
         hedgeMarketId         |-> hedgeMarketId.value,
         hedgeSecurityType     |-> hedgeSecurityType.value,
         hedgeSide             |-> hedgeSide.value,
         hedgePrice            |-> hedgePrice.value,
         hedgePriceDenominator |-> hedgePriceDenominator.value,
         hedgeDeltaObsolete    |-> hedgeDeltaObsolete.value,
         hedgeStrategyCode     |-> hedgeStrategyCode.value,
         hedgeDelta            |-> hedgeDelta.value ], hedgeDelta.rest)

ZeroHedgeDefinition ==
    [ hedgeBodyLength       |-> [i \in 1 .. 1 |-> 0],
      hedgeMarketId         |-> [i \in 1 .. 4 |-> 0],
      hedgeSecurityType     |-> [i \in 1 .. 1 |-> 0],
      hedgeSide             |-> [i \in 1 .. 1 |-> 0],
      hedgePrice            |-> [i \in 1 .. 8 |-> 0],
      hedgePriceDenominator |-> [i \in 1 .. 1 |-> 0],
      hedgeDeltaObsolete    |-> [i \in 1 .. 2 |-> 0],
      hedgeStrategyCode     |-> [i \in 1 .. 2 |-> 0],
      hedgeDelta            |-> [i \in 1 .. 4 |-> 0] ]

(* Hedge Definition at zero, then each field in turn at the values it is checked at *)
CheckedHedgeDefinition ==
    { ZeroHedgeDefinition }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgeBodyLength = one] : one \in Sample(1) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgeMarketId = one] : one \in Sample(4) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgeSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgeSide = one] : one \in Sample(1) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgePrice = one] : one \in Sample(8) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgePriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgeDeltaObsolete = one] : one \in Sample(2) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgeStrategyCode = one] : one \in Sample(2) }
        \cup { [ZeroHedgeDefinition EXCEPT !.hedgeDelta = one] : one \in Sample(4) }

(* A run of Hedge Definition, written one after another *)
RECURSIVE EncodeHedgeDefinitionList(_)
EncodeHedgeDefinitionList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeHedgeDefinition(Head(messages)) \o EncodeHedgeDefinitionList(Tail(messages))

(* As many Hedge Definition as the field that counts them says *)
RECURSIVE ReadHedgeDefinitionList(_, _)
ReadHedgeDefinitionList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeHedgeDefinition(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadHedgeDefinitionList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Hedge Definition of each kind, for the lists that carry them *)
OneHedgeDefinition == { ZeroHedgeDefinition }

(***************************************************************************)
(* Extra Strategy Leg Definition: 30 bytes                                 *)
(***************************************************************************)

ExtraStrategyLegDefinition ==
    [ legBodyLength            : Sample(1),
      legMarketId              : Sample(4),
      legUnderlyingMarketId    : Sample(4),
      reserved2                : Sample(2),
      legSide                  : Sample(1),
      legStrategyCode          : Sample(2),
      legRatioQtyNumerator     : Sample(4),
      legRatioQtyDenominator   : Sample(4),
      legRatioPriceNumerator   : Sample(4),
      legRatioPriceDenominator : Sample(4) ]

EncodeExtraStrategyLegDefinition(message) ==
    message.legBodyLength
        \o message.legMarketId
        \o message.legUnderlyingMarketId
        \o message.reserved2
        \o message.legSide
        \o message.legStrategyCode
        \o message.legRatioQtyNumerator
        \o message.legRatioQtyDenominator
        \o message.legRatioPriceNumerator
        \o message.legRatioPriceDenominator

DecodeExtraStrategyLegDefinition(bytes) ==
    LET legBodyLength == ReadBytes(bytes, 1) IN IF ~legBodyLength.ok THEN Fail ELSE
    LET legMarketId == ReadBytes(legBodyLength.rest, 4) IN IF ~legMarketId.ok THEN Fail ELSE
    LET legUnderlyingMarketId == ReadBytes(legMarketId.rest, 4) IN IF ~legUnderlyingMarketId.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(legUnderlyingMarketId.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET legSide == ReadBytes(reserved2.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legStrategyCode == ReadBytes(legSide.rest, 2) IN IF ~legStrategyCode.ok THEN Fail ELSE
    LET legRatioQtyNumerator == ReadBytes(legStrategyCode.rest, 4) IN IF ~legRatioQtyNumerator.ok THEN Fail ELSE
    LET legRatioQtyDenominator == ReadBytes(legRatioQtyNumerator.rest, 4) IN IF ~legRatioQtyDenominator.ok THEN Fail ELSE
    LET legRatioPriceNumerator == ReadBytes(legRatioQtyDenominator.rest, 4) IN IF ~legRatioPriceNumerator.ok THEN Fail ELSE
    LET legRatioPriceDenominator == ReadBytes(legRatioPriceNumerator.rest, 4) IN IF ~legRatioPriceDenominator.ok THEN Fail ELSE
    Ok([ legBodyLength            |-> legBodyLength.value,
         legMarketId              |-> legMarketId.value,
         legUnderlyingMarketId    |-> legUnderlyingMarketId.value,
         reserved2                |-> reserved2.value,
         legSide                  |-> legSide.value,
         legStrategyCode          |-> legStrategyCode.value,
         legRatioQtyNumerator     |-> legRatioQtyNumerator.value,
         legRatioQtyDenominator   |-> legRatioQtyDenominator.value,
         legRatioPriceNumerator   |-> legRatioPriceNumerator.value,
         legRatioPriceDenominator |-> legRatioPriceDenominator.value ], legRatioPriceDenominator.rest)

ZeroExtraStrategyLegDefinition ==
    [ legBodyLength            |-> [i \in 1 .. 1 |-> 0],
      legMarketId              |-> [i \in 1 .. 4 |-> 0],
      legUnderlyingMarketId    |-> [i \in 1 .. 4 |-> 0],
      reserved2                |-> [i \in 1 .. 2 |-> 0],
      legSide                  |-> [i \in 1 .. 1 |-> 0],
      legStrategyCode          |-> [i \in 1 .. 2 |-> 0],
      legRatioQtyNumerator     |-> [i \in 1 .. 4 |-> 0],
      legRatioQtyDenominator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceNumerator   |-> [i \in 1 .. 4 |-> 0],
      legRatioPriceDenominator |-> [i \in 1 .. 4 |-> 0] ]

(* Extra Strategy Leg Definition at zero, then each field in turn at the values it is checked at *)
CheckedExtraStrategyLegDefinition ==
    { ZeroExtraStrategyLegDefinition }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legBodyLength = one] : one \in Sample(1) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legMarketId = one] : one \in Sample(4) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legUnderlyingMarketId = one] : one \in Sample(4) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legStrategyCode = one] : one \in Sample(2) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legRatioQtyNumerator = one] : one \in Sample(4) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legRatioQtyDenominator = one] : one \in Sample(4) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legRatioPriceNumerator = one] : one \in Sample(4) }
        \cup { [ZeroExtraStrategyLegDefinition EXCEPT !.legRatioPriceDenominator = one] : one \in Sample(4) }

(* A run of Extra Strategy Leg Definition, written one after another *)
RECURSIVE EncodeExtraStrategyLegDefinitionList(_)
EncodeExtraStrategyLegDefinitionList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeExtraStrategyLegDefinition(Head(messages)) \o EncodeExtraStrategyLegDefinitionList(Tail(messages))

(* As many Extra Strategy Leg Definition as the field that counts them says *)
RECURSIVE ReadExtraStrategyLegDefinitionList(_, _)
ReadExtraStrategyLegDefinitionList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeExtraStrategyLegDefinition(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadExtraStrategyLegDefinitionList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Extra Strategy Leg Definition of each kind, for the lists that carry them *)
OneExtraStrategyLegDefinition == { ZeroExtraStrategyLegDefinition }

(***************************************************************************)
(* New Options Strategy Definition Message                                 *)
(***************************************************************************)

NewOptionsStrategyDefinitionMessage ==
    [ marketId                   : Sample(4),
      underlyingMarketId         : Sample(4),
      contractSymbol             : Sample(35),
      tradingStatus              : Sample(1),
      orderPriceDenominator      : Sample(1),
      incrementPrice             : Sample(4),
      incrementQty               : Sample(4),
      minQty                     : Sample(4),
      strategyLegDefinition      : SampleLists(OneStrategyLegDefinition),
      hedgeDefinition            : SampleLists(OneHedgeDefinition),
      securitySubType            : Sample(2),
      isBlockOnly                : Sample(1),
      strategySymbol             : Sample(18),
      gtAllowed                  : Sample(1),
      mifidRegulatedMarket       : Sample(1),
      dealPriceDenominator       : Sample(1),
      settlePriceDenominator     : Sample(1),
      unitQtyDenominator         : Sample(1),
      testMarketIndicator        : Sample(1),
      contractSymbolExtra        : Sample(35),
      legDealSuppressed          : Sample(1),
      isTradable                 : Sample(1),
      oldNumOfCycles             : Sample(2),
      optionsExpirationYear      : Sample(2),
      optionsExpirationMonth     : Sample(2),
      optionsExpirationDay       : Sample(2),
      marketTypeId               : Sample(2),
      overrideBlockMin           : Sample(1),
      extraStrategyLegDefinition : SampleLists(OneExtraStrategyLegDefinition),
      numOfCycles                : Sample(4),
      minPrice                   : Sample(8),
      maxPrice                   : Sample(8) ]

EncodeNewOptionsStrategyDefinitionMessage(message) ==
    message.marketId
        \o message.underlyingMarketId
        \o message.contractSymbol
        \o message.tradingStatus
        \o message.orderPriceDenominator
        \o message.incrementPrice
        \o message.incrementQty
        \o message.minQty
        \o EncodeUIntBE(Len(message.strategyLegDefinition), 1)
        \o EncodeStrategyLegDefinitionList(message.strategyLegDefinition)
        \o EncodeUIntBE(Len(message.hedgeDefinition), 1)
        \o EncodeHedgeDefinitionList(message.hedgeDefinition)
        \o message.securitySubType
        \o message.isBlockOnly
        \o message.strategySymbol
        \o message.gtAllowed
        \o message.mifidRegulatedMarket
        \o message.dealPriceDenominator
        \o message.settlePriceDenominator
        \o message.unitQtyDenominator
        \o message.testMarketIndicator
        \o message.contractSymbolExtra
        \o message.legDealSuppressed
        \o message.isTradable
        \o message.oldNumOfCycles
        \o message.optionsExpirationYear
        \o message.optionsExpirationMonth
        \o message.optionsExpirationDay
        \o message.marketTypeId
        \o message.overrideBlockMin
        \o EncodeUIntBE(Len(message.extraStrategyLegDefinition), 1)
        \o EncodeExtraStrategyLegDefinitionList(message.extraStrategyLegDefinition)
        \o message.numOfCycles
        \o message.minPrice
        \o message.maxPrice

DecodeNewOptionsStrategyDefinitionMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET underlyingMarketId == ReadBytes(marketId.rest, 4) IN IF ~underlyingMarketId.ok THEN Fail ELSE
    LET contractSymbol == ReadBytes(underlyingMarketId.rest, 35) IN IF ~contractSymbol.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(contractSymbol.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET orderPriceDenominator == ReadBytes(tradingStatus.rest, 1) IN IF ~orderPriceDenominator.ok THEN Fail ELSE
    LET incrementPrice == ReadBytes(orderPriceDenominator.rest, 4) IN IF ~incrementPrice.ok THEN Fail ELSE
    LET incrementQty == ReadBytes(incrementPrice.rest, 4) IN IF ~incrementQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(incrementQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET numberOfStrategyLegDefinitions == ReadUIntBE(minQty.rest, 1) IN IF ~numberOfStrategyLegDefinitions.ok THEN Fail ELSE
    LET strategyLegDefinition == ReadStrategyLegDefinitionList(numberOfStrategyLegDefinitions.rest, numberOfStrategyLegDefinitions.value) IN IF ~strategyLegDefinition.ok THEN Fail ELSE
    LET numberOfHedgeDefinitions == ReadUIntBE(strategyLegDefinition.rest, 1) IN IF ~numberOfHedgeDefinitions.ok THEN Fail ELSE
    LET hedgeDefinition == ReadHedgeDefinitionList(numberOfHedgeDefinitions.rest, numberOfHedgeDefinitions.value) IN IF ~hedgeDefinition.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(hedgeDefinition.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET isBlockOnly == ReadBytes(securitySubType.rest, 1) IN IF ~isBlockOnly.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(isBlockOnly.rest, 18) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET gtAllowed == ReadBytes(strategySymbol.rest, 1) IN IF ~gtAllowed.ok THEN Fail ELSE
    LET mifidRegulatedMarket == ReadBytes(gtAllowed.rest, 1) IN IF ~mifidRegulatedMarket.ok THEN Fail ELSE
    LET dealPriceDenominator == ReadBytes(mifidRegulatedMarket.rest, 1) IN IF ~dealPriceDenominator.ok THEN Fail ELSE
    LET settlePriceDenominator == ReadBytes(dealPriceDenominator.rest, 1) IN IF ~settlePriceDenominator.ok THEN Fail ELSE
    LET unitQtyDenominator == ReadBytes(settlePriceDenominator.rest, 1) IN IF ~unitQtyDenominator.ok THEN Fail ELSE
    LET testMarketIndicator == ReadBytes(unitQtyDenominator.rest, 1) IN IF ~testMarketIndicator.ok THEN Fail ELSE
    LET contractSymbolExtra == ReadBytes(testMarketIndicator.rest, 35) IN IF ~contractSymbolExtra.ok THEN Fail ELSE
    LET legDealSuppressed == ReadBytes(contractSymbolExtra.rest, 1) IN IF ~legDealSuppressed.ok THEN Fail ELSE
    LET isTradable == ReadBytes(legDealSuppressed.rest, 1) IN IF ~isTradable.ok THEN Fail ELSE
    LET oldNumOfCycles == ReadBytes(isTradable.rest, 2) IN IF ~oldNumOfCycles.ok THEN Fail ELSE
    LET optionsExpirationYear == ReadBytes(oldNumOfCycles.rest, 2) IN IF ~optionsExpirationYear.ok THEN Fail ELSE
    LET optionsExpirationMonth == ReadBytes(optionsExpirationYear.rest, 2) IN IF ~optionsExpirationMonth.ok THEN Fail ELSE
    LET optionsExpirationDay == ReadBytes(optionsExpirationMonth.rest, 2) IN IF ~optionsExpirationDay.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(optionsExpirationDay.rest, 2) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET overrideBlockMin == ReadBytes(marketTypeId.rest, 1) IN IF ~overrideBlockMin.ok THEN Fail ELSE
    LET numberOfExtraStrategyLegDefinitions == ReadUIntBE(overrideBlockMin.rest, 1) IN IF ~numberOfExtraStrategyLegDefinitions.ok THEN Fail ELSE
    LET extraStrategyLegDefinition == ReadExtraStrategyLegDefinitionList(numberOfExtraStrategyLegDefinitions.rest, numberOfExtraStrategyLegDefinitions.value) IN IF ~extraStrategyLegDefinition.ok THEN Fail ELSE
    LET numOfCycles == ReadBytes(extraStrategyLegDefinition.rest, 4) IN IF ~numOfCycles.ok THEN Fail ELSE
    LET minPrice == ReadBytes(numOfCycles.rest, 8) IN IF ~minPrice.ok THEN Fail ELSE
    LET maxPrice == ReadBytes(minPrice.rest, 8) IN IF ~maxPrice.ok THEN Fail ELSE
    Ok([ marketId                   |-> marketId.value,
         underlyingMarketId         |-> underlyingMarketId.value,
         contractSymbol             |-> contractSymbol.value,
         tradingStatus              |-> tradingStatus.value,
         orderPriceDenominator      |-> orderPriceDenominator.value,
         incrementPrice             |-> incrementPrice.value,
         incrementQty               |-> incrementQty.value,
         minQty                     |-> minQty.value,
         strategyLegDefinition      |-> strategyLegDefinition.value,
         hedgeDefinition            |-> hedgeDefinition.value,
         securitySubType            |-> securitySubType.value,
         isBlockOnly                |-> isBlockOnly.value,
         strategySymbol             |-> strategySymbol.value,
         gtAllowed                  |-> gtAllowed.value,
         mifidRegulatedMarket       |-> mifidRegulatedMarket.value,
         dealPriceDenominator       |-> dealPriceDenominator.value,
         settlePriceDenominator     |-> settlePriceDenominator.value,
         unitQtyDenominator         |-> unitQtyDenominator.value,
         testMarketIndicator        |-> testMarketIndicator.value,
         contractSymbolExtra        |-> contractSymbolExtra.value,
         legDealSuppressed          |-> legDealSuppressed.value,
         isTradable                 |-> isTradable.value,
         oldNumOfCycles             |-> oldNumOfCycles.value,
         optionsExpirationYear      |-> optionsExpirationYear.value,
         optionsExpirationMonth     |-> optionsExpirationMonth.value,
         optionsExpirationDay       |-> optionsExpirationDay.value,
         marketTypeId               |-> marketTypeId.value,
         overrideBlockMin           |-> overrideBlockMin.value,
         extraStrategyLegDefinition |-> extraStrategyLegDefinition.value,
         numOfCycles                |-> numOfCycles.value,
         minPrice                   |-> minPrice.value,
         maxPrice                   |-> maxPrice.value ], maxPrice.rest)

ZeroNewOptionsStrategyDefinitionMessage ==
    [ marketId                   |-> [i \in 1 .. 4 |-> 0],
      underlyingMarketId         |-> [i \in 1 .. 4 |-> 0],
      contractSymbol             |-> [i \in 1 .. 35 |-> 0],
      tradingStatus              |-> [i \in 1 .. 1 |-> 0],
      orderPriceDenominator      |-> [i \in 1 .. 1 |-> 0],
      incrementPrice             |-> [i \in 1 .. 4 |-> 0],
      incrementQty               |-> [i \in 1 .. 4 |-> 0],
      minQty                     |-> [i \in 1 .. 4 |-> 0],
      strategyLegDefinition      |-> << >>,
      hedgeDefinition            |-> << >>,
      securitySubType            |-> [i \in 1 .. 2 |-> 0],
      isBlockOnly                |-> [i \in 1 .. 1 |-> 0],
      strategySymbol             |-> [i \in 1 .. 18 |-> 0],
      gtAllowed                  |-> [i \in 1 .. 1 |-> 0],
      mifidRegulatedMarket       |-> [i \in 1 .. 1 |-> 0],
      dealPriceDenominator       |-> [i \in 1 .. 1 |-> 0],
      settlePriceDenominator     |-> [i \in 1 .. 1 |-> 0],
      unitQtyDenominator         |-> [i \in 1 .. 1 |-> 0],
      testMarketIndicator        |-> [i \in 1 .. 1 |-> 0],
      contractSymbolExtra        |-> [i \in 1 .. 35 |-> 0],
      legDealSuppressed          |-> [i \in 1 .. 1 |-> 0],
      isTradable                 |-> [i \in 1 .. 1 |-> 0],
      oldNumOfCycles             |-> [i \in 1 .. 2 |-> 0],
      optionsExpirationYear      |-> [i \in 1 .. 2 |-> 0],
      optionsExpirationMonth     |-> [i \in 1 .. 2 |-> 0],
      optionsExpirationDay       |-> [i \in 1 .. 2 |-> 0],
      marketTypeId               |-> [i \in 1 .. 2 |-> 0],
      overrideBlockMin           |-> [i \in 1 .. 1 |-> 0],
      extraStrategyLegDefinition |-> << >>,
      numOfCycles                |-> [i \in 1 .. 4 |-> 0],
      minPrice                   |-> [i \in 1 .. 8 |-> 0],
      maxPrice                   |-> [i \in 1 .. 8 |-> 0] ]

(* New Options Strategy Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOptionsStrategyDefinitionMessage ==
    { ZeroNewOptionsStrategyDefinitionMessage }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.underlyingMarketId = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.contractSymbol = one] : one \in Sample(35) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.orderPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.incrementPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.incrementQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.strategyLegDefinition = one] : one \in SampleLists(OneStrategyLegDefinition) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.hedgeDefinition = one] : one \in SampleLists(OneHedgeDefinition) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.isBlockOnly = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.strategySymbol = one] : one \in Sample(18) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.gtAllowed = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.mifidRegulatedMarket = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.dealPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.settlePriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.unitQtyDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.testMarketIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.contractSymbolExtra = one] : one \in Sample(35) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.legDealSuppressed = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.isTradable = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.oldNumOfCycles = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.optionsExpirationYear = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.optionsExpirationMonth = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.optionsExpirationDay = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.marketTypeId = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.overrideBlockMin = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.extraStrategyLegDefinition = one] : one \in SampleLists(OneExtraStrategyLegDefinition) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.numOfCycles = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.minPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOptionsStrategyDefinitionMessage EXCEPT !.maxPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* New Options Market Definition Message: 337 bytes                        *)
(***************************************************************************)

NewOptionsMarketDefinitionMessage ==
    [ marketId                 : Sample(4),
      underlyingMarketId       : Sample(4),
      futuresContractSymbol    : Sample(70),
      tradingStatus            : Sample(1),
      orderPriceDenominator    : Sample(1),
      incrementQty             : Sample(4),
      lotSize                  : Sample(4),
      marketDesc               : Sample(120),
      optionType               : Sample(1),
      strikePrice              : Sample(8),
      dealPriceDenominator     : Sample(1),
      minQty                   : Sample(4),
      currency                 : Sample(20),
      numDecimalsStrikePrice   : Sample(1),
      minOptionsPrice          : Sample(8),
      maxOptionsPrice          : Sample(8),
      incrementPremiumPrice    : Sample(4),
      optionsExpirationYear    : Sample(2),
      optionsExpirationMonth   : Sample(2),
      optionsExpirationDay     : Sample(2),
      optionsStyle             : Sample(1),
      optionsExpirationType    : Sample(1),
      hedgeMarketId            : Sample(4),
      settlePriceDenominator   : Sample(1),
      unitQtyDenominator       : Sample(1),
      tickValue                : Sample(8),
      flexAllowed              : Sample(1),
      settlementType           : Sample(1),
      isBlockOnly              : Sample(1),
      gtAllowed                : Sample(1),
      crossOrderSupported      : Sample(1),
      guaranteedCrossSupported : Sample(1),
      unitOfMeasure            : Sample(30),
      mifidRegulatedMarket     : Sample(1),
      screenLastTradeYear      : Sample(2),
      screenLastTradeMonth     : Sample(2),
      screenLastTradeDay       : Sample(2),
      isTradable               : Sample(1),
      oldNumOfCycles           : Sample(2),
      marketTypeId             : Sample(2),
      numOfCycles              : Sample(4) ]

EncodeNewOptionsMarketDefinitionMessage(message) ==
    message.marketId
        \o message.underlyingMarketId
        \o message.futuresContractSymbol
        \o message.tradingStatus
        \o message.orderPriceDenominator
        \o message.incrementQty
        \o message.lotSize
        \o message.marketDesc
        \o message.optionType
        \o message.strikePrice
        \o message.dealPriceDenominator
        \o message.minQty
        \o message.currency
        \o message.numDecimalsStrikePrice
        \o message.minOptionsPrice
        \o message.maxOptionsPrice
        \o message.incrementPremiumPrice
        \o message.optionsExpirationYear
        \o message.optionsExpirationMonth
        \o message.optionsExpirationDay
        \o message.optionsStyle
        \o message.optionsExpirationType
        \o message.hedgeMarketId
        \o message.settlePriceDenominator
        \o message.unitQtyDenominator
        \o message.tickValue
        \o message.flexAllowed
        \o message.settlementType
        \o message.isBlockOnly
        \o message.gtAllowed
        \o message.crossOrderSupported
        \o message.guaranteedCrossSupported
        \o message.unitOfMeasure
        \o message.mifidRegulatedMarket
        \o message.screenLastTradeYear
        \o message.screenLastTradeMonth
        \o message.screenLastTradeDay
        \o message.isTradable
        \o message.oldNumOfCycles
        \o message.marketTypeId
        \o message.numOfCycles

DecodeNewOptionsMarketDefinitionMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET underlyingMarketId == ReadBytes(marketId.rest, 4) IN IF ~underlyingMarketId.ok THEN Fail ELSE
    LET futuresContractSymbol == ReadBytes(underlyingMarketId.rest, 70) IN IF ~futuresContractSymbol.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(futuresContractSymbol.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET orderPriceDenominator == ReadBytes(tradingStatus.rest, 1) IN IF ~orderPriceDenominator.ok THEN Fail ELSE
    LET incrementQty == ReadBytes(orderPriceDenominator.rest, 4) IN IF ~incrementQty.ok THEN Fail ELSE
    LET lotSize == ReadBytes(incrementQty.rest, 4) IN IF ~lotSize.ok THEN Fail ELSE
    LET marketDesc == ReadBytes(lotSize.rest, 120) IN IF ~marketDesc.ok THEN Fail ELSE
    LET optionType == ReadBytes(marketDesc.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(optionType.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET dealPriceDenominator == ReadBytes(strikePrice.rest, 1) IN IF ~dealPriceDenominator.ok THEN Fail ELSE
    LET minQty == ReadBytes(dealPriceDenominator.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET currency == ReadBytes(minQty.rest, 20) IN IF ~currency.ok THEN Fail ELSE
    LET numDecimalsStrikePrice == ReadBytes(currency.rest, 1) IN IF ~numDecimalsStrikePrice.ok THEN Fail ELSE
    LET minOptionsPrice == ReadBytes(numDecimalsStrikePrice.rest, 8) IN IF ~minOptionsPrice.ok THEN Fail ELSE
    LET maxOptionsPrice == ReadBytes(minOptionsPrice.rest, 8) IN IF ~maxOptionsPrice.ok THEN Fail ELSE
    LET incrementPremiumPrice == ReadBytes(maxOptionsPrice.rest, 4) IN IF ~incrementPremiumPrice.ok THEN Fail ELSE
    LET optionsExpirationYear == ReadBytes(incrementPremiumPrice.rest, 2) IN IF ~optionsExpirationYear.ok THEN Fail ELSE
    LET optionsExpirationMonth == ReadBytes(optionsExpirationYear.rest, 2) IN IF ~optionsExpirationMonth.ok THEN Fail ELSE
    LET optionsExpirationDay == ReadBytes(optionsExpirationMonth.rest, 2) IN IF ~optionsExpirationDay.ok THEN Fail ELSE
    LET optionsStyle == ReadBytes(optionsExpirationDay.rest, 1) IN IF ~optionsStyle.ok THEN Fail ELSE
    LET optionsExpirationType == ReadBytes(optionsStyle.rest, 1) IN IF ~optionsExpirationType.ok THEN Fail ELSE
    LET hedgeMarketId == ReadBytes(optionsExpirationType.rest, 4) IN IF ~hedgeMarketId.ok THEN Fail ELSE
    LET settlePriceDenominator == ReadBytes(hedgeMarketId.rest, 1) IN IF ~settlePriceDenominator.ok THEN Fail ELSE
    LET unitQtyDenominator == ReadBytes(settlePriceDenominator.rest, 1) IN IF ~unitQtyDenominator.ok THEN Fail ELSE
    LET tickValue == ReadBytes(unitQtyDenominator.rest, 8) IN IF ~tickValue.ok THEN Fail ELSE
    LET flexAllowed == ReadBytes(tickValue.rest, 1) IN IF ~flexAllowed.ok THEN Fail ELSE
    LET settlementType == ReadBytes(flexAllowed.rest, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET isBlockOnly == ReadBytes(settlementType.rest, 1) IN IF ~isBlockOnly.ok THEN Fail ELSE
    LET gtAllowed == ReadBytes(isBlockOnly.rest, 1) IN IF ~gtAllowed.ok THEN Fail ELSE
    LET crossOrderSupported == ReadBytes(gtAllowed.rest, 1) IN IF ~crossOrderSupported.ok THEN Fail ELSE
    LET guaranteedCrossSupported == ReadBytes(crossOrderSupported.rest, 1) IN IF ~guaranteedCrossSupported.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(guaranteedCrossSupported.rest, 30) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET mifidRegulatedMarket == ReadBytes(unitOfMeasure.rest, 1) IN IF ~mifidRegulatedMarket.ok THEN Fail ELSE
    LET screenLastTradeYear == ReadBytes(mifidRegulatedMarket.rest, 2) IN IF ~screenLastTradeYear.ok THEN Fail ELSE
    LET screenLastTradeMonth == ReadBytes(screenLastTradeYear.rest, 2) IN IF ~screenLastTradeMonth.ok THEN Fail ELSE
    LET screenLastTradeDay == ReadBytes(screenLastTradeMonth.rest, 2) IN IF ~screenLastTradeDay.ok THEN Fail ELSE
    LET isTradable == ReadBytes(screenLastTradeDay.rest, 1) IN IF ~isTradable.ok THEN Fail ELSE
    LET oldNumOfCycles == ReadBytes(isTradable.rest, 2) IN IF ~oldNumOfCycles.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(oldNumOfCycles.rest, 2) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET numOfCycles == ReadBytes(marketTypeId.rest, 4) IN IF ~numOfCycles.ok THEN Fail ELSE
    Ok([ marketId                 |-> marketId.value,
         underlyingMarketId       |-> underlyingMarketId.value,
         futuresContractSymbol    |-> futuresContractSymbol.value,
         tradingStatus            |-> tradingStatus.value,
         orderPriceDenominator    |-> orderPriceDenominator.value,
         incrementQty             |-> incrementQty.value,
         lotSize                  |-> lotSize.value,
         marketDesc               |-> marketDesc.value,
         optionType               |-> optionType.value,
         strikePrice              |-> strikePrice.value,
         dealPriceDenominator     |-> dealPriceDenominator.value,
         minQty                   |-> minQty.value,
         currency                 |-> currency.value,
         numDecimalsStrikePrice   |-> numDecimalsStrikePrice.value,
         minOptionsPrice          |-> minOptionsPrice.value,
         maxOptionsPrice          |-> maxOptionsPrice.value,
         incrementPremiumPrice    |-> incrementPremiumPrice.value,
         optionsExpirationYear    |-> optionsExpirationYear.value,
         optionsExpirationMonth   |-> optionsExpirationMonth.value,
         optionsExpirationDay     |-> optionsExpirationDay.value,
         optionsStyle             |-> optionsStyle.value,
         optionsExpirationType    |-> optionsExpirationType.value,
         hedgeMarketId            |-> hedgeMarketId.value,
         settlePriceDenominator   |-> settlePriceDenominator.value,
         unitQtyDenominator       |-> unitQtyDenominator.value,
         tickValue                |-> tickValue.value,
         flexAllowed              |-> flexAllowed.value,
         settlementType           |-> settlementType.value,
         isBlockOnly              |-> isBlockOnly.value,
         gtAllowed                |-> gtAllowed.value,
         crossOrderSupported      |-> crossOrderSupported.value,
         guaranteedCrossSupported |-> guaranteedCrossSupported.value,
         unitOfMeasure            |-> unitOfMeasure.value,
         mifidRegulatedMarket     |-> mifidRegulatedMarket.value,
         screenLastTradeYear      |-> screenLastTradeYear.value,
         screenLastTradeMonth     |-> screenLastTradeMonth.value,
         screenLastTradeDay       |-> screenLastTradeDay.value,
         isTradable               |-> isTradable.value,
         oldNumOfCycles           |-> oldNumOfCycles.value,
         marketTypeId             |-> marketTypeId.value,
         numOfCycles              |-> numOfCycles.value ], numOfCycles.rest)

ZeroNewOptionsMarketDefinitionMessage ==
    [ marketId                 |-> [i \in 1 .. 4 |-> 0],
      underlyingMarketId       |-> [i \in 1 .. 4 |-> 0],
      futuresContractSymbol    |-> [i \in 1 .. 70 |-> 0],
      tradingStatus            |-> [i \in 1 .. 1 |-> 0],
      orderPriceDenominator    |-> [i \in 1 .. 1 |-> 0],
      incrementQty             |-> [i \in 1 .. 4 |-> 0],
      lotSize                  |-> [i \in 1 .. 4 |-> 0],
      marketDesc               |-> [i \in 1 .. 120 |-> 0],
      optionType               |-> [i \in 1 .. 1 |-> 0],
      strikePrice              |-> [i \in 1 .. 8 |-> 0],
      dealPriceDenominator     |-> [i \in 1 .. 1 |-> 0],
      minQty                   |-> [i \in 1 .. 4 |-> 0],
      currency                 |-> [i \in 1 .. 20 |-> 0],
      numDecimalsStrikePrice   |-> [i \in 1 .. 1 |-> 0],
      minOptionsPrice          |-> [i \in 1 .. 8 |-> 0],
      maxOptionsPrice          |-> [i \in 1 .. 8 |-> 0],
      incrementPremiumPrice    |-> [i \in 1 .. 4 |-> 0],
      optionsExpirationYear    |-> [i \in 1 .. 2 |-> 0],
      optionsExpirationMonth   |-> [i \in 1 .. 2 |-> 0],
      optionsExpirationDay     |-> [i \in 1 .. 2 |-> 0],
      optionsStyle             |-> [i \in 1 .. 1 |-> 0],
      optionsExpirationType    |-> [i \in 1 .. 1 |-> 0],
      hedgeMarketId            |-> [i \in 1 .. 4 |-> 0],
      settlePriceDenominator   |-> [i \in 1 .. 1 |-> 0],
      unitQtyDenominator       |-> [i \in 1 .. 1 |-> 0],
      tickValue                |-> [i \in 1 .. 8 |-> 0],
      flexAllowed              |-> [i \in 1 .. 1 |-> 0],
      settlementType           |-> [i \in 1 .. 1 |-> 0],
      isBlockOnly              |-> [i \in 1 .. 1 |-> 0],
      gtAllowed                |-> [i \in 1 .. 1 |-> 0],
      crossOrderSupported      |-> [i \in 1 .. 1 |-> 0],
      guaranteedCrossSupported |-> [i \in 1 .. 1 |-> 0],
      unitOfMeasure            |-> [i \in 1 .. 30 |-> 0],
      mifidRegulatedMarket     |-> [i \in 1 .. 1 |-> 0],
      screenLastTradeYear      |-> [i \in 1 .. 2 |-> 0],
      screenLastTradeMonth     |-> [i \in 1 .. 2 |-> 0],
      screenLastTradeDay       |-> [i \in 1 .. 2 |-> 0],
      isTradable               |-> [i \in 1 .. 1 |-> 0],
      oldNumOfCycles           |-> [i \in 1 .. 2 |-> 0],
      marketTypeId             |-> [i \in 1 .. 2 |-> 0],
      numOfCycles              |-> [i \in 1 .. 4 |-> 0] ]

(* New Options Market Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOptionsMarketDefinitionMessage ==
    { ZeroNewOptionsMarketDefinitionMessage }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.underlyingMarketId = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.futuresContractSymbol = one] : one \in Sample(70) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.orderPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.incrementQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.lotSize = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.marketDesc = one] : one \in Sample(120) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.dealPriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.currency = one] : one \in Sample(20) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.numDecimalsStrikePrice = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.minOptionsPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.maxOptionsPrice = one] : one \in Sample(8) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.incrementPremiumPrice = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.optionsExpirationYear = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.optionsExpirationMonth = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.optionsExpirationDay = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.optionsStyle = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.optionsExpirationType = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.hedgeMarketId = one] : one \in Sample(4) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.settlePriceDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.unitQtyDenominator = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.tickValue = one] : one \in Sample(8) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.flexAllowed = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.isBlockOnly = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.gtAllowed = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.crossOrderSupported = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.guaranteedCrossSupported = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.unitOfMeasure = one] : one \in Sample(30) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.mifidRegulatedMarket = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.screenLastTradeYear = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.screenLastTradeMonth = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.screenLastTradeDay = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.isTradable = one] : one \in Sample(1) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.oldNumOfCycles = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.marketTypeId = one] : one \in Sample(2) }
        \cup { [ZeroNewOptionsMarketDefinitionMessage EXCEPT !.numOfCycles = one] : one \in Sample(4) }

(***************************************************************************)
(* Option Open Interest Message: 26 bytes                                  *)
(***************************************************************************)

OptionOpenInterestMessage ==
    [ marketId         : Sample(4),
      openInterest     : Sample(4),
      messageDateTime  : Sample(8),
      openInterestDate : Sample(10) ]

EncodeOptionOpenInterestMessage(message) ==
    message.marketId
        \o message.openInterest
        \o message.messageDateTime
        \o message.openInterestDate

DecodeOptionOpenInterestMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET openInterest == ReadBytes(marketId.rest, 4) IN IF ~openInterest.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(openInterest.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET openInterestDate == ReadBytes(messageDateTime.rest, 10) IN IF ~openInterestDate.ok THEN Fail ELSE
    Ok([ marketId         |-> marketId.value,
         openInterest     |-> openInterest.value,
         messageDateTime  |-> messageDateTime.value,
         openInterestDate |-> openInterestDate.value ], openInterestDate.rest)

ZeroOptionOpenInterestMessage ==
    [ marketId         |-> [i \in 1 .. 4 |-> 0],
      openInterest     |-> [i \in 1 .. 4 |-> 0],
      messageDateTime  |-> [i \in 1 .. 8 |-> 0],
      openInterestDate |-> [i \in 1 .. 10 |-> 0] ]

(* Option Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionOpenInterestMessage ==
    { ZeroOptionOpenInterestMessage }
        \cup { [ZeroOptionOpenInterestMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpenInterestMessage EXCEPT !.openInterest = one] : one \in Sample(4) }
        \cup { [ZeroOptionOpenInterestMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroOptionOpenInterestMessage EXCEPT !.openInterestDate = one] : one \in Sample(10) }

(***************************************************************************)
(* Option Settlement Price Message: 53 bytes                               *)
(***************************************************************************)

OptionSettlementPriceMessage ==
    [ marketId                              : Sample(4),
      settlementPriceWithDealPricePrecision : Sample(8),
      messageDateTime                       : Sample(8),
      isOfficial                            : Sample(1),
      valuationDateTime                     : Sample(8),
      volatility                            : Sample(8),
      settlementPrice                       : Sample(8),
      delta                                 : Sample(8) ]

EncodeOptionSettlementPriceMessage(message) ==
    message.marketId
        \o message.settlementPriceWithDealPricePrecision
        \o message.messageDateTime
        \o message.isOfficial
        \o message.valuationDateTime
        \o message.volatility
        \o message.settlementPrice
        \o message.delta

DecodeOptionSettlementPriceMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET settlementPriceWithDealPricePrecision == ReadBytes(marketId.rest, 8) IN IF ~settlementPriceWithDealPricePrecision.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(settlementPriceWithDealPricePrecision.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET isOfficial == ReadBytes(messageDateTime.rest, 1) IN IF ~isOfficial.ok THEN Fail ELSE
    LET valuationDateTime == ReadBytes(isOfficial.rest, 8) IN IF ~valuationDateTime.ok THEN Fail ELSE
    LET volatility == ReadBytes(valuationDateTime.rest, 8) IN IF ~volatility.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(volatility.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET delta == ReadBytes(settlementPrice.rest, 8) IN IF ~delta.ok THEN Fail ELSE
    Ok([ marketId                              |-> marketId.value,
         settlementPriceWithDealPricePrecision |-> settlementPriceWithDealPricePrecision.value,
         messageDateTime                       |-> messageDateTime.value,
         isOfficial                            |-> isOfficial.value,
         valuationDateTime                     |-> valuationDateTime.value,
         volatility                            |-> volatility.value,
         settlementPrice                       |-> settlementPrice.value,
         delta                                 |-> delta.value ], delta.rest)

ZeroOptionSettlementPriceMessage ==
    [ marketId                              |-> [i \in 1 .. 4 |-> 0],
      settlementPriceWithDealPricePrecision |-> [i \in 1 .. 8 |-> 0],
      messageDateTime                       |-> [i \in 1 .. 8 |-> 0],
      isOfficial                            |-> [i \in 1 .. 1 |-> 0],
      valuationDateTime                     |-> [i \in 1 .. 8 |-> 0],
      volatility                            |-> [i \in 1 .. 8 |-> 0],
      settlementPrice                       |-> [i \in 1 .. 8 |-> 0],
      delta                                 |-> [i \in 1 .. 8 |-> 0] ]

(* Option Settlement Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionSettlementPriceMessage ==
    { ZeroOptionSettlementPriceMessage }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.settlementPriceWithDealPricePrecision = one] : one \in Sample(8) }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.isOfficial = one] : one \in Sample(1) }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.valuationDateTime = one] : one \in Sample(8) }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.volatility = one] : one \in Sample(8) }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }
        \cup { [ZeroOptionSettlementPriceMessage EXCEPT !.delta = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Snapshot Order Message: 41 bytes                                 *)
(***************************************************************************)

MarketSnapshotOrderMessage ==
    [ marketId             : Sample(4),
      orderId              : Sample(8),
      orderSequenceId      : Sample(2),
      side                 : Sample(1),
      price                : Sample(8),
      quantity             : Sample(4),
      isImplied            : Sample(1),
      isRfq                : Sample(1),
      orderEntryDateTime   : Sample(8),
      sequenceWithinMillis : Sample(4) ]

EncodeMarketSnapshotOrderMessage(message) ==
    message.marketId
        \o message.orderId
        \o message.orderSequenceId
        \o message.side
        \o message.price
        \o message.quantity
        \o message.isImplied
        \o message.isRfq
        \o message.orderEntryDateTime
        \o message.sequenceWithinMillis

DecodeMarketSnapshotOrderMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET orderId == ReadBytes(marketId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderSequenceId == ReadBytes(orderId.rest, 2) IN IF ~orderSequenceId.ok THEN Fail ELSE
    LET side == ReadBytes(orderSequenceId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET price == ReadBytes(side.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET isImplied == ReadBytes(quantity.rest, 1) IN IF ~isImplied.ok THEN Fail ELSE
    LET isRfq == ReadBytes(isImplied.rest, 1) IN IF ~isRfq.ok THEN Fail ELSE
    LET orderEntryDateTime == ReadBytes(isRfq.rest, 8) IN IF ~orderEntryDateTime.ok THEN Fail ELSE
    LET sequenceWithinMillis == ReadBytes(orderEntryDateTime.rest, 4) IN IF ~sequenceWithinMillis.ok THEN Fail ELSE
    Ok([ marketId             |-> marketId.value,
         orderId              |-> orderId.value,
         orderSequenceId      |-> orderSequenceId.value,
         side                 |-> side.value,
         price                |-> price.value,
         quantity             |-> quantity.value,
         isImplied            |-> isImplied.value,
         isRfq                |-> isRfq.value,
         orderEntryDateTime   |-> orderEntryDateTime.value,
         sequenceWithinMillis |-> sequenceWithinMillis.value ], sequenceWithinMillis.rest)

ZeroMarketSnapshotOrderMessage ==
    [ marketId             |-> [i \in 1 .. 4 |-> 0],
      orderId              |-> [i \in 1 .. 8 |-> 0],
      orderSequenceId      |-> [i \in 1 .. 2 |-> 0],
      side                 |-> [i \in 1 .. 1 |-> 0],
      price                |-> [i \in 1 .. 8 |-> 0],
      quantity             |-> [i \in 1 .. 4 |-> 0],
      isImplied            |-> [i \in 1 .. 1 |-> 0],
      isRfq                |-> [i \in 1 .. 1 |-> 0],
      orderEntryDateTime   |-> [i \in 1 .. 8 |-> 0],
      sequenceWithinMillis |-> [i \in 1 .. 4 |-> 0] ]

(* Market Snapshot Order Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSnapshotOrderMessage ==
    { ZeroMarketSnapshotOrderMessage }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.orderSequenceId = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.isImplied = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.isRfq = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.orderEntryDateTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotOrderMessage EXCEPT !.sequenceWithinMillis = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Or Modify Order Message: 58 bytes                                   *)
(***************************************************************************)

AddOrModifyOrderMessage ==
    [ marketId                              : Sample(4),
      orderId                               : Sample(8),
      orderSequenceId                       : Sample(2),
      side                                  : Sample(1),
      price                                 : Sample(8),
      quantity                              : Sample(4),
      isImplied                             : Sample(1),
      isRfq                                 : Sample(1),
      orderEntryDateTime                    : Sample(8),
      modifyFlags                           : Sample(1),
      sequenceWithinMillis                  : Sample(4),
      modificationTimestamp                 : Sample(8),
      requestTradingEngineReceivedTimestamp : Sample(8) ]

EncodeAddOrModifyOrderMessage(message) ==
    message.marketId
        \o message.orderId
        \o message.orderSequenceId
        \o message.side
        \o message.price
        \o message.quantity
        \o message.isImplied
        \o message.isRfq
        \o message.orderEntryDateTime
        \o message.modifyFlags
        \o message.sequenceWithinMillis
        \o message.modificationTimestamp
        \o message.requestTradingEngineReceivedTimestamp

DecodeAddOrModifyOrderMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET orderId == ReadBytes(marketId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderSequenceId == ReadBytes(orderId.rest, 2) IN IF ~orderSequenceId.ok THEN Fail ELSE
    LET side == ReadBytes(orderSequenceId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET price == ReadBytes(side.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET isImplied == ReadBytes(quantity.rest, 1) IN IF ~isImplied.ok THEN Fail ELSE
    LET isRfq == ReadBytes(isImplied.rest, 1) IN IF ~isRfq.ok THEN Fail ELSE
    LET orderEntryDateTime == ReadBytes(isRfq.rest, 8) IN IF ~orderEntryDateTime.ok THEN Fail ELSE
    LET modifyFlags == ReadBytes(orderEntryDateTime.rest, 1) IN IF ~modifyFlags.ok THEN Fail ELSE
    LET sequenceWithinMillis == ReadBytes(modifyFlags.rest, 4) IN IF ~sequenceWithinMillis.ok THEN Fail ELSE
    LET modificationTimestamp == ReadBytes(sequenceWithinMillis.rest, 8) IN IF ~modificationTimestamp.ok THEN Fail ELSE
    LET requestTradingEngineReceivedTimestamp == ReadBytes(modificationTimestamp.rest, 8) IN IF ~requestTradingEngineReceivedTimestamp.ok THEN Fail ELSE
    Ok([ marketId                              |-> marketId.value,
         orderId                               |-> orderId.value,
         orderSequenceId                       |-> orderSequenceId.value,
         side                                  |-> side.value,
         price                                 |-> price.value,
         quantity                              |-> quantity.value,
         isImplied                             |-> isImplied.value,
         isRfq                                 |-> isRfq.value,
         orderEntryDateTime                    |-> orderEntryDateTime.value,
         modifyFlags                           |-> modifyFlags.value,
         sequenceWithinMillis                  |-> sequenceWithinMillis.value,
         modificationTimestamp                 |-> modificationTimestamp.value,
         requestTradingEngineReceivedTimestamp |-> requestTradingEngineReceivedTimestamp.value ], requestTradingEngineReceivedTimestamp.rest)

ZeroAddOrModifyOrderMessage ==
    [ marketId                              |-> [i \in 1 .. 4 |-> 0],
      orderId                               |-> [i \in 1 .. 8 |-> 0],
      orderSequenceId                       |-> [i \in 1 .. 2 |-> 0],
      side                                  |-> [i \in 1 .. 1 |-> 0],
      price                                 |-> [i \in 1 .. 8 |-> 0],
      quantity                              |-> [i \in 1 .. 4 |-> 0],
      isImplied                             |-> [i \in 1 .. 1 |-> 0],
      isRfq                                 |-> [i \in 1 .. 1 |-> 0],
      orderEntryDateTime                    |-> [i \in 1 .. 8 |-> 0],
      modifyFlags                           |-> [i \in 1 .. 1 |-> 0],
      sequenceWithinMillis                  |-> [i \in 1 .. 4 |-> 0],
      modificationTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      requestTradingEngineReceivedTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Add Or Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrModifyOrderMessage ==
    { ZeroAddOrModifyOrderMessage }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.orderSequenceId = one] : one \in Sample(2) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.isImplied = one] : one \in Sample(1) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.isRfq = one] : one \in Sample(1) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.orderEntryDateTime = one] : one \in Sample(8) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.modifyFlags = one] : one \in Sample(1) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.sequenceWithinMillis = one] : one \in Sample(4) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.modificationTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddOrModifyOrderMessage EXCEPT !.requestTradingEngineReceivedTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Delete Order Message: 32 bytes                                          *)
(***************************************************************************)

DeleteOrderMessage ==
    [ marketId                              : Sample(4),
      orderId                               : Sample(8),
      messageDateTime                       : Sample(8),
      sequenceWithinMillis                  : Sample(4),
      requestTradingEngineReceivedTimestamp : Sample(8) ]

EncodeDeleteOrderMessage(message) ==
    message.marketId
        \o message.orderId
        \o message.messageDateTime
        \o message.sequenceWithinMillis
        \o message.requestTradingEngineReceivedTimestamp

DecodeDeleteOrderMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET orderId == ReadBytes(marketId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(orderId.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET sequenceWithinMillis == ReadBytes(messageDateTime.rest, 4) IN IF ~sequenceWithinMillis.ok THEN Fail ELSE
    LET requestTradingEngineReceivedTimestamp == ReadBytes(sequenceWithinMillis.rest, 8) IN IF ~requestTradingEngineReceivedTimestamp.ok THEN Fail ELSE
    Ok([ marketId                              |-> marketId.value,
         orderId                               |-> orderId.value,
         messageDateTime                       |-> messageDateTime.value,
         sequenceWithinMillis                  |-> sequenceWithinMillis.value,
         requestTradingEngineReceivedTimestamp |-> requestTradingEngineReceivedTimestamp.value ], requestTradingEngineReceivedTimestamp.rest)

ZeroDeleteOrderMessage ==
    [ marketId                              |-> [i \in 1 .. 4 |-> 0],
      orderId                               |-> [i \in 1 .. 8 |-> 0],
      messageDateTime                       |-> [i \in 1 .. 8 |-> 0],
      sequenceWithinMillis                  |-> [i \in 1 .. 4 |-> 0],
      requestTradingEngineReceivedTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMessage ==
    { ZeroDeleteOrderMessage }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.sequenceWithinMillis = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.requestTradingEngineReceivedTimestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Message Bundle Marker: 10 bytes                                         *)
(***************************************************************************)

MessageBundleMarker ==
    [ startOrEnd         : Sample(1),
      tradeTransactionId : Sample(8),
      isTransactionEnd   : Sample(1) ]

EncodeMessageBundleMarker(message) ==
    message.startOrEnd
        \o message.tradeTransactionId
        \o message.isTransactionEnd

DecodeMessageBundleMarker(bytes) ==
    LET startOrEnd == ReadBytes(bytes, 1) IN IF ~startOrEnd.ok THEN Fail ELSE
    LET tradeTransactionId == ReadBytes(startOrEnd.rest, 8) IN IF ~tradeTransactionId.ok THEN Fail ELSE
    LET isTransactionEnd == ReadBytes(tradeTransactionId.rest, 1) IN IF ~isTransactionEnd.ok THEN Fail ELSE
    Ok([ startOrEnd         |-> startOrEnd.value,
         tradeTransactionId |-> tradeTransactionId.value,
         isTransactionEnd   |-> isTransactionEnd.value ], isTransactionEnd.rest)

ZeroMessageBundleMarker ==
    [ startOrEnd         |-> [i \in 1 .. 1 |-> 0],
      tradeTransactionId |-> [i \in 1 .. 8 |-> 0],
      isTransactionEnd   |-> [i \in 1 .. 1 |-> 0] ]

(* Message Bundle Marker at zero, then each field in turn at the values it is checked at *)
CheckedMessageBundleMarker ==
    { ZeroMessageBundleMarker }
        \cup { [ZeroMessageBundleMarker EXCEPT !.startOrEnd = one] : one \in Sample(1) }
        \cup { [ZeroMessageBundleMarker EXCEPT !.tradeTransactionId = one] : one \in Sample(8) }
        \cup { [ZeroMessageBundleMarker EXCEPT !.isTransactionEnd = one] : one \in Sample(1) }

(***************************************************************************)
(* Fixing Transition Message: 26 bytes                                     *)
(***************************************************************************)

FixingTransitionMessage ==
    [ marketId              : Sample(4),
      fixingStatus          : Sample(1),
      auctionEndTime        : Sample(8),
      thresholdImbalanceQty : Sample(4),
      messageDateTime       : Sample(8),
      numDecimalsQuantity   : Sample(1) ]

EncodeFixingTransitionMessage(message) ==
    message.marketId
        \o message.fixingStatus
        \o message.auctionEndTime
        \o message.thresholdImbalanceQty
        \o message.messageDateTime
        \o message.numDecimalsQuantity

DecodeFixingTransitionMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET fixingStatus == ReadBytes(marketId.rest, 1) IN IF ~fixingStatus.ok THEN Fail ELSE
    LET auctionEndTime == ReadBytes(fixingStatus.rest, 8) IN IF ~auctionEndTime.ok THEN Fail ELSE
    LET thresholdImbalanceQty == ReadBytes(auctionEndTime.rest, 4) IN IF ~thresholdImbalanceQty.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(thresholdImbalanceQty.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET numDecimalsQuantity == ReadBytes(messageDateTime.rest, 1) IN IF ~numDecimalsQuantity.ok THEN Fail ELSE
    Ok([ marketId              |-> marketId.value,
         fixingStatus          |-> fixingStatus.value,
         auctionEndTime        |-> auctionEndTime.value,
         thresholdImbalanceQty |-> thresholdImbalanceQty.value,
         messageDateTime       |-> messageDateTime.value,
         numDecimalsQuantity   |-> numDecimalsQuantity.value ], numDecimalsQuantity.rest)

ZeroFixingTransitionMessage ==
    [ marketId              |-> [i \in 1 .. 4 |-> 0],
      fixingStatus          |-> [i \in 1 .. 1 |-> 0],
      auctionEndTime        |-> [i \in 1 .. 8 |-> 0],
      thresholdImbalanceQty |-> [i \in 1 .. 4 |-> 0],
      messageDateTime       |-> [i \in 1 .. 8 |-> 0],
      numDecimalsQuantity   |-> [i \in 1 .. 1 |-> 0] ]

(* Fixing Transition Message at zero, then each field in turn at the values it is checked at *)
CheckedFixingTransitionMessage ==
    { ZeroFixingTransitionMessage }
        \cup { [ZeroFixingTransitionMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroFixingTransitionMessage EXCEPT !.fixingStatus = one] : one \in Sample(1) }
        \cup { [ZeroFixingTransitionMessage EXCEPT !.auctionEndTime = one] : one \in Sample(8) }
        \cup { [ZeroFixingTransitionMessage EXCEPT !.thresholdImbalanceQty = one] : one \in Sample(4) }
        \cup { [ZeroFixingTransitionMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroFixingTransitionMessage EXCEPT !.numDecimalsQuantity = one] : one \in Sample(1) }

(***************************************************************************)
(* Fixing Lockdown Message: 79 bytes                                       *)
(***************************************************************************)

FixingLockdownMessage ==
    [ marketId            : Sample(4),
      auctionDate         : Sample(10),
      messageDateTime     : Sample(8),
      description         : Sample(20),
      round               : Sample(2),
      aggBidQty           : Sample(4),
      aggOfferQty         : Sample(4),
      usdPrice            : Sample(8),
      isBalanced          : Sample(1),
      isFinal             : Sample(1),
      gbpPrice            : Sample(8),
      eurPrice            : Sample(8),
      numDecimalsQuantity : Sample(1) ]

EncodeFixingLockdownMessage(message) ==
    message.marketId
        \o message.auctionDate
        \o message.messageDateTime
        \o message.description
        \o message.round
        \o message.aggBidQty
        \o message.aggOfferQty
        \o message.usdPrice
        \o message.isBalanced
        \o message.isFinal
        \o message.gbpPrice
        \o message.eurPrice
        \o message.numDecimalsQuantity

DecodeFixingLockdownMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET auctionDate == ReadBytes(marketId.rest, 10) IN IF ~auctionDate.ok THEN Fail ELSE
    LET messageDateTime == ReadBytes(auctionDate.rest, 8) IN IF ~messageDateTime.ok THEN Fail ELSE
    LET description == ReadBytes(messageDateTime.rest, 20) IN IF ~description.ok THEN Fail ELSE
    LET round == ReadBytes(description.rest, 2) IN IF ~round.ok THEN Fail ELSE
    LET aggBidQty == ReadBytes(round.rest, 4) IN IF ~aggBidQty.ok THEN Fail ELSE
    LET aggOfferQty == ReadBytes(aggBidQty.rest, 4) IN IF ~aggOfferQty.ok THEN Fail ELSE
    LET usdPrice == ReadBytes(aggOfferQty.rest, 8) IN IF ~usdPrice.ok THEN Fail ELSE
    LET isBalanced == ReadBytes(usdPrice.rest, 1) IN IF ~isBalanced.ok THEN Fail ELSE
    LET isFinal == ReadBytes(isBalanced.rest, 1) IN IF ~isFinal.ok THEN Fail ELSE
    LET gbpPrice == ReadBytes(isFinal.rest, 8) IN IF ~gbpPrice.ok THEN Fail ELSE
    LET eurPrice == ReadBytes(gbpPrice.rest, 8) IN IF ~eurPrice.ok THEN Fail ELSE
    LET numDecimalsQuantity == ReadBytes(eurPrice.rest, 1) IN IF ~numDecimalsQuantity.ok THEN Fail ELSE
    Ok([ marketId            |-> marketId.value,
         auctionDate         |-> auctionDate.value,
         messageDateTime     |-> messageDateTime.value,
         description         |-> description.value,
         round               |-> round.value,
         aggBidQty           |-> aggBidQty.value,
         aggOfferQty         |-> aggOfferQty.value,
         usdPrice            |-> usdPrice.value,
         isBalanced          |-> isBalanced.value,
         isFinal             |-> isFinal.value,
         gbpPrice            |-> gbpPrice.value,
         eurPrice            |-> eurPrice.value,
         numDecimalsQuantity |-> numDecimalsQuantity.value ], numDecimalsQuantity.rest)

ZeroFixingLockdownMessage ==
    [ marketId            |-> [i \in 1 .. 4 |-> 0],
      auctionDate         |-> [i \in 1 .. 10 |-> 0],
      messageDateTime     |-> [i \in 1 .. 8 |-> 0],
      description         |-> [i \in 1 .. 20 |-> 0],
      round               |-> [i \in 1 .. 2 |-> 0],
      aggBidQty           |-> [i \in 1 .. 4 |-> 0],
      aggOfferQty         |-> [i \in 1 .. 4 |-> 0],
      usdPrice            |-> [i \in 1 .. 8 |-> 0],
      isBalanced          |-> [i \in 1 .. 1 |-> 0],
      isFinal             |-> [i \in 1 .. 1 |-> 0],
      gbpPrice            |-> [i \in 1 .. 8 |-> 0],
      eurPrice            |-> [i \in 1 .. 8 |-> 0],
      numDecimalsQuantity |-> [i \in 1 .. 1 |-> 0] ]

(* Fixing Lockdown Message at zero, then each field in turn at the values it is checked at *)
CheckedFixingLockdownMessage ==
    { ZeroFixingLockdownMessage }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.auctionDate = one] : one \in Sample(10) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.messageDateTime = one] : one \in Sample(8) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.description = one] : one \in Sample(20) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.round = one] : one \in Sample(2) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.aggBidQty = one] : one \in Sample(4) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.aggOfferQty = one] : one \in Sample(4) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.usdPrice = one] : one \in Sample(8) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.isBalanced = one] : one \in Sample(1) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.isFinal = one] : one \in Sample(1) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.gbpPrice = one] : one \in Sample(8) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.eurPrice = one] : one \in Sample(8) }
        \cup { [ZeroFixingLockdownMessage EXCEPT !.numDecimalsQuantity = one] : one \in Sample(1) }

(***************************************************************************)
(* Fixing Indicative Price Message: 25 bytes                               *)
(***************************************************************************)

FixingIndicativePriceMessage ==
    [ marketId               : Sample(4),
      ibaCurrency            : Sample(3),
      price                  : Sample(8),
      priceInGram            : Sample(8),
      numDecimalsPrice       : Sample(1),
      numDecimalsPriceInGram : Sample(1) ]

EncodeFixingIndicativePriceMessage(message) ==
    message.marketId
        \o message.ibaCurrency
        \o message.price
        \o message.priceInGram
        \o message.numDecimalsPrice
        \o message.numDecimalsPriceInGram

DecodeFixingIndicativePriceMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET ibaCurrency == ReadBytes(marketId.rest, 3) IN IF ~ibaCurrency.ok THEN Fail ELSE
    LET price == ReadBytes(ibaCurrency.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET priceInGram == ReadBytes(price.rest, 8) IN IF ~priceInGram.ok THEN Fail ELSE
    LET numDecimalsPrice == ReadBytes(priceInGram.rest, 1) IN IF ~numDecimalsPrice.ok THEN Fail ELSE
    LET numDecimalsPriceInGram == ReadBytes(numDecimalsPrice.rest, 1) IN IF ~numDecimalsPriceInGram.ok THEN Fail ELSE
    Ok([ marketId               |-> marketId.value,
         ibaCurrency            |-> ibaCurrency.value,
         price                  |-> price.value,
         priceInGram            |-> priceInGram.value,
         numDecimalsPrice       |-> numDecimalsPrice.value,
         numDecimalsPriceInGram |-> numDecimalsPriceInGram.value ], numDecimalsPriceInGram.rest)

ZeroFixingIndicativePriceMessage ==
    [ marketId               |-> [i \in 1 .. 4 |-> 0],
      ibaCurrency            |-> [i \in 1 .. 3 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      priceInGram            |-> [i \in 1 .. 8 |-> 0],
      numDecimalsPrice       |-> [i \in 1 .. 1 |-> 0],
      numDecimalsPriceInGram |-> [i \in 1 .. 1 |-> 0] ]

(* Fixing Indicative Price Message at zero, then each field in turn at the values it is checked at *)
CheckedFixingIndicativePriceMessage ==
    { ZeroFixingIndicativePriceMessage }
        \cup { [ZeroFixingIndicativePriceMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroFixingIndicativePriceMessage EXCEPT !.ibaCurrency = one] : one \in Sample(3) }
        \cup { [ZeroFixingIndicativePriceMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroFixingIndicativePriceMessage EXCEPT !.priceInGram = one] : one \in Sample(8) }
        \cup { [ZeroFixingIndicativePriceMessage EXCEPT !.numDecimalsPrice = one] : one \in Sample(1) }
        \cup { [ZeroFixingIndicativePriceMessage EXCEPT !.numDecimalsPriceInGram = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Snapshot Price Level Message: 26 bytes                           *)
(***************************************************************************)

MarketSnapshotPriceLevelMessage ==
    [ marketId           : Sample(4),
      side               : Sample(1),
      priceLevelPosition : Sample(1),
      price              : Sample(8),
      quantity           : Sample(4),
      orderCount         : Sample(2),
      impliedQuantity    : Sample(4),
      impliedOrderCount  : Sample(2) ]

EncodeMarketSnapshotPriceLevelMessage(message) ==
    message.marketId
        \o message.side
        \o message.priceLevelPosition
        \o message.price
        \o message.quantity
        \o message.orderCount
        \o message.impliedQuantity
        \o message.impliedOrderCount

DecodeMarketSnapshotPriceLevelMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET side == ReadBytes(marketId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLevelPosition == ReadBytes(side.rest, 1) IN IF ~priceLevelPosition.ok THEN Fail ELSE
    LET price == ReadBytes(priceLevelPosition.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET orderCount == ReadBytes(quantity.rest, 2) IN IF ~orderCount.ok THEN Fail ELSE
    LET impliedQuantity == ReadBytes(orderCount.rest, 4) IN IF ~impliedQuantity.ok THEN Fail ELSE
    LET impliedOrderCount == ReadBytes(impliedQuantity.rest, 2) IN IF ~impliedOrderCount.ok THEN Fail ELSE
    Ok([ marketId           |-> marketId.value,
         side               |-> side.value,
         priceLevelPosition |-> priceLevelPosition.value,
         price              |-> price.value,
         quantity           |-> quantity.value,
         orderCount         |-> orderCount.value,
         impliedQuantity    |-> impliedQuantity.value,
         impliedOrderCount  |-> impliedOrderCount.value ], impliedOrderCount.rest)

ZeroMarketSnapshotPriceLevelMessage ==
    [ marketId           |-> [i \in 1 .. 4 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLevelPosition |-> [i \in 1 .. 1 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      quantity           |-> [i \in 1 .. 4 |-> 0],
      orderCount         |-> [i \in 1 .. 2 |-> 0],
      impliedQuantity    |-> [i \in 1 .. 4 |-> 0],
      impliedOrderCount  |-> [i \in 1 .. 2 |-> 0] ]

(* Market Snapshot Price Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSnapshotPriceLevelMessage ==
    { ZeroMarketSnapshotPriceLevelMessage }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.priceLevelPosition = one] : one \in Sample(1) }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.orderCount = one] : one \in Sample(2) }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.impliedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroMarketSnapshotPriceLevelMessage EXCEPT !.impliedOrderCount = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Price Level Message: 34 bytes                                       *)
(***************************************************************************)

AddPriceLevelMessage ==
    [ marketId           : Sample(4),
      side               : Sample(1),
      priceLevelPosition : Sample(1),
      price              : Sample(8),
      quantity           : Sample(4),
      orderCount         : Sample(2),
      impliedQuantity    : Sample(4),
      impliedOrderCount  : Sample(2),
      timestamp          : Sample(8) ]

EncodeAddPriceLevelMessage(message) ==
    message.marketId
        \o message.side
        \o message.priceLevelPosition
        \o message.price
        \o message.quantity
        \o message.orderCount
        \o message.impliedQuantity
        \o message.impliedOrderCount
        \o message.timestamp

DecodeAddPriceLevelMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET side == ReadBytes(marketId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLevelPosition == ReadBytes(side.rest, 1) IN IF ~priceLevelPosition.ok THEN Fail ELSE
    LET price == ReadBytes(priceLevelPosition.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET orderCount == ReadBytes(quantity.rest, 2) IN IF ~orderCount.ok THEN Fail ELSE
    LET impliedQuantity == ReadBytes(orderCount.rest, 4) IN IF ~impliedQuantity.ok THEN Fail ELSE
    LET impliedOrderCount == ReadBytes(impliedQuantity.rest, 2) IN IF ~impliedOrderCount.ok THEN Fail ELSE
    LET timestamp == ReadBytes(impliedOrderCount.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    Ok([ marketId           |-> marketId.value,
         side               |-> side.value,
         priceLevelPosition |-> priceLevelPosition.value,
         price              |-> price.value,
         quantity           |-> quantity.value,
         orderCount         |-> orderCount.value,
         impliedQuantity    |-> impliedQuantity.value,
         impliedOrderCount  |-> impliedOrderCount.value,
         timestamp          |-> timestamp.value ], timestamp.rest)

ZeroAddPriceLevelMessage ==
    [ marketId           |-> [i \in 1 .. 4 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLevelPosition |-> [i \in 1 .. 1 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      quantity           |-> [i \in 1 .. 4 |-> 0],
      orderCount         |-> [i \in 1 .. 2 |-> 0],
      impliedQuantity    |-> [i \in 1 .. 4 |-> 0],
      impliedOrderCount  |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0] ]

(* Add Price Level Message at zero, then each field in turn at the values it is checked at *)
CheckedAddPriceLevelMessage ==
    { ZeroAddPriceLevelMessage }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.priceLevelPosition = one] : one \in Sample(1) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.orderCount = one] : one \in Sample(2) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.impliedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.impliedOrderCount = one] : one \in Sample(2) }
        \cup { [ZeroAddPriceLevelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Change Price Level Message: 34 bytes                                    *)
(***************************************************************************)

ChangePriceLevelMessage ==
    [ marketId           : Sample(4),
      side               : Sample(1),
      priceLevelPosition : Sample(1),
      price              : Sample(8),
      quantity           : Sample(4),
      orderCount         : Sample(2),
      impliedQuantity    : Sample(4),
      impliedOrderCount  : Sample(2),
      timestamp          : Sample(8) ]

EncodeChangePriceLevelMessage(message) ==
    message.marketId
        \o message.side
        \o message.priceLevelPosition
        \o message.price
        \o message.quantity
        \o message.orderCount
        \o message.impliedQuantity
        \o message.impliedOrderCount
        \o message.timestamp

DecodeChangePriceLevelMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET side == ReadBytes(marketId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLevelPosition == ReadBytes(side.rest, 1) IN IF ~priceLevelPosition.ok THEN Fail ELSE
    LET price == ReadBytes(priceLevelPosition.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET orderCount == ReadBytes(quantity.rest, 2) IN IF ~orderCount.ok THEN Fail ELSE
    LET impliedQuantity == ReadBytes(orderCount.rest, 4) IN IF ~impliedQuantity.ok THEN Fail ELSE
    LET impliedOrderCount == ReadBytes(impliedQuantity.rest, 2) IN IF ~impliedOrderCount.ok THEN Fail ELSE
    LET timestamp == ReadBytes(impliedOrderCount.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    Ok([ marketId           |-> marketId.value,
         side               |-> side.value,
         priceLevelPosition |-> priceLevelPosition.value,
         price              |-> price.value,
         quantity           |-> quantity.value,
         orderCount         |-> orderCount.value,
         impliedQuantity    |-> impliedQuantity.value,
         impliedOrderCount  |-> impliedOrderCount.value,
         timestamp          |-> timestamp.value ], timestamp.rest)

ZeroChangePriceLevelMessage ==
    [ marketId           |-> [i \in 1 .. 4 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLevelPosition |-> [i \in 1 .. 1 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      quantity           |-> [i \in 1 .. 4 |-> 0],
      orderCount         |-> [i \in 1 .. 2 |-> 0],
      impliedQuantity    |-> [i \in 1 .. 4 |-> 0],
      impliedOrderCount  |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0] ]

(* Change Price Level Message at zero, then each field in turn at the values it is checked at *)
CheckedChangePriceLevelMessage ==
    { ZeroChangePriceLevelMessage }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.priceLevelPosition = one] : one \in Sample(1) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.orderCount = one] : one \in Sample(2) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.impliedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.impliedOrderCount = one] : one \in Sample(2) }
        \cup { [ZeroChangePriceLevelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Delete Price Level Message: 14 bytes                                    *)
(***************************************************************************)

DeletePriceLevelMessage ==
    [ marketId           : Sample(4),
      side               : Sample(1),
      priceLevelPosition : Sample(1),
      timestamp          : Sample(8) ]

EncodeDeletePriceLevelMessage(message) ==
    message.marketId
        \o message.side
        \o message.priceLevelPosition
        \o message.timestamp

DecodeDeletePriceLevelMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET side == ReadBytes(marketId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLevelPosition == ReadBytes(side.rest, 1) IN IF ~priceLevelPosition.ok THEN Fail ELSE
    LET timestamp == ReadBytes(priceLevelPosition.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    Ok([ marketId           |-> marketId.value,
         side               |-> side.value,
         priceLevelPosition |-> priceLevelPosition.value,
         timestamp          |-> timestamp.value ], timestamp.rest)

ZeroDeletePriceLevelMessage ==
    [ marketId           |-> [i \in 1 .. 4 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0],
      priceLevelPosition |-> [i \in 1 .. 1 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0] ]

(* Delete Price Level Message at zero, then each field in turn at the values it is checked at *)
CheckedDeletePriceLevelMessage ==
    { ZeroDeletePriceLevelMessage }
        \cup { [ZeroDeletePriceLevelMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroDeletePriceLevelMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeletePriceLevelMessage EXCEPT !.priceLevelPosition = one] : one \in Sample(1) }
        \cup { [ZeroDeletePriceLevelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Rfq Message: 31 bytes                                                   *)
(***************************************************************************)

RfqMessage ==
    [ marketId           : Sample(4),
      messageTimestamp   : Sample(8),
      rfqSystemId        : Sample(8),
      marketTypeId       : Sample(2),
      underlyingMarketId : Sample(4),
      quantity           : Sample(4),
      side               : Sample(1) ]

EncodeRfqMessage(message) ==
    message.marketId
        \o message.messageTimestamp
        \o message.rfqSystemId
        \o message.marketTypeId
        \o message.underlyingMarketId
        \o message.quantity
        \o message.side

DecodeRfqMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 4) IN IF ~marketId.ok THEN Fail ELSE
    LET messageTimestamp == ReadBytes(marketId.rest, 8) IN IF ~messageTimestamp.ok THEN Fail ELSE
    LET rfqSystemId == ReadBytes(messageTimestamp.rest, 8) IN IF ~rfqSystemId.ok THEN Fail ELSE
    LET marketTypeId == ReadBytes(rfqSystemId.rest, 2) IN IF ~marketTypeId.ok THEN Fail ELSE
    LET underlyingMarketId == ReadBytes(marketTypeId.rest, 4) IN IF ~underlyingMarketId.ok THEN Fail ELSE
    LET quantity == ReadBytes(underlyingMarketId.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET side == ReadBytes(quantity.rest, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ marketId           |-> marketId.value,
         messageTimestamp   |-> messageTimestamp.value,
         rfqSystemId        |-> rfqSystemId.value,
         marketTypeId       |-> marketTypeId.value,
         underlyingMarketId |-> underlyingMarketId.value,
         quantity           |-> quantity.value,
         side               |-> side.value ], side.rest)

ZeroRfqMessage ==
    [ marketId           |-> [i \in 1 .. 4 |-> 0],
      messageTimestamp   |-> [i \in 1 .. 8 |-> 0],
      rfqSystemId        |-> [i \in 1 .. 8 |-> 0],
      marketTypeId       |-> [i \in 1 .. 2 |-> 0],
      underlyingMarketId |-> [i \in 1 .. 4 |-> 0],
      quantity           |-> [i \in 1 .. 4 |-> 0],
      side               |-> [i \in 1 .. 1 |-> 0] ]

(* Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqMessage ==
    { ZeroRfqMessage }
        \cup { [ZeroRfqMessage EXCEPT !.marketId = one] : one \in Sample(4) }
        \cup { [ZeroRfqMessage EXCEPT !.messageTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRfqMessage EXCEPT !.rfqSystemId = one] : one \in Sample(8) }
        \cup { [ZeroRfqMessage EXCEPT !.marketTypeId = one] : one \in Sample(2) }
        \cup { [ZeroRfqMessage EXCEPT !.underlyingMarketId = one] : one \in Sample(4) }
        \cup { [ZeroRfqMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroRfqMessage EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

MarketSnapshotMessageCode == 67  \* "C"
TradeMessageCode == 71  \* "G"
SpotMarketTradeMessageCode == 89  \* "Y"
InvestigatedTradeMessageCode == 72  \* "H"
CancelledTradeMessageCode == 73  \* "I"
MarketStatisticsMessageCode == 74  \* "J"
MarketStateChangeMessageCode == 75  \* "K"
SystemTextMessageCode == 76  \* "L"
OpenInterestMessageCode == 77  \* "M"
OpenPriceMessageCode == 78  \* "N"
ClosePriceMessageCode == 99  \* "c"
SettlementPriceMessageCode == 79  \* "O"
IndexPricesMessageCode == 122  \* "z"
EndOfDayMarketSummaryMessageCode == 117  \* "u"
MarketEventMessageCode == 102  \* "f"
PreOpenPriceIndicatorMessageCode == 103  \* "g"
StripInfoMessageCode == 105  \* "i"
IntervalPriceLimitNotificationMessageCode == 86  \* "V"
NewFuturesStrategyDefinitionMessageCode == 57  \* "9"
NewExpiryMessageCode == 82  \* "R"
SpecialFieldMessageCode == 98  \* "b"
FragmentWrapperMessageCode == 90  \* "Z"
NewOptionsStrategyDefinitionMessageCode == 85  \* "U"
NewOptionsMarketDefinitionMessageCode == 108  \* "l"
OptionOpenInterestMessageCode == 118  \* "v"
OptionSettlementPriceMessageCode == 119  \* "w"
MarketSnapshotOrderMessageCode == 68  \* "D"
AddOrModifyOrderMessageCode == 69  \* "E"
DeleteOrderMessageCode == 70  \* "F"
MessageBundleMarkerCode == 84  \* "T"
FixingTransitionMessageCode == 51  \* "3"
FixingLockdownMessageCode == 52  \* "4"
FixingIndicativePriceMessageCode == 48  \* "0"
MarketSnapshotPriceLevelMessageCode == 109  \* "m"
AddPriceLevelMessageCode == 116  \* "t"
ChangePriceLevelMessageCode == 115  \* "s"
DeletePriceLevelMessageCode == 114  \* "r"
RfqMessageCode == 107  \* "k"

Payload ==
    [ tag : {MarketSnapshotMessageCode}, body : MarketSnapshotMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {SpotMarketTradeMessageCode}, body : SpotMarketTradeMessage ]
        \cup [ tag : {InvestigatedTradeMessageCode}, body : InvestigatedTradeMessage ]
        \cup [ tag : {CancelledTradeMessageCode}, body : CancelledTradeMessage ]
        \cup [ tag : {MarketStatisticsMessageCode}, body : MarketStatisticsMessage ]
        \cup [ tag : {MarketStateChangeMessageCode}, body : MarketStateChangeMessage ]
        \cup [ tag : {SystemTextMessageCode}, body : SystemTextMessage ]
        \cup [ tag : {OpenInterestMessageCode}, body : OpenInterestMessage ]
        \cup [ tag : {OpenPriceMessageCode}, body : OpenPriceMessage ]
        \cup [ tag : {ClosePriceMessageCode}, body : ClosePriceMessage ]
        \cup [ tag : {SettlementPriceMessageCode}, body : SettlementPriceMessage ]
        \cup [ tag : {IndexPricesMessageCode}, body : IndexPricesMessage ]
        \cup [ tag : {EndOfDayMarketSummaryMessageCode}, body : EndOfDayMarketSummaryMessage ]
        \cup [ tag : {MarketEventMessageCode}, body : MarketEventMessage ]
        \cup [ tag : {PreOpenPriceIndicatorMessageCode}, body : PreOpenPriceIndicatorMessage ]
        \cup [ tag : {StripInfoMessageCode}, body : StripInfoMessage ]
        \cup [ tag : {IntervalPriceLimitNotificationMessageCode}, body : IntervalPriceLimitNotificationMessage ]
        \cup [ tag : {NewFuturesStrategyDefinitionMessageCode}, body : NewFuturesStrategyDefinitionMessage ]
        \cup [ tag : {NewExpiryMessageCode}, body : NewExpiryMessage ]
        \cup [ tag : {SpecialFieldMessageCode}, body : SpecialFieldMessage ]
        \cup [ tag : {FragmentWrapperMessageCode}, body : FragmentWrapperMessage ]
        \cup [ tag : {NewOptionsStrategyDefinitionMessageCode}, body : NewOptionsStrategyDefinitionMessage ]
        \cup [ tag : {NewOptionsMarketDefinitionMessageCode}, body : NewOptionsMarketDefinitionMessage ]
        \cup [ tag : {OptionOpenInterestMessageCode}, body : OptionOpenInterestMessage ]
        \cup [ tag : {OptionSettlementPriceMessageCode}, body : OptionSettlementPriceMessage ]
        \cup [ tag : {MarketSnapshotOrderMessageCode}, body : MarketSnapshotOrderMessage ]
        \cup [ tag : {AddOrModifyOrderMessageCode}, body : AddOrModifyOrderMessage ]
        \cup [ tag : {DeleteOrderMessageCode}, body : DeleteOrderMessage ]
        \cup [ tag : {MessageBundleMarkerCode}, body : MessageBundleMarker ]
        \cup [ tag : {FixingTransitionMessageCode}, body : FixingTransitionMessage ]
        \cup [ tag : {FixingLockdownMessageCode}, body : FixingLockdownMessage ]
        \cup [ tag : {FixingIndicativePriceMessageCode}, body : FixingIndicativePriceMessage ]
        \cup [ tag : {MarketSnapshotPriceLevelMessageCode}, body : MarketSnapshotPriceLevelMessage ]
        \cup [ tag : {AddPriceLevelMessageCode}, body : AddPriceLevelMessage ]
        \cup [ tag : {ChangePriceLevelMessageCode}, body : ChangePriceLevelMessage ]
        \cup [ tag : {DeletePriceLevelMessageCode}, body : DeletePriceLevelMessage ]
        \cup [ tag : {RfqMessageCode}, body : RfqMessage ]

EncodePayload(message) ==
    CASE message.tag = MarketSnapshotMessageCode -> EncodeMarketSnapshotMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = SpotMarketTradeMessageCode -> EncodeSpotMarketTradeMessage(message.body)
      [] message.tag = InvestigatedTradeMessageCode -> EncodeInvestigatedTradeMessage(message.body)
      [] message.tag = CancelledTradeMessageCode -> EncodeCancelledTradeMessage(message.body)
      [] message.tag = MarketStatisticsMessageCode -> EncodeMarketStatisticsMessage(message.body)
      [] message.tag = MarketStateChangeMessageCode -> EncodeMarketStateChangeMessage(message.body)
      [] message.tag = SystemTextMessageCode -> EncodeSystemTextMessage(message.body)
      [] message.tag = OpenInterestMessageCode -> EncodeOpenInterestMessage(message.body)
      [] message.tag = OpenPriceMessageCode -> EncodeOpenPriceMessage(message.body)
      [] message.tag = ClosePriceMessageCode -> EncodeClosePriceMessage(message.body)
      [] message.tag = SettlementPriceMessageCode -> EncodeSettlementPriceMessage(message.body)
      [] message.tag = IndexPricesMessageCode -> EncodeIndexPricesMessage(message.body)
      [] message.tag = EndOfDayMarketSummaryMessageCode -> EncodeEndOfDayMarketSummaryMessage(message.body)
      [] message.tag = MarketEventMessageCode -> EncodeMarketEventMessage(message.body)
      [] message.tag = PreOpenPriceIndicatorMessageCode -> EncodePreOpenPriceIndicatorMessage(message.body)
      [] message.tag = StripInfoMessageCode -> EncodeStripInfoMessage(message.body)
      [] message.tag = IntervalPriceLimitNotificationMessageCode -> EncodeIntervalPriceLimitNotificationMessage(message.body)
      [] message.tag = NewFuturesStrategyDefinitionMessageCode -> EncodeNewFuturesStrategyDefinitionMessage(message.body)
      [] message.tag = NewExpiryMessageCode -> EncodeNewExpiryMessage(message.body)
      [] message.tag = SpecialFieldMessageCode -> EncodeSpecialFieldMessage(message.body)
      [] message.tag = FragmentWrapperMessageCode -> EncodeFragmentWrapperMessage(message.body)
      [] message.tag = NewOptionsStrategyDefinitionMessageCode -> EncodeNewOptionsStrategyDefinitionMessage(message.body)
      [] message.tag = NewOptionsMarketDefinitionMessageCode -> EncodeNewOptionsMarketDefinitionMessage(message.body)
      [] message.tag = OptionOpenInterestMessageCode -> EncodeOptionOpenInterestMessage(message.body)
      [] message.tag = OptionSettlementPriceMessageCode -> EncodeOptionSettlementPriceMessage(message.body)
      [] message.tag = MarketSnapshotOrderMessageCode -> EncodeMarketSnapshotOrderMessage(message.body)
      [] message.tag = AddOrModifyOrderMessageCode -> EncodeAddOrModifyOrderMessage(message.body)
      [] message.tag = DeleteOrderMessageCode -> EncodeDeleteOrderMessage(message.body)
      [] message.tag = MessageBundleMarkerCode -> EncodeMessageBundleMarker(message.body)
      [] message.tag = FixingTransitionMessageCode -> EncodeFixingTransitionMessage(message.body)
      [] message.tag = FixingLockdownMessageCode -> EncodeFixingLockdownMessage(message.body)
      [] message.tag = FixingIndicativePriceMessageCode -> EncodeFixingIndicativePriceMessage(message.body)
      [] message.tag = MarketSnapshotPriceLevelMessageCode -> EncodeMarketSnapshotPriceLevelMessage(message.body)
      [] message.tag = AddPriceLevelMessageCode -> EncodeAddPriceLevelMessage(message.body)
      [] message.tag = ChangePriceLevelMessageCode -> EncodeChangePriceLevelMessage(message.body)
      [] message.tag = DeletePriceLevelMessageCode -> EncodeDeletePriceLevelMessage(message.body)
      [] message.tag = RfqMessageCode -> EncodeRfqMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = MarketSnapshotMessageCode -> DecodeMarketSnapshotMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = SpotMarketTradeMessageCode -> DecodeSpotMarketTradeMessage(bytes)
              [] tag = InvestigatedTradeMessageCode -> DecodeInvestigatedTradeMessage(bytes)
              [] tag = CancelledTradeMessageCode -> DecodeCancelledTradeMessage(bytes)
              [] tag = MarketStatisticsMessageCode -> DecodeMarketStatisticsMessage(bytes)
              [] tag = MarketStateChangeMessageCode -> DecodeMarketStateChangeMessage(bytes)
              [] tag = SystemTextMessageCode -> DecodeSystemTextMessage(bytes)
              [] tag = OpenInterestMessageCode -> DecodeOpenInterestMessage(bytes)
              [] tag = OpenPriceMessageCode -> DecodeOpenPriceMessage(bytes)
              [] tag = ClosePriceMessageCode -> DecodeClosePriceMessage(bytes)
              [] tag = SettlementPriceMessageCode -> DecodeSettlementPriceMessage(bytes)
              [] tag = IndexPricesMessageCode -> DecodeIndexPricesMessage(bytes)
              [] tag = EndOfDayMarketSummaryMessageCode -> DecodeEndOfDayMarketSummaryMessage(bytes)
              [] tag = MarketEventMessageCode -> DecodeMarketEventMessage(bytes)
              [] tag = PreOpenPriceIndicatorMessageCode -> DecodePreOpenPriceIndicatorMessage(bytes)
              [] tag = StripInfoMessageCode -> DecodeStripInfoMessage(bytes)
              [] tag = IntervalPriceLimitNotificationMessageCode -> DecodeIntervalPriceLimitNotificationMessage(bytes)
              [] tag = NewFuturesStrategyDefinitionMessageCode -> DecodeNewFuturesStrategyDefinitionMessage(bytes)
              [] tag = NewExpiryMessageCode -> DecodeNewExpiryMessage(bytes)
              [] tag = SpecialFieldMessageCode -> DecodeSpecialFieldMessage(bytes)
              [] tag = FragmentWrapperMessageCode -> DecodeFragmentWrapperMessage(bytes)
              [] tag = NewOptionsStrategyDefinitionMessageCode -> DecodeNewOptionsStrategyDefinitionMessage(bytes)
              [] tag = NewOptionsMarketDefinitionMessageCode -> DecodeNewOptionsMarketDefinitionMessage(bytes)
              [] tag = OptionOpenInterestMessageCode -> DecodeOptionOpenInterestMessage(bytes)
              [] tag = OptionSettlementPriceMessageCode -> DecodeOptionSettlementPriceMessage(bytes)
              [] tag = MarketSnapshotOrderMessageCode -> DecodeMarketSnapshotOrderMessage(bytes)
              [] tag = AddOrModifyOrderMessageCode -> DecodeAddOrModifyOrderMessage(bytes)
              [] tag = DeleteOrderMessageCode -> DecodeDeleteOrderMessage(bytes)
              [] tag = MessageBundleMarkerCode -> DecodeMessageBundleMarker(bytes)
              [] tag = FixingTransitionMessageCode -> DecodeFixingTransitionMessage(bytes)
              [] tag = FixingLockdownMessageCode -> DecodeFixingLockdownMessage(bytes)
              [] tag = FixingIndicativePriceMessageCode -> DecodeFixingIndicativePriceMessage(bytes)
              [] tag = MarketSnapshotPriceLevelMessageCode -> DecodeMarketSnapshotPriceLevelMessage(bytes)
              [] tag = AddPriceLevelMessageCode -> DecodeAddPriceLevelMessage(bytes)
              [] tag = ChangePriceLevelMessageCode -> DecodeChangePriceLevelMessage(bytes)
              [] tag = DeletePriceLevelMessageCode -> DecodeDeletePriceLevelMessage(bytes)
              [] tag = RfqMessageCode -> DecodeRfqMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> MarketSnapshotMessageCode, body |-> ZeroMarketSnapshotMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> MarketSnapshotMessageCode, body |-> one] : one \in CheckedMarketSnapshotMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> SpotMarketTradeMessageCode, body |-> one] : one \in CheckedSpotMarketTradeMessage }
        \cup { [tag |-> InvestigatedTradeMessageCode, body |-> one] : one \in CheckedInvestigatedTradeMessage }
        \cup { [tag |-> CancelledTradeMessageCode, body |-> one] : one \in CheckedCancelledTradeMessage }
        \cup { [tag |-> MarketStatisticsMessageCode, body |-> one] : one \in CheckedMarketStatisticsMessage }
        \cup { [tag |-> MarketStateChangeMessageCode, body |-> one] : one \in CheckedMarketStateChangeMessage }
        \cup { [tag |-> SystemTextMessageCode, body |-> one] : one \in CheckedSystemTextMessage }
        \cup { [tag |-> OpenInterestMessageCode, body |-> one] : one \in CheckedOpenInterestMessage }
        \cup { [tag |-> OpenPriceMessageCode, body |-> one] : one \in CheckedOpenPriceMessage }
        \cup { [tag |-> ClosePriceMessageCode, body |-> one] : one \in CheckedClosePriceMessage }
        \cup { [tag |-> SettlementPriceMessageCode, body |-> one] : one \in CheckedSettlementPriceMessage }
        \cup { [tag |-> IndexPricesMessageCode, body |-> one] : one \in CheckedIndexPricesMessage }
        \cup { [tag |-> EndOfDayMarketSummaryMessageCode, body |-> one] : one \in CheckedEndOfDayMarketSummaryMessage }
        \cup { [tag |-> MarketEventMessageCode, body |-> one] : one \in CheckedMarketEventMessage }
        \cup { [tag |-> PreOpenPriceIndicatorMessageCode, body |-> one] : one \in CheckedPreOpenPriceIndicatorMessage }
        \cup { [tag |-> StripInfoMessageCode, body |-> one] : one \in CheckedStripInfoMessage }
        \cup { [tag |-> IntervalPriceLimitNotificationMessageCode, body |-> one] : one \in CheckedIntervalPriceLimitNotificationMessage }
        \cup { [tag |-> NewFuturesStrategyDefinitionMessageCode, body |-> one] : one \in CheckedNewFuturesStrategyDefinitionMessage }
        \cup { [tag |-> NewExpiryMessageCode, body |-> one] : one \in CheckedNewExpiryMessage }
        \cup { [tag |-> SpecialFieldMessageCode, body |-> one] : one \in CheckedSpecialFieldMessage }
        \cup { [tag |-> FragmentWrapperMessageCode, body |-> one] : one \in CheckedFragmentWrapperMessage }
        \cup { [tag |-> NewOptionsStrategyDefinitionMessageCode, body |-> one] : one \in CheckedNewOptionsStrategyDefinitionMessage }
        \cup { [tag |-> NewOptionsMarketDefinitionMessageCode, body |-> one] : one \in CheckedNewOptionsMarketDefinitionMessage }
        \cup { [tag |-> OptionOpenInterestMessageCode, body |-> one] : one \in CheckedOptionOpenInterestMessage }
        \cup { [tag |-> OptionSettlementPriceMessageCode, body |-> one] : one \in CheckedOptionSettlementPriceMessage }
        \cup { [tag |-> MarketSnapshotOrderMessageCode, body |-> one] : one \in CheckedMarketSnapshotOrderMessage }
        \cup { [tag |-> AddOrModifyOrderMessageCode, body |-> one] : one \in CheckedAddOrModifyOrderMessage }
        \cup { [tag |-> DeleteOrderMessageCode, body |-> one] : one \in CheckedDeleteOrderMessage }
        \cup { [tag |-> MessageBundleMarkerCode, body |-> one] : one \in CheckedMessageBundleMarker }
        \cup { [tag |-> FixingTransitionMessageCode, body |-> one] : one \in CheckedFixingTransitionMessage }
        \cup { [tag |-> FixingLockdownMessageCode, body |-> one] : one \in CheckedFixingLockdownMessage }
        \cup { [tag |-> FixingIndicativePriceMessageCode, body |-> one] : one \in CheckedFixingIndicativePriceMessage }
        \cup { [tag |-> MarketSnapshotPriceLevelMessageCode, body |-> one] : one \in CheckedMarketSnapshotPriceLevelMessage }
        \cup { [tag |-> AddPriceLevelMessageCode, body |-> one] : one \in CheckedAddPriceLevelMessage }
        \cup { [tag |-> ChangePriceLevelMessageCode, body |-> one] : one \in CheckedChangePriceLevelMessage }
        \cup { [tag |-> DeletePriceLevelMessageCode, body |-> one] : one \in CheckedDeletePriceLevelMessage }
        \cup { [tag |-> RfqMessageCode, body |-> one] : one \in CheckedRfqMessage }

(***************************************************************************)
(* Message, framed by Length                                               *)
(***************************************************************************)

Message ==
    [ payload   : Payload,
      extraData : SampleBytes ]

EncodeMessageBody(message) ==
    EncodePayload(message.payload)
        \o message.extraData

(* Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(message.payload.tag, 1) \o EncodeUIntBE(Len(body), 2) \o body

DecodeMessage(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET length == ReadUIntBE(messageType.rest, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
    IN
    LET payload == DecodePayload(messageType.value, framed) IN IF ~payload.ok THEN Fail ELSE
    LET extraData == Ok(payload.rest, << >>) IN IF ~extraData.ok THEN Fail ELSE
    IF extraData.rest # << >> THEN Fail ELSE
    Ok([ payload   |-> payload.value,
         extraData |-> extraData.value ], beyond)

ZeroMessage ==
    [ payload   |-> ZeroPayload,
      extraData |-> << >> ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.payload = one] : one \in CheckedPayload }
        \cup { [ZeroMessage EXCEPT !.extraData = one] : one \in SampleBytes }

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
    { [ZeroMessage EXCEPT !.payload = [tag |-> MarketSnapshotMessageCode, body |-> ZeroMarketSnapshotMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpotMarketTradeMessageCode, body |-> ZeroSpotMarketTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InvestigatedTradeMessageCode, body |-> ZeroInvestigatedTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CancelledTradeMessageCode, body |-> ZeroCancelledTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketStatisticsMessageCode, body |-> ZeroMarketStatisticsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketStateChangeMessageCode, body |-> ZeroMarketStateChangeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemTextMessageCode, body |-> ZeroSystemTextMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> ZeroOpenInterestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenPriceMessageCode, body |-> ZeroOpenPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ClosePriceMessageCode, body |-> ZeroClosePriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SettlementPriceMessageCode, body |-> ZeroSettlementPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IndexPricesMessageCode, body |-> ZeroIndexPricesMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfDayMarketSummaryMessageCode, body |-> ZeroEndOfDayMarketSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketEventMessageCode, body |-> ZeroMarketEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PreOpenPriceIndicatorMessageCode, body |-> ZeroPreOpenPriceIndicatorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StripInfoMessageCode, body |-> ZeroStripInfoMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IntervalPriceLimitNotificationMessageCode, body |-> ZeroIntervalPriceLimitNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewFuturesStrategyDefinitionMessageCode, body |-> ZeroNewFuturesStrategyDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewExpiryMessageCode, body |-> ZeroNewExpiryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpecialFieldMessageCode, body |-> ZeroSpecialFieldMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FragmentWrapperMessageCode, body |-> ZeroFragmentWrapperMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewOptionsStrategyDefinitionMessageCode, body |-> ZeroNewOptionsStrategyDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewOptionsMarketDefinitionMessageCode, body |-> ZeroNewOptionsMarketDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionOpenInterestMessageCode, body |-> ZeroOptionOpenInterestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionSettlementPriceMessageCode, body |-> ZeroOptionSettlementPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketSnapshotOrderMessageCode, body |-> ZeroMarketSnapshotOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrModifyOrderMessageCode, body |-> ZeroAddOrModifyOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderMessageCode, body |-> ZeroDeleteOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MessageBundleMarkerCode, body |-> ZeroMessageBundleMarker]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FixingTransitionMessageCode, body |-> ZeroFixingTransitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FixingLockdownMessageCode, body |-> ZeroFixingLockdownMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FixingIndicativePriceMessageCode, body |-> ZeroFixingIndicativePriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketSnapshotPriceLevelMessageCode, body |-> ZeroMarketSnapshotPriceLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddPriceLevelMessageCode, body |-> ZeroAddPriceLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ChangePriceLevelMessageCode, body |-> ZeroChangePriceLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeletePriceLevelMessageCode, body |-> ZeroDeletePriceLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqMessageCode, body |-> ZeroRfqMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session      : Sample(2),
      sequence     : Sample(4),
      sentDateTime : Sample(8),
      message      : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.session
        \o message.sequence
        \o EncodeUIntBE(Len(message.message), 2)
        \o message.sentDateTime
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 2) IN IF ~session.ok THEN Fail ELSE
    LET sequence == ReadBytes(session.rest, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET numberOfMsgs == ReadUIntBE(sequence.rest, 2) IN IF ~numberOfMsgs.ok THEN Fail ELSE
    LET sentDateTime == ReadBytes(numberOfMsgs.rest, 8) IN IF ~sentDateTime.ok THEN Fail ELSE
    LET message == ReadMessageList(sentDateTime.rest, numberOfMsgs.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session      |-> session.value,
         sequence     |-> sequence.value,
         sentDateTime |-> sentDateTime.value,
         message      |-> message.value ], message.rest)

ZeroPacket ==
    [ session      |-> [i \in 1 .. 2 |-> 0],
      sequence     |-> [i \in 1 .. 4 |-> 0],
      sentDateTime |-> [i \in 1 .. 8 |-> 0],
      message      |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.sequence = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sentDateTime = one] : one \in Sample(8) }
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

(* Every Market Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSnapshotMessage ==
    \A message \in CheckedMarketSnapshotMessage :
        LET read == DecodeMarketSnapshotMessage(EncodeMarketSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMessage ==
    \A message \in CheckedTradeMessage :
        LET read == DecodeTradeMessage(EncodeTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Spot Market Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpotMarketTradeMessage ==
    \A message \in CheckedSpotMarketTradeMessage :
        LET read == DecodeSpotMarketTradeMessage(EncodeSpotMarketTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Investigated Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInvestigatedTradeMessage ==
    \A message \in CheckedInvestigatedTradeMessage :
        LET read == DecodeInvestigatedTradeMessage(EncodeInvestigatedTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancelled Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelledTradeMessage ==
    \A message \in CheckedCancelledTradeMessage :
        LET read == DecodeCancelledTradeMessage(EncodeCancelledTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Statistics Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStatisticsMessage ==
    \A message \in CheckedMarketStatisticsMessage :
        LET read == DecodeMarketStatisticsMessage(EncodeMarketStatisticsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market State Change Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStateChangeMessage ==
    \A message \in CheckedMarketStateChangeMessage :
        LET read == DecodeMarketStateChangeMessage(EncodeMarketStateChangeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Text Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemTextMessage ==
    \A message \in CheckedSystemTextMessage :
        LET read == DecodeSystemTextMessage(EncodeSystemTextMessage(message))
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

(* Every Open Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenPriceMessage ==
    \A message \in CheckedOpenPriceMessage :
        LET read == DecodeOpenPriceMessage(EncodeOpenPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Close Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClosePriceMessage ==
    \A message \in CheckedClosePriceMessage :
        LET read == DecodeClosePriceMessage(EncodeClosePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementPriceMessage ==
    \A message \in CheckedSettlementPriceMessage :
        LET read == DecodeSettlementPriceMessage(EncodeSettlementPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Index Prices Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndexPricesMessage ==
    \A message \in CheckedIndexPricesMessage :
        LET read == DecodeIndexPricesMessage(EncodeIndexPricesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Day Market Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfDayMarketSummaryMessage ==
    \A message \in CheckedEndOfDayMarketSummaryMessage :
        LET read == DecodeEndOfDayMarketSummaryMessage(EncodeEndOfDayMarketSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketEventMessage ==
    \A message \in CheckedMarketEventMessage :
        LET read == DecodeMarketEventMessage(EncodeMarketEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Pre Open Price Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPreOpenPriceIndicatorMessage ==
    \A message \in CheckedPreOpenPriceIndicatorMessage :
        LET read == DecodePreOpenPriceIndicatorMessage(EncodePreOpenPriceIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strip Info Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStripInfoMessage ==
    \A message \in CheckedStripInfoMessage :
        LET read == DecodeStripInfoMessage(EncodeStripInfoMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Interval Price Limit Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIntervalPriceLimitNotificationMessage ==
    \A message \in CheckedIntervalPriceLimitNotificationMessage :
        LET read == DecodeIntervalPriceLimitNotificationMessage(EncodeIntervalPriceLimitNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripLegDefinition ==
    \A message \in CheckedLegDefinition :
        LET read == DecodeLegDefinition(EncodeLegDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Extra Leg Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripExtraLegDefinition ==
    \A message \in CheckedExtraLegDefinition :
        LET read == DecodeExtraLegDefinition(EncodeExtraLegDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Futures Strategy Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewFuturesStrategyDefinitionMessage ==
    \A message \in CheckedNewFuturesStrategyDefinitionMessage :
        LET read == DecodeNewFuturesStrategyDefinitionMessage(EncodeNewFuturesStrategyDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Expiry Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewExpiryMessage ==
    \A message \in CheckedNewExpiryMessage :
        LET read == DecodeNewExpiryMessage(EncodeNewExpiryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Alt Price decodes back to what was encoded, and leaves nothing over *)
RoundTripAltPrice ==
    \A message \in CheckedAltPrice :
        LET read == DecodeAltPrice(EncodeAltPrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Alt High Price decodes back to what was encoded, and leaves nothing over *)
RoundTripAltHighPrice ==
    \A message \in CheckedAltHighPrice :
        LET read == DecodeAltHighPrice(EncodeAltHighPrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Alt Low Price decodes back to what was encoded, and leaves nothing over *)
RoundTripAltLowPrice ==
    \A message \in CheckedAltLowPrice :
        LET read == DecodeAltLowPrice(EncodeAltLowPrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Alt Vwap decodes back to what was encoded, and leaves nothing over *)
RoundTripAltVwap ==
    \A message \in CheckedAltVwap :
        LET read == DecodeAltVwap(EncodeAltVwap(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Alt Last Trade Price decodes back to what was encoded, and leaves nothing over *)
RoundTripAltLastTradePrice ==
    \A message \in CheckedAltLastTradePrice :
        LET read == DecodeAltLastTradePrice(EncodeAltLastTradePrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aon decodes back to what was encoded, and leaves nothing over *)
RoundTripAon ==
    \A message \in CheckedAon :
        LET read == DecodeAon(EncodeAon(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Accrued Distribution decodes back to what was encoded, and leaves nothing over *)
RoundTripAccruedDistribution ==
    \A message \in CheckedAccruedDistribution :
        LET read == DecodeAccruedDistribution(EncodeAccruedDistribution(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Accrued Funding decodes back to what was encoded, and leaves nothing over *)
RoundTripAccruedFunding ==
    \A message \in CheckedAccruedFunding :
        LET read == DecodeAccruedFunding(EncodeAccruedFunding(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Annualization Factor decodes back to what was encoded, and leaves nothing over *)
RoundTripAnnualizationFactor ==
    \A message \in CheckedAnnualizationFactor :
        LET read == DecodeAnnualizationFactor(EncodeAnnualizationFactor(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trf Days To Maturity decodes back to what was encoded, and leaves nothing over *)
RoundTripTrfDaysToMaturity ==
    \A message \in CheckedTrfDaysToMaturity :
        LET read == DecodeTrfDaysToMaturity(EncodeTrfDaysToMaturity(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Seconds To End Tpl Hold decodes back to what was encoded, and leaves nothing over *)
RoundTripSecondsToEndTplHold ==
    \A message \in CheckedSecondsToEndTplHold :
        LET read == DecodeSecondsToEndTplHold(EncodeSecondsToEndTplHold(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Special Field decodes back to what was encoded, and leaves nothing over *)
RoundTripSpecialField ==
    \A message \in CheckedSpecialField :
        LET read == DecodeSpecialField(EncodeSpecialField(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Special Field Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSpecialFieldMessage ==
    \A message \in CheckedSpecialFieldMessage :
        LET read == DecodeSpecialFieldMessage(EncodeSpecialFieldMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fragment Wrapper Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFragmentWrapperMessage ==
    \A message \in CheckedFragmentWrapperMessage :
        LET read == DecodeFragmentWrapperMessage(EncodeFragmentWrapperMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Leg Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyLegDefinition ==
    \A message \in CheckedStrategyLegDefinition :
        LET read == DecodeStrategyLegDefinition(EncodeStrategyLegDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Hedge Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripHedgeDefinition ==
    \A message \in CheckedHedgeDefinition :
        LET read == DecodeHedgeDefinition(EncodeHedgeDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Extra Strategy Leg Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripExtraStrategyLegDefinition ==
    \A message \in CheckedExtraStrategyLegDefinition :
        LET read == DecodeExtraStrategyLegDefinition(EncodeExtraStrategyLegDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Options Strategy Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOptionsStrategyDefinitionMessage ==
    \A message \in CheckedNewOptionsStrategyDefinitionMessage :
        LET read == DecodeNewOptionsStrategyDefinitionMessage(EncodeNewOptionsStrategyDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Options Market Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOptionsMarketDefinitionMessage ==
    \A message \in CheckedNewOptionsMarketDefinitionMessage :
        LET read == DecodeNewOptionsMarketDefinitionMessage(EncodeNewOptionsMarketDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Open Interest Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionOpenInterestMessage ==
    \A message \in CheckedOptionOpenInterestMessage :
        LET read == DecodeOptionOpenInterestMessage(EncodeOptionOpenInterestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Settlement Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSettlementPriceMessage ==
    \A message \in CheckedOptionSettlementPriceMessage :
        LET read == DecodeOptionSettlementPriceMessage(EncodeOptionSettlementPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Snapshot Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSnapshotOrderMessage ==
    \A message \in CheckedMarketSnapshotOrderMessage :
        LET read == DecodeMarketSnapshotOrderMessage(EncodeMarketSnapshotOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Or Modify Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrModifyOrderMessage ==
    \A message \in CheckedAddOrModifyOrderMessage :
        LET read == DecodeAddOrModifyOrderMessage(EncodeAddOrModifyOrderMessage(message))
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

(* Every Message Bundle Marker decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageBundleMarker ==
    \A message \in CheckedMessageBundleMarker :
        LET read == DecodeMessageBundleMarker(EncodeMessageBundleMarker(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fixing Transition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFixingTransitionMessage ==
    \A message \in CheckedFixingTransitionMessage :
        LET read == DecodeFixingTransitionMessage(EncodeFixingTransitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fixing Lockdown Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFixingLockdownMessage ==
    \A message \in CheckedFixingLockdownMessage :
        LET read == DecodeFixingLockdownMessage(EncodeFixingLockdownMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fixing Indicative Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFixingIndicativePriceMessage ==
    \A message \in CheckedFixingIndicativePriceMessage :
        LET read == DecodeFixingIndicativePriceMessage(EncodeFixingIndicativePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Snapshot Price Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSnapshotPriceLevelMessage ==
    \A message \in CheckedMarketSnapshotPriceLevelMessage :
        LET read == DecodeMarketSnapshotPriceLevelMessage(EncodeMarketSnapshotPriceLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Price Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddPriceLevelMessage ==
    \A message \in CheckedAddPriceLevelMessage :
        LET read == DecodeAddPriceLevelMessage(EncodeAddPriceLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Change Price Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChangePriceLevelMessage ==
    \A message \in CheckedChangePriceLevelMessage :
        LET read == DecodeChangePriceLevelMessage(EncodeChangePriceLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Price Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeletePriceLevelMessage ==
    \A message \in CheckedDeletePriceLevelMessage :
        LET read == DecodeDeletePriceLevelMessage(EncodeDeletePriceLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqMessage ==
    \A message \in CheckedRfqMessage :
        LET read == DecodeRfqMessage(EncodeRfqMessage(message))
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

(* A Variable Field is selected by the Special Field Id it is written under *)
SelectsVariableField ==
    \A message \in CheckedVariableField :
        LET sent == EncodeVariableField(message)
            read == DecodeVariableField(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 2, 3)) = Len(bytes) - 3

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

(* Market Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSnapshotMessage ==
    << [ value |-> [ marketId                              |-> Placed(1, 4),
                     marketType                            |-> Placed(5, 2),
                     tradingStatus                         |-> Placed(7, 1),
                     volume                                |-> Placed(8, 4),
                     blockVolume                           |-> Placed(12, 4),
                     efsVolume                             |-> Placed(16, 4),
                     efpVolume                             |-> Placed(20, 4),
                     openInterest                          |-> Placed(24, 4),
                     openingPrice                          |-> Placed(28, 8),
                     settlementPriceWithDealPricePrecision |-> Placed(36, 8),
                     high                                  |-> Placed(44, 8),
                     low                                   |-> Placed(52, 8),
                     vwap                                  |-> Placed(60, 8),
                     numOfBookEntries                      |-> Placed(68, 4),
                     lastTradePrice                        |-> Placed(72, 8),
                     lastTradeQuantity                     |-> Placed(80, 4),
                     lastTradeDateTime                     |-> Placed(84, 8),
                     settlePriceDateTime                   |-> Placed(92, 8),
                     lastMessageSequenceId                 |-> Placed(100, 4),
                     reserved2                             |-> Placed(104, 2),
                     openInterestDate                      |-> Placed(106, 10),
                     isSettlePriceOfficial                 |-> Placed(116, 1),
                     settlementPrice                       |-> Placed(117, 8),
                     hasPreviousDaySettlementPrice         |-> Placed(125, 1),
                     previousDaySettlementPrice            |-> Placed(126, 8) ],
         sent  |-> Placed(1, 133) ] >>

(* Market Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSnapshotMessage ==
    \A at \in DOMAIN LaidMarketSnapshotMessage :
        LET laid == LaidMarketSnapshotMessage[at]
            read == DecodeMarketSnapshotMessage(laid.sent)
        IN  /\ EncodeMarketSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ marketId                              |-> Placed(1, 4),
                     tradeId                               |-> Placed(5, 8),
                     isSystemPricedLeg                     |-> Placed(13, 1),
                     price                                 |-> Placed(14, 8),
                     quantity                              |-> Placed(22, 4),
                     oldOffMarketTradeType                 |-> Placed(26, 1),
                     transactDateTime                      |-> Placed(27, 8),
                     systemPricedLegType                   |-> Placed(35, 1),
                     isImpliedSpreadAtMarketOpen           |-> Placed(36, 1),
                     isAdjustedTrade                       |-> Placed(37, 1),
                     aggressorSide                         |-> Placed(38, 1),
                     tradeFlags                            |-> Placed(39, 1),
                     offMarketTradeType                    |-> Placed(40, 3),
                     sequenceWithinMillis                  |-> Placed(43, 4),
                     requestTradingEngineReceivedTimestamp |-> Placed(47, 8) ],
         sent  |-> Placed(1, 54) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spot Market Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpotMarketTradeMessage ==
    << [ value |-> [ marketId              |-> Placed(1, 4),
                     tradeId               |-> Placed(5, 8),
                     price                 |-> Placed(13, 8),
                     quantity              |-> Placed(21, 4),
                     transactDateTime      |-> Placed(25, 8),
                     extraFlags            |-> Placed(33, 1),
                     deliveryBeginDateTime |-> Placed(34, 8),
                     deliveryEndDateTime   |-> Placed(42, 8),
                     isSystemPricedLeg     |-> Placed(50, 1) ],
         sent  |-> Placed(1, 50) ] >>

(* Spot Market Trade Message writes every byte where the model places it, and reads it from there *)
LayoutSpotMarketTradeMessage ==
    \A at \in DOMAIN LaidSpotMarketTradeMessage :
        LET laid == LaidSpotMarketTradeMessage[at]
            read == DecodeSpotMarketTradeMessage(laid.sent)
        IN  /\ EncodeSpotMarketTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Investigated Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInvestigatedTradeMessage ==
    << [ value |-> [ marketId              |-> Placed(1, 4),
                     tradeId               |-> Placed(5, 8),
                     price                 |-> Placed(13, 8),
                     quantity              |-> Placed(21, 4),
                     oldOffMarketTradeType |-> Placed(25, 1),
                     messageDateTime       |-> Placed(26, 8),
                     investigationStatus   |-> Placed(34, 1),
                     offMarketTradeType    |-> Placed(35, 3) ],
         sent  |-> Placed(1, 37) ] >>

(* Investigated Trade Message writes every byte where the model places it, and reads it from there *)
LayoutInvestigatedTradeMessage ==
    \A at \in DOMAIN LaidInvestigatedTradeMessage :
        LET laid == LaidInvestigatedTradeMessage[at]
            read == DecodeInvestigatedTradeMessage(laid.sent)
        IN  /\ EncodeInvestigatedTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancelled Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelledTradeMessage ==
    << [ value |-> [ marketId              |-> Placed(1, 4),
                     tradeId               |-> Placed(5, 8),
                     price                 |-> Placed(13, 8),
                     quantity              |-> Placed(21, 4),
                     oldOffMarketTradeType |-> Placed(25, 1),
                     messageDateTime       |-> Placed(26, 8),
                     offMarketTradeType    |-> Placed(34, 3) ],
         sent  |-> Placed(1, 36) ] >>

(* Cancelled Trade Message writes every byte where the model places it, and reads it from there *)
LayoutCancelledTradeMessage ==
    \A at \in DOMAIN LaidCancelledTradeMessage :
        LET laid == LaidCancelledTradeMessage[at]
            read == DecodeCancelledTradeMessage(laid.sent)
        IN  /\ EncodeCancelledTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Statistics Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStatisticsMessage ==
    << [ value |-> [ marketId        |-> Placed(1, 4),
                     volume          |-> Placed(5, 4),
                     blockVolume     |-> Placed(9, 4),
                     efsVolume       |-> Placed(13, 4),
                     efpVolume       |-> Placed(17, 4),
                     high            |-> Placed(21, 8),
                     low             |-> Placed(29, 8),
                     vwap            |-> Placed(37, 8),
                     messageDateTime |-> Placed(45, 8) ],
         sent  |-> Placed(1, 52) ] >>

(* Market Statistics Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStatisticsMessage ==
    \A at \in DOMAIN LaidMarketStatisticsMessage :
        LET laid == LaidMarketStatisticsMessage[at]
            read == DecodeMarketStatisticsMessage(laid.sent)
        IN  /\ EncodeMarketStatisticsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market State Change Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStateChangeMessage ==
    << [ value |-> [ marketId        |-> Placed(1, 4),
                     tradingStatus   |-> Placed(5, 1),
                     messageDateTime |-> Placed(6, 8) ],
         sent  |-> Placed(1, 13) ] >>

(* Market State Change Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStateChangeMessage ==
    \A at \in DOMAIN LaidMarketStateChangeMessage :
        LET laid == LaidMarketStateChangeMessage[at]
            read == DecodeMarketStateChangeMessage(laid.sent)
        IN  /\ EncodeMarketStateChangeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Text Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemTextMessage ==
    LET first ==
            [ textMessage         |-> Placed(1, 200),
              messageDateTime     |-> Placed(201, 8),
              textMessageExtraFld |-> Placed(209, 800) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1008) ],
       [ value |-> [first EXCEPT !.textMessage = Paged(1, 200), !.messageDateTime = Paged(201, 8), !.textMessageExtraFld = Paged(209, 800)],
         sent  |-> Paged(1, 1008) ] >>

(* System Text Message writes every byte where the model places it, and reads it from there *)
LayoutSystemTextMessage ==
    \A at \in DOMAIN LaidSystemTextMessage :
        LET laid == LaidSystemTextMessage[at]
            read == DecodeSystemTextMessage(laid.sent)
        IN  /\ EncodeSystemTextMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenInterestMessage ==
    << [ value |-> [ marketId           |-> Placed(1, 4),
                     openInterest       |-> Placed(5, 4),
                     openInterestChange |-> Placed(9, 4),
                     messageDateTime    |-> Placed(13, 8),
                     openInterestDate   |-> Placed(21, 10) ],
         sent  |-> Placed(1, 30) ] >>

(* Open Interest Message writes every byte where the model places it, and reads it from there *)
LayoutOpenInterestMessage ==
    \A at \in DOMAIN LaidOpenInterestMessage :
        LET laid == LaidOpenInterestMessage[at]
            read == DecodeOpenInterestMessage(laid.sent)
        IN  /\ EncodeOpenInterestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenPriceMessage ==
    << [ value |-> [ marketId        |-> Placed(1, 4),
                     openPrice       |-> Placed(5, 8),
                     messageDateTime |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Open Price Message writes every byte where the model places it, and reads it from there *)
LayoutOpenPriceMessage ==
    \A at \in DOMAIN LaidOpenPriceMessage :
        LET laid == LaidOpenPriceMessage[at]
            read == DecodeOpenPriceMessage(laid.sent)
        IN  /\ EncodeOpenPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Close Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClosePriceMessage ==
    << [ value |-> [ marketId        |-> Placed(1, 4),
                     closePrice      |-> Placed(5, 8),
                     messageDateTime |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Close Price Message writes every byte where the model places it, and reads it from there *)
LayoutClosePriceMessage ==
    \A at \in DOMAIN LaidClosePriceMessage :
        LET laid == LaidClosePriceMessage[at]
            read == DecodeClosePriceMessage(laid.sent)
        IN  /\ EncodeClosePriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementPriceMessage ==
    << [ value |-> [ marketId                              |-> Placed(1, 4),
                     settlementPriceWithDealPricePrecision |-> Placed(5, 8),
                     messageDateTime                       |-> Placed(13, 8),
                     isOfficial                            |-> Placed(21, 1),
                     valuationDateTime                     |-> Placed(22, 8),
                     settlementPrice                       |-> Placed(30, 8) ],
         sent  |-> Placed(1, 37) ] >>

(* Settlement Price Message writes every byte where the model places it, and reads it from there *)
LayoutSettlementPriceMessage ==
    \A at \in DOMAIN LaidSettlementPriceMessage :
        LET laid == LaidSettlementPriceMessage[at]
            read == DecodeSettlementPriceMessage(laid.sent)
        IN  /\ EncodeSettlementPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Index Prices Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndexPricesMessage ==
    << [ value |-> [ marketId                  |-> Placed(1, 4),
                     price                     |-> Placed(5, 8),
                     shortName                 |-> Placed(13, 30),
                     publishedDateTime         |-> Placed(43, 8),
                     valuationDateApplyingDate |-> Placed(51, 10),
                     endexStatus               |-> Placed(61, 1),
                     altMarketId               |-> Placed(62, 4),
                     indexPriceDenominator     |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Index Prices Message writes every byte where the model places it, and reads it from there *)
LayoutIndexPricesMessage ==
    \A at \in DOMAIN LaidIndexPricesMessage :
        LET laid == LaidIndexPricesMessage[at]
            read == DecodeIndexPricesMessage(laid.sent)
        IN  /\ EncodeIndexPricesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Day Market Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfDayMarketSummaryMessage ==
    << [ value |-> [ marketId                                      |-> Placed(1, 4),
                     endOfDayVolume                                |-> Placed(5, 4),
                     blockVolume                                   |-> Placed(9, 4),
                     efsVolume                                     |-> Placed(13, 4),
                     efpVolume                                     |-> Placed(17, 4),
                     openingPrice                                  |-> Placed(21, 8),
                     high                                          |-> Placed(29, 8),
                     low                                           |-> Placed(37, 8),
                     endOfDayVwap                                  |-> Placed(45, 8),
                     endOfDaySettlementPriceWithDealPricePrecision |-> Placed(53, 8),
                     openInterest                                  |-> Placed(61, 4),
                     messageDateTime                               |-> Placed(65, 8),
                     settlementPrice                               |-> Placed(73, 8) ],
         sent  |-> Placed(1, 80) ] >>

(* End Of Day Market Summary Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfDayMarketSummaryMessage ==
    \A at \in DOMAIN LaidEndOfDayMarketSummaryMessage :
        LET laid == LaidEndOfDayMarketSummaryMessage[at]
            read == DecodeEndOfDayMarketSummaryMessage(laid.sent)
        IN  /\ EncodeEndOfDayMarketSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketEventMessage ==
    << [ value |-> [ marketId        |-> Placed(1, 4),
                     eventType       |-> Placed(5, 1),
                     messageDateTime |-> Placed(6, 8) ],
         sent  |-> Placed(1, 13) ] >>

(* Market Event Message writes every byte where the model places it, and reads it from there *)
LayoutMarketEventMessage ==
    \A at \in DOMAIN LaidMarketEventMessage :
        LET laid == LaidMarketEventMessage[at]
            read == DecodeMarketEventMessage(laid.sent)
        IN  /\ EncodeMarketEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Pre Open Price Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPreOpenPriceIndicatorMessage ==
    << [ value |-> [ marketId         |-> Placed(1, 4),
                     preOpenPrice     |-> Placed(5, 8),
                     messageDateTime  |-> Placed(13, 8),
                     hasPreOpenVolume |-> Placed(21, 1),
                     preOpenVolume    |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Pre Open Price Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutPreOpenPriceIndicatorMessage ==
    \A at \in DOMAIN LaidPreOpenPriceIndicatorMessage :
        LET laid == LaidPreOpenPriceIndicatorMessage[at]
            read == DecodePreOpenPriceIndicatorMessage(laid.sent)
        IN  /\ EncodePreOpenPriceIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strip Info Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStripInfoMessage ==
    << [ value |-> [ oldStripId |-> Placed(1, 2),
                     stripType  |-> Placed(3, 20),
                     beginYear  |-> Placed(23, 2),
                     beginMonth |-> Placed(25, 2),
                     beginDay   |-> Placed(27, 2),
                     endYear    |-> Placed(29, 2),
                     endMonth   |-> Placed(31, 2),
                     endDay     |-> Placed(33, 2),
                     stripInfo  |-> Placed(35, 50),
                     stripId    |-> Placed(85, 4) ],
         sent  |-> Placed(1, 88) ] >>

(* Strip Info Message writes every byte where the model places it, and reads it from there *)
LayoutStripInfoMessage ==
    \A at \in DOMAIN LaidStripInfoMessage :
        LET laid == LaidStripInfoMessage[at]
            read == DecodeStripInfoMessage(laid.sent)
        IN  /\ EncodeStripInfoMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Interval Price Limit Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIntervalPriceLimitNotificationMessage ==
    << [ value |-> [ marketId             |-> Placed(1, 4),
                     iplTplHoldType       |-> Placed(5, 1),
                     notificationDateTime |-> Placed(6, 8),
                     isUp                 |-> Placed(14, 1),
                     iplTplHoldDuration   |-> Placed(15, 4),
                     iplTplUp             |-> Placed(19, 8),
                     iplTplDown           |-> Placed(27, 8),
                     iplTplType           |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Interval Price Limit Notification Message writes every byte where the model places it, and reads it from there *)
LayoutIntervalPriceLimitNotificationMessage ==
    \A at \in DOMAIN LaidIntervalPriceLimitNotificationMessage :
        LET laid == LaidIntervalPriceLimitNotificationMessage[at]
            read == DecodeIntervalPriceLimitNotificationMessage(laid.sent)
        IN  /\ EncodeIntervalPriceLimitNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidLegDefinition ==
    << [ value |-> [ legBodyLength            |-> Placed(1, 1),
                     legMarketId              |-> Placed(2, 4),
                     legRatioObsolete         |-> Placed(6, 2),
                     legSide                  |-> Placed(8, 1),
                     legStrategyCode          |-> Placed(9, 2),
                     legRatioQtyNumerator     |-> Placed(11, 4),
                     legRatioQtyDenominator   |-> Placed(15, 4),
                     legRatioPriceNumerator   |-> Placed(19, 4),
                     legRatioPriceDenominator |-> Placed(23, 4) ],
         sent  |-> Placed(1, 26) ] >>

(* Leg Definition writes every byte where the model places it, and reads it from there *)
LayoutLegDefinition ==
    \A at \in DOMAIN LaidLegDefinition :
        LET laid == LaidLegDefinition[at]
            read == DecodeLegDefinition(laid.sent)
        IN  /\ EncodeLegDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Extra Leg Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidExtraLegDefinition ==
    << [ value |-> [ legBodyLength            |-> Placed(1, 1),
                     legMarketId              |-> Placed(2, 4),
                     reserved2                |-> Placed(6, 2),
                     legSide                  |-> Placed(8, 1),
                     legStrategyCode          |-> Placed(9, 2),
                     legRatioQtyNumerator     |-> Placed(11, 4),
                     legRatioQtyDenominator   |-> Placed(15, 4),
                     legRatioPriceNumerator   |-> Placed(19, 4),
                     legRatioPriceDenominator |-> Placed(23, 4) ],
         sent  |-> Placed(1, 26) ] >>

(* Extra Leg Definition writes every byte where the model places it, and reads it from there *)
LayoutExtraLegDefinition ==
    \A at \in DOMAIN LaidExtraLegDefinition :
        LET laid == LaidExtraLegDefinition[at]
            read == DecodeExtraLegDefinition(laid.sent)
        IN  /\ EncodeExtraLegDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Futures Strategy Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewFuturesStrategyDefinitionMessage ==
    LET first ==
            [ marketId                           |-> Placed(1, 4),
              futuresContractSymbol              |-> Placed(5, 70),
              tradingStatus                      |-> Placed(75, 1),
              orderPriceDenominator              |-> Placed(76, 1),
              incrementPrice                     |-> Placed(77, 4),
              incrementQty                       |-> Placed(81, 4),
              minQty                             |-> Placed(85, 4),
              legDefinition                      |-> <<LaidLegDefinition[1].value, LaidLegDefinition[1].value>>,
              securitySubType                    |-> Placed(142, 2),
              isBlockOnly                        |-> Placed(144, 1),
              strategySymbol                     |-> Placed(145, 18),
              gtAllowed                          |-> Placed(163, 1),
              reserved4                          |-> Placed(164, 4),
              mifidRegulatedMarket               |-> Placed(168, 1),
              marketDesc                         |-> Placed(169, 120),
              maturityYear                       |-> Placed(289, 2),
              maturityMonth                      |-> Placed(291, 2),
              maturityDay                        |-> Placed(293, 2),
              dealPriceDenominator               |-> Placed(295, 1),
              unitQuantity                       |-> Placed(296, 4),
              numDecimalsOptionsPrice            |-> Placed(300, 1),
              allowOptions                       |-> Placed(301, 1),
              clearedAlias                       |-> Placed(302, 15),
              allowsImplied                      |-> Placed(317, 1),
              minPrice                           |-> Placed(318, 8),
              maxPrice                           |-> Placed(326, 8),
              productName                        |-> Placed(334, 62),
              hubAlias                           |-> Placed(396, 80),
              stripName                          |-> Placed(476, 39),
              isTradable                         |-> Placed(515, 1),
              settlePriceDenominator             |-> Placed(516, 1),
              micCode                            |-> Placed(517, 4),
              unitQtyDenominator                 |-> Placed(521, 1),
              hedgeOnly                          |-> Placed(522, 1),
              exchangeSilo                       |-> Placed(523, 1),
              offExchangeIncrementQtyDenominator |-> Placed(524, 1),
              offExchangeIncrementQty            |-> Placed(525, 4),
              offExchangeIncrementPrice          |-> Placed(529, 4),
              offExchangeIncrementOptionPrice    |-> Placed(533, 4),
              productId                          |-> Placed(537, 4),
              hubId                              |-> Placed(541, 4),
              stripId                            |-> Placed(545, 4),
              underlyingIsin                     |-> Placed(549, 12),
              testMarketIndicator                |-> Placed(561, 1),
              legDealSuppressed                  |-> Placed(562, 1),
              oldNumOfCycles                     |-> Placed(563, 2),
              marketTypeId                       |-> Placed(565, 2),
              overrideBlockMin                   |-> Placed(567, 1),
              extraLegDefinition                 |-> <<LaidExtraLegDefinition[1].value, LaidExtraLegDefinition[1].value>>,
              numOfCycles                        |-> Placed(621, 4),
              unitOfMeasure                      |-> Placed(625, 30),
              currency                           |-> Placed(655, 20) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 88) \o <<2>> \o LaidLegDefinition[1].sent \o LaidLegDefinition[1].sent \o Placed(142, 426) \o <<2>> \o LaidExtraLegDefinition[1].sent \o LaidExtraLegDefinition[1].sent \o Placed(621, 54) ],
       [ value |-> [first EXCEPT !.marketId = Paged(1, 4), !.futuresContractSymbol = Paged(5, 70), !.tradingStatus = Paged(75, 1), !.orderPriceDenominator = Paged(76, 1), !.incrementPrice = Paged(77, 4), !.incrementQty = Paged(81, 4), !.minQty = Paged(85, 4), !.securitySubType = Paged(142, 2), !.isBlockOnly = Paged(144, 1), !.strategySymbol = Paged(145, 18), !.gtAllowed = Paged(163, 1), !.reserved4 = Paged(164, 4), !.mifidRegulatedMarket = Paged(168, 1), !.marketDesc = Paged(169, 120), !.maturityYear = Paged(289, 2), !.maturityMonth = Paged(291, 2), !.maturityDay = Paged(293, 2), !.dealPriceDenominator = Paged(295, 1), !.unitQuantity = Paged(296, 4), !.numDecimalsOptionsPrice = Paged(300, 1), !.allowOptions = Paged(301, 1), !.clearedAlias = Paged(302, 15), !.allowsImplied = Paged(317, 1), !.minPrice = Paged(318, 8), !.maxPrice = Paged(326, 8), !.productName = Paged(334, 62), !.hubAlias = Paged(396, 80), !.stripName = Paged(476, 39), !.isTradable = Paged(515, 1), !.settlePriceDenominator = Paged(516, 1), !.micCode = Paged(517, 4), !.unitQtyDenominator = Paged(521, 1), !.hedgeOnly = Paged(522, 1), !.exchangeSilo = Paged(523, 1), !.offExchangeIncrementQtyDenominator = Paged(524, 1), !.offExchangeIncrementQty = Paged(525, 4), !.offExchangeIncrementPrice = Paged(529, 4), !.offExchangeIncrementOptionPrice = Paged(533, 4), !.productId = Paged(537, 4), !.hubId = Paged(541, 4), !.stripId = Paged(545, 4), !.underlyingIsin = Paged(549, 12), !.testMarketIndicator = Paged(561, 1), !.legDealSuppressed = Paged(562, 1), !.oldNumOfCycles = Paged(563, 2), !.marketTypeId = Paged(565, 2), !.overrideBlockMin = Paged(567, 1), !.numOfCycles = Paged(621, 4), !.unitOfMeasure = Paged(625, 30), !.currency = Paged(655, 20)],
         sent  |-> Paged(1, 88) \o <<2>> \o LaidLegDefinition[1].sent \o LaidLegDefinition[1].sent \o Paged(142, 426) \o <<2>> \o LaidExtraLegDefinition[1].sent \o LaidExtraLegDefinition[1].sent \o Paged(621, 54) ] >>

(* New Futures Strategy Definition Message writes every byte where the model places it, and reads it from there *)
LayoutNewFuturesStrategyDefinitionMessage ==
    \A at \in DOMAIN LaidNewFuturesStrategyDefinitionMessage :
        LET laid == LaidNewFuturesStrategyDefinitionMessage[at]
            read == DecodeNewFuturesStrategyDefinitionMessage(laid.sent)
        IN  /\ EncodeNewFuturesStrategyDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Expiry Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewExpiryMessage ==
    LET first ==
            [ marketId                           |-> Placed(1, 4),
              marketTypeId                       |-> Placed(5, 2),
              orderPriceDenominator              |-> Placed(7, 1),
              incrementPrice                     |-> Placed(8, 4),
              incrementQty                       |-> Placed(12, 4),
              lotSize                            |-> Placed(16, 4),
              marketDesc                         |-> Placed(20, 120),
              maturityYear                       |-> Placed(140, 2),
              maturityMonth                      |-> Placed(142, 2),
              maturityDay                        |-> Placed(144, 2),
              dealPriceDenominator               |-> Placed(146, 1),
              minQty                             |-> Placed(147, 4),
              unitQuantity                       |-> Placed(151, 4),
              currency                           |-> Placed(155, 20),
              clearedAlias                       |-> Placed(175, 15),
              minPrice                           |-> Placed(190, 8),
              maxPrice                           |-> Placed(198, 8),
              productId                          |-> Placed(206, 4),
              productName                        |-> Placed(210, 62),
              hubId                              |-> Placed(272, 4),
              hubAlias                           |-> Placed(276, 80),
              stripId                            |-> Placed(356, 4),
              stripName                          |-> Placed(360, 39),
              settlePriceDenominator             |-> Placed(399, 1),
              micCode                            |-> Placed(400, 4),
              unitQtyDenominator                 |-> Placed(404, 1),
              offExchangeIncrementQtyDenominator |-> Placed(405, 1),
              offExchangeIncrementQty            |-> Placed(406, 4),
              offExchangeIncrementPrice          |-> Placed(410, 4),
              offExchangeIncrementOptionPrice    |-> Placed(414, 4),
              contractSymbol                     |-> Placed(418, 35),
              underlyingIsin                     |-> Placed(453, 12),
              numDecimalsOptionsPrice            |-> Placed(465, 1),
              hedgeMarketId                      |-> Placed(466, 4),
              settlementType                     |-> Placed(470, 1),
              gtAllowed                          |-> Placed(471, 1),
              crossOrderSupported                |-> Placed(472, 1),
              unitOfMeasure                      |-> Placed(473, 30),
              mifidRegulatedMarket               |-> Placed(503, 1),
              screenLastTradeYear                |-> Placed(504, 2),
              screenLastTradeMonth               |-> Placed(506, 2),
              screenLastTradeDay                 |-> Placed(508, 2),
              oldNumOfCycles                     |-> Placed(510, 2),
              numOfCycles                        |-> Placed(512, 4) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 515) ],
       [ value |-> [first EXCEPT !.marketId = Paged(1, 4), !.marketTypeId = Paged(5, 2), !.orderPriceDenominator = Paged(7, 1), !.incrementPrice = Paged(8, 4), !.incrementQty = Paged(12, 4), !.lotSize = Paged(16, 4), !.marketDesc = Paged(20, 120), !.maturityYear = Paged(140, 2), !.maturityMonth = Paged(142, 2), !.maturityDay = Paged(144, 2), !.dealPriceDenominator = Paged(146, 1), !.minQty = Paged(147, 4), !.unitQuantity = Paged(151, 4), !.currency = Paged(155, 20), !.clearedAlias = Paged(175, 15), !.minPrice = Paged(190, 8), !.maxPrice = Paged(198, 8), !.productId = Paged(206, 4), !.productName = Paged(210, 62), !.hubId = Paged(272, 4), !.hubAlias = Paged(276, 80), !.stripId = Paged(356, 4), !.stripName = Paged(360, 39), !.settlePriceDenominator = Paged(399, 1), !.micCode = Paged(400, 4), !.unitQtyDenominator = Paged(404, 1), !.offExchangeIncrementQtyDenominator = Paged(405, 1), !.offExchangeIncrementQty = Paged(406, 4), !.offExchangeIncrementPrice = Paged(410, 4), !.offExchangeIncrementOptionPrice = Paged(414, 4), !.contractSymbol = Paged(418, 35), !.underlyingIsin = Paged(453, 12), !.numDecimalsOptionsPrice = Paged(465, 1), !.hedgeMarketId = Paged(466, 4), !.settlementType = Paged(470, 1), !.gtAllowed = Paged(471, 1), !.crossOrderSupported = Paged(472, 1), !.unitOfMeasure = Paged(473, 30), !.mifidRegulatedMarket = Paged(503, 1), !.screenLastTradeYear = Paged(504, 2), !.screenLastTradeMonth = Paged(506, 2), !.screenLastTradeDay = Paged(508, 2), !.oldNumOfCycles = Paged(510, 2), !.numOfCycles = Paged(512, 4)],
         sent  |-> Paged(1, 515) ] >>

(* New Expiry Message writes every byte where the model places it, and reads it from there *)
LayoutNewExpiryMessage ==
    \A at \in DOMAIN LaidNewExpiryMessage :
        LET laid == LaidNewExpiryMessage[at]
            read == DecodeNewExpiryMessage(laid.sent)
        IN  /\ EncodeNewExpiryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Alt Price laid out: what each field holds, and the bytes the model sends it as *)
LaidAltPrice ==
    << [ value |-> [ altPrice |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Alt Price writes every byte where the model places it, and reads it from there *)
LayoutAltPrice ==
    \A at \in DOMAIN LaidAltPrice :
        LET laid == LaidAltPrice[at]
            read == DecodeAltPrice(laid.sent)
        IN  /\ EncodeAltPrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Alt High Price laid out: what each field holds, and the bytes the model sends it as *)
LaidAltHighPrice ==
    << [ value |-> [ altHighPrice |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Alt High Price writes every byte where the model places it, and reads it from there *)
LayoutAltHighPrice ==
    \A at \in DOMAIN LaidAltHighPrice :
        LET laid == LaidAltHighPrice[at]
            read == DecodeAltHighPrice(laid.sent)
        IN  /\ EncodeAltHighPrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Alt Low Price laid out: what each field holds, and the bytes the model sends it as *)
LaidAltLowPrice ==
    << [ value |-> [ altLowPrice |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Alt Low Price writes every byte where the model places it, and reads it from there *)
LayoutAltLowPrice ==
    \A at \in DOMAIN LaidAltLowPrice :
        LET laid == LaidAltLowPrice[at]
            read == DecodeAltLowPrice(laid.sent)
        IN  /\ EncodeAltLowPrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Alt Vwap laid out: what each field holds, and the bytes the model sends it as *)
LaidAltVwap ==
    << [ value |-> [ altVwap |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Alt Vwap writes every byte where the model places it, and reads it from there *)
LayoutAltVwap ==
    \A at \in DOMAIN LaidAltVwap :
        LET laid == LaidAltVwap[at]
            read == DecodeAltVwap(laid.sent)
        IN  /\ EncodeAltVwap(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Alt Last Trade Price laid out: what each field holds, and the bytes the model sends it as *)
LaidAltLastTradePrice ==
    << [ value |-> [ altLastTradePrice |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Alt Last Trade Price writes every byte where the model places it, and reads it from there *)
LayoutAltLastTradePrice ==
    \A at \in DOMAIN LaidAltLastTradePrice :
        LET laid == LaidAltLastTradePrice[at]
            read == DecodeAltLastTradePrice(laid.sent)
        IN  /\ EncodeAltLastTradePrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aon laid out: what each field holds, and the bytes the model sends it as *)
LaidAon ==
    << [ value |-> [ aon |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Aon writes every byte where the model places it, and reads it from there *)
LayoutAon ==
    \A at \in DOMAIN LaidAon :
        LET laid == LaidAon[at]
            read == DecodeAon(laid.sent)
        IN  /\ EncodeAon(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Accrued Distribution laid out: what each field holds, and the bytes the model sends it as *)
LaidAccruedDistribution ==
    << [ value |-> [ accruedDistribution |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Accrued Distribution writes every byte where the model places it, and reads it from there *)
LayoutAccruedDistribution ==
    \A at \in DOMAIN LaidAccruedDistribution :
        LET laid == LaidAccruedDistribution[at]
            read == DecodeAccruedDistribution(laid.sent)
        IN  /\ EncodeAccruedDistribution(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Accrued Funding laid out: what each field holds, and the bytes the model sends it as *)
LaidAccruedFunding ==
    << [ value |-> [ accruedFunding |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Accrued Funding writes every byte where the model places it, and reads it from there *)
LayoutAccruedFunding ==
    \A at \in DOMAIN LaidAccruedFunding :
        LET laid == LaidAccruedFunding[at]
            read == DecodeAccruedFunding(laid.sent)
        IN  /\ EncodeAccruedFunding(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Annualization Factor laid out: what each field holds, and the bytes the model sends it as *)
LaidAnnualizationFactor ==
    << [ value |-> [ annualizationFactor |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Annualization Factor writes every byte where the model places it, and reads it from there *)
LayoutAnnualizationFactor ==
    \A at \in DOMAIN LaidAnnualizationFactor :
        LET laid == LaidAnnualizationFactor[at]
            read == DecodeAnnualizationFactor(laid.sent)
        IN  /\ EncodeAnnualizationFactor(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trf Days To Maturity laid out: what each field holds, and the bytes the model sends it as *)
LaidTrfDaysToMaturity ==
    << [ value |-> [ trfDaysToMaturity |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Trf Days To Maturity writes every byte where the model places it, and reads it from there *)
LayoutTrfDaysToMaturity ==
    \A at \in DOMAIN LaidTrfDaysToMaturity :
        LET laid == LaidTrfDaysToMaturity[at]
            read == DecodeTrfDaysToMaturity(laid.sent)
        IN  /\ EncodeTrfDaysToMaturity(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Seconds To End Tpl Hold laid out: what each field holds, and the bytes the model sends it as *)
LaidSecondsToEndTplHold ==
    << [ value |-> [ secondsToEndTplHold |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Seconds To End Tpl Hold writes every byte where the model places it, and reads it from there *)
LayoutSecondsToEndTplHold ==
    \A at \in DOMAIN LaidSecondsToEndTplHold :
        LET laid == LaidSecondsToEndTplHold[at]
            read == DecodeSecondsToEndTplHold(laid.sent)
        IN  /\ EncodeSecondsToEndTplHold(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Special Field laid out: what each field holds, and the bytes the model sends it as *)
LaidSpecialField ==
    LET first ==
            [ specialFieldLength |-> 515,
              variableField      |-> [tag |-> AltPriceCode, body |-> LaidAltPrice[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<1, 2, 3>> \o LaidAltPrice[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AltHighPriceCode, body |-> LaidAltHighPrice[1].value]],
         sent  |-> <<2, 2, 3>> \o LaidAltHighPrice[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AltLowPriceCode, body |-> LaidAltLowPrice[1].value]],
         sent  |-> <<3, 2, 3>> \o LaidAltLowPrice[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AltVwapCode, body |-> LaidAltVwap[1].value]],
         sent  |-> <<4, 2, 3>> \o LaidAltVwap[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AltLastTradePriceCode, body |-> LaidAltLastTradePrice[1].value]],
         sent  |-> <<5, 2, 3>> \o LaidAltLastTradePrice[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AonCode, body |-> LaidAon[1].value]],
         sent  |-> <<6, 2, 3>> \o LaidAon[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AccruedDistributionCode, body |-> LaidAccruedDistribution[1].value]],
         sent  |-> <<18, 2, 3>> \o LaidAccruedDistribution[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AccruedFundingCode, body |-> LaidAccruedFunding[1].value]],
         sent  |-> <<19, 2, 3>> \o LaidAccruedFunding[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> AnnualizationFactorCode, body |-> LaidAnnualizationFactor[1].value]],
         sent  |-> <<20, 2, 3>> \o LaidAnnualizationFactor[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> TrfDaysToMaturityCode, body |-> LaidTrfDaysToMaturity[1].value]],
         sent  |-> <<21, 2, 3>> \o LaidTrfDaysToMaturity[1].sent ],
       [ value |-> [first EXCEPT !.variableField = [tag |-> SecondsToEndTplHoldCode, body |-> LaidSecondsToEndTplHold[1].value]],
         sent  |-> <<22, 2, 3>> \o LaidSecondsToEndTplHold[1].sent ] >>

(* Special Field writes every byte where the model places it, and reads it from there *)
LayoutSpecialField ==
    \A at \in DOMAIN LaidSpecialField :
        LET laid == LaidSpecialField[at]
            read == DecodeSpecialField(laid.sent)
        IN  /\ EncodeSpecialField(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Special Field Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpecialFieldMessage ==
    << [ value |-> [ specialField |-> <<LaidSpecialField[1].value, LaidSpecialField[2].value>> ],
         sent  |-> <<2>> \o LaidSpecialField[1].sent \o LaidSpecialField[2].sent ] >>

(* Special Field Message writes every byte where the model places it, and reads it from there *)
LayoutSpecialFieldMessage ==
    \A at \in DOMAIN LaidSpecialFieldMessage :
        LET laid == LaidSpecialFieldMessage[at]
            read == DecodeSpecialFieldMessage(laid.sent)
        IN  /\ EncodeSpecialFieldMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fragment Wrapper Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFragmentWrapperMessage ==
    << [ value |-> [ totalLength    |-> Placed(1, 2),
                     fragmentOffset |-> Placed(3, 2),
                     fragmentBytes  |-> Placed(7, 3) ],
         sent  |-> Placed(1, 4) \o <<0, 3>> \o Placed(7, 3) ] >>

(* Fragment Wrapper Message writes every byte where the model places it, and reads it from there *)
LayoutFragmentWrapperMessage ==
    \A at \in DOMAIN LaidFragmentWrapperMessage :
        LET laid == LaidFragmentWrapperMessage[at]
            read == DecodeFragmentWrapperMessage(laid.sent)
        IN  /\ EncodeFragmentWrapperMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Leg Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyLegDefinition ==
    << [ value |-> [ legBodyLength            |-> Placed(1, 1),
                     legMarketId              |-> Placed(2, 4),
                     legUnderlyingMarketId    |-> Placed(6, 4),
                     legRatioObsolete         |-> Placed(10, 2),
                     legSide                  |-> Placed(12, 1),
                     legStrategyCode          |-> Placed(13, 2),
                     legRatioQtyNumerator     |-> Placed(15, 4),
                     legRatioQtyDenominator   |-> Placed(19, 4),
                     legRatioPriceNumerator   |-> Placed(23, 4),
                     legRatioPriceDenominator |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Strategy Leg Definition writes every byte where the model places it, and reads it from there *)
LayoutStrategyLegDefinition ==
    \A at \in DOMAIN LaidStrategyLegDefinition :
        LET laid == LaidStrategyLegDefinition[at]
            read == DecodeStrategyLegDefinition(laid.sent)
        IN  /\ EncodeStrategyLegDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Hedge Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidHedgeDefinition ==
    << [ value |-> [ hedgeBodyLength       |-> Placed(1, 1),
                     hedgeMarketId         |-> Placed(2, 4),
                     hedgeSecurityType     |-> Placed(6, 1),
                     hedgeSide             |-> Placed(7, 1),
                     hedgePrice            |-> Placed(8, 8),
                     hedgePriceDenominator |-> Placed(16, 1),
                     hedgeDeltaObsolete    |-> Placed(17, 2),
                     hedgeStrategyCode     |-> Placed(19, 2),
                     hedgeDelta            |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Hedge Definition writes every byte where the model places it, and reads it from there *)
LayoutHedgeDefinition ==
    \A at \in DOMAIN LaidHedgeDefinition :
        LET laid == LaidHedgeDefinition[at]
            read == DecodeHedgeDefinition(laid.sent)
        IN  /\ EncodeHedgeDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Extra Strategy Leg Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidExtraStrategyLegDefinition ==
    << [ value |-> [ legBodyLength            |-> Placed(1, 1),
                     legMarketId              |-> Placed(2, 4),
                     legUnderlyingMarketId    |-> Placed(6, 4),
                     reserved2                |-> Placed(10, 2),
                     legSide                  |-> Placed(12, 1),
                     legStrategyCode          |-> Placed(13, 2),
                     legRatioQtyNumerator     |-> Placed(15, 4),
                     legRatioQtyDenominator   |-> Placed(19, 4),
                     legRatioPriceNumerator   |-> Placed(23, 4),
                     legRatioPriceDenominator |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Extra Strategy Leg Definition writes every byte where the model places it, and reads it from there *)
LayoutExtraStrategyLegDefinition ==
    \A at \in DOMAIN LaidExtraStrategyLegDefinition :
        LET laid == LaidExtraStrategyLegDefinition[at]
            read == DecodeExtraStrategyLegDefinition(laid.sent)
        IN  /\ EncodeExtraStrategyLegDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Options Strategy Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOptionsStrategyDefinitionMessage ==
    LET first ==
            [ marketId                   |-> Placed(1, 4),
              underlyingMarketId         |-> Placed(5, 4),
              contractSymbol             |-> Placed(9, 35),
              tradingStatus              |-> Placed(44, 1),
              orderPriceDenominator      |-> Placed(45, 1),
              incrementPrice             |-> Placed(46, 4),
              incrementQty               |-> Placed(50, 4),
              minQty                     |-> Placed(54, 4),
              strategyLegDefinition      |-> <<LaidStrategyLegDefinition[1].value, LaidStrategyLegDefinition[1].value>>,
              hedgeDefinition            |-> <<LaidHedgeDefinition[1].value, LaidHedgeDefinition[1].value>>,
              securitySubType            |-> Placed(168, 2),
              isBlockOnly                |-> Placed(170, 1),
              strategySymbol             |-> Placed(171, 18),
              gtAllowed                  |-> Placed(189, 1),
              mifidRegulatedMarket       |-> Placed(190, 1),
              dealPriceDenominator       |-> Placed(191, 1),
              settlePriceDenominator     |-> Placed(192, 1),
              unitQtyDenominator         |-> Placed(193, 1),
              testMarketIndicator        |-> Placed(194, 1),
              contractSymbolExtra        |-> Placed(195, 35),
              legDealSuppressed          |-> Placed(230, 1),
              isTradable                 |-> Placed(231, 1),
              oldNumOfCycles             |-> Placed(232, 2),
              optionsExpirationYear      |-> Placed(234, 2),
              optionsExpirationMonth     |-> Placed(236, 2),
              optionsExpirationDay       |-> Placed(238, 2),
              marketTypeId               |-> Placed(240, 2),
              overrideBlockMin           |-> Placed(242, 1),
              extraStrategyLegDefinition |-> <<LaidExtraStrategyLegDefinition[1].value, LaidExtraStrategyLegDefinition[1].value>>,
              numOfCycles                |-> Placed(304, 4),
              minPrice                   |-> Placed(308, 8),
              maxPrice                   |-> Placed(316, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 57) \o <<2>> \o LaidStrategyLegDefinition[1].sent \o LaidStrategyLegDefinition[1].sent \o <<2>> \o LaidHedgeDefinition[1].sent \o LaidHedgeDefinition[1].sent \o Placed(168, 75) \o <<2>> \o LaidExtraStrategyLegDefinition[1].sent \o LaidExtraStrategyLegDefinition[1].sent \o Placed(304, 20) ],
       [ value |-> [first EXCEPT !.marketId = Paged(1, 4), !.underlyingMarketId = Paged(5, 4), !.contractSymbol = Paged(9, 35), !.tradingStatus = Paged(44, 1), !.orderPriceDenominator = Paged(45, 1), !.incrementPrice = Paged(46, 4), !.incrementQty = Paged(50, 4), !.minQty = Paged(54, 4), !.securitySubType = Paged(168, 2), !.isBlockOnly = Paged(170, 1), !.strategySymbol = Paged(171, 18), !.gtAllowed = Paged(189, 1), !.mifidRegulatedMarket = Paged(190, 1), !.dealPriceDenominator = Paged(191, 1), !.settlePriceDenominator = Paged(192, 1), !.unitQtyDenominator = Paged(193, 1), !.testMarketIndicator = Paged(194, 1), !.contractSymbolExtra = Paged(195, 35), !.legDealSuppressed = Paged(230, 1), !.isTradable = Paged(231, 1), !.oldNumOfCycles = Paged(232, 2), !.optionsExpirationYear = Paged(234, 2), !.optionsExpirationMonth = Paged(236, 2), !.optionsExpirationDay = Paged(238, 2), !.marketTypeId = Paged(240, 2), !.overrideBlockMin = Paged(242, 1), !.numOfCycles = Paged(304, 4), !.minPrice = Paged(308, 8), !.maxPrice = Paged(316, 8)],
         sent  |-> Paged(1, 57) \o <<2>> \o LaidStrategyLegDefinition[1].sent \o LaidStrategyLegDefinition[1].sent \o <<2>> \o LaidHedgeDefinition[1].sent \o LaidHedgeDefinition[1].sent \o Paged(168, 75) \o <<2>> \o LaidExtraStrategyLegDefinition[1].sent \o LaidExtraStrategyLegDefinition[1].sent \o Paged(304, 20) ] >>

(* New Options Strategy Definition Message writes every byte where the model places it, and reads it from there *)
LayoutNewOptionsStrategyDefinitionMessage ==
    \A at \in DOMAIN LaidNewOptionsStrategyDefinitionMessage :
        LET laid == LaidNewOptionsStrategyDefinitionMessage[at]
            read == DecodeNewOptionsStrategyDefinitionMessage(laid.sent)
        IN  /\ EncodeNewOptionsStrategyDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Options Market Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOptionsMarketDefinitionMessage ==
    LET first ==
            [ marketId                 |-> Placed(1, 4),
              underlyingMarketId       |-> Placed(5, 4),
              futuresContractSymbol    |-> Placed(9, 70),
              tradingStatus            |-> Placed(79, 1),
              orderPriceDenominator    |-> Placed(80, 1),
              incrementQty             |-> Placed(81, 4),
              lotSize                  |-> Placed(85, 4),
              marketDesc               |-> Placed(89, 120),
              optionType               |-> Placed(209, 1),
              strikePrice              |-> Placed(210, 8),
              dealPriceDenominator     |-> Placed(218, 1),
              minQty                   |-> Placed(219, 4),
              currency                 |-> Placed(223, 20),
              numDecimalsStrikePrice   |-> Placed(243, 1),
              minOptionsPrice          |-> Placed(244, 8),
              maxOptionsPrice          |-> Placed(252, 8),
              incrementPremiumPrice    |-> Placed(260, 4),
              optionsExpirationYear    |-> Placed(264, 2),
              optionsExpirationMonth   |-> Placed(266, 2),
              optionsExpirationDay     |-> Placed(268, 2),
              optionsStyle             |-> Placed(270, 1),
              optionsExpirationType    |-> Placed(271, 1),
              hedgeMarketId            |-> Placed(272, 4),
              settlePriceDenominator   |-> Placed(276, 1),
              unitQtyDenominator       |-> Placed(277, 1),
              tickValue                |-> Placed(278, 8),
              flexAllowed              |-> Placed(286, 1),
              settlementType           |-> Placed(287, 1),
              isBlockOnly              |-> Placed(288, 1),
              gtAllowed                |-> Placed(289, 1),
              crossOrderSupported      |-> Placed(290, 1),
              guaranteedCrossSupported |-> Placed(291, 1),
              unitOfMeasure            |-> Placed(292, 30),
              mifidRegulatedMarket     |-> Placed(322, 1),
              screenLastTradeYear      |-> Placed(323, 2),
              screenLastTradeMonth     |-> Placed(325, 2),
              screenLastTradeDay       |-> Placed(327, 2),
              isTradable               |-> Placed(329, 1),
              oldNumOfCycles           |-> Placed(330, 2),
              marketTypeId             |-> Placed(332, 2),
              numOfCycles              |-> Placed(334, 4) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 337) ],
       [ value |-> [first EXCEPT !.marketId = Paged(1, 4), !.underlyingMarketId = Paged(5, 4), !.futuresContractSymbol = Paged(9, 70), !.tradingStatus = Paged(79, 1), !.orderPriceDenominator = Paged(80, 1), !.incrementQty = Paged(81, 4), !.lotSize = Paged(85, 4), !.marketDesc = Paged(89, 120), !.optionType = Paged(209, 1), !.strikePrice = Paged(210, 8), !.dealPriceDenominator = Paged(218, 1), !.minQty = Paged(219, 4), !.currency = Paged(223, 20), !.numDecimalsStrikePrice = Paged(243, 1), !.minOptionsPrice = Paged(244, 8), !.maxOptionsPrice = Paged(252, 8), !.incrementPremiumPrice = Paged(260, 4), !.optionsExpirationYear = Paged(264, 2), !.optionsExpirationMonth = Paged(266, 2), !.optionsExpirationDay = Paged(268, 2), !.optionsStyle = Paged(270, 1), !.optionsExpirationType = Paged(271, 1), !.hedgeMarketId = Paged(272, 4), !.settlePriceDenominator = Paged(276, 1), !.unitQtyDenominator = Paged(277, 1), !.tickValue = Paged(278, 8), !.flexAllowed = Paged(286, 1), !.settlementType = Paged(287, 1), !.isBlockOnly = Paged(288, 1), !.gtAllowed = Paged(289, 1), !.crossOrderSupported = Paged(290, 1), !.guaranteedCrossSupported = Paged(291, 1), !.unitOfMeasure = Paged(292, 30), !.mifidRegulatedMarket = Paged(322, 1), !.screenLastTradeYear = Paged(323, 2), !.screenLastTradeMonth = Paged(325, 2), !.screenLastTradeDay = Paged(327, 2), !.isTradable = Paged(329, 1), !.oldNumOfCycles = Paged(330, 2), !.marketTypeId = Paged(332, 2), !.numOfCycles = Paged(334, 4)],
         sent  |-> Paged(1, 337) ] >>

(* New Options Market Definition Message writes every byte where the model places it, and reads it from there *)
LayoutNewOptionsMarketDefinitionMessage ==
    \A at \in DOMAIN LaidNewOptionsMarketDefinitionMessage :
        LET laid == LaidNewOptionsMarketDefinitionMessage[at]
            read == DecodeNewOptionsMarketDefinitionMessage(laid.sent)
        IN  /\ EncodeNewOptionsMarketDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Open Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionOpenInterestMessage ==
    << [ value |-> [ marketId         |-> Placed(1, 4),
                     openInterest     |-> Placed(5, 4),
                     messageDateTime  |-> Placed(9, 8),
                     openInterestDate |-> Placed(17, 10) ],
         sent  |-> Placed(1, 26) ] >>

(* Option Open Interest Message writes every byte where the model places it, and reads it from there *)
LayoutOptionOpenInterestMessage ==
    \A at \in DOMAIN LaidOptionOpenInterestMessage :
        LET laid == LaidOptionOpenInterestMessage[at]
            read == DecodeOptionOpenInterestMessage(laid.sent)
        IN  /\ EncodeOptionOpenInterestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Settlement Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSettlementPriceMessage ==
    << [ value |-> [ marketId                              |-> Placed(1, 4),
                     settlementPriceWithDealPricePrecision |-> Placed(5, 8),
                     messageDateTime                       |-> Placed(13, 8),
                     isOfficial                            |-> Placed(21, 1),
                     valuationDateTime                     |-> Placed(22, 8),
                     volatility                            |-> Placed(30, 8),
                     settlementPrice                       |-> Placed(38, 8),
                     delta                                 |-> Placed(46, 8) ],
         sent  |-> Placed(1, 53) ] >>

(* Option Settlement Price Message writes every byte where the model places it, and reads it from there *)
LayoutOptionSettlementPriceMessage ==
    \A at \in DOMAIN LaidOptionSettlementPriceMessage :
        LET laid == LaidOptionSettlementPriceMessage[at]
            read == DecodeOptionSettlementPriceMessage(laid.sent)
        IN  /\ EncodeOptionSettlementPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Snapshot Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSnapshotOrderMessage ==
    << [ value |-> [ marketId             |-> Placed(1, 4),
                     orderId              |-> Placed(5, 8),
                     orderSequenceId      |-> Placed(13, 2),
                     side                 |-> Placed(15, 1),
                     price                |-> Placed(16, 8),
                     quantity             |-> Placed(24, 4),
                     isImplied            |-> Placed(28, 1),
                     isRfq                |-> Placed(29, 1),
                     orderEntryDateTime   |-> Placed(30, 8),
                     sequenceWithinMillis |-> Placed(38, 4) ],
         sent  |-> Placed(1, 41) ] >>

(* Market Snapshot Order Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSnapshotOrderMessage ==
    \A at \in DOMAIN LaidMarketSnapshotOrderMessage :
        LET laid == LaidMarketSnapshotOrderMessage[at]
            read == DecodeMarketSnapshotOrderMessage(laid.sent)
        IN  /\ EncodeMarketSnapshotOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Or Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrModifyOrderMessage ==
    << [ value |-> [ marketId                              |-> Placed(1, 4),
                     orderId                               |-> Placed(5, 8),
                     orderSequenceId                       |-> Placed(13, 2),
                     side                                  |-> Placed(15, 1),
                     price                                 |-> Placed(16, 8),
                     quantity                              |-> Placed(24, 4),
                     isImplied                             |-> Placed(28, 1),
                     isRfq                                 |-> Placed(29, 1),
                     orderEntryDateTime                    |-> Placed(30, 8),
                     modifyFlags                           |-> Placed(38, 1),
                     sequenceWithinMillis                  |-> Placed(39, 4),
                     modificationTimestamp                 |-> Placed(43, 8),
                     requestTradingEngineReceivedTimestamp |-> Placed(51, 8) ],
         sent  |-> Placed(1, 58) ] >>

(* Add Or Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrModifyOrderMessage ==
    \A at \in DOMAIN LaidAddOrModifyOrderMessage :
        LET laid == LaidAddOrModifyOrderMessage[at]
            read == DecodeAddOrModifyOrderMessage(laid.sent)
        IN  /\ EncodeAddOrModifyOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderMessage ==
    << [ value |-> [ marketId                              |-> Placed(1, 4),
                     orderId                               |-> Placed(5, 8),
                     messageDateTime                       |-> Placed(13, 8),
                     sequenceWithinMillis                  |-> Placed(21, 4),
                     requestTradingEngineReceivedTimestamp |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderMessage ==
    \A at \in DOMAIN LaidDeleteOrderMessage :
        LET laid == LaidDeleteOrderMessage[at]
            read == DecodeDeleteOrderMessage(laid.sent)
        IN  /\ EncodeDeleteOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Bundle Marker laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageBundleMarker ==
    << [ value |-> [ startOrEnd         |-> Placed(1, 1),
                     tradeTransactionId |-> Placed(2, 8),
                     isTransactionEnd   |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Message Bundle Marker writes every byte where the model places it, and reads it from there *)
LayoutMessageBundleMarker ==
    \A at \in DOMAIN LaidMessageBundleMarker :
        LET laid == LaidMessageBundleMarker[at]
            read == DecodeMessageBundleMarker(laid.sent)
        IN  /\ EncodeMessageBundleMarker(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fixing Transition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFixingTransitionMessage ==
    << [ value |-> [ marketId              |-> Placed(1, 4),
                     fixingStatus          |-> Placed(5, 1),
                     auctionEndTime        |-> Placed(6, 8),
                     thresholdImbalanceQty |-> Placed(14, 4),
                     messageDateTime       |-> Placed(18, 8),
                     numDecimalsQuantity   |-> Placed(26, 1) ],
         sent  |-> Placed(1, 26) ] >>

(* Fixing Transition Message writes every byte where the model places it, and reads it from there *)
LayoutFixingTransitionMessage ==
    \A at \in DOMAIN LaidFixingTransitionMessage :
        LET laid == LaidFixingTransitionMessage[at]
            read == DecodeFixingTransitionMessage(laid.sent)
        IN  /\ EncodeFixingTransitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fixing Lockdown Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFixingLockdownMessage ==
    << [ value |-> [ marketId            |-> Placed(1, 4),
                     auctionDate         |-> Placed(5, 10),
                     messageDateTime     |-> Placed(15, 8),
                     description         |-> Placed(23, 20),
                     round               |-> Placed(43, 2),
                     aggBidQty           |-> Placed(45, 4),
                     aggOfferQty         |-> Placed(49, 4),
                     usdPrice            |-> Placed(53, 8),
                     isBalanced          |-> Placed(61, 1),
                     isFinal             |-> Placed(62, 1),
                     gbpPrice            |-> Placed(63, 8),
                     eurPrice            |-> Placed(71, 8),
                     numDecimalsQuantity |-> Placed(79, 1) ],
         sent  |-> Placed(1, 79) ] >>

(* Fixing Lockdown Message writes every byte where the model places it, and reads it from there *)
LayoutFixingLockdownMessage ==
    \A at \in DOMAIN LaidFixingLockdownMessage :
        LET laid == LaidFixingLockdownMessage[at]
            read == DecodeFixingLockdownMessage(laid.sent)
        IN  /\ EncodeFixingLockdownMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fixing Indicative Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFixingIndicativePriceMessage ==
    << [ value |-> [ marketId               |-> Placed(1, 4),
                     ibaCurrency            |-> Placed(5, 3),
                     price                  |-> Placed(8, 8),
                     priceInGram            |-> Placed(16, 8),
                     numDecimalsPrice       |-> Placed(24, 1),
                     numDecimalsPriceInGram |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Fixing Indicative Price Message writes every byte where the model places it, and reads it from there *)
LayoutFixingIndicativePriceMessage ==
    \A at \in DOMAIN LaidFixingIndicativePriceMessage :
        LET laid == LaidFixingIndicativePriceMessage[at]
            read == DecodeFixingIndicativePriceMessage(laid.sent)
        IN  /\ EncodeFixingIndicativePriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Snapshot Price Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSnapshotPriceLevelMessage ==
    << [ value |-> [ marketId           |-> Placed(1, 4),
                     side               |-> Placed(5, 1),
                     priceLevelPosition |-> Placed(6, 1),
                     price              |-> Placed(7, 8),
                     quantity           |-> Placed(15, 4),
                     orderCount         |-> Placed(19, 2),
                     impliedQuantity    |-> Placed(21, 4),
                     impliedOrderCount  |-> Placed(25, 2) ],
         sent  |-> Placed(1, 26) ] >>

(* Market Snapshot Price Level Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSnapshotPriceLevelMessage ==
    \A at \in DOMAIN LaidMarketSnapshotPriceLevelMessage :
        LET laid == LaidMarketSnapshotPriceLevelMessage[at]
            read == DecodeMarketSnapshotPriceLevelMessage(laid.sent)
        IN  /\ EncodeMarketSnapshotPriceLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Price Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddPriceLevelMessage ==
    << [ value |-> [ marketId           |-> Placed(1, 4),
                     side               |-> Placed(5, 1),
                     priceLevelPosition |-> Placed(6, 1),
                     price              |-> Placed(7, 8),
                     quantity           |-> Placed(15, 4),
                     orderCount         |-> Placed(19, 2),
                     impliedQuantity    |-> Placed(21, 4),
                     impliedOrderCount  |-> Placed(25, 2),
                     timestamp          |-> Placed(27, 8) ],
         sent  |-> Placed(1, 34) ] >>

(* Add Price Level Message writes every byte where the model places it, and reads it from there *)
LayoutAddPriceLevelMessage ==
    \A at \in DOMAIN LaidAddPriceLevelMessage :
        LET laid == LaidAddPriceLevelMessage[at]
            read == DecodeAddPriceLevelMessage(laid.sent)
        IN  /\ EncodeAddPriceLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Change Price Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidChangePriceLevelMessage ==
    << [ value |-> [ marketId           |-> Placed(1, 4),
                     side               |-> Placed(5, 1),
                     priceLevelPosition |-> Placed(6, 1),
                     price              |-> Placed(7, 8),
                     quantity           |-> Placed(15, 4),
                     orderCount         |-> Placed(19, 2),
                     impliedQuantity    |-> Placed(21, 4),
                     impliedOrderCount  |-> Placed(25, 2),
                     timestamp          |-> Placed(27, 8) ],
         sent  |-> Placed(1, 34) ] >>

(* Change Price Level Message writes every byte where the model places it, and reads it from there *)
LayoutChangePriceLevelMessage ==
    \A at \in DOMAIN LaidChangePriceLevelMessage :
        LET laid == LaidChangePriceLevelMessage[at]
            read == DecodeChangePriceLevelMessage(laid.sent)
        IN  /\ EncodeChangePriceLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Price Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeletePriceLevelMessage ==
    << [ value |-> [ marketId           |-> Placed(1, 4),
                     side               |-> Placed(5, 1),
                     priceLevelPosition |-> Placed(6, 1),
                     timestamp          |-> Placed(7, 8) ],
         sent  |-> Placed(1, 14) ] >>

(* Delete Price Level Message writes every byte where the model places it, and reads it from there *)
LayoutDeletePriceLevelMessage ==
    \A at \in DOMAIN LaidDeletePriceLevelMessage :
        LET laid == LaidDeletePriceLevelMessage[at]
            read == DecodeDeletePriceLevelMessage(laid.sent)
        IN  /\ EncodeDeletePriceLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqMessage ==
    << [ value |-> [ marketId           |-> Placed(1, 4),
                     messageTimestamp   |-> Placed(5, 8),
                     rfqSystemId        |-> Placed(13, 8),
                     marketTypeId       |-> Placed(21, 2),
                     underlyingMarketId |-> Placed(23, 4),
                     quantity           |-> Placed(27, 4),
                     side               |-> Placed(31, 1) ],
         sent  |-> Placed(1, 31) ] >>

(* Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutRfqMessage ==
    \A at \in DOMAIN LaidRfqMessage :
        LET laid == LaidRfqMessage[at]
            read == DecodeRfqMessage(laid.sent)
        IN  /\ EncodeRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ payload   |-> [tag |-> MarketSnapshotMessageCode, body |-> LaidMarketSnapshotMessage[1].value],
              extraData |-> Placed(137, 3) ]
    IN
    << [ value |-> first,
         sent  |-> <<67, 0, 136>> \o LaidMarketSnapshotMessage[1].sent \o Placed(137, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value], !.extraData = Placed(58, 3)],
         sent  |-> <<71, 0, 57>> \o LaidTradeMessage[1].sent \o Placed(58, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SpotMarketTradeMessageCode, body |-> LaidSpotMarketTradeMessage[1].value], !.extraData = Placed(54, 3)],
         sent  |-> <<89, 0, 53>> \o LaidSpotMarketTradeMessage[1].sent \o Placed(54, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> InvestigatedTradeMessageCode, body |-> LaidInvestigatedTradeMessage[1].value], !.extraData = Placed(41, 3)],
         sent  |-> <<72, 0, 40>> \o LaidInvestigatedTradeMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelledTradeMessageCode, body |-> LaidCancelledTradeMessage[1].value], !.extraData = Placed(40, 3)],
         sent  |-> <<73, 0, 39>> \o LaidCancelledTradeMessage[1].sent \o Placed(40, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketStatisticsMessageCode, body |-> LaidMarketStatisticsMessage[1].value], !.extraData = Placed(56, 3)],
         sent  |-> <<74, 0, 55>> \o LaidMarketStatisticsMessage[1].sent \o Placed(56, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketStateChangeMessageCode, body |-> LaidMarketStateChangeMessage[1].value], !.extraData = Placed(17, 3)],
         sent  |-> <<75, 0, 16>> \o LaidMarketStateChangeMessage[1].sent \o Placed(17, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SystemTextMessageCode, body |-> LaidSystemTextMessage[1].value], !.extraData = Placed(1012, 3)],
         sent  |-> <<76, 3, 243>> \o LaidSystemTextMessage[1].sent \o Placed(1012, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> LaidOpenInterestMessage[1].value], !.extraData = Placed(34, 3)],
         sent  |-> <<77, 0, 33>> \o LaidOpenInterestMessage[1].sent \o Placed(34, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OpenPriceMessageCode, body |-> LaidOpenPriceMessage[1].value], !.extraData = Placed(24, 3)],
         sent  |-> <<78, 0, 23>> \o LaidOpenPriceMessage[1].sent \o Placed(24, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ClosePriceMessageCode, body |-> LaidClosePriceMessage[1].value], !.extraData = Placed(24, 3)],
         sent  |-> <<99, 0, 23>> \o LaidClosePriceMessage[1].sent \o Placed(24, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SettlementPriceMessageCode, body |-> LaidSettlementPriceMessage[1].value], !.extraData = Placed(41, 3)],
         sent  |-> <<79, 0, 40>> \o LaidSettlementPriceMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IndexPricesMessageCode, body |-> LaidIndexPricesMessage[1].value], !.extraData = Placed(70, 3)],
         sent  |-> <<122, 0, 69>> \o LaidIndexPricesMessage[1].sent \o Placed(70, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> EndOfDayMarketSummaryMessageCode, body |-> LaidEndOfDayMarketSummaryMessage[1].value], !.extraData = Placed(84, 3)],
         sent  |-> <<117, 0, 83>> \o LaidEndOfDayMarketSummaryMessage[1].sent \o Placed(84, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketEventMessageCode, body |-> LaidMarketEventMessage[1].value], !.extraData = Placed(17, 3)],
         sent  |-> <<102, 0, 16>> \o LaidMarketEventMessage[1].sent \o Placed(17, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> PreOpenPriceIndicatorMessageCode, body |-> LaidPreOpenPriceIndicatorMessage[1].value], !.extraData = Placed(29, 3)],
         sent  |-> <<103, 0, 28>> \o LaidPreOpenPriceIndicatorMessage[1].sent \o Placed(29, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> StripInfoMessageCode, body |-> LaidStripInfoMessage[1].value], !.extraData = Placed(92, 3)],
         sent  |-> <<105, 0, 91>> \o LaidStripInfoMessage[1].sent \o Placed(92, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IntervalPriceLimitNotificationMessageCode, body |-> LaidIntervalPriceLimitNotificationMessage[1].value], !.extraData = Placed(39, 3)],
         sent  |-> <<86, 0, 38>> \o LaidIntervalPriceLimitNotificationMessage[1].sent \o Placed(39, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewFuturesStrategyDefinitionMessageCode, body |-> LaidNewFuturesStrategyDefinitionMessage[1].value], !.extraData = Placed(678, 3)],
         sent  |-> <<57, 2, 165>> \o LaidNewFuturesStrategyDefinitionMessage[1].sent \o Placed(678, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewExpiryMessageCode, body |-> LaidNewExpiryMessage[1].value], !.extraData = Placed(519, 3)],
         sent  |-> <<82, 2, 6>> \o LaidNewExpiryMessage[1].sent \o Placed(519, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SpecialFieldMessageCode, body |-> LaidSpecialFieldMessage[1].value], !.extraData = Placed(27, 3)],
         sent  |-> <<98, 0, 26>> \o LaidSpecialFieldMessage[1].sent \o Placed(27, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FragmentWrapperMessageCode, body |-> LaidFragmentWrapperMessage[1].value], !.extraData = Placed(13, 3)],
         sent  |-> <<90, 0, 12>> \o LaidFragmentWrapperMessage[1].sent \o Placed(13, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOptionsStrategyDefinitionMessageCode, body |-> LaidNewOptionsStrategyDefinitionMessage[1].value], !.extraData = Placed(327, 3)],
         sent  |-> <<85, 1, 70>> \o LaidNewOptionsStrategyDefinitionMessage[1].sent \o Placed(327, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewOptionsMarketDefinitionMessageCode, body |-> LaidNewOptionsMarketDefinitionMessage[1].value], !.extraData = Placed(341, 3)],
         sent  |-> <<108, 1, 84>> \o LaidNewOptionsMarketDefinitionMessage[1].sent \o Placed(341, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionOpenInterestMessageCode, body |-> LaidOptionOpenInterestMessage[1].value], !.extraData = Placed(30, 3)],
         sent  |-> <<118, 0, 29>> \o LaidOptionOpenInterestMessage[1].sent \o Placed(30, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OptionSettlementPriceMessageCode, body |-> LaidOptionSettlementPriceMessage[1].value], !.extraData = Placed(57, 3)],
         sent  |-> <<119, 0, 56>> \o LaidOptionSettlementPriceMessage[1].sent \o Placed(57, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketSnapshotOrderMessageCode, body |-> LaidMarketSnapshotOrderMessage[1].value], !.extraData = Placed(45, 3)],
         sent  |-> <<68, 0, 44>> \o LaidMarketSnapshotOrderMessage[1].sent \o Placed(45, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AddOrModifyOrderMessageCode, body |-> LaidAddOrModifyOrderMessage[1].value], !.extraData = Placed(62, 3)],
         sent  |-> <<69, 0, 61>> \o LaidAddOrModifyOrderMessage[1].sent \o Placed(62, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DeleteOrderMessageCode, body |-> LaidDeleteOrderMessage[1].value], !.extraData = Placed(36, 3)],
         sent  |-> <<70, 0, 35>> \o LaidDeleteOrderMessage[1].sent \o Placed(36, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MessageBundleMarkerCode, body |-> LaidMessageBundleMarker[1].value], !.extraData = Placed(14, 3)],
         sent  |-> <<84, 0, 13>> \o LaidMessageBundleMarker[1].sent \o Placed(14, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FixingTransitionMessageCode, body |-> LaidFixingTransitionMessage[1].value], !.extraData = Placed(30, 3)],
         sent  |-> <<51, 0, 29>> \o LaidFixingTransitionMessage[1].sent \o Placed(30, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FixingLockdownMessageCode, body |-> LaidFixingLockdownMessage[1].value], !.extraData = Placed(83, 3)],
         sent  |-> <<52, 0, 82>> \o LaidFixingLockdownMessage[1].sent \o Placed(83, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FixingIndicativePriceMessageCode, body |-> LaidFixingIndicativePriceMessage[1].value], !.extraData = Placed(29, 3)],
         sent  |-> <<48, 0, 28>> \o LaidFixingIndicativePriceMessage[1].sent \o Placed(29, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MarketSnapshotPriceLevelMessageCode, body |-> LaidMarketSnapshotPriceLevelMessage[1].value], !.extraData = Placed(30, 3)],
         sent  |-> <<109, 0, 29>> \o LaidMarketSnapshotPriceLevelMessage[1].sent \o Placed(30, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AddPriceLevelMessageCode, body |-> LaidAddPriceLevelMessage[1].value], !.extraData = Placed(38, 3)],
         sent  |-> <<116, 0, 37>> \o LaidAddPriceLevelMessage[1].sent \o Placed(38, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ChangePriceLevelMessageCode, body |-> LaidChangePriceLevelMessage[1].value], !.extraData = Placed(38, 3)],
         sent  |-> <<115, 0, 37>> \o LaidChangePriceLevelMessage[1].sent \o Placed(38, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DeletePriceLevelMessageCode, body |-> LaidDeletePriceLevelMessage[1].value], !.extraData = Placed(18, 3)],
         sent  |-> <<114, 0, 17>> \o LaidDeletePriceLevelMessage[1].sent \o Placed(18, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RfqMessageCode, body |-> LaidRfqMessage[1].value], !.extraData = Placed(35, 3)],
         sent  |-> <<107, 0, 34>> \o LaidRfqMessage[1].sent \o Placed(35, 3) ] >>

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
    << [ value |-> [ session      |-> Placed(1, 2),
                     sequence     |-> Placed(3, 4),
                     sentDateTime |-> Placed(9, 8),
                     message      |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 6) \o <<0, 2>> \o Placed(9, 8) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

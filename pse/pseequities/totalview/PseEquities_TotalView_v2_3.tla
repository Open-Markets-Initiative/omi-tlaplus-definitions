-------------------- MODULE PseEquities_TotalView_v2_3 ---------------------
(***************************************************************************)
(* Philippine Stock Exchange Pse Equities Itch Total View v2.3             *)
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
(*                                                                         *)
(* Note: a Message Count of 0 marks End Of Session and carries no Message. *)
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
(* Time Stamp Seconds Message: 4 bytes                                     *)
(***************************************************************************)

TimeStampSecondsMessage ==
    [ second : Sample(4) ]

EncodeTimeStampSecondsMessage(message) ==
    message.second

DecodeTimeStampSecondsMessage(bytes) ==
    LET second == ReadBytes(bytes, 4) IN IF ~second.ok THEN Fail ELSE
    Ok([ second |-> second.value ], second.rest)

ZeroTimeStampSecondsMessage ==
    [ second |-> [i \in 1 .. 4 |-> 0] ]

(* Time Stamp Seconds Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeStampSecondsMessage ==
    { ZeroTimeStampSecondsMessage }
        \cup { [ZeroTimeStampSecondsMessage EXCEPT !.second = one] : one \in Sample(4) }

(***************************************************************************)
(* System Event Message: 17 bytes                                          *)
(***************************************************************************)

SystemEventMessage ==
    [ timestamp : Sample(4),
      group     : Sample(8),
      eventCode : Sample(1),
      orderbook : Sample(4) ]

EncodeSystemEventMessage(message) ==
    message.timestamp
        \o message.group
        \o message.eventCode
        \o message.orderbook

DecodeSystemEventMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET group == ReadBytes(timestamp.rest, 8) IN IF ~group.ok THEN Fail ELSE
    LET eventCode == ReadBytes(group.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    LET orderbook == ReadBytes(eventCode.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    Ok([ timestamp |-> timestamp.value,
         group     |-> group.value,
         eventCode |-> eventCode.value,
         orderbook |-> orderbook.value ], orderbook.rest)

ZeroSystemEventMessage ==
    [ timestamp |-> [i \in 1 .. 4 |-> 0],
      group     |-> [i \in 1 .. 8 |-> 0],
      eventCode |-> [i \in 1 .. 1 |-> 0],
      orderbook |-> [i \in 1 .. 4 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroSystemEventMessage EXCEPT !.group = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.orderbook = one] : one \in Sample(4) }

(***************************************************************************)
(* Trading Schedule Message: 21 bytes                                      *)
(***************************************************************************)

TradingScheduleMessage ==
    [ timestamp     : Sample(4),
      group         : Sample(8),
      eventCode     : Sample(1),
      orderbook     : Sample(4),
      scheduledTime : Sample(4) ]

EncodeTradingScheduleMessage(message) ==
    message.timestamp
        \o message.group
        \o message.eventCode
        \o message.orderbook
        \o message.scheduledTime

DecodeTradingScheduleMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET group == ReadBytes(timestamp.rest, 8) IN IF ~group.ok THEN Fail ELSE
    LET eventCode == ReadBytes(group.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    LET orderbook == ReadBytes(eventCode.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET scheduledTime == ReadBytes(orderbook.rest, 4) IN IF ~scheduledTime.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         group         |-> group.value,
         eventCode     |-> eventCode.value,
         orderbook     |-> orderbook.value,
         scheduledTime |-> scheduledTime.value ], scheduledTime.rest)

ZeroTradingScheduleMessage ==
    [ timestamp     |-> [i \in 1 .. 4 |-> 0],
      group         |-> [i \in 1 .. 8 |-> 0],
      eventCode     |-> [i \in 1 .. 1 |-> 0],
      orderbook     |-> [i \in 1 .. 4 |-> 0],
      scheduledTime |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Schedule Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingScheduleMessage ==
    { ZeroTradingScheduleMessage }
        \cup { [ZeroTradingScheduleMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroTradingScheduleMessage EXCEPT !.group = one] : one \in Sample(8) }
        \cup { [ZeroTradingScheduleMessage EXCEPT !.eventCode = one] : one \in Sample(1) }
        \cup { [ZeroTradingScheduleMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroTradingScheduleMessage EXCEPT !.scheduledTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Price Tick Size Message: 16 bytes                                       *)
(***************************************************************************)

PriceTickSizeMessage ==
    [ timestamp       : Sample(4),
      tickSizeTableId : Sample(4),
      priceTickSize   : Sample(4),
      priceStart      : Sample(4) ]

EncodePriceTickSizeMessage(message) ==
    message.timestamp
        \o message.tickSizeTableId
        \o message.priceTickSize
        \o message.priceStart

DecodePriceTickSizeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET tickSizeTableId == ReadBytes(timestamp.rest, 4) IN IF ~tickSizeTableId.ok THEN Fail ELSE
    LET priceTickSize == ReadBytes(tickSizeTableId.rest, 4) IN IF ~priceTickSize.ok THEN Fail ELSE
    LET priceStart == ReadBytes(priceTickSize.rest, 4) IN IF ~priceStart.ok THEN Fail ELSE
    Ok([ timestamp       |-> timestamp.value,
         tickSizeTableId |-> tickSizeTableId.value,
         priceTickSize   |-> priceTickSize.value,
         priceStart      |-> priceStart.value ], priceStart.rest)

ZeroPriceTickSizeMessage ==
    [ timestamp       |-> [i \in 1 .. 4 |-> 0],
      tickSizeTableId |-> [i \in 1 .. 4 |-> 0],
      priceTickSize   |-> [i \in 1 .. 4 |-> 0],
      priceStart      |-> [i \in 1 .. 4 |-> 0] ]

(* Price Tick Size Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceTickSizeMessage ==
    { ZeroPriceTickSizeMessage }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.tickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceTickSize = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceStart = one] : one \in Sample(4) }

(***************************************************************************)
(* Quantity Tick Size Message: 24 bytes                                    *)
(***************************************************************************)

QuantityTickSizeMessage ==
    [ timestamp        : Sample(4),
      tickSizeTableId  : Sample(4),
      quantityTickSize : Sample(8),
      quantityStart    : Sample(8) ]

EncodeQuantityTickSizeMessage(message) ==
    message.timestamp
        \o message.tickSizeTableId
        \o message.quantityTickSize
        \o message.quantityStart

DecodeQuantityTickSizeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET tickSizeTableId == ReadBytes(timestamp.rest, 4) IN IF ~tickSizeTableId.ok THEN Fail ELSE
    LET quantityTickSize == ReadBytes(tickSizeTableId.rest, 8) IN IF ~quantityTickSize.ok THEN Fail ELSE
    LET quantityStart == ReadBytes(quantityTickSize.rest, 8) IN IF ~quantityStart.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         tickSizeTableId  |-> tickSizeTableId.value,
         quantityTickSize |-> quantityTickSize.value,
         quantityStart    |-> quantityStart.value ], quantityStart.rest)

ZeroQuantityTickSizeMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      tickSizeTableId  |-> [i \in 1 .. 4 |-> 0],
      quantityTickSize |-> [i \in 1 .. 8 |-> 0],
      quantityStart    |-> [i \in 1 .. 8 |-> 0] ]

(* Quantity Tick Size Message at zero, then each field in turn at the values it is checked at *)
CheckedQuantityTickSizeMessage ==
    { ZeroQuantityTickSizeMessage }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.tickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityTickSize = one] : one \in Sample(8) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityStart = one] : one \in Sample(8) }

(***************************************************************************)
(* Orderbook Directory Message: 89 bytes                                   *)
(***************************************************************************)

OrderbookDirectoryMessage ==
    [ timestamp               : Sample(4),
      orderbook               : Sample(4),
      priceType               : Sample(1),
      isin                    : Sample(12),
      secCode                 : Sample(12),
      currency                : Sample(3),
      group                   : Sample(8),
      lotSize                 : Sample(8),
      quantityTickSizeTableId : Sample(4),
      priceTickSizeTableId    : Sample(4),
      priceDecimals           : Sample(4),
      delistingDate           : Sample(4),
      delistingTime           : Sample(4),
      instrumentType          : Sample(1),
      shares                  : Sample(8),
      productCode             : Sample(8) ]

EncodeOrderbookDirectoryMessage(message) ==
    message.timestamp
        \o message.orderbook
        \o message.priceType
        \o message.isin
        \o message.secCode
        \o message.currency
        \o message.group
        \o message.lotSize
        \o message.quantityTickSizeTableId
        \o message.priceTickSizeTableId
        \o message.priceDecimals
        \o message.delistingDate
        \o message.delistingTime
        \o message.instrumentType
        \o message.shares
        \o message.productCode

DecodeOrderbookDirectoryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderbook == ReadBytes(timestamp.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET priceType == ReadBytes(orderbook.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET isin == ReadBytes(priceType.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET secCode == ReadBytes(isin.rest, 12) IN IF ~secCode.ok THEN Fail ELSE
    LET currency == ReadBytes(secCode.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET group == ReadBytes(currency.rest, 8) IN IF ~group.ok THEN Fail ELSE
    LET lotSize == ReadBytes(group.rest, 8) IN IF ~lotSize.ok THEN Fail ELSE
    LET quantityTickSizeTableId == ReadBytes(lotSize.rest, 4) IN IF ~quantityTickSizeTableId.ok THEN Fail ELSE
    LET priceTickSizeTableId == ReadBytes(quantityTickSizeTableId.rest, 4) IN IF ~priceTickSizeTableId.ok THEN Fail ELSE
    LET priceDecimals == ReadBytes(priceTickSizeTableId.rest, 4) IN IF ~priceDecimals.ok THEN Fail ELSE
    LET delistingDate == ReadBytes(priceDecimals.rest, 4) IN IF ~delistingDate.ok THEN Fail ELSE
    LET delistingTime == ReadBytes(delistingDate.rest, 4) IN IF ~delistingTime.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(delistingTime.rest, 1) IN IF ~instrumentType.ok THEN Fail ELSE
    LET shares == ReadBytes(instrumentType.rest, 8) IN IF ~shares.ok THEN Fail ELSE
    LET productCode == ReadBytes(shares.rest, 8) IN IF ~productCode.ok THEN Fail ELSE
    Ok([ timestamp               |-> timestamp.value,
         orderbook               |-> orderbook.value,
         priceType               |-> priceType.value,
         isin                    |-> isin.value,
         secCode                 |-> secCode.value,
         currency                |-> currency.value,
         group                   |-> group.value,
         lotSize                 |-> lotSize.value,
         quantityTickSizeTableId |-> quantityTickSizeTableId.value,
         priceTickSizeTableId    |-> priceTickSizeTableId.value,
         priceDecimals           |-> priceDecimals.value,
         delistingDate           |-> delistingDate.value,
         delistingTime           |-> delistingTime.value,
         instrumentType          |-> instrumentType.value,
         shares                  |-> shares.value,
         productCode             |-> productCode.value ], productCode.rest)

ZeroOrderbookDirectoryMessage ==
    [ timestamp               |-> [i \in 1 .. 4 |-> 0],
      orderbook               |-> [i \in 1 .. 4 |-> 0],
      priceType               |-> [i \in 1 .. 1 |-> 0],
      isin                    |-> [i \in 1 .. 12 |-> 0],
      secCode                 |-> [i \in 1 .. 12 |-> 0],
      currency                |-> [i \in 1 .. 3 |-> 0],
      group                   |-> [i \in 1 .. 8 |-> 0],
      lotSize                 |-> [i \in 1 .. 8 |-> 0],
      quantityTickSizeTableId |-> [i \in 1 .. 4 |-> 0],
      priceTickSizeTableId    |-> [i \in 1 .. 4 |-> 0],
      priceDecimals           |-> [i \in 1 .. 4 |-> 0],
      delistingDate           |-> [i \in 1 .. 4 |-> 0],
      delistingTime           |-> [i \in 1 .. 4 |-> 0],
      instrumentType          |-> [i \in 1 .. 1 |-> 0],
      shares                  |-> [i \in 1 .. 8 |-> 0],
      productCode             |-> [i \in 1 .. 8 |-> 0] ]

(* Orderbook Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookDirectoryMessage ==
    { ZeroOrderbookDirectoryMessage }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.secCode = one] : one \in Sample(12) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.group = one] : one \in Sample(8) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.lotSize = one] : one \in Sample(8) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.quantityTickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceTickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceDecimals = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.delistingDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.delistingTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.instrumentType = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.shares = one] : one \in Sample(8) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.productCode = one] : one \in Sample(8) }

(***************************************************************************)
(* Orderbook Restrictions Message: 29 bytes                                *)
(***************************************************************************)

OrderbookRestrictionsMessage ==
    [ timestamp         : Sample(4),
      orderbook         : Sample(4),
      shortSellEligible : Sample(1),
      highCollar        : Sample(4),
      lowCollar         : Sample(4),
      cbLimitUp         : Sample(4),
      cbLimitDown       : Sample(4),
      cbLimitDecimals   : Sample(4) ]

EncodeOrderbookRestrictionsMessage(message) ==
    message.timestamp
        \o message.orderbook
        \o message.shortSellEligible
        \o message.highCollar
        \o message.lowCollar
        \o message.cbLimitUp
        \o message.cbLimitDown
        \o message.cbLimitDecimals

DecodeOrderbookRestrictionsMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderbook == ReadBytes(timestamp.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET shortSellEligible == ReadBytes(orderbook.rest, 1) IN IF ~shortSellEligible.ok THEN Fail ELSE
    LET highCollar == ReadBytes(shortSellEligible.rest, 4) IN IF ~highCollar.ok THEN Fail ELSE
    LET lowCollar == ReadBytes(highCollar.rest, 4) IN IF ~lowCollar.ok THEN Fail ELSE
    LET cbLimitUp == ReadBytes(lowCollar.rest, 4) IN IF ~cbLimitUp.ok THEN Fail ELSE
    LET cbLimitDown == ReadBytes(cbLimitUp.rest, 4) IN IF ~cbLimitDown.ok THEN Fail ELSE
    LET cbLimitDecimals == ReadBytes(cbLimitDown.rest, 4) IN IF ~cbLimitDecimals.ok THEN Fail ELSE
    Ok([ timestamp         |-> timestamp.value,
         orderbook         |-> orderbook.value,
         shortSellEligible |-> shortSellEligible.value,
         highCollar        |-> highCollar.value,
         lowCollar         |-> lowCollar.value,
         cbLimitUp         |-> cbLimitUp.value,
         cbLimitDown       |-> cbLimitDown.value,
         cbLimitDecimals   |-> cbLimitDecimals.value ], cbLimitDecimals.rest)

ZeroOrderbookRestrictionsMessage ==
    [ timestamp         |-> [i \in 1 .. 4 |-> 0],
      orderbook         |-> [i \in 1 .. 4 |-> 0],
      shortSellEligible |-> [i \in 1 .. 1 |-> 0],
      highCollar        |-> [i \in 1 .. 4 |-> 0],
      lowCollar         |-> [i \in 1 .. 4 |-> 0],
      cbLimitUp         |-> [i \in 1 .. 4 |-> 0],
      cbLimitDown       |-> [i \in 1 .. 4 |-> 0],
      cbLimitDecimals   |-> [i \in 1 .. 4 |-> 0] ]

(* Orderbook Restrictions Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookRestrictionsMessage ==
    { ZeroOrderbookRestrictionsMessage }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.shortSellEligible = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.highCollar = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.lowCollar = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.cbLimitUp = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.cbLimitDown = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookRestrictionsMessage EXCEPT !.cbLimitDecimals = one] : one \in Sample(4) }

(***************************************************************************)
(* Orderbook Trading Action Message: 10 bytes                              *)
(***************************************************************************)

OrderbookTradingActionMessage ==
    [ timestamp    : Sample(4),
      orderbook    : Sample(4),
      tradingState : Sample(1),
      reason       : Sample(1) ]

EncodeOrderbookTradingActionMessage(message) ==
    message.timestamp
        \o message.orderbook
        \o message.tradingState
        \o message.reason

DecodeOrderbookTradingActionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderbook == ReadBytes(timestamp.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET tradingState == ReadBytes(orderbook.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET reason == ReadBytes(tradingState.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ timestamp    |-> timestamp.value,
         orderbook    |-> orderbook.value,
         tradingState |-> tradingState.value,
         reason       |-> reason.value ], reason.rest)

ZeroOrderbookTradingActionMessage ==
    [ timestamp    |-> [i \in 1 .. 4 |-> 0],
      orderbook    |-> [i \in 1 .. 4 |-> 0],
      tradingState |-> [i \in 1 .. 1 |-> 0],
      reason       |-> [i \in 1 .. 1 |-> 0] ]

(* Orderbook Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookTradingActionMessage ==
    { ZeroOrderbookTradingActionMessage }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Message: 29 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ timestamp   : Sample(4),
      orderNumber : Sample(8),
      orderVerb   : Sample(1),
      quantity    : Sample(8),
      orderbook   : Sample(4),
      price       : Sample(4) ]

EncodeAddOrderMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.orderVerb
        \o message.quantity
        \o message.orderbook
        \o message.price

DecodeAddOrderMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET orderVerb == ReadBytes(orderNumber.rest, 1) IN IF ~orderVerb.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderVerb.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(quantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET price == ReadBytes(orderbook.rest, 4) IN IF ~price.ok THEN Fail ELSE
    Ok([ timestamp   |-> timestamp.value,
         orderNumber |-> orderNumber.value,
         orderVerb   |-> orderVerb.value,
         quantity    |-> quantity.value,
         orderbook   |-> orderbook.value,
         price       |-> price.value ], price.rest)

ZeroAddOrderMessage ==
    [ timestamp   |-> [i \in 1 .. 4 |-> 0],
      orderNumber |-> [i \in 1 .. 8 |-> 0],
      orderVerb   |-> [i \in 1 .. 1 |-> 0],
      quantity    |-> [i \in 1 .. 8 |-> 0],
      orderbook   |-> [i \in 1 .. 4 |-> 0],
      price       |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderVerb = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.price = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Executed Message: 28 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ timestamp        : Sample(4),
      orderNumber      : Sample(8),
      executedQuantity : Sample(8),
      matchNumber      : Sample(8) ]

EncodeOrderExecutedMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber

DecodeOrderExecutedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         orderNumber      |-> orderNumber.value,
         executedQuantity |-> executedQuantity.value,
         matchNumber      |-> matchNumber.value ], matchNumber.rest)

ZeroOrderExecutedMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      orderNumber      |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 8 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Executed With Broker Id Message: 36 bytes                         *)
(***************************************************************************)

OrderExecutedWithBrokerIdMessage ==
    [ timestamp        : Sample(4),
      orderNumber      : Sample(8),
      executedQuantity : Sample(8),
      matchNumber      : Sample(8),
      passiveBrokerId  : Sample(4),
      activeBrokerId   : Sample(4) ]

EncodeOrderExecutedWithBrokerIdMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber
        \o message.passiveBrokerId
        \o message.activeBrokerId

DecodeOrderExecutedWithBrokerIdMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET passiveBrokerId == ReadBytes(matchNumber.rest, 4) IN IF ~passiveBrokerId.ok THEN Fail ELSE
    LET activeBrokerId == ReadBytes(passiveBrokerId.rest, 4) IN IF ~activeBrokerId.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         orderNumber      |-> orderNumber.value,
         executedQuantity |-> executedQuantity.value,
         matchNumber      |-> matchNumber.value,
         passiveBrokerId  |-> passiveBrokerId.value,
         activeBrokerId   |-> activeBrokerId.value ], activeBrokerId.rest)

ZeroOrderExecutedWithBrokerIdMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      orderNumber      |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 8 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      passiveBrokerId  |-> [i \in 1 .. 4 |-> 0],
      activeBrokerId   |-> [i \in 1 .. 4 |-> 0] ]

(* Order Executed With Broker Id Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedWithBrokerIdMessage ==
    { ZeroOrderExecutedWithBrokerIdMessage }
        \cup { [ZeroOrderExecutedWithBrokerIdMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithBrokerIdMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithBrokerIdMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithBrokerIdMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithBrokerIdMessage EXCEPT !.passiveBrokerId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithBrokerIdMessage EXCEPT !.activeBrokerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Executed With Price Message: 33 bytes                             *)
(***************************************************************************)

OrderExecutedWithPriceMessage ==
    [ timestamp           : Sample(4),
      orderNumber         : Sample(8),
      executedQuantity    : Sample(8),
      matchNumber         : Sample(8),
      printable           : Sample(1),
      orderExecutionPrice : Sample(4) ]

EncodeOrderExecutedWithPriceMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber
        \o message.printable
        \o message.orderExecutionPrice

DecodeOrderExecutedWithPriceMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET printable == ReadBytes(matchNumber.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET orderExecutionPrice == ReadBytes(printable.rest, 4) IN IF ~orderExecutionPrice.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         orderNumber         |-> orderNumber.value,
         executedQuantity    |-> executedQuantity.value,
         matchNumber         |-> matchNumber.value,
         printable           |-> printable.value,
         orderExecutionPrice |-> orderExecutionPrice.value ], orderExecutionPrice.rest)

ZeroOrderExecutedWithPriceMessage ==
    [ timestamp           |-> [i \in 1 .. 4 |-> 0],
      orderNumber         |-> [i \in 1 .. 8 |-> 0],
      executedQuantity    |-> [i \in 1 .. 8 |-> 0],
      matchNumber         |-> [i \in 1 .. 8 |-> 0],
      printable           |-> [i \in 1 .. 1 |-> 0],
      orderExecutionPrice |-> [i \in 1 .. 4 |-> 0] ]

(* Order Executed With Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedWithPriceMessage ==
    { ZeroOrderExecutedWithPriceMessage }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.orderExecutionPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Executed With Price And Broker Id Message: 41 bytes               *)
(***************************************************************************)

OrderExecutedWithPriceAndBrokerIdMessage ==
    [ timestamp           : Sample(4),
      orderNumber         : Sample(8),
      executedQuantity    : Sample(8),
      matchNumber         : Sample(8),
      printable           : Sample(1),
      orderExecutionPrice : Sample(4),
      passiveBrokerId     : Sample(4),
      activeBrokerId      : Sample(4) ]

EncodeOrderExecutedWithPriceAndBrokerIdMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber
        \o message.printable
        \o message.orderExecutionPrice
        \o message.passiveBrokerId
        \o message.activeBrokerId

DecodeOrderExecutedWithPriceAndBrokerIdMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET printable == ReadBytes(matchNumber.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET orderExecutionPrice == ReadBytes(printable.rest, 4) IN IF ~orderExecutionPrice.ok THEN Fail ELSE
    LET passiveBrokerId == ReadBytes(orderExecutionPrice.rest, 4) IN IF ~passiveBrokerId.ok THEN Fail ELSE
    LET activeBrokerId == ReadBytes(passiveBrokerId.rest, 4) IN IF ~activeBrokerId.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         orderNumber         |-> orderNumber.value,
         executedQuantity    |-> executedQuantity.value,
         matchNumber         |-> matchNumber.value,
         printable           |-> printable.value,
         orderExecutionPrice |-> orderExecutionPrice.value,
         passiveBrokerId     |-> passiveBrokerId.value,
         activeBrokerId      |-> activeBrokerId.value ], activeBrokerId.rest)

ZeroOrderExecutedWithPriceAndBrokerIdMessage ==
    [ timestamp           |-> [i \in 1 .. 4 |-> 0],
      orderNumber         |-> [i \in 1 .. 8 |-> 0],
      executedQuantity    |-> [i \in 1 .. 8 |-> 0],
      matchNumber         |-> [i \in 1 .. 8 |-> 0],
      printable           |-> [i \in 1 .. 1 |-> 0],
      orderExecutionPrice |-> [i \in 1 .. 4 |-> 0],
      passiveBrokerId     |-> [i \in 1 .. 4 |-> 0],
      activeBrokerId      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Executed With Price And Broker Id Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedWithPriceAndBrokerIdMessage ==
    { ZeroOrderExecutedWithPriceAndBrokerIdMessage }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.orderExecutionPrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.passiveBrokerId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceAndBrokerIdMessage EXCEPT !.activeBrokerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Broken Trade Message: 13 bytes                                          *)
(***************************************************************************)

BrokenTradeMessage ==
    [ timestamp         : Sample(4),
      matchNumber       : Sample(8),
      brokenTradeReason : Sample(1) ]

EncodeBrokenTradeMessage(message) ==
    message.timestamp
        \o message.matchNumber
        \o message.brokenTradeReason

DecodeBrokenTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(timestamp.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET brokenTradeReason == ReadBytes(matchNumber.rest, 1) IN IF ~brokenTradeReason.ok THEN Fail ELSE
    Ok([ timestamp         |-> timestamp.value,
         matchNumber       |-> matchNumber.value,
         brokenTradeReason |-> brokenTradeReason.value ], brokenTradeReason.rest)

ZeroBrokenTradeMessage ==
    [ timestamp         |-> [i \in 1 .. 4 |-> 0],
      matchNumber       |-> [i \in 1 .. 8 |-> 0],
      brokenTradeReason |-> [i \in 1 .. 1 |-> 0] ]

(* Broken Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeMessage ==
    { ZeroBrokenTradeMessage }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.brokenTradeReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Delete Message: 12 bytes                                          *)
(***************************************************************************)

OrderDeleteMessage ==
    [ timestamp   : Sample(4),
      orderNumber : Sample(8) ]

EncodeOrderDeleteMessage(message) ==
    message.timestamp
        \o message.orderNumber

DecodeOrderDeleteMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    Ok([ timestamp   |-> timestamp.value,
         orderNumber |-> orderNumber.value ], orderNumber.rest)

ZeroOrderDeleteMessage ==
    [ timestamp   |-> [i \in 1 .. 4 |-> 0],
      orderNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Order Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderDeleteMessage ==
    { ZeroOrderDeleteMessage }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Replace Message: 32 bytes                                         *)
(***************************************************************************)

OrderReplaceMessage ==
    [ timestamp           : Sample(4),
      originalOrderNumber : Sample(8),
      newOrderNumber      : Sample(8),
      quantity            : Sample(8),
      replacePrice        : Sample(4) ]

EncodeOrderReplaceMessage(message) ==
    message.timestamp
        \o message.originalOrderNumber
        \o message.newOrderNumber
        \o message.quantity
        \o message.replacePrice

DecodeOrderReplaceMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET originalOrderNumber == ReadBytes(timestamp.rest, 8) IN IF ~originalOrderNumber.ok THEN Fail ELSE
    LET newOrderNumber == ReadBytes(originalOrderNumber.rest, 8) IN IF ~newOrderNumber.ok THEN Fail ELSE
    LET quantity == ReadBytes(newOrderNumber.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET replacePrice == ReadBytes(quantity.rest, 4) IN IF ~replacePrice.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         originalOrderNumber |-> originalOrderNumber.value,
         newOrderNumber      |-> newOrderNumber.value,
         quantity            |-> quantity.value,
         replacePrice        |-> replacePrice.value ], replacePrice.rest)

ZeroOrderReplaceMessage ==
    [ timestamp           |-> [i \in 1 .. 4 |-> 0],
      originalOrderNumber |-> [i \in 1 .. 8 |-> 0],
      newOrderNumber      |-> [i \in 1 .. 8 |-> 0],
      quantity            |-> [i \in 1 .. 8 |-> 0],
      replacePrice        |-> [i \in 1 .. 4 |-> 0] ]

(* Order Replace Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceMessage ==
    { ZeroOrderReplaceMessage }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.originalOrderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.newOrderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.replacePrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Indicative Price Quantity Message: 29 bytes                             *)
(***************************************************************************)

IndicativePriceQuantityMessage ==
    [ timestamp                  : Sample(4),
      theoreticalAuctionQuantity : Sample(8),
      orderbook                  : Sample(4),
      bestBid                    : Sample(4),
      bestOffer                  : Sample(4),
      theoreticalAuctionPrice    : Sample(4),
      auctionType                : Sample(1) ]

EncodeIndicativePriceQuantityMessage(message) ==
    message.timestamp
        \o message.theoreticalAuctionQuantity
        \o message.orderbook
        \o message.bestBid
        \o message.bestOffer
        \o message.theoreticalAuctionPrice
        \o message.auctionType

DecodeIndicativePriceQuantityMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET theoreticalAuctionQuantity == ReadBytes(timestamp.rest, 8) IN IF ~theoreticalAuctionQuantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(theoreticalAuctionQuantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET bestBid == ReadBytes(orderbook.rest, 4) IN IF ~bestBid.ok THEN Fail ELSE
    LET bestOffer == ReadBytes(bestBid.rest, 4) IN IF ~bestOffer.ok THEN Fail ELSE
    LET theoreticalAuctionPrice == ReadBytes(bestOffer.rest, 4) IN IF ~theoreticalAuctionPrice.ok THEN Fail ELSE
    LET auctionType == ReadBytes(theoreticalAuctionPrice.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    Ok([ timestamp                  |-> timestamp.value,
         theoreticalAuctionQuantity |-> theoreticalAuctionQuantity.value,
         orderbook                  |-> orderbook.value,
         bestBid                    |-> bestBid.value,
         bestOffer                  |-> bestOffer.value,
         theoreticalAuctionPrice    |-> theoreticalAuctionPrice.value,
         auctionType                |-> auctionType.value ], auctionType.rest)

ZeroIndicativePriceQuantityMessage ==
    [ timestamp                  |-> [i \in 1 .. 4 |-> 0],
      theoreticalAuctionQuantity |-> [i \in 1 .. 8 |-> 0],
      orderbook                  |-> [i \in 1 .. 4 |-> 0],
      bestBid                    |-> [i \in 1 .. 4 |-> 0],
      bestOffer                  |-> [i \in 1 .. 4 |-> 0],
      theoreticalAuctionPrice    |-> [i \in 1 .. 4 |-> 0],
      auctionType                |-> [i \in 1 .. 1 |-> 0] ]

(* Indicative Price Quantity Message at zero, then each field in turn at the values it is checked at *)
CheckedIndicativePriceQuantityMessage ==
    { ZeroIndicativePriceQuantityMessage }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.theoreticalAuctionQuantity = one] : one \in Sample(8) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.bestBid = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.bestOffer = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.theoreticalAuctionPrice = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.auctionType = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Message: 30 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ timestamp        : Sample(4),
      executedQuantity : Sample(8),
      orderbook        : Sample(4),
      printable        : Sample(1),
      executionPrice   : Sample(4),
      matchNumber      : Sample(8),
      tradeIndicator   : Sample(1) ]

EncodeTradeMessage(message) ==
    message.timestamp
        \o message.executedQuantity
        \o message.orderbook
        \o message.printable
        \o message.executionPrice
        \o message.matchNumber
        \o message.tradeIndicator

DecodeTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(timestamp.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(executedQuantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET printable == ReadBytes(orderbook.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(printable.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executionPrice.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET tradeIndicator == ReadBytes(matchNumber.rest, 1) IN IF ~tradeIndicator.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         executedQuantity |-> executedQuantity.value,
         orderbook        |-> orderbook.value,
         printable        |-> printable.value,
         executionPrice   |-> executionPrice.value,
         matchNumber      |-> matchNumber.value,
         tradeIndicator   |-> tradeIndicator.value ], tradeIndicator.rest)

ZeroTradeMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      executedQuantity |-> [i \in 1 .. 8 |-> 0],
      orderbook        |-> [i \in 1 .. 4 |-> 0],
      printable        |-> [i \in 1 .. 1 |-> 0],
      executionPrice   |-> [i \in 1 .. 4 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      tradeIndicator   |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade With Broker Id Message: 38 bytes                                  *)
(***************************************************************************)

TradeWithBrokerIdMessage ==
    [ timestamp        : Sample(4),
      executedQuantity : Sample(8),
      orderbook        : Sample(4),
      printable        : Sample(1),
      executionPrice   : Sample(4),
      matchNumber      : Sample(8),
      tradeIndicator   : Sample(1),
      buyBrokerId      : Sample(4),
      sellBrokerId     : Sample(4) ]

EncodeTradeWithBrokerIdMessage(message) ==
    message.timestamp
        \o message.executedQuantity
        \o message.orderbook
        \o message.printable
        \o message.executionPrice
        \o message.matchNumber
        \o message.tradeIndicator
        \o message.buyBrokerId
        \o message.sellBrokerId

DecodeTradeWithBrokerIdMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(timestamp.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(executedQuantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET printable == ReadBytes(orderbook.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(printable.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executionPrice.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET tradeIndicator == ReadBytes(matchNumber.rest, 1) IN IF ~tradeIndicator.ok THEN Fail ELSE
    LET buyBrokerId == ReadBytes(tradeIndicator.rest, 4) IN IF ~buyBrokerId.ok THEN Fail ELSE
    LET sellBrokerId == ReadBytes(buyBrokerId.rest, 4) IN IF ~sellBrokerId.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         executedQuantity |-> executedQuantity.value,
         orderbook        |-> orderbook.value,
         printable        |-> printable.value,
         executionPrice   |-> executionPrice.value,
         matchNumber      |-> matchNumber.value,
         tradeIndicator   |-> tradeIndicator.value,
         buyBrokerId      |-> buyBrokerId.value,
         sellBrokerId     |-> sellBrokerId.value ], sellBrokerId.rest)

ZeroTradeWithBrokerIdMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      executedQuantity |-> [i \in 1 .. 8 |-> 0],
      orderbook        |-> [i \in 1 .. 4 |-> 0],
      printable        |-> [i \in 1 .. 1 |-> 0],
      executionPrice   |-> [i \in 1 .. 4 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      tradeIndicator   |-> [i \in 1 .. 1 |-> 0],
      buyBrokerId      |-> [i \in 1 .. 4 |-> 0],
      sellBrokerId     |-> [i \in 1 .. 4 |-> 0] ]

(* Trade With Broker Id Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeWithBrokerIdMessage ==
    { ZeroTradeWithBrokerIdMessage }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.tradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.buyBrokerId = one] : one \in Sample(4) }
        \cup { [ZeroTradeWithBrokerIdMessage EXCEPT !.sellBrokerId = one] : one \in Sample(4) }

(***************************************************************************)
(* Foreign Shares Available Message: 23 bytes                              *)
(***************************************************************************)

ForeignSharesAvailableMessage ==
    [ timestamp              : Sample(4),
      productCode            : Sample(8),
      ownershipRuleId        : Sample(2),
      sign                   : Sample(1),
      foreignSharesAvailable : Sample(8) ]

EncodeForeignSharesAvailableMessage(message) ==
    message.timestamp
        \o message.productCode
        \o message.ownershipRuleId
        \o message.sign
        \o message.foreignSharesAvailable

DecodeForeignSharesAvailableMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET productCode == ReadBytes(timestamp.rest, 8) IN IF ~productCode.ok THEN Fail ELSE
    LET ownershipRuleId == ReadBytes(productCode.rest, 2) IN IF ~ownershipRuleId.ok THEN Fail ELSE
    LET sign == ReadBytes(ownershipRuleId.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET foreignSharesAvailable == ReadBytes(sign.rest, 8) IN IF ~foreignSharesAvailable.ok THEN Fail ELSE
    Ok([ timestamp              |-> timestamp.value,
         productCode            |-> productCode.value,
         ownershipRuleId        |-> ownershipRuleId.value,
         sign                   |-> sign.value,
         foreignSharesAvailable |-> foreignSharesAvailable.value ], foreignSharesAvailable.rest)

ZeroForeignSharesAvailableMessage ==
    [ timestamp              |-> [i \in 1 .. 4 |-> 0],
      productCode            |-> [i \in 1 .. 8 |-> 0],
      ownershipRuleId        |-> [i \in 1 .. 2 |-> 0],
      sign                   |-> [i \in 1 .. 1 |-> 0],
      foreignSharesAvailable |-> [i \in 1 .. 8 |-> 0] ]

(* Foreign Shares Available Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignSharesAvailableMessage ==
    { ZeroForeignSharesAvailableMessage }
        \cup { [ZeroForeignSharesAvailableMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroForeignSharesAvailableMessage EXCEPT !.productCode = one] : one \in Sample(8) }
        \cup { [ZeroForeignSharesAvailableMessage EXCEPT !.ownershipRuleId = one] : one \in Sample(2) }
        \cup { [ZeroForeignSharesAvailableMessage EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroForeignSharesAvailableMessage EXCEPT !.foreignSharesAvailable = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

TimeStampSecondsMessageCode == 84  \* "T"
SystemEventMessageCode == 83  \* "S"
TradingScheduleMessageCode == 115  \* "s"
PriceTickSizeMessageCode == 76  \* "L"
QuantityTickSizeMessageCode == 77  \* "M"
OrderbookDirectoryMessageCode == 82  \* "R"
OrderbookRestrictionsMessageCode == 107  \* "k"
OrderbookTradingActionMessageCode == 72  \* "H"
AddOrderMessageCode == 65  \* "A"
OrderExecutedMessageCode == 69  \* "E"
OrderExecutedWithBrokerIdMessageCode == 101  \* "e"
OrderExecutedWithPriceMessageCode == 67  \* "C"
OrderExecutedWithPriceAndBrokerIdMessageCode == 99  \* "c"
BrokenTradeMessageCode == 66  \* "B"
OrderDeleteMessageCode == 68  \* "D"
OrderReplaceMessageCode == 85  \* "U"
IndicativePriceQuantityMessageCode == 73  \* "I"
TradeMessageCode == 80  \* "P"
TradeWithBrokerIdMessageCode == 112  \* "p"
ForeignSharesAvailableMessageCode == 102  \* "f"

Payload ==
    [ tag : {TimeStampSecondsMessageCode}, body : TimeStampSecondsMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {TradingScheduleMessageCode}, body : TradingScheduleMessage ]
        \cup [ tag : {PriceTickSizeMessageCode}, body : PriceTickSizeMessage ]
        \cup [ tag : {QuantityTickSizeMessageCode}, body : QuantityTickSizeMessage ]
        \cup [ tag : {OrderbookDirectoryMessageCode}, body : OrderbookDirectoryMessage ]
        \cup [ tag : {OrderbookRestrictionsMessageCode}, body : OrderbookRestrictionsMessage ]
        \cup [ tag : {OrderbookTradingActionMessageCode}, body : OrderbookTradingActionMessage ]
        \cup [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]
        \cup [ tag : {OrderExecutedWithBrokerIdMessageCode}, body : OrderExecutedWithBrokerIdMessage ]
        \cup [ tag : {OrderExecutedWithPriceMessageCode}, body : OrderExecutedWithPriceMessage ]
        \cup [ tag : {OrderExecutedWithPriceAndBrokerIdMessageCode}, body : OrderExecutedWithPriceAndBrokerIdMessage ]
        \cup [ tag : {BrokenTradeMessageCode}, body : BrokenTradeMessage ]
        \cup [ tag : {OrderDeleteMessageCode}, body : OrderDeleteMessage ]
        \cup [ tag : {OrderReplaceMessageCode}, body : OrderReplaceMessage ]
        \cup [ tag : {IndicativePriceQuantityMessageCode}, body : IndicativePriceQuantityMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {TradeWithBrokerIdMessageCode}, body : TradeWithBrokerIdMessage ]
        \cup [ tag : {ForeignSharesAvailableMessageCode}, body : ForeignSharesAvailableMessage ]

EncodePayload(message) ==
    CASE message.tag = TimeStampSecondsMessageCode -> EncodeTimeStampSecondsMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = TradingScheduleMessageCode -> EncodeTradingScheduleMessage(message.body)
      [] message.tag = PriceTickSizeMessageCode -> EncodePriceTickSizeMessage(message.body)
      [] message.tag = QuantityTickSizeMessageCode -> EncodeQuantityTickSizeMessage(message.body)
      [] message.tag = OrderbookDirectoryMessageCode -> EncodeOrderbookDirectoryMessage(message.body)
      [] message.tag = OrderbookRestrictionsMessageCode -> EncodeOrderbookRestrictionsMessage(message.body)
      [] message.tag = OrderbookTradingActionMessageCode -> EncodeOrderbookTradingActionMessage(message.body)
      [] message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)
      [] message.tag = OrderExecutedWithBrokerIdMessageCode -> EncodeOrderExecutedWithBrokerIdMessage(message.body)
      [] message.tag = OrderExecutedWithPriceMessageCode -> EncodeOrderExecutedWithPriceMessage(message.body)
      [] message.tag = OrderExecutedWithPriceAndBrokerIdMessageCode -> EncodeOrderExecutedWithPriceAndBrokerIdMessage(message.body)
      [] message.tag = BrokenTradeMessageCode -> EncodeBrokenTradeMessage(message.body)
      [] message.tag = OrderDeleteMessageCode -> EncodeOrderDeleteMessage(message.body)
      [] message.tag = OrderReplaceMessageCode -> EncodeOrderReplaceMessage(message.body)
      [] message.tag = IndicativePriceQuantityMessageCode -> EncodeIndicativePriceQuantityMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = TradeWithBrokerIdMessageCode -> EncodeTradeWithBrokerIdMessage(message.body)
      [] message.tag = ForeignSharesAvailableMessageCode -> EncodeForeignSharesAvailableMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TimeStampSecondsMessageCode -> DecodeTimeStampSecondsMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = TradingScheduleMessageCode -> DecodeTradingScheduleMessage(bytes)
              [] tag = PriceTickSizeMessageCode -> DecodePriceTickSizeMessage(bytes)
              [] tag = QuantityTickSizeMessageCode -> DecodeQuantityTickSizeMessage(bytes)
              [] tag = OrderbookDirectoryMessageCode -> DecodeOrderbookDirectoryMessage(bytes)
              [] tag = OrderbookRestrictionsMessageCode -> DecodeOrderbookRestrictionsMessage(bytes)
              [] tag = OrderbookTradingActionMessageCode -> DecodeOrderbookTradingActionMessage(bytes)
              [] tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] tag = OrderExecutedWithBrokerIdMessageCode -> DecodeOrderExecutedWithBrokerIdMessage(bytes)
              [] tag = OrderExecutedWithPriceMessageCode -> DecodeOrderExecutedWithPriceMessage(bytes)
              [] tag = OrderExecutedWithPriceAndBrokerIdMessageCode -> DecodeOrderExecutedWithPriceAndBrokerIdMessage(bytes)
              [] tag = BrokenTradeMessageCode -> DecodeBrokenTradeMessage(bytes)
              [] tag = OrderDeleteMessageCode -> DecodeOrderDeleteMessage(bytes)
              [] tag = OrderReplaceMessageCode -> DecodeOrderReplaceMessage(bytes)
              [] tag = IndicativePriceQuantityMessageCode -> DecodeIndicativePriceQuantityMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = TradeWithBrokerIdMessageCode -> DecodeTradeWithBrokerIdMessage(bytes)
              [] tag = ForeignSharesAvailableMessageCode -> DecodeForeignSharesAvailableMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TimeStampSecondsMessageCode, body |-> ZeroTimeStampSecondsMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TimeStampSecondsMessageCode, body |-> one] : one \in CheckedTimeStampSecondsMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> TradingScheduleMessageCode, body |-> one] : one \in CheckedTradingScheduleMessage }
        \cup { [tag |-> PriceTickSizeMessageCode, body |-> one] : one \in CheckedPriceTickSizeMessage }
        \cup { [tag |-> QuantityTickSizeMessageCode, body |-> one] : one \in CheckedQuantityTickSizeMessage }
        \cup { [tag |-> OrderbookDirectoryMessageCode, body |-> one] : one \in CheckedOrderbookDirectoryMessage }
        \cup { [tag |-> OrderbookRestrictionsMessageCode, body |-> one] : one \in CheckedOrderbookRestrictionsMessage }
        \cup { [tag |-> OrderbookTradingActionMessageCode, body |-> one] : one \in CheckedOrderbookTradingActionMessage }
        \cup { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }
        \cup { [tag |-> OrderExecutedWithBrokerIdMessageCode, body |-> one] : one \in CheckedOrderExecutedWithBrokerIdMessage }
        \cup { [tag |-> OrderExecutedWithPriceMessageCode, body |-> one] : one \in CheckedOrderExecutedWithPriceMessage }
        \cup { [tag |-> OrderExecutedWithPriceAndBrokerIdMessageCode, body |-> one] : one \in CheckedOrderExecutedWithPriceAndBrokerIdMessage }
        \cup { [tag |-> BrokenTradeMessageCode, body |-> one] : one \in CheckedBrokenTradeMessage }
        \cup { [tag |-> OrderDeleteMessageCode, body |-> one] : one \in CheckedOrderDeleteMessage }
        \cup { [tag |-> OrderReplaceMessageCode, body |-> one] : one \in CheckedOrderReplaceMessage }
        \cup { [tag |-> IndicativePriceQuantityMessageCode, body |-> one] : one \in CheckedIndicativePriceQuantityMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> TradeWithBrokerIdMessageCode, body |-> one] : one \in CheckedTradeWithBrokerIdMessage }
        \cup { [tag |-> ForeignSharesAvailableMessageCode, body |-> one] : one \in CheckedForeignSharesAvailableMessage }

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
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> TimeStampSecondsMessageCode, body |-> ZeroTimeStampSecondsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingScheduleMessageCode, body |-> ZeroTradingScheduleMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PriceTickSizeMessageCode, body |-> ZeroPriceTickSizeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuantityTickSizeMessageCode, body |-> ZeroQuantityTickSizeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderbookDirectoryMessageCode, body |-> ZeroOrderbookDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderbookRestrictionsMessageCode, body |-> ZeroOrderbookRestrictionsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderbookTradingActionMessageCode, body |-> ZeroOrderbookTradingActionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMessageCode, body |-> ZeroAddOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedMessageCode, body |-> ZeroOrderExecutedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedWithBrokerIdMessageCode, body |-> ZeroOrderExecutedWithBrokerIdMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedWithPriceMessageCode, body |-> ZeroOrderExecutedWithPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedWithPriceAndBrokerIdMessageCode, body |-> ZeroOrderExecutedWithPriceAndBrokerIdMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BrokenTradeMessageCode, body |-> ZeroBrokenTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderDeleteMessageCode, body |-> ZeroOrderDeleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderReplaceMessageCode, body |-> ZeroOrderReplaceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IndicativePriceQuantityMessageCode, body |-> ZeroIndicativePriceQuantityMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeWithBrokerIdMessageCode, body |-> ZeroTradeWithBrokerIdMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ForeignSharesAvailableMessageCode, body |-> ZeroForeignSharesAvailableMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session        : Sample(10),
      sequenceNumber : Sample(8),
      message        : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.session
        \o message.sequenceNumber
        \o EncodeUIntBE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 10) IN IF ~session.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(session.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(sequenceNumber.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session        |-> session.value,
         sequenceNumber |-> sequenceNumber.value,
         message        |-> message.value ], message.rest)

ZeroPacket ==
    [ session        |-> [i \in 1 .. 10 |-> 0],
      sequenceNumber |-> [i \in 1 .. 8 |-> 0],
      message        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(10) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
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

(* Every Time Stamp Seconds Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimeStampSecondsMessage ==
    \A message \in CheckedTimeStampSecondsMessage :
        LET read == DecodeTimeStampSecondsMessage(EncodeTimeStampSecondsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventMessage ==
    \A message \in CheckedSystemEventMessage :
        LET read == DecodeSystemEventMessage(EncodeSystemEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Schedule Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingScheduleMessage ==
    \A message \in CheckedTradingScheduleMessage :
        LET read == DecodeTradingScheduleMessage(EncodeTradingScheduleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Tick Size Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceTickSizeMessage ==
    \A message \in CheckedPriceTickSizeMessage :
        LET read == DecodePriceTickSizeMessage(EncodePriceTickSizeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity Tick Size Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantityTickSizeMessage ==
    \A message \in CheckedQuantityTickSizeMessage :
        LET read == DecodeQuantityTickSizeMessage(EncodeQuantityTickSizeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orderbook Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookDirectoryMessage ==
    \A message \in CheckedOrderbookDirectoryMessage :
        LET read == DecodeOrderbookDirectoryMessage(EncodeOrderbookDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orderbook Restrictions Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookRestrictionsMessage ==
    \A message \in CheckedOrderbookRestrictionsMessage :
        LET read == DecodeOrderbookRestrictionsMessage(EncodeOrderbookRestrictionsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orderbook Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookTradingActionMessage ==
    \A message \in CheckedOrderbookTradingActionMessage :
        LET read == DecodeOrderbookTradingActionMessage(EncodeOrderbookTradingActionMessage(message))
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

(* Every Order Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedMessage ==
    \A message \in CheckedOrderExecutedMessage :
        LET read == DecodeOrderExecutedMessage(EncodeOrderExecutedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Executed With Broker Id Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedWithBrokerIdMessage ==
    \A message \in CheckedOrderExecutedWithBrokerIdMessage :
        LET read == DecodeOrderExecutedWithBrokerIdMessage(EncodeOrderExecutedWithBrokerIdMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Executed With Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedWithPriceMessage ==
    \A message \in CheckedOrderExecutedWithPriceMessage :
        LET read == DecodeOrderExecutedWithPriceMessage(EncodeOrderExecutedWithPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Executed With Price And Broker Id Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedWithPriceAndBrokerIdMessage ==
    \A message \in CheckedOrderExecutedWithPriceAndBrokerIdMessage :
        LET read == DecodeOrderExecutedWithPriceAndBrokerIdMessage(EncodeOrderExecutedWithPriceAndBrokerIdMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenTradeMessage ==
    \A message \in CheckedBrokenTradeMessage :
        LET read == DecodeBrokenTradeMessage(EncodeBrokenTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderDeleteMessage ==
    \A message \in CheckedOrderDeleteMessage :
        LET read == DecodeOrderDeleteMessage(EncodeOrderDeleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Replace Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceMessage ==
    \A message \in CheckedOrderReplaceMessage :
        LET read == DecodeOrderReplaceMessage(EncodeOrderReplaceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indicative Price Quantity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicativePriceQuantityMessage ==
    \A message \in CheckedIndicativePriceQuantityMessage :
        LET read == DecodeIndicativePriceQuantityMessage(EncodeIndicativePriceQuantityMessage(message))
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

(* Every Trade With Broker Id Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeWithBrokerIdMessage ==
    \A message \in CheckedTradeWithBrokerIdMessage :
        LET read == DecodeTradeWithBrokerIdMessage(EncodeTradeWithBrokerIdMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreign Shares Available Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignSharesAvailableMessage ==
    \A message \in CheckedForeignSharesAvailableMessage :
        LET read == DecodeForeignSharesAvailableMessage(EncodeForeignSharesAvailableMessage(message))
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
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* Time Stamp Seconds Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimeStampSecondsMessage ==
    << [ value |-> [ second |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Time Stamp Seconds Message writes every byte where the model places it, and reads it from there *)
LayoutTimeStampSecondsMessage ==
    \A at \in DOMAIN LaidTimeStampSecondsMessage :
        LET laid == LaidTimeStampSecondsMessage[at]
            read == DecodeTimeStampSecondsMessage(laid.sent)
        IN  /\ EncodeTimeStampSecondsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ timestamp |-> Placed(1, 4),
                     group     |-> Placed(5, 8),
                     eventCode |-> Placed(13, 1),
                     orderbook |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Schedule Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingScheduleMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 4),
                     group         |-> Placed(5, 8),
                     eventCode     |-> Placed(13, 1),
                     orderbook     |-> Placed(14, 4),
                     scheduledTime |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Trading Schedule Message writes every byte where the model places it, and reads it from there *)
LayoutTradingScheduleMessage ==
    \A at \in DOMAIN LaidTradingScheduleMessage :
        LET laid == LaidTradingScheduleMessage[at]
            read == DecodeTradingScheduleMessage(laid.sent)
        IN  /\ EncodeTradingScheduleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Tick Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceTickSizeMessage ==
    << [ value |-> [ timestamp       |-> Placed(1, 4),
                     tickSizeTableId |-> Placed(5, 4),
                     priceTickSize   |-> Placed(9, 4),
                     priceStart      |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Price Tick Size Message writes every byte where the model places it, and reads it from there *)
LayoutPriceTickSizeMessage ==
    \A at \in DOMAIN LaidPriceTickSizeMessage :
        LET laid == LaidPriceTickSizeMessage[at]
            read == DecodePriceTickSizeMessage(laid.sent)
        IN  /\ EncodePriceTickSizeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity Tick Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantityTickSizeMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     tickSizeTableId  |-> Placed(5, 4),
                     quantityTickSize |-> Placed(9, 8),
                     quantityStart    |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Quantity Tick Size Message writes every byte where the model places it, and reads it from there *)
LayoutQuantityTickSizeMessage ==
    \A at \in DOMAIN LaidQuantityTickSizeMessage :
        LET laid == LaidQuantityTickSizeMessage[at]
            read == DecodeQuantityTickSizeMessage(laid.sent)
        IN  /\ EncodeQuantityTickSizeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookDirectoryMessage ==
    << [ value |-> [ timestamp               |-> Placed(1, 4),
                     orderbook               |-> Placed(5, 4),
                     priceType               |-> Placed(9, 1),
                     isin                    |-> Placed(10, 12),
                     secCode                 |-> Placed(22, 12),
                     currency                |-> Placed(34, 3),
                     group                   |-> Placed(37, 8),
                     lotSize                 |-> Placed(45, 8),
                     quantityTickSizeTableId |-> Placed(53, 4),
                     priceTickSizeTableId    |-> Placed(57, 4),
                     priceDecimals           |-> Placed(61, 4),
                     delistingDate           |-> Placed(65, 4),
                     delistingTime           |-> Placed(69, 4),
                     instrumentType          |-> Placed(73, 1),
                     shares                  |-> Placed(74, 8),
                     productCode             |-> Placed(82, 8) ],
         sent  |-> Placed(1, 89) ] >>

(* Orderbook Directory Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookDirectoryMessage ==
    \A at \in DOMAIN LaidOrderbookDirectoryMessage :
        LET laid == LaidOrderbookDirectoryMessage[at]
            read == DecodeOrderbookDirectoryMessage(laid.sent)
        IN  /\ EncodeOrderbookDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Restrictions Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookRestrictionsMessage ==
    << [ value |-> [ timestamp         |-> Placed(1, 4),
                     orderbook         |-> Placed(5, 4),
                     shortSellEligible |-> Placed(9, 1),
                     highCollar        |-> Placed(10, 4),
                     lowCollar         |-> Placed(14, 4),
                     cbLimitUp         |-> Placed(18, 4),
                     cbLimitDown       |-> Placed(22, 4),
                     cbLimitDecimals   |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

(* Orderbook Restrictions Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookRestrictionsMessage ==
    \A at \in DOMAIN LaidOrderbookRestrictionsMessage :
        LET laid == LaidOrderbookRestrictionsMessage[at]
            read == DecodeOrderbookRestrictionsMessage(laid.sent)
        IN  /\ EncodeOrderbookRestrictionsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookTradingActionMessage ==
    << [ value |-> [ timestamp    |-> Placed(1, 4),
                     orderbook    |-> Placed(5, 4),
                     tradingState |-> Placed(9, 1),
                     reason       |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Orderbook Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookTradingActionMessage ==
    \A at \in DOMAIN LaidOrderbookTradingActionMessage :
        LET laid == LaidOrderbookTradingActionMessage[at]
            read == DecodeOrderbookTradingActionMessage(laid.sent)
        IN  /\ EncodeOrderbookTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessage ==
    << [ value |-> [ timestamp   |-> Placed(1, 4),
                     orderNumber |-> Placed(5, 8),
                     orderVerb   |-> Placed(13, 1),
                     quantity    |-> Placed(14, 8),
                     orderbook   |-> Placed(22, 4),
                     price       |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

(* Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessage ==
    \A at \in DOMAIN LaidAddOrderMessage :
        LET laid == LaidAddOrderMessage[at]
            read == DecodeAddOrderMessage(laid.sent)
        IN  /\ EncodeAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     orderNumber      |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 8),
                     matchNumber      |-> Placed(21, 8) ],
         sent  |-> Placed(1, 28) ] >>

(* Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedMessage ==
    \A at \in DOMAIN LaidOrderExecutedMessage :
        LET laid == LaidOrderExecutedMessage[at]
            read == DecodeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed With Broker Id Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedWithBrokerIdMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     orderNumber      |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 8),
                     matchNumber      |-> Placed(21, 8),
                     passiveBrokerId  |-> Placed(29, 4),
                     activeBrokerId   |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Order Executed With Broker Id Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedWithBrokerIdMessage ==
    \A at \in DOMAIN LaidOrderExecutedWithBrokerIdMessage :
        LET laid == LaidOrderExecutedWithBrokerIdMessage[at]
            read == DecodeOrderExecutedWithBrokerIdMessage(laid.sent)
        IN  /\ EncodeOrderExecutedWithBrokerIdMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed With Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedWithPriceMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 4),
                     orderNumber         |-> Placed(5, 8),
                     executedQuantity    |-> Placed(13, 8),
                     matchNumber         |-> Placed(21, 8),
                     printable           |-> Placed(29, 1),
                     orderExecutionPrice |-> Placed(30, 4) ],
         sent  |-> Placed(1, 33) ] >>

(* Order Executed With Price Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedWithPriceMessage ==
    \A at \in DOMAIN LaidOrderExecutedWithPriceMessage :
        LET laid == LaidOrderExecutedWithPriceMessage[at]
            read == DecodeOrderExecutedWithPriceMessage(laid.sent)
        IN  /\ EncodeOrderExecutedWithPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed With Price And Broker Id Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedWithPriceAndBrokerIdMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 4),
                     orderNumber         |-> Placed(5, 8),
                     executedQuantity    |-> Placed(13, 8),
                     matchNumber         |-> Placed(21, 8),
                     printable           |-> Placed(29, 1),
                     orderExecutionPrice |-> Placed(30, 4),
                     passiveBrokerId     |-> Placed(34, 4),
                     activeBrokerId      |-> Placed(38, 4) ],
         sent  |-> Placed(1, 41) ] >>

(* Order Executed With Price And Broker Id Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedWithPriceAndBrokerIdMessage ==
    \A at \in DOMAIN LaidOrderExecutedWithPriceAndBrokerIdMessage :
        LET laid == LaidOrderExecutedWithPriceAndBrokerIdMessage[at]
            read == DecodeOrderExecutedWithPriceAndBrokerIdMessage(laid.sent)
        IN  /\ EncodeOrderExecutedWithPriceAndBrokerIdMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenTradeMessage ==
    << [ value |-> [ timestamp         |-> Placed(1, 4),
                     matchNumber       |-> Placed(5, 8),
                     brokenTradeReason |-> Placed(13, 1) ],
         sent  |-> Placed(1, 13) ] >>

(* Broken Trade Message writes every byte where the model places it, and reads it from there *)
LayoutBrokenTradeMessage ==
    \A at \in DOMAIN LaidBrokenTradeMessage :
        LET laid == LaidBrokenTradeMessage[at]
            read == DecodeBrokenTradeMessage(laid.sent)
        IN  /\ EncodeBrokenTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderDeleteMessage ==
    << [ value |-> [ timestamp   |-> Placed(1, 4),
                     orderNumber |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Order Delete Message writes every byte where the model places it, and reads it from there *)
LayoutOrderDeleteMessage ==
    \A at \in DOMAIN LaidOrderDeleteMessage :
        LET laid == LaidOrderDeleteMessage[at]
            read == DecodeOrderDeleteMessage(laid.sent)
        IN  /\ EncodeOrderDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 4),
                     originalOrderNumber |-> Placed(5, 8),
                     newOrderNumber      |-> Placed(13, 8),
                     quantity            |-> Placed(21, 8),
                     replacePrice        |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Order Replace Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceMessage ==
    \A at \in DOMAIN LaidOrderReplaceMessage :
        LET laid == LaidOrderReplaceMessage[at]
            read == DecodeOrderReplaceMessage(laid.sent)
        IN  /\ EncodeOrderReplaceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indicative Price Quantity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicativePriceQuantityMessage ==
    << [ value |-> [ timestamp                  |-> Placed(1, 4),
                     theoreticalAuctionQuantity |-> Placed(5, 8),
                     orderbook                  |-> Placed(13, 4),
                     bestBid                    |-> Placed(17, 4),
                     bestOffer                  |-> Placed(21, 4),
                     theoreticalAuctionPrice    |-> Placed(25, 4),
                     auctionType                |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

(* Indicative Price Quantity Message writes every byte where the model places it, and reads it from there *)
LayoutIndicativePriceQuantityMessage ==
    \A at \in DOMAIN LaidIndicativePriceQuantityMessage :
        LET laid == LaidIndicativePriceQuantityMessage[at]
            read == DecodeIndicativePriceQuantityMessage(laid.sent)
        IN  /\ EncodeIndicativePriceQuantityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     executedQuantity |-> Placed(5, 8),
                     orderbook        |-> Placed(13, 4),
                     printable        |-> Placed(17, 1),
                     executionPrice   |-> Placed(18, 4),
                     matchNumber      |-> Placed(22, 8),
                     tradeIndicator   |-> Placed(30, 1) ],
         sent  |-> Placed(1, 30) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade With Broker Id Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeWithBrokerIdMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     executedQuantity |-> Placed(5, 8),
                     orderbook        |-> Placed(13, 4),
                     printable        |-> Placed(17, 1),
                     executionPrice   |-> Placed(18, 4),
                     matchNumber      |-> Placed(22, 8),
                     tradeIndicator   |-> Placed(30, 1),
                     buyBrokerId      |-> Placed(31, 4),
                     sellBrokerId     |-> Placed(35, 4) ],
         sent  |-> Placed(1, 38) ] >>

(* Trade With Broker Id Message writes every byte where the model places it, and reads it from there *)
LayoutTradeWithBrokerIdMessage ==
    \A at \in DOMAIN LaidTradeWithBrokerIdMessage :
        LET laid == LaidTradeWithBrokerIdMessage[at]
            read == DecodeTradeWithBrokerIdMessage(laid.sent)
        IN  /\ EncodeTradeWithBrokerIdMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreign Shares Available Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignSharesAvailableMessage ==
    << [ value |-> [ timestamp              |-> Placed(1, 4),
                     productCode            |-> Placed(5, 8),
                     ownershipRuleId        |-> Placed(13, 2),
                     sign                   |-> Placed(15, 1),
                     foreignSharesAvailable |-> Placed(16, 8) ],
         sent  |-> Placed(1, 23) ] >>

(* Foreign Shares Available Message writes every byte where the model places it, and reads it from there *)
LayoutForeignSharesAvailableMessage ==
    \A at \in DOMAIN LaidForeignSharesAvailableMessage :
        LET laid == LaidForeignSharesAvailableMessage[at]
            read == DecodeForeignSharesAvailableMessage(laid.sent)
        IN  /\ EncodeForeignSharesAvailableMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> TimeStampSecondsMessageCode, body |-> LaidTimeStampSecondsMessage[1].value] ],
         sent  |-> <<0, 5, 84>> \o LaidTimeStampSecondsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 18, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingScheduleMessageCode, body |-> LaidTradingScheduleMessage[1].value] ],
         sent  |-> <<0, 22, 115>> \o LaidTradingScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PriceTickSizeMessageCode, body |-> LaidPriceTickSizeMessage[1].value] ],
         sent  |-> <<0, 17, 76>> \o LaidPriceTickSizeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuantityTickSizeMessageCode, body |-> LaidQuantityTickSizeMessage[1].value] ],
         sent  |-> <<0, 25, 77>> \o LaidQuantityTickSizeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderbookDirectoryMessageCode, body |-> LaidOrderbookDirectoryMessage[1].value] ],
         sent  |-> <<0, 90, 82>> \o LaidOrderbookDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderbookRestrictionsMessageCode, body |-> LaidOrderbookRestrictionsMessage[1].value] ],
         sent  |-> <<0, 30, 107>> \o LaidOrderbookRestrictionsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderbookTradingActionMessageCode, body |-> LaidOrderbookTradingActionMessage[1].value] ],
         sent  |-> <<0, 11, 72>> \o LaidOrderbookTradingActionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value] ],
         sent  |-> <<0, 30, 65>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value] ],
         sent  |-> <<0, 29, 69>> \o LaidOrderExecutedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedWithBrokerIdMessageCode, body |-> LaidOrderExecutedWithBrokerIdMessage[1].value] ],
         sent  |-> <<0, 37, 101>> \o LaidOrderExecutedWithBrokerIdMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedWithPriceMessageCode, body |-> LaidOrderExecutedWithPriceMessage[1].value] ],
         sent  |-> <<0, 34, 67>> \o LaidOrderExecutedWithPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedWithPriceAndBrokerIdMessageCode, body |-> LaidOrderExecutedWithPriceAndBrokerIdMessage[1].value] ],
         sent  |-> <<0, 42, 99>> \o LaidOrderExecutedWithPriceAndBrokerIdMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BrokenTradeMessageCode, body |-> LaidBrokenTradeMessage[1].value] ],
         sent  |-> <<0, 14, 66>> \o LaidBrokenTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderDeleteMessageCode, body |-> LaidOrderDeleteMessage[1].value] ],
         sent  |-> <<0, 13, 68>> \o LaidOrderDeleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderReplaceMessageCode, body |-> LaidOrderReplaceMessage[1].value] ],
         sent  |-> <<0, 33, 85>> \o LaidOrderReplaceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IndicativePriceQuantityMessageCode, body |-> LaidIndicativePriceQuantityMessage[1].value] ],
         sent  |-> <<0, 30, 73>> \o LaidIndicativePriceQuantityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<0, 31, 80>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeWithBrokerIdMessageCode, body |-> LaidTradeWithBrokerIdMessage[1].value] ],
         sent  |-> <<0, 39, 112>> \o LaidTradeWithBrokerIdMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignSharesAvailableMessageCode, body |-> LaidForeignSharesAvailableMessage[1].value] ],
         sent  |-> <<0, 24, 102>> \o LaidForeignSharesAvailableMessage[1].sent ] >>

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
    << [ value |-> [ session        |-> Placed(1, 10),
                     sequenceNumber |-> Placed(11, 8),
                     message        |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 18) \o <<0, 2>> \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

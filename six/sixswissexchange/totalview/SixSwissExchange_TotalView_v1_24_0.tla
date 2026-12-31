---------------- MODULE SixSwissExchange_TotalView_v1_24_0 -----------------
(***************************************************************************)
(* SIX Swiss Exchange SIX Swiss Exchange ITCH Market Data Interface Total  *)
(* View v1.24.0                                                            *)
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
(* Quantity Tick Size Message: 16 bytes                                    *)
(***************************************************************************)

QuantityTickSizeMessage ==
    [ timestamp           : Sample(4),
      quantityTickTableId : Sample(4),
      quantityTickSize    : Sample(4),
      quantityStart       : Sample(4) ]

EncodeQuantityTickSizeMessage(message) ==
    message.timestamp
        \o message.quantityTickTableId
        \o message.quantityTickSize
        \o message.quantityStart

DecodeQuantityTickSizeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET quantityTickTableId == ReadBytes(timestamp.rest, 4) IN IF ~quantityTickTableId.ok THEN Fail ELSE
    LET quantityTickSize == ReadBytes(quantityTickTableId.rest, 4) IN IF ~quantityTickSize.ok THEN Fail ELSE
    LET quantityStart == ReadBytes(quantityTickSize.rest, 4) IN IF ~quantityStart.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         quantityTickTableId |-> quantityTickTableId.value,
         quantityTickSize    |-> quantityTickSize.value,
         quantityStart       |-> quantityStart.value ], quantityStart.rest)

ZeroQuantityTickSizeMessage ==
    [ timestamp           |-> [i \in 1 .. 4 |-> 0],
      quantityTickTableId |-> [i \in 1 .. 4 |-> 0],
      quantityTickSize    |-> [i \in 1 .. 4 |-> 0],
      quantityStart       |-> [i \in 1 .. 4 |-> 0] ]

(* Quantity Tick Size Message at zero, then each field in turn at the values it is checked at *)
CheckedQuantityTickSizeMessage ==
    { ZeroQuantityTickSizeMessage }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityTickTableId = one] : one \in Sample(4) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityTickSize = one] : one \in Sample(4) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityStart = one] : one \in Sample(4) }

(***************************************************************************)
(* Price Tick Size Message: 16 bytes                                       *)
(***************************************************************************)

PriceTickSizeMessage ==
    [ timestamp        : Sample(4),
      priceTickTableId : Sample(4),
      priceTickSize    : Sample(4),
      priceStart       : Sample(4) ]

EncodePriceTickSizeMessage(message) ==
    message.timestamp
        \o message.priceTickTableId
        \o message.priceTickSize
        \o message.priceStart

DecodePriceTickSizeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceTickTableId == ReadBytes(timestamp.rest, 4) IN IF ~priceTickTableId.ok THEN Fail ELSE
    LET priceTickSize == ReadBytes(priceTickTableId.rest, 4) IN IF ~priceTickSize.ok THEN Fail ELSE
    LET priceStart == ReadBytes(priceTickSize.rest, 4) IN IF ~priceStart.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         priceTickTableId |-> priceTickTableId.value,
         priceTickSize    |-> priceTickSize.value,
         priceStart       |-> priceStart.value ], priceStart.rest)

ZeroPriceTickSizeMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      priceTickTableId |-> [i \in 1 .. 4 |-> 0],
      priceTickSize    |-> [i \in 1 .. 4 |-> 0],
      priceStart       |-> [i \in 1 .. 4 |-> 0] ]

(* Price Tick Size Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceTickSizeMessage ==
    { ZeroPriceTickSizeMessage }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceTickTableId = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceTickSize = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceStart = one] : one \in Sample(4) }

(***************************************************************************)
(* Orderbook Directory Message: 68 bytes                                   *)
(***************************************************************************)

OrderbookDirectoryMessage ==
    [ timestamp           : Sample(4),
      orderbook           : Sample(4),
      priceType           : Sample(1),
      isin                : Sample(12),
      currency            : Sample(3),
      group               : Sample(8),
      minimumQuantity     : Sample(4),
      quantityTickTableId : Sample(4),
      priceTickTableId    : Sample(4),
      priceDecimals       : Sample(4),
      delistingDate       : Sample(4),
      delistingTime       : Sample(4),
      qodPriceDecimals    : Sample(4),
      securityExchange    : Sample(4),
      referenceExchange   : Sample(4) ]

EncodeOrderbookDirectoryMessage(message) ==
    message.timestamp
        \o message.orderbook
        \o message.priceType
        \o message.isin
        \o message.currency
        \o message.group
        \o message.minimumQuantity
        \o message.quantityTickTableId
        \o message.priceTickTableId
        \o message.priceDecimals
        \o message.delistingDate
        \o message.delistingTime
        \o message.qodPriceDecimals
        \o message.securityExchange
        \o message.referenceExchange

DecodeOrderbookDirectoryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderbook == ReadBytes(timestamp.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET priceType == ReadBytes(orderbook.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET isin == ReadBytes(priceType.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET currency == ReadBytes(isin.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET group == ReadBytes(currency.rest, 8) IN IF ~group.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(group.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET quantityTickTableId == ReadBytes(minimumQuantity.rest, 4) IN IF ~quantityTickTableId.ok THEN Fail ELSE
    LET priceTickTableId == ReadBytes(quantityTickTableId.rest, 4) IN IF ~priceTickTableId.ok THEN Fail ELSE
    LET priceDecimals == ReadBytes(priceTickTableId.rest, 4) IN IF ~priceDecimals.ok THEN Fail ELSE
    LET delistingDate == ReadBytes(priceDecimals.rest, 4) IN IF ~delistingDate.ok THEN Fail ELSE
    LET delistingTime == ReadBytes(delistingDate.rest, 4) IN IF ~delistingTime.ok THEN Fail ELSE
    LET qodPriceDecimals == ReadBytes(delistingTime.rest, 4) IN IF ~qodPriceDecimals.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(qodPriceDecimals.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET referenceExchange == ReadBytes(securityExchange.rest, 4) IN IF ~referenceExchange.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         orderbook           |-> orderbook.value,
         priceType           |-> priceType.value,
         isin                |-> isin.value,
         currency            |-> currency.value,
         group               |-> group.value,
         minimumQuantity     |-> minimumQuantity.value,
         quantityTickTableId |-> quantityTickTableId.value,
         priceTickTableId    |-> priceTickTableId.value,
         priceDecimals       |-> priceDecimals.value,
         delistingDate       |-> delistingDate.value,
         delistingTime       |-> delistingTime.value,
         qodPriceDecimals    |-> qodPriceDecimals.value,
         securityExchange    |-> securityExchange.value,
         referenceExchange   |-> referenceExchange.value ], referenceExchange.rest)

ZeroOrderbookDirectoryMessage ==
    [ timestamp           |-> [i \in 1 .. 4 |-> 0],
      orderbook           |-> [i \in 1 .. 4 |-> 0],
      priceType           |-> [i \in 1 .. 1 |-> 0],
      isin                |-> [i \in 1 .. 12 |-> 0],
      currency            |-> [i \in 1 .. 3 |-> 0],
      group               |-> [i \in 1 .. 8 |-> 0],
      minimumQuantity     |-> [i \in 1 .. 4 |-> 0],
      quantityTickTableId |-> [i \in 1 .. 4 |-> 0],
      priceTickTableId    |-> [i \in 1 .. 4 |-> 0],
      priceDecimals       |-> [i \in 1 .. 4 |-> 0],
      delistingDate       |-> [i \in 1 .. 4 |-> 0],
      delistingTime       |-> [i \in 1 .. 4 |-> 0],
      qodPriceDecimals    |-> [i \in 1 .. 4 |-> 0],
      securityExchange    |-> [i \in 1 .. 4 |-> 0],
      referenceExchange   |-> [i \in 1 .. 4 |-> 0] ]

(* Orderbook Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookDirectoryMessage ==
    { ZeroOrderbookDirectoryMessage }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.group = one] : one \in Sample(8) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.quantityTickTableId = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceTickTableId = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceDecimals = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.delistingDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.delistingTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.qodPriceDecimals = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.referenceExchange = one] : one \in Sample(4) }

(***************************************************************************)
(* Orderbook Trading Action Message: 10 bytes                              *)
(***************************************************************************)

OrderbookTradingActionMessage ==
    [ timestamp     : Sample(4),
      orderbook     : Sample(4),
      tradingState  : Sample(1),
      bookCondition : Sample(1) ]

EncodeOrderbookTradingActionMessage(message) ==
    message.timestamp
        \o message.orderbook
        \o message.tradingState
        \o message.bookCondition

DecodeOrderbookTradingActionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderbook == ReadBytes(timestamp.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET tradingState == ReadBytes(orderbook.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET bookCondition == ReadBytes(tradingState.rest, 1) IN IF ~bookCondition.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         orderbook     |-> orderbook.value,
         tradingState  |-> tradingState.value,
         bookCondition |-> bookCondition.value ], bookCondition.rest)

ZeroOrderbookTradingActionMessage ==
    [ timestamp     |-> [i \in 1 .. 4 |-> 0],
      orderbook     |-> [i \in 1 .. 4 |-> 0],
      tradingState  |-> [i \in 1 .. 1 |-> 0],
      bookCondition |-> [i \in 1 .. 1 |-> 0] ]

(* Orderbook Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookTradingActionMessage ==
    { ZeroOrderbookTradingActionMessage }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.bookCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Message: 25 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ timestamp     : Sample(4),
      orderNumber   : Sample(8),
      orderVerb     : Sample(1),
      orderQuantity : Sample(4),
      orderbook     : Sample(4),
      orderPrice    : Sample(4) ]

EncodeAddOrderMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.orderVerb
        \o message.orderQuantity
        \o message.orderbook
        \o message.orderPrice

DecodeAddOrderMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET orderVerb == ReadBytes(orderNumber.rest, 1) IN IF ~orderVerb.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(orderVerb.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(orderQuantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET orderPrice == ReadBytes(orderbook.rest, 4) IN IF ~orderPrice.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         orderNumber   |-> orderNumber.value,
         orderVerb     |-> orderVerb.value,
         orderQuantity |-> orderQuantity.value,
         orderbook     |-> orderbook.value,
         orderPrice    |-> orderPrice.value ], orderPrice.rest)

ZeroAddOrderMessage ==
    [ timestamp     |-> [i \in 1 .. 4 |-> 0],
      orderNumber   |-> [i \in 1 .. 8 |-> 0],
      orderVerb     |-> [i \in 1 .. 1 |-> 0],
      orderQuantity |-> [i \in 1 .. 4 |-> 0],
      orderbook     |-> [i \in 1 .. 4 |-> 0],
      orderPrice    |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderVerb = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Executed Message: 24 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ timestamp        : Sample(4),
      orderNumber      : Sample(8),
      executedQuantity : Sample(4),
      matchNumber      : Sample(8) ]

EncodeOrderExecutedMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber

DecodeOrderExecutedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         orderNumber      |-> orderNumber.value,
         executedQuantity |-> executedQuantity.value,
         matchNumber      |-> matchNumber.value ], matchNumber.rest)

ZeroOrderExecutedMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      orderNumber      |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 4 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Executed With Price Message: 29 bytes                             *)
(***************************************************************************)

OrderExecutedWithPriceMessage ==
    [ timestamp        : Sample(4),
      orderNumber      : Sample(8),
      executedQuantity : Sample(4),
      matchNumber      : Sample(8),
      printable        : Sample(1),
      executionPrice   : Sample(4) ]

EncodeOrderExecutedWithPriceMessage(message) ==
    message.timestamp
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber
        \o message.printable
        \o message.executionPrice

DecodeOrderExecutedWithPriceMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET printable == ReadBytes(matchNumber.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(printable.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         orderNumber      |-> orderNumber.value,
         executedQuantity |-> executedQuantity.value,
         matchNumber      |-> matchNumber.value,
         printable        |-> printable.value,
         executionPrice   |-> executionPrice.value ], executionPrice.rest)

ZeroOrderExecutedWithPriceMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      orderNumber      |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 4 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      printable        |-> [i \in 1 .. 1 |-> 0],
      executionPrice   |-> [i \in 1 .. 4 |-> 0] ]

(* Order Executed With Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedWithPriceMessage ==
    { ZeroOrderExecutedWithPriceMessage }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Execution Summary Message: 40 bytes                                     *)
(***************************************************************************)

ExecutionSummaryMessage ==
    [ timestamp                : Sample(4),
      orderbook                : Sample(4),
      aggressorSide            : Sample(1),
      totalMpobQuantity        : Sample(4),
      totalEbboBookQuantity    : Sample(4),
      totalClobqdmQuantity     : Sample(4),
      restingHiddenQuantity    : Sample(4),
      restingCancelledQuantity : Sample(4),
      farSide                  : Sample(1),
      farPrice                 : Sample(4),
      farQuantityRemaining     : Sample(4),
      numberOfExecutions       : Sample(2) ]

EncodeExecutionSummaryMessage(message) ==
    message.timestamp
        \o message.orderbook
        \o message.aggressorSide
        \o message.totalMpobQuantity
        \o message.totalEbboBookQuantity
        \o message.totalClobqdmQuantity
        \o message.restingHiddenQuantity
        \o message.restingCancelledQuantity
        \o message.farSide
        \o message.farPrice
        \o message.farQuantityRemaining
        \o message.numberOfExecutions

DecodeExecutionSummaryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderbook == ReadBytes(timestamp.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(orderbook.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET totalMpobQuantity == ReadBytes(aggressorSide.rest, 4) IN IF ~totalMpobQuantity.ok THEN Fail ELSE
    LET totalEbboBookQuantity == ReadBytes(totalMpobQuantity.rest, 4) IN IF ~totalEbboBookQuantity.ok THEN Fail ELSE
    LET totalClobqdmQuantity == ReadBytes(totalEbboBookQuantity.rest, 4) IN IF ~totalClobqdmQuantity.ok THEN Fail ELSE
    LET restingHiddenQuantity == ReadBytes(totalClobqdmQuantity.rest, 4) IN IF ~restingHiddenQuantity.ok THEN Fail ELSE
    LET restingCancelledQuantity == ReadBytes(restingHiddenQuantity.rest, 4) IN IF ~restingCancelledQuantity.ok THEN Fail ELSE
    LET farSide == ReadBytes(restingCancelledQuantity.rest, 1) IN IF ~farSide.ok THEN Fail ELSE
    LET farPrice == ReadBytes(farSide.rest, 4) IN IF ~farPrice.ok THEN Fail ELSE
    LET farQuantityRemaining == ReadBytes(farPrice.rest, 4) IN IF ~farQuantityRemaining.ok THEN Fail ELSE
    LET numberOfExecutions == ReadBytes(farQuantityRemaining.rest, 2) IN IF ~numberOfExecutions.ok THEN Fail ELSE
    Ok([ timestamp                |-> timestamp.value,
         orderbook                |-> orderbook.value,
         aggressorSide            |-> aggressorSide.value,
         totalMpobQuantity        |-> totalMpobQuantity.value,
         totalEbboBookQuantity    |-> totalEbboBookQuantity.value,
         totalClobqdmQuantity     |-> totalClobqdmQuantity.value,
         restingHiddenQuantity    |-> restingHiddenQuantity.value,
         restingCancelledQuantity |-> restingCancelledQuantity.value,
         farSide                  |-> farSide.value,
         farPrice                 |-> farPrice.value,
         farQuantityRemaining     |-> farQuantityRemaining.value,
         numberOfExecutions       |-> numberOfExecutions.value ], numberOfExecutions.rest)

ZeroExecutionSummaryMessage ==
    [ timestamp                |-> [i \in 1 .. 4 |-> 0],
      orderbook                |-> [i \in 1 .. 4 |-> 0],
      aggressorSide            |-> [i \in 1 .. 1 |-> 0],
      totalMpobQuantity        |-> [i \in 1 .. 4 |-> 0],
      totalEbboBookQuantity    |-> [i \in 1 .. 4 |-> 0],
      totalClobqdmQuantity     |-> [i \in 1 .. 4 |-> 0],
      restingHiddenQuantity    |-> [i \in 1 .. 4 |-> 0],
      restingCancelledQuantity |-> [i \in 1 .. 4 |-> 0],
      farSide                  |-> [i \in 1 .. 1 |-> 0],
      farPrice                 |-> [i \in 1 .. 4 |-> 0],
      farQuantityRemaining     |-> [i \in 1 .. 4 |-> 0],
      numberOfExecutions       |-> [i \in 1 .. 2 |-> 0] ]

(* Execution Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionSummaryMessage ==
    { ZeroExecutionSummaryMessage }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.totalMpobQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.totalEbboBookQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.totalClobqdmQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.restingHiddenQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.restingCancelledQuantity = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.farSide = one] : one \in Sample(1) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.farPrice = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.farQuantityRemaining = one] : one \in Sample(4) }
        \cup { [ZeroExecutionSummaryMessage EXCEPT !.numberOfExecutions = one] : one \in Sample(2) }

(***************************************************************************)
(* Trade Message: 34 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ timestamp        : Sample(4),
      executionTime    : Sample(8),
      orderbook        : Sample(4),
      executedQuantity : Sample(4),
      executionPrice   : Sample(4),
      matchNumber      : Sample(8),
      bookType         : Sample(1),
      tradingSessionId : Sample(1) ]

EncodeTradeMessage(message) ==
    message.timestamp
        \o message.executionTime
        \o message.orderbook
        \o message.executedQuantity
        \o message.executionPrice
        \o message.matchNumber
        \o message.bookType
        \o message.tradingSessionId

DecodeTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET executionTime == ReadBytes(timestamp.rest, 8) IN IF ~executionTime.ok THEN Fail ELSE
    LET orderbook == ReadBytes(executionTime.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderbook.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(executedQuantity.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executionPrice.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET bookType == ReadBytes(matchNumber.rest, 1) IN IF ~bookType.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(bookType.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         executionTime    |-> executionTime.value,
         orderbook        |-> orderbook.value,
         executedQuantity |-> executedQuantity.value,
         executionPrice   |-> executionPrice.value,
         matchNumber      |-> matchNumber.value,
         bookType         |-> bookType.value,
         tradingSessionId |-> tradingSessionId.value ], tradingSessionId.rest)

ZeroTradeMessage ==
    [ timestamp        |-> [i \in 1 .. 4 |-> 0],
      executionTime    |-> [i \in 1 .. 8 |-> 0],
      orderbook        |-> [i \in 1 .. 4 |-> 0],
      executedQuantity |-> [i \in 1 .. 4 |-> 0],
      executionPrice   |-> [i \in 1 .. 4 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      bookType         |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.executionTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.bookType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }

(***************************************************************************)
(* Broken Trade Message: 13 bytes                                          *)
(***************************************************************************)

BrokenTradeMessage ==
    [ timestamp   : Sample(4),
      matchNumber : Sample(8),
      reason      : Sample(1) ]

EncodeBrokenTradeMessage(message) ==
    message.timestamp
        \o message.matchNumber
        \o message.reason

DecodeBrokenTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(timestamp.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET reason == ReadBytes(matchNumber.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ timestamp   |-> timestamp.value,
         matchNumber |-> matchNumber.value,
         reason      |-> reason.value ], reason.rest)

ZeroBrokenTradeMessage ==
    [ timestamp   |-> [i \in 1 .. 4 |-> 0],
      matchNumber |-> [i \in 1 .. 8 |-> 0],
      reason      |-> [i \in 1 .. 1 |-> 0] ]

(* Broken Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeMessage ==
    { ZeroBrokenTradeMessage }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.reason = one] : one \in Sample(1) }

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
(* Order Replace Message: 28 bytes                                         *)
(***************************************************************************)

OrderReplaceMessage ==
    [ timestamp           : Sample(4),
      originalOrderNumber : Sample(8),
      newOrderNumber      : Sample(8),
      orderQuantity       : Sample(4),
      orderPrice          : Sample(4) ]

EncodeOrderReplaceMessage(message) ==
    message.timestamp
        \o message.originalOrderNumber
        \o message.newOrderNumber
        \o message.orderQuantity
        \o message.orderPrice

DecodeOrderReplaceMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET originalOrderNumber == ReadBytes(timestamp.rest, 8) IN IF ~originalOrderNumber.ok THEN Fail ELSE
    LET newOrderNumber == ReadBytes(originalOrderNumber.rest, 8) IN IF ~newOrderNumber.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(newOrderNumber.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET orderPrice == ReadBytes(orderQuantity.rest, 4) IN IF ~orderPrice.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         originalOrderNumber |-> originalOrderNumber.value,
         newOrderNumber      |-> newOrderNumber.value,
         orderQuantity       |-> orderQuantity.value,
         orderPrice          |-> orderPrice.value ], orderPrice.rest)

ZeroOrderReplaceMessage ==
    [ timestamp           |-> [i \in 1 .. 4 |-> 0],
      originalOrderNumber |-> [i \in 1 .. 8 |-> 0],
      newOrderNumber      |-> [i \in 1 .. 8 |-> 0],
      orderQuantity       |-> [i \in 1 .. 4 |-> 0],
      orderPrice          |-> [i \in 1 .. 4 |-> 0] ]

(* Order Replace Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceMessage ==
    { ZeroOrderReplaceMessage }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.originalOrderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.newOrderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.orderPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Indicative Price Quantity Message: 29 bytes                             *)
(***************************************************************************)

IndicativePriceQuantityMessage ==
    [ timestamp                  : Sample(4),
      theoreticalOpeningQuantity : Sample(8),
      orderbook                  : Sample(4),
      bestBid                    : Sample(4),
      bestOffer                  : Sample(4),
      theoreticalOpeningPrice    : Sample(4),
      crossType                  : Sample(1) ]

EncodeIndicativePriceQuantityMessage(message) ==
    message.timestamp
        \o message.theoreticalOpeningQuantity
        \o message.orderbook
        \o message.bestBid
        \o message.bestOffer
        \o message.theoreticalOpeningPrice
        \o message.crossType

DecodeIndicativePriceQuantityMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 4) IN IF ~timestamp.ok THEN Fail ELSE
    LET theoreticalOpeningQuantity == ReadBytes(timestamp.rest, 8) IN IF ~theoreticalOpeningQuantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(theoreticalOpeningQuantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET bestBid == ReadBytes(orderbook.rest, 4) IN IF ~bestBid.ok THEN Fail ELSE
    LET bestOffer == ReadBytes(bestBid.rest, 4) IN IF ~bestOffer.ok THEN Fail ELSE
    LET theoreticalOpeningPrice == ReadBytes(bestOffer.rest, 4) IN IF ~theoreticalOpeningPrice.ok THEN Fail ELSE
    LET crossType == ReadBytes(theoreticalOpeningPrice.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    Ok([ timestamp                  |-> timestamp.value,
         theoreticalOpeningQuantity |-> theoreticalOpeningQuantity.value,
         orderbook                  |-> orderbook.value,
         bestBid                    |-> bestBid.value,
         bestOffer                  |-> bestOffer.value,
         theoreticalOpeningPrice    |-> theoreticalOpeningPrice.value,
         crossType                  |-> crossType.value ], crossType.rest)

ZeroIndicativePriceQuantityMessage ==
    [ timestamp                  |-> [i \in 1 .. 4 |-> 0],
      theoreticalOpeningQuantity |-> [i \in 1 .. 8 |-> 0],
      orderbook                  |-> [i \in 1 .. 4 |-> 0],
      bestBid                    |-> [i \in 1 .. 4 |-> 0],
      bestOffer                  |-> [i \in 1 .. 4 |-> 0],
      theoreticalOpeningPrice    |-> [i \in 1 .. 4 |-> 0],
      crossType                  |-> [i \in 1 .. 1 |-> 0] ]

(* Indicative Price Quantity Message at zero, then each field in turn at the values it is checked at *)
CheckedIndicativePriceQuantityMessage ==
    { ZeroIndicativePriceQuantityMessage }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.timestamp = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.theoreticalOpeningQuantity = one] : one \in Sample(8) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.bestBid = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.bestOffer = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.theoreticalOpeningPrice = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.crossType = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

TimeStampSecondsMessageCode == 84  \* "T"
SystemEventMessageCode == 83  \* "S"
QuantityTickSizeMessageCode == 77  \* "M"
PriceTickSizeMessageCode == 76  \* "L"
OrderbookDirectoryMessageCode == 82  \* "R"
OrderbookTradingActionMessageCode == 72  \* "H"
AddOrderMessageCode == 65  \* "A"
OrderExecutedMessageCode == 69  \* "E"
OrderExecutedWithPriceMessageCode == 67  \* "C"
ExecutionSummaryMessageCode == 89  \* "Y"
TradeMessageCode == 80  \* "P"
BrokenTradeMessageCode == 66  \* "B"
OrderDeleteMessageCode == 68  \* "D"
OrderReplaceMessageCode == 85  \* "U"
IndicativePriceQuantityMessageCode == 73  \* "I"

Payload ==
    [ tag : {TimeStampSecondsMessageCode}, body : TimeStampSecondsMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {QuantityTickSizeMessageCode}, body : QuantityTickSizeMessage ]
        \cup [ tag : {PriceTickSizeMessageCode}, body : PriceTickSizeMessage ]
        \cup [ tag : {OrderbookDirectoryMessageCode}, body : OrderbookDirectoryMessage ]
        \cup [ tag : {OrderbookTradingActionMessageCode}, body : OrderbookTradingActionMessage ]
        \cup [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]
        \cup [ tag : {OrderExecutedWithPriceMessageCode}, body : OrderExecutedWithPriceMessage ]
        \cup [ tag : {ExecutionSummaryMessageCode}, body : ExecutionSummaryMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {BrokenTradeMessageCode}, body : BrokenTradeMessage ]
        \cup [ tag : {OrderDeleteMessageCode}, body : OrderDeleteMessage ]
        \cup [ tag : {OrderReplaceMessageCode}, body : OrderReplaceMessage ]
        \cup [ tag : {IndicativePriceQuantityMessageCode}, body : IndicativePriceQuantityMessage ]

EncodePayload(message) ==
    CASE message.tag = TimeStampSecondsMessageCode -> EncodeTimeStampSecondsMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = QuantityTickSizeMessageCode -> EncodeQuantityTickSizeMessage(message.body)
      [] message.tag = PriceTickSizeMessageCode -> EncodePriceTickSizeMessage(message.body)
      [] message.tag = OrderbookDirectoryMessageCode -> EncodeOrderbookDirectoryMessage(message.body)
      [] message.tag = OrderbookTradingActionMessageCode -> EncodeOrderbookTradingActionMessage(message.body)
      [] message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)
      [] message.tag = OrderExecutedWithPriceMessageCode -> EncodeOrderExecutedWithPriceMessage(message.body)
      [] message.tag = ExecutionSummaryMessageCode -> EncodeExecutionSummaryMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = BrokenTradeMessageCode -> EncodeBrokenTradeMessage(message.body)
      [] message.tag = OrderDeleteMessageCode -> EncodeOrderDeleteMessage(message.body)
      [] message.tag = OrderReplaceMessageCode -> EncodeOrderReplaceMessage(message.body)
      [] message.tag = IndicativePriceQuantityMessageCode -> EncodeIndicativePriceQuantityMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TimeStampSecondsMessageCode -> DecodeTimeStampSecondsMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = QuantityTickSizeMessageCode -> DecodeQuantityTickSizeMessage(bytes)
              [] tag = PriceTickSizeMessageCode -> DecodePriceTickSizeMessage(bytes)
              [] tag = OrderbookDirectoryMessageCode -> DecodeOrderbookDirectoryMessage(bytes)
              [] tag = OrderbookTradingActionMessageCode -> DecodeOrderbookTradingActionMessage(bytes)
              [] tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] tag = OrderExecutedWithPriceMessageCode -> DecodeOrderExecutedWithPriceMessage(bytes)
              [] tag = ExecutionSummaryMessageCode -> DecodeExecutionSummaryMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = BrokenTradeMessageCode -> DecodeBrokenTradeMessage(bytes)
              [] tag = OrderDeleteMessageCode -> DecodeOrderDeleteMessage(bytes)
              [] tag = OrderReplaceMessageCode -> DecodeOrderReplaceMessage(bytes)
              [] tag = IndicativePriceQuantityMessageCode -> DecodeIndicativePriceQuantityMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TimeStampSecondsMessageCode, body |-> ZeroTimeStampSecondsMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TimeStampSecondsMessageCode, body |-> one] : one \in CheckedTimeStampSecondsMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> QuantityTickSizeMessageCode, body |-> one] : one \in CheckedQuantityTickSizeMessage }
        \cup { [tag |-> PriceTickSizeMessageCode, body |-> one] : one \in CheckedPriceTickSizeMessage }
        \cup { [tag |-> OrderbookDirectoryMessageCode, body |-> one] : one \in CheckedOrderbookDirectoryMessage }
        \cup { [tag |-> OrderbookTradingActionMessageCode, body |-> one] : one \in CheckedOrderbookTradingActionMessage }
        \cup { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }
        \cup { [tag |-> OrderExecutedWithPriceMessageCode, body |-> one] : one \in CheckedOrderExecutedWithPriceMessage }
        \cup { [tag |-> ExecutionSummaryMessageCode, body |-> one] : one \in CheckedExecutionSummaryMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> BrokenTradeMessageCode, body |-> one] : one \in CheckedBrokenTradeMessage }
        \cup { [tag |-> OrderDeleteMessageCode, body |-> one] : one \in CheckedOrderDeleteMessage }
        \cup { [tag |-> OrderReplaceMessageCode, body |-> one] : one \in CheckedOrderReplaceMessage }
        \cup { [tag |-> IndicativePriceQuantityMessageCode, body |-> one] : one \in CheckedIndicativePriceQuantityMessage }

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
      [ZeroMessage EXCEPT !.payload = [tag |-> QuantityTickSizeMessageCode, body |-> ZeroQuantityTickSizeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PriceTickSizeMessageCode, body |-> ZeroPriceTickSizeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderbookDirectoryMessageCode, body |-> ZeroOrderbookDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderbookTradingActionMessageCode, body |-> ZeroOrderbookTradingActionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMessageCode, body |-> ZeroAddOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedMessageCode, body |-> ZeroOrderExecutedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedWithPriceMessageCode, body |-> ZeroOrderExecutedWithPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExecutionSummaryMessageCode, body |-> ZeroExecutionSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BrokenTradeMessageCode, body |-> ZeroBrokenTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderDeleteMessageCode, body |-> ZeroOrderDeleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderReplaceMessageCode, body |-> ZeroOrderReplaceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IndicativePriceQuantityMessageCode, body |-> ZeroIndicativePriceQuantityMessage]] }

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

(* Every Quantity Tick Size Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantityTickSizeMessage ==
    \A message \in CheckedQuantityTickSizeMessage :
        LET read == DecodeQuantityTickSizeMessage(EncodeQuantityTickSizeMessage(message))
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

(* Every Orderbook Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookDirectoryMessage ==
    \A message \in CheckedOrderbookDirectoryMessage :
        LET read == DecodeOrderbookDirectoryMessage(EncodeOrderbookDirectoryMessage(message))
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

(* Every Order Executed With Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedWithPriceMessage ==
    \A message \in CheckedOrderExecutedWithPriceMessage :
        LET read == DecodeOrderExecutedWithPriceMessage(EncodeOrderExecutedWithPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionSummaryMessage ==
    \A message \in CheckedExecutionSummaryMessage :
        LET read == DecodeExecutionSummaryMessage(EncodeExecutionSummaryMessage(message))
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

(* Quantity Tick Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantityTickSizeMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 4),
                     quantityTickTableId |-> Placed(5, 4),
                     quantityTickSize    |-> Placed(9, 4),
                     quantityStart       |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Quantity Tick Size Message writes every byte where the model places it, and reads it from there *)
LayoutQuantityTickSizeMessage ==
    \A at \in DOMAIN LaidQuantityTickSizeMessage :
        LET laid == LaidQuantityTickSizeMessage[at]
            read == DecodeQuantityTickSizeMessage(laid.sent)
        IN  /\ EncodeQuantityTickSizeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Tick Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceTickSizeMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     priceTickTableId |-> Placed(5, 4),
                     priceTickSize    |-> Placed(9, 4),
                     priceStart       |-> Placed(13, 4) ],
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

(* Orderbook Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookDirectoryMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 4),
                     orderbook           |-> Placed(5, 4),
                     priceType           |-> Placed(9, 1),
                     isin                |-> Placed(10, 12),
                     currency            |-> Placed(22, 3),
                     group               |-> Placed(25, 8),
                     minimumQuantity     |-> Placed(33, 4),
                     quantityTickTableId |-> Placed(37, 4),
                     priceTickTableId    |-> Placed(41, 4),
                     priceDecimals       |-> Placed(45, 4),
                     delistingDate       |-> Placed(49, 4),
                     delistingTime       |-> Placed(53, 4),
                     qodPriceDecimals    |-> Placed(57, 4),
                     securityExchange    |-> Placed(61, 4),
                     referenceExchange   |-> Placed(65, 4) ],
         sent  |-> Placed(1, 68) ] >>

(* Orderbook Directory Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookDirectoryMessage ==
    \A at \in DOMAIN LaidOrderbookDirectoryMessage :
        LET laid == LaidOrderbookDirectoryMessage[at]
            read == DecodeOrderbookDirectoryMessage(laid.sent)
        IN  /\ EncodeOrderbookDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookTradingActionMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 4),
                     orderbook     |-> Placed(5, 4),
                     tradingState  |-> Placed(9, 1),
                     bookCondition |-> Placed(10, 1) ],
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
    << [ value |-> [ timestamp     |-> Placed(1, 4),
                     orderNumber   |-> Placed(5, 8),
                     orderVerb     |-> Placed(13, 1),
                     orderQuantity |-> Placed(14, 4),
                     orderbook     |-> Placed(18, 4),
                     orderPrice    |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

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
                     executedQuantity |-> Placed(13, 4),
                     matchNumber      |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedMessage ==
    \A at \in DOMAIN LaidOrderExecutedMessage :
        LET laid == LaidOrderExecutedMessage[at]
            read == DecodeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed With Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedWithPriceMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     orderNumber      |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 4),
                     matchNumber      |-> Placed(17, 8),
                     printable        |-> Placed(25, 1),
                     executionPrice   |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

(* Order Executed With Price Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedWithPriceMessage ==
    \A at \in DOMAIN LaidOrderExecutedWithPriceMessage :
        LET laid == LaidOrderExecutedWithPriceMessage[at]
            read == DecodeOrderExecutedWithPriceMessage(laid.sent)
        IN  /\ EncodeOrderExecutedWithPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionSummaryMessage ==
    << [ value |-> [ timestamp                |-> Placed(1, 4),
                     orderbook                |-> Placed(5, 4),
                     aggressorSide            |-> Placed(9, 1),
                     totalMpobQuantity        |-> Placed(10, 4),
                     totalEbboBookQuantity    |-> Placed(14, 4),
                     totalClobqdmQuantity     |-> Placed(18, 4),
                     restingHiddenQuantity    |-> Placed(22, 4),
                     restingCancelledQuantity |-> Placed(26, 4),
                     farSide                  |-> Placed(30, 1),
                     farPrice                 |-> Placed(31, 4),
                     farQuantityRemaining     |-> Placed(35, 4),
                     numberOfExecutions       |-> Placed(39, 2) ],
         sent  |-> Placed(1, 40) ] >>

(* Execution Summary Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionSummaryMessage ==
    \A at \in DOMAIN LaidExecutionSummaryMessage :
        LET laid == LaidExecutionSummaryMessage[at]
            read == DecodeExecutionSummaryMessage(laid.sent)
        IN  /\ EncodeExecutionSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 4),
                     executionTime    |-> Placed(5, 8),
                     orderbook        |-> Placed(13, 4),
                     executedQuantity |-> Placed(17, 4),
                     executionPrice   |-> Placed(21, 4),
                     matchNumber      |-> Placed(25, 8),
                     bookType         |-> Placed(33, 1),
                     tradingSessionId |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenTradeMessage ==
    << [ value |-> [ timestamp   |-> Placed(1, 4),
                     matchNumber |-> Placed(5, 8),
                     reason      |-> Placed(13, 1) ],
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
                     orderQuantity       |-> Placed(21, 4),
                     orderPrice          |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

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
                     theoreticalOpeningQuantity |-> Placed(5, 8),
                     orderbook                  |-> Placed(13, 4),
                     bestBid                    |-> Placed(17, 4),
                     bestOffer                  |-> Placed(21, 4),
                     theoreticalOpeningPrice    |-> Placed(25, 4),
                     crossType                  |-> Placed(29, 1) ],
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

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> TimeStampSecondsMessageCode, body |-> LaidTimeStampSecondsMessage[1].value] ],
         sent  |-> <<0, 5, 84>> \o LaidTimeStampSecondsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 18, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuantityTickSizeMessageCode, body |-> LaidQuantityTickSizeMessage[1].value] ],
         sent  |-> <<0, 17, 77>> \o LaidQuantityTickSizeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PriceTickSizeMessageCode, body |-> LaidPriceTickSizeMessage[1].value] ],
         sent  |-> <<0, 17, 76>> \o LaidPriceTickSizeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderbookDirectoryMessageCode, body |-> LaidOrderbookDirectoryMessage[1].value] ],
         sent  |-> <<0, 69, 82>> \o LaidOrderbookDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderbookTradingActionMessageCode, body |-> LaidOrderbookTradingActionMessage[1].value] ],
         sent  |-> <<0, 11, 72>> \o LaidOrderbookTradingActionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value] ],
         sent  |-> <<0, 26, 65>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value] ],
         sent  |-> <<0, 25, 69>> \o LaidOrderExecutedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedWithPriceMessageCode, body |-> LaidOrderExecutedWithPriceMessage[1].value] ],
         sent  |-> <<0, 30, 67>> \o LaidOrderExecutedWithPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExecutionSummaryMessageCode, body |-> LaidExecutionSummaryMessage[1].value] ],
         sent  |-> <<0, 41, 89>> \o LaidExecutionSummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<0, 35, 80>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BrokenTradeMessageCode, body |-> LaidBrokenTradeMessage[1].value] ],
         sent  |-> <<0, 14, 66>> \o LaidBrokenTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderDeleteMessageCode, body |-> LaidOrderDeleteMessage[1].value] ],
         sent  |-> <<0, 13, 68>> \o LaidOrderDeleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderReplaceMessageCode, body |-> LaidOrderReplaceMessage[1].value] ],
         sent  |-> <<0, 29, 85>> \o LaidOrderReplaceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IndicativePriceQuantityMessageCode, body |-> LaidIndicativePriceQuantityMessage[1].value] ],
         sent  |-> <<0, 30, 73>> \o LaidIndicativePriceQuantityMessage[1].sent ] >>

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

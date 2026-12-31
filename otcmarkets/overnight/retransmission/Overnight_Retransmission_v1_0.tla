------------------- MODULE Overnight_Retransmission_v1_0 -------------------
(***************************************************************************)
(* OTC Markets Group OTC Retransmission v1.0                               *)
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
(* Start Of Spin Message: 13 bytes                                         *)
(***************************************************************************)

StartOfSpinMessage ==
    [ spinType           : Sample(1),
      spinStartTimeMilli : Sample(8),
      spinLastSeqNum     : Sample(4) ]

EncodeStartOfSpinMessage(message) ==
    message.spinType
        \o message.spinStartTimeMilli
        \o message.spinLastSeqNum

DecodeStartOfSpinMessage(bytes) ==
    LET spinType == ReadBytes(bytes, 1) IN IF ~spinType.ok THEN Fail ELSE
    LET spinStartTimeMilli == ReadBytes(spinType.rest, 8) IN IF ~spinStartTimeMilli.ok THEN Fail ELSE
    LET spinLastSeqNum == ReadBytes(spinStartTimeMilli.rest, 4) IN IF ~spinLastSeqNum.ok THEN Fail ELSE
    Ok([ spinType           |-> spinType.value,
         spinStartTimeMilli |-> spinStartTimeMilli.value,
         spinLastSeqNum     |-> spinLastSeqNum.value ], spinLastSeqNum.rest)

ZeroStartOfSpinMessage ==
    [ spinType           |-> [i \in 1 .. 1 |-> 0],
      spinStartTimeMilli |-> [i \in 1 .. 8 |-> 0],
      spinLastSeqNum     |-> [i \in 1 .. 4 |-> 0] ]

(* Start Of Spin Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfSpinMessage ==
    { ZeroStartOfSpinMessage }
        \cup { [ZeroStartOfSpinMessage EXCEPT !.spinType = one] : one \in Sample(1) }
        \cup { [ZeroStartOfSpinMessage EXCEPT !.spinStartTimeMilli = one] : one \in Sample(8) }
        \cup { [ZeroStartOfSpinMessage EXCEPT !.spinLastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* End Of Spin Message: 17 bytes                                           *)
(***************************************************************************)

EndOfSpinMessage ==
    [ spinType         : Sample(1),
      spinMsgCt        : Sample(4),
      spinEndTimeMilli : Sample(8),
      spinLastSeqNum   : Sample(4) ]

EncodeEndOfSpinMessage(message) ==
    message.spinType
        \o message.spinMsgCt
        \o message.spinEndTimeMilli
        \o message.spinLastSeqNum

DecodeEndOfSpinMessage(bytes) ==
    LET spinType == ReadBytes(bytes, 1) IN IF ~spinType.ok THEN Fail ELSE
    LET spinMsgCt == ReadBytes(spinType.rest, 4) IN IF ~spinMsgCt.ok THEN Fail ELSE
    LET spinEndTimeMilli == ReadBytes(spinMsgCt.rest, 8) IN IF ~spinEndTimeMilli.ok THEN Fail ELSE
    LET spinLastSeqNum == ReadBytes(spinEndTimeMilli.rest, 4) IN IF ~spinLastSeqNum.ok THEN Fail ELSE
    Ok([ spinType         |-> spinType.value,
         spinMsgCt        |-> spinMsgCt.value,
         spinEndTimeMilli |-> spinEndTimeMilli.value,
         spinLastSeqNum   |-> spinLastSeqNum.value ], spinLastSeqNum.rest)

ZeroEndOfSpinMessage ==
    [ spinType         |-> [i \in 1 .. 1 |-> 0],
      spinMsgCt        |-> [i \in 1 .. 4 |-> 0],
      spinEndTimeMilli |-> [i \in 1 .. 8 |-> 0],
      spinLastSeqNum   |-> [i \in 1 .. 4 |-> 0] ]

(* End Of Spin Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSpinMessage ==
    { ZeroEndOfSpinMessage }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinType = one] : one \in Sample(1) }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinMsgCt = one] : one \in Sample(4) }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinEndTimeMilli = one] : one \in Sample(8) }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinLastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Trading Session Message: 9 bytes                                        *)
(***************************************************************************)

TradingSessionMessage ==
    [ sessionTime    : Sample(8),
      tradingSession : Sample(1) ]

EncodeTradingSessionMessage(message) ==
    message.sessionTime
        \o message.tradingSession

DecodeTradingSessionMessage(bytes) ==
    LET sessionTime == ReadBytes(bytes, 8) IN IF ~sessionTime.ok THEN Fail ELSE
    LET tradingSession == ReadBytes(sessionTime.rest, 1) IN IF ~tradingSession.ok THEN Fail ELSE
    Ok([ sessionTime    |-> sessionTime.value,
         tradingSession |-> tradingSession.value ], tradingSession.rest)

ZeroTradingSessionMessage ==
    [ sessionTime    |-> [i \in 1 .. 8 |-> 0],
      tradingSession |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Session Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionMessage ==
    { ZeroTradingSessionMessage }
        \cup { [ZeroTradingSessionMessage EXCEPT !.sessionTime = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionMessage EXCEPT !.tradingSession = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Message: 33 bytes                                              *)
(***************************************************************************)

SecurityMessage ==
    [ symbol          : Sample(14),
      lastUpdateMilli : Sample(8),
      securityAction  : Sample(1),
      assetClass      : Sample(1),
      securityId      : Sample(4),
      securityFlags   : Sample(2),
      tier            : Sample(1),
      reportingStatus : Sample(1),
      securityStatus  : Sample(1) ]

EncodeSecurityMessage(message) ==
    message.symbol
        \o message.lastUpdateMilli
        \o message.securityAction
        \o message.assetClass
        \o message.securityId
        \o message.securityFlags
        \o message.tier
        \o message.reportingStatus
        \o message.securityStatus

DecodeSecurityMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET lastUpdateMilli == ReadBytes(symbol.rest, 8) IN IF ~lastUpdateMilli.ok THEN Fail ELSE
    LET securityAction == ReadBytes(lastUpdateMilli.rest, 1) IN IF ~securityAction.ok THEN Fail ELSE
    LET assetClass == ReadBytes(securityAction.rest, 1) IN IF ~assetClass.ok THEN Fail ELSE
    LET securityId == ReadBytes(assetClass.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityFlags == ReadBytes(securityId.rest, 2) IN IF ~securityFlags.ok THEN Fail ELSE
    LET tier == ReadBytes(securityFlags.rest, 1) IN IF ~tier.ok THEN Fail ELSE
    LET reportingStatus == ReadBytes(tier.rest, 1) IN IF ~reportingStatus.ok THEN Fail ELSE
    LET securityStatus == ReadBytes(reportingStatus.rest, 1) IN IF ~securityStatus.ok THEN Fail ELSE
    Ok([ symbol          |-> symbol.value,
         lastUpdateMilli |-> lastUpdateMilli.value,
         securityAction  |-> securityAction.value,
         assetClass      |-> assetClass.value,
         securityId      |-> securityId.value,
         securityFlags   |-> securityFlags.value,
         tier            |-> tier.value,
         reportingStatus |-> reportingStatus.value,
         securityStatus  |-> securityStatus.value ], securityStatus.rest)

ZeroSecurityMessage ==
    [ symbol          |-> [i \in 1 .. 14 |-> 0],
      lastUpdateMilli |-> [i \in 1 .. 8 |-> 0],
      securityAction  |-> [i \in 1 .. 1 |-> 0],
      assetClass      |-> [i \in 1 .. 1 |-> 0],
      securityId      |-> [i \in 1 .. 4 |-> 0],
      securityFlags   |-> [i \in 1 .. 2 |-> 0],
      tier            |-> [i \in 1 .. 1 |-> 0],
      reportingStatus |-> [i \in 1 .. 1 |-> 0],
      securityStatus  |-> [i \in 1 .. 1 |-> 0] ]

(* Security Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityMessage ==
    { ZeroSecurityMessage }
        \cup { [ZeroSecurityMessage EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroSecurityMessage EXCEPT !.lastUpdateMilli = one] : one \in Sample(8) }
        \cup { [ZeroSecurityMessage EXCEPT !.securityAction = one] : one \in Sample(1) }
        \cup { [ZeroSecurityMessage EXCEPT !.assetClass = one] : one \in Sample(1) }
        \cup { [ZeroSecurityMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityMessage EXCEPT !.securityFlags = one] : one \in Sample(2) }
        \cup { [ZeroSecurityMessage EXCEPT !.tier = one] : one \in Sample(1) }
        \cup { [ZeroSecurityMessage EXCEPT !.reportingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityMessage EXCEPT !.securityStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Add Message: 52 bytes                                             *)
(***************************************************************************)

OrderAddMessage ==
    [ time          : Sample(4),
      orderId       : Sample(14),
      sideIndicator : Sample(1),
      quantity      : Sample(4),
      symbol        : Sample(14),
      price         : Sample(8),
      firmId        : Sample(4),
      unsolicited   : Sample(1),
      orderFlags    : Sample(2) ]

EncodeOrderAddMessage(message) ==
    message.time
        \o message.orderId
        \o message.sideIndicator
        \o message.quantity
        \o message.symbol
        \o message.price
        \o message.firmId
        \o message.unsolicited
        \o message.orderFlags

DecodeOrderAddMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET orderId == ReadBytes(time.rest, 14) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(sideIndicator.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET symbol == ReadBytes(quantity.rest, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET price == ReadBytes(symbol.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET firmId == ReadBytes(price.rest, 4) IN IF ~firmId.ok THEN Fail ELSE
    LET unsolicited == ReadBytes(firmId.rest, 1) IN IF ~unsolicited.ok THEN Fail ELSE
    LET orderFlags == ReadBytes(unsolicited.rest, 2) IN IF ~orderFlags.ok THEN Fail ELSE
    Ok([ time          |-> time.value,
         orderId       |-> orderId.value,
         sideIndicator |-> sideIndicator.value,
         quantity      |-> quantity.value,
         symbol        |-> symbol.value,
         price         |-> price.value,
         firmId        |-> firmId.value,
         unsolicited   |-> unsolicited.value,
         orderFlags    |-> orderFlags.value ], orderFlags.rest)

ZeroOrderAddMessage ==
    [ time          |-> [i \in 1 .. 4 |-> 0],
      orderId       |-> [i \in 1 .. 14 |-> 0],
      sideIndicator |-> [i \in 1 .. 1 |-> 0],
      quantity      |-> [i \in 1 .. 4 |-> 0],
      symbol        |-> [i \in 1 .. 14 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      firmId        |-> [i \in 1 .. 4 |-> 0],
      unsolicited   |-> [i \in 1 .. 1 |-> 0],
      orderFlags    |-> [i \in 1 .. 2 |-> 0] ]

(* Order Add Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAddMessage ==
    { ZeroOrderAddMessage }
        \cup { [ZeroOrderAddMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddMessage EXCEPT !.orderId = one] : one \in Sample(14) }
        \cup { [ZeroOrderAddMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddMessage EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroOrderAddMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderAddMessage EXCEPT !.firmId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAddMessage EXCEPT !.unsolicited = one] : one \in Sample(1) }
        \cup { [ZeroOrderAddMessage EXCEPT !.orderFlags = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Update Message: 32 bytes                                          *)
(***************************************************************************)

OrderUpdateMessage ==
    [ time       : Sample(4),
      orderId    : Sample(14),
      quantity   : Sample(4),
      price      : Sample(8),
      orderFlags : Sample(2) ]

EncodeOrderUpdateMessage(message) ==
    message.time
        \o message.orderId
        \o message.quantity
        \o message.price
        \o message.orderFlags

DecodeOrderUpdateMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET orderId == ReadBytes(time.rest, 14) IN IF ~orderId.ok THEN Fail ELSE
    LET quantity == ReadBytes(orderId.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderFlags == ReadBytes(price.rest, 2) IN IF ~orderFlags.ok THEN Fail ELSE
    Ok([ time       |-> time.value,
         orderId    |-> orderId.value,
         quantity   |-> quantity.value,
         price      |-> price.value,
         orderFlags |-> orderFlags.value ], orderFlags.rest)

ZeroOrderUpdateMessage ==
    [ time       |-> [i \in 1 .. 4 |-> 0],
      orderId    |-> [i \in 1 .. 14 |-> 0],
      quantity   |-> [i \in 1 .. 4 |-> 0],
      price      |-> [i \in 1 .. 8 |-> 0],
      orderFlags |-> [i \in 1 .. 2 |-> 0] ]

(* Order Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderUpdateMessage ==
    { ZeroOrderUpdateMessage }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.orderId = one] : one \in Sample(14) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.orderFlags = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Delete Message: 18 bytes                                          *)
(***************************************************************************)

OrderDeleteMessage ==
    [ time    : Sample(4),
      orderId : Sample(14) ]

EncodeOrderDeleteMessage(message) ==
    message.time
        \o message.orderId

DecodeOrderDeleteMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET orderId == ReadBytes(time.rest, 14) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ time    |-> time.value,
         orderId |-> orderId.value ], orderId.rest)

ZeroOrderDeleteMessage ==
    [ time    |-> [i \in 1 .. 4 |-> 0],
      orderId |-> [i \in 1 .. 14 |-> 0] ]

(* Order Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderDeleteMessage ==
    { ZeroOrderDeleteMessage }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.orderId = one] : one \in Sample(14) }

(***************************************************************************)
(* Order Execution Message: 34 bytes                                       *)
(***************************************************************************)

OrderExecutionMessage ==
    [ time              : Sample(4),
      orderId           : Sample(14),
      executedQuantity  : Sample(4),
      remainingQuantity : Sample(4),
      executionId       : Sample(8) ]

EncodeOrderExecutionMessage(message) ==
    message.time
        \o message.orderId
        \o message.executedQuantity
        \o message.remainingQuantity
        \o message.executionId

DecodeOrderExecutionMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET orderId == ReadBytes(time.rest, 14) IN IF ~orderId.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderId.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET remainingQuantity == ReadBytes(executedQuantity.rest, 4) IN IF ~remainingQuantity.ok THEN Fail ELSE
    LET executionId == ReadBytes(remainingQuantity.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    Ok([ time              |-> time.value,
         orderId           |-> orderId.value,
         executedQuantity  |-> executedQuantity.value,
         remainingQuantity |-> remainingQuantity.value,
         executionId       |-> executionId.value ], executionId.rest)

ZeroOrderExecutionMessage ==
    [ time              |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 14 |-> 0],
      executedQuantity  |-> [i \in 1 .. 4 |-> 0],
      remainingQuantity |-> [i \in 1 .. 4 |-> 0],
      executionId       |-> [i \in 1 .. 8 |-> 0] ]

(* Order Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutionMessage ==
    { ZeroOrderExecutionMessage }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.orderId = one] : one \in Sample(14) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.remainingQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.executionId = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Execution With Price Message: 42 bytes                            *)
(***************************************************************************)

OrderExecutionWithPriceMessage ==
    [ time              : Sample(4),
      orderId           : Sample(14),
      executedQuantity  : Sample(4),
      remainingQuantity : Sample(4),
      executionId       : Sample(8),
      price             : Sample(8) ]

EncodeOrderExecutionWithPriceMessage(message) ==
    message.time
        \o message.orderId
        \o message.executedQuantity
        \o message.remainingQuantity
        \o message.executionId
        \o message.price

DecodeOrderExecutionWithPriceMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET orderId == ReadBytes(time.rest, 14) IN IF ~orderId.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderId.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET remainingQuantity == ReadBytes(executedQuantity.rest, 4) IN IF ~remainingQuantity.ok THEN Fail ELSE
    LET executionId == ReadBytes(remainingQuantity.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET price == ReadBytes(executionId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ time              |-> time.value,
         orderId           |-> orderId.value,
         executedQuantity  |-> executedQuantity.value,
         remainingQuantity |-> remainingQuantity.value,
         executionId       |-> executionId.value,
         price             |-> price.value ], price.rest)

ZeroOrderExecutionWithPriceMessage ==
    [ time              |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 14 |-> 0],
      executedQuantity  |-> [i \in 1 .. 4 |-> 0],
      remainingQuantity |-> [i \in 1 .. 4 |-> 0],
      executionId       |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 8 |-> 0] ]

(* Order Execution With Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutionWithPriceMessage ==
    { ZeroOrderExecutionWithPriceMessage }
        \cup { [ZeroOrderExecutionWithPriceMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionWithPriceMessage EXCEPT !.orderId = one] : one \in Sample(14) }
        \cup { [ZeroOrderExecutionWithPriceMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionWithPriceMessage EXCEPT !.remainingQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionWithPriceMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionWithPriceMessage EXCEPT !.price = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Message: 47 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ time                : Sample(4),
      sideIndicator       : Sample(1),
      quantity            : Sample(4),
      symbol              : Sample(14),
      price               : Sample(8),
      executionId         : Sample(8),
      reservedBinaryLong8 : Sample(8) ]

EncodeTradeMessage(message) ==
    message.time
        \o message.sideIndicator
        \o message.quantity
        \o message.symbol
        \o message.price
        \o message.executionId
        \o message.reservedBinaryLong8

DecodeTradeMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(time.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantity == ReadBytes(sideIndicator.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET symbol == ReadBytes(quantity.rest, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET price == ReadBytes(symbol.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET executionId == ReadBytes(price.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET reservedBinaryLong8 == ReadBytes(executionId.rest, 8) IN IF ~reservedBinaryLong8.ok THEN Fail ELSE
    Ok([ time                |-> time.value,
         sideIndicator       |-> sideIndicator.value,
         quantity            |-> quantity.value,
         symbol              |-> symbol.value,
         price               |-> price.value,
         executionId         |-> executionId.value,
         reservedBinaryLong8 |-> reservedBinaryLong8.value ], reservedBinaryLong8.rest)

ZeroTradeMessage ==
    [ time                |-> [i \in 1 .. 4 |-> 0],
      sideIndicator       |-> [i \in 1 .. 1 |-> 0],
      quantity            |-> [i \in 1 .. 4 |-> 0],
      symbol              |-> [i \in 1 .. 14 |-> 0],
      price               |-> [i \in 1 .. 8 |-> 0],
      executionId         |-> [i \in 1 .. 8 |-> 0],
      reservedBinaryLong8 |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.reservedBinaryLong8 = one] : one \in Sample(8) }

(***************************************************************************)
(* Top Of Book Message: 43 bytes                                           *)
(***************************************************************************)

TopOfBookMessage ==
    [ time        : Sample(4),
      symbol      : Sample(14),
      askPrice    : Sample(8),
      askVolume   : Sample(4),
      bidPrice    : Sample(8),
      bidVolume   : Sample(4),
      unsolicited : Sample(1) ]

EncodeTopOfBookMessage(message) ==
    message.time
        \o message.symbol
        \o message.askPrice
        \o message.askVolume
        \o message.bidPrice
        \o message.bidVolume
        \o message.unsolicited

DecodeTopOfBookMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET symbol == ReadBytes(time.rest, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET askPrice == ReadBytes(symbol.rest, 8) IN IF ~askPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(askPrice.rest, 4) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askVolume.rest, 8) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(bidPrice.rest, 4) IN IF ~bidVolume.ok THEN Fail ELSE
    LET unsolicited == ReadBytes(bidVolume.rest, 1) IN IF ~unsolicited.ok THEN Fail ELSE
    Ok([ time        |-> time.value,
         symbol      |-> symbol.value,
         askPrice    |-> askPrice.value,
         askVolume   |-> askVolume.value,
         bidPrice    |-> bidPrice.value,
         bidVolume   |-> bidVolume.value,
         unsolicited |-> unsolicited.value ], unsolicited.rest)

ZeroTopOfBookMessage ==
    [ time        |-> [i \in 1 .. 4 |-> 0],
      symbol      |-> [i \in 1 .. 14 |-> 0],
      askPrice    |-> [i \in 1 .. 8 |-> 0],
      askVolume   |-> [i \in 1 .. 4 |-> 0],
      bidPrice    |-> [i \in 1 .. 8 |-> 0],
      bidVolume   |-> [i \in 1 .. 4 |-> 0],
      unsolicited |-> [i \in 1 .. 1 |-> 0] ]

(* Top Of Book Message at zero, then each field in turn at the values it is checked at *)
CheckedTopOfBookMessage ==
    { ZeroTopOfBookMessage }
        \cup { [ZeroTopOfBookMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.askPrice = one] : one \in Sample(8) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.askVolume = one] : one \in Sample(4) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.bidPrice = one] : one \in Sample(8) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.bidVolume = one] : one \in Sample(4) }
        \cup { [ZeroTopOfBookMessage EXCEPT !.unsolicited = one] : one \in Sample(1) }

(***************************************************************************)
(* Imbalance Message: 52 bytes                                             *)
(***************************************************************************)

ImbalanceMessage ==
    [ time                           : Sample(4),
      symbol                         : Sample(14),
      currentInsidePairedShares      : Sample(4),
      currentInsideClosingPrice      : Sample(8),
      currentInsideImbalanceQuantity : Sample(4),
      currentInsideImbalanceSide     : Sample(1),
      fullClosingPrice               : Sample(8),
      ocioOnlyClosingPrice           : Sample(8),
      mocSharesUnmatched             : Sample(1) ]

EncodeImbalanceMessage(message) ==
    message.time
        \o message.symbol
        \o message.currentInsidePairedShares
        \o message.currentInsideClosingPrice
        \o message.currentInsideImbalanceQuantity
        \o message.currentInsideImbalanceSide
        \o message.fullClosingPrice
        \o message.ocioOnlyClosingPrice
        \o message.mocSharesUnmatched

DecodeImbalanceMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET symbol == ReadBytes(time.rest, 14) IN IF ~symbol.ok THEN Fail ELSE
    LET currentInsidePairedShares == ReadBytes(symbol.rest, 4) IN IF ~currentInsidePairedShares.ok THEN Fail ELSE
    LET currentInsideClosingPrice == ReadBytes(currentInsidePairedShares.rest, 8) IN IF ~currentInsideClosingPrice.ok THEN Fail ELSE
    LET currentInsideImbalanceQuantity == ReadBytes(currentInsideClosingPrice.rest, 4) IN IF ~currentInsideImbalanceQuantity.ok THEN Fail ELSE
    LET currentInsideImbalanceSide == ReadBytes(currentInsideImbalanceQuantity.rest, 1) IN IF ~currentInsideImbalanceSide.ok THEN Fail ELSE
    LET fullClosingPrice == ReadBytes(currentInsideImbalanceSide.rest, 8) IN IF ~fullClosingPrice.ok THEN Fail ELSE
    LET ocioOnlyClosingPrice == ReadBytes(fullClosingPrice.rest, 8) IN IF ~ocioOnlyClosingPrice.ok THEN Fail ELSE
    LET mocSharesUnmatched == ReadBytes(ocioOnlyClosingPrice.rest, 1) IN IF ~mocSharesUnmatched.ok THEN Fail ELSE
    Ok([ time                           |-> time.value,
         symbol                         |-> symbol.value,
         currentInsidePairedShares      |-> currentInsidePairedShares.value,
         currentInsideClosingPrice      |-> currentInsideClosingPrice.value,
         currentInsideImbalanceQuantity |-> currentInsideImbalanceQuantity.value,
         currentInsideImbalanceSide     |-> currentInsideImbalanceSide.value,
         fullClosingPrice               |-> fullClosingPrice.value,
         ocioOnlyClosingPrice           |-> ocioOnlyClosingPrice.value,
         mocSharesUnmatched             |-> mocSharesUnmatched.value ], mocSharesUnmatched.rest)

ZeroImbalanceMessage ==
    [ time                           |-> [i \in 1 .. 4 |-> 0],
      symbol                         |-> [i \in 1 .. 14 |-> 0],
      currentInsidePairedShares      |-> [i \in 1 .. 4 |-> 0],
      currentInsideClosingPrice      |-> [i \in 1 .. 8 |-> 0],
      currentInsideImbalanceQuantity |-> [i \in 1 .. 4 |-> 0],
      currentInsideImbalanceSide     |-> [i \in 1 .. 1 |-> 0],
      fullClosingPrice               |-> [i \in 1 .. 8 |-> 0],
      ocioOnlyClosingPrice           |-> [i \in 1 .. 8 |-> 0],
      mocSharesUnmatched             |-> [i \in 1 .. 1 |-> 0] ]

(* Imbalance Message at zero, then each field in turn at the values it is checked at *)
CheckedImbalanceMessage ==
    { ZeroImbalanceMessage }
        \cup { [ZeroImbalanceMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.symbol = one] : one \in Sample(14) }
        \cup { [ZeroImbalanceMessage EXCEPT !.currentInsidePairedShares = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.currentInsideClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroImbalanceMessage EXCEPT !.currentInsideImbalanceQuantity = one] : one \in Sample(4) }
        \cup { [ZeroImbalanceMessage EXCEPT !.currentInsideImbalanceSide = one] : one \in Sample(1) }
        \cup { [ZeroImbalanceMessage EXCEPT !.fullClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroImbalanceMessage EXCEPT !.ocioOnlyClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroImbalanceMessage EXCEPT !.mocSharesUnmatched = one] : one \in Sample(1) }

(***************************************************************************)
(* System Recovery Event Message: 17 bytes                                 *)
(***************************************************************************)

SystemRecoveryEventMessage ==
    [ deprecated         : Sample(4),
      recoveryType       : Sample(1),
      nextSequenceNumber : Sample(4),
      recoveryStartTime  : Sample(8) ]

EncodeSystemRecoveryEventMessage(message) ==
    message.deprecated
        \o message.recoveryType
        \o message.nextSequenceNumber
        \o message.recoveryStartTime

DecodeSystemRecoveryEventMessage(bytes) ==
    LET deprecated == ReadBytes(bytes, 4) IN IF ~deprecated.ok THEN Fail ELSE
    LET recoveryType == ReadBytes(deprecated.rest, 1) IN IF ~recoveryType.ok THEN Fail ELSE
    LET nextSequenceNumber == ReadBytes(recoveryType.rest, 4) IN IF ~nextSequenceNumber.ok THEN Fail ELSE
    LET recoveryStartTime == ReadBytes(nextSequenceNumber.rest, 8) IN IF ~recoveryStartTime.ok THEN Fail ELSE
    Ok([ deprecated         |-> deprecated.value,
         recoveryType       |-> recoveryType.value,
         nextSequenceNumber |-> nextSequenceNumber.value,
         recoveryStartTime  |-> recoveryStartTime.value ], recoveryStartTime.rest)

ZeroSystemRecoveryEventMessage ==
    [ deprecated         |-> [i \in 1 .. 4 |-> 0],
      recoveryType       |-> [i \in 1 .. 1 |-> 0],
      nextSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      recoveryStartTime  |-> [i \in 1 .. 8 |-> 0] ]

(* System Recovery Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemRecoveryEventMessage ==
    { ZeroSystemRecoveryEventMessage }
        \cup { [ZeroSystemRecoveryEventMessage EXCEPT !.deprecated = one] : one \in Sample(4) }
        \cup { [ZeroSystemRecoveryEventMessage EXCEPT !.recoveryType = one] : one \in Sample(1) }
        \cup { [ZeroSystemRecoveryEventMessage EXCEPT !.nextSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroSystemRecoveryEventMessage EXCEPT !.recoveryStartTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Login Request Message: 32 bytes                                         *)
(***************************************************************************)

LoginRequestMessage ==
    [ userId   : Sample(16),
      password : Sample(16) ]

EncodeLoginRequestMessage(message) ==
    message.userId
        \o message.password

DecodeLoginRequestMessage(bytes) ==
    LET userId == ReadBytes(bytes, 16) IN IF ~userId.ok THEN Fail ELSE
    LET password == ReadBytes(userId.rest, 16) IN IF ~password.ok THEN Fail ELSE
    Ok([ userId   |-> userId.value,
         password |-> password.value ], password.rest)

ZeroLoginRequestMessage ==
    [ userId   |-> [i \in 1 .. 16 |-> 0],
      password |-> [i \in 1 .. 16 |-> 0] ]

(* Login Request Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginRequestMessage ==
    { ZeroLoginRequestMessage }
        \cup { [ZeroLoginRequestMessage EXCEPT !.userId = one] : one \in Sample(16) }
        \cup { [ZeroLoginRequestMessage EXCEPT !.password = one] : one \in Sample(16) }

(***************************************************************************)
(* Login Response Message: 17 bytes                                        *)
(***************************************************************************)

LoginResponseMessage ==
    [ userId      : Sample(16),
      loginStatus : Sample(1) ]

EncodeLoginResponseMessage(message) ==
    message.userId
        \o message.loginStatus

DecodeLoginResponseMessage(bytes) ==
    LET userId == ReadBytes(bytes, 16) IN IF ~userId.ok THEN Fail ELSE
    LET loginStatus == ReadBytes(userId.rest, 1) IN IF ~loginStatus.ok THEN Fail ELSE
    Ok([ userId      |-> userId.value,
         loginStatus |-> loginStatus.value ], loginStatus.rest)

ZeroLoginResponseMessage ==
    [ userId      |-> [i \in 1 .. 16 |-> 0],
      loginStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.userId = one] : one \in Sample(16) }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Retransmission Request Message: 9 bytes                                 *)
(***************************************************************************)

RetransmissionRequestMessage ==
    [ startSequence    : Sample(4),
      numberOfMessages : Sample(4),
      retranViaTcp     : Sample(1) ]

EncodeRetransmissionRequestMessage(message) ==
    message.startSequence
        \o message.numberOfMessages
        \o message.retranViaTcp

DecodeRetransmissionRequestMessage(bytes) ==
    LET startSequence == ReadBytes(bytes, 4) IN IF ~startSequence.ok THEN Fail ELSE
    LET numberOfMessages == ReadBytes(startSequence.rest, 4) IN IF ~numberOfMessages.ok THEN Fail ELSE
    LET retranViaTcp == ReadBytes(numberOfMessages.rest, 1) IN IF ~retranViaTcp.ok THEN Fail ELSE
    Ok([ startSequence    |-> startSequence.value,
         numberOfMessages |-> numberOfMessages.value,
         retranViaTcp     |-> retranViaTcp.value ], retranViaTcp.rest)

ZeroRetransmissionRequestMessage ==
    [ startSequence    |-> [i \in 1 .. 4 |-> 0],
      numberOfMessages |-> [i \in 1 .. 4 |-> 0],
      retranViaTcp     |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmission Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionRequestMessage ==
    { ZeroRetransmissionRequestMessage }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.startSequence = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.numberOfMessages = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionRequestMessage EXCEPT !.retranViaTcp = one] : one \in Sample(1) }

(***************************************************************************)
(* Retransmission Response Message: 9 bytes                                *)
(***************************************************************************)

RetransmissionResponseMessage ==
    [ startSequence        : Sample(4),
      numberOfMessages     : Sample(4),
      retransmissionStatus : Sample(1) ]

EncodeRetransmissionResponseMessage(message) ==
    message.startSequence
        \o message.numberOfMessages
        \o message.retransmissionStatus

DecodeRetransmissionResponseMessage(bytes) ==
    LET startSequence == ReadBytes(bytes, 4) IN IF ~startSequence.ok THEN Fail ELSE
    LET numberOfMessages == ReadBytes(startSequence.rest, 4) IN IF ~numberOfMessages.ok THEN Fail ELSE
    LET retransmissionStatus == ReadBytes(numberOfMessages.rest, 1) IN IF ~retransmissionStatus.ok THEN Fail ELSE
    Ok([ startSequence        |-> startSequence.value,
         numberOfMessages     |-> numberOfMessages.value,
         retransmissionStatus |-> retransmissionStatus.value ], retransmissionStatus.rest)

ZeroRetransmissionResponseMessage ==
    [ startSequence        |-> [i \in 1 .. 4 |-> 0],
      numberOfMessages     |-> [i \in 1 .. 4 |-> 0],
      retransmissionStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmission Response Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionResponseMessage ==
    { ZeroRetransmissionResponseMessage }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.startSequence = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.numberOfMessages = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionResponseMessage EXCEPT !.retransmissionStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Spin Request Message: 4 bytes                                           *)
(***************************************************************************)

SpinRequestMessage ==
    [ clientIdentifier : Sample(4) ]

EncodeSpinRequestMessage(message) ==
    message.clientIdentifier

DecodeSpinRequestMessage(bytes) ==
    LET clientIdentifier == ReadBytes(bytes, 4) IN IF ~clientIdentifier.ok THEN Fail ELSE
    Ok([ clientIdentifier |-> clientIdentifier.value ], clientIdentifier.rest)

ZeroSpinRequestMessage ==
    [ clientIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Spin Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinRequestMessage ==
    { ZeroSpinRequestMessage }
        \cup { [ZeroSpinRequestMessage EXCEPT !.clientIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* Spin Response Message: 5 bytes                                          *)
(***************************************************************************)

SpinResponseMessage ==
    [ clientIdentifier : Sample(4),
      spinStatus       : Sample(1) ]

EncodeSpinResponseMessage(message) ==
    message.clientIdentifier
        \o message.spinStatus

DecodeSpinResponseMessage(bytes) ==
    LET clientIdentifier == ReadBytes(bytes, 4) IN IF ~clientIdentifier.ok THEN Fail ELSE
    LET spinStatus == ReadBytes(clientIdentifier.rest, 1) IN IF ~spinStatus.ok THEN Fail ELSE
    Ok([ clientIdentifier |-> clientIdentifier.value,
         spinStatus       |-> spinStatus.value ], spinStatus.rest)

ZeroSpinResponseMessage ==
    [ clientIdentifier |-> [i \in 1 .. 4 |-> 0],
      spinStatus       |-> [i \in 1 .. 1 |-> 0] ]

(* Spin Response Message at zero, then each field in turn at the values it is checked at *)
CheckedSpinResponseMessage ==
    { ZeroSpinResponseMessage }
        \cup { [ZeroSpinResponseMessage EXCEPT !.clientIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroSpinResponseMessage EXCEPT !.spinStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Enhanced Spin Request Message: 4 bytes                                  *)
(***************************************************************************)

EnhancedSpinRequestMessage ==
    [ clientIdentifier : Sample(4) ]

EncodeEnhancedSpinRequestMessage(message) ==
    message.clientIdentifier

DecodeEnhancedSpinRequestMessage(bytes) ==
    LET clientIdentifier == ReadBytes(bytes, 4) IN IF ~clientIdentifier.ok THEN Fail ELSE
    Ok([ clientIdentifier |-> clientIdentifier.value ], clientIdentifier.rest)

ZeroEnhancedSpinRequestMessage ==
    [ clientIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Enhanced Spin Request Message at zero, then each field in turn at the values it is checked at *)
CheckedEnhancedSpinRequestMessage ==
    { ZeroEnhancedSpinRequestMessage }
        \cup { [ZeroEnhancedSpinRequestMessage EXCEPT !.clientIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* Enhanced Spin Response Message: 9 bytes                                 *)
(***************************************************************************)

EnhancedSpinResponseMessage ==
    [ clientIdentifier   : Sample(4),
      enhancedSpinStatus : Sample(1),
      lastSeqNum         : Sample(4) ]

EncodeEnhancedSpinResponseMessage(message) ==
    message.clientIdentifier
        \o message.enhancedSpinStatus
        \o message.lastSeqNum

DecodeEnhancedSpinResponseMessage(bytes) ==
    LET clientIdentifier == ReadBytes(bytes, 4) IN IF ~clientIdentifier.ok THEN Fail ELSE
    LET enhancedSpinStatus == ReadBytes(clientIdentifier.rest, 1) IN IF ~enhancedSpinStatus.ok THEN Fail ELSE
    LET lastSeqNum == ReadBytes(enhancedSpinStatus.rest, 4) IN IF ~lastSeqNum.ok THEN Fail ELSE
    Ok([ clientIdentifier   |-> clientIdentifier.value,
         enhancedSpinStatus |-> enhancedSpinStatus.value,
         lastSeqNum         |-> lastSeqNum.value ], lastSeqNum.rest)

ZeroEnhancedSpinResponseMessage ==
    [ clientIdentifier   |-> [i \in 1 .. 4 |-> 0],
      enhancedSpinStatus |-> [i \in 1 .. 1 |-> 0],
      lastSeqNum         |-> [i \in 1 .. 4 |-> 0] ]

(* Enhanced Spin Response Message at zero, then each field in turn at the values it is checked at *)
CheckedEnhancedSpinResponseMessage ==
    { ZeroEnhancedSpinResponseMessage }
        \cup { [ZeroEnhancedSpinResponseMessage EXCEPT !.clientIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroEnhancedSpinResponseMessage EXCEPT !.enhancedSpinStatus = one] : one \in Sample(1) }
        \cup { [ZeroEnhancedSpinResponseMessage EXCEPT !.lastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Heartbeat Message: 4 bytes                                              *)
(***************************************************************************)

HeartbeatMessage ==
    [ clientIdentifier : Sample(4) ]

EncodeHeartbeatMessage(message) ==
    message.clientIdentifier

DecodeHeartbeatMessage(bytes) ==
    LET clientIdentifier == ReadBytes(bytes, 4) IN IF ~clientIdentifier.ok THEN Fail ELSE
    Ok([ clientIdentifier |-> clientIdentifier.value ], clientIdentifier.rest)

ZeroHeartbeatMessage ==
    [ clientIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Heartbeat Message at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatMessage ==
    { ZeroHeartbeatMessage }
        \cup { [ZeroHeartbeatMessage EXCEPT !.clientIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

StartOfSpinMessageCode == 11  \* 0x0b
EndOfSpinMessageCode == 12  \* 0x0c
TradingSessionMessageCode == 20  \* 0x14
SecurityMessageCode == 9  \* 0x09
OrderAddMessageCode == 21  \* 0x15
OrderUpdateMessageCode == 22  \* 0x16
OrderDeleteMessageCode == 23  \* 0x17
OrderExecutionMessageCode == 24  \* 0x18
OrderExecutionWithPriceMessageCode == 25  \* 0x19
TradeMessageCode == 26  \* 0x1a
TopOfBookMessageCode == 27  \* 0x1b
ImbalanceMessageCode == 28  \* 0x1c
SystemRecoveryEventMessageCode == 74  \* 0x4a
LoginRequestMessageCode == 108  \* 0x6c
LoginResponseMessageCode == 97  \* 0x61
RetransmissionRequestMessageCode == 114  \* 0x72
RetransmissionResponseMessageCode == 98  \* 0x62
SpinRequestMessageCode == 115  \* 0x73
SpinResponseMessageCode == 99  \* 0x63
EnhancedSpinRequestMessageCode == 116  \* 0x74
EnhancedSpinResponseMessageCode == 100  \* 0x64
HeartbeatMessageCode == 104  \* 0x68

Payload ==
    [ tag : {StartOfSpinMessageCode}, body : StartOfSpinMessage ]
        \cup [ tag : {EndOfSpinMessageCode}, body : EndOfSpinMessage ]
        \cup [ tag : {TradingSessionMessageCode}, body : TradingSessionMessage ]
        \cup [ tag : {SecurityMessageCode}, body : SecurityMessage ]
        \cup [ tag : {OrderAddMessageCode}, body : OrderAddMessage ]
        \cup [ tag : {OrderUpdateMessageCode}, body : OrderUpdateMessage ]
        \cup [ tag : {OrderDeleteMessageCode}, body : OrderDeleteMessage ]
        \cup [ tag : {OrderExecutionMessageCode}, body : OrderExecutionMessage ]
        \cup [ tag : {OrderExecutionWithPriceMessageCode}, body : OrderExecutionWithPriceMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {TopOfBookMessageCode}, body : TopOfBookMessage ]
        \cup [ tag : {ImbalanceMessageCode}, body : ImbalanceMessage ]
        \cup [ tag : {SystemRecoveryEventMessageCode}, body : SystemRecoveryEventMessage ]
        \cup [ tag : {LoginRequestMessageCode}, body : LoginRequestMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {RetransmissionRequestMessageCode}, body : RetransmissionRequestMessage ]
        \cup [ tag : {RetransmissionResponseMessageCode}, body : RetransmissionResponseMessage ]
        \cup [ tag : {SpinRequestMessageCode}, body : SpinRequestMessage ]
        \cup [ tag : {SpinResponseMessageCode}, body : SpinResponseMessage ]
        \cup [ tag : {EnhancedSpinRequestMessageCode}, body : EnhancedSpinRequestMessage ]
        \cup [ tag : {EnhancedSpinResponseMessageCode}, body : EnhancedSpinResponseMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : HeartbeatMessage ]

EncodePayload(message) ==
    CASE message.tag = StartOfSpinMessageCode -> EncodeStartOfSpinMessage(message.body)
      [] message.tag = EndOfSpinMessageCode -> EncodeEndOfSpinMessage(message.body)
      [] message.tag = TradingSessionMessageCode -> EncodeTradingSessionMessage(message.body)
      [] message.tag = SecurityMessageCode -> EncodeSecurityMessage(message.body)
      [] message.tag = OrderAddMessageCode -> EncodeOrderAddMessage(message.body)
      [] message.tag = OrderUpdateMessageCode -> EncodeOrderUpdateMessage(message.body)
      [] message.tag = OrderDeleteMessageCode -> EncodeOrderDeleteMessage(message.body)
      [] message.tag = OrderExecutionMessageCode -> EncodeOrderExecutionMessage(message.body)
      [] message.tag = OrderExecutionWithPriceMessageCode -> EncodeOrderExecutionWithPriceMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = TopOfBookMessageCode -> EncodeTopOfBookMessage(message.body)
      [] message.tag = ImbalanceMessageCode -> EncodeImbalanceMessage(message.body)
      [] message.tag = SystemRecoveryEventMessageCode -> EncodeSystemRecoveryEventMessage(message.body)
      [] message.tag = LoginRequestMessageCode -> EncodeLoginRequestMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = RetransmissionRequestMessageCode -> EncodeRetransmissionRequestMessage(message.body)
      [] message.tag = RetransmissionResponseMessageCode -> EncodeRetransmissionResponseMessage(message.body)
      [] message.tag = SpinRequestMessageCode -> EncodeSpinRequestMessage(message.body)
      [] message.tag = SpinResponseMessageCode -> EncodeSpinResponseMessage(message.body)
      [] message.tag = EnhancedSpinRequestMessageCode -> EncodeEnhancedSpinRequestMessage(message.body)
      [] message.tag = EnhancedSpinResponseMessageCode -> EncodeEnhancedSpinResponseMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> EncodeHeartbeatMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfSpinMessageCode -> DecodeStartOfSpinMessage(bytes)
              [] tag = EndOfSpinMessageCode -> DecodeEndOfSpinMessage(bytes)
              [] tag = TradingSessionMessageCode -> DecodeTradingSessionMessage(bytes)
              [] tag = SecurityMessageCode -> DecodeSecurityMessage(bytes)
              [] tag = OrderAddMessageCode -> DecodeOrderAddMessage(bytes)
              [] tag = OrderUpdateMessageCode -> DecodeOrderUpdateMessage(bytes)
              [] tag = OrderDeleteMessageCode -> DecodeOrderDeleteMessage(bytes)
              [] tag = OrderExecutionMessageCode -> DecodeOrderExecutionMessage(bytes)
              [] tag = OrderExecutionWithPriceMessageCode -> DecodeOrderExecutionWithPriceMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = TopOfBookMessageCode -> DecodeTopOfBookMessage(bytes)
              [] tag = ImbalanceMessageCode -> DecodeImbalanceMessage(bytes)
              [] tag = SystemRecoveryEventMessageCode -> DecodeSystemRecoveryEventMessage(bytes)
              [] tag = LoginRequestMessageCode -> DecodeLoginRequestMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = RetransmissionRequestMessageCode -> DecodeRetransmissionRequestMessage(bytes)
              [] tag = RetransmissionResponseMessageCode -> DecodeRetransmissionResponseMessage(bytes)
              [] tag = SpinRequestMessageCode -> DecodeSpinRequestMessage(bytes)
              [] tag = SpinResponseMessageCode -> DecodeSpinResponseMessage(bytes)
              [] tag = EnhancedSpinRequestMessageCode -> DecodeEnhancedSpinRequestMessage(bytes)
              [] tag = EnhancedSpinResponseMessageCode -> DecodeEnhancedSpinResponseMessage(bytes)
              [] tag = HeartbeatMessageCode -> DecodeHeartbeatMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> StartOfSpinMessageCode, body |-> ZeroStartOfSpinMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> StartOfSpinMessageCode, body |-> one] : one \in CheckedStartOfSpinMessage }
        \cup { [tag |-> EndOfSpinMessageCode, body |-> one] : one \in CheckedEndOfSpinMessage }
        \cup { [tag |-> TradingSessionMessageCode, body |-> one] : one \in CheckedTradingSessionMessage }
        \cup { [tag |-> SecurityMessageCode, body |-> one] : one \in CheckedSecurityMessage }
        \cup { [tag |-> OrderAddMessageCode, body |-> one] : one \in CheckedOrderAddMessage }
        \cup { [tag |-> OrderUpdateMessageCode, body |-> one] : one \in CheckedOrderUpdateMessage }
        \cup { [tag |-> OrderDeleteMessageCode, body |-> one] : one \in CheckedOrderDeleteMessage }
        \cup { [tag |-> OrderExecutionMessageCode, body |-> one] : one \in CheckedOrderExecutionMessage }
        \cup { [tag |-> OrderExecutionWithPriceMessageCode, body |-> one] : one \in CheckedOrderExecutionWithPriceMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> TopOfBookMessageCode, body |-> one] : one \in CheckedTopOfBookMessage }
        \cup { [tag |-> ImbalanceMessageCode, body |-> one] : one \in CheckedImbalanceMessage }
        \cup { [tag |-> SystemRecoveryEventMessageCode, body |-> one] : one \in CheckedSystemRecoveryEventMessage }
        \cup { [tag |-> LoginRequestMessageCode, body |-> one] : one \in CheckedLoginRequestMessage }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> RetransmissionRequestMessageCode, body |-> one] : one \in CheckedRetransmissionRequestMessage }
        \cup { [tag |-> RetransmissionResponseMessageCode, body |-> one] : one \in CheckedRetransmissionResponseMessage }
        \cup { [tag |-> SpinRequestMessageCode, body |-> one] : one \in CheckedSpinRequestMessage }
        \cup { [tag |-> SpinResponseMessageCode, body |-> one] : one \in CheckedSpinResponseMessage }
        \cup { [tag |-> EnhancedSpinRequestMessageCode, body |-> one] : one \in CheckedEnhancedSpinRequestMessage }
        \cup { [tag |-> EnhancedSpinResponseMessageCode, body |-> one] : one \in CheckedEnhancedSpinResponseMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> one] : one \in CheckedHeartbeatMessage }

(***************************************************************************)
(* Message, framed by Message Size                                         *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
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

(* As many Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMessageAll(_)
ReadMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> StartOfSpinMessageCode, body |-> ZeroStartOfSpinMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfSpinMessageCode, body |-> ZeroEndOfSpinMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingSessionMessageCode, body |-> ZeroTradingSessionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityMessageCode, body |-> ZeroSecurityMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderAddMessageCode, body |-> ZeroOrderAddMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderUpdateMessageCode, body |-> ZeroOrderUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderDeleteMessageCode, body |-> ZeroOrderDeleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutionMessageCode, body |-> ZeroOrderExecutionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutionWithPriceMessageCode, body |-> ZeroOrderExecutionWithPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TopOfBookMessageCode, body |-> ZeroTopOfBookMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ImbalanceMessageCode, body |-> ZeroImbalanceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemRecoveryEventMessageCode, body |-> ZeroSystemRecoveryEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionRequestMessageCode, body |-> ZeroRetransmissionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionResponseMessageCode, body |-> ZeroRetransmissionResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinRequestMessageCode, body |-> ZeroSpinRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SpinResponseMessageCode, body |-> ZeroSpinResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EnhancedSpinRequestMessageCode, body |-> ZeroEnhancedSpinRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EnhancedSpinResponseMessageCode, body |-> ZeroEnhancedSpinResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> ZeroHeartbeatMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ message : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET message == ReadMessageAll(bytes) IN IF ~message.ok THEN Fail ELSE
    Ok([ message |-> message.value ], message.rest)

ZeroPacket ==
    [ message |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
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

(* Every Start Of Spin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStartOfSpinMessage ==
    \A message \in CheckedStartOfSpinMessage :
        LET read == DecodeStartOfSpinMessage(EncodeStartOfSpinMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Spin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSpinMessage ==
    \A message \in CheckedEndOfSpinMessage :
        LET read == DecodeEndOfSpinMessage(EncodeEndOfSpinMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Session Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionMessage ==
    \A message \in CheckedTradingSessionMessage :
        LET read == DecodeTradingSessionMessage(EncodeTradingSessionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityMessage ==
    \A message \in CheckedSecurityMessage :
        LET read == DecodeSecurityMessage(EncodeSecurityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Add Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAddMessage ==
    \A message \in CheckedOrderAddMessage :
        LET read == DecodeOrderAddMessage(EncodeOrderAddMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderUpdateMessage ==
    \A message \in CheckedOrderUpdateMessage :
        LET read == DecodeOrderUpdateMessage(EncodeOrderUpdateMessage(message))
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

(* Every Order Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutionMessage ==
    \A message \in CheckedOrderExecutionMessage :
        LET read == DecodeOrderExecutionMessage(EncodeOrderExecutionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Execution With Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutionWithPriceMessage ==
    \A message \in CheckedOrderExecutionWithPriceMessage :
        LET read == DecodeOrderExecutionWithPriceMessage(EncodeOrderExecutionWithPriceMessage(message))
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

(* Every Top Of Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTopOfBookMessage ==
    \A message \in CheckedTopOfBookMessage :
        LET read == DecodeTopOfBookMessage(EncodeTopOfBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Imbalance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripImbalanceMessage ==
    \A message \in CheckedImbalanceMessage :
        LET read == DecodeImbalanceMessage(EncodeImbalanceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Recovery Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemRecoveryEventMessage ==
    \A message \in CheckedSystemRecoveryEventMessage :
        LET read == DecodeSystemRecoveryEventMessage(EncodeSystemRecoveryEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRequestMessage ==
    \A message \in CheckedLoginRequestMessage :
        LET read == DecodeLoginRequestMessage(EncodeLoginRequestMessage(message))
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

(* Every Retransmission Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionRequestMessage ==
    \A message \in CheckedRetransmissionRequestMessage :
        LET read == DecodeRetransmissionRequestMessage(EncodeRetransmissionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionResponseMessage ==
    \A message \in CheckedRetransmissionResponseMessage :
        LET read == DecodeRetransmissionResponseMessage(EncodeRetransmissionResponseMessage(message))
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

(* Every Enhanced Spin Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEnhancedSpinRequestMessage ==
    \A message \in CheckedEnhancedSpinRequestMessage :
        LET read == DecodeEnhancedSpinRequestMessage(EncodeEnhancedSpinRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Enhanced Spin Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEnhancedSpinResponseMessage ==
    \A message \in CheckedEnhancedSpinResponseMessage :
        LET read == DecodeEnhancedSpinResponseMessage(EncodeEnhancedSpinResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatMessage ==
    \A message \in CheckedHeartbeatMessage :
        LET read == DecodeHeartbeatMessage(EncodeHeartbeatMessage(message))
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

(* Message Size is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* Start Of Spin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStartOfSpinMessage ==
    << [ value |-> [ spinType           |-> Placed(1, 1),
                     spinStartTimeMilli |-> Placed(2, 8),
                     spinLastSeqNum     |-> Placed(10, 4) ],
         sent  |-> Placed(1, 13) ] >>

(* Start Of Spin Message writes every byte where the model places it, and reads it from there *)
LayoutStartOfSpinMessage ==
    \A at \in DOMAIN LaidStartOfSpinMessage :
        LET laid == LaidStartOfSpinMessage[at]
            read == DecodeStartOfSpinMessage(laid.sent)
        IN  /\ EncodeStartOfSpinMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Spin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfSpinMessage ==
    << [ value |-> [ spinType         |-> Placed(1, 1),
                     spinMsgCt        |-> Placed(2, 4),
                     spinEndTimeMilli |-> Placed(6, 8),
                     spinLastSeqNum   |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* End Of Spin Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfSpinMessage ==
    \A at \in DOMAIN LaidEndOfSpinMessage :
        LET laid == LaidEndOfSpinMessage[at]
            read == DecodeEndOfSpinMessage(laid.sent)
        IN  /\ EncodeEndOfSpinMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionMessage ==
    << [ value |-> [ sessionTime    |-> Placed(1, 8),
                     tradingSession |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Trading Session Message writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionMessage ==
    \A at \in DOMAIN LaidTradingSessionMessage :
        LET laid == LaidTradingSessionMessage[at]
            read == DecodeTradingSessionMessage(laid.sent)
        IN  /\ EncodeTradingSessionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityMessage ==
    << [ value |-> [ symbol          |-> Placed(1, 14),
                     lastUpdateMilli |-> Placed(15, 8),
                     securityAction  |-> Placed(23, 1),
                     assetClass      |-> Placed(24, 1),
                     securityId      |-> Placed(25, 4),
                     securityFlags   |-> Placed(29, 2),
                     tier            |-> Placed(31, 1),
                     reportingStatus |-> Placed(32, 1),
                     securityStatus  |-> Placed(33, 1) ],
         sent  |-> Placed(1, 33) ] >>

(* Security Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityMessage ==
    \A at \in DOMAIN LaidSecurityMessage :
        LET laid == LaidSecurityMessage[at]
            read == DecodeSecurityMessage(laid.sent)
        IN  /\ EncodeSecurityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Add Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAddMessage ==
    << [ value |-> [ time          |-> Placed(1, 4),
                     orderId       |-> Placed(5, 14),
                     sideIndicator |-> Placed(19, 1),
                     quantity      |-> Placed(20, 4),
                     symbol        |-> Placed(24, 14),
                     price         |-> Placed(38, 8),
                     firmId        |-> Placed(46, 4),
                     unsolicited   |-> Placed(50, 1),
                     orderFlags    |-> Placed(51, 2) ],
         sent  |-> Placed(1, 52) ] >>

(* Order Add Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAddMessage ==
    \A at \in DOMAIN LaidOrderAddMessage :
        LET laid == LaidOrderAddMessage[at]
            read == DecodeOrderAddMessage(laid.sent)
        IN  /\ EncodeOrderAddMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderUpdateMessage ==
    << [ value |-> [ time       |-> Placed(1, 4),
                     orderId    |-> Placed(5, 14),
                     quantity   |-> Placed(19, 4),
                     price      |-> Placed(23, 8),
                     orderFlags |-> Placed(31, 2) ],
         sent  |-> Placed(1, 32) ] >>

(* Order Update Message writes every byte where the model places it, and reads it from there *)
LayoutOrderUpdateMessage ==
    \A at \in DOMAIN LaidOrderUpdateMessage :
        LET laid == LaidOrderUpdateMessage[at]
            read == DecodeOrderUpdateMessage(laid.sent)
        IN  /\ EncodeOrderUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderDeleteMessage ==
    << [ value |-> [ time    |-> Placed(1, 4),
                     orderId |-> Placed(5, 14) ],
         sent  |-> Placed(1, 18) ] >>

(* Order Delete Message writes every byte where the model places it, and reads it from there *)
LayoutOrderDeleteMessage ==
    \A at \in DOMAIN LaidOrderDeleteMessage :
        LET laid == LaidOrderDeleteMessage[at]
            read == DecodeOrderDeleteMessage(laid.sent)
        IN  /\ EncodeOrderDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutionMessage ==
    << [ value |-> [ time              |-> Placed(1, 4),
                     orderId           |-> Placed(5, 14),
                     executedQuantity  |-> Placed(19, 4),
                     remainingQuantity |-> Placed(23, 4),
                     executionId       |-> Placed(27, 8) ],
         sent  |-> Placed(1, 34) ] >>

(* Order Execution Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutionMessage ==
    \A at \in DOMAIN LaidOrderExecutionMessage :
        LET laid == LaidOrderExecutionMessage[at]
            read == DecodeOrderExecutionMessage(laid.sent)
        IN  /\ EncodeOrderExecutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Execution With Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutionWithPriceMessage ==
    << [ value |-> [ time              |-> Placed(1, 4),
                     orderId           |-> Placed(5, 14),
                     executedQuantity  |-> Placed(19, 4),
                     remainingQuantity |-> Placed(23, 4),
                     executionId       |-> Placed(27, 8),
                     price             |-> Placed(35, 8) ],
         sent  |-> Placed(1, 42) ] >>

(* Order Execution With Price Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutionWithPriceMessage ==
    \A at \in DOMAIN LaidOrderExecutionWithPriceMessage :
        LET laid == LaidOrderExecutionWithPriceMessage[at]
            read == DecodeOrderExecutionWithPriceMessage(laid.sent)
        IN  /\ EncodeOrderExecutionWithPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ time                |-> Placed(1, 4),
                     sideIndicator       |-> Placed(5, 1),
                     quantity            |-> Placed(6, 4),
                     symbol              |-> Placed(10, 14),
                     price               |-> Placed(24, 8),
                     executionId         |-> Placed(32, 8),
                     reservedBinaryLong8 |-> Placed(40, 8) ],
         sent  |-> Placed(1, 47) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Top Of Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTopOfBookMessage ==
    << [ value |-> [ time        |-> Placed(1, 4),
                     symbol      |-> Placed(5, 14),
                     askPrice    |-> Placed(19, 8),
                     askVolume   |-> Placed(27, 4),
                     bidPrice    |-> Placed(31, 8),
                     bidVolume   |-> Placed(39, 4),
                     unsolicited |-> Placed(43, 1) ],
         sent  |-> Placed(1, 43) ] >>

(* Top Of Book Message writes every byte where the model places it, and reads it from there *)
LayoutTopOfBookMessage ==
    \A at \in DOMAIN LaidTopOfBookMessage :
        LET laid == LaidTopOfBookMessage[at]
            read == DecodeTopOfBookMessage(laid.sent)
        IN  /\ EncodeTopOfBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Imbalance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidImbalanceMessage ==
    << [ value |-> [ time                           |-> Placed(1, 4),
                     symbol                         |-> Placed(5, 14),
                     currentInsidePairedShares      |-> Placed(19, 4),
                     currentInsideClosingPrice      |-> Placed(23, 8),
                     currentInsideImbalanceQuantity |-> Placed(31, 4),
                     currentInsideImbalanceSide     |-> Placed(35, 1),
                     fullClosingPrice               |-> Placed(36, 8),
                     ocioOnlyClosingPrice           |-> Placed(44, 8),
                     mocSharesUnmatched             |-> Placed(52, 1) ],
         sent  |-> Placed(1, 52) ] >>

(* Imbalance Message writes every byte where the model places it, and reads it from there *)
LayoutImbalanceMessage ==
    \A at \in DOMAIN LaidImbalanceMessage :
        LET laid == LaidImbalanceMessage[at]
            read == DecodeImbalanceMessage(laid.sent)
        IN  /\ EncodeImbalanceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Recovery Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemRecoveryEventMessage ==
    << [ value |-> [ deprecated         |-> Placed(1, 4),
                     recoveryType       |-> Placed(5, 1),
                     nextSequenceNumber |-> Placed(6, 4),
                     recoveryStartTime  |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* System Recovery Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemRecoveryEventMessage ==
    \A at \in DOMAIN LaidSystemRecoveryEventMessage :
        LET laid == LaidSystemRecoveryEventMessage[at]
            read == DecodeSystemRecoveryEventMessage(laid.sent)
        IN  /\ EncodeSystemRecoveryEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRequestMessage ==
    << [ value |-> [ userId   |-> Placed(1, 16),
                     password |-> Placed(17, 16) ],
         sent  |-> Placed(1, 32) ] >>

(* Login Request Message writes every byte where the model places it, and reads it from there *)
LayoutLoginRequestMessage ==
    \A at \in DOMAIN LaidLoginRequestMessage :
        LET laid == LaidLoginRequestMessage[at]
            read == DecodeLoginRequestMessage(laid.sent)
        IN  /\ EncodeLoginRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponseMessage ==
    << [ value |-> [ userId      |-> Placed(1, 16),
                     loginStatus |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionRequestMessage ==
    << [ value |-> [ startSequence    |-> Placed(1, 4),
                     numberOfMessages |-> Placed(5, 4),
                     retranViaTcp     |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Retransmission Request Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionRequestMessage ==
    \A at \in DOMAIN LaidRetransmissionRequestMessage :
        LET laid == LaidRetransmissionRequestMessage[at]
            read == DecodeRetransmissionRequestMessage(laid.sent)
        IN  /\ EncodeRetransmissionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionResponseMessage ==
    << [ value |-> [ startSequence        |-> Placed(1, 4),
                     numberOfMessages     |-> Placed(5, 4),
                     retransmissionStatus |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Retransmission Response Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionResponseMessage ==
    \A at \in DOMAIN LaidRetransmissionResponseMessage :
        LET laid == LaidRetransmissionResponseMessage[at]
            read == DecodeRetransmissionResponseMessage(laid.sent)
        IN  /\ EncodeRetransmissionResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Spin Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSpinRequestMessage ==
    << [ value |-> [ clientIdentifier |-> Placed(1, 4) ],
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
    << [ value |-> [ clientIdentifier |-> Placed(1, 4),
                     spinStatus       |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Spin Response Message writes every byte where the model places it, and reads it from there *)
LayoutSpinResponseMessage ==
    \A at \in DOMAIN LaidSpinResponseMessage :
        LET laid == LaidSpinResponseMessage[at]
            read == DecodeSpinResponseMessage(laid.sent)
        IN  /\ EncodeSpinResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enhanced Spin Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEnhancedSpinRequestMessage ==
    << [ value |-> [ clientIdentifier |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Enhanced Spin Request Message writes every byte where the model places it, and reads it from there *)
LayoutEnhancedSpinRequestMessage ==
    \A at \in DOMAIN LaidEnhancedSpinRequestMessage :
        LET laid == LaidEnhancedSpinRequestMessage[at]
            read == DecodeEnhancedSpinRequestMessage(laid.sent)
        IN  /\ EncodeEnhancedSpinRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Enhanced Spin Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEnhancedSpinResponseMessage ==
    << [ value |-> [ clientIdentifier   |-> Placed(1, 4),
                     enhancedSpinStatus |-> Placed(5, 1),
                     lastSeqNum         |-> Placed(6, 4) ],
         sent  |-> Placed(1, 9) ] >>

(* Enhanced Spin Response Message writes every byte where the model places it, and reads it from there *)
LayoutEnhancedSpinResponseMessage ==
    \A at \in DOMAIN LaidEnhancedSpinResponseMessage :
        LET laid == LaidEnhancedSpinResponseMessage[at]
            read == DecodeEnhancedSpinResponseMessage(laid.sent)
        IN  /\ EncodeEnhancedSpinResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Message laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatMessage ==
    << [ value |-> [ clientIdentifier |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Heartbeat Message writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatMessage ==
    \A at \in DOMAIN LaidHeartbeatMessage :
        LET laid == LaidHeartbeatMessage[at]
            read == DecodeHeartbeatMessage(laid.sent)
        IN  /\ EncodeHeartbeatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> StartOfSpinMessageCode, body |-> LaidStartOfSpinMessage[1].value] ],
         sent  |-> <<0, 16, 11>> \o LaidStartOfSpinMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EndOfSpinMessageCode, body |-> LaidEndOfSpinMessage[1].value] ],
         sent  |-> <<0, 20, 12>> \o LaidEndOfSpinMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingSessionMessageCode, body |-> LaidTradingSessionMessage[1].value] ],
         sent  |-> <<0, 12, 20>> \o LaidTradingSessionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityMessageCode, body |-> LaidSecurityMessage[1].value] ],
         sent  |-> <<0, 36, 9>> \o LaidSecurityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderAddMessageCode, body |-> LaidOrderAddMessage[1].value] ],
         sent  |-> <<0, 55, 21>> \o LaidOrderAddMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderUpdateMessageCode, body |-> LaidOrderUpdateMessage[1].value] ],
         sent  |-> <<0, 35, 22>> \o LaidOrderUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderDeleteMessageCode, body |-> LaidOrderDeleteMessage[1].value] ],
         sent  |-> <<0, 21, 23>> \o LaidOrderDeleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutionMessageCode, body |-> LaidOrderExecutionMessage[1].value] ],
         sent  |-> <<0, 37, 24>> \o LaidOrderExecutionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutionWithPriceMessageCode, body |-> LaidOrderExecutionWithPriceMessage[1].value] ],
         sent  |-> <<0, 45, 25>> \o LaidOrderExecutionWithPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<0, 50, 26>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TopOfBookMessageCode, body |-> LaidTopOfBookMessage[1].value] ],
         sent  |-> <<0, 46, 27>> \o LaidTopOfBookMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ImbalanceMessageCode, body |-> LaidImbalanceMessage[1].value] ],
         sent  |-> <<0, 55, 28>> \o LaidImbalanceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SystemRecoveryEventMessageCode, body |-> LaidSystemRecoveryEventMessage[1].value] ],
         sent  |-> <<0, 20, 74>> \o LaidSystemRecoveryEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginRequestMessageCode, body |-> LaidLoginRequestMessage[1].value] ],
         sent  |-> <<0, 35, 108>> \o LaidLoginRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value] ],
         sent  |-> <<0, 20, 97>> \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionRequestMessageCode, body |-> LaidRetransmissionRequestMessage[1].value] ],
         sent  |-> <<0, 12, 114>> \o LaidRetransmissionRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionResponseMessageCode, body |-> LaidRetransmissionResponseMessage[1].value] ],
         sent  |-> <<0, 12, 98>> \o LaidRetransmissionResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinRequestMessageCode, body |-> LaidSpinRequestMessage[1].value] ],
         sent  |-> <<0, 7, 115>> \o LaidSpinRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SpinResponseMessageCode, body |-> LaidSpinResponseMessage[1].value] ],
         sent  |-> <<0, 8, 99>> \o LaidSpinResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EnhancedSpinRequestMessageCode, body |-> LaidEnhancedSpinRequestMessage[1].value] ],
         sent  |-> <<0, 7, 116>> \o LaidEnhancedSpinRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EnhancedSpinResponseMessageCode, body |-> LaidEnhancedSpinResponseMessage[1].value] ],
         sent  |-> <<0, 12, 100>> \o LaidEnhancedSpinResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> HeartbeatMessageCode, body |-> LaidHeartbeatMessage[1].value] ],
         sent  |-> <<0, 7, 104>> \o LaidHeartbeatMessage[1].sent ] >>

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
    << [ value |-> [ message |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

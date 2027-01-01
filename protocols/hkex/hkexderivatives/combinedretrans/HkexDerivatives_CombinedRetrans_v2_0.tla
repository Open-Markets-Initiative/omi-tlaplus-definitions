--------------- MODULE HkexDerivatives_CombinedRetrans_v2_0 ----------------
(***************************************************************************)
(* Hong Kong Exchanges and Clearing Orion Market Data Derivatives Combined *)
(* Retransmission v2.0                                                     *)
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
(* Note: a Compression Mode of any value but 1 says nothing transformed    *)
(* Message Buffer, which is then read as it stands.                        *)
(*                                                                         *)
(* Note: Message Buffer untransformed is as many Message as Msg Count      *)
(* says, which is read beside the flag and handed to the choice: the count *)
(* says how many the bytes hold, and transformed they hold a run no        *)
(* reading of them states, so it is carried rather than written from the   *)
(* run.                                                                    *)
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
(* Message Buffer                                                          *)
(***************************************************************************)

MessageBufferZlib ==
    [ transformed : SampleBytes ]

EncodeMessageBufferZlib(message) ==
    message.transformed

DecodeMessageBufferZlib(bytes) ==
    LET transformed == Ok(bytes, << >>) IN IF ~transformed.ok THEN Fail ELSE
    Ok([ transformed |-> transformed.value ], transformed.rest)

ZeroMessageBufferZlib ==
    [ transformed |-> << >> ]

(* Message Buffer at zero, then each field in turn at the values it is checked at *)
CheckedMessageBufferZlib ==
    { ZeroMessageBufferZlib }
        \cup { [ZeroMessageBufferZlib EXCEPT !.transformed = one] : one \in SampleBytes }

(***************************************************************************)
(* Add Order: 32 bytes                                                     *)
(***************************************************************************)

AddOrder ==
    [ orderbookId       : Sample(4),
      orderId           : Sample(8),
      price             : Sample(8),
      quantity          : Sample(4),
      side              : Sample(1),
      lotType           : Sample(1),
      orderType         : Sample(1),
      orderBookPosition : Sample(4),
      filler1           : Sample(1) ]

EncodeAddOrder(message) ==
    message.orderbookId
        \o message.orderId
        \o message.price
        \o message.quantity
        \o message.side
        \o message.lotType
        \o message.orderType
        \o message.orderBookPosition
        \o message.filler1

DecodeAddOrder(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET side == ReadBytes(quantity.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET lotType == ReadBytes(side.rest, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET orderType == ReadBytes(lotType.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET orderBookPosition == ReadBytes(orderType.rest, 4) IN IF ~orderBookPosition.ok THEN Fail ELSE
    LET filler1 == ReadBytes(orderBookPosition.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ orderbookId       |-> orderbookId.value,
         orderId           |-> orderId.value,
         price             |-> price.value,
         quantity          |-> quantity.value,
         side              |-> side.value,
         lotType           |-> lotType.value,
         orderType         |-> orderType.value,
         orderBookPosition |-> orderBookPosition.value,
         filler1           |-> filler1.value ], filler1.rest)

ZeroAddOrder ==
    [ orderbookId       |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 8 |-> 0],
      quantity          |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      lotType           |-> [i \in 1 .. 1 |-> 0],
      orderType         |-> [i \in 1 .. 1 |-> 0],
      orderBookPosition |-> [i \in 1 .. 4 |-> 0],
      filler1           |-> [i \in 1 .. 1 |-> 0] ]

(* Add Order at zero, then each field in turn at the values it is checked at *)
CheckedAddOrder ==
    { ZeroAddOrder }
        \cup { [ZeroAddOrder EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrder EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrder EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAddOrder EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroAddOrder EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrder EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrder EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrder EXCEPT !.orderBookPosition = one] : one \in Sample(4) }
        \cup { [ZeroAddOrder EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Aggregate Implied Order: 22 bytes                                       *)
(***************************************************************************)

AggregateImpliedOrder ==
    [ orderbookId     : Sample(4),
      impliedPrice    : Sample(8),
      impliedQuantity : Sample(8),
      side            : Sample(1),
      filler1         : Sample(1) ]

EncodeAggregateImpliedOrder(message) ==
    message.orderbookId
        \o message.impliedPrice
        \o message.impliedQuantity
        \o message.side
        \o message.filler1

DecodeAggregateImpliedOrder(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET impliedPrice == ReadBytes(orderbookId.rest, 8) IN IF ~impliedPrice.ok THEN Fail ELSE
    LET impliedQuantity == ReadBytes(impliedPrice.rest, 8) IN IF ~impliedQuantity.ok THEN Fail ELSE
    LET side == ReadBytes(impliedQuantity.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET filler1 == ReadBytes(side.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ orderbookId     |-> orderbookId.value,
         impliedPrice    |-> impliedPrice.value,
         impliedQuantity |-> impliedQuantity.value,
         side            |-> side.value,
         filler1         |-> filler1.value ], filler1.rest)

ZeroAggregateImpliedOrder ==
    [ orderbookId     |-> [i \in 1 .. 4 |-> 0],
      impliedPrice    |-> [i \in 1 .. 8 |-> 0],
      impliedQuantity |-> [i \in 1 .. 8 |-> 0],
      side            |-> [i \in 1 .. 1 |-> 0],
      filler1         |-> [i \in 1 .. 1 |-> 0] ]

(* Aggregate Implied Order at zero, then each field in turn at the values it is checked at *)
CheckedAggregateImpliedOrder ==
    { ZeroAggregateImpliedOrder }
        \cup { [ZeroAggregateImpliedOrder EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroAggregateImpliedOrder EXCEPT !.impliedPrice = one] : one \in Sample(8) }
        \cup { [ZeroAggregateImpliedOrder EXCEPT !.impliedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroAggregateImpliedOrder EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAggregateImpliedOrder EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Book Entry: 24 bytes                                                    *)
(***************************************************************************)

BookEntry ==
    [ aggregateQuantity : Sample(8),
      price             : Sample(8),
      numberOfOrders    : Sample(4),
      side              : Sample(1),
      filler1           : Sample(1),
      priceLevel        : Sample(1),
      updateAction      : Sample(1) ]

EncodeBookEntry(message) ==
    message.aggregateQuantity
        \o message.price
        \o message.numberOfOrders
        \o message.side
        \o message.filler1
        \o message.priceLevel
        \o message.updateAction

DecodeBookEntry(bytes) ==
    LET aggregateQuantity == ReadBytes(bytes, 8) IN IF ~aggregateQuantity.ok THEN Fail ELSE
    LET price == ReadBytes(aggregateQuantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(price.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET side == ReadBytes(numberOfOrders.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET filler1 == ReadBytes(side.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET priceLevel == ReadBytes(filler1.rest, 1) IN IF ~priceLevel.ok THEN Fail ELSE
    LET updateAction == ReadBytes(priceLevel.rest, 1) IN IF ~updateAction.ok THEN Fail ELSE
    Ok([ aggregateQuantity |-> aggregateQuantity.value,
         price             |-> price.value,
         numberOfOrders    |-> numberOfOrders.value,
         side              |-> side.value,
         filler1           |-> filler1.value,
         priceLevel        |-> priceLevel.value,
         updateAction      |-> updateAction.value ], updateAction.rest)

ZeroBookEntry ==
    [ aggregateQuantity |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 8 |-> 0],
      numberOfOrders    |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      filler1           |-> [i \in 1 .. 1 |-> 0],
      priceLevel        |-> [i \in 1 .. 1 |-> 0],
      updateAction      |-> [i \in 1 .. 1 |-> 0] ]

(* Book Entry at zero, then each field in turn at the values it is checked at *)
CheckedBookEntry ==
    { ZeroBookEntry }
        \cup { [ZeroBookEntry EXCEPT !.aggregateQuantity = one] : one \in Sample(8) }
        \cup { [ZeroBookEntry EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroBookEntry EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroBookEntry EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroBookEntry EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroBookEntry EXCEPT !.priceLevel = one] : one \in Sample(1) }
        \cup { [ZeroBookEntry EXCEPT !.updateAction = one] : one \in Sample(1) }

(* A run of Book Entry, written one after another *)
RECURSIVE EncodeBookEntryList(_)
EncodeBookEntryList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBookEntry(Head(messages)) \o EncodeBookEntryList(Tail(messages))

(* As many Book Entry as the field that counts them says *)
RECURSIVE ReadBookEntryList(_, _)
ReadBookEntryList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBookEntry(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBookEntryList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Book Entry of each kind, for the lists that carry them *)
OneBookEntry == { ZeroBookEntry }

(***************************************************************************)
(* Aggregate Order Book Update Message                                     *)
(***************************************************************************)

AggregateOrderBookUpdateMessage ==
    [ orderbookId : Sample(4),
      filler3     : Sample(3),
      bookEntry   : SampleLists(OneBookEntry) ]

EncodeAggregateOrderBookUpdateMessage(message) ==
    message.orderbookId
        \o message.filler3
        \o EncodeUIntBE(Len(message.bookEntry), 1)
        \o EncodeBookEntryList(message.bookEntry)

DecodeAggregateOrderBookUpdateMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET filler3 == ReadBytes(orderbookId.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET noEntries == ReadUIntBE(filler3.rest, 1) IN IF ~noEntries.ok THEN Fail ELSE
    LET bookEntry == ReadBookEntryList(noEntries.rest, noEntries.value) IN IF ~bookEntry.ok THEN Fail ELSE
    Ok([ orderbookId |-> orderbookId.value,
         filler3     |-> filler3.value,
         bookEntry   |-> bookEntry.value ], bookEntry.rest)

ZeroAggregateOrderBookUpdateMessage ==
    [ orderbookId |-> [i \in 1 .. 4 |-> 0],
      filler3     |-> [i \in 1 .. 3 |-> 0],
      bookEntry   |-> << >> ]

(* Aggregate Order Book Update Message at zero, then each field in turn at the values it is checked at *)
CheckedAggregateOrderBookUpdateMessage ==
    { ZeroAggregateOrderBookUpdateMessage }
        \cup { [ZeroAggregateOrderBookUpdateMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroAggregateOrderBookUpdateMessage EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroAggregateOrderBookUpdateMessage EXCEPT !.bookEntry = one] : one \in SampleLists(OneBookEntry) }

(***************************************************************************)
(* Calculated Opening Price Message: 24 bytes                              *)
(***************************************************************************)

CalculatedOpeningPriceMessage ==
    [ orderbookId               : Sample(4),
      calculatedOpeningPrice    : Sample(8),
      filler4                   : Sample(4),
      calculatedOpeningQuantity : Sample(8) ]

EncodeCalculatedOpeningPriceMessage(message) ==
    message.orderbookId
        \o message.calculatedOpeningPrice
        \o message.filler4
        \o message.calculatedOpeningQuantity

DecodeCalculatedOpeningPriceMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET calculatedOpeningPrice == ReadBytes(orderbookId.rest, 8) IN IF ~calculatedOpeningPrice.ok THEN Fail ELSE
    LET filler4 == ReadBytes(calculatedOpeningPrice.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET calculatedOpeningQuantity == ReadBytes(filler4.rest, 8) IN IF ~calculatedOpeningQuantity.ok THEN Fail ELSE
    Ok([ orderbookId               |-> orderbookId.value,
         calculatedOpeningPrice    |-> calculatedOpeningPrice.value,
         filler4                   |-> filler4.value,
         calculatedOpeningQuantity |-> calculatedOpeningQuantity.value ], calculatedOpeningQuantity.rest)

ZeroCalculatedOpeningPriceMessage ==
    [ orderbookId               |-> [i \in 1 .. 4 |-> 0],
      calculatedOpeningPrice    |-> [i \in 1 .. 8 |-> 0],
      filler4                   |-> [i \in 1 .. 4 |-> 0],
      calculatedOpeningQuantity |-> [i \in 1 .. 8 |-> 0] ]

(* Calculated Opening Price Message at zero, then each field in turn at the values it is checked at *)
CheckedCalculatedOpeningPriceMessage ==
    { ZeroCalculatedOpeningPriceMessage }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.calculatedOpeningPrice = one] : one \in Sample(8) }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.calculatedOpeningQuantity = one] : one \in Sample(8) }

(***************************************************************************)
(* Sequence Reset: 4 bytes                                                 *)
(***************************************************************************)

SequenceReset ==
    [ newSeqNo : Sample(4) ]

EncodeSequenceReset(message) ==
    message.newSeqNo

DecodeSequenceReset(bytes) ==
    LET newSeqNo == ReadBytes(bytes, 4) IN IF ~newSeqNo.ok THEN Fail ELSE
    Ok([ newSeqNo |-> newSeqNo.value ], newSeqNo.rest)

ZeroSequenceReset ==
    [ newSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Reset at zero, then each field in turn at the values it is checked at *)
CheckedSequenceReset ==
    { ZeroSequenceReset }
        \cup { [ZeroSequenceReset EXCEPT !.newSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Disaster Recovery Signal Message: 4 bytes                               *)
(***************************************************************************)

DisasterRecoverySignalMessage ==
    [ drStatus : Sample(4) ]

EncodeDisasterRecoverySignalMessage(message) ==
    message.drStatus

DecodeDisasterRecoverySignalMessage(bytes) ==
    LET drStatus == ReadBytes(bytes, 4) IN IF ~drStatus.ok THEN Fail ELSE
    Ok([ drStatus |-> drStatus.value ], drStatus.rest)

ZeroDisasterRecoverySignalMessage ==
    [ drStatus |-> [i \in 1 .. 4 |-> 0] ]

(* Disaster Recovery Signal Message at zero, then each field in turn at the values it is checked at *)
CheckedDisasterRecoverySignalMessage ==
    { ZeroDisasterRecoverySignalMessage }
        \cup { [ZeroDisasterRecoverySignalMessage EXCEPT !.drStatus = one] : one \in Sample(4) }

(***************************************************************************)
(* Delete Order: 14 bytes                                                  *)
(***************************************************************************)

DeleteOrder ==
    [ orderbookId : Sample(4),
      orderId     : Sample(8),
      side        : Sample(1),
      filler1     : Sample(1) ]

EncodeDeleteOrder(message) ==
    message.orderbookId
        \o message.orderId
        \o message.side
        \o message.filler1

DecodeDeleteOrder(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET filler1 == ReadBytes(side.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ orderbookId |-> orderbookId.value,
         orderId     |-> orderId.value,
         side        |-> side.value,
         filler1     |-> filler1.value ], filler1.rest)

ZeroDeleteOrder ==
    [ orderbookId |-> [i \in 1 .. 4 |-> 0],
      orderId     |-> [i \in 1 .. 8 |-> 0],
      side        |-> [i \in 1 .. 1 |-> 0],
      filler1     |-> [i \in 1 .. 1 |-> 0] ]

(* Delete Order at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrder ==
    { ZeroDeleteOrder }
        \cup { [ZeroDeleteOrder EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrder EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrder EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrder EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Implied Volatility Message: 8 bytes                                     *)
(***************************************************************************)

ImpliedVolatilityMessage ==
    [ orderbookId       : Sample(4),
      impliedVolatility : Sample(4) ]

EncodeImpliedVolatilityMessage(message) ==
    message.orderbookId
        \o message.impliedVolatility

DecodeImpliedVolatilityMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET impliedVolatility == ReadBytes(orderbookId.rest, 4) IN IF ~impliedVolatility.ok THEN Fail ELSE
    Ok([ orderbookId       |-> orderbookId.value,
         impliedVolatility |-> impliedVolatility.value ], impliedVolatility.rest)

ZeroImpliedVolatilityMessage ==
    [ orderbookId       |-> [i \in 1 .. 4 |-> 0],
      impliedVolatility |-> [i \in 1 .. 4 |-> 0] ]

(* Implied Volatility Message at zero, then each field in turn at the values it is checked at *)
CheckedImpliedVolatilityMessage ==
    { ZeroImpliedVolatilityMessage }
        \cup { [ZeroImpliedVolatilityMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroImpliedVolatilityMessage EXCEPT !.impliedVolatility = one] : one \in Sample(4) }

(***************************************************************************)
(* Market Alert Message: 652 bytes                                         *)
(***************************************************************************)

MarketAlertMessage ==
    [ alertId      : Sample(8),
      source       : Sample(1),
      header       : Sample(320),
      lastFragment : Sample(1),
      priority     : Sample(1),
      noofLines    : 0 .. 255,
      content      : Sample(320) ]

EncodeMarketAlertMessage(message) ==
    message.alertId
        \o message.source
        \o message.header
        \o message.lastFragment
        \o message.priority
        \o EncodeUIntBE(message.noofLines, 1)
        \o message.content

DecodeMarketAlertMessage(bytes) ==
    LET alertId == ReadBytes(bytes, 8) IN IF ~alertId.ok THEN Fail ELSE
    LET source == ReadBytes(alertId.rest, 1) IN IF ~source.ok THEN Fail ELSE
    LET header == ReadBytes(source.rest, 320) IN IF ~header.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(header.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET priority == ReadBytes(lastFragment.rest, 1) IN IF ~priority.ok THEN Fail ELSE
    LET noofLines == ReadUIntBE(priority.rest, 1) IN IF ~noofLines.ok THEN Fail ELSE
    LET content == ReadBytes(noofLines.rest, 320) IN IF ~content.ok THEN Fail ELSE
    Ok([ alertId      |-> alertId.value,
         source       |-> source.value,
         header       |-> header.value,
         lastFragment |-> lastFragment.value,
         priority     |-> priority.value,
         noofLines    |-> noofLines.value,
         content      |-> content.value ], content.rest)

ZeroMarketAlertMessage ==
    [ alertId      |-> [i \in 1 .. 8 |-> 0],
      source       |-> [i \in 1 .. 1 |-> 0],
      header       |-> [i \in 1 .. 320 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      priority     |-> [i \in 1 .. 1 |-> 0],
      noofLines    |-> 0,
      content      |-> [i \in 1 .. 320 |-> 0] ]

(* Market Alert Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketAlertMessage ==
    { ZeroMarketAlertMessage }
        \cup { [ZeroMarketAlertMessage EXCEPT !.alertId = one] : one \in Sample(8) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.source = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.header = one] : one \in Sample(320) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.priority = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.noofLines = one] : one \in {0, 1, 255} }
        \cup { [ZeroMarketAlertMessage EXCEPT !.content = one] : one \in Sample(320) }

(***************************************************************************)
(* Modify Order: 32 bytes                                                  *)
(***************************************************************************)

ModifyOrder ==
    [ orderbookId       : Sample(4),
      orderId           : Sample(8),
      price             : Sample(8),
      quantity          : Sample(4),
      side              : Sample(1),
      filler2           : Sample(2),
      orderType         : Sample(1),
      orderBookPosition : Sample(4) ]

EncodeModifyOrder(message) ==
    message.orderbookId
        \o message.orderId
        \o message.price
        \o message.quantity
        \o message.side
        \o message.filler2
        \o message.orderType
        \o message.orderBookPosition

DecodeModifyOrder(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET side == ReadBytes(quantity.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET filler2 == ReadBytes(side.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET orderType == ReadBytes(filler2.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET orderBookPosition == ReadBytes(orderType.rest, 4) IN IF ~orderBookPosition.ok THEN Fail ELSE
    Ok([ orderbookId       |-> orderbookId.value,
         orderId           |-> orderId.value,
         price             |-> price.value,
         quantity          |-> quantity.value,
         side              |-> side.value,
         filler2           |-> filler2.value,
         orderType         |-> orderType.value,
         orderBookPosition |-> orderBookPosition.value ], orderBookPosition.rest)

ZeroModifyOrder ==
    [ orderbookId       |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 8 |-> 0],
      quantity          |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      filler2           |-> [i \in 1 .. 2 |-> 0],
      orderType         |-> [i \in 1 .. 1 |-> 0],
      orderBookPosition |-> [i \in 1 .. 4 |-> 0] ]

(* Modify Order at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrder ==
    { ZeroModifyOrder }
        \cup { [ZeroModifyOrder EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrder EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrder EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrder EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrder EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrder EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrder EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrder EXCEPT !.orderBookPosition = one] : one \in Sample(4) }

(***************************************************************************)
(* Open Interest Message: 24 bytes                                         *)
(***************************************************************************)

OpenInterestMessage ==
    [ dayIndicator    : Sample(2),
      filler6         : Sample(6),
      orderbookId     : Sample(4),
      settlementPrice : Sample(4),
      grossOi         : Sample(4),
      netOi           : Sample(4) ]

EncodeOpenInterestMessage(message) ==
    message.dayIndicator
        \o message.filler6
        \o message.orderbookId
        \o message.settlementPrice
        \o message.grossOi
        \o message.netOi

DecodeOpenInterestMessage(bytes) ==
    LET dayIndicator == ReadBytes(bytes, 2) IN IF ~dayIndicator.ok THEN Fail ELSE
    LET filler6 == ReadBytes(dayIndicator.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET orderbookId == ReadBytes(filler6.rest, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(orderbookId.rest, 4) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET grossOi == ReadBytes(settlementPrice.rest, 4) IN IF ~grossOi.ok THEN Fail ELSE
    LET netOi == ReadBytes(grossOi.rest, 4) IN IF ~netOi.ok THEN Fail ELSE
    Ok([ dayIndicator    |-> dayIndicator.value,
         filler6         |-> filler6.value,
         orderbookId     |-> orderbookId.value,
         settlementPrice |-> settlementPrice.value,
         grossOi         |-> grossOi.value,
         netOi           |-> netOi.value ], netOi.rest)

ZeroOpenInterestMessage ==
    [ dayIndicator    |-> [i \in 1 .. 2 |-> 0],
      filler6         |-> [i \in 1 .. 6 |-> 0],
      orderbookId     |-> [i \in 1 .. 4 |-> 0],
      settlementPrice |-> [i \in 1 .. 4 |-> 0],
      grossOi         |-> [i \in 1 .. 4 |-> 0],
      netOi           |-> [i \in 1 .. 4 |-> 0] ]

(* Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestMessage ==
    { ZeroOpenInterestMessage }
        \cup { [ZeroOpenInterestMessage EXCEPT !.dayIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.settlementPrice = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.grossOi = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.netOi = one] : one \in Sample(4) }

(***************************************************************************)
(* Orderbook Clear Message: 4 bytes                                        *)
(***************************************************************************)

OrderbookClearMessage ==
    [ orderbookId : Sample(4) ]

EncodeOrderbookClearMessage(message) ==
    message.orderbookId

DecodeOrderbookClearMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    Ok([ orderbookId |-> orderbookId.value ], orderbookId.rest)

ZeroOrderbookClearMessage ==
    [ orderbookId |-> [i \in 1 .. 4 |-> 0] ]

(* Orderbook Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookClearMessage ==
    { ZeroOrderbookClearMessage }
        \cup { [ZeroOrderbookClearMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Request: 12 bytes                                                 *)
(***************************************************************************)

QuoteRequest ==
    [ orderbookId   : Sample(4),
      quoteQuantity : Sample(4),
      bidAskFlag    : Sample(1),
      filler3       : Sample(3) ]

EncodeQuoteRequest(message) ==
    message.orderbookId
        \o message.quoteQuantity
        \o message.bidAskFlag
        \o message.filler3

DecodeQuoteRequest(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET quoteQuantity == ReadBytes(orderbookId.rest, 4) IN IF ~quoteQuantity.ok THEN Fail ELSE
    LET bidAskFlag == ReadBytes(quoteQuantity.rest, 1) IN IF ~bidAskFlag.ok THEN Fail ELSE
    LET filler3 == ReadBytes(bidAskFlag.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ orderbookId   |-> orderbookId.value,
         quoteQuantity |-> quoteQuantity.value,
         bidAskFlag    |-> bidAskFlag.value,
         filler3       |-> filler3.value ], filler3.rest)

ZeroQuoteRequest ==
    [ orderbookId   |-> [i \in 1 .. 4 |-> 0],
      quoteQuantity |-> [i \in 1 .. 4 |-> 0],
      bidAskFlag    |-> [i \in 1 .. 1 |-> 0],
      filler3       |-> [i \in 1 .. 3 |-> 0] ]

(* Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequest ==
    { ZeroQuoteRequest }
        \cup { [ZeroQuoteRequest EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequest EXCEPT !.quoteQuantity = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequest EXCEPT !.bidAskFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequest EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Commodity Definition: 82 bytes                                          *)
(***************************************************************************)

CommodityDefinition ==
    [ commodityCode            : Sample(4),
      commodityName            : Sample(40),
      commodityId              : Sample(6),
      underlyingCode           : Sample(20),
      underlyingType           : Sample(1),
      decimalInUnderlyingPrice : Sample(2),
      baseCurrency             : Sample(3),
      effectiveTomorrow        : Sample(1),
      filler5                  : Sample(5) ]

EncodeCommodityDefinition(message) ==
    message.commodityCode
        \o message.commodityName
        \o message.commodityId
        \o message.underlyingCode
        \o message.underlyingType
        \o message.decimalInUnderlyingPrice
        \o message.baseCurrency
        \o message.effectiveTomorrow
        \o message.filler5

DecodeCommodityDefinition(bytes) ==
    LET commodityCode == ReadBytes(bytes, 4) IN IF ~commodityCode.ok THEN Fail ELSE
    LET commodityName == ReadBytes(commodityCode.rest, 40) IN IF ~commodityName.ok THEN Fail ELSE
    LET commodityId == ReadBytes(commodityName.rest, 6) IN IF ~commodityId.ok THEN Fail ELSE
    LET underlyingCode == ReadBytes(commodityId.rest, 20) IN IF ~underlyingCode.ok THEN Fail ELSE
    LET underlyingType == ReadBytes(underlyingCode.rest, 1) IN IF ~underlyingType.ok THEN Fail ELSE
    LET decimalInUnderlyingPrice == ReadBytes(underlyingType.rest, 2) IN IF ~decimalInUnderlyingPrice.ok THEN Fail ELSE
    LET baseCurrency == ReadBytes(decimalInUnderlyingPrice.rest, 3) IN IF ~baseCurrency.ok THEN Fail ELSE
    LET effectiveTomorrow == ReadBytes(baseCurrency.rest, 1) IN IF ~effectiveTomorrow.ok THEN Fail ELSE
    LET filler5 == ReadBytes(effectiveTomorrow.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    Ok([ commodityCode            |-> commodityCode.value,
         commodityName            |-> commodityName.value,
         commodityId              |-> commodityId.value,
         underlyingCode           |-> underlyingCode.value,
         underlyingType           |-> underlyingType.value,
         decimalInUnderlyingPrice |-> decimalInUnderlyingPrice.value,
         baseCurrency             |-> baseCurrency.value,
         effectiveTomorrow        |-> effectiveTomorrow.value,
         filler5                  |-> filler5.value ], filler5.rest)

ZeroCommodityDefinition ==
    [ commodityCode            |-> [i \in 1 .. 4 |-> 0],
      commodityName            |-> [i \in 1 .. 40 |-> 0],
      commodityId              |-> [i \in 1 .. 6 |-> 0],
      underlyingCode           |-> [i \in 1 .. 20 |-> 0],
      underlyingType           |-> [i \in 1 .. 1 |-> 0],
      decimalInUnderlyingPrice |-> [i \in 1 .. 2 |-> 0],
      baseCurrency             |-> [i \in 1 .. 3 |-> 0],
      effectiveTomorrow        |-> [i \in 1 .. 1 |-> 0],
      filler5                  |-> [i \in 1 .. 5 |-> 0] ]

(* Commodity Definition at zero, then each field in turn at the values it is checked at *)
CheckedCommodityDefinition ==
    { ZeroCommodityDefinition }
        \cup { [ZeroCommodityDefinition EXCEPT !.commodityCode = one] : one \in Sample(4) }
        \cup { [ZeroCommodityDefinition EXCEPT !.commodityName = one] : one \in Sample(40) }
        \cup { [ZeroCommodityDefinition EXCEPT !.commodityId = one] : one \in Sample(6) }
        \cup { [ZeroCommodityDefinition EXCEPT !.underlyingCode = one] : one \in Sample(20) }
        \cup { [ZeroCommodityDefinition EXCEPT !.underlyingType = one] : one \in Sample(1) }
        \cup { [ZeroCommodityDefinition EXCEPT !.decimalInUnderlyingPrice = one] : one \in Sample(2) }
        \cup { [ZeroCommodityDefinition EXCEPT !.baseCurrency = one] : one \in Sample(3) }
        \cup { [ZeroCommodityDefinition EXCEPT !.effectiveTomorrow = one] : one \in Sample(1) }
        \cup { [ZeroCommodityDefinition EXCEPT !.filler5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Class Definition: 116 bytes                                             *)
(***************************************************************************)

ClassDefinition ==
    [ instrumentClassId     : Sample(14),
      instrumentClassKey    : Sample(4),
      keyType               : Sample(1),
      instrumentClassName   : Sample(40),
      exchange              : Sample(2),
      market                : Sample(2),
      instrumentGroup       : Sample(2),
      commodityCode         : Sample(4),
      instrumentTypeId      : Sample(8),
      instrumentTypeKey     : Sample(4),
      filler3               : Sample(3),
      priceQuotationFactor  : Sample(4),
      contractSize          : Sample(4),
      decimalInContractSize : Sample(2),
      decimalInStrikePrice  : Sample(2),
      decimalInPrice        : Sample(2),
      tickSize              : Sample(8),
      tradable              : Sample(1),
      baseCurrency          : Sample(3),
      settlementCurrencyId  : Sample(3),
      effectiveTomorrow     : Sample(1),
      filler2               : Sample(2) ]

EncodeClassDefinition(message) ==
    message.instrumentClassId
        \o message.instrumentClassKey
        \o message.keyType
        \o message.instrumentClassName
        \o message.exchange
        \o message.market
        \o message.instrumentGroup
        \o message.commodityCode
        \o message.instrumentTypeId
        \o message.instrumentTypeKey
        \o message.filler3
        \o message.priceQuotationFactor
        \o message.contractSize
        \o message.decimalInContractSize
        \o message.decimalInStrikePrice
        \o message.decimalInPrice
        \o message.tickSize
        \o message.tradable
        \o message.baseCurrency
        \o message.settlementCurrencyId
        \o message.effectiveTomorrow
        \o message.filler2

DecodeClassDefinition(bytes) ==
    LET instrumentClassId == ReadBytes(bytes, 14) IN IF ~instrumentClassId.ok THEN Fail ELSE
    LET instrumentClassKey == ReadBytes(instrumentClassId.rest, 4) IN IF ~instrumentClassKey.ok THEN Fail ELSE
    LET keyType == ReadBytes(instrumentClassKey.rest, 1) IN IF ~keyType.ok THEN Fail ELSE
    LET instrumentClassName == ReadBytes(keyType.rest, 40) IN IF ~instrumentClassName.ok THEN Fail ELSE
    LET exchange == ReadBytes(instrumentClassName.rest, 2) IN IF ~exchange.ok THEN Fail ELSE
    LET market == ReadBytes(exchange.rest, 2) IN IF ~market.ok THEN Fail ELSE
    LET instrumentGroup == ReadBytes(market.rest, 2) IN IF ~instrumentGroup.ok THEN Fail ELSE
    LET commodityCode == ReadBytes(instrumentGroup.rest, 4) IN IF ~commodityCode.ok THEN Fail ELSE
    LET instrumentTypeId == ReadBytes(commodityCode.rest, 8) IN IF ~instrumentTypeId.ok THEN Fail ELSE
    LET instrumentTypeKey == ReadBytes(instrumentTypeId.rest, 4) IN IF ~instrumentTypeKey.ok THEN Fail ELSE
    LET filler3 == ReadBytes(instrumentTypeKey.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET priceQuotationFactor == ReadBytes(filler3.rest, 4) IN IF ~priceQuotationFactor.ok THEN Fail ELSE
    LET contractSize == ReadBytes(priceQuotationFactor.rest, 4) IN IF ~contractSize.ok THEN Fail ELSE
    LET decimalInContractSize == ReadBytes(contractSize.rest, 2) IN IF ~decimalInContractSize.ok THEN Fail ELSE
    LET decimalInStrikePrice == ReadBytes(decimalInContractSize.rest, 2) IN IF ~decimalInStrikePrice.ok THEN Fail ELSE
    LET decimalInPrice == ReadBytes(decimalInStrikePrice.rest, 2) IN IF ~decimalInPrice.ok THEN Fail ELSE
    LET tickSize == ReadBytes(decimalInPrice.rest, 8) IN IF ~tickSize.ok THEN Fail ELSE
    LET tradable == ReadBytes(tickSize.rest, 1) IN IF ~tradable.ok THEN Fail ELSE
    LET baseCurrency == ReadBytes(tradable.rest, 3) IN IF ~baseCurrency.ok THEN Fail ELSE
    LET settlementCurrencyId == ReadBytes(baseCurrency.rest, 3) IN IF ~settlementCurrencyId.ok THEN Fail ELSE
    LET effectiveTomorrow == ReadBytes(settlementCurrencyId.rest, 1) IN IF ~effectiveTomorrow.ok THEN Fail ELSE
    LET filler2 == ReadBytes(effectiveTomorrow.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    Ok([ instrumentClassId     |-> instrumentClassId.value,
         instrumentClassKey    |-> instrumentClassKey.value,
         keyType               |-> keyType.value,
         instrumentClassName   |-> instrumentClassName.value,
         exchange              |-> exchange.value,
         market                |-> market.value,
         instrumentGroup       |-> instrumentGroup.value,
         commodityCode         |-> commodityCode.value,
         instrumentTypeId      |-> instrumentTypeId.value,
         instrumentTypeKey     |-> instrumentTypeKey.value,
         filler3               |-> filler3.value,
         priceQuotationFactor  |-> priceQuotationFactor.value,
         contractSize          |-> contractSize.value,
         decimalInContractSize |-> decimalInContractSize.value,
         decimalInStrikePrice  |-> decimalInStrikePrice.value,
         decimalInPrice        |-> decimalInPrice.value,
         tickSize              |-> tickSize.value,
         tradable              |-> tradable.value,
         baseCurrency          |-> baseCurrency.value,
         settlementCurrencyId  |-> settlementCurrencyId.value,
         effectiveTomorrow     |-> effectiveTomorrow.value,
         filler2               |-> filler2.value ], filler2.rest)

ZeroClassDefinition ==
    [ instrumentClassId     |-> [i \in 1 .. 14 |-> 0],
      instrumentClassKey    |-> [i \in 1 .. 4 |-> 0],
      keyType               |-> [i \in 1 .. 1 |-> 0],
      instrumentClassName   |-> [i \in 1 .. 40 |-> 0],
      exchange              |-> [i \in 1 .. 2 |-> 0],
      market                |-> [i \in 1 .. 2 |-> 0],
      instrumentGroup       |-> [i \in 1 .. 2 |-> 0],
      commodityCode         |-> [i \in 1 .. 4 |-> 0],
      instrumentTypeId      |-> [i \in 1 .. 8 |-> 0],
      instrumentTypeKey     |-> [i \in 1 .. 4 |-> 0],
      filler3               |-> [i \in 1 .. 3 |-> 0],
      priceQuotationFactor  |-> [i \in 1 .. 4 |-> 0],
      contractSize          |-> [i \in 1 .. 4 |-> 0],
      decimalInContractSize |-> [i \in 1 .. 2 |-> 0],
      decimalInStrikePrice  |-> [i \in 1 .. 2 |-> 0],
      decimalInPrice        |-> [i \in 1 .. 2 |-> 0],
      tickSize              |-> [i \in 1 .. 8 |-> 0],
      tradable              |-> [i \in 1 .. 1 |-> 0],
      baseCurrency          |-> [i \in 1 .. 3 |-> 0],
      settlementCurrencyId  |-> [i \in 1 .. 3 |-> 0],
      effectiveTomorrow     |-> [i \in 1 .. 1 |-> 0],
      filler2               |-> [i \in 1 .. 2 |-> 0] ]

(* Class Definition at zero, then each field in turn at the values it is checked at *)
CheckedClassDefinition ==
    { ZeroClassDefinition }
        \cup { [ZeroClassDefinition EXCEPT !.instrumentClassId = one] : one \in Sample(14) }
        \cup { [ZeroClassDefinition EXCEPT !.instrumentClassKey = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinition EXCEPT !.keyType = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinition EXCEPT !.instrumentClassName = one] : one \in Sample(40) }
        \cup { [ZeroClassDefinition EXCEPT !.exchange = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinition EXCEPT !.market = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinition EXCEPT !.instrumentGroup = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinition EXCEPT !.commodityCode = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinition EXCEPT !.instrumentTypeId = one] : one \in Sample(8) }
        \cup { [ZeroClassDefinition EXCEPT !.instrumentTypeKey = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinition EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroClassDefinition EXCEPT !.priceQuotationFactor = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinition EXCEPT !.contractSize = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinition EXCEPT !.decimalInContractSize = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinition EXCEPT !.decimalInStrikePrice = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinition EXCEPT !.decimalInPrice = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinition EXCEPT !.tickSize = one] : one \in Sample(8) }
        \cup { [ZeroClassDefinition EXCEPT !.tradable = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinition EXCEPT !.baseCurrency = one] : one \in Sample(3) }
        \cup { [ZeroClassDefinition EXCEPT !.settlementCurrencyId = one] : one \in Sample(3) }
        \cup { [ZeroClassDefinition EXCEPT !.effectiveTomorrow = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinition EXCEPT !.filler2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Instrument Definition: 116 bytes                                        *)
(***************************************************************************)

InstrumentDefinition ==
    [ orderbookId                    : Sample(4),
      symbol                         : Sample(32),
      instrumentClassKey             : Sample(4),
      market                         : Sample(2),
      instrumentGroup                : Sample(2),
      modifier                       : Sample(2),
      commodityCode                  : Sample(4),
      lastTradingDate                : Sample(4),
      lastTradingTime                : Sample(8),
      strikePrice                    : Sample(8),
      effectiveLastTradingDate       : Sample(4),
      firstTradingDate               : Sample(4),
      firstTradingTime               : Sample(8),
      filler3                        : Sample(3),
      instrumentStatusCode           : Sample(1),
      instrumentContractSize         : Sample(4),
      instrumentPriceQuotationFactor : Sample(4),
      numberOfLegs                   : Sample(1),
      vcmFlag                        : Sample(1),
      isinCode                       : Sample(12),
      effectiveTomorrow              : Sample(1),
      secondFiller3                  : Sample(3) ]

EncodeInstrumentDefinition(message) ==
    message.orderbookId
        \o message.symbol
        \o message.instrumentClassKey
        \o message.market
        \o message.instrumentGroup
        \o message.modifier
        \o message.commodityCode
        \o message.lastTradingDate
        \o message.lastTradingTime
        \o message.strikePrice
        \o message.effectiveLastTradingDate
        \o message.firstTradingDate
        \o message.firstTradingTime
        \o message.filler3
        \o message.instrumentStatusCode
        \o message.instrumentContractSize
        \o message.instrumentPriceQuotationFactor
        \o message.numberOfLegs
        \o message.vcmFlag
        \o message.isinCode
        \o message.effectiveTomorrow
        \o message.secondFiller3

DecodeInstrumentDefinition(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET symbol == ReadBytes(orderbookId.rest, 32) IN IF ~symbol.ok THEN Fail ELSE
    LET instrumentClassKey == ReadBytes(symbol.rest, 4) IN IF ~instrumentClassKey.ok THEN Fail ELSE
    LET market == ReadBytes(instrumentClassKey.rest, 2) IN IF ~market.ok THEN Fail ELSE
    LET instrumentGroup == ReadBytes(market.rest, 2) IN IF ~instrumentGroup.ok THEN Fail ELSE
    LET modifier == ReadBytes(instrumentGroup.rest, 2) IN IF ~modifier.ok THEN Fail ELSE
    LET commodityCode == ReadBytes(modifier.rest, 4) IN IF ~commodityCode.ok THEN Fail ELSE
    LET lastTradingDate == ReadBytes(commodityCode.rest, 4) IN IF ~lastTradingDate.ok THEN Fail ELSE
    LET lastTradingTime == ReadBytes(lastTradingDate.rest, 8) IN IF ~lastTradingTime.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(lastTradingTime.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET effectiveLastTradingDate == ReadBytes(strikePrice.rest, 4) IN IF ~effectiveLastTradingDate.ok THEN Fail ELSE
    LET firstTradingDate == ReadBytes(effectiveLastTradingDate.rest, 4) IN IF ~firstTradingDate.ok THEN Fail ELSE
    LET firstTradingTime == ReadBytes(firstTradingDate.rest, 8) IN IF ~firstTradingTime.ok THEN Fail ELSE
    LET filler3 == ReadBytes(firstTradingTime.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET instrumentStatusCode == ReadBytes(filler3.rest, 1) IN IF ~instrumentStatusCode.ok THEN Fail ELSE
    LET instrumentContractSize == ReadBytes(instrumentStatusCode.rest, 4) IN IF ~instrumentContractSize.ok THEN Fail ELSE
    LET instrumentPriceQuotationFactor == ReadBytes(instrumentContractSize.rest, 4) IN IF ~instrumentPriceQuotationFactor.ok THEN Fail ELSE
    LET numberOfLegs == ReadBytes(instrumentPriceQuotationFactor.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET vcmFlag == ReadBytes(numberOfLegs.rest, 1) IN IF ~vcmFlag.ok THEN Fail ELSE
    LET isinCode == ReadBytes(vcmFlag.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET effectiveTomorrow == ReadBytes(isinCode.rest, 1) IN IF ~effectiveTomorrow.ok THEN Fail ELSE
    LET secondFiller3 == ReadBytes(effectiveTomorrow.rest, 3) IN IF ~secondFiller3.ok THEN Fail ELSE
    Ok([ orderbookId                    |-> orderbookId.value,
         symbol                         |-> symbol.value,
         instrumentClassKey             |-> instrumentClassKey.value,
         market                         |-> market.value,
         instrumentGroup                |-> instrumentGroup.value,
         modifier                       |-> modifier.value,
         commodityCode                  |-> commodityCode.value,
         lastTradingDate                |-> lastTradingDate.value,
         lastTradingTime                |-> lastTradingTime.value,
         strikePrice                    |-> strikePrice.value,
         effectiveLastTradingDate       |-> effectiveLastTradingDate.value,
         firstTradingDate               |-> firstTradingDate.value,
         firstTradingTime               |-> firstTradingTime.value,
         filler3                        |-> filler3.value,
         instrumentStatusCode           |-> instrumentStatusCode.value,
         instrumentContractSize         |-> instrumentContractSize.value,
         instrumentPriceQuotationFactor |-> instrumentPriceQuotationFactor.value,
         numberOfLegs                   |-> numberOfLegs.value,
         vcmFlag                        |-> vcmFlag.value,
         isinCode                       |-> isinCode.value,
         effectiveTomorrow              |-> effectiveTomorrow.value,
         secondFiller3                  |-> secondFiller3.value ], secondFiller3.rest)

ZeroInstrumentDefinition ==
    [ orderbookId                    |-> [i \in 1 .. 4 |-> 0],
      symbol                         |-> [i \in 1 .. 32 |-> 0],
      instrumentClassKey             |-> [i \in 1 .. 4 |-> 0],
      market                         |-> [i \in 1 .. 2 |-> 0],
      instrumentGroup                |-> [i \in 1 .. 2 |-> 0],
      modifier                       |-> [i \in 1 .. 2 |-> 0],
      commodityCode                  |-> [i \in 1 .. 4 |-> 0],
      lastTradingDate                |-> [i \in 1 .. 4 |-> 0],
      lastTradingTime                |-> [i \in 1 .. 8 |-> 0],
      strikePrice                    |-> [i \in 1 .. 8 |-> 0],
      effectiveLastTradingDate       |-> [i \in 1 .. 4 |-> 0],
      firstTradingDate               |-> [i \in 1 .. 4 |-> 0],
      firstTradingTime               |-> [i \in 1 .. 8 |-> 0],
      filler3                        |-> [i \in 1 .. 3 |-> 0],
      instrumentStatusCode           |-> [i \in 1 .. 1 |-> 0],
      instrumentContractSize         |-> [i \in 1 .. 4 |-> 0],
      instrumentPriceQuotationFactor |-> [i \in 1 .. 4 |-> 0],
      numberOfLegs                   |-> [i \in 1 .. 1 |-> 0],
      vcmFlag                        |-> [i \in 1 .. 1 |-> 0],
      isinCode                       |-> [i \in 1 .. 12 |-> 0],
      effectiveTomorrow              |-> [i \in 1 .. 1 |-> 0],
      secondFiller3                  |-> [i \in 1 .. 3 |-> 0] ]

(* Instrument Definition at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDefinition ==
    { ZeroInstrumentDefinition }
        \cup { [ZeroInstrumentDefinition EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.symbol = one] : one \in Sample(32) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.instrumentClassKey = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.market = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.instrumentGroup = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.modifier = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.commodityCode = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.lastTradingDate = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.lastTradingTime = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.effectiveLastTradingDate = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.firstTradingDate = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.firstTradingTime = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.instrumentStatusCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.instrumentContractSize = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.instrumentPriceQuotationFactor = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.numberOfLegs = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.vcmFlag = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.effectiveTomorrow = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinition EXCEPT !.secondFiller3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Combination Definition: 16 bytes                                        *)
(***************************************************************************)

CombinationDefinition ==
    [ comboOrderbookId : Sample(4),
      legOrderbookId   : Sample(4),
      filler3          : Sample(3),
      legSide          : Sample(1),
      legRatio         : Sample(4) ]

EncodeCombinationDefinition(message) ==
    message.comboOrderbookId
        \o message.legOrderbookId
        \o message.filler3
        \o message.legSide
        \o message.legRatio

DecodeCombinationDefinition(bytes) ==
    LET comboOrderbookId == ReadBytes(bytes, 4) IN IF ~comboOrderbookId.ok THEN Fail ELSE
    LET legOrderbookId == ReadBytes(comboOrderbookId.rest, 4) IN IF ~legOrderbookId.ok THEN Fail ELSE
    LET filler3 == ReadBytes(legOrderbookId.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET legSide == ReadBytes(filler3.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legSide.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    Ok([ comboOrderbookId |-> comboOrderbookId.value,
         legOrderbookId   |-> legOrderbookId.value,
         filler3          |-> filler3.value,
         legSide          |-> legSide.value,
         legRatio         |-> legRatio.value ], legRatio.rest)

ZeroCombinationDefinition ==
    [ comboOrderbookId |-> [i \in 1 .. 4 |-> 0],
      legOrderbookId   |-> [i \in 1 .. 4 |-> 0],
      filler3          |-> [i \in 1 .. 3 |-> 0],
      legSide          |-> [i \in 1 .. 1 |-> 0],
      legRatio         |-> [i \in 1 .. 4 |-> 0] ]

(* Combination Definition at zero, then each field in turn at the values it is checked at *)
CheckedCombinationDefinition ==
    { ZeroCombinationDefinition }
        \cup { [ZeroCombinationDefinition EXCEPT !.comboOrderbookId = one] : one \in Sample(4) }
        \cup { [ZeroCombinationDefinition EXCEPT !.legOrderbookId = one] : one \in Sample(4) }
        \cup { [ZeroCombinationDefinition EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroCombinationDefinition EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroCombinationDefinition EXCEPT !.legRatio = one] : one \in Sample(4) }

(***************************************************************************)
(* Refresh Complete: 4 bytes                                               *)
(***************************************************************************)

RefreshComplete ==
    [ lastSeqNum : Sample(4) ]

EncodeRefreshComplete(message) ==
    message.lastSeqNum

DecodeRefreshComplete(bytes) ==
    LET lastSeqNum == ReadBytes(bytes, 4) IN IF ~lastSeqNum.ok THEN Fail ELSE
    Ok([ lastSeqNum |-> lastSeqNum.value ], lastSeqNum.rest)

ZeroRefreshComplete ==
    [ lastSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Refresh Complete at zero, then each field in turn at the values it is checked at *)
CheckedRefreshComplete ==
    { ZeroRefreshComplete }
        \cup { [ZeroRefreshComplete EXCEPT !.lastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon: 12 bytes                                                         *)
(***************************************************************************)

Logon ==
    [ username : Sample(12) ]

EncodeLogon(message) ==
    message.username

DecodeLogon(bytes) ==
    LET username == ReadBytes(bytes, 12) IN IF ~username.ok THEN Fail ELSE
    Ok([ username |-> username.value ], username.rest)

ZeroLogon ==
    [ username |-> [i \in 1 .. 12 |-> 0] ]

(* Logon at zero, then each field in turn at the values it is checked at *)
CheckedLogon ==
    { ZeroLogon }
        \cup { [ZeroLogon EXCEPT !.username = one] : one \in Sample(12) }

(***************************************************************************)
(* Logon Response: 4 bytes                                                 *)
(***************************************************************************)

LogonResponse ==
    [ sessionStatus : Sample(1),
      filler3       : Sample(3) ]

EncodeLogonResponse(message) ==
    message.sessionStatus
        \o message.filler3

DecodeLogonResponse(bytes) ==
    LET sessionStatus == ReadBytes(bytes, 1) IN IF ~sessionStatus.ok THEN Fail ELSE
    LET filler3 == ReadBytes(sessionStatus.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ sessionStatus |-> sessionStatus.value,
         filler3       |-> filler3.value ], filler3.rest)

ZeroLogonResponse ==
    [ sessionStatus |-> [i \in 1 .. 1 |-> 0],
      filler3       |-> [i \in 1 .. 3 |-> 0] ]

(* Logon Response at zero, then each field in turn at the values it is checked at *)
CheckedLogonResponse ==
    { ZeroLogonResponse }
        \cup { [ZeroLogonResponse EXCEPT !.sessionStatus = one] : one \in Sample(1) }
        \cup { [ZeroLogonResponse EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Retransmission Request: 12 bytes                                        *)
(***************************************************************************)

RetransmissionRequest ==
    [ channelId   : Sample(2),
      filler2     : Sample(2),
      beginSeqNum : Sample(4),
      endSeqNum   : Sample(4) ]

EncodeRetransmissionRequest(message) ==
    message.channelId
        \o message.filler2
        \o message.beginSeqNum
        \o message.endSeqNum

DecodeRetransmissionRequest(bytes) ==
    LET channelId == ReadBytes(bytes, 2) IN IF ~channelId.ok THEN Fail ELSE
    LET filler2 == ReadBytes(channelId.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET beginSeqNum == ReadBytes(filler2.rest, 4) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET endSeqNum == ReadBytes(beginSeqNum.rest, 4) IN IF ~endSeqNum.ok THEN Fail ELSE
    Ok([ channelId   |-> channelId.value,
         filler2     |-> filler2.value,
         beginSeqNum |-> beginSeqNum.value,
         endSeqNum   |-> endSeqNum.value ], endSeqNum.rest)

ZeroRetransmissionRequest ==
    [ channelId   |-> [i \in 1 .. 2 |-> 0],
      filler2     |-> [i \in 1 .. 2 |-> 0],
      beginSeqNum |-> [i \in 1 .. 4 |-> 0],
      endSeqNum   |-> [i \in 1 .. 4 |-> 0] ]

(* Retransmission Request at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionRequest ==
    { ZeroRetransmissionRequest }
        \cup { [ZeroRetransmissionRequest EXCEPT !.channelId = one] : one \in Sample(2) }
        \cup { [ZeroRetransmissionRequest EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroRetransmissionRequest EXCEPT !.beginSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionRequest EXCEPT !.endSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmission Response: 12 bytes                                       *)
(***************************************************************************)

RetransmissionResponse ==
    [ channelId     : Sample(2),
      retransStatus : Sample(1),
      filler1       : Sample(1),
      beginSeqNum   : Sample(4),
      endSeqNum     : Sample(4) ]

EncodeRetransmissionResponse(message) ==
    message.channelId
        \o message.retransStatus
        \o message.filler1
        \o message.beginSeqNum
        \o message.endSeqNum

DecodeRetransmissionResponse(bytes) ==
    LET channelId == ReadBytes(bytes, 2) IN IF ~channelId.ok THEN Fail ELSE
    LET retransStatus == ReadBytes(channelId.rest, 1) IN IF ~retransStatus.ok THEN Fail ELSE
    LET filler1 == ReadBytes(retransStatus.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET beginSeqNum == ReadBytes(filler1.rest, 4) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET endSeqNum == ReadBytes(beginSeqNum.rest, 4) IN IF ~endSeqNum.ok THEN Fail ELSE
    Ok([ channelId     |-> channelId.value,
         retransStatus |-> retransStatus.value,
         filler1       |-> filler1.value,
         beginSeqNum   |-> beginSeqNum.value,
         endSeqNum     |-> endSeqNum.value ], endSeqNum.rest)

ZeroRetransmissionResponse ==
    [ channelId     |-> [i \in 1 .. 2 |-> 0],
      retransStatus |-> [i \in 1 .. 1 |-> 0],
      filler1       |-> [i \in 1 .. 1 |-> 0],
      beginSeqNum   |-> [i \in 1 .. 4 |-> 0],
      endSeqNum     |-> [i \in 1 .. 4 |-> 0] ]

(* Retransmission Response at zero, then each field in turn at the values it is checked at *)
CheckedRetransmissionResponse ==
    { ZeroRetransmissionResponse }
        \cup { [ZeroRetransmissionResponse EXCEPT !.channelId = one] : one \in Sample(2) }
        \cup { [ZeroRetransmissionResponse EXCEPT !.retransStatus = one] : one \in Sample(1) }
        \cup { [ZeroRetransmissionResponse EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroRetransmissionResponse EXCEPT !.beginSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRetransmissionResponse EXCEPT !.endSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Market Status: 36 bytes                                                 *)
(***************************************************************************)

MarketStatus ==
    [ stateLevel         : Sample(1),
      statusMarket       : Sample(4),
      instrumentTypeKey  : Sample(4),
      instrumentClassKey : Sample(4),
      filler4            : Sample(4),
      actualStartTime    : Sample(8),
      plannedStartTime   : Sample(8),
      state              : Sample(2),
      filler1            : Sample(1) ]

EncodeMarketStatus(message) ==
    message.stateLevel
        \o message.statusMarket
        \o message.instrumentTypeKey
        \o message.instrumentClassKey
        \o message.filler4
        \o message.actualStartTime
        \o message.plannedStartTime
        \o message.state
        \o message.filler1

DecodeMarketStatus(bytes) ==
    LET stateLevel == ReadBytes(bytes, 1) IN IF ~stateLevel.ok THEN Fail ELSE
    LET statusMarket == ReadBytes(stateLevel.rest, 4) IN IF ~statusMarket.ok THEN Fail ELSE
    LET instrumentTypeKey == ReadBytes(statusMarket.rest, 4) IN IF ~instrumentTypeKey.ok THEN Fail ELSE
    LET instrumentClassKey == ReadBytes(instrumentTypeKey.rest, 4) IN IF ~instrumentClassKey.ok THEN Fail ELSE
    LET filler4 == ReadBytes(instrumentClassKey.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET actualStartTime == ReadBytes(filler4.rest, 8) IN IF ~actualStartTime.ok THEN Fail ELSE
    LET plannedStartTime == ReadBytes(actualStartTime.rest, 8) IN IF ~plannedStartTime.ok THEN Fail ELSE
    LET state == ReadBytes(plannedStartTime.rest, 2) IN IF ~state.ok THEN Fail ELSE
    LET filler1 == ReadBytes(state.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ stateLevel         |-> stateLevel.value,
         statusMarket       |-> statusMarket.value,
         instrumentTypeKey  |-> instrumentTypeKey.value,
         instrumentClassKey |-> instrumentClassKey.value,
         filler4            |-> filler4.value,
         actualStartTime    |-> actualStartTime.value,
         plannedStartTime   |-> plannedStartTime.value,
         state              |-> state.value,
         filler1            |-> filler1.value ], filler1.rest)

ZeroMarketStatus ==
    [ stateLevel         |-> [i \in 1 .. 1 |-> 0],
      statusMarket       |-> [i \in 1 .. 4 |-> 0],
      instrumentTypeKey  |-> [i \in 1 .. 4 |-> 0],
      instrumentClassKey |-> [i \in 1 .. 4 |-> 0],
      filler4            |-> [i \in 1 .. 4 |-> 0],
      actualStartTime    |-> [i \in 1 .. 8 |-> 0],
      plannedStartTime   |-> [i \in 1 .. 8 |-> 0],
      state              |-> [i \in 1 .. 2 |-> 0],
      filler1            |-> [i \in 1 .. 1 |-> 0] ]

(* Market Status at zero, then each field in turn at the values it is checked at *)
CheckedMarketStatus ==
    { ZeroMarketStatus }
        \cup { [ZeroMarketStatus EXCEPT !.stateLevel = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatus EXCEPT !.statusMarket = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatus EXCEPT !.instrumentTypeKey = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatus EXCEPT !.instrumentClassKey = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatus EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatus EXCEPT !.actualStartTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatus EXCEPT !.plannedStartTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatus EXCEPT !.state = one] : one \in Sample(2) }
        \cup { [ZeroMarketStatus EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Instrument Status: 8 bytes                                              *)
(***************************************************************************)

InstrumentStatus ==
    [ orderbookId          : Sample(4),
      suspensionIndicator  : Sample(1),
      instrumentStatusCode : Sample(1),
      filler2              : Sample(2) ]

EncodeInstrumentStatus(message) ==
    message.orderbookId
        \o message.suspensionIndicator
        \o message.instrumentStatusCode
        \o message.filler2

DecodeInstrumentStatus(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET suspensionIndicator == ReadBytes(orderbookId.rest, 1) IN IF ~suspensionIndicator.ok THEN Fail ELSE
    LET instrumentStatusCode == ReadBytes(suspensionIndicator.rest, 1) IN IF ~instrumentStatusCode.ok THEN Fail ELSE
    LET filler2 == ReadBytes(instrumentStatusCode.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    Ok([ orderbookId          |-> orderbookId.value,
         suspensionIndicator  |-> suspensionIndicator.value,
         instrumentStatusCode |-> instrumentStatusCode.value,
         filler2              |-> filler2.value ], filler2.rest)

ZeroInstrumentStatus ==
    [ orderbookId          |-> [i \in 1 .. 4 |-> 0],
      suspensionIndicator  |-> [i \in 1 .. 1 |-> 0],
      instrumentStatusCode |-> [i \in 1 .. 1 |-> 0],
      filler2              |-> [i \in 1 .. 2 |-> 0] ]

(* Instrument Status at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentStatus ==
    { ZeroInstrumentStatus }
        \cup { [ZeroInstrumentStatus EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentStatus EXCEPT !.suspensionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentStatus EXCEPT !.instrumentStatusCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentStatus EXCEPT !.filler2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Commodity And Class Status: 10 bytes                                    *)
(***************************************************************************)

CommodityAndClassStatus ==
    [ commodityCode      : Sample(4),
      instrumentClassKey : Sample(4),
      suspended          : Sample(1),
      filler1            : Sample(1) ]

EncodeCommodityAndClassStatus(message) ==
    message.commodityCode
        \o message.instrumentClassKey
        \o message.suspended
        \o message.filler1

DecodeCommodityAndClassStatus(bytes) ==
    LET commodityCode == ReadBytes(bytes, 4) IN IF ~commodityCode.ok THEN Fail ELSE
    LET instrumentClassKey == ReadBytes(commodityCode.rest, 4) IN IF ~instrumentClassKey.ok THEN Fail ELSE
    LET suspended == ReadBytes(instrumentClassKey.rest, 1) IN IF ~suspended.ok THEN Fail ELSE
    LET filler1 == ReadBytes(suspended.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ commodityCode      |-> commodityCode.value,
         instrumentClassKey |-> instrumentClassKey.value,
         suspended          |-> suspended.value,
         filler1            |-> filler1.value ], filler1.rest)

ZeroCommodityAndClassStatus ==
    [ commodityCode      |-> [i \in 1 .. 4 |-> 0],
      instrumentClassKey |-> [i \in 1 .. 4 |-> 0],
      suspended          |-> [i \in 1 .. 1 |-> 0],
      filler1            |-> [i \in 1 .. 1 |-> 0] ]

(* Commodity And Class Status at zero, then each field in turn at the values it is checked at *)
CheckedCommodityAndClassStatus ==
    { ZeroCommodityAndClassStatus }
        \cup { [ZeroCommodityAndClassStatus EXCEPT !.commodityCode = one] : one \in Sample(4) }
        \cup { [ZeroCommodityAndClassStatus EXCEPT !.instrumentClassKey = one] : one \in Sample(4) }
        \cup { [ZeroCommodityAndClassStatus EXCEPT !.suspended = one] : one \in Sample(1) }
        \cup { [ZeroCommodityAndClassStatus EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Vcm Trigger: 46 bytes                                                   *)
(***************************************************************************)

VcmTrigger ==
    [ orderbookId         : Sample(4),
      coolingOffStartTime : Sample(8),
      coolingOffEndTime   : Sample(8),
      vcmReferencePrice   : Sample(8),
      vcmLowerPrice       : Sample(8),
      vcmUpperPrice       : Sample(8),
      filler2             : Sample(2) ]

EncodeVcmTrigger(message) ==
    message.orderbookId
        \o message.coolingOffStartTime
        \o message.coolingOffEndTime
        \o message.vcmReferencePrice
        \o message.vcmLowerPrice
        \o message.vcmUpperPrice
        \o message.filler2

DecodeVcmTrigger(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET coolingOffStartTime == ReadBytes(orderbookId.rest, 8) IN IF ~coolingOffStartTime.ok THEN Fail ELSE
    LET coolingOffEndTime == ReadBytes(coolingOffStartTime.rest, 8) IN IF ~coolingOffEndTime.ok THEN Fail ELSE
    LET vcmReferencePrice == ReadBytes(coolingOffEndTime.rest, 8) IN IF ~vcmReferencePrice.ok THEN Fail ELSE
    LET vcmLowerPrice == ReadBytes(vcmReferencePrice.rest, 8) IN IF ~vcmLowerPrice.ok THEN Fail ELSE
    LET vcmUpperPrice == ReadBytes(vcmLowerPrice.rest, 8) IN IF ~vcmUpperPrice.ok THEN Fail ELSE
    LET filler2 == ReadBytes(vcmUpperPrice.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    Ok([ orderbookId         |-> orderbookId.value,
         coolingOffStartTime |-> coolingOffStartTime.value,
         coolingOffEndTime   |-> coolingOffEndTime.value,
         vcmReferencePrice   |-> vcmReferencePrice.value,
         vcmLowerPrice       |-> vcmLowerPrice.value,
         vcmUpperPrice       |-> vcmUpperPrice.value,
         filler2             |-> filler2.value ], filler2.rest)

ZeroVcmTrigger ==
    [ orderbookId         |-> [i \in 1 .. 4 |-> 0],
      coolingOffStartTime |-> [i \in 1 .. 8 |-> 0],
      coolingOffEndTime   |-> [i \in 1 .. 8 |-> 0],
      vcmReferencePrice   |-> [i \in 1 .. 8 |-> 0],
      vcmLowerPrice       |-> [i \in 1 .. 8 |-> 0],
      vcmUpperPrice       |-> [i \in 1 .. 8 |-> 0],
      filler2             |-> [i \in 1 .. 2 |-> 0] ]

(* Vcm Trigger at zero, then each field in turn at the values it is checked at *)
CheckedVcmTrigger ==
    { ZeroVcmTrigger }
        \cup { [ZeroVcmTrigger EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroVcmTrigger EXCEPT !.coolingOffStartTime = one] : one \in Sample(8) }
        \cup { [ZeroVcmTrigger EXCEPT !.coolingOffEndTime = one] : one \in Sample(8) }
        \cup { [ZeroVcmTrigger EXCEPT !.vcmReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroVcmTrigger EXCEPT !.vcmLowerPrice = one] : one \in Sample(8) }
        \cup { [ZeroVcmTrigger EXCEPT !.vcmUpperPrice = one] : one \in Sample(8) }
        \cup { [ZeroVcmTrigger EXCEPT !.filler2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Vcm End: 20 bytes                                                       *)
(***************************************************************************)

VcmEnd ==
    [ orderbookId         : Sample(4),
      coolingOffStartTime : Sample(8),
      coolingOffEndTime   : Sample(8) ]

EncodeVcmEnd(message) ==
    message.orderbookId
        \o message.coolingOffStartTime
        \o message.coolingOffEndTime

DecodeVcmEnd(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET coolingOffStartTime == ReadBytes(orderbookId.rest, 8) IN IF ~coolingOffStartTime.ok THEN Fail ELSE
    LET coolingOffEndTime == ReadBytes(coolingOffStartTime.rest, 8) IN IF ~coolingOffEndTime.ok THEN Fail ELSE
    Ok([ orderbookId         |-> orderbookId.value,
         coolingOffStartTime |-> coolingOffStartTime.value,
         coolingOffEndTime   |-> coolingOffEndTime.value ], coolingOffEndTime.rest)

ZeroVcmEnd ==
    [ orderbookId         |-> [i \in 1 .. 4 |-> 0],
      coolingOffStartTime |-> [i \in 1 .. 8 |-> 0],
      coolingOffEndTime   |-> [i \in 1 .. 8 |-> 0] ]

(* Vcm End at zero, then each field in turn at the values it is checked at *)
CheckedVcmEnd ==
    { ZeroVcmEnd }
        \cup { [ZeroVcmEnd EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroVcmEnd EXCEPT !.coolingOffStartTime = one] : one \in Sample(8) }
        \cup { [ZeroVcmEnd EXCEPT !.coolingOffEndTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Thm Trigger: 14 bytes                                                   *)
(***************************************************************************)

ThmTrigger ==
    [ instrumentClassKey : Sample(4),
      filler10           : Sample(10) ]

EncodeThmTrigger(message) ==
    message.instrumentClassKey
        \o message.filler10

DecodeThmTrigger(bytes) ==
    LET instrumentClassKey == ReadBytes(bytes, 4) IN IF ~instrumentClassKey.ok THEN Fail ELSE
    LET filler10 == ReadBytes(instrumentClassKey.rest, 10) IN IF ~filler10.ok THEN Fail ELSE
    Ok([ instrumentClassKey |-> instrumentClassKey.value,
         filler10           |-> filler10.value ], filler10.rest)

ZeroThmTrigger ==
    [ instrumentClassKey |-> [i \in 1 .. 4 |-> 0],
      filler10           |-> [i \in 1 .. 10 |-> 0] ]

(* Thm Trigger at zero, then each field in turn at the values it is checked at *)
CheckedThmTrigger ==
    { ZeroThmTrigger }
        \cup { [ZeroThmTrigger EXCEPT !.instrumentClassKey = one] : one \in Sample(4) }
        \cup { [ZeroThmTrigger EXCEPT !.filler10 = one] : one \in Sample(10) }

(***************************************************************************)
(* Trade: 54 bytes                                                         *)
(***************************************************************************)

Trade ==
    [ orderbookId    : Sample(4),
      orderId        : Sample(8),
      price          : Sample(8),
      tradeId        : Sample(8),
      matchId        : Sample(8),
      side           : Sample(1),
      tradeSubType   : Sample(1),
      tradeCondition : Sample(1),
      filler3        : Sample(3),
      quantity       : Sample(4),
      tradeTime      : Sample(8) ]

EncodeTrade(message) ==
    message.orderbookId
        \o message.orderId
        \o message.price
        \o message.tradeId
        \o message.matchId
        \o message.side
        \o message.tradeSubType
        \o message.tradeCondition
        \o message.filler3
        \o message.quantity
        \o message.tradeTime

DecodeTrade(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET tradeId == ReadBytes(price.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET matchId == ReadBytes(tradeId.rest, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET side == ReadBytes(matchId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradeSubType == ReadBytes(side.rest, 1) IN IF ~tradeSubType.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(tradeSubType.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET filler3 == ReadBytes(tradeCondition.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET quantity == ReadBytes(filler3.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(quantity.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    Ok([ orderbookId    |-> orderbookId.value,
         orderId        |-> orderId.value,
         price          |-> price.value,
         tradeId        |-> tradeId.value,
         matchId        |-> matchId.value,
         side           |-> side.value,
         tradeSubType   |-> tradeSubType.value,
         tradeCondition |-> tradeCondition.value,
         filler3        |-> filler3.value,
         quantity       |-> quantity.value,
         tradeTime      |-> tradeTime.value ], tradeTime.rest)

ZeroTrade ==
    [ orderbookId    |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      price          |-> [i \in 1 .. 8 |-> 0],
      tradeId        |-> [i \in 1 .. 8 |-> 0],
      matchId        |-> [i \in 1 .. 8 |-> 0],
      side           |-> [i \in 1 .. 1 |-> 0],
      tradeSubType   |-> [i \in 1 .. 1 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0],
      filler3        |-> [i \in 1 .. 3 |-> 0],
      quantity       |-> [i \in 1 .. 4 |-> 0],
      tradeTime      |-> [i \in 1 .. 8 |-> 0] ]

(* Trade at zero, then each field in turn at the values it is checked at *)
CheckedTrade ==
    { ZeroTrade }
        \cup { [ZeroTrade EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroTrade EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTrade EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTrade EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTrade EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroTrade EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTrade EXCEPT !.tradeSubType = one] : one \in Sample(1) }
        \cup { [ZeroTrade EXCEPT !.tradeCondition = one] : one \in Sample(1) }
        \cup { [ZeroTrade EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroTrade EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTrade EXCEPT !.tradeTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Amendment Message: 36 bytes                                       *)
(***************************************************************************)

TradeAmendmentMessage ==
    [ orderbookId            : Sample(4),
      tradeId                : Sample(8),
      price                  : Sample(8),
      quantity               : Sample(4),
      amendmentExecutionTime : Sample(8),
      tradeState             : Sample(1),
      filler3                : Sample(3) ]

EncodeTradeAmendmentMessage(message) ==
    message.orderbookId
        \o message.tradeId
        \o message.price
        \o message.quantity
        \o message.amendmentExecutionTime
        \o message.tradeState
        \o message.filler3

DecodeTradeAmendmentMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(orderbookId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET price == ReadBytes(tradeId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET amendmentExecutionTime == ReadBytes(quantity.rest, 8) IN IF ~amendmentExecutionTime.ok THEN Fail ELSE
    LET tradeState == ReadBytes(amendmentExecutionTime.rest, 1) IN IF ~tradeState.ok THEN Fail ELSE
    LET filler3 == ReadBytes(tradeState.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ orderbookId            |-> orderbookId.value,
         tradeId                |-> tradeId.value,
         price                  |-> price.value,
         quantity               |-> quantity.value,
         amendmentExecutionTime |-> amendmentExecutionTime.value,
         tradeState             |-> tradeState.value,
         filler3                |-> filler3.value ], filler3.rest)

ZeroTradeAmendmentMessage ==
    [ orderbookId            |-> [i \in 1 .. 4 |-> 0],
      tradeId                |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      quantity               |-> [i \in 1 .. 4 |-> 0],
      amendmentExecutionTime |-> [i \in 1 .. 8 |-> 0],
      tradeState             |-> [i \in 1 .. 1 |-> 0],
      filler3                |-> [i \in 1 .. 3 |-> 0] ]

(* Trade Amendment Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeAmendmentMessage ==
    { ZeroTradeAmendmentMessage }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.amendmentExecutionTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.tradeState = one] : one \in Sample(1) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Trade Statistics Message: 56 bytes                                      *)
(***************************************************************************)

TradeStatisticsMessage ==
    [ orderbookId       : Sample(4),
      lastPrice         : Sample(8),
      session           : Sample(1),
      openPrice         : Sample(8),
      highPrice         : Sample(8),
      lowPrice          : Sample(8),
      tradeReportVolume : Sample(8),
      turnover          : Sample(8),
      filler3           : Sample(3) ]

EncodeTradeStatisticsMessage(message) ==
    message.orderbookId
        \o message.lastPrice
        \o message.session
        \o message.openPrice
        \o message.highPrice
        \o message.lowPrice
        \o message.tradeReportVolume
        \o message.turnover
        \o message.filler3

DecodeTradeStatisticsMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET lastPrice == ReadBytes(orderbookId.rest, 8) IN IF ~lastPrice.ok THEN Fail ELSE
    LET session == ReadBytes(lastPrice.rest, 1) IN IF ~session.ok THEN Fail ELSE
    LET openPrice == ReadBytes(session.rest, 8) IN IF ~openPrice.ok THEN Fail ELSE
    LET highPrice == ReadBytes(openPrice.rest, 8) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 8) IN IF ~lowPrice.ok THEN Fail ELSE
    LET tradeReportVolume == ReadBytes(lowPrice.rest, 8) IN IF ~tradeReportVolume.ok THEN Fail ELSE
    LET turnover == ReadBytes(tradeReportVolume.rest, 8) IN IF ~turnover.ok THEN Fail ELSE
    LET filler3 == ReadBytes(turnover.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ orderbookId       |-> orderbookId.value,
         lastPrice         |-> lastPrice.value,
         session           |-> session.value,
         openPrice         |-> openPrice.value,
         highPrice         |-> highPrice.value,
         lowPrice          |-> lowPrice.value,
         tradeReportVolume |-> tradeReportVolume.value,
         turnover          |-> turnover.value,
         filler3           |-> filler3.value ], filler3.rest)

ZeroTradeStatisticsMessage ==
    [ orderbookId       |-> [i \in 1 .. 4 |-> 0],
      lastPrice         |-> [i \in 1 .. 8 |-> 0],
      session           |-> [i \in 1 .. 1 |-> 0],
      openPrice         |-> [i \in 1 .. 8 |-> 0],
      highPrice         |-> [i \in 1 .. 8 |-> 0],
      lowPrice          |-> [i \in 1 .. 8 |-> 0],
      tradeReportVolume |-> [i \in 1 .. 8 |-> 0],
      turnover          |-> [i \in 1 .. 8 |-> 0],
      filler3           |-> [i \in 1 .. 3 |-> 0] ]

(* Trade Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeStatisticsMessage ==
    { ZeroTradeStatisticsMessage }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.lastPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.session = one] : one \in Sample(1) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.openPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.highPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.lowPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.tradeReportVolume = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.turnover = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Payload, selected by Msg Type                                           *)
(***************************************************************************)

AddOrderCode == 330  \* 0x14a
AggregateImpliedOrderCode == 337  \* 0x151
AggregateOrderBookUpdateMessageCode == 353  \* 0x161
CalculatedOpeningPriceMessageCode == 364  \* 0x16c
SequenceResetCode == 100  \* 0x64
DisasterRecoverySignalMessageCode == 105  \* 0x69
DeleteOrderCode == 332  \* 0x14c
ImpliedVolatilityMessageCode == 367  \* 0x16f
MarketAlertMessageCode == 323  \* 0x143
ModifyOrderCode == 331  \* 0x14b
OpenInterestMessageCode == 366  \* 0x16e
OrderbookClearMessageCode == 335  \* 0x14f
QuoteRequestCode == 336  \* 0x150
CommodityDefinitionCode == 301  \* 0x12d
ClassDefinitionCode == 302  \* 0x12e
InstrumentDefinitionCode == 304  \* 0x130
CombinationDefinitionCode == 305  \* 0x131
RefreshCompleteCode == 203  \* 0xcb
LogonCode == 101  \* 0x65
LogonResponseCode == 102  \* 0x66
RetransmissionRequestCode == 201  \* 0xc9
RetransmissionResponseCode == 202  \* 0xca
MarketStatusCode == 320  \* 0x140
InstrumentStatusCode == 321  \* 0x141
CommodityAndClassStatusCode == 322  \* 0x142
VcmTriggerCode == 324  \* 0x144
VcmEndCode == 325  \* 0x145
ThmTriggerCode == 326  \* 0x146
TradeCode == 350  \* 0x15e
TradeAmendmentMessageCode == 356  \* 0x164
TradeStatisticsMessageCode == 360  \* 0x168

Payload ==
    [ tag : {AddOrderCode}, body : AddOrder ]
        \cup [ tag : {AggregateImpliedOrderCode}, body : AggregateImpliedOrder ]
        \cup [ tag : {AggregateOrderBookUpdateMessageCode}, body : AggregateOrderBookUpdateMessage ]
        \cup [ tag : {CalculatedOpeningPriceMessageCode}, body : CalculatedOpeningPriceMessage ]
        \cup [ tag : {SequenceResetCode}, body : SequenceReset ]
        \cup [ tag : {DisasterRecoverySignalMessageCode}, body : DisasterRecoverySignalMessage ]
        \cup [ tag : {DeleteOrderCode}, body : DeleteOrder ]
        \cup [ tag : {ImpliedVolatilityMessageCode}, body : ImpliedVolatilityMessage ]
        \cup [ tag : {MarketAlertMessageCode}, body : MarketAlertMessage ]
        \cup [ tag : {ModifyOrderCode}, body : ModifyOrder ]
        \cup [ tag : {OpenInterestMessageCode}, body : OpenInterestMessage ]
        \cup [ tag : {OrderbookClearMessageCode}, body : OrderbookClearMessage ]
        \cup [ tag : {QuoteRequestCode}, body : QuoteRequest ]
        \cup [ tag : {CommodityDefinitionCode}, body : CommodityDefinition ]
        \cup [ tag : {ClassDefinitionCode}, body : ClassDefinition ]
        \cup [ tag : {InstrumentDefinitionCode}, body : InstrumentDefinition ]
        \cup [ tag : {CombinationDefinitionCode}, body : CombinationDefinition ]
        \cup [ tag : {RefreshCompleteCode}, body : RefreshComplete ]
        \cup [ tag : {LogonCode}, body : Logon ]
        \cup [ tag : {LogonResponseCode}, body : LogonResponse ]
        \cup [ tag : {RetransmissionRequestCode}, body : RetransmissionRequest ]
        \cup [ tag : {RetransmissionResponseCode}, body : RetransmissionResponse ]
        \cup [ tag : {MarketStatusCode}, body : MarketStatus ]
        \cup [ tag : {InstrumentStatusCode}, body : InstrumentStatus ]
        \cup [ tag : {CommodityAndClassStatusCode}, body : CommodityAndClassStatus ]
        \cup [ tag : {VcmTriggerCode}, body : VcmTrigger ]
        \cup [ tag : {VcmEndCode}, body : VcmEnd ]
        \cup [ tag : {ThmTriggerCode}, body : ThmTrigger ]
        \cup [ tag : {TradeCode}, body : Trade ]
        \cup [ tag : {TradeAmendmentMessageCode}, body : TradeAmendmentMessage ]
        \cup [ tag : {TradeStatisticsMessageCode}, body : TradeStatisticsMessage ]

EncodePayload(message) ==
    CASE message.tag = AddOrderCode -> EncodeAddOrder(message.body)
      [] message.tag = AggregateImpliedOrderCode -> EncodeAggregateImpliedOrder(message.body)
      [] message.tag = AggregateOrderBookUpdateMessageCode -> EncodeAggregateOrderBookUpdateMessage(message.body)
      [] message.tag = CalculatedOpeningPriceMessageCode -> EncodeCalculatedOpeningPriceMessage(message.body)
      [] message.tag = SequenceResetCode -> EncodeSequenceReset(message.body)
      [] message.tag = DisasterRecoverySignalMessageCode -> EncodeDisasterRecoverySignalMessage(message.body)
      [] message.tag = DeleteOrderCode -> EncodeDeleteOrder(message.body)
      [] message.tag = ImpliedVolatilityMessageCode -> EncodeImpliedVolatilityMessage(message.body)
      [] message.tag = MarketAlertMessageCode -> EncodeMarketAlertMessage(message.body)
      [] message.tag = ModifyOrderCode -> EncodeModifyOrder(message.body)
      [] message.tag = OpenInterestMessageCode -> EncodeOpenInterestMessage(message.body)
      [] message.tag = OrderbookClearMessageCode -> EncodeOrderbookClearMessage(message.body)
      [] message.tag = QuoteRequestCode -> EncodeQuoteRequest(message.body)
      [] message.tag = CommodityDefinitionCode -> EncodeCommodityDefinition(message.body)
      [] message.tag = ClassDefinitionCode -> EncodeClassDefinition(message.body)
      [] message.tag = InstrumentDefinitionCode -> EncodeInstrumentDefinition(message.body)
      [] message.tag = CombinationDefinitionCode -> EncodeCombinationDefinition(message.body)
      [] message.tag = RefreshCompleteCode -> EncodeRefreshComplete(message.body)
      [] message.tag = LogonCode -> EncodeLogon(message.body)
      [] message.tag = LogonResponseCode -> EncodeLogonResponse(message.body)
      [] message.tag = RetransmissionRequestCode -> EncodeRetransmissionRequest(message.body)
      [] message.tag = RetransmissionResponseCode -> EncodeRetransmissionResponse(message.body)
      [] message.tag = MarketStatusCode -> EncodeMarketStatus(message.body)
      [] message.tag = InstrumentStatusCode -> EncodeInstrumentStatus(message.body)
      [] message.tag = CommodityAndClassStatusCode -> EncodeCommodityAndClassStatus(message.body)
      [] message.tag = VcmTriggerCode -> EncodeVcmTrigger(message.body)
      [] message.tag = VcmEndCode -> EncodeVcmEnd(message.body)
      [] message.tag = ThmTriggerCode -> EncodeThmTrigger(message.body)
      [] message.tag = TradeCode -> EncodeTrade(message.body)
      [] message.tag = TradeAmendmentMessageCode -> EncodeTradeAmendmentMessage(message.body)
      [] message.tag = TradeStatisticsMessageCode -> EncodeTradeStatisticsMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = AddOrderCode -> DecodeAddOrder(bytes)
              [] tag = AggregateImpliedOrderCode -> DecodeAggregateImpliedOrder(bytes)
              [] tag = AggregateOrderBookUpdateMessageCode -> DecodeAggregateOrderBookUpdateMessage(bytes)
              [] tag = CalculatedOpeningPriceMessageCode -> DecodeCalculatedOpeningPriceMessage(bytes)
              [] tag = SequenceResetCode -> DecodeSequenceReset(bytes)
              [] tag = DisasterRecoverySignalMessageCode -> DecodeDisasterRecoverySignalMessage(bytes)
              [] tag = DeleteOrderCode -> DecodeDeleteOrder(bytes)
              [] tag = ImpliedVolatilityMessageCode -> DecodeImpliedVolatilityMessage(bytes)
              [] tag = MarketAlertMessageCode -> DecodeMarketAlertMessage(bytes)
              [] tag = ModifyOrderCode -> DecodeModifyOrder(bytes)
              [] tag = OpenInterestMessageCode -> DecodeOpenInterestMessage(bytes)
              [] tag = OrderbookClearMessageCode -> DecodeOrderbookClearMessage(bytes)
              [] tag = QuoteRequestCode -> DecodeQuoteRequest(bytes)
              [] tag = CommodityDefinitionCode -> DecodeCommodityDefinition(bytes)
              [] tag = ClassDefinitionCode -> DecodeClassDefinition(bytes)
              [] tag = InstrumentDefinitionCode -> DecodeInstrumentDefinition(bytes)
              [] tag = CombinationDefinitionCode -> DecodeCombinationDefinition(bytes)
              [] tag = RefreshCompleteCode -> DecodeRefreshComplete(bytes)
              [] tag = LogonCode -> DecodeLogon(bytes)
              [] tag = LogonResponseCode -> DecodeLogonResponse(bytes)
              [] tag = RetransmissionRequestCode -> DecodeRetransmissionRequest(bytes)
              [] tag = RetransmissionResponseCode -> DecodeRetransmissionResponse(bytes)
              [] tag = MarketStatusCode -> DecodeMarketStatus(bytes)
              [] tag = InstrumentStatusCode -> DecodeInstrumentStatus(bytes)
              [] tag = CommodityAndClassStatusCode -> DecodeCommodityAndClassStatus(bytes)
              [] tag = VcmTriggerCode -> DecodeVcmTrigger(bytes)
              [] tag = VcmEndCode -> DecodeVcmEnd(bytes)
              [] tag = ThmTriggerCode -> DecodeThmTrigger(bytes)
              [] tag = TradeCode -> DecodeTrade(bytes)
              [] tag = TradeAmendmentMessageCode -> DecodeTradeAmendmentMessage(bytes)
              [] tag = TradeStatisticsMessageCode -> DecodeTradeStatisticsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> AddOrderCode, body |-> ZeroAddOrder]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> AddOrderCode, body |-> one] : one \in CheckedAddOrder }
        \cup { [tag |-> AggregateImpliedOrderCode, body |-> one] : one \in CheckedAggregateImpliedOrder }
        \cup { [tag |-> AggregateOrderBookUpdateMessageCode, body |-> one] : one \in CheckedAggregateOrderBookUpdateMessage }
        \cup { [tag |-> CalculatedOpeningPriceMessageCode, body |-> one] : one \in CheckedCalculatedOpeningPriceMessage }
        \cup { [tag |-> SequenceResetCode, body |-> one] : one \in CheckedSequenceReset }
        \cup { [tag |-> DisasterRecoverySignalMessageCode, body |-> one] : one \in CheckedDisasterRecoverySignalMessage }
        \cup { [tag |-> DeleteOrderCode, body |-> one] : one \in CheckedDeleteOrder }
        \cup { [tag |-> ImpliedVolatilityMessageCode, body |-> one] : one \in CheckedImpliedVolatilityMessage }
        \cup { [tag |-> MarketAlertMessageCode, body |-> one] : one \in CheckedMarketAlertMessage }
        \cup { [tag |-> ModifyOrderCode, body |-> one] : one \in CheckedModifyOrder }
        \cup { [tag |-> OpenInterestMessageCode, body |-> one] : one \in CheckedOpenInterestMessage }
        \cup { [tag |-> OrderbookClearMessageCode, body |-> one] : one \in CheckedOrderbookClearMessage }
        \cup { [tag |-> QuoteRequestCode, body |-> one] : one \in CheckedQuoteRequest }
        \cup { [tag |-> CommodityDefinitionCode, body |-> one] : one \in CheckedCommodityDefinition }
        \cup { [tag |-> ClassDefinitionCode, body |-> one] : one \in CheckedClassDefinition }
        \cup { [tag |-> InstrumentDefinitionCode, body |-> one] : one \in CheckedInstrumentDefinition }
        \cup { [tag |-> CombinationDefinitionCode, body |-> one] : one \in CheckedCombinationDefinition }
        \cup { [tag |-> RefreshCompleteCode, body |-> one] : one \in CheckedRefreshComplete }
        \cup { [tag |-> LogonCode, body |-> one] : one \in CheckedLogon }
        \cup { [tag |-> LogonResponseCode, body |-> one] : one \in CheckedLogonResponse }
        \cup { [tag |-> RetransmissionRequestCode, body |-> one] : one \in CheckedRetransmissionRequest }
        \cup { [tag |-> RetransmissionResponseCode, body |-> one] : one \in CheckedRetransmissionResponse }
        \cup { [tag |-> MarketStatusCode, body |-> one] : one \in CheckedMarketStatus }
        \cup { [tag |-> InstrumentStatusCode, body |-> one] : one \in CheckedInstrumentStatus }
        \cup { [tag |-> CommodityAndClassStatusCode, body |-> one] : one \in CheckedCommodityAndClassStatus }
        \cup { [tag |-> VcmTriggerCode, body |-> one] : one \in CheckedVcmTrigger }
        \cup { [tag |-> VcmEndCode, body |-> one] : one \in CheckedVcmEnd }
        \cup { [tag |-> ThmTriggerCode, body |-> one] : one \in CheckedThmTrigger }
        \cup { [tag |-> TradeCode, body |-> one] : one \in CheckedTrade }
        \cup { [tag |-> TradeAmendmentMessageCode, body |-> one] : one \in CheckedTradeAmendmentMessage }
        \cup { [tag |-> TradeStatisticsMessageCode, body |-> one] : one \in CheckedTradeStatisticsMessage }

(***************************************************************************)
(* Message, framed by Msg Size                                             *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntLE(message.payload.tag, 2)
        \o EncodePayload(message.payload)

(* Msg Size counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET payload == DecodePayload(msgType.value, msgType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderCode, body |-> ZeroAddOrder]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AggregateImpliedOrderCode, body |-> ZeroAggregateImpliedOrder]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AggregateOrderBookUpdateMessageCode, body |-> ZeroAggregateOrderBookUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CalculatedOpeningPriceMessageCode, body |-> ZeroCalculatedOpeningPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetCode, body |-> ZeroSequenceReset]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DisasterRecoverySignalMessageCode, body |-> ZeroDisasterRecoverySignalMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderCode, body |-> ZeroDeleteOrder]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ImpliedVolatilityMessageCode, body |-> ZeroImpliedVolatilityMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketAlertMessageCode, body |-> ZeroMarketAlertMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderCode, body |-> ZeroModifyOrder]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> ZeroOpenInterestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderbookClearMessageCode, body |-> ZeroOrderbookClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteRequestCode, body |-> ZeroQuoteRequest]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CommodityDefinitionCode, body |-> ZeroCommodityDefinition]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ClassDefinitionCode, body |-> ZeroClassDefinition]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionCode, body |-> ZeroInstrumentDefinition]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CombinationDefinitionCode, body |-> ZeroCombinationDefinition]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshCompleteCode, body |-> ZeroRefreshComplete]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonCode, body |-> ZeroLogon]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonResponseCode, body |-> ZeroLogonResponse]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionRequestCode, body |-> ZeroRetransmissionRequest]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionResponseCode, body |-> ZeroRetransmissionResponse]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketStatusCode, body |-> ZeroMarketStatus]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentStatusCode, body |-> ZeroInstrumentStatus]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CommodityAndClassStatusCode, body |-> ZeroCommodityAndClassStatus]],
      [ZeroMessage EXCEPT !.payload = [tag |-> VcmTriggerCode, body |-> ZeroVcmTrigger]],
      [ZeroMessage EXCEPT !.payload = [tag |-> VcmEndCode, body |-> ZeroVcmEnd]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ThmTriggerCode, body |-> ZeroThmTrigger]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCode, body |-> ZeroTrade]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeAmendmentMessageCode, body |-> ZeroTradeAmendmentMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeStatisticsMessageCode, body |-> ZeroTradeStatisticsMessage]] }

(***************************************************************************)
(* Message Buffer, selected by Compression Mode                            *)
(***************************************************************************)

MessageBufferZlibCode == 1  \* 0x01
MessageBufferPlainCode == 0  \* stands for every value no other case names

MessageBufferBody ==
    [ tag : {MessageBufferZlibCode}, body : MessageBufferZlib ]
        \cup [ tag : (0 .. 255) \ {MessageBufferZlibCode}, body : { [entries |-> run] : run \in SampleLists(OneMessage) } ]

EncodeMessageBufferBody(message) ==
    CASE message.tag = MessageBufferZlibCode -> EncodeMessageBufferZlib(message.body)
      [] OTHER -> EncodeMessageList(message.body.entries)

(* How many Message a Message Buffer holds, which is what Msg Count states. *)
(* A case that is no run of them says nothing about the number, so it holds whatever was stated. *)
CountMessageBufferBody(choice, stated) ==
    CASE choice.tag = MessageBufferZlibCode -> stated
      [] OTHER -> Len(choice.body.entries)

DecodeMessageBufferBody(tag, count, bytes) ==
    LET read ==
            CASE tag = MessageBufferZlibCode -> DecodeMessageBufferZlib(bytes)
              [] OTHER -> (LET listed == ReadMessageList(bytes, count) IN IF ~listed.ok THEN Fail ELSE Ok([entries |-> listed.value], listed.rest))
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageBufferBody == [tag |-> MessageBufferZlibCode, body |-> ZeroMessageBufferZlib]

(* Each Message Buffer in turn, at the values the message it names is checked at *)
CheckedMessageBufferBody ==
    { [tag |-> MessageBufferZlibCode, body |-> one] : one \in CheckedMessageBufferZlib }
        \cup [ tag : {0, 1, 255} \ {MessageBufferZlibCode}, body : { [entries |-> run] : run \in SampleLists(OneMessage) } ]

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ pktSize       : Sample(2),
      msgCount      : 0 .. 255,
      seqNum        : Sample(4),
      sendTime      : Sample(8),
      messageBuffer : MessageBufferBody ]

EncodePacket(message) ==
    message.pktSize
        \o EncodeUIntBE(message.msgCount, 1)
        \o EncodeUIntBE(message.messageBuffer.tag, 1)
        \o message.seqNum
        \o message.sendTime
        \o EncodeMessageBufferBody(message.messageBuffer)

DecodePacket(bytes) ==
    LET pktSize == ReadBytes(bytes, 2) IN IF ~pktSize.ok THEN Fail ELSE
    LET msgCount == ReadUIntBE(pktSize.rest, 1) IN IF ~msgCount.ok THEN Fail ELSE
    LET compressionMode == ReadUIntBE(msgCount.rest, 1) IN IF ~compressionMode.ok THEN Fail ELSE
    LET seqNum == ReadBytes(compressionMode.rest, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET sendTime == ReadBytes(seqNum.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET messageBuffer == DecodeMessageBufferBody(compressionMode.value, msgCount.value, sendTime.rest) IN IF ~messageBuffer.ok THEN Fail ELSE
    Ok([ pktSize       |-> pktSize.value,
         msgCount      |-> msgCount.value,
         seqNum        |-> seqNum.value,
         sendTime      |-> sendTime.value,
         messageBuffer |-> messageBuffer.value ], messageBuffer.rest)

ZeroPacket ==
    [ pktSize       |-> [i \in 1 .. 2 |-> 0],
      msgCount      |-> 0,
      seqNum        |-> [i \in 1 .. 4 |-> 0],
      sendTime      |-> [i \in 1 .. 8 |-> 0],
      messageBuffer |-> ZeroMessageBufferBody ]

(* Packet at zero, then each field in turn at the values it is checked at *)
(* Msg Count is varied with the Message Buffer it counts, which is read as many as it says *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.pktSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.msgCount = one] : one \in {0, 1, 255} }
        \cup { [ZeroPacket EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sendTime = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.msgCount = CountMessageBufferBody(one, 0), !.messageBuffer = one] : one \in CheckedMessageBufferBody }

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

(* Every Message Buffer decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageBufferZlib ==
    \A message \in CheckedMessageBufferZlib :
        LET read == DecodeMessageBufferZlib(EncodeMessageBufferZlib(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrder ==
    \A message \in CheckedAddOrder :
        LET read == DecodeAddOrder(EncodeAddOrder(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aggregate Implied Order decodes back to what was encoded, and leaves nothing over *)
RoundTripAggregateImpliedOrder ==
    \A message \in CheckedAggregateImpliedOrder :
        LET read == DecodeAggregateImpliedOrder(EncodeAggregateImpliedOrder(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Book Entry decodes back to what was encoded, and leaves nothing over *)
RoundTripBookEntry ==
    \A message \in CheckedBookEntry :
        LET read == DecodeBookEntry(EncodeBookEntry(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aggregate Order Book Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAggregateOrderBookUpdateMessage ==
    \A message \in CheckedAggregateOrderBookUpdateMessage :
        LET read == DecodeAggregateOrderBookUpdateMessage(EncodeAggregateOrderBookUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Calculated Opening Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCalculatedOpeningPriceMessage ==
    \A message \in CheckedCalculatedOpeningPriceMessage :
        LET read == DecodeCalculatedOpeningPriceMessage(EncodeCalculatedOpeningPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Reset decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceReset ==
    \A message \in CheckedSequenceReset :
        LET read == DecodeSequenceReset(EncodeSequenceReset(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Disaster Recovery Signal Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDisasterRecoverySignalMessage ==
    \A message \in CheckedDisasterRecoverySignalMessage :
        LET read == DecodeDisasterRecoverySignalMessage(EncodeDisasterRecoverySignalMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Delete Order decodes back to what was encoded, and leaves nothing over *)
RoundTripDeleteOrder ==
    \A message \in CheckedDeleteOrder :
        LET read == DecodeDeleteOrder(EncodeDeleteOrder(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Implied Volatility Message decodes back to what was encoded, and leaves nothing over *)
RoundTripImpliedVolatilityMessage ==
    \A message \in CheckedImpliedVolatilityMessage :
        LET read == DecodeImpliedVolatilityMessage(EncodeImpliedVolatilityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Alert Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketAlertMessage ==
    \A message \in CheckedMarketAlertMessage :
        LET read == DecodeMarketAlertMessage(EncodeMarketAlertMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrder ==
    \A message \in CheckedModifyOrder :
        LET read == DecodeModifyOrder(EncodeModifyOrder(message))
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

(* Every Orderbook Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookClearMessage ==
    \A message \in CheckedOrderbookClearMessage :
        LET read == DecodeOrderbookClearMessage(EncodeOrderbookClearMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequest ==
    \A message \in CheckedQuoteRequest :
        LET read == DecodeQuoteRequest(EncodeQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripCommodityDefinition ==
    \A message \in CheckedCommodityDefinition :
        LET read == DecodeCommodityDefinition(EncodeCommodityDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Class Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripClassDefinition ==
    \A message \in CheckedClassDefinition :
        LET read == DecodeClassDefinition(EncodeClassDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDefinition ==
    \A message \in CheckedInstrumentDefinition :
        LET read == DecodeInstrumentDefinition(EncodeInstrumentDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Combination Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripCombinationDefinition ==
    \A message \in CheckedCombinationDefinition :
        LET read == DecodeCombinationDefinition(EncodeCombinationDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Complete decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshComplete ==
    \A message \in CheckedRefreshComplete :
        LET read == DecodeRefreshComplete(EncodeRefreshComplete(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon decodes back to what was encoded, and leaves nothing over *)
RoundTripLogon ==
    \A message \in CheckedLogon :
        LET read == DecodeLogon(EncodeLogon(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonResponse ==
    \A message \in CheckedLogonResponse :
        LET read == DecodeLogonResponse(EncodeLogonResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Request decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionRequest ==
    \A message \in CheckedRetransmissionRequest :
        LET read == DecodeRetransmissionRequest(EncodeRetransmissionRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmission Response decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmissionResponse ==
    \A message \in CheckedRetransmissionResponse :
        LET read == DecodeRetransmissionResponse(EncodeRetransmissionResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Status decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStatus ==
    \A message \in CheckedMarketStatus :
        LET read == DecodeMarketStatus(EncodeMarketStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Status decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentStatus ==
    \A message \in CheckedInstrumentStatus :
        LET read == DecodeInstrumentStatus(EncodeInstrumentStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity And Class Status decodes back to what was encoded, and leaves nothing over *)
RoundTripCommodityAndClassStatus ==
    \A message \in CheckedCommodityAndClassStatus :
        LET read == DecodeCommodityAndClassStatus(EncodeCommodityAndClassStatus(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Vcm Trigger decodes back to what was encoded, and leaves nothing over *)
RoundTripVcmTrigger ==
    \A message \in CheckedVcmTrigger :
        LET read == DecodeVcmTrigger(EncodeVcmTrigger(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Vcm End decodes back to what was encoded, and leaves nothing over *)
RoundTripVcmEnd ==
    \A message \in CheckedVcmEnd :
        LET read == DecodeVcmEnd(EncodeVcmEnd(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Thm Trigger decodes back to what was encoded, and leaves nothing over *)
RoundTripThmTrigger ==
    \A message \in CheckedThmTrigger :
        LET read == DecodeThmTrigger(EncodeThmTrigger(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade decodes back to what was encoded, and leaves nothing over *)
RoundTripTrade ==
    \A message \in CheckedTrade :
        LET read == DecodeTrade(EncodeTrade(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Amendment Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeAmendmentMessage ==
    \A message \in CheckedTradeAmendmentMessage :
        LET read == DecodeTradeAmendmentMessage(EncodeTradeAmendmentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Statistics Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeStatisticsMessage ==
    \A message \in CheckedTradeStatisticsMessage :
        LET read == DecodeTradeStatisticsMessage(EncodeTradeStatisticsMessage(message))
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

(* A Message Buffer is selected by the Compression Mode it is written under *)
SelectsMessageBufferBody ==
    \A message \in CheckedMessageBufferBody :
        LET sent == EncodeMessageBufferBody(message)
            read == DecodeMessageBufferBody(message.tag, CountMessageBufferBody(message, 0), sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Msg Size is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* Message Buffer laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageBufferZlib ==
    << [ value |-> [ transformed |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Message Buffer writes every byte where the model places it, and reads it from there *)
LayoutMessageBufferZlib ==
    \A at \in DOMAIN LaidMessageBufferZlib :
        LET laid == LaidMessageBufferZlib[at]
            read == DecodeMessageBufferZlib(laid.sent)
        IN  /\ EncodeMessageBufferZlib(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrder ==
    << [ value |-> [ orderbookId       |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     price             |-> Placed(13, 8),
                     quantity          |-> Placed(21, 4),
                     side              |-> Placed(25, 1),
                     lotType           |-> Placed(26, 1),
                     orderType         |-> Placed(27, 1),
                     orderBookPosition |-> Placed(28, 4),
                     filler1           |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Add Order writes every byte where the model places it, and reads it from there *)
LayoutAddOrder ==
    \A at \in DOMAIN LaidAddOrder :
        LET laid == LaidAddOrder[at]
            read == DecodeAddOrder(laid.sent)
        IN  /\ EncodeAddOrder(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aggregate Implied Order laid out: what each field holds, and the bytes the model sends it as *)
LaidAggregateImpliedOrder ==
    << [ value |-> [ orderbookId     |-> Placed(1, 4),
                     impliedPrice    |-> Placed(5, 8),
                     impliedQuantity |-> Placed(13, 8),
                     side            |-> Placed(21, 1),
                     filler1         |-> Placed(22, 1) ],
         sent  |-> Placed(1, 22) ] >>

(* Aggregate Implied Order writes every byte where the model places it, and reads it from there *)
LayoutAggregateImpliedOrder ==
    \A at \in DOMAIN LaidAggregateImpliedOrder :
        LET laid == LaidAggregateImpliedOrder[at]
            read == DecodeAggregateImpliedOrder(laid.sent)
        IN  /\ EncodeAggregateImpliedOrder(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Book Entry laid out: what each field holds, and the bytes the model sends it as *)
LaidBookEntry ==
    << [ value |-> [ aggregateQuantity |-> Placed(1, 8),
                     price             |-> Placed(9, 8),
                     numberOfOrders    |-> Placed(17, 4),
                     side              |-> Placed(21, 1),
                     filler1           |-> Placed(22, 1),
                     priceLevel        |-> Placed(23, 1),
                     updateAction      |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

(* Book Entry writes every byte where the model places it, and reads it from there *)
LayoutBookEntry ==
    \A at \in DOMAIN LaidBookEntry :
        LET laid == LaidBookEntry[at]
            read == DecodeBookEntry(laid.sent)
        IN  /\ EncodeBookEntry(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aggregate Order Book Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAggregateOrderBookUpdateMessage ==
    << [ value |-> [ orderbookId |-> Placed(1, 4),
                     filler3     |-> Placed(5, 3),
                     bookEntry   |-> <<LaidBookEntry[1].value, LaidBookEntry[1].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o LaidBookEntry[1].sent \o LaidBookEntry[1].sent ] >>

(* Aggregate Order Book Update Message writes every byte where the model places it, and reads it from there *)
LayoutAggregateOrderBookUpdateMessage ==
    \A at \in DOMAIN LaidAggregateOrderBookUpdateMessage :
        LET laid == LaidAggregateOrderBookUpdateMessage[at]
            read == DecodeAggregateOrderBookUpdateMessage(laid.sent)
        IN  /\ EncodeAggregateOrderBookUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Calculated Opening Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCalculatedOpeningPriceMessage ==
    << [ value |-> [ orderbookId               |-> Placed(1, 4),
                     calculatedOpeningPrice    |-> Placed(5, 8),
                     filler4                   |-> Placed(13, 4),
                     calculatedOpeningQuantity |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Calculated Opening Price Message writes every byte where the model places it, and reads it from there *)
LayoutCalculatedOpeningPriceMessage ==
    \A at \in DOMAIN LaidCalculatedOpeningPriceMessage :
        LET laid == LaidCalculatedOpeningPriceMessage[at]
            read == DecodeCalculatedOpeningPriceMessage(laid.sent)
        IN  /\ EncodeCalculatedOpeningPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Reset laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceReset ==
    << [ value |-> [ newSeqNo |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Sequence Reset writes every byte where the model places it, and reads it from there *)
LayoutSequenceReset ==
    \A at \in DOMAIN LaidSequenceReset :
        LET laid == LaidSequenceReset[at]
            read == DecodeSequenceReset(laid.sent)
        IN  /\ EncodeSequenceReset(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Disaster Recovery Signal Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDisasterRecoverySignalMessage ==
    << [ value |-> [ drStatus |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Disaster Recovery Signal Message writes every byte where the model places it, and reads it from there *)
LayoutDisasterRecoverySignalMessage ==
    \A at \in DOMAIN LaidDisasterRecoverySignalMessage :
        LET laid == LaidDisasterRecoverySignalMessage[at]
            read == DecodeDisasterRecoverySignalMessage(laid.sent)
        IN  /\ EncodeDisasterRecoverySignalMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrder ==
    << [ value |-> [ orderbookId |-> Placed(1, 4),
                     orderId     |-> Placed(5, 8),
                     side        |-> Placed(13, 1),
                     filler1     |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Delete Order writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrder ==
    \A at \in DOMAIN LaidDeleteOrder :
        LET laid == LaidDeleteOrder[at]
            read == DecodeDeleteOrder(laid.sent)
        IN  /\ EncodeDeleteOrder(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Implied Volatility Message laid out: what each field holds, and the bytes the model sends it as *)
LaidImpliedVolatilityMessage ==
    << [ value |-> [ orderbookId       |-> Placed(1, 4),
                     impliedVolatility |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Implied Volatility Message writes every byte where the model places it, and reads it from there *)
LayoutImpliedVolatilityMessage ==
    \A at \in DOMAIN LaidImpliedVolatilityMessage :
        LET laid == LaidImpliedVolatilityMessage[at]
            read == DecodeImpliedVolatilityMessage(laid.sent)
        IN  /\ EncodeImpliedVolatilityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Alert Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketAlertMessage ==
    LET first ==
            [ alertId      |-> Placed(1, 8),
              source       |-> Placed(9, 1),
              header       |-> Placed(10, 320),
              lastFragment |-> Placed(330, 1),
              priority     |-> Placed(331, 1),
              noofLines    |-> 76,
              content      |-> Placed(333, 320) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 331) \o <<76>> \o Placed(333, 320) ],
       [ value |-> [first EXCEPT !.alertId = Paged(1, 8), !.source = Paged(9, 1), !.header = Paged(10, 320), !.lastFragment = Paged(330, 1), !.priority = Paged(331, 1), !.noofLines = 1, !.content = Paged(333, 320)],
         sent  |-> Paged(1, 331) \o <<1>> \o Paged(333, 320) ] >>

(* Market Alert Message writes every byte where the model places it, and reads it from there *)
LayoutMarketAlertMessage ==
    \A at \in DOMAIN LaidMarketAlertMessage :
        LET laid == LaidMarketAlertMessage[at]
            read == DecodeMarketAlertMessage(laid.sent)
        IN  /\ EncodeMarketAlertMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrder ==
    << [ value |-> [ orderbookId       |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     price             |-> Placed(13, 8),
                     quantity          |-> Placed(21, 4),
                     side              |-> Placed(25, 1),
                     filler2           |-> Placed(26, 2),
                     orderType         |-> Placed(28, 1),
                     orderBookPosition |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Modify Order writes every byte where the model places it, and reads it from there *)
LayoutModifyOrder ==
    \A at \in DOMAIN LaidModifyOrder :
        LET laid == LaidModifyOrder[at]
            read == DecodeModifyOrder(laid.sent)
        IN  /\ EncodeModifyOrder(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenInterestMessage ==
    << [ value |-> [ dayIndicator    |-> Placed(1, 2),
                     filler6         |-> Placed(3, 6),
                     orderbookId     |-> Placed(9, 4),
                     settlementPrice |-> Placed(13, 4),
                     grossOi         |-> Placed(17, 4),
                     netOi           |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Open Interest Message writes every byte where the model places it, and reads it from there *)
LayoutOpenInterestMessage ==
    \A at \in DOMAIN LaidOpenInterestMessage :
        LET laid == LaidOpenInterestMessage[at]
            read == DecodeOpenInterestMessage(laid.sent)
        IN  /\ EncodeOpenInterestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookClearMessage ==
    << [ value |-> [ orderbookId |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Orderbook Clear Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookClearMessage ==
    \A at \in DOMAIN LaidOrderbookClearMessage :
        LET laid == LaidOrderbookClearMessage[at]
            read == DecodeOrderbookClearMessage(laid.sent)
        IN  /\ EncodeOrderbookClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequest ==
    << [ value |-> [ orderbookId   |-> Placed(1, 4),
                     quoteQuantity |-> Placed(5, 4),
                     bidAskFlag    |-> Placed(9, 1),
                     filler3       |-> Placed(10, 3) ],
         sent  |-> Placed(1, 12) ] >>

(* Quote Request writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequest ==
    \A at \in DOMAIN LaidQuoteRequest :
        LET laid == LaidQuoteRequest[at]
            read == DecodeQuoteRequest(laid.sent)
        IN  /\ EncodeQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidCommodityDefinition ==
    << [ value |-> [ commodityCode            |-> Placed(1, 4),
                     commodityName            |-> Placed(5, 40),
                     commodityId              |-> Placed(45, 6),
                     underlyingCode           |-> Placed(51, 20),
                     underlyingType           |-> Placed(71, 1),
                     decimalInUnderlyingPrice |-> Placed(72, 2),
                     baseCurrency             |-> Placed(74, 3),
                     effectiveTomorrow        |-> Placed(77, 1),
                     filler5                  |-> Placed(78, 5) ],
         sent  |-> Placed(1, 82) ] >>

(* Commodity Definition writes every byte where the model places it, and reads it from there *)
LayoutCommodityDefinition ==
    \A at \in DOMAIN LaidCommodityDefinition :
        LET laid == LaidCommodityDefinition[at]
            read == DecodeCommodityDefinition(laid.sent)
        IN  /\ EncodeCommodityDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Class Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidClassDefinition ==
    << [ value |-> [ instrumentClassId     |-> Placed(1, 14),
                     instrumentClassKey    |-> Placed(15, 4),
                     keyType               |-> Placed(19, 1),
                     instrumentClassName   |-> Placed(20, 40),
                     exchange              |-> Placed(60, 2),
                     market                |-> Placed(62, 2),
                     instrumentGroup       |-> Placed(64, 2),
                     commodityCode         |-> Placed(66, 4),
                     instrumentTypeId      |-> Placed(70, 8),
                     instrumentTypeKey     |-> Placed(78, 4),
                     filler3               |-> Placed(82, 3),
                     priceQuotationFactor  |-> Placed(85, 4),
                     contractSize          |-> Placed(89, 4),
                     decimalInContractSize |-> Placed(93, 2),
                     decimalInStrikePrice  |-> Placed(95, 2),
                     decimalInPrice        |-> Placed(97, 2),
                     tickSize              |-> Placed(99, 8),
                     tradable              |-> Placed(107, 1),
                     baseCurrency          |-> Placed(108, 3),
                     settlementCurrencyId  |-> Placed(111, 3),
                     effectiveTomorrow     |-> Placed(114, 1),
                     filler2               |-> Placed(115, 2) ],
         sent  |-> Placed(1, 116) ] >>

(* Class Definition writes every byte where the model places it, and reads it from there *)
LayoutClassDefinition ==
    \A at \in DOMAIN LaidClassDefinition :
        LET laid == LaidClassDefinition[at]
            read == DecodeClassDefinition(laid.sent)
        IN  /\ EncodeClassDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDefinition ==
    << [ value |-> [ orderbookId                    |-> Placed(1, 4),
                     symbol                         |-> Placed(5, 32),
                     instrumentClassKey             |-> Placed(37, 4),
                     market                         |-> Placed(41, 2),
                     instrumentGroup                |-> Placed(43, 2),
                     modifier                       |-> Placed(45, 2),
                     commodityCode                  |-> Placed(47, 4),
                     lastTradingDate                |-> Placed(51, 4),
                     lastTradingTime                |-> Placed(55, 8),
                     strikePrice                    |-> Placed(63, 8),
                     effectiveLastTradingDate       |-> Placed(71, 4),
                     firstTradingDate               |-> Placed(75, 4),
                     firstTradingTime               |-> Placed(79, 8),
                     filler3                        |-> Placed(87, 3),
                     instrumentStatusCode           |-> Placed(90, 1),
                     instrumentContractSize         |-> Placed(91, 4),
                     instrumentPriceQuotationFactor |-> Placed(95, 4),
                     numberOfLegs                   |-> Placed(99, 1),
                     vcmFlag                        |-> Placed(100, 1),
                     isinCode                       |-> Placed(101, 12),
                     effectiveTomorrow              |-> Placed(113, 1),
                     secondFiller3                  |-> Placed(114, 3) ],
         sent  |-> Placed(1, 116) ] >>

(* Instrument Definition writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDefinition ==
    \A at \in DOMAIN LaidInstrumentDefinition :
        LET laid == LaidInstrumentDefinition[at]
            read == DecodeInstrumentDefinition(laid.sent)
        IN  /\ EncodeInstrumentDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Combination Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidCombinationDefinition ==
    << [ value |-> [ comboOrderbookId |-> Placed(1, 4),
                     legOrderbookId   |-> Placed(5, 4),
                     filler3          |-> Placed(9, 3),
                     legSide          |-> Placed(12, 1),
                     legRatio         |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Combination Definition writes every byte where the model places it, and reads it from there *)
LayoutCombinationDefinition ==
    \A at \in DOMAIN LaidCombinationDefinition :
        LET laid == LaidCombinationDefinition[at]
            read == DecodeCombinationDefinition(laid.sent)
        IN  /\ EncodeCombinationDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Complete laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshComplete ==
    << [ value |-> [ lastSeqNum |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Refresh Complete writes every byte where the model places it, and reads it from there *)
LayoutRefreshComplete ==
    \A at \in DOMAIN LaidRefreshComplete :
        LET laid == LaidRefreshComplete[at]
            read == DecodeRefreshComplete(laid.sent)
        IN  /\ EncodeRefreshComplete(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon laid out: what each field holds, and the bytes the model sends it as *)
LaidLogon ==
    << [ value |-> [ username |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Logon writes every byte where the model places it, and reads it from there *)
LayoutLogon ==
    \A at \in DOMAIN LaidLogon :
        LET laid == LaidLogon[at]
            read == DecodeLogon(laid.sent)
        IN  /\ EncodeLogon(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonResponse ==
    << [ value |-> [ sessionStatus |-> Placed(1, 1),
                     filler3       |-> Placed(2, 3) ],
         sent  |-> Placed(1, 4) ] >>

(* Logon Response writes every byte where the model places it, and reads it from there *)
LayoutLogonResponse ==
    \A at \in DOMAIN LaidLogonResponse :
        LET laid == LaidLogonResponse[at]
            read == DecodeLogonResponse(laid.sent)
        IN  /\ EncodeLogonResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Request laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionRequest ==
    << [ value |-> [ channelId   |-> Placed(1, 2),
                     filler2     |-> Placed(3, 2),
                     beginSeqNum |-> Placed(5, 4),
                     endSeqNum   |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Retransmission Request writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionRequest ==
    \A at \in DOMAIN LaidRetransmissionRequest :
        LET laid == LaidRetransmissionRequest[at]
            read == DecodeRetransmissionRequest(laid.sent)
        IN  /\ EncodeRetransmissionRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmission Response laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmissionResponse ==
    << [ value |-> [ channelId     |-> Placed(1, 2),
                     retransStatus |-> Placed(3, 1),
                     filler1       |-> Placed(4, 1),
                     beginSeqNum   |-> Placed(5, 4),
                     endSeqNum     |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Retransmission Response writes every byte where the model places it, and reads it from there *)
LayoutRetransmissionResponse ==
    \A at \in DOMAIN LaidRetransmissionResponse :
        LET laid == LaidRetransmissionResponse[at]
            read == DecodeRetransmissionResponse(laid.sent)
        IN  /\ EncodeRetransmissionResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Status laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStatus ==
    << [ value |-> [ stateLevel         |-> Placed(1, 1),
                     statusMarket       |-> Placed(2, 4),
                     instrumentTypeKey  |-> Placed(6, 4),
                     instrumentClassKey |-> Placed(10, 4),
                     filler4            |-> Placed(14, 4),
                     actualStartTime    |-> Placed(18, 8),
                     plannedStartTime   |-> Placed(26, 8),
                     state              |-> Placed(34, 2),
                     filler1            |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Market Status writes every byte where the model places it, and reads it from there *)
LayoutMarketStatus ==
    \A at \in DOMAIN LaidMarketStatus :
        LET laid == LaidMarketStatus[at]
            read == DecodeMarketStatus(laid.sent)
        IN  /\ EncodeMarketStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Status laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentStatus ==
    << [ value |-> [ orderbookId          |-> Placed(1, 4),
                     suspensionIndicator  |-> Placed(5, 1),
                     instrumentStatusCode |-> Placed(6, 1),
                     filler2              |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Instrument Status writes every byte where the model places it, and reads it from there *)
LayoutInstrumentStatus ==
    \A at \in DOMAIN LaidInstrumentStatus :
        LET laid == LaidInstrumentStatus[at]
            read == DecodeInstrumentStatus(laid.sent)
        IN  /\ EncodeInstrumentStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity And Class Status laid out: what each field holds, and the bytes the model sends it as *)
LaidCommodityAndClassStatus ==
    << [ value |-> [ commodityCode      |-> Placed(1, 4),
                     instrumentClassKey |-> Placed(5, 4),
                     suspended          |-> Placed(9, 1),
                     filler1            |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Commodity And Class Status writes every byte where the model places it, and reads it from there *)
LayoutCommodityAndClassStatus ==
    \A at \in DOMAIN LaidCommodityAndClassStatus :
        LET laid == LaidCommodityAndClassStatus[at]
            read == DecodeCommodityAndClassStatus(laid.sent)
        IN  /\ EncodeCommodityAndClassStatus(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Vcm Trigger laid out: what each field holds, and the bytes the model sends it as *)
LaidVcmTrigger ==
    << [ value |-> [ orderbookId         |-> Placed(1, 4),
                     coolingOffStartTime |-> Placed(5, 8),
                     coolingOffEndTime   |-> Placed(13, 8),
                     vcmReferencePrice   |-> Placed(21, 8),
                     vcmLowerPrice       |-> Placed(29, 8),
                     vcmUpperPrice       |-> Placed(37, 8),
                     filler2             |-> Placed(45, 2) ],
         sent  |-> Placed(1, 46) ] >>

(* Vcm Trigger writes every byte where the model places it, and reads it from there *)
LayoutVcmTrigger ==
    \A at \in DOMAIN LaidVcmTrigger :
        LET laid == LaidVcmTrigger[at]
            read == DecodeVcmTrigger(laid.sent)
        IN  /\ EncodeVcmTrigger(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Vcm End laid out: what each field holds, and the bytes the model sends it as *)
LaidVcmEnd ==
    << [ value |-> [ orderbookId         |-> Placed(1, 4),
                     coolingOffStartTime |-> Placed(5, 8),
                     coolingOffEndTime   |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Vcm End writes every byte where the model places it, and reads it from there *)
LayoutVcmEnd ==
    \A at \in DOMAIN LaidVcmEnd :
        LET laid == LaidVcmEnd[at]
            read == DecodeVcmEnd(laid.sent)
        IN  /\ EncodeVcmEnd(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Thm Trigger laid out: what each field holds, and the bytes the model sends it as *)
LaidThmTrigger ==
    << [ value |-> [ instrumentClassKey |-> Placed(1, 4),
                     filler10           |-> Placed(5, 10) ],
         sent  |-> Placed(1, 14) ] >>

(* Thm Trigger writes every byte where the model places it, and reads it from there *)
LayoutThmTrigger ==
    \A at \in DOMAIN LaidThmTrigger :
        LET laid == LaidThmTrigger[at]
            read == DecodeThmTrigger(laid.sent)
        IN  /\ EncodeThmTrigger(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade laid out: what each field holds, and the bytes the model sends it as *)
LaidTrade ==
    << [ value |-> [ orderbookId    |-> Placed(1, 4),
                     orderId        |-> Placed(5, 8),
                     price          |-> Placed(13, 8),
                     tradeId        |-> Placed(21, 8),
                     matchId        |-> Placed(29, 8),
                     side           |-> Placed(37, 1),
                     tradeSubType   |-> Placed(38, 1),
                     tradeCondition |-> Placed(39, 1),
                     filler3        |-> Placed(40, 3),
                     quantity       |-> Placed(43, 4),
                     tradeTime      |-> Placed(47, 8) ],
         sent  |-> Placed(1, 54) ] >>

(* Trade writes every byte where the model places it, and reads it from there *)
LayoutTrade ==
    \A at \in DOMAIN LaidTrade :
        LET laid == LaidTrade[at]
            read == DecodeTrade(laid.sent)
        IN  /\ EncodeTrade(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Amendment Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeAmendmentMessage ==
    << [ value |-> [ orderbookId            |-> Placed(1, 4),
                     tradeId                |-> Placed(5, 8),
                     price                  |-> Placed(13, 8),
                     quantity               |-> Placed(21, 4),
                     amendmentExecutionTime |-> Placed(25, 8),
                     tradeState             |-> Placed(33, 1),
                     filler3                |-> Placed(34, 3) ],
         sent  |-> Placed(1, 36) ] >>

(* Trade Amendment Message writes every byte where the model places it, and reads it from there *)
LayoutTradeAmendmentMessage ==
    \A at \in DOMAIN LaidTradeAmendmentMessage :
        LET laid == LaidTradeAmendmentMessage[at]
            read == DecodeTradeAmendmentMessage(laid.sent)
        IN  /\ EncodeTradeAmendmentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Statistics Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeStatisticsMessage ==
    << [ value |-> [ orderbookId       |-> Placed(1, 4),
                     lastPrice         |-> Placed(5, 8),
                     session           |-> Placed(13, 1),
                     openPrice         |-> Placed(14, 8),
                     highPrice         |-> Placed(22, 8),
                     lowPrice          |-> Placed(30, 8),
                     tradeReportVolume |-> Placed(38, 8),
                     turnover          |-> Placed(46, 8),
                     filler3           |-> Placed(54, 3) ],
         sent  |-> Placed(1, 56) ] >>

(* Trade Statistics Message writes every byte where the model places it, and reads it from there *)
LayoutTradeStatisticsMessage ==
    \A at \in DOMAIN LaidTradeStatisticsMessage :
        LET laid == LaidTradeStatisticsMessage[at]
            read == DecodeTradeStatisticsMessage(laid.sent)
        IN  /\ EncodeTradeStatisticsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> AddOrderCode, body |-> LaidAddOrder[1].value] ],
         sent  |-> <<36, 0, 74, 1>> \o LaidAddOrder[1].sent ],
       [ value |-> [ payload |-> [tag |-> AggregateImpliedOrderCode, body |-> LaidAggregateImpliedOrder[1].value] ],
         sent  |-> <<26, 0, 81, 1>> \o LaidAggregateImpliedOrder[1].sent ],
       [ value |-> [ payload |-> [tag |-> AggregateOrderBookUpdateMessageCode, body |-> LaidAggregateOrderBookUpdateMessage[1].value] ],
         sent  |-> <<60, 0, 97, 1>> \o LaidAggregateOrderBookUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CalculatedOpeningPriceMessageCode, body |-> LaidCalculatedOpeningPriceMessage[1].value] ],
         sent  |-> <<28, 0, 108, 1>> \o LaidCalculatedOpeningPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SequenceResetCode, body |-> LaidSequenceReset[1].value] ],
         sent  |-> <<8, 0, 100, 0>> \o LaidSequenceReset[1].sent ],
       [ value |-> [ payload |-> [tag |-> DisasterRecoverySignalMessageCode, body |-> LaidDisasterRecoverySignalMessage[1].value] ],
         sent  |-> <<8, 0, 105, 0>> \o LaidDisasterRecoverySignalMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeleteOrderCode, body |-> LaidDeleteOrder[1].value] ],
         sent  |-> <<18, 0, 76, 1>> \o LaidDeleteOrder[1].sent ],
       [ value |-> [ payload |-> [tag |-> ImpliedVolatilityMessageCode, body |-> LaidImpliedVolatilityMessage[1].value] ],
         sent  |-> <<12, 0, 111, 1>> \o LaidImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketAlertMessageCode, body |-> LaidMarketAlertMessage[1].value] ],
         sent  |-> <<144, 2, 67, 1>> \o LaidMarketAlertMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderCode, body |-> LaidModifyOrder[1].value] ],
         sent  |-> <<36, 0, 75, 1>> \o LaidModifyOrder[1].sent ],
       [ value |-> [ payload |-> [tag |-> OpenInterestMessageCode, body |-> LaidOpenInterestMessage[1].value] ],
         sent  |-> <<28, 0, 110, 1>> \o LaidOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderbookClearMessageCode, body |-> LaidOrderbookClearMessage[1].value] ],
         sent  |-> <<8, 0, 79, 1>> \o LaidOrderbookClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteRequestCode, body |-> LaidQuoteRequest[1].value] ],
         sent  |-> <<16, 0, 80, 1>> \o LaidQuoteRequest[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommodityDefinitionCode, body |-> LaidCommodityDefinition[1].value] ],
         sent  |-> <<86, 0, 45, 1>> \o LaidCommodityDefinition[1].sent ],
       [ value |-> [ payload |-> [tag |-> ClassDefinitionCode, body |-> LaidClassDefinition[1].value] ],
         sent  |-> <<120, 0, 46, 1>> \o LaidClassDefinition[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDefinitionCode, body |-> LaidInstrumentDefinition[1].value] ],
         sent  |-> <<120, 0, 48, 1>> \o LaidInstrumentDefinition[1].sent ],
       [ value |-> [ payload |-> [tag |-> CombinationDefinitionCode, body |-> LaidCombinationDefinition[1].value] ],
         sent  |-> <<20, 0, 49, 1>> \o LaidCombinationDefinition[1].sent ],
       [ value |-> [ payload |-> [tag |-> RefreshCompleteCode, body |-> LaidRefreshComplete[1].value] ],
         sent  |-> <<8, 0, 203, 0>> \o LaidRefreshComplete[1].sent ],
       [ value |-> [ payload |-> [tag |-> LogonCode, body |-> LaidLogon[1].value] ],
         sent  |-> <<16, 0, 101, 0>> \o LaidLogon[1].sent ],
       [ value |-> [ payload |-> [tag |-> LogonResponseCode, body |-> LaidLogonResponse[1].value] ],
         sent  |-> <<8, 0, 102, 0>> \o LaidLogonResponse[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionRequestCode, body |-> LaidRetransmissionRequest[1].value] ],
         sent  |-> <<16, 0, 201, 0>> \o LaidRetransmissionRequest[1].sent ],
       [ value |-> [ payload |-> [tag |-> RetransmissionResponseCode, body |-> LaidRetransmissionResponse[1].value] ],
         sent  |-> <<16, 0, 202, 0>> \o LaidRetransmissionResponse[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketStatusCode, body |-> LaidMarketStatus[1].value] ],
         sent  |-> <<40, 0, 64, 1>> \o LaidMarketStatus[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentStatusCode, body |-> LaidInstrumentStatus[1].value] ],
         sent  |-> <<12, 0, 65, 1>> \o LaidInstrumentStatus[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommodityAndClassStatusCode, body |-> LaidCommodityAndClassStatus[1].value] ],
         sent  |-> <<14, 0, 66, 1>> \o LaidCommodityAndClassStatus[1].sent ],
       [ value |-> [ payload |-> [tag |-> VcmTriggerCode, body |-> LaidVcmTrigger[1].value] ],
         sent  |-> <<50, 0, 68, 1>> \o LaidVcmTrigger[1].sent ],
       [ value |-> [ payload |-> [tag |-> VcmEndCode, body |-> LaidVcmEnd[1].value] ],
         sent  |-> <<24, 0, 69, 1>> \o LaidVcmEnd[1].sent ],
       [ value |-> [ payload |-> [tag |-> ThmTriggerCode, body |-> LaidThmTrigger[1].value] ],
         sent  |-> <<18, 0, 70, 1>> \o LaidThmTrigger[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeCode, body |-> LaidTrade[1].value] ],
         sent  |-> <<58, 0, 94, 1>> \o LaidTrade[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeAmendmentMessageCode, body |-> LaidTradeAmendmentMessage[1].value] ],
         sent  |-> <<40, 0, 100, 1>> \o LaidTradeAmendmentMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeStatisticsMessageCode, body |-> LaidTradeStatisticsMessage[1].value] ],
         sent  |-> <<60, 0, 104, 1>> \o LaidTradeStatisticsMessage[1].sent ] >>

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
    LET first ==
            [ pktSize       |-> Placed(1, 2),
              msgCount      |-> 3,
              seqNum        |-> Placed(5, 4),
              sendTime      |-> Placed(9, 8),
              messageBuffer |-> [tag |-> MessageBufferZlibCode, body |-> LaidMessageBufferZlib[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<3, 1>> \o Placed(5, 12) \o LaidMessageBufferZlib[1].sent ],
       [ value |-> [first EXCEPT !.msgCount = 2, !.messageBuffer = [tag |-> 4, body |-> [entries |-> <<LaidMessage[1].value, LaidMessage[2].value>>]]],
         sent  |-> Placed(1, 2) \o <<2, 4>> \o Placed(5, 12) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

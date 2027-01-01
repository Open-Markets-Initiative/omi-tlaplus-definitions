--------------- MODULE HkexDerivatives_CombinedRetrans_v1_47 ---------------
(***************************************************************************)
(* Hong Kong Exchanges and Clearing Orion Market Data Derivatives Combined *)
(* Retransmission v1.47                                                    *)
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
(* Book Entry: 24 bytes                                                    *)
(***************************************************************************)

BookEntry ==
    [ aggregateQuantity : Sample(8),
      price             : Sample(4),
      numberOfOrders    : Sample(4),
      side              : Sample(1),
      filler1           : Sample(1),
      priceLevel        : Sample(1),
      updateAction      : Sample(1),
      filler4           : Sample(4) ]

EncodeBookEntry(message) ==
    message.aggregateQuantity
        \o message.price
        \o message.numberOfOrders
        \o message.side
        \o message.filler1
        \o message.priceLevel
        \o message.updateAction
        \o message.filler4

DecodeBookEntry(bytes) ==
    LET aggregateQuantity == ReadBytes(bytes, 8) IN IF ~aggregateQuantity.ok THEN Fail ELSE
    LET price == ReadBytes(aggregateQuantity.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(price.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET side == ReadBytes(numberOfOrders.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET filler1 == ReadBytes(side.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET priceLevel == ReadBytes(filler1.rest, 1) IN IF ~priceLevel.ok THEN Fail ELSE
    LET updateAction == ReadBytes(priceLevel.rest, 1) IN IF ~updateAction.ok THEN Fail ELSE
    LET filler4 == ReadBytes(updateAction.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    Ok([ aggregateQuantity |-> aggregateQuantity.value,
         price             |-> price.value,
         numberOfOrders    |-> numberOfOrders.value,
         side              |-> side.value,
         filler1           |-> filler1.value,
         priceLevel        |-> priceLevel.value,
         updateAction      |-> updateAction.value,
         filler4           |-> filler4.value ], filler4.rest)

ZeroBookEntry ==
    [ aggregateQuantity |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 4 |-> 0],
      numberOfOrders    |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      filler1           |-> [i \in 1 .. 1 |-> 0],
      priceLevel        |-> [i \in 1 .. 1 |-> 0],
      updateAction      |-> [i \in 1 .. 1 |-> 0],
      filler4           |-> [i \in 1 .. 4 |-> 0] ]

(* Book Entry at zero, then each field in turn at the values it is checked at *)
CheckedBookEntry ==
    { ZeroBookEntry }
        \cup { [ZeroBookEntry EXCEPT !.aggregateQuantity = one] : one \in Sample(8) }
        \cup { [ZeroBookEntry EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroBookEntry EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroBookEntry EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroBookEntry EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroBookEntry EXCEPT !.priceLevel = one] : one \in Sample(1) }
        \cup { [ZeroBookEntry EXCEPT !.updateAction = one] : one \in Sample(1) }
        \cup { [ZeroBookEntry EXCEPT !.filler4 = one] : one \in Sample(4) }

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
(* Calculated Opening Price Message: 20 bytes                              *)
(***************************************************************************)

CalculatedOpeningPriceMessage ==
    [ orderbookId            : Sample(4),
      calculatedOpeningPrice : Sample(4),
      filler4                : Sample(4),
      quantity               : Sample(8) ]

EncodeCalculatedOpeningPriceMessage(message) ==
    message.orderbookId
        \o message.calculatedOpeningPrice
        \o message.filler4
        \o message.quantity

DecodeCalculatedOpeningPriceMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET calculatedOpeningPrice == ReadBytes(orderbookId.rest, 4) IN IF ~calculatedOpeningPrice.ok THEN Fail ELSE
    LET filler4 == ReadBytes(calculatedOpeningPrice.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET quantity == ReadBytes(filler4.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    Ok([ orderbookId            |-> orderbookId.value,
         calculatedOpeningPrice |-> calculatedOpeningPrice.value,
         filler4                |-> filler4.value,
         quantity               |-> quantity.value ], quantity.rest)

ZeroCalculatedOpeningPriceMessage ==
    [ orderbookId            |-> [i \in 1 .. 4 |-> 0],
      calculatedOpeningPrice |-> [i \in 1 .. 4 |-> 0],
      filler4                |-> [i \in 1 .. 4 |-> 0],
      quantity               |-> [i \in 1 .. 8 |-> 0] ]

(* Calculated Opening Price Message at zero, then each field in turn at the values it is checked at *)
CheckedCalculatedOpeningPriceMessage ==
    { ZeroCalculatedOpeningPriceMessage }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.calculatedOpeningPrice = one] : one \in Sample(4) }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroCalculatedOpeningPriceMessage EXCEPT !.quantity = one] : one \in Sample(8) }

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
(* Market Alert Message: 648 bytes                                         *)
(***************************************************************************)

MarketAlertMessage ==
    [ alertId      : Sample(2),
      source       : Sample(1),
      filler1      : Sample(1),
      header       : Sample(320),
      lastFragment : Sample(1),
      infoType     : Sample(1),
      priority     : Sample(1),
      noLines      : 0 .. 255,
      content      : Sample(320) ]

EncodeMarketAlertMessage(message) ==
    message.alertId
        \o message.source
        \o message.filler1
        \o message.header
        \o message.lastFragment
        \o message.infoType
        \o message.priority
        \o EncodeUIntBE(message.noLines, 1)
        \o message.content

DecodeMarketAlertMessage(bytes) ==
    LET alertId == ReadBytes(bytes, 2) IN IF ~alertId.ok THEN Fail ELSE
    LET source == ReadBytes(alertId.rest, 1) IN IF ~source.ok THEN Fail ELSE
    LET filler1 == ReadBytes(source.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET header == ReadBytes(filler1.rest, 320) IN IF ~header.ok THEN Fail ELSE
    LET lastFragment == ReadBytes(header.rest, 1) IN IF ~lastFragment.ok THEN Fail ELSE
    LET infoType == ReadBytes(lastFragment.rest, 1) IN IF ~infoType.ok THEN Fail ELSE
    LET priority == ReadBytes(infoType.rest, 1) IN IF ~priority.ok THEN Fail ELSE
    LET noLines == ReadUIntBE(priority.rest, 1) IN IF ~noLines.ok THEN Fail ELSE
    LET content == ReadBytes(noLines.rest, 320) IN IF ~content.ok THEN Fail ELSE
    Ok([ alertId      |-> alertId.value,
         source       |-> source.value,
         filler1      |-> filler1.value,
         header       |-> header.value,
         lastFragment |-> lastFragment.value,
         infoType     |-> infoType.value,
         priority     |-> priority.value,
         noLines      |-> noLines.value,
         content      |-> content.value ], content.rest)

ZeroMarketAlertMessage ==
    [ alertId      |-> [i \in 1 .. 2 |-> 0],
      source       |-> [i \in 1 .. 1 |-> 0],
      filler1      |-> [i \in 1 .. 1 |-> 0],
      header       |-> [i \in 1 .. 320 |-> 0],
      lastFragment |-> [i \in 1 .. 1 |-> 0],
      infoType     |-> [i \in 1 .. 1 |-> 0],
      priority     |-> [i \in 1 .. 1 |-> 0],
      noLines      |-> 0,
      content      |-> [i \in 1 .. 320 |-> 0] ]

(* Market Alert Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketAlertMessage ==
    { ZeroMarketAlertMessage }
        \cup { [ZeroMarketAlertMessage EXCEPT !.alertId = one] : one \in Sample(2) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.source = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.header = one] : one \in Sample(320) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.lastFragment = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.infoType = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.priority = one] : one \in Sample(1) }
        \cup { [ZeroMarketAlertMessage EXCEPT !.noLines = one] : one \in {0, 1, 255} }
        \cup { [ZeroMarketAlertMessage EXCEPT !.content = one] : one \in Sample(320) }

(***************************************************************************)
(* Open Interest Message: 36 bytes                                         *)
(***************************************************************************)

OpenInterestMessage ==
    [ dayIndicator : Sample(2),
      filler6      : Sample(6),
      orderbookId  : Sample(4),
      settlement   : Sample(4),
      dealCount    : Sample(4),
      grossOi      : Sample(4),
      netOi        : Sample(4),
      turnover     : Sample(8) ]

EncodeOpenInterestMessage(message) ==
    message.dayIndicator
        \o message.filler6
        \o message.orderbookId
        \o message.settlement
        \o message.dealCount
        \o message.grossOi
        \o message.netOi
        \o message.turnover

DecodeOpenInterestMessage(bytes) ==
    LET dayIndicator == ReadBytes(bytes, 2) IN IF ~dayIndicator.ok THEN Fail ELSE
    LET filler6 == ReadBytes(dayIndicator.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET orderbookId == ReadBytes(filler6.rest, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET settlement == ReadBytes(orderbookId.rest, 4) IN IF ~settlement.ok THEN Fail ELSE
    LET dealCount == ReadBytes(settlement.rest, 4) IN IF ~dealCount.ok THEN Fail ELSE
    LET grossOi == ReadBytes(dealCount.rest, 4) IN IF ~grossOi.ok THEN Fail ELSE
    LET netOi == ReadBytes(grossOi.rest, 4) IN IF ~netOi.ok THEN Fail ELSE
    LET turnover == ReadBytes(netOi.rest, 8) IN IF ~turnover.ok THEN Fail ELSE
    Ok([ dayIndicator |-> dayIndicator.value,
         filler6      |-> filler6.value,
         orderbookId  |-> orderbookId.value,
         settlement   |-> settlement.value,
         dealCount    |-> dealCount.value,
         grossOi      |-> grossOi.value,
         netOi        |-> netOi.value,
         turnover     |-> turnover.value ], turnover.rest)

ZeroOpenInterestMessage ==
    [ dayIndicator |-> [i \in 1 .. 2 |-> 0],
      filler6      |-> [i \in 1 .. 6 |-> 0],
      orderbookId  |-> [i \in 1 .. 4 |-> 0],
      settlement   |-> [i \in 1 .. 4 |-> 0],
      dealCount    |-> [i \in 1 .. 4 |-> 0],
      grossOi      |-> [i \in 1 .. 4 |-> 0],
      netOi        |-> [i \in 1 .. 4 |-> 0],
      turnover     |-> [i \in 1 .. 8 |-> 0] ]

(* Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestMessage ==
    { ZeroOpenInterestMessage }
        \cup { [ZeroOpenInterestMessage EXCEPT !.dayIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.settlement = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.dealCount = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.grossOi = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.netOi = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.turnover = one] : one \in Sample(8) }

(***************************************************************************)
(* Add Order Message: 28 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ orderbookId       : Sample(4),
      orderId           : Sample(8),
      price             : Sample(4),
      orderQuantity     : Sample(4),
      side              : Sample(1),
      lotType           : Sample(1),
      orderType         : Sample(2),
      orderBookPosition : Sample(4) ]

EncodeAddOrderMessage(message) ==
    message.orderbookId
        \o message.orderId
        \o message.price
        \o message.orderQuantity
        \o message.side
        \o message.lotType
        \o message.orderType
        \o message.orderBookPosition

DecodeAddOrderMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(price.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET side == ReadBytes(orderQuantity.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET lotType == ReadBytes(side.rest, 1) IN IF ~lotType.ok THEN Fail ELSE
    LET orderType == ReadBytes(lotType.rest, 2) IN IF ~orderType.ok THEN Fail ELSE
    LET orderBookPosition == ReadBytes(orderType.rest, 4) IN IF ~orderBookPosition.ok THEN Fail ELSE
    Ok([ orderbookId       |-> orderbookId.value,
         orderId           |-> orderId.value,
         price             |-> price.value,
         orderQuantity     |-> orderQuantity.value,
         side              |-> side.value,
         lotType           |-> lotType.value,
         orderType         |-> orderType.value,
         orderBookPosition |-> orderBookPosition.value ], orderBookPosition.rest)

ZeroAddOrderMessage ==
    [ orderbookId       |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 4 |-> 0],
      orderQuantity     |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      lotType           |-> [i \in 1 .. 1 |-> 0],
      orderType         |-> [i \in 1 .. 2 |-> 0],
      orderBookPosition |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.lotType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderType = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderBookPosition = one] : one \in Sample(4) }

(***************************************************************************)
(* Modify Order Message: 28 bytes                                          *)
(***************************************************************************)

ModifyOrderMessage ==
    [ orderbookId       : Sample(4),
      orderId           : Sample(8),
      price             : Sample(4),
      orderQuantity     : Sample(4),
      side              : Sample(1),
      filler1           : Sample(1),
      orderType         : Sample(2),
      orderBookPosition : Sample(4) ]

EncodeModifyOrderMessage(message) ==
    message.orderbookId
        \o message.orderId
        \o message.price
        \o message.orderQuantity
        \o message.side
        \o message.filler1
        \o message.orderType
        \o message.orderBookPosition

DecodeModifyOrderMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(price.rest, 4) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET side == ReadBytes(orderQuantity.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET filler1 == ReadBytes(side.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET orderType == ReadBytes(filler1.rest, 2) IN IF ~orderType.ok THEN Fail ELSE
    LET orderBookPosition == ReadBytes(orderType.rest, 4) IN IF ~orderBookPosition.ok THEN Fail ELSE
    Ok([ orderbookId       |-> orderbookId.value,
         orderId           |-> orderId.value,
         price             |-> price.value,
         orderQuantity     |-> orderQuantity.value,
         side              |-> side.value,
         filler1           |-> filler1.value,
         orderType         |-> orderType.value,
         orderBookPosition |-> orderBookPosition.value ], orderBookPosition.rest)

ZeroModifyOrderMessage ==
    [ orderbookId       |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 4 |-> 0],
      orderQuantity     |-> [i \in 1 .. 4 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      filler1           |-> [i \in 1 .. 1 |-> 0],
      orderType         |-> [i \in 1 .. 2 |-> 0],
      orderBookPosition |-> [i \in 1 .. 4 |-> 0] ]

(* Modify Order Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderMessage ==
    { ZeroModifyOrderMessage }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderType = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderMessage EXCEPT !.orderBookPosition = one] : one \in Sample(4) }

(***************************************************************************)
(* Delete Order Message: 14 bytes                                          *)
(***************************************************************************)

DeleteOrderMessage ==
    [ orderbookId : Sample(4),
      orderId     : Sample(8),
      side        : Sample(1),
      filler1     : Sample(1) ]

EncodeDeleteOrderMessage(message) ==
    message.orderbookId
        \o message.orderId
        \o message.side
        \o message.filler1

DecodeDeleteOrderMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET filler1 == ReadBytes(side.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ orderbookId |-> orderbookId.value,
         orderId     |-> orderId.value,
         side        |-> side.value,
         filler1     |-> filler1.value ], filler1.rest)

ZeroDeleteOrderMessage ==
    [ orderbookId |-> [i \in 1 .. 4 |-> 0],
      orderId     |-> [i \in 1 .. 8 |-> 0],
      side        |-> [i \in 1 .. 1 |-> 0],
      filler1     |-> [i \in 1 .. 1 |-> 0] ]

(* Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMessage ==
    { ZeroDeleteOrderMessage }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.filler1 = one] : one \in Sample(1) }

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
    [ orderbookId  : Sample(4),
      numberOfLots : Sample(4),
      bidAskFlag   : Sample(1),
      filler3      : Sample(3) ]

EncodeQuoteRequest(message) ==
    message.orderbookId
        \o message.numberOfLots
        \o message.bidAskFlag
        \o message.filler3

DecodeQuoteRequest(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET numberOfLots == ReadBytes(orderbookId.rest, 4) IN IF ~numberOfLots.ok THEN Fail ELSE
    LET bidAskFlag == ReadBytes(numberOfLots.rest, 1) IN IF ~bidAskFlag.ok THEN Fail ELSE
    LET filler3 == ReadBytes(bidAskFlag.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ orderbookId  |-> orderbookId.value,
         numberOfLots |-> numberOfLots.value,
         bidAskFlag   |-> bidAskFlag.value,
         filler3      |-> filler3.value ], filler3.rest)

ZeroQuoteRequest ==
    [ orderbookId  |-> [i \in 1 .. 4 |-> 0],
      numberOfLots |-> [i \in 1 .. 4 |-> 0],
      bidAskFlag   |-> [i \in 1 .. 1 |-> 0],
      filler3      |-> [i \in 1 .. 3 |-> 0] ]

(* Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequest ==
    { ZeroQuoteRequest }
        \cup { [ZeroQuoteRequest EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequest EXCEPT !.numberOfLots = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequest EXCEPT !.bidAskFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequest EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Commodity Definition Message: 90 bytes                                  *)
(***************************************************************************)

CommodityDefinitionMessage ==
    [ commodityCode            : Sample(2),
      decimalInUnderlyingPrice : Sample(2),
      isinCode                 : Sample(12),
      baseCurrency             : Sample(3),
      underlyingPriceUnit      : Sample(1),
      commodityName            : Sample(32),
      nominalValue             : Sample(8),
      underlyingCode           : Sample(20),
      underlyingType           : Sample(1),
      effectiveTomorrow        : Sample(1),
      commodityId              : Sample(6),
      filler2                  : Sample(2) ]

EncodeCommodityDefinitionMessage(message) ==
    message.commodityCode
        \o message.decimalInUnderlyingPrice
        \o message.isinCode
        \o message.baseCurrency
        \o message.underlyingPriceUnit
        \o message.commodityName
        \o message.nominalValue
        \o message.underlyingCode
        \o message.underlyingType
        \o message.effectiveTomorrow
        \o message.commodityId
        \o message.filler2

DecodeCommodityDefinitionMessage(bytes) ==
    LET commodityCode == ReadBytes(bytes, 2) IN IF ~commodityCode.ok THEN Fail ELSE
    LET decimalInUnderlyingPrice == ReadBytes(commodityCode.rest, 2) IN IF ~decimalInUnderlyingPrice.ok THEN Fail ELSE
    LET isinCode == ReadBytes(decimalInUnderlyingPrice.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET baseCurrency == ReadBytes(isinCode.rest, 3) IN IF ~baseCurrency.ok THEN Fail ELSE
    LET underlyingPriceUnit == ReadBytes(baseCurrency.rest, 1) IN IF ~underlyingPriceUnit.ok THEN Fail ELSE
    LET commodityName == ReadBytes(underlyingPriceUnit.rest, 32) IN IF ~commodityName.ok THEN Fail ELSE
    LET nominalValue == ReadBytes(commodityName.rest, 8) IN IF ~nominalValue.ok THEN Fail ELSE
    LET underlyingCode == ReadBytes(nominalValue.rest, 20) IN IF ~underlyingCode.ok THEN Fail ELSE
    LET underlyingType == ReadBytes(underlyingCode.rest, 1) IN IF ~underlyingType.ok THEN Fail ELSE
    LET effectiveTomorrow == ReadBytes(underlyingType.rest, 1) IN IF ~effectiveTomorrow.ok THEN Fail ELSE
    LET commodityId == ReadBytes(effectiveTomorrow.rest, 6) IN IF ~commodityId.ok THEN Fail ELSE
    LET filler2 == ReadBytes(commodityId.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    Ok([ commodityCode            |-> commodityCode.value,
         decimalInUnderlyingPrice |-> decimalInUnderlyingPrice.value,
         isinCode                 |-> isinCode.value,
         baseCurrency             |-> baseCurrency.value,
         underlyingPriceUnit      |-> underlyingPriceUnit.value,
         commodityName            |-> commodityName.value,
         nominalValue             |-> nominalValue.value,
         underlyingCode           |-> underlyingCode.value,
         underlyingType           |-> underlyingType.value,
         effectiveTomorrow        |-> effectiveTomorrow.value,
         commodityId              |-> commodityId.value,
         filler2                  |-> filler2.value ], filler2.rest)

ZeroCommodityDefinitionMessage ==
    [ commodityCode            |-> [i \in 1 .. 2 |-> 0],
      decimalInUnderlyingPrice |-> [i \in 1 .. 2 |-> 0],
      isinCode                 |-> [i \in 1 .. 12 |-> 0],
      baseCurrency             |-> [i \in 1 .. 3 |-> 0],
      underlyingPriceUnit      |-> [i \in 1 .. 1 |-> 0],
      commodityName            |-> [i \in 1 .. 32 |-> 0],
      nominalValue             |-> [i \in 1 .. 8 |-> 0],
      underlyingCode           |-> [i \in 1 .. 20 |-> 0],
      underlyingType           |-> [i \in 1 .. 1 |-> 0],
      effectiveTomorrow        |-> [i \in 1 .. 1 |-> 0],
      commodityId              |-> [i \in 1 .. 6 |-> 0],
      filler2                  |-> [i \in 1 .. 2 |-> 0] ]

(* Commodity Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedCommodityDefinitionMessage ==
    { ZeroCommodityDefinitionMessage }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.commodityCode = one] : one \in Sample(2) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.decimalInUnderlyingPrice = one] : one \in Sample(2) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.baseCurrency = one] : one \in Sample(3) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.underlyingPriceUnit = one] : one \in Sample(1) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.commodityName = one] : one \in Sample(32) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.nominalValue = one] : one \in Sample(8) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.underlyingCode = one] : one \in Sample(20) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.underlyingType = one] : one \in Sample(1) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.effectiveTomorrow = one] : one \in Sample(1) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.commodityId = one] : one \in Sample(6) }
        \cup { [ZeroCommodityDefinitionMessage EXCEPT !.filler2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Class Definition Message: 114 bytes                                     *)
(***************************************************************************)

ClassDefinitionMessage ==
    [ country               : Sample(1),
      market                : Sample(1),
      instrumentGroup       : Sample(1),
      modifier              : Sample(1),
      commodityCode         : Sample(2),
      filler2               : Sample(2),
      priceQuotationFactor  : Sample(4),
      contractSize          : Sample(4),
      decimalInStrikePrice  : Sample(2),
      decimalInContractSize : Sample(2),
      decimalInPremium      : Sample(2),
      rankingType           : Sample(2),
      tradable              : Sample(1),
      premiumUnit4Price     : Sample(1),
      baseCurrency          : Sample(3),
      instrumentClassId     : Sample(14),
      instrumentClassName   : Sample(32),
      isFractions           : Sample(1),
      settlementCurrencyId  : Sample(32),
      effectiveTomorrow     : Sample(1),
      tickStepSize          : Sample(4),
      filler1               : Sample(1) ]

EncodeClassDefinitionMessage(message) ==
    message.country
        \o message.market
        \o message.instrumentGroup
        \o message.modifier
        \o message.commodityCode
        \o message.filler2
        \o message.priceQuotationFactor
        \o message.contractSize
        \o message.decimalInStrikePrice
        \o message.decimalInContractSize
        \o message.decimalInPremium
        \o message.rankingType
        \o message.tradable
        \o message.premiumUnit4Price
        \o message.baseCurrency
        \o message.instrumentClassId
        \o message.instrumentClassName
        \o message.isFractions
        \o message.settlementCurrencyId
        \o message.effectiveTomorrow
        \o message.tickStepSize
        \o message.filler1

DecodeClassDefinitionMessage(bytes) ==
    LET country == ReadBytes(bytes, 1) IN IF ~country.ok THEN Fail ELSE
    LET market == ReadBytes(country.rest, 1) IN IF ~market.ok THEN Fail ELSE
    LET instrumentGroup == ReadBytes(market.rest, 1) IN IF ~instrumentGroup.ok THEN Fail ELSE
    LET modifier == ReadBytes(instrumentGroup.rest, 1) IN IF ~modifier.ok THEN Fail ELSE
    LET commodityCode == ReadBytes(modifier.rest, 2) IN IF ~commodityCode.ok THEN Fail ELSE
    LET filler2 == ReadBytes(commodityCode.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET priceQuotationFactor == ReadBytes(filler2.rest, 4) IN IF ~priceQuotationFactor.ok THEN Fail ELSE
    LET contractSize == ReadBytes(priceQuotationFactor.rest, 4) IN IF ~contractSize.ok THEN Fail ELSE
    LET decimalInStrikePrice == ReadBytes(contractSize.rest, 2) IN IF ~decimalInStrikePrice.ok THEN Fail ELSE
    LET decimalInContractSize == ReadBytes(decimalInStrikePrice.rest, 2) IN IF ~decimalInContractSize.ok THEN Fail ELSE
    LET decimalInPremium == ReadBytes(decimalInContractSize.rest, 2) IN IF ~decimalInPremium.ok THEN Fail ELSE
    LET rankingType == ReadBytes(decimalInPremium.rest, 2) IN IF ~rankingType.ok THEN Fail ELSE
    LET tradable == ReadBytes(rankingType.rest, 1) IN IF ~tradable.ok THEN Fail ELSE
    LET premiumUnit4Price == ReadBytes(tradable.rest, 1) IN IF ~premiumUnit4Price.ok THEN Fail ELSE
    LET baseCurrency == ReadBytes(premiumUnit4Price.rest, 3) IN IF ~baseCurrency.ok THEN Fail ELSE
    LET instrumentClassId == ReadBytes(baseCurrency.rest, 14) IN IF ~instrumentClassId.ok THEN Fail ELSE
    LET instrumentClassName == ReadBytes(instrumentClassId.rest, 32) IN IF ~instrumentClassName.ok THEN Fail ELSE
    LET isFractions == ReadBytes(instrumentClassName.rest, 1) IN IF ~isFractions.ok THEN Fail ELSE
    LET settlementCurrencyId == ReadBytes(isFractions.rest, 32) IN IF ~settlementCurrencyId.ok THEN Fail ELSE
    LET effectiveTomorrow == ReadBytes(settlementCurrencyId.rest, 1) IN IF ~effectiveTomorrow.ok THEN Fail ELSE
    LET tickStepSize == ReadBytes(effectiveTomorrow.rest, 4) IN IF ~tickStepSize.ok THEN Fail ELSE
    LET filler1 == ReadBytes(tickStepSize.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ country               |-> country.value,
         market                |-> market.value,
         instrumentGroup       |-> instrumentGroup.value,
         modifier              |-> modifier.value,
         commodityCode         |-> commodityCode.value,
         filler2               |-> filler2.value,
         priceQuotationFactor  |-> priceQuotationFactor.value,
         contractSize          |-> contractSize.value,
         decimalInStrikePrice  |-> decimalInStrikePrice.value,
         decimalInContractSize |-> decimalInContractSize.value,
         decimalInPremium      |-> decimalInPremium.value,
         rankingType           |-> rankingType.value,
         tradable              |-> tradable.value,
         premiumUnit4Price     |-> premiumUnit4Price.value,
         baseCurrency          |-> baseCurrency.value,
         instrumentClassId     |-> instrumentClassId.value,
         instrumentClassName   |-> instrumentClassName.value,
         isFractions           |-> isFractions.value,
         settlementCurrencyId  |-> settlementCurrencyId.value,
         effectiveTomorrow     |-> effectiveTomorrow.value,
         tickStepSize          |-> tickStepSize.value,
         filler1               |-> filler1.value ], filler1.rest)

ZeroClassDefinitionMessage ==
    [ country               |-> [i \in 1 .. 1 |-> 0],
      market                |-> [i \in 1 .. 1 |-> 0],
      instrumentGroup       |-> [i \in 1 .. 1 |-> 0],
      modifier              |-> [i \in 1 .. 1 |-> 0],
      commodityCode         |-> [i \in 1 .. 2 |-> 0],
      filler2               |-> [i \in 1 .. 2 |-> 0],
      priceQuotationFactor  |-> [i \in 1 .. 4 |-> 0],
      contractSize          |-> [i \in 1 .. 4 |-> 0],
      decimalInStrikePrice  |-> [i \in 1 .. 2 |-> 0],
      decimalInContractSize |-> [i \in 1 .. 2 |-> 0],
      decimalInPremium      |-> [i \in 1 .. 2 |-> 0],
      rankingType           |-> [i \in 1 .. 2 |-> 0],
      tradable              |-> [i \in 1 .. 1 |-> 0],
      premiumUnit4Price     |-> [i \in 1 .. 1 |-> 0],
      baseCurrency          |-> [i \in 1 .. 3 |-> 0],
      instrumentClassId     |-> [i \in 1 .. 14 |-> 0],
      instrumentClassName   |-> [i \in 1 .. 32 |-> 0],
      isFractions           |-> [i \in 1 .. 1 |-> 0],
      settlementCurrencyId  |-> [i \in 1 .. 32 |-> 0],
      effectiveTomorrow     |-> [i \in 1 .. 1 |-> 0],
      tickStepSize          |-> [i \in 1 .. 4 |-> 0],
      filler1               |-> [i \in 1 .. 1 |-> 0] ]

(* Class Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedClassDefinitionMessage ==
    { ZeroClassDefinitionMessage }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.country = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.market = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.instrumentGroup = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.modifier = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.commodityCode = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.priceQuotationFactor = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.contractSize = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.decimalInStrikePrice = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.decimalInContractSize = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.decimalInPremium = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.rankingType = one] : one \in Sample(2) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.tradable = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.premiumUnit4Price = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.baseCurrency = one] : one \in Sample(3) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.instrumentClassId = one] : one \in Sample(14) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.instrumentClassName = one] : one \in Sample(32) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.isFractions = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.settlementCurrencyId = one] : one \in Sample(32) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.effectiveTomorrow = one] : one \in Sample(1) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.tickStepSize = one] : one \in Sample(4) }
        \cup { [ZeroClassDefinitionMessage EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Series Definition Base Message: 56 bytes                                *)
(***************************************************************************)

SeriesDefinitionBaseMessage ==
    [ orderbookId           : Sample(4),
      symbol                : Sample(32),
      financialProduct      : Sample(1),
      numberOfDecimalsPrice : Sample(2),
      numberOfLegs          : Sample(1),
      strikePrice           : Sample(4),
      expirationDate        : Sample(8),
      decimalInStrikePrice  : Sample(2),
      putOrCall             : Sample(1),
      filler1               : Sample(1) ]

EncodeSeriesDefinitionBaseMessage(message) ==
    message.orderbookId
        \o message.symbol
        \o message.financialProduct
        \o message.numberOfDecimalsPrice
        \o message.numberOfLegs
        \o message.strikePrice
        \o message.expirationDate
        \o message.decimalInStrikePrice
        \o message.putOrCall
        \o message.filler1

DecodeSeriesDefinitionBaseMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET symbol == ReadBytes(orderbookId.rest, 32) IN IF ~symbol.ok THEN Fail ELSE
    LET financialProduct == ReadBytes(symbol.rest, 1) IN IF ~financialProduct.ok THEN Fail ELSE
    LET numberOfDecimalsPrice == ReadBytes(financialProduct.rest, 2) IN IF ~numberOfDecimalsPrice.ok THEN Fail ELSE
    LET numberOfLegs == ReadBytes(numberOfDecimalsPrice.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(numberOfLegs.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(strikePrice.rest, 8) IN IF ~expirationDate.ok THEN Fail ELSE
    LET decimalInStrikePrice == ReadBytes(expirationDate.rest, 2) IN IF ~decimalInStrikePrice.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(decimalInStrikePrice.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET filler1 == ReadBytes(putOrCall.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ orderbookId           |-> orderbookId.value,
         symbol                |-> symbol.value,
         financialProduct      |-> financialProduct.value,
         numberOfDecimalsPrice |-> numberOfDecimalsPrice.value,
         numberOfLegs          |-> numberOfLegs.value,
         strikePrice           |-> strikePrice.value,
         expirationDate        |-> expirationDate.value,
         decimalInStrikePrice  |-> decimalInStrikePrice.value,
         putOrCall             |-> putOrCall.value,
         filler1               |-> filler1.value ], filler1.rest)

ZeroSeriesDefinitionBaseMessage ==
    [ orderbookId           |-> [i \in 1 .. 4 |-> 0],
      symbol                |-> [i \in 1 .. 32 |-> 0],
      financialProduct      |-> [i \in 1 .. 1 |-> 0],
      numberOfDecimalsPrice |-> [i \in 1 .. 2 |-> 0],
      numberOfLegs          |-> [i \in 1 .. 1 |-> 0],
      strikePrice           |-> [i \in 1 .. 4 |-> 0],
      expirationDate        |-> [i \in 1 .. 8 |-> 0],
      decimalInStrikePrice  |-> [i \in 1 .. 2 |-> 0],
      putOrCall             |-> [i \in 1 .. 1 |-> 0],
      filler1               |-> [i \in 1 .. 1 |-> 0] ]

(* Series Definition Base Message at zero, then each field in turn at the values it is checked at *)
CheckedSeriesDefinitionBaseMessage ==
    { ZeroSeriesDefinitionBaseMessage }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.symbol = one] : one \in Sample(32) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.financialProduct = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.numberOfDecimalsPrice = one] : one \in Sample(2) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.numberOfLegs = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.expirationDate = one] : one \in Sample(8) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.decimalInStrikePrice = one] : one \in Sample(2) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionBaseMessage EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Series Definition Extended Message: 100 bytes                           *)
(***************************************************************************)

SeriesDefinitionExtendedMessage ==
    [ orderbookId          : Sample(4),
      symbol               : Sample(32),
      country              : Sample(1),
      market               : Sample(1),
      instrumentGroup      : Sample(1),
      modifier             : Sample(1),
      commodityCode        : Sample(2),
      expiryDate           : Sample(2),
      strikePrice          : Sample(4),
      contractSizeExtended : Sample(8),
      isinCode             : Sample(12),
      seriesStatus         : Sample(1),
      effectiveTomorrow    : Sample(1),
      priceQuotationFactor : Sample(4),
      priceMethod          : Sample(1),
      filler1              : Sample(1),
      effectiveExpDate     : Sample(8),
      dateTimeLastTrading  : Sample(8),
      dateTimeFirstTrading : Sample(8) ]

EncodeSeriesDefinitionExtendedMessage(message) ==
    message.orderbookId
        \o message.symbol
        \o message.country
        \o message.market
        \o message.instrumentGroup
        \o message.modifier
        \o message.commodityCode
        \o message.expiryDate
        \o message.strikePrice
        \o message.contractSizeExtended
        \o message.isinCode
        \o message.seriesStatus
        \o message.effectiveTomorrow
        \o message.priceQuotationFactor
        \o message.priceMethod
        \o message.filler1
        \o message.effectiveExpDate
        \o message.dateTimeLastTrading
        \o message.dateTimeFirstTrading

DecodeSeriesDefinitionExtendedMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET symbol == ReadBytes(orderbookId.rest, 32) IN IF ~symbol.ok THEN Fail ELSE
    LET country == ReadBytes(symbol.rest, 1) IN IF ~country.ok THEN Fail ELSE
    LET market == ReadBytes(country.rest, 1) IN IF ~market.ok THEN Fail ELSE
    LET instrumentGroup == ReadBytes(market.rest, 1) IN IF ~instrumentGroup.ok THEN Fail ELSE
    LET modifier == ReadBytes(instrumentGroup.rest, 1) IN IF ~modifier.ok THEN Fail ELSE
    LET commodityCode == ReadBytes(modifier.rest, 2) IN IF ~commodityCode.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(commodityCode.rest, 2) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryDate.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET contractSizeExtended == ReadBytes(strikePrice.rest, 8) IN IF ~contractSizeExtended.ok THEN Fail ELSE
    LET isinCode == ReadBytes(contractSizeExtended.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(isinCode.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET effectiveTomorrow == ReadBytes(seriesStatus.rest, 1) IN IF ~effectiveTomorrow.ok THEN Fail ELSE
    LET priceQuotationFactor == ReadBytes(effectiveTomorrow.rest, 4) IN IF ~priceQuotationFactor.ok THEN Fail ELSE
    LET priceMethod == ReadBytes(priceQuotationFactor.rest, 1) IN IF ~priceMethod.ok THEN Fail ELSE
    LET filler1 == ReadBytes(priceMethod.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET effectiveExpDate == ReadBytes(filler1.rest, 8) IN IF ~effectiveExpDate.ok THEN Fail ELSE
    LET dateTimeLastTrading == ReadBytes(effectiveExpDate.rest, 8) IN IF ~dateTimeLastTrading.ok THEN Fail ELSE
    LET dateTimeFirstTrading == ReadBytes(dateTimeLastTrading.rest, 8) IN IF ~dateTimeFirstTrading.ok THEN Fail ELSE
    Ok([ orderbookId          |-> orderbookId.value,
         symbol               |-> symbol.value,
         country              |-> country.value,
         market               |-> market.value,
         instrumentGroup      |-> instrumentGroup.value,
         modifier             |-> modifier.value,
         commodityCode        |-> commodityCode.value,
         expiryDate           |-> expiryDate.value,
         strikePrice          |-> strikePrice.value,
         contractSizeExtended |-> contractSizeExtended.value,
         isinCode             |-> isinCode.value,
         seriesStatus         |-> seriesStatus.value,
         effectiveTomorrow    |-> effectiveTomorrow.value,
         priceQuotationFactor |-> priceQuotationFactor.value,
         priceMethod          |-> priceMethod.value,
         filler1              |-> filler1.value,
         effectiveExpDate     |-> effectiveExpDate.value,
         dateTimeLastTrading  |-> dateTimeLastTrading.value,
         dateTimeFirstTrading |-> dateTimeFirstTrading.value ], dateTimeFirstTrading.rest)

ZeroSeriesDefinitionExtendedMessage ==
    [ orderbookId          |-> [i \in 1 .. 4 |-> 0],
      symbol               |-> [i \in 1 .. 32 |-> 0],
      country              |-> [i \in 1 .. 1 |-> 0],
      market               |-> [i \in 1 .. 1 |-> 0],
      instrumentGroup      |-> [i \in 1 .. 1 |-> 0],
      modifier             |-> [i \in 1 .. 1 |-> 0],
      commodityCode        |-> [i \in 1 .. 2 |-> 0],
      expiryDate           |-> [i \in 1 .. 2 |-> 0],
      strikePrice          |-> [i \in 1 .. 4 |-> 0],
      contractSizeExtended |-> [i \in 1 .. 8 |-> 0],
      isinCode             |-> [i \in 1 .. 12 |-> 0],
      seriesStatus         |-> [i \in 1 .. 1 |-> 0],
      effectiveTomorrow    |-> [i \in 1 .. 1 |-> 0],
      priceQuotationFactor |-> [i \in 1 .. 4 |-> 0],
      priceMethod          |-> [i \in 1 .. 1 |-> 0],
      filler1              |-> [i \in 1 .. 1 |-> 0],
      effectiveExpDate     |-> [i \in 1 .. 8 |-> 0],
      dateTimeLastTrading  |-> [i \in 1 .. 8 |-> 0],
      dateTimeFirstTrading |-> [i \in 1 .. 8 |-> 0] ]

(* Series Definition Extended Message at zero, then each field in turn at the values it is checked at *)
CheckedSeriesDefinitionExtendedMessage ==
    { ZeroSeriesDefinitionExtendedMessage }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.symbol = one] : one \in Sample(32) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.country = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.market = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.instrumentGroup = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.modifier = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.commodityCode = one] : one \in Sample(2) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.expiryDate = one] : one \in Sample(2) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.contractSizeExtended = one] : one \in Sample(8) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.effectiveTomorrow = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.priceQuotationFactor = one] : one \in Sample(4) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.priceMethod = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.effectiveExpDate = one] : one \in Sample(8) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.dateTimeLastTrading = one] : one \in Sample(8) }
        \cup { [ZeroSeriesDefinitionExtendedMessage EXCEPT !.dateTimeFirstTrading = one] : one \in Sample(8) }

(***************************************************************************)
(* Combination Definition Message: 16 bytes                                *)
(***************************************************************************)

CombinationDefinitionMessage ==
    [ comboOrderbookId : Sample(4),
      legOrderbookId   : Sample(4),
      filler3          : Sample(3),
      legSide          : Sample(1),
      legRatio         : Sample(4) ]

EncodeCombinationDefinitionMessage(message) ==
    message.comboOrderbookId
        \o message.legOrderbookId
        \o message.filler3
        \o message.legSide
        \o message.legRatio

DecodeCombinationDefinitionMessage(bytes) ==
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

ZeroCombinationDefinitionMessage ==
    [ comboOrderbookId |-> [i \in 1 .. 4 |-> 0],
      legOrderbookId   |-> [i \in 1 .. 4 |-> 0],
      filler3          |-> [i \in 1 .. 3 |-> 0],
      legSide          |-> [i \in 1 .. 1 |-> 0],
      legRatio         |-> [i \in 1 .. 4 |-> 0] ]

(* Combination Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedCombinationDefinitionMessage ==
    { ZeroCombinationDefinitionMessage }
        \cup { [ZeroCombinationDefinitionMessage EXCEPT !.comboOrderbookId = one] : one \in Sample(4) }
        \cup { [ZeroCombinationDefinitionMessage EXCEPT !.legOrderbookId = one] : one \in Sample(4) }
        \cup { [ZeroCombinationDefinitionMessage EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroCombinationDefinitionMessage EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroCombinationDefinitionMessage EXCEPT !.legRatio = one] : one \in Sample(4) }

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
(* Series Statistics Message: 44 bytes                                     *)
(***************************************************************************)

SeriesStatisticsMessage ==
    [ orderbookId       : Sample(4),
      session           : Sample(1),
      filler3           : Sample(3),
      open              : Sample(4),
      high              : Sample(4),
      low               : Sample(4),
      tradeReportVolume : Sample(8),
      dealCount         : Sample(4),
      price             : Sample(4),
      turnover          : Sample(8) ]

EncodeSeriesStatisticsMessage(message) ==
    message.orderbookId
        \o message.session
        \o message.filler3
        \o message.open
        \o message.high
        \o message.low
        \o message.tradeReportVolume
        \o message.dealCount
        \o message.price
        \o message.turnover

DecodeSeriesStatisticsMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET session == ReadBytes(orderbookId.rest, 1) IN IF ~session.ok THEN Fail ELSE
    LET filler3 == ReadBytes(session.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET open == ReadBytes(filler3.rest, 4) IN IF ~open.ok THEN Fail ELSE
    LET high == ReadBytes(open.rest, 4) IN IF ~high.ok THEN Fail ELSE
    LET low == ReadBytes(high.rest, 4) IN IF ~low.ok THEN Fail ELSE
    LET tradeReportVolume == ReadBytes(low.rest, 8) IN IF ~tradeReportVolume.ok THEN Fail ELSE
    LET dealCount == ReadBytes(tradeReportVolume.rest, 4) IN IF ~dealCount.ok THEN Fail ELSE
    LET price == ReadBytes(dealCount.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET turnover == ReadBytes(price.rest, 8) IN IF ~turnover.ok THEN Fail ELSE
    Ok([ orderbookId       |-> orderbookId.value,
         session           |-> session.value,
         filler3           |-> filler3.value,
         open              |-> open.value,
         high              |-> high.value,
         low               |-> low.value,
         tradeReportVolume |-> tradeReportVolume.value,
         dealCount         |-> dealCount.value,
         price             |-> price.value,
         turnover          |-> turnover.value ], turnover.rest)

ZeroSeriesStatisticsMessage ==
    [ orderbookId       |-> [i \in 1 .. 4 |-> 0],
      session           |-> [i \in 1 .. 1 |-> 0],
      filler3           |-> [i \in 1 .. 3 |-> 0],
      open              |-> [i \in 1 .. 4 |-> 0],
      high              |-> [i \in 1 .. 4 |-> 0],
      low               |-> [i \in 1 .. 4 |-> 0],
      tradeReportVolume |-> [i \in 1 .. 8 |-> 0],
      dealCount         |-> [i \in 1 .. 4 |-> 0],
      price             |-> [i \in 1 .. 4 |-> 0],
      turnover          |-> [i \in 1 .. 8 |-> 0] ]

(* Series Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedSeriesStatisticsMessage ==
    { ZeroSeriesStatisticsMessage }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.session = one] : one \in Sample(1) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.open = one] : one \in Sample(4) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.high = one] : one \in Sample(4) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.low = one] : one \in Sample(4) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.tradeReportVolume = one] : one \in Sample(8) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.dealCount = one] : one \in Sample(4) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroSeriesStatisticsMessage EXCEPT !.turnover = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Status Message: 48 bytes                                         *)
(***************************************************************************)

MarketStatusMessage ==
    [ stateLevel           : Sample(2),
      market               : Sample(1),
      instrument           : Sample(1),
      orderbookId          : Sample(4),
      commodityCode        : Sample(2),
      filler2              : Sample(2),
      actualStartDate      : Sample(8),
      actualStartTime      : Sample(6),
      plannedStartDate     : Sample(8),
      plannedStartTime     : Sample(6),
      secondsToStateChange : Sample(2),
      state                : Sample(2),
      priority             : Sample(1),
      filler3              : Sample(3) ]

EncodeMarketStatusMessage(message) ==
    message.stateLevel
        \o message.market
        \o message.instrument
        \o message.orderbookId
        \o message.commodityCode
        \o message.filler2
        \o message.actualStartDate
        \o message.actualStartTime
        \o message.plannedStartDate
        \o message.plannedStartTime
        \o message.secondsToStateChange
        \o message.state
        \o message.priority
        \o message.filler3

DecodeMarketStatusMessage(bytes) ==
    LET stateLevel == ReadBytes(bytes, 2) IN IF ~stateLevel.ok THEN Fail ELSE
    LET market == ReadBytes(stateLevel.rest, 1) IN IF ~market.ok THEN Fail ELSE
    LET instrument == ReadBytes(market.rest, 1) IN IF ~instrument.ok THEN Fail ELSE
    LET orderbookId == ReadBytes(instrument.rest, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET commodityCode == ReadBytes(orderbookId.rest, 2) IN IF ~commodityCode.ok THEN Fail ELSE
    LET filler2 == ReadBytes(commodityCode.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET actualStartDate == ReadBytes(filler2.rest, 8) IN IF ~actualStartDate.ok THEN Fail ELSE
    LET actualStartTime == ReadBytes(actualStartDate.rest, 6) IN IF ~actualStartTime.ok THEN Fail ELSE
    LET plannedStartDate == ReadBytes(actualStartTime.rest, 8) IN IF ~plannedStartDate.ok THEN Fail ELSE
    LET plannedStartTime == ReadBytes(plannedStartDate.rest, 6) IN IF ~plannedStartTime.ok THEN Fail ELSE
    LET secondsToStateChange == ReadBytes(plannedStartTime.rest, 2) IN IF ~secondsToStateChange.ok THEN Fail ELSE
    LET state == ReadBytes(secondsToStateChange.rest, 2) IN IF ~state.ok THEN Fail ELSE
    LET priority == ReadBytes(state.rest, 1) IN IF ~priority.ok THEN Fail ELSE
    LET filler3 == ReadBytes(priority.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ stateLevel           |-> stateLevel.value,
         market               |-> market.value,
         instrument           |-> instrument.value,
         orderbookId          |-> orderbookId.value,
         commodityCode        |-> commodityCode.value,
         filler2              |-> filler2.value,
         actualStartDate      |-> actualStartDate.value,
         actualStartTime      |-> actualStartTime.value,
         plannedStartDate     |-> plannedStartDate.value,
         plannedStartTime     |-> plannedStartTime.value,
         secondsToStateChange |-> secondsToStateChange.value,
         state                |-> state.value,
         priority             |-> priority.value,
         filler3              |-> filler3.value ], filler3.rest)

ZeroMarketStatusMessage ==
    [ stateLevel           |-> [i \in 1 .. 2 |-> 0],
      market               |-> [i \in 1 .. 1 |-> 0],
      instrument           |-> [i \in 1 .. 1 |-> 0],
      orderbookId          |-> [i \in 1 .. 4 |-> 0],
      commodityCode        |-> [i \in 1 .. 2 |-> 0],
      filler2              |-> [i \in 1 .. 2 |-> 0],
      actualStartDate      |-> [i \in 1 .. 8 |-> 0],
      actualStartTime      |-> [i \in 1 .. 6 |-> 0],
      plannedStartDate     |-> [i \in 1 .. 8 |-> 0],
      plannedStartTime     |-> [i \in 1 .. 6 |-> 0],
      secondsToStateChange |-> [i \in 1 .. 2 |-> 0],
      state                |-> [i \in 1 .. 2 |-> 0],
      priority             |-> [i \in 1 .. 1 |-> 0],
      filler3              |-> [i \in 1 .. 3 |-> 0] ]

(* Market Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStatusMessage ==
    { ZeroMarketStatusMessage }
        \cup { [ZeroMarketStatusMessage EXCEPT !.stateLevel = one] : one \in Sample(2) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.market = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.instrument = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.commodityCode = one] : one \in Sample(2) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.actualStartDate = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.actualStartTime = one] : one \in Sample(6) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.plannedStartDate = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.plannedStartTime = one] : one \in Sample(6) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.secondsToStateChange = one] : one \in Sample(2) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.state = one] : one \in Sample(2) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.priority = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusMessage EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Series Status Message: 8 bytes                                          *)
(***************************************************************************)

SeriesStatusMessage ==
    [ orderbookId         : Sample(4),
      suspensionIndicator : Sample(1),
      seriesStatus        : Sample(1),
      filler2             : Sample(2) ]

EncodeSeriesStatusMessage(message) ==
    message.orderbookId
        \o message.suspensionIndicator
        \o message.seriesStatus
        \o message.filler2

DecodeSeriesStatusMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET suspensionIndicator == ReadBytes(orderbookId.rest, 1) IN IF ~suspensionIndicator.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(suspensionIndicator.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET filler2 == ReadBytes(seriesStatus.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    Ok([ orderbookId         |-> orderbookId.value,
         suspensionIndicator |-> suspensionIndicator.value,
         seriesStatus        |-> seriesStatus.value,
         filler2             |-> filler2.value ], filler2.rest)

ZeroSeriesStatusMessage ==
    [ orderbookId         |-> [i \in 1 .. 4 |-> 0],
      suspensionIndicator |-> [i \in 1 .. 1 |-> 0],
      seriesStatus        |-> [i \in 1 .. 1 |-> 0],
      filler2             |-> [i \in 1 .. 2 |-> 0] ]

(* Series Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSeriesStatusMessage ==
    { ZeroSeriesStatusMessage }
        \cup { [ZeroSeriesStatusMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroSeriesStatusMessage EXCEPT !.suspensionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSeriesStatusMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroSeriesStatusMessage EXCEPT !.filler2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Commodity Status Message: 4 bytes                                       *)
(***************************************************************************)

CommodityStatusMessage ==
    [ commodityCode : Sample(2),
      suspended     : Sample(1),
      locked        : Sample(1) ]

EncodeCommodityStatusMessage(message) ==
    message.commodityCode
        \o message.suspended
        \o message.locked

DecodeCommodityStatusMessage(bytes) ==
    LET commodityCode == ReadBytes(bytes, 2) IN IF ~commodityCode.ok THEN Fail ELSE
    LET suspended == ReadBytes(commodityCode.rest, 1) IN IF ~suspended.ok THEN Fail ELSE
    LET locked == ReadBytes(suspended.rest, 1) IN IF ~locked.ok THEN Fail ELSE
    Ok([ commodityCode |-> commodityCode.value,
         suspended     |-> suspended.value,
         locked        |-> locked.value ], locked.rest)

ZeroCommodityStatusMessage ==
    [ commodityCode |-> [i \in 1 .. 2 |-> 0],
      suspended     |-> [i \in 1 .. 1 |-> 0],
      locked        |-> [i \in 1 .. 1 |-> 0] ]

(* Commodity Status Message at zero, then each field in turn at the values it is checked at *)
CheckedCommodityStatusMessage ==
    { ZeroCommodityStatusMessage }
        \cup { [ZeroCommodityStatusMessage EXCEPT !.commodityCode = one] : one \in Sample(2) }
        \cup { [ZeroCommodityStatusMessage EXCEPT !.suspended = one] : one \in Sample(1) }
        \cup { [ZeroCommodityStatusMessage EXCEPT !.locked = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Message: 52 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ orderbookId    : Sample(4),
      orderId        : Sample(8),
      price          : Sample(4),
      tradeId        : Sample(8),
      comboGroupId   : Sample(4),
      tradeSide      : Sample(1),
      dealType       : Sample(1),
      tradeCondition : Sample(2),
      dealInfo       : Sample(2),
      filler2        : Sample(2),
      quantity       : Sample(8),
      tradeTime      : Sample(8) ]

EncodeTradeMessage(message) ==
    message.orderbookId
        \o message.orderId
        \o message.price
        \o message.tradeId
        \o message.comboGroupId
        \o message.tradeSide
        \o message.dealType
        \o message.tradeCondition
        \o message.dealInfo
        \o message.filler2
        \o message.quantity
        \o message.tradeTime

DecodeTradeMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderbookId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET tradeId == ReadBytes(price.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET comboGroupId == ReadBytes(tradeId.rest, 4) IN IF ~comboGroupId.ok THEN Fail ELSE
    LET tradeSide == ReadBytes(comboGroupId.rest, 1) IN IF ~tradeSide.ok THEN Fail ELSE
    LET dealType == ReadBytes(tradeSide.rest, 1) IN IF ~dealType.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(dealType.rest, 2) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET dealInfo == ReadBytes(tradeCondition.rest, 2) IN IF ~dealInfo.ok THEN Fail ELSE
    LET filler2 == ReadBytes(dealInfo.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET quantity == ReadBytes(filler2.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(quantity.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    Ok([ orderbookId    |-> orderbookId.value,
         orderId        |-> orderId.value,
         price          |-> price.value,
         tradeId        |-> tradeId.value,
         comboGroupId   |-> comboGroupId.value,
         tradeSide      |-> tradeSide.value,
         dealType       |-> dealType.value,
         tradeCondition |-> tradeCondition.value,
         dealInfo       |-> dealInfo.value,
         filler2        |-> filler2.value,
         quantity       |-> quantity.value,
         tradeTime      |-> tradeTime.value ], tradeTime.rest)

ZeroTradeMessage ==
    [ orderbookId    |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      price          |-> [i \in 1 .. 4 |-> 0],
      tradeId        |-> [i \in 1 .. 8 |-> 0],
      comboGroupId   |-> [i \in 1 .. 4 |-> 0],
      tradeSide      |-> [i \in 1 .. 1 |-> 0],
      dealType       |-> [i \in 1 .. 1 |-> 0],
      tradeCondition |-> [i \in 1 .. 2 |-> 0],
      dealInfo       |-> [i \in 1 .. 2 |-> 0],
      filler2        |-> [i \in 1 .. 2 |-> 0],
      quantity       |-> [i \in 1 .. 8 |-> 0],
      tradeTime      |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.comboGroupId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.dealType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeCondition = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.dealInfo = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Amendment Message: 36 bytes                                       *)
(***************************************************************************)

TradeAmendmentMessage ==
    [ tradeId      : Sample(8),
      comboGroupId : Sample(4),
      price        : Sample(4),
      quantity     : Sample(8),
      tradeTime    : Sample(8),
      tradeState   : Sample(1),
      filler3      : Sample(3) ]

EncodeTradeAmendmentMessage(message) ==
    message.tradeId
        \o message.comboGroupId
        \o message.price
        \o message.quantity
        \o message.tradeTime
        \o message.tradeState
        \o message.filler3

DecodeTradeAmendmentMessage(bytes) ==
    LET tradeId == ReadBytes(bytes, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET comboGroupId == ReadBytes(tradeId.rest, 4) IN IF ~comboGroupId.ok THEN Fail ELSE
    LET price == ReadBytes(comboGroupId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(quantity.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    LET tradeState == ReadBytes(tradeTime.rest, 1) IN IF ~tradeState.ok THEN Fail ELSE
    LET filler3 == ReadBytes(tradeState.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    Ok([ tradeId      |-> tradeId.value,
         comboGroupId |-> comboGroupId.value,
         price        |-> price.value,
         quantity     |-> quantity.value,
         tradeTime    |-> tradeTime.value,
         tradeState   |-> tradeState.value,
         filler3      |-> filler3.value ], filler3.rest)

ZeroTradeAmendmentMessage ==
    [ tradeId      |-> [i \in 1 .. 8 |-> 0],
      comboGroupId |-> [i \in 1 .. 4 |-> 0],
      price        |-> [i \in 1 .. 4 |-> 0],
      quantity     |-> [i \in 1 .. 8 |-> 0],
      tradeTime    |-> [i \in 1 .. 8 |-> 0],
      tradeState   |-> [i \in 1 .. 1 |-> 0],
      filler3      |-> [i \in 1 .. 3 |-> 0] ]

(* Trade Amendment Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeAmendmentMessage ==
    { ZeroTradeAmendmentMessage }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.comboGroupId = one] : one \in Sample(4) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.tradeState = one] : one \in Sample(1) }
        \cup { [ZeroTradeAmendmentMessage EXCEPT !.filler3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Trade Statistics Message: 56 bytes                                      *)
(***************************************************************************)

TradeStatisticsMessage ==
    [ orderbookId                 : Sample(4),
      price                       : Sample(4),
      dealSource                  : Sample(1),
      session                     : Sample(1),
      filler2                     : Sample(2),
      statisticsAggregateQuantity : Sample(8),
      open                        : Sample(4),
      high                        : Sample(4),
      low                         : Sample(4),
      filler4                     : Sample(4),
      tradeReportVolume           : Sample(8),
      dealCount                   : Sample(4),
      turnover                    : Sample(8) ]

EncodeTradeStatisticsMessage(message) ==
    message.orderbookId
        \o message.price
        \o message.dealSource
        \o message.session
        \o message.filler2
        \o message.statisticsAggregateQuantity
        \o message.open
        \o message.high
        \o message.low
        \o message.filler4
        \o message.tradeReportVolume
        \o message.dealCount
        \o message.turnover

DecodeTradeStatisticsMessage(bytes) ==
    LET orderbookId == ReadBytes(bytes, 4) IN IF ~orderbookId.ok THEN Fail ELSE
    LET price == ReadBytes(orderbookId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET dealSource == ReadBytes(price.rest, 1) IN IF ~dealSource.ok THEN Fail ELSE
    LET session == ReadBytes(dealSource.rest, 1) IN IF ~session.ok THEN Fail ELSE
    LET filler2 == ReadBytes(session.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET statisticsAggregateQuantity == ReadBytes(filler2.rest, 8) IN IF ~statisticsAggregateQuantity.ok THEN Fail ELSE
    LET open == ReadBytes(statisticsAggregateQuantity.rest, 4) IN IF ~open.ok THEN Fail ELSE
    LET high == ReadBytes(open.rest, 4) IN IF ~high.ok THEN Fail ELSE
    LET low == ReadBytes(high.rest, 4) IN IF ~low.ok THEN Fail ELSE
    LET filler4 == ReadBytes(low.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET tradeReportVolume == ReadBytes(filler4.rest, 8) IN IF ~tradeReportVolume.ok THEN Fail ELSE
    LET dealCount == ReadBytes(tradeReportVolume.rest, 4) IN IF ~dealCount.ok THEN Fail ELSE
    LET turnover == ReadBytes(dealCount.rest, 8) IN IF ~turnover.ok THEN Fail ELSE
    Ok([ orderbookId                 |-> orderbookId.value,
         price                       |-> price.value,
         dealSource                  |-> dealSource.value,
         session                     |-> session.value,
         filler2                     |-> filler2.value,
         statisticsAggregateQuantity |-> statisticsAggregateQuantity.value,
         open                        |-> open.value,
         high                        |-> high.value,
         low                         |-> low.value,
         filler4                     |-> filler4.value,
         tradeReportVolume           |-> tradeReportVolume.value,
         dealCount                   |-> dealCount.value,
         turnover                    |-> turnover.value ], turnover.rest)

ZeroTradeStatisticsMessage ==
    [ orderbookId                 |-> [i \in 1 .. 4 |-> 0],
      price                       |-> [i \in 1 .. 4 |-> 0],
      dealSource                  |-> [i \in 1 .. 1 |-> 0],
      session                     |-> [i \in 1 .. 1 |-> 0],
      filler2                     |-> [i \in 1 .. 2 |-> 0],
      statisticsAggregateQuantity |-> [i \in 1 .. 8 |-> 0],
      open                        |-> [i \in 1 .. 4 |-> 0],
      high                        |-> [i \in 1 .. 4 |-> 0],
      low                         |-> [i \in 1 .. 4 |-> 0],
      filler4                     |-> [i \in 1 .. 4 |-> 0],
      tradeReportVolume           |-> [i \in 1 .. 8 |-> 0],
      dealCount                   |-> [i \in 1 .. 4 |-> 0],
      turnover                    |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeStatisticsMessage ==
    { ZeroTradeStatisticsMessage }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.orderbookId = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.dealSource = one] : one \in Sample(1) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.session = one] : one \in Sample(1) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.statisticsAggregateQuantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.open = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.high = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.low = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.tradeReportVolume = one] : one \in Sample(8) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.dealCount = one] : one \in Sample(4) }
        \cup { [ZeroTradeStatisticsMessage EXCEPT !.turnover = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Msg Type                                           *)
(***************************************************************************)

AggregateOrderBookUpdateMessageCode == 353  \* 0x161
CalculatedOpeningPriceMessageCode == 364  \* 0x16c
SequenceResetCode == 100  \* 0x64
DisasterRecoverySignalMessageCode == 105  \* 0x69
ImpliedVolatilityMessageCode == 367  \* 0x16f
MarketAlertMessageCode == 323  \* 0x143
OpenInterestMessageCode == 366  \* 0x16e
AddOrderMessageCode == 330  \* 0x14a
ModifyOrderMessageCode == 331  \* 0x14b
DeleteOrderMessageCode == 332  \* 0x14c
OrderbookClearMessageCode == 335  \* 0x14f
QuoteRequestCode == 336  \* 0x150
CommodityDefinitionMessageCode == 301  \* 0x12d
ClassDefinitionMessageCode == 302  \* 0x12e
SeriesDefinitionBaseMessageCode == 303  \* 0x12f
SeriesDefinitionExtendedMessageCode == 304  \* 0x130
CombinationDefinitionMessageCode == 305  \* 0x131
RefreshCompleteCode == 203  \* 0xcb
LogonCode == 101  \* 0x65
LogonResponseCode == 102  \* 0x66
RetransmissionRequestCode == 201  \* 0xc9
RetransmissionResponseCode == 202  \* 0xca
SeriesStatisticsMessageCode == 363  \* 0x16b
MarketStatusMessageCode == 320  \* 0x140
SeriesStatusMessageCode == 321  \* 0x141
CommodityStatusMessageCode == 322  \* 0x142
TradeMessageCode == 350  \* 0x15e
TradeAmendmentMessageCode == 356  \* 0x164
TradeStatisticsMessageCode == 360  \* 0x168

Payload ==
    [ tag : {AggregateOrderBookUpdateMessageCode}, body : AggregateOrderBookUpdateMessage ]
        \cup [ tag : {CalculatedOpeningPriceMessageCode}, body : CalculatedOpeningPriceMessage ]
        \cup [ tag : {SequenceResetCode}, body : SequenceReset ]
        \cup [ tag : {DisasterRecoverySignalMessageCode}, body : DisasterRecoverySignalMessage ]
        \cup [ tag : {ImpliedVolatilityMessageCode}, body : ImpliedVolatilityMessage ]
        \cup [ tag : {MarketAlertMessageCode}, body : MarketAlertMessage ]
        \cup [ tag : {OpenInterestMessageCode}, body : OpenInterestMessage ]
        \cup [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {ModifyOrderMessageCode}, body : ModifyOrderMessage ]
        \cup [ tag : {DeleteOrderMessageCode}, body : DeleteOrderMessage ]
        \cup [ tag : {OrderbookClearMessageCode}, body : OrderbookClearMessage ]
        \cup [ tag : {QuoteRequestCode}, body : QuoteRequest ]
        \cup [ tag : {CommodityDefinitionMessageCode}, body : CommodityDefinitionMessage ]
        \cup [ tag : {ClassDefinitionMessageCode}, body : ClassDefinitionMessage ]
        \cup [ tag : {SeriesDefinitionBaseMessageCode}, body : SeriesDefinitionBaseMessage ]
        \cup [ tag : {SeriesDefinitionExtendedMessageCode}, body : SeriesDefinitionExtendedMessage ]
        \cup [ tag : {CombinationDefinitionMessageCode}, body : CombinationDefinitionMessage ]
        \cup [ tag : {RefreshCompleteCode}, body : RefreshComplete ]
        \cup [ tag : {LogonCode}, body : Logon ]
        \cup [ tag : {LogonResponseCode}, body : LogonResponse ]
        \cup [ tag : {RetransmissionRequestCode}, body : RetransmissionRequest ]
        \cup [ tag : {RetransmissionResponseCode}, body : RetransmissionResponse ]
        \cup [ tag : {SeriesStatisticsMessageCode}, body : SeriesStatisticsMessage ]
        \cup [ tag : {MarketStatusMessageCode}, body : MarketStatusMessage ]
        \cup [ tag : {SeriesStatusMessageCode}, body : SeriesStatusMessage ]
        \cup [ tag : {CommodityStatusMessageCode}, body : CommodityStatusMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {TradeAmendmentMessageCode}, body : TradeAmendmentMessage ]
        \cup [ tag : {TradeStatisticsMessageCode}, body : TradeStatisticsMessage ]

EncodePayload(message) ==
    CASE message.tag = AggregateOrderBookUpdateMessageCode -> EncodeAggregateOrderBookUpdateMessage(message.body)
      [] message.tag = CalculatedOpeningPriceMessageCode -> EncodeCalculatedOpeningPriceMessage(message.body)
      [] message.tag = SequenceResetCode -> EncodeSequenceReset(message.body)
      [] message.tag = DisasterRecoverySignalMessageCode -> EncodeDisasterRecoverySignalMessage(message.body)
      [] message.tag = ImpliedVolatilityMessageCode -> EncodeImpliedVolatilityMessage(message.body)
      [] message.tag = MarketAlertMessageCode -> EncodeMarketAlertMessage(message.body)
      [] message.tag = OpenInterestMessageCode -> EncodeOpenInterestMessage(message.body)
      [] message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = ModifyOrderMessageCode -> EncodeModifyOrderMessage(message.body)
      [] message.tag = DeleteOrderMessageCode -> EncodeDeleteOrderMessage(message.body)
      [] message.tag = OrderbookClearMessageCode -> EncodeOrderbookClearMessage(message.body)
      [] message.tag = QuoteRequestCode -> EncodeQuoteRequest(message.body)
      [] message.tag = CommodityDefinitionMessageCode -> EncodeCommodityDefinitionMessage(message.body)
      [] message.tag = ClassDefinitionMessageCode -> EncodeClassDefinitionMessage(message.body)
      [] message.tag = SeriesDefinitionBaseMessageCode -> EncodeSeriesDefinitionBaseMessage(message.body)
      [] message.tag = SeriesDefinitionExtendedMessageCode -> EncodeSeriesDefinitionExtendedMessage(message.body)
      [] message.tag = CombinationDefinitionMessageCode -> EncodeCombinationDefinitionMessage(message.body)
      [] message.tag = RefreshCompleteCode -> EncodeRefreshComplete(message.body)
      [] message.tag = LogonCode -> EncodeLogon(message.body)
      [] message.tag = LogonResponseCode -> EncodeLogonResponse(message.body)
      [] message.tag = RetransmissionRequestCode -> EncodeRetransmissionRequest(message.body)
      [] message.tag = RetransmissionResponseCode -> EncodeRetransmissionResponse(message.body)
      [] message.tag = SeriesStatisticsMessageCode -> EncodeSeriesStatisticsMessage(message.body)
      [] message.tag = MarketStatusMessageCode -> EncodeMarketStatusMessage(message.body)
      [] message.tag = SeriesStatusMessageCode -> EncodeSeriesStatusMessage(message.body)
      [] message.tag = CommodityStatusMessageCode -> EncodeCommodityStatusMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = TradeAmendmentMessageCode -> EncodeTradeAmendmentMessage(message.body)
      [] message.tag = TradeStatisticsMessageCode -> EncodeTradeStatisticsMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = AggregateOrderBookUpdateMessageCode -> DecodeAggregateOrderBookUpdateMessage(bytes)
              [] tag = CalculatedOpeningPriceMessageCode -> DecodeCalculatedOpeningPriceMessage(bytes)
              [] tag = SequenceResetCode -> DecodeSequenceReset(bytes)
              [] tag = DisasterRecoverySignalMessageCode -> DecodeDisasterRecoverySignalMessage(bytes)
              [] tag = ImpliedVolatilityMessageCode -> DecodeImpliedVolatilityMessage(bytes)
              [] tag = MarketAlertMessageCode -> DecodeMarketAlertMessage(bytes)
              [] tag = OpenInterestMessageCode -> DecodeOpenInterestMessage(bytes)
              [] tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = ModifyOrderMessageCode -> DecodeModifyOrderMessage(bytes)
              [] tag = DeleteOrderMessageCode -> DecodeDeleteOrderMessage(bytes)
              [] tag = OrderbookClearMessageCode -> DecodeOrderbookClearMessage(bytes)
              [] tag = QuoteRequestCode -> DecodeQuoteRequest(bytes)
              [] tag = CommodityDefinitionMessageCode -> DecodeCommodityDefinitionMessage(bytes)
              [] tag = ClassDefinitionMessageCode -> DecodeClassDefinitionMessage(bytes)
              [] tag = SeriesDefinitionBaseMessageCode -> DecodeSeriesDefinitionBaseMessage(bytes)
              [] tag = SeriesDefinitionExtendedMessageCode -> DecodeSeriesDefinitionExtendedMessage(bytes)
              [] tag = CombinationDefinitionMessageCode -> DecodeCombinationDefinitionMessage(bytes)
              [] tag = RefreshCompleteCode -> DecodeRefreshComplete(bytes)
              [] tag = LogonCode -> DecodeLogon(bytes)
              [] tag = LogonResponseCode -> DecodeLogonResponse(bytes)
              [] tag = RetransmissionRequestCode -> DecodeRetransmissionRequest(bytes)
              [] tag = RetransmissionResponseCode -> DecodeRetransmissionResponse(bytes)
              [] tag = SeriesStatisticsMessageCode -> DecodeSeriesStatisticsMessage(bytes)
              [] tag = MarketStatusMessageCode -> DecodeMarketStatusMessage(bytes)
              [] tag = SeriesStatusMessageCode -> DecodeSeriesStatusMessage(bytes)
              [] tag = CommodityStatusMessageCode -> DecodeCommodityStatusMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = TradeAmendmentMessageCode -> DecodeTradeAmendmentMessage(bytes)
              [] tag = TradeStatisticsMessageCode -> DecodeTradeStatisticsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> AggregateOrderBookUpdateMessageCode, body |-> ZeroAggregateOrderBookUpdateMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> AggregateOrderBookUpdateMessageCode, body |-> one] : one \in CheckedAggregateOrderBookUpdateMessage }
        \cup { [tag |-> CalculatedOpeningPriceMessageCode, body |-> one] : one \in CheckedCalculatedOpeningPriceMessage }
        \cup { [tag |-> SequenceResetCode, body |-> one] : one \in CheckedSequenceReset }
        \cup { [tag |-> DisasterRecoverySignalMessageCode, body |-> one] : one \in CheckedDisasterRecoverySignalMessage }
        \cup { [tag |-> ImpliedVolatilityMessageCode, body |-> one] : one \in CheckedImpliedVolatilityMessage }
        \cup { [tag |-> MarketAlertMessageCode, body |-> one] : one \in CheckedMarketAlertMessage }
        \cup { [tag |-> OpenInterestMessageCode, body |-> one] : one \in CheckedOpenInterestMessage }
        \cup { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> ModifyOrderMessageCode, body |-> one] : one \in CheckedModifyOrderMessage }
        \cup { [tag |-> DeleteOrderMessageCode, body |-> one] : one \in CheckedDeleteOrderMessage }
        \cup { [tag |-> OrderbookClearMessageCode, body |-> one] : one \in CheckedOrderbookClearMessage }
        \cup { [tag |-> QuoteRequestCode, body |-> one] : one \in CheckedQuoteRequest }
        \cup { [tag |-> CommodityDefinitionMessageCode, body |-> one] : one \in CheckedCommodityDefinitionMessage }
        \cup { [tag |-> ClassDefinitionMessageCode, body |-> one] : one \in CheckedClassDefinitionMessage }
        \cup { [tag |-> SeriesDefinitionBaseMessageCode, body |-> one] : one \in CheckedSeriesDefinitionBaseMessage }
        \cup { [tag |-> SeriesDefinitionExtendedMessageCode, body |-> one] : one \in CheckedSeriesDefinitionExtendedMessage }
        \cup { [tag |-> CombinationDefinitionMessageCode, body |-> one] : one \in CheckedCombinationDefinitionMessage }
        \cup { [tag |-> RefreshCompleteCode, body |-> one] : one \in CheckedRefreshComplete }
        \cup { [tag |-> LogonCode, body |-> one] : one \in CheckedLogon }
        \cup { [tag |-> LogonResponseCode, body |-> one] : one \in CheckedLogonResponse }
        \cup { [tag |-> RetransmissionRequestCode, body |-> one] : one \in CheckedRetransmissionRequest }
        \cup { [tag |-> RetransmissionResponseCode, body |-> one] : one \in CheckedRetransmissionResponse }
        \cup { [tag |-> SeriesStatisticsMessageCode, body |-> one] : one \in CheckedSeriesStatisticsMessage }
        \cup { [tag |-> MarketStatusMessageCode, body |-> one] : one \in CheckedMarketStatusMessage }
        \cup { [tag |-> SeriesStatusMessageCode, body |-> one] : one \in CheckedSeriesStatusMessage }
        \cup { [tag |-> CommodityStatusMessageCode, body |-> one] : one \in CheckedCommodityStatusMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> AggregateOrderBookUpdateMessageCode, body |-> ZeroAggregateOrderBookUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CalculatedOpeningPriceMessageCode, body |-> ZeroCalculatedOpeningPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetCode, body |-> ZeroSequenceReset]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DisasterRecoverySignalMessageCode, body |-> ZeroDisasterRecoverySignalMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ImpliedVolatilityMessageCode, body |-> ZeroImpliedVolatilityMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketAlertMessageCode, body |-> ZeroMarketAlertMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> ZeroOpenInterestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMessageCode, body |-> ZeroAddOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderMessageCode, body |-> ZeroModifyOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderMessageCode, body |-> ZeroDeleteOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderbookClearMessageCode, body |-> ZeroOrderbookClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteRequestCode, body |-> ZeroQuoteRequest]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CommodityDefinitionMessageCode, body |-> ZeroCommodityDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ClassDefinitionMessageCode, body |-> ZeroClassDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SeriesDefinitionBaseMessageCode, body |-> ZeroSeriesDefinitionBaseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SeriesDefinitionExtendedMessageCode, body |-> ZeroSeriesDefinitionExtendedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CombinationDefinitionMessageCode, body |-> ZeroCombinationDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshCompleteCode, body |-> ZeroRefreshComplete]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonCode, body |-> ZeroLogon]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonResponseCode, body |-> ZeroLogonResponse]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionRequestCode, body |-> ZeroRetransmissionRequest]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RetransmissionResponseCode, body |-> ZeroRetransmissionResponse]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SeriesStatisticsMessageCode, body |-> ZeroSeriesStatisticsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketStatusMessageCode, body |-> ZeroMarketStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SeriesStatusMessageCode, body |-> ZeroSeriesStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CommodityStatusMessageCode, body |-> ZeroCommodityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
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

(* Every Open Interest Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenInterestMessage ==
    \A message \in CheckedOpenInterestMessage :
        LET read == DecodeOpenInterestMessage(EncodeOpenInterestMessage(message))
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

(* Every Modify Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderMessage ==
    \A message \in CheckedModifyOrderMessage :
        LET read == DecodeModifyOrderMessage(EncodeModifyOrderMessage(message))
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

(* Every Commodity Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommodityDefinitionMessage ==
    \A message \in CheckedCommodityDefinitionMessage :
        LET read == DecodeCommodityDefinitionMessage(EncodeCommodityDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Class Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClassDefinitionMessage ==
    \A message \in CheckedClassDefinitionMessage :
        LET read == DecodeClassDefinitionMessage(EncodeClassDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Series Definition Base Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSeriesDefinitionBaseMessage ==
    \A message \in CheckedSeriesDefinitionBaseMessage :
        LET read == DecodeSeriesDefinitionBaseMessage(EncodeSeriesDefinitionBaseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Series Definition Extended Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSeriesDefinitionExtendedMessage ==
    \A message \in CheckedSeriesDefinitionExtendedMessage :
        LET read == DecodeSeriesDefinitionExtendedMessage(EncodeSeriesDefinitionExtendedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Combination Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCombinationDefinitionMessage ==
    \A message \in CheckedCombinationDefinitionMessage :
        LET read == DecodeCombinationDefinitionMessage(EncodeCombinationDefinitionMessage(message))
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

(* Every Series Statistics Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSeriesStatisticsMessage ==
    \A message \in CheckedSeriesStatisticsMessage :
        LET read == DecodeSeriesStatisticsMessage(EncodeSeriesStatisticsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStatusMessage ==
    \A message \in CheckedMarketStatusMessage :
        LET read == DecodeMarketStatusMessage(EncodeMarketStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Series Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSeriesStatusMessage ==
    \A message \in CheckedSeriesStatusMessage :
        LET read == DecodeSeriesStatusMessage(EncodeSeriesStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommodityStatusMessage ==
    \A message \in CheckedCommodityStatusMessage :
        LET read == DecodeCommodityStatusMessage(EncodeCommodityStatusMessage(message))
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

(* Book Entry laid out: what each field holds, and the bytes the model sends it as *)
LaidBookEntry ==
    << [ value |-> [ aggregateQuantity |-> Placed(1, 8),
                     price             |-> Placed(9, 4),
                     numberOfOrders    |-> Placed(13, 4),
                     side              |-> Placed(17, 1),
                     filler1           |-> Placed(18, 1),
                     priceLevel        |-> Placed(19, 1),
                     updateAction      |-> Placed(20, 1),
                     filler4           |-> Placed(21, 4) ],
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
    << [ value |-> [ orderbookId            |-> Placed(1, 4),
                     calculatedOpeningPrice |-> Placed(5, 4),
                     filler4                |-> Placed(9, 4),
                     quantity               |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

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
            [ alertId      |-> Placed(1, 2),
              source       |-> Placed(3, 1),
              filler1      |-> Placed(4, 1),
              header       |-> Placed(5, 320),
              lastFragment |-> Placed(325, 1),
              infoType     |-> Placed(326, 1),
              priority     |-> Placed(327, 1),
              noLines      |-> 72,
              content      |-> Placed(329, 320) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 327) \o <<72>> \o Placed(329, 320) ],
       [ value |-> [first EXCEPT !.alertId = Paged(1, 2), !.source = Paged(3, 1), !.filler1 = Paged(4, 1), !.header = Paged(5, 320), !.lastFragment = Paged(325, 1), !.infoType = Paged(326, 1), !.priority = Paged(327, 1), !.noLines = 1, !.content = Paged(329, 320)],
         sent  |-> Paged(1, 327) \o <<1>> \o Paged(329, 320) ] >>

(* Market Alert Message writes every byte where the model places it, and reads it from there *)
LayoutMarketAlertMessage ==
    \A at \in DOMAIN LaidMarketAlertMessage :
        LET laid == LaidMarketAlertMessage[at]
            read == DecodeMarketAlertMessage(laid.sent)
        IN  /\ EncodeMarketAlertMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenInterestMessage ==
    << [ value |-> [ dayIndicator |-> Placed(1, 2),
                     filler6      |-> Placed(3, 6),
                     orderbookId  |-> Placed(9, 4),
                     settlement   |-> Placed(13, 4),
                     dealCount    |-> Placed(17, 4),
                     grossOi      |-> Placed(21, 4),
                     netOi        |-> Placed(25, 4),
                     turnover     |-> Placed(29, 8) ],
         sent  |-> Placed(1, 36) ] >>

(* Open Interest Message writes every byte where the model places it, and reads it from there *)
LayoutOpenInterestMessage ==
    \A at \in DOMAIN LaidOpenInterestMessage :
        LET laid == LaidOpenInterestMessage[at]
            read == DecodeOpenInterestMessage(laid.sent)
        IN  /\ EncodeOpenInterestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessage ==
    << [ value |-> [ orderbookId       |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     price             |-> Placed(13, 4),
                     orderQuantity     |-> Placed(17, 4),
                     side              |-> Placed(21, 1),
                     lotType           |-> Placed(22, 1),
                     orderType         |-> Placed(23, 2),
                     orderBookPosition |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

(* Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessage ==
    \A at \in DOMAIN LaidAddOrderMessage :
        LET laid == LaidAddOrderMessage[at]
            read == DecodeAddOrderMessage(laid.sent)
        IN  /\ EncodeAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderMessage ==
    << [ value |-> [ orderbookId       |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     price             |-> Placed(13, 4),
                     orderQuantity     |-> Placed(17, 4),
                     side              |-> Placed(21, 1),
                     filler1           |-> Placed(22, 1),
                     orderType         |-> Placed(23, 2),
                     orderBookPosition |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

(* Modify Order Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderMessage ==
    \A at \in DOMAIN LaidModifyOrderMessage :
        LET laid == LaidModifyOrderMessage[at]
            read == DecodeModifyOrderMessage(laid.sent)
        IN  /\ EncodeModifyOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderMessage ==
    << [ value |-> [ orderbookId |-> Placed(1, 4),
                     orderId     |-> Placed(5, 8),
                     side        |-> Placed(13, 1),
                     filler1     |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderMessage ==
    \A at \in DOMAIN LaidDeleteOrderMessage :
        LET laid == LaidDeleteOrderMessage[at]
            read == DecodeDeleteOrderMessage(laid.sent)
        IN  /\ EncodeDeleteOrderMessage(laid.value) = laid.sent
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
    << [ value |-> [ orderbookId  |-> Placed(1, 4),
                     numberOfLots |-> Placed(5, 4),
                     bidAskFlag   |-> Placed(9, 1),
                     filler3      |-> Placed(10, 3) ],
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

(* Commodity Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommodityDefinitionMessage ==
    << [ value |-> [ commodityCode            |-> Placed(1, 2),
                     decimalInUnderlyingPrice |-> Placed(3, 2),
                     isinCode                 |-> Placed(5, 12),
                     baseCurrency             |-> Placed(17, 3),
                     underlyingPriceUnit      |-> Placed(20, 1),
                     commodityName            |-> Placed(21, 32),
                     nominalValue             |-> Placed(53, 8),
                     underlyingCode           |-> Placed(61, 20),
                     underlyingType           |-> Placed(81, 1),
                     effectiveTomorrow        |-> Placed(82, 1),
                     commodityId              |-> Placed(83, 6),
                     filler2                  |-> Placed(89, 2) ],
         sent  |-> Placed(1, 90) ] >>

(* Commodity Definition Message writes every byte where the model places it, and reads it from there *)
LayoutCommodityDefinitionMessage ==
    \A at \in DOMAIN LaidCommodityDefinitionMessage :
        LET laid == LaidCommodityDefinitionMessage[at]
            read == DecodeCommodityDefinitionMessage(laid.sent)
        IN  /\ EncodeCommodityDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Class Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClassDefinitionMessage ==
    << [ value |-> [ country               |-> Placed(1, 1),
                     market                |-> Placed(2, 1),
                     instrumentGroup       |-> Placed(3, 1),
                     modifier              |-> Placed(4, 1),
                     commodityCode         |-> Placed(5, 2),
                     filler2               |-> Placed(7, 2),
                     priceQuotationFactor  |-> Placed(9, 4),
                     contractSize          |-> Placed(13, 4),
                     decimalInStrikePrice  |-> Placed(17, 2),
                     decimalInContractSize |-> Placed(19, 2),
                     decimalInPremium      |-> Placed(21, 2),
                     rankingType           |-> Placed(23, 2),
                     tradable              |-> Placed(25, 1),
                     premiumUnit4Price     |-> Placed(26, 1),
                     baseCurrency          |-> Placed(27, 3),
                     instrumentClassId     |-> Placed(30, 14),
                     instrumentClassName   |-> Placed(44, 32),
                     isFractions           |-> Placed(76, 1),
                     settlementCurrencyId  |-> Placed(77, 32),
                     effectiveTomorrow     |-> Placed(109, 1),
                     tickStepSize          |-> Placed(110, 4),
                     filler1               |-> Placed(114, 1) ],
         sent  |-> Placed(1, 114) ] >>

(* Class Definition Message writes every byte where the model places it, and reads it from there *)
LayoutClassDefinitionMessage ==
    \A at \in DOMAIN LaidClassDefinitionMessage :
        LET laid == LaidClassDefinitionMessage[at]
            read == DecodeClassDefinitionMessage(laid.sent)
        IN  /\ EncodeClassDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Series Definition Base Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSeriesDefinitionBaseMessage ==
    << [ value |-> [ orderbookId           |-> Placed(1, 4),
                     symbol                |-> Placed(5, 32),
                     financialProduct      |-> Placed(37, 1),
                     numberOfDecimalsPrice |-> Placed(38, 2),
                     numberOfLegs          |-> Placed(40, 1),
                     strikePrice           |-> Placed(41, 4),
                     expirationDate        |-> Placed(45, 8),
                     decimalInStrikePrice  |-> Placed(53, 2),
                     putOrCall             |-> Placed(55, 1),
                     filler1               |-> Placed(56, 1) ],
         sent  |-> Placed(1, 56) ] >>

(* Series Definition Base Message writes every byte where the model places it, and reads it from there *)
LayoutSeriesDefinitionBaseMessage ==
    \A at \in DOMAIN LaidSeriesDefinitionBaseMessage :
        LET laid == LaidSeriesDefinitionBaseMessage[at]
            read == DecodeSeriesDefinitionBaseMessage(laid.sent)
        IN  /\ EncodeSeriesDefinitionBaseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Series Definition Extended Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSeriesDefinitionExtendedMessage ==
    << [ value |-> [ orderbookId          |-> Placed(1, 4),
                     symbol               |-> Placed(5, 32),
                     country              |-> Placed(37, 1),
                     market               |-> Placed(38, 1),
                     instrumentGroup      |-> Placed(39, 1),
                     modifier             |-> Placed(40, 1),
                     commodityCode        |-> Placed(41, 2),
                     expiryDate           |-> Placed(43, 2),
                     strikePrice          |-> Placed(45, 4),
                     contractSizeExtended |-> Placed(49, 8),
                     isinCode             |-> Placed(57, 12),
                     seriesStatus         |-> Placed(69, 1),
                     effectiveTomorrow    |-> Placed(70, 1),
                     priceQuotationFactor |-> Placed(71, 4),
                     priceMethod          |-> Placed(75, 1),
                     filler1              |-> Placed(76, 1),
                     effectiveExpDate     |-> Placed(77, 8),
                     dateTimeLastTrading  |-> Placed(85, 8),
                     dateTimeFirstTrading |-> Placed(93, 8) ],
         sent  |-> Placed(1, 100) ] >>

(* Series Definition Extended Message writes every byte where the model places it, and reads it from there *)
LayoutSeriesDefinitionExtendedMessage ==
    \A at \in DOMAIN LaidSeriesDefinitionExtendedMessage :
        LET laid == LaidSeriesDefinitionExtendedMessage[at]
            read == DecodeSeriesDefinitionExtendedMessage(laid.sent)
        IN  /\ EncodeSeriesDefinitionExtendedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Combination Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCombinationDefinitionMessage ==
    << [ value |-> [ comboOrderbookId |-> Placed(1, 4),
                     legOrderbookId   |-> Placed(5, 4),
                     filler3          |-> Placed(9, 3),
                     legSide          |-> Placed(12, 1),
                     legRatio         |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Combination Definition Message writes every byte where the model places it, and reads it from there *)
LayoutCombinationDefinitionMessage ==
    \A at \in DOMAIN LaidCombinationDefinitionMessage :
        LET laid == LaidCombinationDefinitionMessage[at]
            read == DecodeCombinationDefinitionMessage(laid.sent)
        IN  /\ EncodeCombinationDefinitionMessage(laid.value) = laid.sent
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

(* Series Statistics Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSeriesStatisticsMessage ==
    << [ value |-> [ orderbookId       |-> Placed(1, 4),
                     session           |-> Placed(5, 1),
                     filler3           |-> Placed(6, 3),
                     open              |-> Placed(9, 4),
                     high              |-> Placed(13, 4),
                     low               |-> Placed(17, 4),
                     tradeReportVolume |-> Placed(21, 8),
                     dealCount         |-> Placed(29, 4),
                     price             |-> Placed(33, 4),
                     turnover          |-> Placed(37, 8) ],
         sent  |-> Placed(1, 44) ] >>

(* Series Statistics Message writes every byte where the model places it, and reads it from there *)
LayoutSeriesStatisticsMessage ==
    \A at \in DOMAIN LaidSeriesStatisticsMessage :
        LET laid == LaidSeriesStatisticsMessage[at]
            read == DecodeSeriesStatisticsMessage(laid.sent)
        IN  /\ EncodeSeriesStatisticsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStatusMessage ==
    << [ value |-> [ stateLevel           |-> Placed(1, 2),
                     market               |-> Placed(3, 1),
                     instrument           |-> Placed(4, 1),
                     orderbookId          |-> Placed(5, 4),
                     commodityCode        |-> Placed(9, 2),
                     filler2              |-> Placed(11, 2),
                     actualStartDate      |-> Placed(13, 8),
                     actualStartTime      |-> Placed(21, 6),
                     plannedStartDate     |-> Placed(27, 8),
                     plannedStartTime     |-> Placed(35, 6),
                     secondsToStateChange |-> Placed(41, 2),
                     state                |-> Placed(43, 2),
                     priority             |-> Placed(45, 1),
                     filler3              |-> Placed(46, 3) ],
         sent  |-> Placed(1, 48) ] >>

(* Market Status Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStatusMessage ==
    \A at \in DOMAIN LaidMarketStatusMessage :
        LET laid == LaidMarketStatusMessage[at]
            read == DecodeMarketStatusMessage(laid.sent)
        IN  /\ EncodeMarketStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Series Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSeriesStatusMessage ==
    << [ value |-> [ orderbookId         |-> Placed(1, 4),
                     suspensionIndicator |-> Placed(5, 1),
                     seriesStatus        |-> Placed(6, 1),
                     filler2             |-> Placed(7, 2) ],
         sent  |-> Placed(1, 8) ] >>

(* Series Status Message writes every byte where the model places it, and reads it from there *)
LayoutSeriesStatusMessage ==
    \A at \in DOMAIN LaidSeriesStatusMessage :
        LET laid == LaidSeriesStatusMessage[at]
            read == DecodeSeriesStatusMessage(laid.sent)
        IN  /\ EncodeSeriesStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommodityStatusMessage ==
    << [ value |-> [ commodityCode |-> Placed(1, 2),
                     suspended     |-> Placed(3, 1),
                     locked        |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Commodity Status Message writes every byte where the model places it, and reads it from there *)
LayoutCommodityStatusMessage ==
    \A at \in DOMAIN LaidCommodityStatusMessage :
        LET laid == LaidCommodityStatusMessage[at]
            read == DecodeCommodityStatusMessage(laid.sent)
        IN  /\ EncodeCommodityStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ orderbookId    |-> Placed(1, 4),
                     orderId        |-> Placed(5, 8),
                     price          |-> Placed(13, 4),
                     tradeId        |-> Placed(17, 8),
                     comboGroupId   |-> Placed(25, 4),
                     tradeSide      |-> Placed(29, 1),
                     dealType       |-> Placed(30, 1),
                     tradeCondition |-> Placed(31, 2),
                     dealInfo       |-> Placed(33, 2),
                     filler2        |-> Placed(35, 2),
                     quantity       |-> Placed(37, 8),
                     tradeTime      |-> Placed(45, 8) ],
         sent  |-> Placed(1, 52) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Amendment Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeAmendmentMessage ==
    << [ value |-> [ tradeId      |-> Placed(1, 8),
                     comboGroupId |-> Placed(9, 4),
                     price        |-> Placed(13, 4),
                     quantity     |-> Placed(17, 8),
                     tradeTime    |-> Placed(25, 8),
                     tradeState   |-> Placed(33, 1),
                     filler3      |-> Placed(34, 3) ],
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
    << [ value |-> [ orderbookId                 |-> Placed(1, 4),
                     price                       |-> Placed(5, 4),
                     dealSource                  |-> Placed(9, 1),
                     session                     |-> Placed(10, 1),
                     filler2                     |-> Placed(11, 2),
                     statisticsAggregateQuantity |-> Placed(13, 8),
                     open                        |-> Placed(21, 4),
                     high                        |-> Placed(25, 4),
                     low                         |-> Placed(29, 4),
                     filler4                     |-> Placed(33, 4),
                     tradeReportVolume           |-> Placed(37, 8),
                     dealCount                   |-> Placed(45, 4),
                     turnover                    |-> Placed(49, 8) ],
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
    << [ value |-> [ payload |-> [tag |-> AggregateOrderBookUpdateMessageCode, body |-> LaidAggregateOrderBookUpdateMessage[1].value] ],
         sent  |-> <<60, 0, 97, 1>> \o LaidAggregateOrderBookUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CalculatedOpeningPriceMessageCode, body |-> LaidCalculatedOpeningPriceMessage[1].value] ],
         sent  |-> <<24, 0, 108, 1>> \o LaidCalculatedOpeningPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SequenceResetCode, body |-> LaidSequenceReset[1].value] ],
         sent  |-> <<8, 0, 100, 0>> \o LaidSequenceReset[1].sent ],
       [ value |-> [ payload |-> [tag |-> DisasterRecoverySignalMessageCode, body |-> LaidDisasterRecoverySignalMessage[1].value] ],
         sent  |-> <<8, 0, 105, 0>> \o LaidDisasterRecoverySignalMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ImpliedVolatilityMessageCode, body |-> LaidImpliedVolatilityMessage[1].value] ],
         sent  |-> <<12, 0, 111, 1>> \o LaidImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketAlertMessageCode, body |-> LaidMarketAlertMessage[1].value] ],
         sent  |-> <<140, 2, 67, 1>> \o LaidMarketAlertMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OpenInterestMessageCode, body |-> LaidOpenInterestMessage[1].value] ],
         sent  |-> <<40, 0, 110, 1>> \o LaidOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value] ],
         sent  |-> <<32, 0, 74, 1>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderMessageCode, body |-> LaidModifyOrderMessage[1].value] ],
         sent  |-> <<32, 0, 75, 1>> \o LaidModifyOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeleteOrderMessageCode, body |-> LaidDeleteOrderMessage[1].value] ],
         sent  |-> <<18, 0, 76, 1>> \o LaidDeleteOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderbookClearMessageCode, body |-> LaidOrderbookClearMessage[1].value] ],
         sent  |-> <<8, 0, 79, 1>> \o LaidOrderbookClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteRequestCode, body |-> LaidQuoteRequest[1].value] ],
         sent  |-> <<16, 0, 80, 1>> \o LaidQuoteRequest[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommodityDefinitionMessageCode, body |-> LaidCommodityDefinitionMessage[1].value] ],
         sent  |-> <<94, 0, 45, 1>> \o LaidCommodityDefinitionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ClassDefinitionMessageCode, body |-> LaidClassDefinitionMessage[1].value] ],
         sent  |-> <<118, 0, 46, 1>> \o LaidClassDefinitionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SeriesDefinitionBaseMessageCode, body |-> LaidSeriesDefinitionBaseMessage[1].value] ],
         sent  |-> <<60, 0, 47, 1>> \o LaidSeriesDefinitionBaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SeriesDefinitionExtendedMessageCode, body |-> LaidSeriesDefinitionExtendedMessage[1].value] ],
         sent  |-> <<104, 0, 48, 1>> \o LaidSeriesDefinitionExtendedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CombinationDefinitionMessageCode, body |-> LaidCombinationDefinitionMessage[1].value] ],
         sent  |-> <<20, 0, 49, 1>> \o LaidCombinationDefinitionMessage[1].sent ],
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
       [ value |-> [ payload |-> [tag |-> SeriesStatisticsMessageCode, body |-> LaidSeriesStatisticsMessage[1].value] ],
         sent  |-> <<48, 0, 107, 1>> \o LaidSeriesStatisticsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketStatusMessageCode, body |-> LaidMarketStatusMessage[1].value] ],
         sent  |-> <<52, 0, 64, 1>> \o LaidMarketStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SeriesStatusMessageCode, body |-> LaidSeriesStatusMessage[1].value] ],
         sent  |-> <<12, 0, 65, 1>> \o LaidSeriesStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommodityStatusMessageCode, body |-> LaidCommodityStatusMessage[1].value] ],
         sent  |-> <<8, 0, 66, 1>> \o LaidCommodityStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<56, 0, 94, 1>> \o LaidTradeMessage[1].sent ],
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

-------------- MODULE CfeFutures_MulticastDepthOfBook_v1_1_12 --------------
(***************************************************************************)
(* Chicago Board Options Exchange Futures Multicast Depth Of Book v1.1.12  *)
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
(* Note: Standard is as many Future Leg as Leg Count says, which the       *)
(* record making the choice reads and hands to it: the count is carried,   *)
(* and varied with the run it counts.                                      *)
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
      epoch         : Sample(4) ]

EncodeTimeMessage(message) ==
    message.timeReference
        \o message.epoch

DecodeTimeMessage(bytes) ==
    LET timeReference == ReadBytes(bytes, 4) IN IF ~timeReference.ok THEN Fail ELSE
    LET epoch == ReadBytes(timeReference.rest, 4) IN IF ~epoch.ok THEN Fail ELSE
    Ok([ timeReference |-> timeReference.value,
         epoch         |-> epoch.value ], epoch.rest)

ZeroTimeMessage ==
    [ timeReference |-> [i \in 1 .. 4 |-> 0],
      epoch         |-> [i \in 1 .. 4 |-> 0] ]

(* Time Message at zero, then each field in turn at the values it is checked at *)
CheckedTimeMessage ==
    { ZeroTimeMessage }
        \cup { [ZeroTimeMessage EXCEPT !.timeReference = one] : one \in Sample(4) }
        \cup { [ZeroTimeMessage EXCEPT !.epoch = one] : one \in Sample(4) }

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
(* Future Leg: 10 bytes                                                    *)
(***************************************************************************)

FutureLeg2 ==
    [ legRatio  : Sample(4),
      legSymbol : Sample(6) ]

EncodeFutureLeg2(message) ==
    message.legRatio
        \o message.legSymbol

DecodeFutureLeg2(bytes) ==
    LET legRatio == ReadBytes(bytes, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legRatio.rest, 6) IN IF ~legSymbol.ok THEN Fail ELSE
    Ok([ legRatio  |-> legRatio.value,
         legSymbol |-> legSymbol.value ], legSymbol.rest)

ZeroFutureLeg2 ==
    [ legRatio  |-> [i \in 1 .. 4 |-> 0],
      legSymbol |-> [i \in 1 .. 6 |-> 0] ]

(* Future Leg at zero, then each field in turn at the values it is checked at *)
CheckedFutureLeg2 ==
    { ZeroFutureLeg2 }
        \cup { [ZeroFutureLeg2 EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroFutureLeg2 EXCEPT !.legSymbol = one] : one \in Sample(6) }

(* A run of Future Leg, written one after another *)
RECURSIVE EncodeFutureLeg2List(_)
EncodeFutureLeg2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFutureLeg2(Head(messages)) \o EncodeFutureLeg2List(Tail(messages))

(* As many Future Leg as the field that counts them says *)
RECURSIVE ReadFutureLeg2List(_, _)
ReadFutureLeg2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFutureLeg2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFutureLeg2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Future Leg of each kind, for the lists that carry them *)
OneFutureLeg2 == { ZeroFutureLeg2 }

(***************************************************************************)
(* Variance                                                                *)
(***************************************************************************)

Variance ==
    [ realizedVariance   : Sample(8),
      numExpectedPrices  : Sample(2),
      numElapsedReturns  : Sample(2),
      previousSettlement : Sample(8),
      discountFactor     : Sample(8),
      initialStrike      : Sample(8),
      previousArmvm      : Sample(8),
      fedFundsRate       : Sample(8),
      futureLeg          : SampleLists(OneFutureLeg2) ]

EncodeVariance(message) ==
    message.realizedVariance
        \o message.numExpectedPrices
        \o message.numElapsedReturns
        \o message.previousSettlement
        \o message.discountFactor
        \o message.initialStrike
        \o message.previousArmvm
        \o message.fedFundsRate
        \o EncodeFutureLeg2List(message.futureLeg)

DecodeVariance(bytes, count) ==
    LET realizedVariance == ReadBytes(bytes, 8) IN IF ~realizedVariance.ok THEN Fail ELSE
    LET numExpectedPrices == ReadBytes(realizedVariance.rest, 2) IN IF ~numExpectedPrices.ok THEN Fail ELSE
    LET numElapsedReturns == ReadBytes(numExpectedPrices.rest, 2) IN IF ~numElapsedReturns.ok THEN Fail ELSE
    LET previousSettlement == ReadBytes(numElapsedReturns.rest, 8) IN IF ~previousSettlement.ok THEN Fail ELSE
    LET discountFactor == ReadBytes(previousSettlement.rest, 8) IN IF ~discountFactor.ok THEN Fail ELSE
    LET initialStrike == ReadBytes(discountFactor.rest, 8) IN IF ~initialStrike.ok THEN Fail ELSE
    LET previousArmvm == ReadBytes(initialStrike.rest, 8) IN IF ~previousArmvm.ok THEN Fail ELSE
    LET fedFundsRate == ReadBytes(previousArmvm.rest, 8) IN IF ~fedFundsRate.ok THEN Fail ELSE
    LET futureLeg == ReadFutureLeg2List(fedFundsRate.rest, count) IN IF ~futureLeg.ok THEN Fail ELSE
    Ok([ realizedVariance   |-> realizedVariance.value,
         numExpectedPrices  |-> numExpectedPrices.value,
         numElapsedReturns  |-> numElapsedReturns.value,
         previousSettlement |-> previousSettlement.value,
         discountFactor     |-> discountFactor.value,
         initialStrike      |-> initialStrike.value,
         previousArmvm      |-> previousArmvm.value,
         fedFundsRate       |-> fedFundsRate.value,
         futureLeg          |-> futureLeg.value ], futureLeg.rest)

ZeroVariance ==
    [ realizedVariance   |-> [i \in 1 .. 8 |-> 0],
      numExpectedPrices  |-> [i \in 1 .. 2 |-> 0],
      numElapsedReturns  |-> [i \in 1 .. 2 |-> 0],
      previousSettlement |-> [i \in 1 .. 8 |-> 0],
      discountFactor     |-> [i \in 1 .. 8 |-> 0],
      initialStrike      |-> [i \in 1 .. 8 |-> 0],
      previousArmvm      |-> [i \in 1 .. 8 |-> 0],
      fedFundsRate       |-> [i \in 1 .. 8 |-> 0],
      futureLeg          |-> << >> ]

(* Variance at zero, then each field in turn at the values it is checked at *)
CheckedVariance ==
    { ZeroVariance }
        \cup { [ZeroVariance EXCEPT !.realizedVariance = one] : one \in Sample(8) }
        \cup { [ZeroVariance EXCEPT !.numExpectedPrices = one] : one \in Sample(2) }
        \cup { [ZeroVariance EXCEPT !.numElapsedReturns = one] : one \in Sample(2) }
        \cup { [ZeroVariance EXCEPT !.previousSettlement = one] : one \in Sample(8) }
        \cup { [ZeroVariance EXCEPT !.discountFactor = one] : one \in Sample(8) }
        \cup { [ZeroVariance EXCEPT !.initialStrike = one] : one \in Sample(8) }
        \cup { [ZeroVariance EXCEPT !.previousArmvm = one] : one \in Sample(8) }
        \cup { [ZeroVariance EXCEPT !.fedFundsRate = one] : one \in Sample(8) }
        \cup { [ZeroVariance EXCEPT !.futureLeg = one] : one \in SampleLists(OneFutureLeg2) }

(***************************************************************************)
(* Future Block, selected by Futures Flags                                 *)
(***************************************************************************)

StandardCode == 0  \* 0x00
VarianceCode == 1  \* 0x01

FutureBlock ==
    { [tag |-> StandardCode, body |-> [entries |-> one]] : one \in SampleLists(OneFutureLeg) }
        \cup [ tag : {VarianceCode}, body : Variance ]

EncodeFutureBlock(message) ==
    CASE message.tag = StandardCode -> EncodeFutureLegList(message.body.entries)
      [] message.tag = VarianceCode -> EncodeVariance(message.body)

(* How many Future Leg a Future Block holds, which is what Leg Count states. *)
(* A case that is no run of them says nothing about the number, so it holds whatever was stated. *)
CountFutureBlock(choice, stated) ==
    CASE choice.tag = StandardCode -> Len(choice.body.entries)
      [] choice.tag = VarianceCode -> Len(choice.body.futureLeg)

DecodeFutureBlock(tag, count, bytes) ==
    LET read ==
            CASE tag = StandardCode -> (LET listed == ReadFutureLegList(bytes, count) IN IF ~listed.ok THEN Fail ELSE Ok([entries |-> listed.value], listed.rest))
              [] tag = VarianceCode -> DecodeVariance(bytes, count)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroFutureBlock == [tag |-> StandardCode, body |-> [entries |-> << >>]]

(* Each Future Block in turn, at the values the message it names is checked at *)
CheckedFutureBlock ==
    { [tag |-> StandardCode, body |-> [entries |-> one]] : one \in SampleLists(OneFutureLeg) }
        \cup { [tag |-> VarianceCode, body |-> one] : one \in CheckedVariance }

(***************************************************************************)
(* Futures Instrument Definition Message                                   *)
(***************************************************************************)

FuturesInstrumentDefinitionMessage ==
    [ timeOffset          : Sample(4),
      symbol              : Sample(6),
      unitTimestamp       : Sample(4),
      reportSymbol        : Sample(6),
      expirationDate      : Sample(4),
      contractSize        : Sample(2),
      listingState        : Sample(1),
      priceIncrement      : Sample(8),
      legCount            : 0 .. 255,
      legOffset           : Sample(1),
      varianceBlockOffset : Sample(1),
      contractDate        : Sample(4),
      futureBlock         : FutureBlock ]

EncodeFuturesInstrumentDefinitionMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.unitTimestamp
        \o message.reportSymbol
        \o EncodeUIntBE(message.futureBlock.tag, 1)
        \o message.expirationDate
        \o message.contractSize
        \o message.listingState
        \o message.priceIncrement
        \o EncodeUIntBE(message.legCount, 1)
        \o message.legOffset
        \o message.varianceBlockOffset
        \o message.contractDate
        \o EncodeFutureBlock(message.futureBlock)

DecodeFuturesInstrumentDefinitionMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET unitTimestamp == ReadBytes(symbol.rest, 4) IN IF ~unitTimestamp.ok THEN Fail ELSE
    LET reportSymbol == ReadBytes(unitTimestamp.rest, 6) IN IF ~reportSymbol.ok THEN Fail ELSE
    LET futuresFlags == ReadUIntBE(reportSymbol.rest, 1) IN IF ~futuresFlags.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(futuresFlags.rest, 4) IN IF ~expirationDate.ok THEN Fail ELSE
    LET contractSize == ReadBytes(expirationDate.rest, 2) IN IF ~contractSize.ok THEN Fail ELSE
    LET listingState == ReadBytes(contractSize.rest, 1) IN IF ~listingState.ok THEN Fail ELSE
    LET priceIncrement == ReadBytes(listingState.rest, 8) IN IF ~priceIncrement.ok THEN Fail ELSE
    LET legCount == ReadUIntBE(priceIncrement.rest, 1) IN IF ~legCount.ok THEN Fail ELSE
    LET legOffset == ReadBytes(legCount.rest, 1) IN IF ~legOffset.ok THEN Fail ELSE
    LET varianceBlockOffset == ReadBytes(legOffset.rest, 1) IN IF ~varianceBlockOffset.ok THEN Fail ELSE
    LET contractDate == ReadBytes(varianceBlockOffset.rest, 4) IN IF ~contractDate.ok THEN Fail ELSE
    LET futureBlock == DecodeFutureBlock(futuresFlags.value, legCount.value, contractDate.rest) IN IF ~futureBlock.ok THEN Fail ELSE
    Ok([ timeOffset          |-> timeOffset.value,
         symbol              |-> symbol.value,
         unitTimestamp       |-> unitTimestamp.value,
         reportSymbol        |-> reportSymbol.value,
         expirationDate      |-> expirationDate.value,
         contractSize        |-> contractSize.value,
         listingState        |-> listingState.value,
         priceIncrement      |-> priceIncrement.value,
         legCount            |-> legCount.value,
         legOffset           |-> legOffset.value,
         varianceBlockOffset |-> varianceBlockOffset.value,
         contractDate        |-> contractDate.value,
         futureBlock         |-> futureBlock.value ], futureBlock.rest)

ZeroFuturesInstrumentDefinitionMessage ==
    [ timeOffset          |-> [i \in 1 .. 4 |-> 0],
      symbol              |-> [i \in 1 .. 6 |-> 0],
      unitTimestamp       |-> [i \in 1 .. 4 |-> 0],
      reportSymbol        |-> [i \in 1 .. 6 |-> 0],
      expirationDate      |-> [i \in 1 .. 4 |-> 0],
      contractSize        |-> [i \in 1 .. 2 |-> 0],
      listingState        |-> [i \in 1 .. 1 |-> 0],
      priceIncrement      |-> [i \in 1 .. 8 |-> 0],
      legCount            |-> 0,
      legOffset           |-> [i \in 1 .. 1 |-> 0],
      varianceBlockOffset |-> [i \in 1 .. 1 |-> 0],
      contractDate        |-> [i \in 1 .. 4 |-> 0],
      futureBlock         |-> ZeroFutureBlock ]

(* Futures Instrument Definition Message at zero, then each field in turn at the values it is checked at *)
(* Leg Count is varied with the Future Block it counts, which is read as many as it says *)
CheckedFuturesInstrumentDefinitionMessage ==
    { ZeroFuturesInstrumentDefinitionMessage }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.unitTimestamp = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.reportSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.expirationDate = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.contractSize = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.listingState = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.priceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.legOffset = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.varianceBlockOffset = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.contractDate = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentDefinitionMessage EXCEPT !.legCount = CountFutureBlock(one, 0), !.futureBlock = one] : one \in CheckedFutureBlock }

(***************************************************************************)
(* Add Order Long Message: 31 bytes                                        *)
(***************************************************************************)

AddOrderLongMessage ==
    [ timeOffset    : Sample(4),
      orderId       : Sample(8),
      sideIndicator : Sample(1),
      longQuantity  : Sample(4),
      symbol        : Sample(6),
      longPrice     : Sample(8) ]

EncodeAddOrderLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.longQuantity
        \o message.symbol
        \o message.longPrice

DecodeAddOrderLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET longQuantity == ReadBytes(sideIndicator.rest, 4) IN IF ~longQuantity.ok THEN Fail ELSE
    LET symbol == ReadBytes(longQuantity.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET longPrice == ReadBytes(symbol.rest, 8) IN IF ~longPrice.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         orderId       |-> orderId.value,
         sideIndicator |-> sideIndicator.value,
         longQuantity  |-> longQuantity.value,
         symbol        |-> symbol.value,
         longPrice     |-> longPrice.value ], longPrice.rest)

ZeroAddOrderLongMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      sideIndicator |-> [i \in 1 .. 1 |-> 0],
      longQuantity  |-> [i \in 1 .. 4 |-> 0],
      symbol        |-> [i \in 1 .. 6 |-> 0],
      longPrice     |-> [i \in 1 .. 8 |-> 0] ]

(* Add Order Long Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderLongMessage ==
    { ZeroAddOrderLongMessage }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.longQuantity = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.longPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Add Order Short Message: 23 bytes                                       *)
(***************************************************************************)

AddOrderShortMessage ==
    [ timeOffset    : Sample(4),
      orderId       : Sample(8),
      sideIndicator : Sample(1),
      shortQuantity : Sample(2),
      symbol        : Sample(6),
      shortPrice    : Sample(2) ]

EncodeAddOrderShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.shortQuantity
        \o message.symbol
        \o message.shortPrice

DecodeAddOrderShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET shortQuantity == ReadBytes(sideIndicator.rest, 2) IN IF ~shortQuantity.ok THEN Fail ELSE
    LET symbol == ReadBytes(shortQuantity.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET shortPrice == ReadBytes(symbol.rest, 2) IN IF ~shortPrice.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         orderId       |-> orderId.value,
         sideIndicator |-> sideIndicator.value,
         shortQuantity |-> shortQuantity.value,
         symbol        |-> symbol.value,
         shortPrice    |-> shortPrice.value ], shortPrice.rest)

ZeroAddOrderShortMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      sideIndicator |-> [i \in 1 .. 1 |-> 0],
      shortQuantity |-> [i \in 1 .. 2 |-> 0],
      symbol        |-> [i \in 1 .. 6 |-> 0],
      shortPrice    |-> [i \in 1 .. 2 |-> 0] ]

(* Add Order Short Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderShortMessage ==
    { ZeroAddOrderShortMessage }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.shortQuantity = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.shortPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Executed Message: 25 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ timeOffset       : Sample(4),
      orderId          : Sample(8),
      executedQuantity : Sample(4),
      executionId      : Sample(8),
      tradeCondition   : Sample(1) ]

EncodeOrderExecutedMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.executedQuantity
        \o message.executionId
        \o message.tradeCondition

DecodeOrderExecutedMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderId.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET executionId == ReadBytes(executedQuantity.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset       |-> timeOffset.value,
         orderId          |-> orderId.value,
         executedQuantity |-> executedQuantity.value,
         executionId      |-> executionId.value,
         tradeCondition   |-> tradeCondition.value ], tradeCondition.rest)

ZeroOrderExecutedMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 4 |-> 0],
      executionId      |-> [i \in 1 .. 8 |-> 0],
      tradeCondition   |-> [i \in 1 .. 1 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Reduce Size Long Message: 16 bytes                                      *)
(***************************************************************************)

ReduceSizeLongMessage ==
    [ timeOffset           : Sample(4),
      orderId              : Sample(8),
      canceledLongQuantity : Sample(4) ]

EncodeReduceSizeLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.canceledLongQuantity

DecodeReduceSizeLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET canceledLongQuantity == ReadBytes(orderId.rest, 4) IN IF ~canceledLongQuantity.ok THEN Fail ELSE
    Ok([ timeOffset           |-> timeOffset.value,
         orderId              |-> orderId.value,
         canceledLongQuantity |-> canceledLongQuantity.value ], canceledLongQuantity.rest)

ZeroReduceSizeLongMessage ==
    [ timeOffset           |-> [i \in 1 .. 4 |-> 0],
      orderId              |-> [i \in 1 .. 8 |-> 0],
      canceledLongQuantity |-> [i \in 1 .. 4 |-> 0] ]

(* Reduce Size Long Message at zero, then each field in turn at the values it is checked at *)
CheckedReduceSizeLongMessage ==
    { ZeroReduceSizeLongMessage }
        \cup { [ZeroReduceSizeLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroReduceSizeLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroReduceSizeLongMessage EXCEPT !.canceledLongQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Reduce Size Short Message: 14 bytes                                     *)
(***************************************************************************)

ReduceSizeShortMessage ==
    [ timeOffset            : Sample(4),
      orderId               : Sample(8),
      canceledShortQuantity : Sample(2) ]

EncodeReduceSizeShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.canceledShortQuantity

DecodeReduceSizeShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET canceledShortQuantity == ReadBytes(orderId.rest, 2) IN IF ~canceledShortQuantity.ok THEN Fail ELSE
    Ok([ timeOffset            |-> timeOffset.value,
         orderId               |-> orderId.value,
         canceledShortQuantity |-> canceledShortQuantity.value ], canceledShortQuantity.rest)

ZeroReduceSizeShortMessage ==
    [ timeOffset            |-> [i \in 1 .. 4 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      canceledShortQuantity |-> [i \in 1 .. 2 |-> 0] ]

(* Reduce Size Short Message at zero, then each field in turn at the values it is checked at *)
CheckedReduceSizeShortMessage ==
    { ZeroReduceSizeShortMessage }
        \cup { [ZeroReduceSizeShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroReduceSizeShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroReduceSizeShortMessage EXCEPT !.canceledShortQuantity = one] : one \in Sample(2) }

(***************************************************************************)
(* Modify Order Long Message: 24 bytes                                     *)
(***************************************************************************)

ModifyOrderLongMessage ==
    [ timeOffset   : Sample(4),
      orderId      : Sample(8),
      longQuantity : Sample(4),
      longPrice    : Sample(8) ]

EncodeModifyOrderLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.longQuantity
        \o message.longPrice

DecodeModifyOrderLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET longQuantity == ReadBytes(orderId.rest, 4) IN IF ~longQuantity.ok THEN Fail ELSE
    LET longPrice == ReadBytes(longQuantity.rest, 8) IN IF ~longPrice.ok THEN Fail ELSE
    Ok([ timeOffset   |-> timeOffset.value,
         orderId      |-> orderId.value,
         longQuantity |-> longQuantity.value,
         longPrice    |-> longPrice.value ], longPrice.rest)

ZeroModifyOrderLongMessage ==
    [ timeOffset   |-> [i \in 1 .. 4 |-> 0],
      orderId      |-> [i \in 1 .. 8 |-> 0],
      longQuantity |-> [i \in 1 .. 4 |-> 0],
      longPrice    |-> [i \in 1 .. 8 |-> 0] ]

(* Modify Order Long Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderLongMessage ==
    { ZeroModifyOrderLongMessage }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.longQuantity = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderLongMessage EXCEPT !.longPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Modify Order Short Message: 16 bytes                                    *)
(***************************************************************************)

ModifyOrderShortMessage ==
    [ timeOffset    : Sample(4),
      orderId       : Sample(8),
      shortQuantity : Sample(2),
      shortPrice    : Sample(2) ]

EncodeModifyOrderShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.shortQuantity
        \o message.shortPrice

DecodeModifyOrderShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET shortQuantity == ReadBytes(orderId.rest, 2) IN IF ~shortQuantity.ok THEN Fail ELSE
    LET shortPrice == ReadBytes(shortQuantity.rest, 2) IN IF ~shortPrice.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         orderId       |-> orderId.value,
         shortQuantity |-> shortQuantity.value,
         shortPrice    |-> shortPrice.value ], shortPrice.rest)

ZeroModifyOrderShortMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      shortQuantity |-> [i \in 1 .. 2 |-> 0],
      shortPrice    |-> [i \in 1 .. 2 |-> 0] ]

(* Modify Order Short Message at zero, then each field in turn at the values it is checked at *)
CheckedModifyOrderShortMessage ==
    { ZeroModifyOrderShortMessage }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.shortQuantity = one] : one \in Sample(2) }
        \cup { [ZeroModifyOrderShortMessage EXCEPT !.shortPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Delete Order Message: 12 bytes                                          *)
(***************************************************************************)

DeleteOrderMessage ==
    [ timeOffset : Sample(4),
      orderId    : Sample(8) ]

EncodeDeleteOrderMessage(message) ==
    message.timeOffset
        \o message.orderId

DecodeDeleteOrderMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value,
         orderId    |-> orderId.value ], orderId.rest)

ZeroDeleteOrderMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0],
      orderId    |-> [i \in 1 .. 8 |-> 0] ]

(* Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedDeleteOrderMessage ==
    { ZeroDeleteOrderMessage }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Long Message: 40 bytes                                            *)
(***************************************************************************)

TradeLongMessage ==
    [ timeOffset     : Sample(4),
      orderId        : Sample(8),
      sideIndicator  : Sample(1),
      longQuantity   : Sample(4),
      symbol         : Sample(6),
      longPrice      : Sample(8),
      executionId    : Sample(8),
      tradeCondition : Sample(1) ]

EncodeTradeLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.longQuantity
        \o message.symbol
        \o message.longPrice
        \o message.executionId
        \o message.tradeCondition

DecodeTradeLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET longQuantity == ReadBytes(sideIndicator.rest, 4) IN IF ~longQuantity.ok THEN Fail ELSE
    LET symbol == ReadBytes(longQuantity.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET longPrice == ReadBytes(symbol.rest, 8) IN IF ~longPrice.ok THEN Fail ELSE
    LET executionId == ReadBytes(longPrice.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset     |-> timeOffset.value,
         orderId        |-> orderId.value,
         sideIndicator  |-> sideIndicator.value,
         longQuantity   |-> longQuantity.value,
         symbol         |-> symbol.value,
         longPrice      |-> longPrice.value,
         executionId    |-> executionId.value,
         tradeCondition |-> tradeCondition.value ], tradeCondition.rest)

ZeroTradeLongMessage ==
    [ timeOffset     |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      sideIndicator  |-> [i \in 1 .. 1 |-> 0],
      longQuantity   |-> [i \in 1 .. 4 |-> 0],
      symbol         |-> [i \in 1 .. 6 |-> 0],
      longPrice      |-> [i \in 1 .. 8 |-> 0],
      executionId    |-> [i \in 1 .. 8 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Long Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeLongMessage ==
    { ZeroTradeLongMessage }
        \cup { [ZeroTradeLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradeLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeLongMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeLongMessage EXCEPT !.longQuantity = one] : one \in Sample(4) }
        \cup { [ZeroTradeLongMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroTradeLongMessage EXCEPT !.longPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeLongMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTradeLongMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Short Message: 32 bytes                                           *)
(***************************************************************************)

TradeShortMessage ==
    [ timeOffset     : Sample(4),
      orderId        : Sample(8),
      sideIndicator  : Sample(1),
      shortQuantity  : Sample(2),
      symbol         : Sample(6),
      shortPrice     : Sample(2),
      executionId    : Sample(8),
      tradeCondition : Sample(1) ]

EncodeTradeShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.shortQuantity
        \o message.symbol
        \o message.shortPrice
        \o message.executionId
        \o message.tradeCondition

DecodeTradeShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET shortQuantity == ReadBytes(sideIndicator.rest, 2) IN IF ~shortQuantity.ok THEN Fail ELSE
    LET symbol == ReadBytes(shortQuantity.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET shortPrice == ReadBytes(symbol.rest, 2) IN IF ~shortPrice.ok THEN Fail ELSE
    LET executionId == ReadBytes(shortPrice.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset     |-> timeOffset.value,
         orderId        |-> orderId.value,
         sideIndicator  |-> sideIndicator.value,
         shortQuantity  |-> shortQuantity.value,
         symbol         |-> symbol.value,
         shortPrice     |-> shortPrice.value,
         executionId    |-> executionId.value,
         tradeCondition |-> tradeCondition.value ], tradeCondition.rest)

ZeroTradeShortMessage ==
    [ timeOffset     |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      sideIndicator  |-> [i \in 1 .. 1 |-> 0],
      shortQuantity  |-> [i \in 1 .. 2 |-> 0],
      symbol         |-> [i \in 1 .. 6 |-> 0],
      shortPrice     |-> [i \in 1 .. 2 |-> 0],
      executionId    |-> [i \in 1 .. 8 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Short Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeShortMessage ==
    { ZeroTradeShortMessage }
        \cup { [ZeroTradeShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradeShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeShortMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeShortMessage EXCEPT !.shortQuantity = one] : one \in Sample(2) }
        \cup { [ZeroTradeShortMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroTradeShortMessage EXCEPT !.shortPrice = one] : one \in Sample(2) }
        \cup { [ZeroTradeShortMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroTradeShortMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Transaction Begin: 4 bytes                                              *)
(***************************************************************************)

TransactionBegin ==
    [ timeOffset : Sample(4) ]

EncodeTransactionBegin(message) ==
    message.timeOffset

DecodeTransactionBegin(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroTransactionBegin ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Transaction Begin at zero, then each field in turn at the values it is checked at *)
CheckedTransactionBegin ==
    { ZeroTransactionBegin }
        \cup { [ZeroTransactionBegin EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Transaction End: 4 bytes                                                *)
(***************************************************************************)

TransactionEnd ==
    [ timeOffset : Sample(4) ]

EncodeTransactionEnd(message) ==
    message.timeOffset

DecodeTransactionEnd(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroTransactionEnd ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Transaction End at zero, then each field in turn at the values it is checked at *)
CheckedTransactionEnd ==
    { ZeroTransactionEnd }
        \cup { [ZeroTransactionEnd EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Break Message: 12 bytes                                           *)
(***************************************************************************)

TradeBreakMessage ==
    [ timeOffset  : Sample(4),
      executionId : Sample(8) ]

EncodeTradeBreakMessage(message) ==
    message.timeOffset
        \o message.executionId

DecodeTradeBreakMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET executionId == ReadBytes(timeOffset.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    Ok([ timeOffset  |-> timeOffset.value,
         executionId |-> executionId.value ], executionId.rest)

ZeroTradeBreakMessage ==
    [ timeOffset  |-> [i \in 1 .. 4 |-> 0],
      executionId |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Break Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBreakMessage ==
    { ZeroTradeBreakMessage }
        \cup { [ZeroTradeBreakMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.executionId = one] : one \in Sample(8) }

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
AddOrderLongMessageCode == 33  \* 0x21
AddOrderShortMessageCode == 34  \* 0x22
OrderExecutedMessageCode == 35  \* 0x23
ReduceSizeLongMessageCode == 37  \* 0x25
ReduceSizeShortMessageCode == 38  \* 0x26
ModifyOrderLongMessageCode == 39  \* 0x27
ModifyOrderShortMessageCode == 40  \* 0x28
DeleteOrderMessageCode == 41  \* 0x29
TradeLongMessageCode == 42  \* 0x2a
TradeShortMessageCode == 43  \* 0x2b
TransactionBeginCode == 188  \* 0xbc
TransactionEndCode == 189  \* 0xbd
TradeBreakMessageCode == 44  \* 0x2c
SettlementMessageCode == 185  \* 0xb9
EndOfDaySummaryMessageCode == 186  \* 0xba
TradingStatusMessageCode == 49  \* 0x31
EndOfSessionMessageCode == 45  \* 0x2d

Payload ==
    [ tag : {TimeReferenceMessageCode}, body : TimeReferenceMessage ]
        \cup [ tag : {TimeMessageCode}, body : TimeMessage ]
        \cup [ tag : {UnitClearMessageCode}, body : UnitClearMessage ]
        \cup [ tag : {FuturesInstrumentDefinitionMessageCode}, body : FuturesInstrumentDefinitionMessage ]
        \cup [ tag : {AddOrderLongMessageCode}, body : AddOrderLongMessage ]
        \cup [ tag : {AddOrderShortMessageCode}, body : AddOrderShortMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]
        \cup [ tag : {ReduceSizeLongMessageCode}, body : ReduceSizeLongMessage ]
        \cup [ tag : {ReduceSizeShortMessageCode}, body : ReduceSizeShortMessage ]
        \cup [ tag : {ModifyOrderLongMessageCode}, body : ModifyOrderLongMessage ]
        \cup [ tag : {ModifyOrderShortMessageCode}, body : ModifyOrderShortMessage ]
        \cup [ tag : {DeleteOrderMessageCode}, body : DeleteOrderMessage ]
        \cup [ tag : {TradeLongMessageCode}, body : TradeLongMessage ]
        \cup [ tag : {TradeShortMessageCode}, body : TradeShortMessage ]
        \cup [ tag : {TransactionBeginCode}, body : TransactionBegin ]
        \cup [ tag : {TransactionEndCode}, body : TransactionEnd ]
        \cup [ tag : {TradeBreakMessageCode}, body : TradeBreakMessage ]
        \cup [ tag : {SettlementMessageCode}, body : SettlementMessage ]
        \cup [ tag : {EndOfDaySummaryMessageCode}, body : EndOfDaySummaryMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]
        \cup [ tag : {EndOfSessionMessageCode}, body : EndOfSessionMessage ]

EncodePayload(message) ==
    CASE message.tag = TimeReferenceMessageCode -> EncodeTimeReferenceMessage(message.body)
      [] message.tag = TimeMessageCode -> EncodeTimeMessage(message.body)
      [] message.tag = UnitClearMessageCode -> EncodeUnitClearMessage(message.body)
      [] message.tag = FuturesInstrumentDefinitionMessageCode -> EncodeFuturesInstrumentDefinitionMessage(message.body)
      [] message.tag = AddOrderLongMessageCode -> EncodeAddOrderLongMessage(message.body)
      [] message.tag = AddOrderShortMessageCode -> EncodeAddOrderShortMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)
      [] message.tag = ReduceSizeLongMessageCode -> EncodeReduceSizeLongMessage(message.body)
      [] message.tag = ReduceSizeShortMessageCode -> EncodeReduceSizeShortMessage(message.body)
      [] message.tag = ModifyOrderLongMessageCode -> EncodeModifyOrderLongMessage(message.body)
      [] message.tag = ModifyOrderShortMessageCode -> EncodeModifyOrderShortMessage(message.body)
      [] message.tag = DeleteOrderMessageCode -> EncodeDeleteOrderMessage(message.body)
      [] message.tag = TradeLongMessageCode -> EncodeTradeLongMessage(message.body)
      [] message.tag = TradeShortMessageCode -> EncodeTradeShortMessage(message.body)
      [] message.tag = TransactionBeginCode -> EncodeTransactionBegin(message.body)
      [] message.tag = TransactionEndCode -> EncodeTransactionEnd(message.body)
      [] message.tag = TradeBreakMessageCode -> EncodeTradeBreakMessage(message.body)
      [] message.tag = SettlementMessageCode -> EncodeSettlementMessage(message.body)
      [] message.tag = EndOfDaySummaryMessageCode -> EncodeEndOfDaySummaryMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)
      [] message.tag = EndOfSessionMessageCode -> EncodeEndOfSessionMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TimeReferenceMessageCode -> DecodeTimeReferenceMessage(bytes)
              [] tag = TimeMessageCode -> DecodeTimeMessage(bytes)
              [] tag = UnitClearMessageCode -> DecodeUnitClearMessage(bytes)
              [] tag = FuturesInstrumentDefinitionMessageCode -> DecodeFuturesInstrumentDefinitionMessage(bytes)
              [] tag = AddOrderLongMessageCode -> DecodeAddOrderLongMessage(bytes)
              [] tag = AddOrderShortMessageCode -> DecodeAddOrderShortMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] tag = ReduceSizeLongMessageCode -> DecodeReduceSizeLongMessage(bytes)
              [] tag = ReduceSizeShortMessageCode -> DecodeReduceSizeShortMessage(bytes)
              [] tag = ModifyOrderLongMessageCode -> DecodeModifyOrderLongMessage(bytes)
              [] tag = ModifyOrderShortMessageCode -> DecodeModifyOrderShortMessage(bytes)
              [] tag = DeleteOrderMessageCode -> DecodeDeleteOrderMessage(bytes)
              [] tag = TradeLongMessageCode -> DecodeTradeLongMessage(bytes)
              [] tag = TradeShortMessageCode -> DecodeTradeShortMessage(bytes)
              [] tag = TransactionBeginCode -> DecodeTransactionBegin(bytes)
              [] tag = TransactionEndCode -> DecodeTransactionEnd(bytes)
              [] tag = TradeBreakMessageCode -> DecodeTradeBreakMessage(bytes)
              [] tag = SettlementMessageCode -> DecodeSettlementMessage(bytes)
              [] tag = EndOfDaySummaryMessageCode -> DecodeEndOfDaySummaryMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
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
        \cup { [tag |-> AddOrderLongMessageCode, body |-> one] : one \in CheckedAddOrderLongMessage }
        \cup { [tag |-> AddOrderShortMessageCode, body |-> one] : one \in CheckedAddOrderShortMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }
        \cup { [tag |-> ReduceSizeLongMessageCode, body |-> one] : one \in CheckedReduceSizeLongMessage }
        \cup { [tag |-> ReduceSizeShortMessageCode, body |-> one] : one \in CheckedReduceSizeShortMessage }
        \cup { [tag |-> ModifyOrderLongMessageCode, body |-> one] : one \in CheckedModifyOrderLongMessage }
        \cup { [tag |-> ModifyOrderShortMessageCode, body |-> one] : one \in CheckedModifyOrderShortMessage }
        \cup { [tag |-> DeleteOrderMessageCode, body |-> one] : one \in CheckedDeleteOrderMessage }
        \cup { [tag |-> TradeLongMessageCode, body |-> one] : one \in CheckedTradeLongMessage }
        \cup { [tag |-> TradeShortMessageCode, body |-> one] : one \in CheckedTradeShortMessage }
        \cup { [tag |-> TransactionBeginCode, body |-> one] : one \in CheckedTransactionBegin }
        \cup { [tag |-> TransactionEndCode, body |-> one] : one \in CheckedTransactionEnd }
        \cup { [tag |-> TradeBreakMessageCode, body |-> one] : one \in CheckedTradeBreakMessage }
        \cup { [tag |-> SettlementMessageCode, body |-> one] : one \in CheckedSettlementMessage }
        \cup { [tag |-> EndOfDaySummaryMessageCode, body |-> one] : one \in CheckedEndOfDaySummaryMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }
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
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderLongMessageCode, body |-> ZeroAddOrderLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderShortMessageCode, body |-> ZeroAddOrderShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutedMessageCode, body |-> ZeroOrderExecutedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReduceSizeLongMessageCode, body |-> ZeroReduceSizeLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReduceSizeShortMessageCode, body |-> ZeroReduceSizeShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderLongMessageCode, body |-> ZeroModifyOrderLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ModifyOrderShortMessageCode, body |-> ZeroModifyOrderShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeleteOrderMessageCode, body |-> ZeroDeleteOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeLongMessageCode, body |-> ZeroTradeLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeShortMessageCode, body |-> ZeroTradeShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TransactionBeginCode, body |-> ZeroTransactionBegin]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TransactionEndCode, body |-> ZeroTransactionEnd]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeBreakMessageCode, body |-> ZeroTradeBreakMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SettlementMessageCode, body |-> ZeroSettlementMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfDaySummaryMessageCode, body |-> ZeroEndOfDaySummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]],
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

(* Every Future Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureLeg2 ==
    \A message \in CheckedFutureLeg2 :
        LET read == DecodeFutureLeg2(EncodeFutureLeg2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Variance decodes back to what was encoded, and leaves nothing over *)
RoundTripVariance ==
    \A message \in CheckedVariance :
        LET read == DecodeVariance(EncodeVariance(message), Len(message.futureLeg))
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

(* Every Add Order Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderLongMessage ==
    \A message \in CheckedAddOrderLongMessage :
        LET read == DecodeAddOrderLongMessage(EncodeAddOrderLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderShortMessage ==
    \A message \in CheckedAddOrderShortMessage :
        LET read == DecodeAddOrderShortMessage(EncodeAddOrderShortMessage(message))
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

(* Every Reduce Size Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReduceSizeLongMessage ==
    \A message \in CheckedReduceSizeLongMessage :
        LET read == DecodeReduceSizeLongMessage(EncodeReduceSizeLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reduce Size Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReduceSizeShortMessage ==
    \A message \in CheckedReduceSizeShortMessage :
        LET read == DecodeReduceSizeShortMessage(EncodeReduceSizeShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderLongMessage ==
    \A message \in CheckedModifyOrderLongMessage :
        LET read == DecodeModifyOrderLongMessage(EncodeModifyOrderLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modify Order Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripModifyOrderShortMessage ==
    \A message \in CheckedModifyOrderShortMessage :
        LET read == DecodeModifyOrderShortMessage(EncodeModifyOrderShortMessage(message))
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

(* Every Trade Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeLongMessage ==
    \A message \in CheckedTradeLongMessage :
        LET read == DecodeTradeLongMessage(EncodeTradeLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeShortMessage ==
    \A message \in CheckedTradeShortMessage :
        LET read == DecodeTradeShortMessage(EncodeTradeShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transaction Begin decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactionBegin ==
    \A message \in CheckedTransactionBegin :
        LET read == DecodeTransactionBegin(EncodeTransactionBegin(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Transaction End decodes back to what was encoded, and leaves nothing over *)
RoundTripTransactionEnd ==
    \A message \in CheckedTransactionEnd :
        LET read == DecodeTransactionEnd(EncodeTransactionEnd(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Break Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBreakMessage ==
    \A message \in CheckedTradeBreakMessage :
        LET read == DecodeTradeBreakMessage(EncodeTradeBreakMessage(message))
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

(* A Future Block is selected by the Futures Flags it is written under *)
SelectsFutureBlock ==
    \A message \in CheckedFutureBlock :
        LET sent == EncodeFutureBlock(message)
            read == DecodeFutureBlock(message.tag, CountFutureBlock(message, 0), sent)
        IN  read.ok /\ read.value.tag = message.tag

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
                     epoch         |-> Placed(5, 4) ],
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

(* Future Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureLeg2 ==
    << [ value |-> [ legRatio  |-> Placed(1, 4),
                     legSymbol |-> Placed(5, 6) ],
         sent  |-> Placed(1, 10) ] >>

(* Future Leg writes every byte where the model places it, and reads it from there *)
LayoutFutureLeg2 ==
    \A at \in DOMAIN LaidFutureLeg2 :
        LET laid == LaidFutureLeg2[at]
            read == DecodeFutureLeg2(laid.sent)
        IN  /\ EncodeFutureLeg2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Variance laid out: what each field holds, and the bytes the model sends it as *)
LaidVariance ==
    << [ value |-> [ realizedVariance   |-> Placed(1, 8),
                     numExpectedPrices  |-> Placed(9, 2),
                     numElapsedReturns  |-> Placed(11, 2),
                     previousSettlement |-> Placed(13, 8),
                     discountFactor     |-> Placed(21, 8),
                     initialStrike      |-> Placed(29, 8),
                     previousArmvm      |-> Placed(37, 8),
                     fedFundsRate       |-> Placed(45, 8),
                     futureLeg          |-> <<LaidFutureLeg2[1].value, LaidFutureLeg2[1].value>> ],
         count |-> 2,
         sent  |-> Placed(1, 52) \o LaidFutureLeg2[1].sent \o LaidFutureLeg2[1].sent ] >>

(* Variance writes every byte where the model places it, and reads it from there *)
LayoutVariance ==
    \A at \in DOMAIN LaidVariance :
        LET laid == LaidVariance[at]
            read == DecodeVariance(laid.sent, laid.count)
        IN  /\ EncodeVariance(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Instrument Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesInstrumentDefinitionMessage ==
    LET first ==
            [ timeOffset          |-> Placed(1, 4),
              symbol              |-> Placed(5, 6),
              unitTimestamp       |-> Placed(11, 4),
              reportSymbol        |-> Placed(15, 6),
              expirationDate      |-> Placed(22, 4),
              contractSize        |-> Placed(26, 2),
              listingState        |-> Placed(28, 1),
              priceIncrement      |-> Placed(29, 8),
              legCount            |-> 2,
              legOffset           |-> Placed(38, 1),
              varianceBlockOffset |-> Placed(39, 1),
              contractDate        |-> Placed(40, 4),
              futureBlock         |-> [tag |-> StandardCode, body |-> [entries |-> <<LaidFutureLeg[1].value, LaidFutureLeg[1].value>>]] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 20) \o <<0>> \o Placed(22, 15) \o <<2>> \o Placed(38, 6) \o LaidFutureLeg[1].sent \o LaidFutureLeg[1].sent ],
       [ value |-> [first EXCEPT !.futureBlock = [tag |-> VarianceCode, body |-> LaidVariance[1].value]],
         sent  |-> Placed(1, 20) \o <<1>> \o Placed(22, 15) \o <<2>> \o Placed(38, 6) \o LaidVariance[1].sent ] >>

(* Futures Instrument Definition Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesInstrumentDefinitionMessage ==
    \A at \in DOMAIN LaidFuturesInstrumentDefinitionMessage :
        LET laid == LaidFuturesInstrumentDefinitionMessage[at]
            read == DecodeFuturesInstrumentDefinitionMessage(laid.sent)
        IN  /\ EncodeFuturesInstrumentDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderLongMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     orderId       |-> Placed(5, 8),
                     sideIndicator |-> Placed(13, 1),
                     longQuantity  |-> Placed(14, 4),
                     symbol        |-> Placed(18, 6),
                     longPrice     |-> Placed(24, 8) ],
         sent  |-> Placed(1, 31) ] >>

(* Add Order Long Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderLongMessage ==
    \A at \in DOMAIN LaidAddOrderLongMessage :
        LET laid == LaidAddOrderLongMessage[at]
            read == DecodeAddOrderLongMessage(laid.sent)
        IN  /\ EncodeAddOrderLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderShortMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     orderId       |-> Placed(5, 8),
                     sideIndicator |-> Placed(13, 1),
                     shortQuantity |-> Placed(14, 2),
                     symbol        |-> Placed(16, 6),
                     shortPrice    |-> Placed(22, 2) ],
         sent  |-> Placed(1, 23) ] >>

(* Add Order Short Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderShortMessage ==
    \A at \in DOMAIN LaidAddOrderShortMessage :
        LET laid == LaidAddOrderShortMessage[at]
            read == DecodeAddOrderShortMessage(laid.sent)
        IN  /\ EncodeAddOrderShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     orderId          |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 4),
                     executionId      |-> Placed(17, 8),
                     tradeCondition   |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedMessage ==
    \A at \in DOMAIN LaidOrderExecutedMessage :
        LET laid == LaidOrderExecutedMessage[at]
            read == DecodeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reduce Size Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReduceSizeLongMessage ==
    << [ value |-> [ timeOffset           |-> Placed(1, 4),
                     orderId              |-> Placed(5, 8),
                     canceledLongQuantity |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Reduce Size Long Message writes every byte where the model places it, and reads it from there *)
LayoutReduceSizeLongMessage ==
    \A at \in DOMAIN LaidReduceSizeLongMessage :
        LET laid == LaidReduceSizeLongMessage[at]
            read == DecodeReduceSizeLongMessage(laid.sent)
        IN  /\ EncodeReduceSizeLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reduce Size Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReduceSizeShortMessage ==
    << [ value |-> [ timeOffset            |-> Placed(1, 4),
                     orderId               |-> Placed(5, 8),
                     canceledShortQuantity |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Reduce Size Short Message writes every byte where the model places it, and reads it from there *)
LayoutReduceSizeShortMessage ==
    \A at \in DOMAIN LaidReduceSizeShortMessage :
        LET laid == LaidReduceSizeShortMessage[at]
            read == DecodeReduceSizeShortMessage(laid.sent)
        IN  /\ EncodeReduceSizeShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderLongMessage ==
    << [ value |-> [ timeOffset   |-> Placed(1, 4),
                     orderId      |-> Placed(5, 8),
                     longQuantity |-> Placed(13, 4),
                     longPrice    |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Modify Order Long Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderLongMessage ==
    \A at \in DOMAIN LaidModifyOrderLongMessage :
        LET laid == LaidModifyOrderLongMessage[at]
            read == DecodeModifyOrderLongMessage(laid.sent)
        IN  /\ EncodeModifyOrderLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modify Order Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidModifyOrderShortMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     orderId       |-> Placed(5, 8),
                     shortQuantity |-> Placed(13, 2),
                     shortPrice    |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Modify Order Short Message writes every byte where the model places it, and reads it from there *)
LayoutModifyOrderShortMessage ==
    \A at \in DOMAIN LaidModifyOrderShortMessage :
        LET laid == LaidModifyOrderShortMessage[at]
            read == DecodeModifyOrderShortMessage(laid.sent)
        IN  /\ EncodeModifyOrderShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeleteOrderMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4),
                     orderId    |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutDeleteOrderMessage ==
    \A at \in DOMAIN LaidDeleteOrderMessage :
        LET laid == LaidDeleteOrderMessage[at]
            read == DecodeDeleteOrderMessage(laid.sent)
        IN  /\ EncodeDeleteOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeLongMessage ==
    << [ value |-> [ timeOffset     |-> Placed(1, 4),
                     orderId        |-> Placed(5, 8),
                     sideIndicator  |-> Placed(13, 1),
                     longQuantity   |-> Placed(14, 4),
                     symbol         |-> Placed(18, 6),
                     longPrice      |-> Placed(24, 8),
                     executionId    |-> Placed(32, 8),
                     tradeCondition |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Trade Long Message writes every byte where the model places it, and reads it from there *)
LayoutTradeLongMessage ==
    \A at \in DOMAIN LaidTradeLongMessage :
        LET laid == LaidTradeLongMessage[at]
            read == DecodeTradeLongMessage(laid.sent)
        IN  /\ EncodeTradeLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeShortMessage ==
    << [ value |-> [ timeOffset     |-> Placed(1, 4),
                     orderId        |-> Placed(5, 8),
                     sideIndicator  |-> Placed(13, 1),
                     shortQuantity  |-> Placed(14, 2),
                     symbol         |-> Placed(16, 6),
                     shortPrice     |-> Placed(22, 2),
                     executionId    |-> Placed(24, 8),
                     tradeCondition |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Trade Short Message writes every byte where the model places it, and reads it from there *)
LayoutTradeShortMessage ==
    \A at \in DOMAIN LaidTradeShortMessage :
        LET laid == LaidTradeShortMessage[at]
            read == DecodeTradeShortMessage(laid.sent)
        IN  /\ EncodeTradeShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transaction Begin laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactionBegin ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Transaction Begin writes every byte where the model places it, and reads it from there *)
LayoutTransactionBegin ==
    \A at \in DOMAIN LaidTransactionBegin :
        LET laid == LaidTransactionBegin[at]
            read == DecodeTransactionBegin(laid.sent)
        IN  /\ EncodeTransactionBegin(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Transaction End laid out: what each field holds, and the bytes the model sends it as *)
LaidTransactionEnd ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Transaction End writes every byte where the model places it, and reads it from there *)
LayoutTransactionEnd ==
    \A at \in DOMAIN LaidTransactionEnd :
        LET laid == LaidTransactionEnd[at]
            read == DecodeTransactionEnd(laid.sent)
        IN  /\ EncodeTransactionEnd(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Break Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBreakMessage ==
    << [ value |-> [ timeOffset  |-> Placed(1, 4),
                     executionId |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Trade Break Message writes every byte where the model places it, and reads it from there *)
LayoutTradeBreakMessage ==
    \A at \in DOMAIN LaidTradeBreakMessage :
        LET laid == LaidTradeBreakMessage[at]
            read == DecodeTradeBreakMessage(laid.sent)
        IN  /\ EncodeTradeBreakMessage(laid.value) = laid.sent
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
       [ value |-> [ payload |-> [tag |-> AddOrderLongMessageCode, body |-> LaidAddOrderLongMessage[1].value] ],
         sent  |-> <<33, 33>> \o LaidAddOrderLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderShortMessageCode, body |-> LaidAddOrderShortMessage[1].value] ],
         sent  |-> <<25, 34>> \o LaidAddOrderShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value] ],
         sent  |-> <<27, 35>> \o LaidOrderExecutedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReduceSizeLongMessageCode, body |-> LaidReduceSizeLongMessage[1].value] ],
         sent  |-> <<18, 37>> \o LaidReduceSizeLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReduceSizeShortMessageCode, body |-> LaidReduceSizeShortMessage[1].value] ],
         sent  |-> <<16, 38>> \o LaidReduceSizeShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderLongMessageCode, body |-> LaidModifyOrderLongMessage[1].value] ],
         sent  |-> <<26, 39>> \o LaidModifyOrderLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ModifyOrderShortMessageCode, body |-> LaidModifyOrderShortMessage[1].value] ],
         sent  |-> <<18, 40>> \o LaidModifyOrderShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DeleteOrderMessageCode, body |-> LaidDeleteOrderMessage[1].value] ],
         sent  |-> <<14, 41>> \o LaidDeleteOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeLongMessageCode, body |-> LaidTradeLongMessage[1].value] ],
         sent  |-> <<42, 42>> \o LaidTradeLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeShortMessageCode, body |-> LaidTradeShortMessage[1].value] ],
         sent  |-> <<34, 43>> \o LaidTradeShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TransactionBeginCode, body |-> LaidTransactionBegin[1].value] ],
         sent  |-> <<6, 188>> \o LaidTransactionBegin[1].sent ],
       [ value |-> [ payload |-> [tag |-> TransactionEndCode, body |-> LaidTransactionEnd[1].value] ],
         sent  |-> <<6, 189>> \o LaidTransactionEnd[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeBreakMessageCode, body |-> LaidTradeBreakMessage[1].value] ],
         sent  |-> <<14, 44>> \o LaidTradeBreakMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SettlementMessageCode, body |-> LaidSettlementMessage[1].value] ],
         sent  |-> <<25, 185>> \o LaidSettlementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EndOfDaySummaryMessageCode, body |-> LaidEndOfDaySummaryMessage[1].value] ],
         sent  |-> <<65, 186>> \o LaidEndOfDaySummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value] ],
         sent  |-> <<18, 49>> \o LaidTradingStatusMessage[1].sent ],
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

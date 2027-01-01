-------------------- MODULE Deribit_MarketDataApi_v1_0 ---------------------
(***************************************************************************)
(* Coinbase Market Data Api v1.0                                           *)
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
(* Note: a Message Count of 0 marks Empty Packet and carries no Md         *)
(* Message.                                                                *)
(*                                                                         *)
(* Note: Execution Timestamp and what follows it are read only when the    *)
(* message runs on past what precedes them.                                *)
(*                                                                         *)
(* Note: Padding 2 and what follows it are read only when the message runs *)
(* on past what precedes them.                                             *)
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
(* Large Tick Sizes Group: 16 bytes                                        *)
(***************************************************************************)

LargeTickSizesGroup ==
    [ largeTickSize  : Sample(8),
      thresholdPrice : Sample(8) ]

EncodeLargeTickSizesGroup(message) ==
    message.largeTickSize
        \o message.thresholdPrice

DecodeLargeTickSizesGroup(bytes) ==
    LET largeTickSize == ReadBytes(bytes, 8) IN IF ~largeTickSize.ok THEN Fail ELSE
    LET thresholdPrice == ReadBytes(largeTickSize.rest, 8) IN IF ~thresholdPrice.ok THEN Fail ELSE
    Ok([ largeTickSize  |-> largeTickSize.value,
         thresholdPrice |-> thresholdPrice.value ], thresholdPrice.rest)

ZeroLargeTickSizesGroup ==
    [ largeTickSize  |-> [i \in 1 .. 8 |-> 0],
      thresholdPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Large Tick Sizes Group at zero, then each field in turn at the values it is checked at *)
CheckedLargeTickSizesGroup ==
    { ZeroLargeTickSizesGroup }
        \cup { [ZeroLargeTickSizesGroup EXCEPT !.largeTickSize = one] : one \in Sample(8) }
        \cup { [ZeroLargeTickSizesGroup EXCEPT !.thresholdPrice = one] : one \in Sample(8) }

(* A run of Large Tick Sizes Group, written one after another *)
RECURSIVE EncodeLargeTickSizesGroupList(_)
EncodeLargeTickSizesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLargeTickSizesGroup(Head(messages)) \o EncodeLargeTickSizesGroupList(Tail(messages))

(* As many Large Tick Sizes Group as the field that counts them says *)
RECURSIVE ReadLargeTickSizesGroupList(_, _)
ReadLargeTickSizesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLargeTickSizesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLargeTickSizesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Large Tick Sizes Group of each kind, for the lists that carry them *)
OneLargeTickSizesGroup == { ZeroLargeTickSizesGroup }

(***************************************************************************)
(* Large Tick Sizes Groups                                                 *)
(***************************************************************************)

LargeTickSizesGroups ==
    [ blockLength         : Sample(2),
      largeTickSizesGroup : SampleLists(OneLargeTickSizesGroup) ]

EncodeLargeTickSizesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.largeTickSizesGroup), 2)
        \o EncodeLargeTickSizesGroupList(message.largeTickSizesGroup)

DecodeLargeTickSizesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET largeTickSizesGroup == ReadLargeTickSizesGroupList(numInGroup.rest, numInGroup.value) IN IF ~largeTickSizesGroup.ok THEN Fail ELSE
    Ok([ blockLength         |-> blockLength.value,
         largeTickSizesGroup |-> largeTickSizesGroup.value ], largeTickSizesGroup.rest)

ZeroLargeTickSizesGroups ==
    [ blockLength         |-> [i \in 1 .. 2 |-> 0],
      largeTickSizesGroup |-> << >> ]

(* Large Tick Sizes Groups at zero, then each field in turn at the values it is checked at *)
CheckedLargeTickSizesGroups ==
    { ZeroLargeTickSizesGroups }
        \cup { [ZeroLargeTickSizesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLargeTickSizesGroups EXCEPT !.largeTickSizesGroup = one] : one \in SampleLists(OneLargeTickSizesGroup) }

(***************************************************************************)
(* Legs Group: 9 bytes                                                     *)
(***************************************************************************)

LegsGroup ==
    [ legInstrumentId : Sample(8),
      ratio           : Sample(1) ]

EncodeLegsGroup(message) ==
    message.legInstrumentId
        \o message.ratio

DecodeLegsGroup(bytes) ==
    LET legInstrumentId == ReadBytes(bytes, 8) IN IF ~legInstrumentId.ok THEN Fail ELSE
    LET ratio == ReadBytes(legInstrumentId.rest, 1) IN IF ~ratio.ok THEN Fail ELSE
    Ok([ legInstrumentId |-> legInstrumentId.value,
         ratio           |-> ratio.value ], ratio.rest)

ZeroLegsGroup ==
    [ legInstrumentId |-> [i \in 1 .. 8 |-> 0],
      ratio           |-> [i \in 1 .. 1 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup ==
    { ZeroLegsGroup }
        \cup { [ZeroLegsGroup EXCEPT !.legInstrumentId = one] : one \in Sample(8) }
        \cup { [ZeroLegsGroup EXCEPT !.ratio = one] : one \in Sample(1) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroupList(_)
EncodeLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup(Head(messages)) \o EncodeLegsGroupList(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroupList(_, _)
ReadLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup == { ZeroLegsGroup }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup) ]

EncodeLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.legsGroup), 2)
        \o EncodeLegsGroupList(message.legsGroup)

DecodeLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups ==
    { ZeroLegsGroups }
        \cup { [ZeroLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup) }

(***************************************************************************)
(* Instrument Definition Message                                           *)
(***************************************************************************)

InstrumentDefinitionMessage ==
    [ instrumentId         : Sample(8),
      name                 : Sample(128),
      indexId              : Sample(8),
      underlying           : Sample(64),
      quantityAsset        : Sample(8),
      priceAsset           : Sample(8),
      expiryTime           : Sample(8),
      strikePrice          : Sample(8),
      minOrderQuantity     : Sample(8),
      tickSize             : Sample(8),
      quantityExponent     : Sample(1),
      type                 : Sample(1),
      flags                : Sample(1),
      status               : Sample(1),
      largeTickSizesGroups : LargeTickSizesGroups,
      legsGroups           : LegsGroups ]

EncodeInstrumentDefinitionMessage(message) ==
    message.instrumentId
        \o message.name
        \o message.indexId
        \o message.underlying
        \o message.quantityAsset
        \o message.priceAsset
        \o message.expiryTime
        \o message.strikePrice
        \o message.minOrderQuantity
        \o message.tickSize
        \o message.quantityExponent
        \o message.type
        \o message.flags
        \o message.status
        \o EncodeLargeTickSizesGroups(message.largeTickSizesGroups)
        \o EncodeLegsGroups(message.legsGroups)

DecodeInstrumentDefinitionMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET name == ReadBytes(instrumentId.rest, 128) IN IF ~name.ok THEN Fail ELSE
    LET indexId == ReadBytes(name.rest, 8) IN IF ~indexId.ok THEN Fail ELSE
    LET underlying == ReadBytes(indexId.rest, 64) IN IF ~underlying.ok THEN Fail ELSE
    LET quantityAsset == ReadBytes(underlying.rest, 8) IN IF ~quantityAsset.ok THEN Fail ELSE
    LET priceAsset == ReadBytes(quantityAsset.rest, 8) IN IF ~priceAsset.ok THEN Fail ELSE
    LET expiryTime == ReadBytes(priceAsset.rest, 8) IN IF ~expiryTime.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expiryTime.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET minOrderQuantity == ReadBytes(strikePrice.rest, 8) IN IF ~minOrderQuantity.ok THEN Fail ELSE
    LET tickSize == ReadBytes(minOrderQuantity.rest, 8) IN IF ~tickSize.ok THEN Fail ELSE
    LET quantityExponent == ReadBytes(tickSize.rest, 1) IN IF ~quantityExponent.ok THEN Fail ELSE
    LET type == ReadBytes(quantityExponent.rest, 1) IN IF ~type.ok THEN Fail ELSE
    LET flags == ReadBytes(type.rest, 1) IN IF ~flags.ok THEN Fail ELSE
    LET status == ReadBytes(flags.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET largeTickSizesGroups == DecodeLargeTickSizesGroups(status.rest) IN IF ~largeTickSizesGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups(largeTickSizesGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    Ok([ instrumentId         |-> instrumentId.value,
         name                 |-> name.value,
         indexId              |-> indexId.value,
         underlying           |-> underlying.value,
         quantityAsset        |-> quantityAsset.value,
         priceAsset           |-> priceAsset.value,
         expiryTime           |-> expiryTime.value,
         strikePrice          |-> strikePrice.value,
         minOrderQuantity     |-> minOrderQuantity.value,
         tickSize             |-> tickSize.value,
         quantityExponent     |-> quantityExponent.value,
         type                 |-> type.value,
         flags                |-> flags.value,
         status               |-> status.value,
         largeTickSizesGroups |-> largeTickSizesGroups.value,
         legsGroups           |-> legsGroups.value ], legsGroups.rest)

ZeroInstrumentDefinitionMessage ==
    [ instrumentId         |-> [i \in 1 .. 8 |-> 0],
      name                 |-> [i \in 1 .. 128 |-> 0],
      indexId              |-> [i \in 1 .. 8 |-> 0],
      underlying           |-> [i \in 1 .. 64 |-> 0],
      quantityAsset        |-> [i \in 1 .. 8 |-> 0],
      priceAsset           |-> [i \in 1 .. 8 |-> 0],
      expiryTime           |-> [i \in 1 .. 8 |-> 0],
      strikePrice          |-> [i \in 1 .. 8 |-> 0],
      minOrderQuantity     |-> [i \in 1 .. 8 |-> 0],
      tickSize             |-> [i \in 1 .. 8 |-> 0],
      quantityExponent     |-> [i \in 1 .. 1 |-> 0],
      type                 |-> [i \in 1 .. 1 |-> 0],
      flags                |-> [i \in 1 .. 1 |-> 0],
      status               |-> [i \in 1 .. 1 |-> 0],
      largeTickSizesGroups |-> ZeroLargeTickSizesGroups,
      legsGroups           |-> ZeroLegsGroups ]

(* Instrument Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDefinitionMessage ==
    { ZeroInstrumentDefinitionMessage }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.name = one] : one \in Sample(128) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.indexId = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.underlying = one] : one \in Sample(64) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.quantityAsset = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.priceAsset = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.expiryTime = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.minOrderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.tickSize = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.quantityExponent = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.type = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.flags = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.largeTickSizesGroups = one] : one \in CheckedLargeTickSizesGroups }
        \cup { [ZeroInstrumentDefinitionMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups }

(***************************************************************************)
(* Index Definition Message: 136 bytes                                     *)
(***************************************************************************)

IndexDefinitionMessage ==
    [ indexId : Sample(8),
      name    : Sample(128) ]

EncodeIndexDefinitionMessage(message) ==
    message.indexId
        \o message.name

DecodeIndexDefinitionMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 8) IN IF ~indexId.ok THEN Fail ELSE
    LET name == ReadBytes(indexId.rest, 128) IN IF ~name.ok THEN Fail ELSE
    Ok([ indexId |-> indexId.value,
         name    |-> name.value ], name.rest)

ZeroIndexDefinitionMessage ==
    [ indexId |-> [i \in 1 .. 8 |-> 0],
      name    |-> [i \in 1 .. 128 |-> 0] ]

(* Index Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedIndexDefinitionMessage ==
    { ZeroIndexDefinitionMessage }
        \cup { [ZeroIndexDefinitionMessage EXCEPT !.indexId = one] : one \in Sample(8) }
        \cup { [ZeroIndexDefinitionMessage EXCEPT !.name = one] : one \in Sample(128) }

(***************************************************************************)
(* Index Info Message: 16 bytes                                            *)
(***************************************************************************)

IndexInfoMessage ==
    [ indexId    : Sample(8),
      indexPrice : Sample(8) ]

EncodeIndexInfoMessage(message) ==
    message.indexId
        \o message.indexPrice

DecodeIndexInfoMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 8) IN IF ~indexId.ok THEN Fail ELSE
    LET indexPrice == ReadBytes(indexId.rest, 8) IN IF ~indexPrice.ok THEN Fail ELSE
    Ok([ indexId    |-> indexId.value,
         indexPrice |-> indexPrice.value ], indexPrice.rest)

ZeroIndexInfoMessage ==
    [ indexId    |-> [i \in 1 .. 8 |-> 0],
      indexPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Index Info Message at zero, then each field in turn at the values it is checked at *)
CheckedIndexInfoMessage ==
    { ZeroIndexInfoMessage }
        \cup { [ZeroIndexInfoMessage EXCEPT !.indexId = one] : one \in Sample(8) }
        \cup { [ZeroIndexInfoMessage EXCEPT !.indexPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Instrument Info Message: 32 bytes                                       *)
(***************************************************************************)

InstrumentInfoMessage ==
    [ instrumentId : Sample(8),
      minSellPrice : Sample(8),
      maxBuyPrice  : Sample(8),
      markPrice    : Sample(8) ]

EncodeInstrumentInfoMessage(message) ==
    message.instrumentId
        \o message.minSellPrice
        \o message.maxBuyPrice
        \o message.markPrice

DecodeInstrumentInfoMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET minSellPrice == ReadBytes(instrumentId.rest, 8) IN IF ~minSellPrice.ok THEN Fail ELSE
    LET maxBuyPrice == ReadBytes(minSellPrice.rest, 8) IN IF ~maxBuyPrice.ok THEN Fail ELSE
    LET markPrice == ReadBytes(maxBuyPrice.rest, 8) IN IF ~markPrice.ok THEN Fail ELSE
    Ok([ instrumentId |-> instrumentId.value,
         minSellPrice |-> minSellPrice.value,
         maxBuyPrice  |-> maxBuyPrice.value,
         markPrice    |-> markPrice.value ], markPrice.rest)

ZeroInstrumentInfoMessage ==
    [ instrumentId |-> [i \in 1 .. 8 |-> 0],
      minSellPrice |-> [i \in 1 .. 8 |-> 0],
      maxBuyPrice  |-> [i \in 1 .. 8 |-> 0],
      markPrice    |-> [i \in 1 .. 8 |-> 0] ]

(* Instrument Info Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentInfoMessage ==
    { ZeroInstrumentInfoMessage }
        \cup { [ZeroInstrumentInfoMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentInfoMessage EXCEPT !.minSellPrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentInfoMessage EXCEPT !.maxBuyPrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentInfoMessage EXCEPT !.markPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Instrument Ref Message: 56 bytes                                        *)
(***************************************************************************)

InstrumentRefMessage ==
    [ instrumentId           : Sample(8),
      currentFunding         : Sample(8),
      funding8h              : Sample(8),
      estimatedDeliveryPrice : Sample(8),
      deliveryPrice          : Sample(8),
      settlementPrice        : Sample(8),
      openInterest           : Sample(8) ]

EncodeInstrumentRefMessage(message) ==
    message.instrumentId
        \o message.currentFunding
        \o message.funding8h
        \o message.estimatedDeliveryPrice
        \o message.deliveryPrice
        \o message.settlementPrice
        \o message.openInterest

DecodeInstrumentRefMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET currentFunding == ReadBytes(instrumentId.rest, 8) IN IF ~currentFunding.ok THEN Fail ELSE
    LET funding8h == ReadBytes(currentFunding.rest, 8) IN IF ~funding8h.ok THEN Fail ELSE
    LET estimatedDeliveryPrice == ReadBytes(funding8h.rest, 8) IN IF ~estimatedDeliveryPrice.ok THEN Fail ELSE
    LET deliveryPrice == ReadBytes(estimatedDeliveryPrice.rest, 8) IN IF ~deliveryPrice.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(deliveryPrice.rest, 8) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET openInterest == ReadBytes(settlementPrice.rest, 8) IN IF ~openInterest.ok THEN Fail ELSE
    Ok([ instrumentId           |-> instrumentId.value,
         currentFunding         |-> currentFunding.value,
         funding8h              |-> funding8h.value,
         estimatedDeliveryPrice |-> estimatedDeliveryPrice.value,
         deliveryPrice          |-> deliveryPrice.value,
         settlementPrice        |-> settlementPrice.value,
         openInterest           |-> openInterest.value ], openInterest.rest)

ZeroInstrumentRefMessage ==
    [ instrumentId           |-> [i \in 1 .. 8 |-> 0],
      currentFunding         |-> [i \in 1 .. 8 |-> 0],
      funding8h              |-> [i \in 1 .. 8 |-> 0],
      estimatedDeliveryPrice |-> [i \in 1 .. 8 |-> 0],
      deliveryPrice          |-> [i \in 1 .. 8 |-> 0],
      settlementPrice        |-> [i \in 1 .. 8 |-> 0],
      openInterest           |-> [i \in 1 .. 8 |-> 0] ]

(* Instrument Ref Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentRefMessage ==
    { ZeroInstrumentRefMessage }
        \cup { [ZeroInstrumentRefMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentRefMessage EXCEPT !.currentFunding = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentRefMessage EXCEPT !.funding8h = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentRefMessage EXCEPT !.estimatedDeliveryPrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentRefMessage EXCEPT !.deliveryPrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentRefMessage EXCEPT !.settlementPrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentRefMessage EXCEPT !.openInterest = one] : one \in Sample(8) }

(***************************************************************************)
(* Instrument Status Update Message: 9 bytes                               *)
(***************************************************************************)

InstrumentStatusUpdateMessage ==
    [ instrumentId  : Sample(8),
      tradingStatus : Sample(1) ]

EncodeInstrumentStatusUpdateMessage(message) ==
    message.instrumentId
        \o message.tradingStatus

DecodeInstrumentStatusUpdateMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(instrumentId.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    Ok([ instrumentId  |-> instrumentId.value,
         tradingStatus |-> tradingStatus.value ], tradingStatus.rest)

ZeroInstrumentStatusUpdateMessage ==
    [ instrumentId  |-> [i \in 1 .. 8 |-> 0],
      tradingStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Status Update Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentStatusUpdateMessage ==
    { ZeroInstrumentStatusUpdateMessage }
        \cup { [ZeroInstrumentStatusUpdateMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentStatusUpdateMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Put Message: 40 bytes                                               *)
(***************************************************************************)

BidPutMessage ==
    [ orderId          : Sample(8),
      instrumentId     : Sample(8),
      quantityMantissa : Sample(8),
      price            : Sample(8),
      sortOrderId      : Sample(8) ]

EncodeBidPutMessage(message) ==
    message.orderId
        \o message.instrumentId
        \o message.quantityMantissa
        \o message.price
        \o message.sortOrderId

DecodeBidPutMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quantityMantissa == ReadBytes(instrumentId.rest, 8) IN IF ~quantityMantissa.ok THEN Fail ELSE
    LET price == ReadBytes(quantityMantissa.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET sortOrderId == ReadBytes(price.rest, 8) IN IF ~sortOrderId.ok THEN Fail ELSE
    Ok([ orderId          |-> orderId.value,
         instrumentId     |-> instrumentId.value,
         quantityMantissa |-> quantityMantissa.value,
         price            |-> price.value,
         sortOrderId      |-> sortOrderId.value ], sortOrderId.rest)

ZeroBidPutMessage ==
    [ orderId          |-> [i \in 1 .. 8 |-> 0],
      instrumentId     |-> [i \in 1 .. 8 |-> 0],
      quantityMantissa |-> [i \in 1 .. 8 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      sortOrderId      |-> [i \in 1 .. 8 |-> 0] ]

(* Bid Put Message at zero, then each field in turn at the values it is checked at *)
CheckedBidPutMessage ==
    { ZeroBidPutMessage }
        \cup { [ZeroBidPutMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroBidPutMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroBidPutMessage EXCEPT !.quantityMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidPutMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroBidPutMessage EXCEPT !.sortOrderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Ask Put Message: 40 bytes                                               *)
(***************************************************************************)

AskPutMessage ==
    [ orderId          : Sample(8),
      instrumentId     : Sample(8),
      quantityMantissa : Sample(8),
      price            : Sample(8),
      sortOrderId      : Sample(8) ]

EncodeAskPutMessage(message) ==
    message.orderId
        \o message.instrumentId
        \o message.quantityMantissa
        \o message.price
        \o message.sortOrderId

DecodeAskPutMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quantityMantissa == ReadBytes(instrumentId.rest, 8) IN IF ~quantityMantissa.ok THEN Fail ELSE
    LET price == ReadBytes(quantityMantissa.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET sortOrderId == ReadBytes(price.rest, 8) IN IF ~sortOrderId.ok THEN Fail ELSE
    Ok([ orderId          |-> orderId.value,
         instrumentId     |-> instrumentId.value,
         quantityMantissa |-> quantityMantissa.value,
         price            |-> price.value,
         sortOrderId      |-> sortOrderId.value ], sortOrderId.rest)

ZeroAskPutMessage ==
    [ orderId          |-> [i \in 1 .. 8 |-> 0],
      instrumentId     |-> [i \in 1 .. 8 |-> 0],
      quantityMantissa |-> [i \in 1 .. 8 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      sortOrderId      |-> [i \in 1 .. 8 |-> 0] ]

(* Ask Put Message at zero, then each field in turn at the values it is checked at *)
CheckedAskPutMessage ==
    { ZeroAskPutMessage }
        \cup { [ZeroAskPutMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAskPutMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroAskPutMessage EXCEPT !.quantityMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAskPutMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAskPutMessage EXCEPT !.sortOrderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Bid Qty Reduced Message: 24 bytes                                       *)
(***************************************************************************)

BidQtyReducedMessage ==
    [ orderId          : Sample(8),
      instrumentId     : Sample(8),
      quantityMantissa : Sample(8) ]

EncodeBidQtyReducedMessage(message) ==
    message.orderId
        \o message.instrumentId
        \o message.quantityMantissa

DecodeBidQtyReducedMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quantityMantissa == ReadBytes(instrumentId.rest, 8) IN IF ~quantityMantissa.ok THEN Fail ELSE
    Ok([ orderId          |-> orderId.value,
         instrumentId     |-> instrumentId.value,
         quantityMantissa |-> quantityMantissa.value ], quantityMantissa.rest)

ZeroBidQtyReducedMessage ==
    [ orderId          |-> [i \in 1 .. 8 |-> 0],
      instrumentId     |-> [i \in 1 .. 8 |-> 0],
      quantityMantissa |-> [i \in 1 .. 8 |-> 0] ]

(* Bid Qty Reduced Message at zero, then each field in turn at the values it is checked at *)
CheckedBidQtyReducedMessage ==
    { ZeroBidQtyReducedMessage }
        \cup { [ZeroBidQtyReducedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroBidQtyReducedMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroBidQtyReducedMessage EXCEPT !.quantityMantissa = one] : one \in Sample(8) }

(***************************************************************************)
(* Ask Qty Reduced Message: 24 bytes                                       *)
(***************************************************************************)

AskQtyReducedMessage ==
    [ orderId          : Sample(8),
      instrumentId     : Sample(8),
      quantityMantissa : Sample(8) ]

EncodeAskQtyReducedMessage(message) ==
    message.orderId
        \o message.instrumentId
        \o message.quantityMantissa

DecodeAskQtyReducedMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quantityMantissa == ReadBytes(instrumentId.rest, 8) IN IF ~quantityMantissa.ok THEN Fail ELSE
    Ok([ orderId          |-> orderId.value,
         instrumentId     |-> instrumentId.value,
         quantityMantissa |-> quantityMantissa.value ], quantityMantissa.rest)

ZeroAskQtyReducedMessage ==
    [ orderId          |-> [i \in 1 .. 8 |-> 0],
      instrumentId     |-> [i \in 1 .. 8 |-> 0],
      quantityMantissa |-> [i \in 1 .. 8 |-> 0] ]

(* Ask Qty Reduced Message at zero, then each field in turn at the values it is checked at *)
CheckedAskQtyReducedMessage ==
    { ZeroAskQtyReducedMessage }
        \cup { [ZeroAskQtyReducedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAskQtyReducedMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroAskQtyReducedMessage EXCEPT !.quantityMantissa = one] : one \in Sample(8) }

(***************************************************************************)
(* Bid Delete Message: 16 bytes                                            *)
(***************************************************************************)

BidDeleteMessage ==
    [ orderId      : Sample(8),
      instrumentId : Sample(8) ]

EncodeBidDeleteMessage(message) ==
    message.orderId
        \o message.instrumentId

DecodeBidDeleteMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    Ok([ orderId      |-> orderId.value,
         instrumentId |-> instrumentId.value ], instrumentId.rest)

ZeroBidDeleteMessage ==
    [ orderId      |-> [i \in 1 .. 8 |-> 0],
      instrumentId |-> [i \in 1 .. 8 |-> 0] ]

(* Bid Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedBidDeleteMessage ==
    { ZeroBidDeleteMessage }
        \cup { [ZeroBidDeleteMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroBidDeleteMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }

(***************************************************************************)
(* Ask Delete Message: 16 bytes                                            *)
(***************************************************************************)

AskDeleteMessage ==
    [ orderId      : Sample(8),
      instrumentId : Sample(8) ]

EncodeAskDeleteMessage(message) ==
    message.orderId
        \o message.instrumentId

DecodeAskDeleteMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(orderId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    Ok([ orderId      |-> orderId.value,
         instrumentId |-> instrumentId.value ], instrumentId.rest)

ZeroAskDeleteMessage ==
    [ orderId      |-> [i \in 1 .. 8 |-> 0],
      instrumentId |-> [i \in 1 .. 8 |-> 0] ]

(* Ask Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedAskDeleteMessage ==
    { ZeroAskDeleteMessage }
        \cup { [ZeroAskDeleteMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAskDeleteMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Summary Message: 56 bytes                                         *)
(***************************************************************************)

TradeSummaryMessage ==
    [ instrumentId        : Sample(8),
      takerOrderId        : Sample(8),
      totalFilledMantissa : Sample(8),
      deepestPrice        : Sample(8),
      markPrice           : Sample(8),
      indexPrice          : Sample(8),
      tradeCount          : Sample(4),
      takerFlags          : Sample(4) ]

EncodeTradeSummaryMessage(message) ==
    message.instrumentId
        \o message.takerOrderId
        \o message.totalFilledMantissa
        \o message.deepestPrice
        \o message.markPrice
        \o message.indexPrice
        \o message.tradeCount
        \o message.takerFlags

DecodeTradeSummaryMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET takerOrderId == ReadBytes(instrumentId.rest, 8) IN IF ~takerOrderId.ok THEN Fail ELSE
    LET totalFilledMantissa == ReadBytes(takerOrderId.rest, 8) IN IF ~totalFilledMantissa.ok THEN Fail ELSE
    LET deepestPrice == ReadBytes(totalFilledMantissa.rest, 8) IN IF ~deepestPrice.ok THEN Fail ELSE
    LET markPrice == ReadBytes(deepestPrice.rest, 8) IN IF ~markPrice.ok THEN Fail ELSE
    LET indexPrice == ReadBytes(markPrice.rest, 8) IN IF ~indexPrice.ok THEN Fail ELSE
    LET tradeCount == ReadBytes(indexPrice.rest, 4) IN IF ~tradeCount.ok THEN Fail ELSE
    LET takerFlags == ReadBytes(tradeCount.rest, 4) IN IF ~takerFlags.ok THEN Fail ELSE
    Ok([ instrumentId        |-> instrumentId.value,
         takerOrderId        |-> takerOrderId.value,
         totalFilledMantissa |-> totalFilledMantissa.value,
         deepestPrice        |-> deepestPrice.value,
         markPrice           |-> markPrice.value,
         indexPrice          |-> indexPrice.value,
         tradeCount          |-> tradeCount.value,
         takerFlags          |-> takerFlags.value ], takerFlags.rest)

ZeroTradeSummaryMessage ==
    [ instrumentId        |-> [i \in 1 .. 8 |-> 0],
      takerOrderId        |-> [i \in 1 .. 8 |-> 0],
      totalFilledMantissa |-> [i \in 1 .. 8 |-> 0],
      deepestPrice        |-> [i \in 1 .. 8 |-> 0],
      markPrice           |-> [i \in 1 .. 8 |-> 0],
      indexPrice          |-> [i \in 1 .. 8 |-> 0],
      tradeCount          |-> [i \in 1 .. 4 |-> 0],
      takerFlags          |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeSummaryMessage ==
    { ZeroTradeSummaryMessage }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.takerOrderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.totalFilledMantissa = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.deepestPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.markPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.indexPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.tradeCount = one] : one \in Sample(4) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.takerFlags = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Message: 44 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ matchId         : Sample(8),
      instrumentId    : Sample(8),
      makerOrderId    : Sample(8),
      fillQtyMantissa : Sample(8),
      fillPrice       : Sample(8),
      makerFlags      : Sample(4) ]

EncodeTradeMessage(message) ==
    message.matchId
        \o message.instrumentId
        \o message.makerOrderId
        \o message.fillQtyMantissa
        \o message.fillPrice
        \o message.makerFlags

DecodeTradeMessage(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(matchId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET makerOrderId == ReadBytes(instrumentId.rest, 8) IN IF ~makerOrderId.ok THEN Fail ELSE
    LET fillQtyMantissa == ReadBytes(makerOrderId.rest, 8) IN IF ~fillQtyMantissa.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillQtyMantissa.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET makerFlags == ReadBytes(fillPrice.rest, 4) IN IF ~makerFlags.ok THEN Fail ELSE
    Ok([ matchId         |-> matchId.value,
         instrumentId    |-> instrumentId.value,
         makerOrderId    |-> makerOrderId.value,
         fillQtyMantissa |-> fillQtyMantissa.value,
         fillPrice       |-> fillPrice.value,
         makerFlags      |-> makerFlags.value ], makerFlags.rest)

ZeroTradeMessage ==
    [ matchId         |-> [i \in 1 .. 8 |-> 0],
      instrumentId    |-> [i \in 1 .. 8 |-> 0],
      makerOrderId    |-> [i \in 1 .. 8 |-> 0],
      fillQtyMantissa |-> [i \in 1 .. 8 |-> 0],
      fillPrice       |-> [i \in 1 .. 8 |-> 0],
      makerFlags      |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.makerOrderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.fillQtyMantissa = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.makerFlags = one] : one \in Sample(4) }

(***************************************************************************)
(* Block Trade Message: 8 bytes                                            *)
(***************************************************************************)

BlockTradeMessageTail2 ==
    [ executionTimestamp : Sample(8) ]

EncodeBlockTradeMessageTail2(message) ==
    message.executionTimestamp

DecodeBlockTradeMessageTail2(bytes) ==
    LET executionTimestamp == ReadBytes(bytes, 8) IN IF ~executionTimestamp.ok THEN Fail ELSE
    Ok([ executionTimestamp |-> executionTimestamp.value ], executionTimestamp.rest)

ZeroBlockTradeMessageTail2 ==
    [ executionTimestamp |-> [i \in 1 .. 8 |-> 0] ]

(* Block Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBlockTradeMessageTail2 ==
    { ZeroBlockTradeMessageTail2 }
        \cup { [ZeroBlockTradeMessageTail2 EXCEPT !.executionTimestamp = one] : one \in Sample(8) }

(* Block Trade Message runs on only when bytes remain, so it is there or it is not *)
WithoutBlockTradeMessageTail2 == [there |-> FALSE, value |-> ZeroBlockTradeMessageTail2]

MaybeBlockTradeMessageTail2 ==
    { WithoutBlockTradeMessageTail2 }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedBlockTradeMessageTail2 }

ReadBlockTradeMessageTail2Maybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutBlockTradeMessageTail2, << >>)
    ELSE LET one == DecodeBlockTradeMessageTail2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Block Trade Message                                                     *)
(***************************************************************************)

BlockTradeMessageTail ==
    [ padding2              : Sample(2),
      blockTradeMessageTail : MaybeBlockTradeMessageTail2 ]

EncodeBlockTradeMessageTail(message) ==
    message.padding2
        \o IF message.blockTradeMessageTail.there THEN EncodeBlockTradeMessageTail2(message.blockTradeMessageTail.value) ELSE << >>

DecodeBlockTradeMessageTail(bytes) ==
    LET padding2 == ReadBytes(bytes, 2) IN IF ~padding2.ok THEN Fail ELSE
    LET blockTradeMessageTail == ReadBlockTradeMessageTail2Maybe(padding2.rest) IN IF ~blockTradeMessageTail.ok THEN Fail ELSE
    Ok([ padding2              |-> padding2.value,
         blockTradeMessageTail |-> blockTradeMessageTail.value ], blockTradeMessageTail.rest)

ZeroBlockTradeMessageTail ==
    [ padding2              |-> [i \in 1 .. 2 |-> 0],
      blockTradeMessageTail |-> WithoutBlockTradeMessageTail2 ]

(* Block Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBlockTradeMessageTail ==
    { ZeroBlockTradeMessageTail }
        \cup { [ZeroBlockTradeMessageTail EXCEPT !.padding2 = one] : one \in Sample(2) }
        \cup { [ZeroBlockTradeMessageTail EXCEPT !.blockTradeMessageTail = one] : one \in MaybeBlockTradeMessageTail2 }

(* Block Trade Message runs on only when bytes remain, so it is there or it is not *)
WithoutBlockTradeMessageTail == [there |-> FALSE, value |-> ZeroBlockTradeMessageTail]

MaybeBlockTradeMessageTail ==
    { WithoutBlockTradeMessageTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedBlockTradeMessageTail }

ReadBlockTradeMessageTailMaybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutBlockTradeMessageTail, << >>)
    ELSE LET one == DecodeBlockTradeMessageTail(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Block Trade Message                                                     *)
(***************************************************************************)

BlockTradeMessage ==
    [ matchId               : Sample(8),
      instrumentId          : Sample(8),
      blockTradeId          : Sample(8),
      blockRfqId            : Sample(8),
      fillQtyMantissa       : Sample(8),
      fillPrice             : Sample(8),
      markPrice             : Sample(8),
      indexPrice            : Sample(8),
      impliedVolatility     : Sample(8),
      takerFlags            : Sample(4),
      numberOfLegs          : Sample(2),
      blockTradeMessageTail : MaybeBlockTradeMessageTail ]

EncodeBlockTradeMessage(message) ==
    message.matchId
        \o message.instrumentId
        \o message.blockTradeId
        \o message.blockRfqId
        \o message.fillQtyMantissa
        \o message.fillPrice
        \o message.markPrice
        \o message.indexPrice
        \o message.impliedVolatility
        \o message.takerFlags
        \o message.numberOfLegs
        \o IF message.blockTradeMessageTail.there THEN EncodeBlockTradeMessageTail(message.blockTradeMessageTail.value) ELSE << >>

DecodeBlockTradeMessage(bytes) ==
    LET matchId == ReadBytes(bytes, 8) IN IF ~matchId.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(matchId.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET blockTradeId == ReadBytes(instrumentId.rest, 8) IN IF ~blockTradeId.ok THEN Fail ELSE
    LET blockRfqId == ReadBytes(blockTradeId.rest, 8) IN IF ~blockRfqId.ok THEN Fail ELSE
    LET fillQtyMantissa == ReadBytes(blockRfqId.rest, 8) IN IF ~fillQtyMantissa.ok THEN Fail ELSE
    LET fillPrice == ReadBytes(fillQtyMantissa.rest, 8) IN IF ~fillPrice.ok THEN Fail ELSE
    LET markPrice == ReadBytes(fillPrice.rest, 8) IN IF ~markPrice.ok THEN Fail ELSE
    LET indexPrice == ReadBytes(markPrice.rest, 8) IN IF ~indexPrice.ok THEN Fail ELSE
    LET impliedVolatility == ReadBytes(indexPrice.rest, 8) IN IF ~impliedVolatility.ok THEN Fail ELSE
    LET takerFlags == ReadBytes(impliedVolatility.rest, 4) IN IF ~takerFlags.ok THEN Fail ELSE
    LET numberOfLegs == ReadBytes(takerFlags.rest, 2) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET blockTradeMessageTail == ReadBlockTradeMessageTailMaybe(numberOfLegs.rest) IN IF ~blockTradeMessageTail.ok THEN Fail ELSE
    Ok([ matchId               |-> matchId.value,
         instrumentId          |-> instrumentId.value,
         blockTradeId          |-> blockTradeId.value,
         blockRfqId            |-> blockRfqId.value,
         fillQtyMantissa       |-> fillQtyMantissa.value,
         fillPrice             |-> fillPrice.value,
         markPrice             |-> markPrice.value,
         indexPrice            |-> indexPrice.value,
         impliedVolatility     |-> impliedVolatility.value,
         takerFlags            |-> takerFlags.value,
         numberOfLegs          |-> numberOfLegs.value,
         blockTradeMessageTail |-> blockTradeMessageTail.value ], blockTradeMessageTail.rest)

ZeroBlockTradeMessage ==
    [ matchId               |-> [i \in 1 .. 8 |-> 0],
      instrumentId          |-> [i \in 1 .. 8 |-> 0],
      blockTradeId          |-> [i \in 1 .. 8 |-> 0],
      blockRfqId            |-> [i \in 1 .. 8 |-> 0],
      fillQtyMantissa       |-> [i \in 1 .. 8 |-> 0],
      fillPrice             |-> [i \in 1 .. 8 |-> 0],
      markPrice             |-> [i \in 1 .. 8 |-> 0],
      indexPrice            |-> [i \in 1 .. 8 |-> 0],
      impliedVolatility     |-> [i \in 1 .. 8 |-> 0],
      takerFlags            |-> [i \in 1 .. 4 |-> 0],
      numberOfLegs          |-> [i \in 1 .. 2 |-> 0],
      blockTradeMessageTail |-> WithoutBlockTradeMessageTail ]

(* Block Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBlockTradeMessage ==
    { ZeroBlockTradeMessage }
        \cup { [ZeroBlockTradeMessage EXCEPT !.matchId = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.blockTradeId = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.blockRfqId = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.fillQtyMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.fillPrice = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.markPrice = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.indexPrice = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.impliedVolatility = one] : one \in Sample(8) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.takerFlags = one] : one \in Sample(4) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.numberOfLegs = one] : one \in Sample(2) }
        \cup { [ZeroBlockTradeMessage EXCEPT !.blockTradeMessageTail = one] : one \in MaybeBlockTradeMessageTail }

(***************************************************************************)
(* Snapshot Header Message: 24 bytes                                       *)
(***************************************************************************)

SnapshotHeaderMessage ==
    [ instrumentId         : Sample(8),
      incrementalTimestamp : Sample(8),
      incrementalSeqNum    : Sample(8) ]

EncodeSnapshotHeaderMessage(message) ==
    message.instrumentId
        \o message.incrementalTimestamp
        \o message.incrementalSeqNum

DecodeSnapshotHeaderMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET incrementalTimestamp == ReadBytes(instrumentId.rest, 8) IN IF ~incrementalTimestamp.ok THEN Fail ELSE
    LET incrementalSeqNum == ReadBytes(incrementalTimestamp.rest, 8) IN IF ~incrementalSeqNum.ok THEN Fail ELSE
    Ok([ instrumentId         |-> instrumentId.value,
         incrementalTimestamp |-> incrementalTimestamp.value,
         incrementalSeqNum    |-> incrementalSeqNum.value ], incrementalSeqNum.rest)

ZeroSnapshotHeaderMessage ==
    [ instrumentId         |-> [i \in 1 .. 8 |-> 0],
      incrementalTimestamp |-> [i \in 1 .. 8 |-> 0],
      incrementalSeqNum    |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Header Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotHeaderMessage ==
    { ZeroSnapshotHeaderMessage }
        \cup { [ZeroSnapshotHeaderMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotHeaderMessage EXCEPT !.incrementalTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotHeaderMessage EXCEPT !.incrementalSeqNum = one] : one \in Sample(8) }

(***************************************************************************)
(* Snapshot Trailer Message: 24 bytes                                      *)
(***************************************************************************)

SnapshotTrailerMessage ==
    [ instrumentId    : Sample(8),
      timestamp       : Sample(8),
      incrementSeqNum : Sample(8) ]

EncodeSnapshotTrailerMessage(message) ==
    message.instrumentId
        \o message.timestamp
        \o message.incrementSeqNum

DecodeSnapshotTrailerMessage(bytes) ==
    LET instrumentId == ReadBytes(bytes, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(instrumentId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET incrementSeqNum == ReadBytes(timestamp.rest, 8) IN IF ~incrementSeqNum.ok THEN Fail ELSE
    Ok([ instrumentId    |-> instrumentId.value,
         timestamp       |-> timestamp.value,
         incrementSeqNum |-> incrementSeqNum.value ], incrementSeqNum.rest)

ZeroSnapshotTrailerMessage ==
    [ instrumentId    |-> [i \in 1 .. 8 |-> 0],
      timestamp       |-> [i \in 1 .. 8 |-> 0],
      incrementSeqNum |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Trailer Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotTrailerMessage ==
    { ZeroSnapshotTrailerMessage }
        \cup { [ZeroSnapshotTrailerMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotTrailerMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotTrailerMessage EXCEPT !.incrementSeqNum = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Cycle Message: 4 bytes                                           *)
(***************************************************************************)

EndOfCycleMessage ==
    [ activeInstrumentCount : Sample(4) ]

EncodeEndOfCycleMessage(message) ==
    message.activeInstrumentCount

DecodeEndOfCycleMessage(bytes) ==
    LET activeInstrumentCount == ReadBytes(bytes, 4) IN IF ~activeInstrumentCount.ok THEN Fail ELSE
    Ok([ activeInstrumentCount |-> activeInstrumentCount.value ], activeInstrumentCount.rest)

ZeroEndOfCycleMessage ==
    [ activeInstrumentCount |-> [i \in 1 .. 4 |-> 0] ]

(* End Of Cycle Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfCycleMessage ==
    { ZeroEndOfCycleMessage }
        \cup { [ZeroEndOfCycleMessage EXCEPT !.activeInstrumentCount = one] : one \in Sample(4) }

(***************************************************************************)
(* Retransmit Request Message: 9 bytes                                     *)
(***************************************************************************)

RetransmitRequestMessage ==
    [ beginSeqNum       : Sample(8),
      messageCountShort : Sample(1) ]

EncodeRetransmitRequestMessage(message) ==
    message.beginSeqNum
        \o message.messageCountShort

DecodeRetransmitRequestMessage(bytes) ==
    LET beginSeqNum == ReadBytes(bytes, 8) IN IF ~beginSeqNum.ok THEN Fail ELSE
    LET messageCountShort == ReadBytes(beginSeqNum.rest, 1) IN IF ~messageCountShort.ok THEN Fail ELSE
    Ok([ beginSeqNum       |-> beginSeqNum.value,
         messageCountShort |-> messageCountShort.value ], messageCountShort.rest)

ZeroRetransmitRequestMessage ==
    [ beginSeqNum       |-> [i \in 1 .. 8 |-> 0],
      messageCountShort |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmit Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitRequestMessage ==
    { ZeroRetransmitRequestMessage }
        \cup { [ZeroRetransmitRequestMessage EXCEPT !.beginSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRequestMessage EXCEPT !.messageCountShort = one] : one \in Sample(1) }

(***************************************************************************)
(* Retransmit Reject Message: 49 bytes                                     *)
(***************************************************************************)

RetransmitRejectMessage ==
    [ retryDelayNanos : Sample(8),
      details         : Sample(40),
      reason          : Sample(1) ]

EncodeRetransmitRejectMessage(message) ==
    message.retryDelayNanos
        \o message.details
        \o message.reason

DecodeRetransmitRejectMessage(bytes) ==
    LET retryDelayNanos == ReadBytes(bytes, 8) IN IF ~retryDelayNanos.ok THEN Fail ELSE
    LET details == ReadBytes(retryDelayNanos.rest, 40) IN IF ~details.ok THEN Fail ELSE
    LET reason == ReadBytes(details.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ retryDelayNanos |-> retryDelayNanos.value,
         details         |-> details.value,
         reason          |-> reason.value ], reason.rest)

ZeroRetransmitRejectMessage ==
    [ retryDelayNanos |-> [i \in 1 .. 8 |-> 0],
      details         |-> [i \in 1 .. 40 |-> 0],
      reason          |-> [i \in 1 .. 1 |-> 0] ]

(* Retransmit Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRetransmitRejectMessage ==
    { ZeroRetransmitRejectMessage }
        \cup { [ZeroRetransmitRejectMessage EXCEPT !.retryDelayNanos = one] : one \in Sample(8) }
        \cup { [ZeroRetransmitRejectMessage EXCEPT !.details = one] : one \in Sample(40) }
        \cup { [ZeroRetransmitRejectMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

InstrumentDefinitionMessageCode == 10  \* 0x0a
IndexDefinitionMessageCode == 11  \* 0x0b
IndexInfoMessageCode == 12  \* 0x0c
InstrumentInfoMessageCode == 14  \* 0x0e
InstrumentRefMessageCode == 15  \* 0x0f
InstrumentStatusUpdateMessageCode == 16  \* 0x10
BidPutMessageCode == 20  \* 0x14
AskPutMessageCode == 21  \* 0x15
BidQtyReducedMessageCode == 22  \* 0x16
AskQtyReducedMessageCode == 23  \* 0x17
BidDeleteMessageCode == 24  \* 0x18
AskDeleteMessageCode == 25  \* 0x19
TradeSummaryMessageCode == 30  \* 0x1e
TradeMessageCode == 31  \* 0x1f
BlockTradeMessageCode == 33  \* 0x21
SnapshotHeaderMessageCode == 100  \* 0x64
SnapshotTrailerMessageCode == 101  \* 0x65
EndOfCycleMessageCode == 119  \* 0x77
RetransmitRequestMessageCode == 200  \* 0xc8
RetransmitRejectMessageCode == 202  \* 0xca

Payload ==
    [ tag : {InstrumentDefinitionMessageCode}, body : InstrumentDefinitionMessage ]
        \cup [ tag : {IndexDefinitionMessageCode}, body : IndexDefinitionMessage ]
        \cup [ tag : {IndexInfoMessageCode}, body : IndexInfoMessage ]
        \cup [ tag : {InstrumentInfoMessageCode}, body : InstrumentInfoMessage ]
        \cup [ tag : {InstrumentRefMessageCode}, body : InstrumentRefMessage ]
        \cup [ tag : {InstrumentStatusUpdateMessageCode}, body : InstrumentStatusUpdateMessage ]
        \cup [ tag : {BidPutMessageCode}, body : BidPutMessage ]
        \cup [ tag : {AskPutMessageCode}, body : AskPutMessage ]
        \cup [ tag : {BidQtyReducedMessageCode}, body : BidQtyReducedMessage ]
        \cup [ tag : {AskQtyReducedMessageCode}, body : AskQtyReducedMessage ]
        \cup [ tag : {BidDeleteMessageCode}, body : BidDeleteMessage ]
        \cup [ tag : {AskDeleteMessageCode}, body : AskDeleteMessage ]
        \cup [ tag : {TradeSummaryMessageCode}, body : TradeSummaryMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {BlockTradeMessageCode}, body : BlockTradeMessage ]
        \cup [ tag : {SnapshotHeaderMessageCode}, body : SnapshotHeaderMessage ]
        \cup [ tag : {SnapshotTrailerMessageCode}, body : SnapshotTrailerMessage ]
        \cup [ tag : {EndOfCycleMessageCode}, body : EndOfCycleMessage ]
        \cup [ tag : {RetransmitRequestMessageCode}, body : RetransmitRequestMessage ]
        \cup [ tag : {RetransmitRejectMessageCode}, body : RetransmitRejectMessage ]

EncodePayload(message) ==
    CASE message.tag = InstrumentDefinitionMessageCode -> EncodeInstrumentDefinitionMessage(message.body)
      [] message.tag = IndexDefinitionMessageCode -> EncodeIndexDefinitionMessage(message.body)
      [] message.tag = IndexInfoMessageCode -> EncodeIndexInfoMessage(message.body)
      [] message.tag = InstrumentInfoMessageCode -> EncodeInstrumentInfoMessage(message.body)
      [] message.tag = InstrumentRefMessageCode -> EncodeInstrumentRefMessage(message.body)
      [] message.tag = InstrumentStatusUpdateMessageCode -> EncodeInstrumentStatusUpdateMessage(message.body)
      [] message.tag = BidPutMessageCode -> EncodeBidPutMessage(message.body)
      [] message.tag = AskPutMessageCode -> EncodeAskPutMessage(message.body)
      [] message.tag = BidQtyReducedMessageCode -> EncodeBidQtyReducedMessage(message.body)
      [] message.tag = AskQtyReducedMessageCode -> EncodeAskQtyReducedMessage(message.body)
      [] message.tag = BidDeleteMessageCode -> EncodeBidDeleteMessage(message.body)
      [] message.tag = AskDeleteMessageCode -> EncodeAskDeleteMessage(message.body)
      [] message.tag = TradeSummaryMessageCode -> EncodeTradeSummaryMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = BlockTradeMessageCode -> EncodeBlockTradeMessage(message.body)
      [] message.tag = SnapshotHeaderMessageCode -> EncodeSnapshotHeaderMessage(message.body)
      [] message.tag = SnapshotTrailerMessageCode -> EncodeSnapshotTrailerMessage(message.body)
      [] message.tag = EndOfCycleMessageCode -> EncodeEndOfCycleMessage(message.body)
      [] message.tag = RetransmitRequestMessageCode -> EncodeRetransmitRequestMessage(message.body)
      [] message.tag = RetransmitRejectMessageCode -> EncodeRetransmitRejectMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = InstrumentDefinitionMessageCode -> DecodeInstrumentDefinitionMessage(bytes)
              [] tag = IndexDefinitionMessageCode -> DecodeIndexDefinitionMessage(bytes)
              [] tag = IndexInfoMessageCode -> DecodeIndexInfoMessage(bytes)
              [] tag = InstrumentInfoMessageCode -> DecodeInstrumentInfoMessage(bytes)
              [] tag = InstrumentRefMessageCode -> DecodeInstrumentRefMessage(bytes)
              [] tag = InstrumentStatusUpdateMessageCode -> DecodeInstrumentStatusUpdateMessage(bytes)
              [] tag = BidPutMessageCode -> DecodeBidPutMessage(bytes)
              [] tag = AskPutMessageCode -> DecodeAskPutMessage(bytes)
              [] tag = BidQtyReducedMessageCode -> DecodeBidQtyReducedMessage(bytes)
              [] tag = AskQtyReducedMessageCode -> DecodeAskQtyReducedMessage(bytes)
              [] tag = BidDeleteMessageCode -> DecodeBidDeleteMessage(bytes)
              [] tag = AskDeleteMessageCode -> DecodeAskDeleteMessage(bytes)
              [] tag = TradeSummaryMessageCode -> DecodeTradeSummaryMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = BlockTradeMessageCode -> DecodeBlockTradeMessage(bytes)
              [] tag = SnapshotHeaderMessageCode -> DecodeSnapshotHeaderMessage(bytes)
              [] tag = SnapshotTrailerMessageCode -> DecodeSnapshotTrailerMessage(bytes)
              [] tag = EndOfCycleMessageCode -> DecodeEndOfCycleMessage(bytes)
              [] tag = RetransmitRequestMessageCode -> DecodeRetransmitRequestMessage(bytes)
              [] tag = RetransmitRejectMessageCode -> DecodeRetransmitRejectMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> InstrumentDefinitionMessageCode, body |-> ZeroInstrumentDefinitionMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> InstrumentDefinitionMessageCode, body |-> one] : one \in CheckedInstrumentDefinitionMessage }
        \cup { [tag |-> IndexDefinitionMessageCode, body |-> one] : one \in CheckedIndexDefinitionMessage }
        \cup { [tag |-> IndexInfoMessageCode, body |-> one] : one \in CheckedIndexInfoMessage }
        \cup { [tag |-> InstrumentInfoMessageCode, body |-> one] : one \in CheckedInstrumentInfoMessage }
        \cup { [tag |-> InstrumentRefMessageCode, body |-> one] : one \in CheckedInstrumentRefMessage }
        \cup { [tag |-> InstrumentStatusUpdateMessageCode, body |-> one] : one \in CheckedInstrumentStatusUpdateMessage }
        \cup { [tag |-> BidPutMessageCode, body |-> one] : one \in CheckedBidPutMessage }
        \cup { [tag |-> AskPutMessageCode, body |-> one] : one \in CheckedAskPutMessage }
        \cup { [tag |-> BidQtyReducedMessageCode, body |-> one] : one \in CheckedBidQtyReducedMessage }
        \cup { [tag |-> AskQtyReducedMessageCode, body |-> one] : one \in CheckedAskQtyReducedMessage }
        \cup { [tag |-> BidDeleteMessageCode, body |-> one] : one \in CheckedBidDeleteMessage }
        \cup { [tag |-> AskDeleteMessageCode, body |-> one] : one \in CheckedAskDeleteMessage }
        \cup { [tag |-> TradeSummaryMessageCode, body |-> one] : one \in CheckedTradeSummaryMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> BlockTradeMessageCode, body |-> one] : one \in CheckedBlockTradeMessage }
        \cup { [tag |-> SnapshotHeaderMessageCode, body |-> one] : one \in CheckedSnapshotHeaderMessage }
        \cup { [tag |-> SnapshotTrailerMessageCode, body |-> one] : one \in CheckedSnapshotTrailerMessage }
        \cup { [tag |-> EndOfCycleMessageCode, body |-> one] : one \in CheckedEndOfCycleMessage }
        \cup { [tag |-> RetransmitRequestMessageCode, body |-> one] : one \in CheckedRetransmitRequestMessage }
        \cup { [tag |-> RetransmitRejectMessageCode, body |-> one] : one \in CheckedRetransmitRejectMessage }

(***************************************************************************)
(* Md Message, framed by Message Length                                    *)
(***************************************************************************)

MdMessage ==
    [ schemaVersion : Sample(2),
      messageFlags  : Sample(2),
      transactTime  : Sample(8),
      payload       : Payload,
      padding       : SampleBytes ]

EncodeMdMessageBody(message) ==
    EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaVersion
        \o message.messageFlags
        \o message.transactTime
        \o EncodePayload(message.payload)
        \o message.padding

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMdMessage(message) ==
    LET body == EncodeMdMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMdMessageBody(bytes) ==
    LET templateId == ReadUIntLE(bytes, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaVersion == ReadBytes(templateId.rest, 2) IN IF ~schemaVersion.ok THEN Fail ELSE
    LET messageFlags == ReadBytes(schemaVersion.rest, 2) IN IF ~messageFlags.ok THEN Fail ELSE
    LET transactTime == ReadBytes(messageFlags.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, transactTime.rest) IN IF ~payload.ok THEN Fail ELSE
    LET padding == Ok(payload.rest, << >>) IN IF ~padding.ok THEN Fail ELSE
    Ok([ schemaVersion |-> schemaVersion.value,
         messageFlags  |-> messageFlags.value,
         transactTime  |-> transactTime.value,
         payload       |-> payload.value,
         padding       |-> padding.value ], padding.rest)

DecodeMdMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMdMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMdMessage ==
    [ schemaVersion |-> [i \in 1 .. 2 |-> 0],
      messageFlags  |-> [i \in 1 .. 2 |-> 0],
      transactTime  |-> [i \in 1 .. 8 |-> 0],
      payload       |-> ZeroPayload,
      padding       |-> << >> ]

(* Md Message at zero, then each field in turn at the values it is checked at *)
CheckedMdMessage ==
    { ZeroMdMessage }
        \cup { [ZeroMdMessage EXCEPT !.schemaVersion = one] : one \in Sample(2) }
        \cup { [ZeroMdMessage EXCEPT !.messageFlags = one] : one \in Sample(2) }
        \cup { [ZeroMdMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdMessage EXCEPT !.payload = one] : one \in CheckedPayload }
        \cup { [ZeroMdMessage EXCEPT !.padding = one] : one \in SampleBytes }

(* A run of Md Message, written one after another *)
RECURSIVE EncodeMdMessageList(_)
EncodeMdMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMdMessage(Head(messages)) \o EncodeMdMessageList(Tail(messages))

(* As many Md Message as the field that counts them says *)
RECURSIVE ReadMdMessageList(_, _)
ReadMdMessageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMdMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMdMessageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Md Message of each kind, for the lists that carry them *)
OneMdMessage ==
    { [ZeroMdMessage EXCEPT !.payload = [tag |-> InstrumentDefinitionMessageCode, body |-> ZeroInstrumentDefinitionMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> IndexDefinitionMessageCode, body |-> ZeroIndexDefinitionMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> IndexInfoMessageCode, body |-> ZeroIndexInfoMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> InstrumentInfoMessageCode, body |-> ZeroInstrumentInfoMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> InstrumentRefMessageCode, body |-> ZeroInstrumentRefMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> InstrumentStatusUpdateMessageCode, body |-> ZeroInstrumentStatusUpdateMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> BidPutMessageCode, body |-> ZeroBidPutMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> AskPutMessageCode, body |-> ZeroAskPutMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> BidQtyReducedMessageCode, body |-> ZeroBidQtyReducedMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> AskQtyReducedMessageCode, body |-> ZeroAskQtyReducedMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> BidDeleteMessageCode, body |-> ZeroBidDeleteMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> AskDeleteMessageCode, body |-> ZeroAskDeleteMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> TradeSummaryMessageCode, body |-> ZeroTradeSummaryMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> BlockTradeMessageCode, body |-> ZeroBlockTradeMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> SnapshotHeaderMessageCode, body |-> ZeroSnapshotHeaderMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> SnapshotTrailerMessageCode, body |-> ZeroSnapshotTrailerMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> EndOfCycleMessageCode, body |-> ZeroEndOfCycleMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> RetransmitRequestMessageCode, body |-> ZeroRetransmitRequestMessage]],
      [ZeroMdMessage EXCEPT !.payload = [tag |-> RetransmitRejectMessageCode, body |-> ZeroRetransmitRejectMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ sendingTime : Sample(8),
      seqNum      : Sample(8),
      channelId   : Sample(4),
      packetType  : Sample(2),
      mdMessage   : SampleLists(OneMdMessage) ]

EncodePacket(message) ==
    message.sendingTime
        \o message.seqNum
        \o message.channelId
        \o message.packetType
        \o EncodeUIntLE(Len(message.mdMessage), 2)
        \o EncodeMdMessageList(message.mdMessage)

DecodePacket(bytes) ==
    LET sendingTime == ReadBytes(bytes, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET seqNum == ReadBytes(sendingTime.rest, 8) IN IF ~seqNum.ok THEN Fail ELSE
    LET channelId == ReadBytes(seqNum.rest, 4) IN IF ~channelId.ok THEN Fail ELSE
    LET packetType == ReadBytes(channelId.rest, 2) IN IF ~packetType.ok THEN Fail ELSE
    LET messageCount == ReadUIntLE(packetType.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET mdMessage == ReadMdMessageList(messageCount.rest, messageCount.value) IN IF ~mdMessage.ok THEN Fail ELSE
    Ok([ sendingTime |-> sendingTime.value,
         seqNum      |-> seqNum.value,
         channelId   |-> channelId.value,
         packetType  |-> packetType.value,
         mdMessage   |-> mdMessage.value ], mdMessage.rest)

ZeroPacket ==
    [ sendingTime |-> [i \in 1 .. 8 |-> 0],
      seqNum      |-> [i \in 1 .. 8 |-> 0],
      channelId   |-> [i \in 1 .. 4 |-> 0],
      packetType  |-> [i \in 1 .. 2 |-> 0],
      mdMessage   |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.seqNum = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.channelId = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.packetType = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.mdMessage = one] : one \in SampleLists(OneMdMessage) }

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

(* Every Large Tick Sizes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLargeTickSizesGroup ==
    \A message \in CheckedLargeTickSizesGroup :
        LET read == DecodeLargeTickSizesGroup(EncodeLargeTickSizesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Large Tick Sizes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLargeTickSizesGroups ==
    \A message \in CheckedLargeTickSizesGroups :
        LET read == DecodeLargeTickSizesGroups(EncodeLargeTickSizesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup ==
    \A message \in CheckedLegsGroup :
        LET read == DecodeLegsGroup(EncodeLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups ==
    \A message \in CheckedLegsGroups :
        LET read == DecodeLegsGroups(EncodeLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDefinitionMessage ==
    \A message \in CheckedInstrumentDefinitionMessage :
        LET read == DecodeInstrumentDefinitionMessage(EncodeInstrumentDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Index Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndexDefinitionMessage ==
    \A message \in CheckedIndexDefinitionMessage :
        LET read == DecodeIndexDefinitionMessage(EncodeIndexDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Index Info Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndexInfoMessage ==
    \A message \in CheckedIndexInfoMessage :
        LET read == DecodeIndexInfoMessage(EncodeIndexInfoMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Info Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentInfoMessage ==
    \A message \in CheckedInstrumentInfoMessage :
        LET read == DecodeInstrumentInfoMessage(EncodeInstrumentInfoMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Ref Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentRefMessage ==
    \A message \in CheckedInstrumentRefMessage :
        LET read == DecodeInstrumentRefMessage(EncodeInstrumentRefMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Status Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentStatusUpdateMessage ==
    \A message \in CheckedInstrumentStatusUpdateMessage :
        LET read == DecodeInstrumentStatusUpdateMessage(EncodeInstrumentStatusUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Put Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBidPutMessage ==
    \A message \in CheckedBidPutMessage :
        LET read == DecodeBidPutMessage(EncodeBidPutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Put Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAskPutMessage ==
    \A message \in CheckedAskPutMessage :
        LET read == DecodeAskPutMessage(EncodeAskPutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Qty Reduced Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQtyReducedMessage ==
    \A message \in CheckedBidQtyReducedMessage :
        LET read == DecodeBidQtyReducedMessage(EncodeBidQtyReducedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Qty Reduced Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQtyReducedMessage ==
    \A message \in CheckedAskQtyReducedMessage :
        LET read == DecodeAskQtyReducedMessage(EncodeAskQtyReducedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBidDeleteMessage ==
    \A message \in CheckedBidDeleteMessage :
        LET read == DecodeBidDeleteMessage(EncodeBidDeleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAskDeleteMessage ==
    \A message \in CheckedAskDeleteMessage :
        LET read == DecodeAskDeleteMessage(EncodeAskDeleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeSummaryMessage ==
    \A message \in CheckedTradeSummaryMessage :
        LET read == DecodeTradeSummaryMessage(EncodeTradeSummaryMessage(message))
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

(* Every Block Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockTradeMessageTail2 ==
    \A message \in CheckedBlockTradeMessageTail2 :
        LET read == DecodeBlockTradeMessageTail2(EncodeBlockTradeMessageTail2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockTradeMessageTail ==
    \A message \in CheckedBlockTradeMessageTail :
        LET read == DecodeBlockTradeMessageTail(EncodeBlockTradeMessageTail(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockTradeMessage ==
    \A message \in CheckedBlockTradeMessage :
        LET read == DecodeBlockTradeMessage(EncodeBlockTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Header Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotHeaderMessage ==
    \A message \in CheckedSnapshotHeaderMessage :
        LET read == DecodeSnapshotHeaderMessage(EncodeSnapshotHeaderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Trailer Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotTrailerMessage ==
    \A message \in CheckedSnapshotTrailerMessage :
        LET read == DecodeSnapshotTrailerMessage(EncodeSnapshotTrailerMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Cycle Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfCycleMessage ==
    \A message \in CheckedEndOfCycleMessage :
        LET read == DecodeEndOfCycleMessage(EncodeEndOfCycleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitRequestMessage ==
    \A message \in CheckedRetransmitRequestMessage :
        LET read == DecodeRetransmitRequestMessage(EncodeRetransmitRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retransmit Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetransmitRejectMessage ==
    \A message \in CheckedRetransmitRejectMessage :
        LET read == DecodeRetransmitRejectMessage(EncodeRetransmitRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMdMessage ==
    \A message \in CheckedMdMessage :
        LET read == DecodeMdMessage(EncodeMdMessage(message))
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

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMdMessage ==
    \A message \in CheckedMdMessage :
        LET bytes == EncodeMdMessage(message)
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

(* Large Tick Sizes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLargeTickSizesGroup ==
    << [ value |-> [ largeTickSize  |-> Placed(1, 8),
                     thresholdPrice |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Large Tick Sizes Group writes every byte where the model places it, and reads it from there *)
LayoutLargeTickSizesGroup ==
    \A at \in DOMAIN LaidLargeTickSizesGroup :
        LET laid == LaidLargeTickSizesGroup[at]
            read == DecodeLargeTickSizesGroup(laid.sent)
        IN  /\ EncodeLargeTickSizesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Large Tick Sizes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLargeTickSizesGroups ==
    << [ value |-> [ blockLength         |-> Placed(1, 2),
                     largeTickSizesGroup |-> <<LaidLargeTickSizesGroup[1].value, LaidLargeTickSizesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidLargeTickSizesGroup[1].sent \o LaidLargeTickSizesGroup[1].sent ] >>

(* Large Tick Sizes Groups writes every byte where the model places it, and reads it from there *)
LayoutLargeTickSizesGroups ==
    \A at \in DOMAIN LaidLargeTickSizesGroups :
        LET laid == LaidLargeTickSizesGroups[at]
            read == DecodeLargeTickSizesGroups(laid.sent)
        IN  /\ EncodeLargeTickSizesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup ==
    << [ value |-> [ legInstrumentId |-> Placed(1, 8),
                     ratio           |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup ==
    \A at \in DOMAIN LaidLegsGroup :
        LET laid == LaidLegsGroup[at]
            read == DecodeLegsGroup(laid.sent)
        IN  /\ EncodeLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup[1].value, LaidLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidLegsGroup[1].sent \o LaidLegsGroup[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups ==
    \A at \in DOMAIN LaidLegsGroups :
        LET laid == LaidLegsGroups[at]
            read == DecodeLegsGroups(laid.sent)
        IN  /\ EncodeLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDefinitionMessage ==
    LET first ==
            [ instrumentId         |-> Placed(1, 8),
              name                 |-> Placed(9, 128),
              indexId              |-> Placed(137, 8),
              underlying           |-> Placed(145, 64),
              quantityAsset        |-> Placed(209, 8),
              priceAsset           |-> Placed(217, 8),
              expiryTime           |-> Placed(225, 8),
              strikePrice          |-> Placed(233, 8),
              minOrderQuantity     |-> Placed(241, 8),
              tickSize             |-> Placed(249, 8),
              quantityExponent     |-> Placed(257, 1),
              type                 |-> Placed(258, 1),
              flags                |-> Placed(259, 1),
              status               |-> Placed(260, 1),
              largeTickSizesGroups |-> LaidLargeTickSizesGroups[1].value,
              legsGroups           |-> LaidLegsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 260) \o LaidLargeTickSizesGroups[1].sent \o LaidLegsGroups[1].sent ],
       [ value |-> [first EXCEPT !.instrumentId = Paged(1, 8), !.name = Paged(9, 128), !.indexId = Paged(137, 8), !.underlying = Paged(145, 64), !.quantityAsset = Paged(209, 8), !.priceAsset = Paged(217, 8), !.expiryTime = Paged(225, 8), !.strikePrice = Paged(233, 8), !.minOrderQuantity = Paged(241, 8), !.tickSize = Paged(249, 8), !.quantityExponent = Paged(257, 1), !.type = Paged(258, 1), !.flags = Paged(259, 1), !.status = Paged(260, 1)],
         sent  |-> Paged(1, 260) \o LaidLargeTickSizesGroups[1].sent \o LaidLegsGroups[1].sent ] >>

(* Instrument Definition Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDefinitionMessage ==
    \A at \in DOMAIN LaidInstrumentDefinitionMessage :
        LET laid == LaidInstrumentDefinitionMessage[at]
            read == DecodeInstrumentDefinitionMessage(laid.sent)
        IN  /\ EncodeInstrumentDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Index Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndexDefinitionMessage ==
    << [ value |-> [ indexId |-> Placed(1, 8),
                     name    |-> Placed(9, 128) ],
         sent  |-> Placed(1, 136) ] >>

(* Index Definition Message writes every byte where the model places it, and reads it from there *)
LayoutIndexDefinitionMessage ==
    \A at \in DOMAIN LaidIndexDefinitionMessage :
        LET laid == LaidIndexDefinitionMessage[at]
            read == DecodeIndexDefinitionMessage(laid.sent)
        IN  /\ EncodeIndexDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Index Info Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndexInfoMessage ==
    << [ value |-> [ indexId    |-> Placed(1, 8),
                     indexPrice |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Index Info Message writes every byte where the model places it, and reads it from there *)
LayoutIndexInfoMessage ==
    \A at \in DOMAIN LaidIndexInfoMessage :
        LET laid == LaidIndexInfoMessage[at]
            read == DecodeIndexInfoMessage(laid.sent)
        IN  /\ EncodeIndexInfoMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Info Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentInfoMessage ==
    << [ value |-> [ instrumentId |-> Placed(1, 8),
                     minSellPrice |-> Placed(9, 8),
                     maxBuyPrice  |-> Placed(17, 8),
                     markPrice    |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Instrument Info Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentInfoMessage ==
    \A at \in DOMAIN LaidInstrumentInfoMessage :
        LET laid == LaidInstrumentInfoMessage[at]
            read == DecodeInstrumentInfoMessage(laid.sent)
        IN  /\ EncodeInstrumentInfoMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Ref Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentRefMessage ==
    << [ value |-> [ instrumentId           |-> Placed(1, 8),
                     currentFunding         |-> Placed(9, 8),
                     funding8h              |-> Placed(17, 8),
                     estimatedDeliveryPrice |-> Placed(25, 8),
                     deliveryPrice          |-> Placed(33, 8),
                     settlementPrice        |-> Placed(41, 8),
                     openInterest           |-> Placed(49, 8) ],
         sent  |-> Placed(1, 56) ] >>

(* Instrument Ref Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentRefMessage ==
    \A at \in DOMAIN LaidInstrumentRefMessage :
        LET laid == LaidInstrumentRefMessage[at]
            read == DecodeInstrumentRefMessage(laid.sent)
        IN  /\ EncodeInstrumentRefMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Status Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentStatusUpdateMessage ==
    << [ value |-> [ instrumentId  |-> Placed(1, 8),
                     tradingStatus |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Instrument Status Update Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentStatusUpdateMessage ==
    \A at \in DOMAIN LaidInstrumentStatusUpdateMessage :
        LET laid == LaidInstrumentStatusUpdateMessage[at]
            read == DecodeInstrumentStatusUpdateMessage(laid.sent)
        IN  /\ EncodeInstrumentStatusUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Put Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBidPutMessage ==
    << [ value |-> [ orderId          |-> Placed(1, 8),
                     instrumentId     |-> Placed(9, 8),
                     quantityMantissa |-> Placed(17, 8),
                     price            |-> Placed(25, 8),
                     sortOrderId      |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Bid Put Message writes every byte where the model places it, and reads it from there *)
LayoutBidPutMessage ==
    \A at \in DOMAIN LaidBidPutMessage :
        LET laid == LaidBidPutMessage[at]
            read == DecodeBidPutMessage(laid.sent)
        IN  /\ EncodeBidPutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Put Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAskPutMessage ==
    << [ value |-> [ orderId          |-> Placed(1, 8),
                     instrumentId     |-> Placed(9, 8),
                     quantityMantissa |-> Placed(17, 8),
                     price            |-> Placed(25, 8),
                     sortOrderId      |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Ask Put Message writes every byte where the model places it, and reads it from there *)
LayoutAskPutMessage ==
    \A at \in DOMAIN LaidAskPutMessage :
        LET laid == LaidAskPutMessage[at]
            read == DecodeAskPutMessage(laid.sent)
        IN  /\ EncodeAskPutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Qty Reduced Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQtyReducedMessage ==
    << [ value |-> [ orderId          |-> Placed(1, 8),
                     instrumentId     |-> Placed(9, 8),
                     quantityMantissa |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Bid Qty Reduced Message writes every byte where the model places it, and reads it from there *)
LayoutBidQtyReducedMessage ==
    \A at \in DOMAIN LaidBidQtyReducedMessage :
        LET laid == LaidBidQtyReducedMessage[at]
            read == DecodeBidQtyReducedMessage(laid.sent)
        IN  /\ EncodeBidQtyReducedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Qty Reduced Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQtyReducedMessage ==
    << [ value |-> [ orderId          |-> Placed(1, 8),
                     instrumentId     |-> Placed(9, 8),
                     quantityMantissa |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Ask Qty Reduced Message writes every byte where the model places it, and reads it from there *)
LayoutAskQtyReducedMessage ==
    \A at \in DOMAIN LaidAskQtyReducedMessage :
        LET laid == LaidAskQtyReducedMessage[at]
            read == DecodeAskQtyReducedMessage(laid.sent)
        IN  /\ EncodeAskQtyReducedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBidDeleteMessage ==
    << [ value |-> [ orderId      |-> Placed(1, 8),
                     instrumentId |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Bid Delete Message writes every byte where the model places it, and reads it from there *)
LayoutBidDeleteMessage ==
    \A at \in DOMAIN LaidBidDeleteMessage :
        LET laid == LaidBidDeleteMessage[at]
            read == DecodeBidDeleteMessage(laid.sent)
        IN  /\ EncodeBidDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAskDeleteMessage ==
    << [ value |-> [ orderId      |-> Placed(1, 8),
                     instrumentId |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Ask Delete Message writes every byte where the model places it, and reads it from there *)
LayoutAskDeleteMessage ==
    \A at \in DOMAIN LaidAskDeleteMessage :
        LET laid == LaidAskDeleteMessage[at]
            read == DecodeAskDeleteMessage(laid.sent)
        IN  /\ EncodeAskDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeSummaryMessage ==
    << [ value |-> [ instrumentId        |-> Placed(1, 8),
                     takerOrderId        |-> Placed(9, 8),
                     totalFilledMantissa |-> Placed(17, 8),
                     deepestPrice        |-> Placed(25, 8),
                     markPrice           |-> Placed(33, 8),
                     indexPrice          |-> Placed(41, 8),
                     tradeCount          |-> Placed(49, 4),
                     takerFlags          |-> Placed(53, 4) ],
         sent  |-> Placed(1, 56) ] >>

(* Trade Summary Message writes every byte where the model places it, and reads it from there *)
LayoutTradeSummaryMessage ==
    \A at \in DOMAIN LaidTradeSummaryMessage :
        LET laid == LaidTradeSummaryMessage[at]
            read == DecodeTradeSummaryMessage(laid.sent)
        IN  /\ EncodeTradeSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ matchId         |-> Placed(1, 8),
                     instrumentId    |-> Placed(9, 8),
                     makerOrderId    |-> Placed(17, 8),
                     fillQtyMantissa |-> Placed(25, 8),
                     fillPrice       |-> Placed(33, 8),
                     makerFlags      |-> Placed(41, 4) ],
         sent  |-> Placed(1, 44) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockTradeMessageTail2 ==
    << [ value |-> [ executionTimestamp |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Block Trade Message writes every byte where the model places it, and reads it from there *)
LayoutBlockTradeMessageTail2 ==
    \A at \in DOMAIN LaidBlockTradeMessageTail2 :
        LET laid == LaidBlockTradeMessageTail2[at]
            read == DecodeBlockTradeMessageTail2(laid.sent)
        IN  /\ EncodeBlockTradeMessageTail2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockTradeMessageTail ==
    LET first ==
            [ padding2              |-> Placed(1, 2),
              blockTradeMessageTail |-> [there |-> TRUE, value |-> LaidBlockTradeMessageTail2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o LaidBlockTradeMessageTail2[1].sent ],
       [ value |-> [first EXCEPT !.blockTradeMessageTail = WithoutBlockTradeMessageTail2],
         sent  |-> Placed(1, 2) ] >>

(* Block Trade Message writes every byte where the model places it, and reads it from there *)
LayoutBlockTradeMessageTail ==
    \A at \in DOMAIN LaidBlockTradeMessageTail :
        LET laid == LaidBlockTradeMessageTail[at]
            read == DecodeBlockTradeMessageTail(laid.sent)
        IN  /\ EncodeBlockTradeMessageTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockTradeMessage ==
    LET first ==
            [ matchId               |-> Placed(1, 8),
              instrumentId          |-> Placed(9, 8),
              blockTradeId          |-> Placed(17, 8),
              blockRfqId            |-> Placed(25, 8),
              fillQtyMantissa       |-> Placed(33, 8),
              fillPrice             |-> Placed(41, 8),
              markPrice             |-> Placed(49, 8),
              indexPrice            |-> Placed(57, 8),
              impliedVolatility     |-> Placed(65, 8),
              takerFlags            |-> Placed(73, 4),
              numberOfLegs          |-> Placed(77, 2),
              blockTradeMessageTail |-> [there |-> TRUE, value |-> LaidBlockTradeMessageTail[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 78) \o LaidBlockTradeMessageTail[1].sent ],
       [ value |-> [first EXCEPT !.blockTradeMessageTail = WithoutBlockTradeMessageTail],
         sent  |-> Placed(1, 78) ] >>

(* Block Trade Message writes every byte where the model places it, and reads it from there *)
LayoutBlockTradeMessage ==
    \A at \in DOMAIN LaidBlockTradeMessage :
        LET laid == LaidBlockTradeMessage[at]
            read == DecodeBlockTradeMessage(laid.sent)
        IN  /\ EncodeBlockTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Header Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotHeaderMessage ==
    << [ value |-> [ instrumentId         |-> Placed(1, 8),
                     incrementalTimestamp |-> Placed(9, 8),
                     incrementalSeqNum    |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Snapshot Header Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotHeaderMessage ==
    \A at \in DOMAIN LaidSnapshotHeaderMessage :
        LET laid == LaidSnapshotHeaderMessage[at]
            read == DecodeSnapshotHeaderMessage(laid.sent)
        IN  /\ EncodeSnapshotHeaderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Trailer Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotTrailerMessage ==
    << [ value |-> [ instrumentId    |-> Placed(1, 8),
                     timestamp       |-> Placed(9, 8),
                     incrementSeqNum |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Snapshot Trailer Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotTrailerMessage ==
    \A at \in DOMAIN LaidSnapshotTrailerMessage :
        LET laid == LaidSnapshotTrailerMessage[at]
            read == DecodeSnapshotTrailerMessage(laid.sent)
        IN  /\ EncodeSnapshotTrailerMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Cycle Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfCycleMessage ==
    << [ value |-> [ activeInstrumentCount |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* End Of Cycle Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfCycleMessage ==
    \A at \in DOMAIN LaidEndOfCycleMessage :
        LET laid == LaidEndOfCycleMessage[at]
            read == DecodeEndOfCycleMessage(laid.sent)
        IN  /\ EncodeEndOfCycleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitRequestMessage ==
    << [ value |-> [ beginSeqNum       |-> Placed(1, 8),
                     messageCountShort |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Retransmit Request Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmitRequestMessage ==
    \A at \in DOMAIN LaidRetransmitRequestMessage :
        LET laid == LaidRetransmitRequestMessage[at]
            read == DecodeRetransmitRequestMessage(laid.sent)
        IN  /\ EncodeRetransmitRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retransmit Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetransmitRejectMessage ==
    << [ value |-> [ retryDelayNanos |-> Placed(1, 8),
                     details         |-> Placed(9, 40),
                     reason          |-> Placed(49, 1) ],
         sent  |-> Placed(1, 49) ] >>

(* Retransmit Reject Message writes every byte where the model places it, and reads it from there *)
LayoutRetransmitRejectMessage ==
    \A at \in DOMAIN LaidRetransmitRejectMessage :
        LET laid == LaidRetransmitRejectMessage[at]
            read == DecodeRetransmitRejectMessage(laid.sent)
        IN  /\ EncodeRetransmitRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMdMessage ==
    LET first ==
            [ schemaVersion |-> Placed(5, 2),
              messageFlags  |-> Placed(7, 2),
              transactTime  |-> Placed(9, 8),
              payload       |-> [tag |-> InstrumentDefinitionMessageCode, body |-> LaidInstrumentDefinitionMessage[1].value],
              padding       |-> Placed(335, 3) ]
    IN
    << [ value |-> first,
         sent  |-> <<81, 1, 10, 0>> \o Placed(5, 12) \o LaidInstrumentDefinitionMessage[1].sent \o Placed(335, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IndexDefinitionMessageCode, body |-> LaidIndexDefinitionMessage[1].value], !.padding = Placed(153, 3)],
         sent  |-> <<155, 0, 11, 0>> \o Placed(5, 12) \o LaidIndexDefinitionMessage[1].sent \o Placed(153, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IndexInfoMessageCode, body |-> LaidIndexInfoMessage[1].value], !.padding = Placed(33, 3)],
         sent  |-> <<35, 0, 12, 0>> \o Placed(5, 12) \o LaidIndexInfoMessage[1].sent \o Placed(33, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> InstrumentInfoMessageCode, body |-> LaidInstrumentInfoMessage[1].value], !.padding = Placed(49, 3)],
         sent  |-> <<51, 0, 14, 0>> \o Placed(5, 12) \o LaidInstrumentInfoMessage[1].sent \o Placed(49, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> InstrumentRefMessageCode, body |-> LaidInstrumentRefMessage[1].value], !.padding = Placed(73, 3)],
         sent  |-> <<75, 0, 15, 0>> \o Placed(5, 12) \o LaidInstrumentRefMessage[1].sent \o Placed(73, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> InstrumentStatusUpdateMessageCode, body |-> LaidInstrumentStatusUpdateMessage[1].value], !.padding = Placed(26, 3)],
         sent  |-> <<28, 0, 16, 0>> \o Placed(5, 12) \o LaidInstrumentStatusUpdateMessage[1].sent \o Placed(26, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BidPutMessageCode, body |-> LaidBidPutMessage[1].value], !.padding = Placed(57, 3)],
         sent  |-> <<59, 0, 20, 0>> \o Placed(5, 12) \o LaidBidPutMessage[1].sent \o Placed(57, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AskPutMessageCode, body |-> LaidAskPutMessage[1].value], !.padding = Placed(57, 3)],
         sent  |-> <<59, 0, 21, 0>> \o Placed(5, 12) \o LaidAskPutMessage[1].sent \o Placed(57, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BidQtyReducedMessageCode, body |-> LaidBidQtyReducedMessage[1].value], !.padding = Placed(41, 3)],
         sent  |-> <<43, 0, 22, 0>> \o Placed(5, 12) \o LaidBidQtyReducedMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AskQtyReducedMessageCode, body |-> LaidAskQtyReducedMessage[1].value], !.padding = Placed(41, 3)],
         sent  |-> <<43, 0, 23, 0>> \o Placed(5, 12) \o LaidAskQtyReducedMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BidDeleteMessageCode, body |-> LaidBidDeleteMessage[1].value], !.padding = Placed(33, 3)],
         sent  |-> <<35, 0, 24, 0>> \o Placed(5, 12) \o LaidBidDeleteMessage[1].sent \o Placed(33, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AskDeleteMessageCode, body |-> LaidAskDeleteMessage[1].value], !.padding = Placed(33, 3)],
         sent  |-> <<35, 0, 25, 0>> \o Placed(5, 12) \o LaidAskDeleteMessage[1].sent \o Placed(33, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeSummaryMessageCode, body |-> LaidTradeSummaryMessage[1].value], !.padding = Placed(73, 3)],
         sent  |-> <<75, 0, 30, 0>> \o Placed(5, 12) \o LaidTradeSummaryMessage[1].sent \o Placed(73, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value], !.padding = Placed(61, 3)],
         sent  |-> <<63, 0, 31, 0>> \o Placed(5, 12) \o LaidTradeMessage[1].sent \o Placed(61, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BlockTradeMessageCode, body |-> LaidBlockTradeMessage[1].value], !.padding = Placed(105, 3)],
         sent  |-> <<107, 0, 33, 0>> \o Placed(5, 12) \o LaidBlockTradeMessage[1].sent \o Placed(105, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotHeaderMessageCode, body |-> LaidSnapshotHeaderMessage[1].value], !.padding = Placed(41, 3)],
         sent  |-> <<43, 0, 100, 0>> \o Placed(5, 12) \o LaidSnapshotHeaderMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SnapshotTrailerMessageCode, body |-> LaidSnapshotTrailerMessage[1].value], !.padding = Placed(41, 3)],
         sent  |-> <<43, 0, 101, 0>> \o Placed(5, 12) \o LaidSnapshotTrailerMessage[1].sent \o Placed(41, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> EndOfCycleMessageCode, body |-> LaidEndOfCycleMessage[1].value], !.padding = Placed(21, 3)],
         sent  |-> <<23, 0, 119, 0>> \o Placed(5, 12) \o LaidEndOfCycleMessage[1].sent \o Placed(21, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RetransmitRequestMessageCode, body |-> LaidRetransmitRequestMessage[1].value], !.padding = Placed(26, 3)],
         sent  |-> <<28, 0, 200, 0>> \o Placed(5, 12) \o LaidRetransmitRequestMessage[1].sent \o Placed(26, 3) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RetransmitRejectMessageCode, body |-> LaidRetransmitRejectMessage[1].value], !.padding = Placed(66, 3)],
         sent  |-> <<68, 0, 202, 0>> \o Placed(5, 12) \o LaidRetransmitRejectMessage[1].sent \o Placed(66, 3) ],
       [ value |-> [first EXCEPT !.schemaVersion = Paged(5, 2), !.messageFlags = Paged(7, 2), !.transactTime = Paged(9, 8), !.padding = Paged(335, 3)],
         sent  |-> <<81, 1, 10, 0>> \o Paged(5, 12) \o LaidInstrumentDefinitionMessage[1].sent \o Paged(335, 3) ] >>

(* Md Message writes every byte where the model places it, and reads it from there *)
LayoutMdMessage ==
    \A at \in DOMAIN LaidMdMessage :
        LET laid == LaidMdMessage[at]
            read == DecodeMdMessage(laid.sent)
        IN  /\ EncodeMdMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ sendingTime |-> Placed(1, 8),
                     seqNum      |-> Placed(9, 8),
                     channelId   |-> Placed(17, 4),
                     packetType  |-> Placed(21, 2),
                     mdMessage   |-> <<LaidMdMessage[1].value, LaidMdMessage[2].value>> ],
         sent  |-> Placed(1, 22) \o <<2, 0>> \o LaidMdMessage[1].sent \o LaidMdMessage[2].sent ] >>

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

-------------------- MODULE BinanceSpot_MarketData_v1_0 --------------------
(***************************************************************************)
(* Binance Market Data v1.0                                                *)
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
(* Trades Group: 25 bytes                                                  *)
(***************************************************************************)

TradesGroup ==
    [ id           : Sample(8),
      price        : Sample(8),
      qty          : Sample(8),
      isBuyerMaker : Sample(1) ]

EncodeTradesGroup(message) ==
    message.id
        \o message.price
        \o message.qty
        \o message.isBuyerMaker

DecodeTradesGroup(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET price == ReadBytes(id.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET qty == ReadBytes(price.rest, 8) IN IF ~qty.ok THEN Fail ELSE
    LET isBuyerMaker == ReadBytes(qty.rest, 1) IN IF ~isBuyerMaker.ok THEN Fail ELSE
    Ok([ id           |-> id.value,
         price        |-> price.value,
         qty          |-> qty.value,
         isBuyerMaker |-> isBuyerMaker.value ], isBuyerMaker.rest)

ZeroTradesGroup ==
    [ id           |-> [i \in 1 .. 8 |-> 0],
      price        |-> [i \in 1 .. 8 |-> 0],
      qty          |-> [i \in 1 .. 8 |-> 0],
      isBuyerMaker |-> [i \in 1 .. 1 |-> 0] ]

(* Trades Group at zero, then each field in turn at the values it is checked at *)
CheckedTradesGroup ==
    { ZeroTradesGroup }
        \cup { [ZeroTradesGroup EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroTradesGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradesGroup EXCEPT !.qty = one] : one \in Sample(8) }
        \cup { [ZeroTradesGroup EXCEPT !.isBuyerMaker = one] : one \in Sample(1) }

(* A run of Trades Group, written one after another *)
RECURSIVE EncodeTradesGroupList(_)
EncodeTradesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradesGroup(Head(messages)) \o EncodeTradesGroupList(Tail(messages))

(* As many Trades Group as the field that counts them says *)
RECURSIVE ReadTradesGroupList(_, _)
ReadTradesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trades Group of each kind, for the lists that carry them *)
OneTradesGroup == { ZeroTradesGroup }

(***************************************************************************)
(* Trades Groups                                                           *)
(***************************************************************************)

TradesGroups ==
    [ blockLength : Sample(2),
      tradesGroup : SampleLists(OneTradesGroup) ]

EncodeTradesGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.tradesGroup), 4)
        \o EncodeTradesGroupList(message.tradesGroup)

DecodeTradesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint32 == ReadUIntLE(blockLength.rest, 4) IN IF ~numInGroupUint32.ok THEN Fail ELSE
    LET tradesGroup == ReadTradesGroupList(numInGroupUint32.rest, numInGroupUint32.value) IN IF ~tradesGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         tradesGroup |-> tradesGroup.value ], tradesGroup.rest)

ZeroTradesGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      tradesGroup |-> << >> ]

(* Trades Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradesGroups ==
    { ZeroTradesGroups }
        \cup { [ZeroTradesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradesGroups EXCEPT !.tradesGroup = one] : one \in SampleLists(OneTradesGroup) }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol ==
    [ symbolData : SampleBytes ]

EncodeSymbol(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol ==
    { ZeroSymbol }
        \cup { [ZeroSymbol EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Trades Stream Event Message                                             *)
(***************************************************************************)

TradesStreamEventMessage ==
    [ eventTime     : Sample(8),
      transactTime  : Sample(8),
      priceExponent : Sample(1),
      qtyExponent   : Sample(1),
      tradesGroups  : TradesGroups,
      symbol        : Symbol ]

EncodeTradesStreamEventMessage(message) ==
    message.eventTime
        \o message.transactTime
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeTradesGroups(message.tradesGroups)
        \o EncodeSymbol(message.symbol)

DecodeTradesStreamEventMessage(bytes) ==
    LET eventTime == ReadBytes(bytes, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET transactTime == ReadBytes(eventTime.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(transactTime.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET tradesGroups == DecodeTradesGroups(qtyExponent.rest) IN IF ~tradesGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol(tradesGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ eventTime     |-> eventTime.value,
         transactTime  |-> transactTime.value,
         priceExponent |-> priceExponent.value,
         qtyExponent   |-> qtyExponent.value,
         tradesGroups  |-> tradesGroups.value,
         symbol        |-> symbol.value ], symbol.rest)

ZeroTradesStreamEventMessage ==
    [ eventTime     |-> [i \in 1 .. 8 |-> 0],
      transactTime  |-> [i \in 1 .. 8 |-> 0],
      priceExponent |-> [i \in 1 .. 1 |-> 0],
      qtyExponent   |-> [i \in 1 .. 1 |-> 0],
      tradesGroups  |-> ZeroTradesGroups,
      symbol        |-> ZeroSymbol ]

(* Trades Stream Event Message at zero, then each field in turn at the values it is checked at *)
CheckedTradesStreamEventMessage ==
    { ZeroTradesStreamEventMessage }
        \cup { [ZeroTradesStreamEventMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroTradesStreamEventMessage EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroTradesStreamEventMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroTradesStreamEventMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroTradesStreamEventMessage EXCEPT !.tradesGroups = one] : one \in CheckedTradesGroups }
        \cup { [ZeroTradesStreamEventMessage EXCEPT !.symbol = one] : one \in CheckedSymbol }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol2 ==
    [ symbolData : SampleBytes ]

EncodeSymbol2(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol2(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol2 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol2 ==
    { ZeroSymbol2 }
        \cup { [ZeroSymbol2 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Best Bid Ask Stream Event Message                                       *)
(***************************************************************************)

BestBidAskStreamEventMessage ==
    [ eventTime     : Sample(8),
      bookUpdateId  : Sample(8),
      priceExponent : Sample(1),
      qtyExponent   : Sample(1),
      bidPrice      : Sample(8),
      bidQty        : Sample(8),
      askPrice      : Sample(8),
      askQty        : Sample(8),
      symbol        : Symbol2 ]

EncodeBestBidAskStreamEventMessage(message) ==
    message.eventTime
        \o message.bookUpdateId
        \o message.priceExponent
        \o message.qtyExponent
        \o message.bidPrice
        \o message.bidQty
        \o message.askPrice
        \o message.askQty
        \o EncodeSymbol2(message.symbol)

DecodeBestBidAskStreamEventMessage(bytes) ==
    LET eventTime == ReadBytes(bytes, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET bookUpdateId == ReadBytes(eventTime.rest, 8) IN IF ~bookUpdateId.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(bookUpdateId.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(qtyExponent.rest, 8) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidQty == ReadBytes(bidPrice.rest, 8) IN IF ~bidQty.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidQty.rest, 8) IN IF ~askPrice.ok THEN Fail ELSE
    LET askQty == ReadBytes(askPrice.rest, 8) IN IF ~askQty.ok THEN Fail ELSE
    LET symbol == DecodeSymbol2(askQty.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ eventTime     |-> eventTime.value,
         bookUpdateId  |-> bookUpdateId.value,
         priceExponent |-> priceExponent.value,
         qtyExponent   |-> qtyExponent.value,
         bidPrice      |-> bidPrice.value,
         bidQty        |-> bidQty.value,
         askPrice      |-> askPrice.value,
         askQty        |-> askQty.value,
         symbol        |-> symbol.value ], symbol.rest)

ZeroBestBidAskStreamEventMessage ==
    [ eventTime     |-> [i \in 1 .. 8 |-> 0],
      bookUpdateId  |-> [i \in 1 .. 8 |-> 0],
      priceExponent |-> [i \in 1 .. 1 |-> 0],
      qtyExponent   |-> [i \in 1 .. 1 |-> 0],
      bidPrice      |-> [i \in 1 .. 8 |-> 0],
      bidQty        |-> [i \in 1 .. 8 |-> 0],
      askPrice      |-> [i \in 1 .. 8 |-> 0],
      askQty        |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> ZeroSymbol2 ]

(* Best Bid Ask Stream Event Message at zero, then each field in turn at the values it is checked at *)
CheckedBestBidAskStreamEventMessage ==
    { ZeroBestBidAskStreamEventMessage }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.bookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.bidPrice = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.bidQty = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.askPrice = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.askQty = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAskStreamEventMessage EXCEPT !.symbol = one] : one \in CheckedSymbol2 }

(***************************************************************************)
(* Bids Group: 16 bytes                                                    *)
(***************************************************************************)

BidsGroup ==
    [ price : Sample(8),
      qty   : Sample(8) ]

EncodeBidsGroup(message) ==
    message.price
        \o message.qty

DecodeBidsGroup(bytes) ==
    LET price == ReadBytes(bytes, 8) IN IF ~price.ok THEN Fail ELSE
    LET qty == ReadBytes(price.rest, 8) IN IF ~qty.ok THEN Fail ELSE
    Ok([ price |-> price.value,
         qty   |-> qty.value ], qty.rest)

ZeroBidsGroup ==
    [ price |-> [i \in 1 .. 8 |-> 0],
      qty   |-> [i \in 1 .. 8 |-> 0] ]

(* Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroup ==
    { ZeroBidsGroup }
        \cup { [ZeroBidsGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup EXCEPT !.qty = one] : one \in Sample(8) }

(* A run of Bids Group, written one after another *)
RECURSIVE EncodeBidsGroupList(_)
EncodeBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidsGroup(Head(messages)) \o EncodeBidsGroupList(Tail(messages))

(* As many Bids Group as the field that counts them says *)
RECURSIVE ReadBidsGroupList(_, _)
ReadBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bids Group of each kind, for the lists that carry them *)
OneBidsGroup == { ZeroBidsGroup }

(***************************************************************************)
(* Bids Groups                                                             *)
(***************************************************************************)

BidsGroups ==
    [ blockLength : Sample(2),
      bidsGroup   : SampleLists(OneBidsGroup) ]

EncodeBidsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.bidsGroup), 2)
        \o EncodeBidsGroupList(message.bidsGroup)

DecodeBidsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET bidsGroup == ReadBidsGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~bidsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         bidsGroup   |-> bidsGroup.value ], bidsGroup.rest)

ZeroBidsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      bidsGroup   |-> << >> ]

(* Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroups ==
    { ZeroBidsGroups }
        \cup { [ZeroBidsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBidsGroups EXCEPT !.bidsGroup = one] : one \in SampleLists(OneBidsGroup) }

(***************************************************************************)
(* Asks Group: 16 bytes                                                    *)
(***************************************************************************)

AsksGroup ==
    [ price : Sample(8),
      qty   : Sample(8) ]

EncodeAsksGroup(message) ==
    message.price
        \o message.qty

DecodeAsksGroup(bytes) ==
    LET price == ReadBytes(bytes, 8) IN IF ~price.ok THEN Fail ELSE
    LET qty == ReadBytes(price.rest, 8) IN IF ~qty.ok THEN Fail ELSE
    Ok([ price |-> price.value,
         qty   |-> qty.value ], qty.rest)

ZeroAsksGroup ==
    [ price |-> [i \in 1 .. 8 |-> 0],
      qty   |-> [i \in 1 .. 8 |-> 0] ]

(* Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroup ==
    { ZeroAsksGroup }
        \cup { [ZeroAsksGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup EXCEPT !.qty = one] : one \in Sample(8) }

(* A run of Asks Group, written one after another *)
RECURSIVE EncodeAsksGroupList(_)
EncodeAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAsksGroup(Head(messages)) \o EncodeAsksGroupList(Tail(messages))

(* As many Asks Group as the field that counts them says *)
RECURSIVE ReadAsksGroupList(_, _)
ReadAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Asks Group of each kind, for the lists that carry them *)
OneAsksGroup == { ZeroAsksGroup }

(***************************************************************************)
(* Asks Groups                                                             *)
(***************************************************************************)

AsksGroups ==
    [ blockLength : Sample(2),
      asksGroup   : SampleLists(OneAsksGroup) ]

EncodeAsksGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.asksGroup), 2)
        \o EncodeAsksGroupList(message.asksGroup)

DecodeAsksGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET asksGroup == ReadAsksGroupList(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~asksGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         asksGroup   |-> asksGroup.value ], asksGroup.rest)

ZeroAsksGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      asksGroup   |-> << >> ]

(* Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroups ==
    { ZeroAsksGroups }
        \cup { [ZeroAsksGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAsksGroups EXCEPT !.asksGroup = one] : one \in SampleLists(OneAsksGroup) }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol3 ==
    [ symbolData : SampleBytes ]

EncodeSymbol3(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol3(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol3 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol3 ==
    { ZeroSymbol3 }
        \cup { [ZeroSymbol3 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Depth Snapshot Stream Event Message                                     *)
(***************************************************************************)

DepthSnapshotStreamEventMessage ==
    [ eventTime     : Sample(8),
      bookUpdateId  : Sample(8),
      priceExponent : Sample(1),
      qtyExponent   : Sample(1),
      bidsGroups    : BidsGroups,
      asksGroups    : AsksGroups,
      symbol        : Symbol3 ]

EncodeDepthSnapshotStreamEventMessage(message) ==
    message.eventTime
        \o message.bookUpdateId
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeBidsGroups(message.bidsGroups)
        \o EncodeAsksGroups(message.asksGroups)
        \o EncodeSymbol3(message.symbol)

DecodeDepthSnapshotStreamEventMessage(bytes) ==
    LET eventTime == ReadBytes(bytes, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET bookUpdateId == ReadBytes(eventTime.rest, 8) IN IF ~bookUpdateId.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(bookUpdateId.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET bidsGroups == DecodeBidsGroups(qtyExponent.rest) IN IF ~bidsGroups.ok THEN Fail ELSE
    LET asksGroups == DecodeAsksGroups(bidsGroups.rest) IN IF ~asksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol3(asksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ eventTime     |-> eventTime.value,
         bookUpdateId  |-> bookUpdateId.value,
         priceExponent |-> priceExponent.value,
         qtyExponent   |-> qtyExponent.value,
         bidsGroups    |-> bidsGroups.value,
         asksGroups    |-> asksGroups.value,
         symbol        |-> symbol.value ], symbol.rest)

ZeroDepthSnapshotStreamEventMessage ==
    [ eventTime     |-> [i \in 1 .. 8 |-> 0],
      bookUpdateId  |-> [i \in 1 .. 8 |-> 0],
      priceExponent |-> [i \in 1 .. 1 |-> 0],
      qtyExponent   |-> [i \in 1 .. 1 |-> 0],
      bidsGroups    |-> ZeroBidsGroups,
      asksGroups    |-> ZeroAsksGroups,
      symbol        |-> ZeroSymbol3 ]

(* Depth Snapshot Stream Event Message at zero, then each field in turn at the values it is checked at *)
CheckedDepthSnapshotStreamEventMessage ==
    { ZeroDepthSnapshotStreamEventMessage }
        \cup { [ZeroDepthSnapshotStreamEventMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroDepthSnapshotStreamEventMessage EXCEPT !.bookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroDepthSnapshotStreamEventMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroDepthSnapshotStreamEventMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroDepthSnapshotStreamEventMessage EXCEPT !.bidsGroups = one] : one \in CheckedBidsGroups }
        \cup { [ZeroDepthSnapshotStreamEventMessage EXCEPT !.asksGroups = one] : one \in CheckedAsksGroups }
        \cup { [ZeroDepthSnapshotStreamEventMessage EXCEPT !.symbol = one] : one \in CheckedSymbol3 }

(***************************************************************************)
(* Bids Group: 16 bytes                                                    *)
(***************************************************************************)

BidsGroup2 ==
    [ price : Sample(8),
      qty   : Sample(8) ]

EncodeBidsGroup2(message) ==
    message.price
        \o message.qty

DecodeBidsGroup2(bytes) ==
    LET price == ReadBytes(bytes, 8) IN IF ~price.ok THEN Fail ELSE
    LET qty == ReadBytes(price.rest, 8) IN IF ~qty.ok THEN Fail ELSE
    Ok([ price |-> price.value,
         qty   |-> qty.value ], qty.rest)

ZeroBidsGroup2 ==
    [ price |-> [i \in 1 .. 8 |-> 0],
      qty   |-> [i \in 1 .. 8 |-> 0] ]

(* Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroup2 ==
    { ZeroBidsGroup2 }
        \cup { [ZeroBidsGroup2 EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup2 EXCEPT !.qty = one] : one \in Sample(8) }

(* A run of Bids Group, written one after another *)
RECURSIVE EncodeBidsGroup2List(_)
EncodeBidsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidsGroup2(Head(messages)) \o EncodeBidsGroup2List(Tail(messages))

(* As many Bids Group as the field that counts them says *)
RECURSIVE ReadBidsGroup2List(_, _)
ReadBidsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bids Group of each kind, for the lists that carry them *)
OneBidsGroup2 == { ZeroBidsGroup2 }

(***************************************************************************)
(* Bids Groups                                                             *)
(***************************************************************************)

BidsGroups2 ==
    [ blockLength : Sample(2),
      bidsGroup   : SampleLists(OneBidsGroup2) ]

EncodeBidsGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.bidsGroup), 2)
        \o EncodeBidsGroup2List(message.bidsGroup)

DecodeBidsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET bidsGroup == ReadBidsGroup2List(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~bidsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         bidsGroup   |-> bidsGroup.value ], bidsGroup.rest)

ZeroBidsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      bidsGroup   |-> << >> ]

(* Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroups2 ==
    { ZeroBidsGroups2 }
        \cup { [ZeroBidsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBidsGroups2 EXCEPT !.bidsGroup = one] : one \in SampleLists(OneBidsGroup2) }

(***************************************************************************)
(* Asks Group: 16 bytes                                                    *)
(***************************************************************************)

AsksGroup2 ==
    [ price : Sample(8),
      qty   : Sample(8) ]

EncodeAsksGroup2(message) ==
    message.price
        \o message.qty

DecodeAsksGroup2(bytes) ==
    LET price == ReadBytes(bytes, 8) IN IF ~price.ok THEN Fail ELSE
    LET qty == ReadBytes(price.rest, 8) IN IF ~qty.ok THEN Fail ELSE
    Ok([ price |-> price.value,
         qty   |-> qty.value ], qty.rest)

ZeroAsksGroup2 ==
    [ price |-> [i \in 1 .. 8 |-> 0],
      qty   |-> [i \in 1 .. 8 |-> 0] ]

(* Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroup2 ==
    { ZeroAsksGroup2 }
        \cup { [ZeroAsksGroup2 EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup2 EXCEPT !.qty = one] : one \in Sample(8) }

(* A run of Asks Group, written one after another *)
RECURSIVE EncodeAsksGroup2List(_)
EncodeAsksGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAsksGroup2(Head(messages)) \o EncodeAsksGroup2List(Tail(messages))

(* As many Asks Group as the field that counts them says *)
RECURSIVE ReadAsksGroup2List(_, _)
ReadAsksGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAsksGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAsksGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Asks Group of each kind, for the lists that carry them *)
OneAsksGroup2 == { ZeroAsksGroup2 }

(***************************************************************************)
(* Asks Groups                                                             *)
(***************************************************************************)

AsksGroups2 ==
    [ blockLength : Sample(2),
      asksGroup   : SampleLists(OneAsksGroup2) ]

EncodeAsksGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.asksGroup), 2)
        \o EncodeAsksGroup2List(message.asksGroup)

DecodeAsksGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint16 == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroupUint16.ok THEN Fail ELSE
    LET asksGroup == ReadAsksGroup2List(numInGroupUint16.rest, numInGroupUint16.value) IN IF ~asksGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         asksGroup   |-> asksGroup.value ], asksGroup.rest)

ZeroAsksGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      asksGroup   |-> << >> ]

(* Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroups2 ==
    { ZeroAsksGroups2 }
        \cup { [ZeroAsksGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAsksGroups2 EXCEPT !.asksGroup = one] : one \in SampleLists(OneAsksGroup2) }

(***************************************************************************)
(* Symbol                                                                  *)
(***************************************************************************)

Symbol4 ==
    [ symbolData : SampleBytes ]

EncodeSymbol4(message) ==
    EncodeUIntBE(Len(message.symbolData), 1)
        \o message.symbolData

DecodeSymbol4(bytes) ==
    LET symbolLength == ReadUIntBE(bytes, 1) IN IF ~symbolLength.ok THEN Fail ELSE
    LET symbolData == ReadBytes(symbolLength.rest, symbolLength.value) IN IF ~symbolData.ok THEN Fail ELSE
    Ok([ symbolData |-> symbolData.value ], symbolData.rest)

ZeroSymbol4 ==
    [ symbolData |-> << >> ]

(* Symbol at zero, then each field in turn at the values it is checked at *)
CheckedSymbol4 ==
    { ZeroSymbol4 }
        \cup { [ZeroSymbol4 EXCEPT !.symbolData = one] : one \in SampleBytes }

(***************************************************************************)
(* Depth Diff Stream Event Message                                         *)
(***************************************************************************)

DepthDiffStreamEventMessage ==
    [ eventTime         : Sample(8),
      firstBookUpdateId : Sample(8),
      lastBookUpdateId  : Sample(8),
      priceExponent     : Sample(1),
      qtyExponent       : Sample(1),
      bidsGroups        : BidsGroups2,
      asksGroups        : AsksGroups2,
      symbol            : Symbol4 ]

EncodeDepthDiffStreamEventMessage(message) ==
    message.eventTime
        \o message.firstBookUpdateId
        \o message.lastBookUpdateId
        \o message.priceExponent
        \o message.qtyExponent
        \o EncodeBidsGroups2(message.bidsGroups)
        \o EncodeAsksGroups2(message.asksGroups)
        \o EncodeSymbol4(message.symbol)

DecodeDepthDiffStreamEventMessage(bytes) ==
    LET eventTime == ReadBytes(bytes, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET firstBookUpdateId == ReadBytes(eventTime.rest, 8) IN IF ~firstBookUpdateId.ok THEN Fail ELSE
    LET lastBookUpdateId == ReadBytes(firstBookUpdateId.rest, 8) IN IF ~lastBookUpdateId.ok THEN Fail ELSE
    LET priceExponent == ReadBytes(lastBookUpdateId.rest, 1) IN IF ~priceExponent.ok THEN Fail ELSE
    LET qtyExponent == ReadBytes(priceExponent.rest, 1) IN IF ~qtyExponent.ok THEN Fail ELSE
    LET bidsGroups == DecodeBidsGroups2(qtyExponent.rest) IN IF ~bidsGroups.ok THEN Fail ELSE
    LET asksGroups == DecodeAsksGroups2(bidsGroups.rest) IN IF ~asksGroups.ok THEN Fail ELSE
    LET symbol == DecodeSymbol4(asksGroups.rest) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ eventTime         |-> eventTime.value,
         firstBookUpdateId |-> firstBookUpdateId.value,
         lastBookUpdateId  |-> lastBookUpdateId.value,
         priceExponent     |-> priceExponent.value,
         qtyExponent       |-> qtyExponent.value,
         bidsGroups        |-> bidsGroups.value,
         asksGroups        |-> asksGroups.value,
         symbol            |-> symbol.value ], symbol.rest)

ZeroDepthDiffStreamEventMessage ==
    [ eventTime         |-> [i \in 1 .. 8 |-> 0],
      firstBookUpdateId |-> [i \in 1 .. 8 |-> 0],
      lastBookUpdateId  |-> [i \in 1 .. 8 |-> 0],
      priceExponent     |-> [i \in 1 .. 1 |-> 0],
      qtyExponent       |-> [i \in 1 .. 1 |-> 0],
      bidsGroups        |-> ZeroBidsGroups2,
      asksGroups        |-> ZeroAsksGroups2,
      symbol            |-> ZeroSymbol4 ]

(* Depth Diff Stream Event Message at zero, then each field in turn at the values it is checked at *)
CheckedDepthDiffStreamEventMessage ==
    { ZeroDepthDiffStreamEventMessage }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.firstBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.lastBookUpdateId = one] : one \in Sample(8) }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.priceExponent = one] : one \in Sample(1) }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.qtyExponent = one] : one \in Sample(1) }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.bidsGroups = one] : one \in CheckedBidsGroups2 }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.asksGroups = one] : one \in CheckedAsksGroups2 }
        \cup { [ZeroDepthDiffStreamEventMessage EXCEPT !.symbol = one] : one \in CheckedSymbol4 }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

TradesStreamEventMessageCode == 10000  \* 0x2710
BestBidAskStreamEventMessageCode == 10001  \* 0x2711
DepthSnapshotStreamEventMessageCode == 10002  \* 0x2712
DepthDiffStreamEventMessageCode == 10003  \* 0x2713

Payload ==
    [ tag : {TradesStreamEventMessageCode}, body : TradesStreamEventMessage ]
        \cup [ tag : {BestBidAskStreamEventMessageCode}, body : BestBidAskStreamEventMessage ]
        \cup [ tag : {DepthSnapshotStreamEventMessageCode}, body : DepthSnapshotStreamEventMessage ]
        \cup [ tag : {DepthDiffStreamEventMessageCode}, body : DepthDiffStreamEventMessage ]

EncodePayload(message) ==
    CASE message.tag = TradesStreamEventMessageCode -> EncodeTradesStreamEventMessage(message.body)
      [] message.tag = BestBidAskStreamEventMessageCode -> EncodeBestBidAskStreamEventMessage(message.body)
      [] message.tag = DepthSnapshotStreamEventMessageCode -> EncodeDepthSnapshotStreamEventMessage(message.body)
      [] message.tag = DepthDiffStreamEventMessageCode -> EncodeDepthDiffStreamEventMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = TradesStreamEventMessageCode -> DecodeTradesStreamEventMessage(bytes)
              [] tag = BestBidAskStreamEventMessageCode -> DecodeBestBidAskStreamEventMessage(bytes)
              [] tag = DepthSnapshotStreamEventMessageCode -> DecodeDepthSnapshotStreamEventMessage(bytes)
              [] tag = DepthDiffStreamEventMessageCode -> DecodeDepthDiffStreamEventMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> TradesStreamEventMessageCode, body |-> ZeroTradesStreamEventMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> TradesStreamEventMessageCode, body |-> one] : one \in CheckedTradesStreamEventMessage }
        \cup { [tag |-> BestBidAskStreamEventMessageCode, body |-> one] : one \in CheckedBestBidAskStreamEventMessage }
        \cup { [tag |-> DepthSnapshotStreamEventMessageCode, body |-> one] : one \in CheckedDepthSnapshotStreamEventMessage }
        \cup { [tag |-> DepthDiffStreamEventMessageCode, body |-> one] : one \in CheckedDepthDiffStreamEventMessage }

(***************************************************************************)
(* Sbe Message                                                             *)
(***************************************************************************)

SbeMessage ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeSbeMessage(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

DecodeSbeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

ZeroSbeMessage ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Sbe Message at zero, then each field in turn at the values it is checked at *)
CheckedSbeMessage ==
    { ZeroSbeMessage }
        \cup { [ZeroSbeMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(***************************************************************************)
(* Frame                                                                   *)
(***************************************************************************)

Frame ==
    [ sbeMessage : SbeMessage ]

EncodeFrame(message) ==
    EncodeSbeMessage(message.sbeMessage)

DecodeFrame(bytes) ==
    LET sbeMessage == DecodeSbeMessage(bytes) IN IF ~sbeMessage.ok THEN Fail ELSE
    Ok([ sbeMessage |-> sbeMessage.value ], sbeMessage.rest)

ZeroFrame ==
    [ sbeMessage |-> ZeroSbeMessage ]

(* Frame at zero, then each field in turn at the values it is checked at *)
CheckedFrame ==
    { ZeroFrame }
        \cup { [ZeroFrame EXCEPT !.sbeMessage = one] : one \in CheckedSbeMessage }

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

(* Every Trades Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradesGroup ==
    \A message \in CheckedTradesGroup :
        LET read == DecodeTradesGroup(EncodeTradesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trades Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradesGroups ==
    \A message \in CheckedTradesGroups :
        LET read == DecodeTradesGroups(EncodeTradesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol ==
    \A message \in CheckedSymbol :
        LET read == DecodeSymbol(EncodeSymbol(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trades Stream Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradesStreamEventMessage ==
    \A message \in CheckedTradesStreamEventMessage :
        LET read == DecodeTradesStreamEventMessage(EncodeTradesStreamEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol2 ==
    \A message \in CheckedSymbol2 :
        LET read == DecodeSymbol2(EncodeSymbol2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Bid Ask Stream Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestBidAskStreamEventMessage ==
    \A message \in CheckedBestBidAskStreamEventMessage :
        LET read == DecodeBestBidAskStreamEventMessage(EncodeBestBidAskStreamEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroup ==
    \A message \in CheckedBidsGroup :
        LET read == DecodeBidsGroup(EncodeBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroups ==
    \A message \in CheckedBidsGroups :
        LET read == DecodeBidsGroups(EncodeBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroup ==
    \A message \in CheckedAsksGroup :
        LET read == DecodeAsksGroup(EncodeAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroups ==
    \A message \in CheckedAsksGroups :
        LET read == DecodeAsksGroups(EncodeAsksGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol3 ==
    \A message \in CheckedSymbol3 :
        LET read == DecodeSymbol3(EncodeSymbol3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Depth Snapshot Stream Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDepthSnapshotStreamEventMessage ==
    \A message \in CheckedDepthSnapshotStreamEventMessage :
        LET read == DecodeDepthSnapshotStreamEventMessage(EncodeDepthSnapshotStreamEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroup2 ==
    \A message \in CheckedBidsGroup2 :
        LET read == DecodeBidsGroup2(EncodeBidsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroups2 ==
    \A message \in CheckedBidsGroups2 :
        LET read == DecodeBidsGroups2(EncodeBidsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroup2 ==
    \A message \in CheckedAsksGroup2 :
        LET read == DecodeAsksGroup2(EncodeAsksGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroups2 ==
    \A message \in CheckedAsksGroups2 :
        LET read == DecodeAsksGroups2(EncodeAsksGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbol4 ==
    \A message \in CheckedSymbol4 :
        LET read == DecodeSymbol4(EncodeSymbol4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Depth Diff Stream Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDepthDiffStreamEventMessage ==
    \A message \in CheckedDepthDiffStreamEventMessage :
        LET read == DecodeDepthDiffStreamEventMessage(EncodeDepthDiffStreamEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sbe Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSbeMessage ==
    \A message \in CheckedSbeMessage :
        LET read == DecodeSbeMessage(EncodeSbeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripFrame ==
    \A message \in CheckedFrame :
        LET read == DecodeFrame(EncodeFrame(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Template Id it is written under *)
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

(* Trades Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradesGroup ==
    << [ value |-> [ id           |-> Placed(1, 8),
                     price        |-> Placed(9, 8),
                     qty          |-> Placed(17, 8),
                     isBuyerMaker |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Trades Group writes every byte where the model places it, and reads it from there *)
LayoutTradesGroup ==
    \A at \in DOMAIN LaidTradesGroup :
        LET laid == LaidTradesGroup[at]
            read == DecodeTradesGroup(laid.sent)
        IN  /\ EncodeTradesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trades Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradesGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     tradesGroup |-> <<LaidTradesGroup[1].value, LaidTradesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0, 0, 0>> \o LaidTradesGroup[1].sent \o LaidTradesGroup[1].sent ] >>

(* Trades Groups writes every byte where the model places it, and reads it from there *)
LayoutTradesGroups ==
    \A at \in DOMAIN LaidTradesGroups :
        LET laid == LaidTradesGroups[at]
            read == DecodeTradesGroups(laid.sent)
        IN  /\ EncodeTradesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol ==
    \A at \in DOMAIN LaidSymbol :
        LET laid == LaidSymbol[at]
            read == DecodeSymbol(laid.sent)
        IN  /\ EncodeSymbol(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trades Stream Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradesStreamEventMessage ==
    << [ value |-> [ eventTime     |-> Placed(1, 8),
                     transactTime  |-> Placed(9, 8),
                     priceExponent |-> Placed(17, 1),
                     qtyExponent   |-> Placed(18, 1),
                     tradesGroups  |-> LaidTradesGroups[1].value,
                     symbol        |-> LaidSymbol[1].value ],
         sent  |-> Placed(1, 18) \o LaidTradesGroups[1].sent \o LaidSymbol[1].sent ] >>

(* Trades Stream Event Message writes every byte where the model places it, and reads it from there *)
LayoutTradesStreamEventMessage ==
    \A at \in DOMAIN LaidTradesStreamEventMessage :
        LET laid == LaidTradesStreamEventMessage[at]
            read == DecodeTradesStreamEventMessage(laid.sent)
        IN  /\ EncodeTradesStreamEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol2 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol2 ==
    \A at \in DOMAIN LaidSymbol2 :
        LET laid == LaidSymbol2[at]
            read == DecodeSymbol2(laid.sent)
        IN  /\ EncodeSymbol2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Bid Ask Stream Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestBidAskStreamEventMessage ==
    << [ value |-> [ eventTime     |-> Placed(1, 8),
                     bookUpdateId  |-> Placed(9, 8),
                     priceExponent |-> Placed(17, 1),
                     qtyExponent   |-> Placed(18, 1),
                     bidPrice      |-> Placed(19, 8),
                     bidQty        |-> Placed(27, 8),
                     askPrice      |-> Placed(35, 8),
                     askQty        |-> Placed(43, 8),
                     symbol        |-> LaidSymbol2[1].value ],
         sent  |-> Placed(1, 50) \o LaidSymbol2[1].sent ] >>

(* Best Bid Ask Stream Event Message writes every byte where the model places it, and reads it from there *)
LayoutBestBidAskStreamEventMessage ==
    \A at \in DOMAIN LaidBestBidAskStreamEventMessage :
        LET laid == LaidBestBidAskStreamEventMessage[at]
            read == DecodeBestBidAskStreamEventMessage(laid.sent)
        IN  /\ EncodeBestBidAskStreamEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBidsGroup ==
    << [ value |-> [ price |-> Placed(1, 8),
                     qty   |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Bids Group writes every byte where the model places it, and reads it from there *)
LayoutBidsGroup ==
    \A at \in DOMAIN LaidBidsGroup :
        LET laid == LaidBidsGroup[at]
            read == DecodeBidsGroup(laid.sent)
        IN  /\ EncodeBidsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBidsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     bidsGroup   |-> <<LaidBidsGroup[1].value, LaidBidsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidBidsGroup[1].sent \o LaidBidsGroup[1].sent ] >>

(* Bids Groups writes every byte where the model places it, and reads it from there *)
LayoutBidsGroups ==
    \A at \in DOMAIN LaidBidsGroups :
        LET laid == LaidBidsGroups[at]
            read == DecodeBidsGroups(laid.sent)
        IN  /\ EncodeBidsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Asks Group laid out: what each field holds, and the bytes the model sends it as *)
LaidAsksGroup ==
    << [ value |-> [ price |-> Placed(1, 8),
                     qty   |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Asks Group writes every byte where the model places it, and reads it from there *)
LayoutAsksGroup ==
    \A at \in DOMAIN LaidAsksGroup :
        LET laid == LaidAsksGroup[at]
            read == DecodeAsksGroup(laid.sent)
        IN  /\ EncodeAsksGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Asks Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidAsksGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     asksGroup   |-> <<LaidAsksGroup[1].value, LaidAsksGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidAsksGroup[1].sent \o LaidAsksGroup[1].sent ] >>

(* Asks Groups writes every byte where the model places it, and reads it from there *)
LayoutAsksGroups ==
    \A at \in DOMAIN LaidAsksGroups :
        LET laid == LaidAsksGroups[at]
            read == DecodeAsksGroups(laid.sent)
        IN  /\ EncodeAsksGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol3 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol3 ==
    \A at \in DOMAIN LaidSymbol3 :
        LET laid == LaidSymbol3[at]
            read == DecodeSymbol3(laid.sent)
        IN  /\ EncodeSymbol3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Depth Snapshot Stream Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDepthSnapshotStreamEventMessage ==
    << [ value |-> [ eventTime     |-> Placed(1, 8),
                     bookUpdateId  |-> Placed(9, 8),
                     priceExponent |-> Placed(17, 1),
                     qtyExponent   |-> Placed(18, 1),
                     bidsGroups    |-> LaidBidsGroups[1].value,
                     asksGroups    |-> LaidAsksGroups[1].value,
                     symbol        |-> LaidSymbol3[1].value ],
         sent  |-> Placed(1, 18) \o LaidBidsGroups[1].sent \o LaidAsksGroups[1].sent \o LaidSymbol3[1].sent ] >>

(* Depth Snapshot Stream Event Message writes every byte where the model places it, and reads it from there *)
LayoutDepthSnapshotStreamEventMessage ==
    \A at \in DOMAIN LaidDepthSnapshotStreamEventMessage :
        LET laid == LaidDepthSnapshotStreamEventMessage[at]
            read == DecodeDepthSnapshotStreamEventMessage(laid.sent)
        IN  /\ EncodeDepthSnapshotStreamEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBidsGroup2 ==
    << [ value |-> [ price |-> Placed(1, 8),
                     qty   |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Bids Group writes every byte where the model places it, and reads it from there *)
LayoutBidsGroup2 ==
    \A at \in DOMAIN LaidBidsGroup2 :
        LET laid == LaidBidsGroup2[at]
            read == DecodeBidsGroup2(laid.sent)
        IN  /\ EncodeBidsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBidsGroups2 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     bidsGroup   |-> <<LaidBidsGroup2[1].value, LaidBidsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidBidsGroup2[1].sent \o LaidBidsGroup2[1].sent ] >>

(* Bids Groups writes every byte where the model places it, and reads it from there *)
LayoutBidsGroups2 ==
    \A at \in DOMAIN LaidBidsGroups2 :
        LET laid == LaidBidsGroups2[at]
            read == DecodeBidsGroups2(laid.sent)
        IN  /\ EncodeBidsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Asks Group laid out: what each field holds, and the bytes the model sends it as *)
LaidAsksGroup2 ==
    << [ value |-> [ price |-> Placed(1, 8),
                     qty   |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Asks Group writes every byte where the model places it, and reads it from there *)
LayoutAsksGroup2 ==
    \A at \in DOMAIN LaidAsksGroup2 :
        LET laid == LaidAsksGroup2[at]
            read == DecodeAsksGroup2(laid.sent)
        IN  /\ EncodeAsksGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Asks Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidAsksGroups2 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     asksGroup   |-> <<LaidAsksGroup2[1].value, LaidAsksGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidAsksGroup2[1].sent \o LaidAsksGroup2[1].sent ] >>

(* Asks Groups writes every byte where the model places it, and reads it from there *)
LayoutAsksGroups2 ==
    \A at \in DOMAIN LaidAsksGroups2 :
        LET laid == LaidAsksGroups2[at]
            read == DecodeAsksGroups2(laid.sent)
        IN  /\ EncodeAsksGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbol4 ==
    << [ value |-> [ symbolData |-> Placed(2, 3) ],
         sent  |-> <<3>> \o Placed(2, 3) ] >>

(* Symbol writes every byte where the model places it, and reads it from there *)
LayoutSymbol4 ==
    \A at \in DOMAIN LaidSymbol4 :
        LET laid == LaidSymbol4[at]
            read == DecodeSymbol4(laid.sent)
        IN  /\ EncodeSymbol4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Depth Diff Stream Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDepthDiffStreamEventMessage ==
    << [ value |-> [ eventTime         |-> Placed(1, 8),
                     firstBookUpdateId |-> Placed(9, 8),
                     lastBookUpdateId  |-> Placed(17, 8),
                     priceExponent     |-> Placed(25, 1),
                     qtyExponent       |-> Placed(26, 1),
                     bidsGroups        |-> LaidBidsGroups2[1].value,
                     asksGroups        |-> LaidAsksGroups2[1].value,
                     symbol            |-> LaidSymbol4[1].value ],
         sent  |-> Placed(1, 26) \o LaidBidsGroups2[1].sent \o LaidAsksGroups2[1].sent \o LaidSymbol4[1].sent ] >>

(* Depth Diff Stream Event Message writes every byte where the model places it, and reads it from there *)
LayoutDepthDiffStreamEventMessage ==
    \A at \in DOMAIN LaidDepthDiffStreamEventMessage :
        LET laid == LaidDepthDiffStreamEventMessage[at]
            read == DecodeDepthDiffStreamEventMessage(laid.sent)
        IN  /\ EncodeDepthDiffStreamEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sbe Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSbeMessage ==
    LET first ==
            [ blockLength |-> Placed(1, 2),
              schemaId    |-> Placed(5, 2),
              version     |-> Placed(7, 2),
              payload     |-> [tag |-> TradesStreamEventMessageCode, body |-> LaidTradesStreamEventMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<16, 39>> \o Placed(5, 4) \o LaidTradesStreamEventMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BestBidAskStreamEventMessageCode, body |-> LaidBestBidAskStreamEventMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<17, 39>> \o Placed(5, 4) \o LaidBestBidAskStreamEventMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DepthSnapshotStreamEventMessageCode, body |-> LaidDepthSnapshotStreamEventMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<18, 39>> \o Placed(5, 4) \o LaidDepthSnapshotStreamEventMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DepthDiffStreamEventMessageCode, body |-> LaidDepthDiffStreamEventMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<19, 39>> \o Placed(5, 4) \o LaidDepthDiffStreamEventMessage[1].sent ] >>

(* Sbe Message writes every byte where the model places it, and reads it from there *)
LayoutSbeMessage ==
    \A at \in DOMAIN LaidSbeMessage :
        LET laid == LaidSbeMessage[at]
            read == DecodeSbeMessage(laid.sent)
        IN  /\ EncodeSbeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidFrame ==
    << [ value |-> [ sbeMessage |-> LaidSbeMessage[1].value ],
         sent  |-> LaidSbeMessage[1].sent ] >>

(* Frame writes every byte where the model places it, and reads it from there *)
LayoutFrame ==
    \A at \in DOMAIN LaidFrame :
        LET laid == LaidFrame[at]
            read == DecodeFrame(laid.sent)
        IN  /\ EncodeFrame(laid.value) = laid.sent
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

------------------ MODULE TsxAlpha_QuantumFeedLevel1_v2_2 ------------------
(***************************************************************************)
(* TMX Group Quantum Feed Level 1 v2.2                                     *)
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
(* Note: Packet Body is chosen by the Msg Type each of its messages begins *)
(* with: those 1 bytes are read at offset 2 before one is picked, and each *)
(* message states its own.                                                 *)
(*                                                                         *)
(* Note: Admin Body closes the bytes Msg Length frames, so it is read to   *)
(* the end of them rather than from Num Body, which this record does not   *)
(* read.                                                                   *)
(*                                                                         *)
(* Note: a Msg Type of any value but 48 reads Business Bodies.             *)
(*                                                                         *)
(* Note: Body Message is read where it lies, so the choice it carries is   *)
(* read in the record holding the field it is keyed on.                    *)
(*                                                                         *)
(* Note: Business Bodies is as many Body as Num Body says, which the       *)
(* record making the choice reads and hands to it: the count is carried,   *)
(* and varied with the run it counts.                                      *)
(*                                                                         *)
(* Note: Packet Body and what follows it are read only when the message    *)
(* runs on past what precedes them.                                        *)
(*                                                                         *)
(* Note: Packet fills its datagram with as many messages as the bytes      *)
(* hold, so it is read as a run of them.                                   *)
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

(* The integer a text protocol writes as the characters of itself: a count of one is *)
(* the character "1", which is the byte 49. Read by its digits, and written back *)
(* zero filled to the width the field states, which is how such a field is filled. *)
Digit == 48 .. 57

RECURSIVE DecodeDigits(_)
DecodeDigits(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE DecodeDigits(SubSeq(bytes, 1, Len(bytes) - 1)) * 10 + (bytes[Len(bytes)] - 48)

RECURSIVE EncodeDigits(_, _)
EncodeDigits(value, width) ==
    IF width = 0
    THEN << >>
    ELSE EncodeDigits(value \div 10, width - 1) \o <<48 + (value % 10)>>

(* A field written as digits that holds anything else is no number, so it is not read: *)
(* the value would not be what the bytes say, and would not write back as them. *)
ReadDigits(bytes, width) ==
    IF Len(bytes) < width \/ \E i \in 1 .. width : bytes[i] \notin Digit
    THEN Fail
    ELSE Ok(DecodeDigits(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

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
(* Admin Body: 8 bytes                                                     *)
(***************************************************************************)

AdminBody ==
    [ sourceId  : Sample(1),
      streamId  : Sample(2),
      sequence0 : Sample(1),
      sequence1 : Sample(4) ]

EncodeAdminBody(message) ==
    message.sourceId
        \o message.streamId
        \o message.sequence0
        \o message.sequence1

DecodeAdminBody(bytes) ==
    LET sourceId == ReadBytes(bytes, 1) IN IF ~sourceId.ok THEN Fail ELSE
    LET streamId == ReadBytes(sourceId.rest, 2) IN IF ~streamId.ok THEN Fail ELSE
    LET sequence0 == ReadBytes(streamId.rest, 1) IN IF ~sequence0.ok THEN Fail ELSE
    LET sequence1 == ReadBytes(sequence0.rest, 4) IN IF ~sequence1.ok THEN Fail ELSE
    Ok([ sourceId  |-> sourceId.value,
         streamId  |-> streamId.value,
         sequence0 |-> sequence0.value,
         sequence1 |-> sequence1.value ], sequence1.rest)

ZeroAdminBody ==
    [ sourceId  |-> [i \in 1 .. 1 |-> 0],
      streamId  |-> [i \in 1 .. 2 |-> 0],
      sequence0 |-> [i \in 1 .. 1 |-> 0],
      sequence1 |-> [i \in 1 .. 4 |-> 0] ]

(* Admin Body at zero, then each field in turn at the values it is checked at *)
CheckedAdminBody ==
    { ZeroAdminBody }
        \cup { [ZeroAdminBody EXCEPT !.sourceId = one] : one \in Sample(1) }
        \cup { [ZeroAdminBody EXCEPT !.streamId = one] : one \in Sample(2) }
        \cup { [ZeroAdminBody EXCEPT !.sequence0 = one] : one \in Sample(1) }
        \cup { [ZeroAdminBody EXCEPT !.sequence1 = one] : one \in Sample(4) }

(* A run of Admin Body, written one after another *)
RECURSIVE EncodeAdminBodyList(_)
EncodeAdminBodyList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAdminBody(Head(messages)) \o EncodeAdminBodyList(Tail(messages))

(* As many Admin Body as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadAdminBodyAll(_)
ReadAdminBodyAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeAdminBody(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAdminBodyAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Admin Body of each kind, for the lists that carry them *)
OneAdminBody == { ZeroAdminBody }

(***************************************************************************)
(* Heartbeat Body, framed by Msg Length                                    *)
(***************************************************************************)

HeartbeatBody ==
    [ adminId    : Sample(1),
      hbInterval : Sample(2),
      adminBody  : SampleLists(OneAdminBody) ]

EncodeHeartbeatBodyBody(message) ==
    EncodeUIntBE(48, 1)
        \o message.adminId
        \o message.hbInterval
        \o EncodeAdminBodyList(message.adminBody)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeHeartbeatBody(message) ==
    LET body == EncodeHeartbeatBodyBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeHeartbeatBodyBody(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET adminId == ReadBytes(msgType.rest, 1) IN IF ~adminId.ok THEN Fail ELSE
    LET hbInterval == ReadBytes(adminId.rest, 2) IN IF ~hbInterval.ok THEN Fail ELSE
    LET adminBody == ReadAdminBodyAll(hbInterval.rest) IN IF ~adminBody.ok THEN Fail ELSE
    Ok([ adminId    |-> adminId.value,
         hbInterval |-> hbInterval.value,
         adminBody  |-> adminBody.value ], adminBody.rest)

DecodeHeartbeatBody(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeHeartbeatBodyBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroHeartbeatBody ==
    [ adminId    |-> [i \in 1 .. 1 |-> 0],
      hbInterval |-> [i \in 1 .. 2 |-> 0],
      adminBody  |-> << >> ]

(* Heartbeat Body at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeatBody ==
    { ZeroHeartbeatBody }
        \cup { [ZeroHeartbeatBody EXCEPT !.adminId = one] : one \in Sample(1) }
        \cup { [ZeroHeartbeatBody EXCEPT !.hbInterval = one] : one \in Sample(2) }
        \cup { [ZeroHeartbeatBody EXCEPT !.adminBody = one] : one \in SampleLists(OneAdminBody) }

(***************************************************************************)
(* Business Header: 9 bytes                                                *)
(***************************************************************************)

BusinessHeader ==
    [ msgVersion : Sample(1),
      sourceId   : Sample(1),
      streamId   : Sample(2),
      sequence0  : Sample(1),
      sequence1  : Sample(4) ]

EncodeBusinessHeader(message) ==
    message.msgVersion
        \o message.sourceId
        \o message.streamId
        \o message.sequence0
        \o message.sequence1

DecodeBusinessHeader(bytes) ==
    LET msgVersion == ReadBytes(bytes, 1) IN IF ~msgVersion.ok THEN Fail ELSE
    LET sourceId == ReadBytes(msgVersion.rest, 1) IN IF ~sourceId.ok THEN Fail ELSE
    LET streamId == ReadBytes(sourceId.rest, 2) IN IF ~streamId.ok THEN Fail ELSE
    LET sequence0 == ReadBytes(streamId.rest, 1) IN IF ~sequence0.ok THEN Fail ELSE
    LET sequence1 == ReadBytes(sequence0.rest, 4) IN IF ~sequence1.ok THEN Fail ELSE
    Ok([ msgVersion |-> msgVersion.value,
         sourceId   |-> sourceId.value,
         streamId   |-> streamId.value,
         sequence0  |-> sequence0.value,
         sequence1  |-> sequence1.value ], sequence1.rest)

ZeroBusinessHeader ==
    [ msgVersion |-> [i \in 1 .. 1 |-> 0],
      sourceId   |-> [i \in 1 .. 1 |-> 0],
      streamId   |-> [i \in 1 .. 2 |-> 0],
      sequence0  |-> [i \in 1 .. 1 |-> 0],
      sequence1  |-> [i \in 1 .. 4 |-> 0] ]

(* Business Header at zero, then each field in turn at the values it is checked at *)
CheckedBusinessHeader ==
    { ZeroBusinessHeader }
        \cup { [ZeroBusinessHeader EXCEPT !.msgVersion = one] : one \in Sample(1) }
        \cup { [ZeroBusinessHeader EXCEPT !.sourceId = one] : one \in Sample(1) }
        \cup { [ZeroBusinessHeader EXCEPT !.streamId = one] : one \in Sample(2) }
        \cup { [ZeroBusinessHeader EXCEPT !.sequence0 = one] : one \in Sample(1) }
        \cup { [ZeroBusinessHeader EXCEPT !.sequence1 = one] : one \in Sample(4) }

(***************************************************************************)
(* Symbol Status Message: 53 bytes                                         *)
(***************************************************************************)

SymbolStatusMessage ==
    [ symbol        : Sample(12),
      stockGroup    : Sample(1),
      listingMarket : Sample(1),
      productType   : Sample(1),
      cusip         : Sample(12),
      boardLot      : Sample(2),
      currency      : Sample(1),
      faceValue     : Sample(8),
      lastSale      : Sample(8),
      minPoQty      : Sample(4),
      stockState    : Sample(2),
      testSymbol    : Sample(1) ]

EncodeSymbolStatusMessage(message) ==
    message.symbol
        \o message.stockGroup
        \o message.listingMarket
        \o message.productType
        \o message.cusip
        \o message.boardLot
        \o message.currency
        \o message.faceValue
        \o message.lastSale
        \o message.minPoQty
        \o message.stockState
        \o message.testSymbol

DecodeSymbolStatusMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET stockGroup == ReadBytes(symbol.rest, 1) IN IF ~stockGroup.ok THEN Fail ELSE
    LET listingMarket == ReadBytes(stockGroup.rest, 1) IN IF ~listingMarket.ok THEN Fail ELSE
    LET productType == ReadBytes(listingMarket.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET cusip == ReadBytes(productType.rest, 12) IN IF ~cusip.ok THEN Fail ELSE
    LET boardLot == ReadBytes(cusip.rest, 2) IN IF ~boardLot.ok THEN Fail ELSE
    LET currency == ReadBytes(boardLot.rest, 1) IN IF ~currency.ok THEN Fail ELSE
    LET faceValue == ReadBytes(currency.rest, 8) IN IF ~faceValue.ok THEN Fail ELSE
    LET lastSale == ReadBytes(faceValue.rest, 8) IN IF ~lastSale.ok THEN Fail ELSE
    LET minPoQty == ReadBytes(lastSale.rest, 4) IN IF ~minPoQty.ok THEN Fail ELSE
    LET stockState == ReadBytes(minPoQty.rest, 2) IN IF ~stockState.ok THEN Fail ELSE
    LET testSymbol == ReadBytes(stockState.rest, 1) IN IF ~testSymbol.ok THEN Fail ELSE
    Ok([ symbol        |-> symbol.value,
         stockGroup    |-> stockGroup.value,
         listingMarket |-> listingMarket.value,
         productType   |-> productType.value,
         cusip         |-> cusip.value,
         boardLot      |-> boardLot.value,
         currency      |-> currency.value,
         faceValue     |-> faceValue.value,
         lastSale      |-> lastSale.value,
         minPoQty      |-> minPoQty.value,
         stockState    |-> stockState.value,
         testSymbol    |-> testSymbol.value ], testSymbol.rest)

ZeroSymbolStatusMessage ==
    [ symbol        |-> [i \in 1 .. 12 |-> 0],
      stockGroup    |-> [i \in 1 .. 1 |-> 0],
      listingMarket |-> [i \in 1 .. 1 |-> 0],
      productType   |-> [i \in 1 .. 1 |-> 0],
      cusip         |-> [i \in 1 .. 12 |-> 0],
      boardLot      |-> [i \in 1 .. 2 |-> 0],
      currency      |-> [i \in 1 .. 1 |-> 0],
      faceValue     |-> [i \in 1 .. 8 |-> 0],
      lastSale      |-> [i \in 1 .. 8 |-> 0],
      minPoQty      |-> [i \in 1 .. 4 |-> 0],
      stockState    |-> [i \in 1 .. 2 |-> 0],
      testSymbol    |-> [i \in 1 .. 1 |-> 0] ]

(* Symbol Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolStatusMessage ==
    { ZeroSymbolStatusMessage }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.stockGroup = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.listingMarket = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.cusip = one] : one \in Sample(12) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.boardLot = one] : one \in Sample(2) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.currency = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.faceValue = one] : one \in Sample(8) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.lastSale = one] : one \in Sample(8) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.minPoQty = one] : one \in Sample(4) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.stockState = one] : one \in Sample(2) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.testSymbol = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Message: 57 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ symbol                 : Sample(12),
      price                  : Sample(8),
      volume                 : Sample(4),
      buyBrokerNumber        : Sample(2),
      sellBrokerNumber       : Sample(2),
      bypass                 : Sample(1),
      tradeTimeStamp         : Sample(4),
      settlementTerms        : Sample(1),
      crossType              : Sample(1),
      lastSale               : Sample(8),
      openingTrade           : Sample(1),
      isDark                 : Sample(1),
      tradeNumber            : Sample(4),
      tradingSystemTimeStamp : Sample(8) ]

EncodeTradeMessage(message) ==
    message.symbol
        \o message.price
        \o message.volume
        \o message.buyBrokerNumber
        \o message.sellBrokerNumber
        \o message.bypass
        \o message.tradeTimeStamp
        \o message.settlementTerms
        \o message.crossType
        \o message.lastSale
        \o message.openingTrade
        \o message.isDark
        \o message.tradeNumber
        \o message.tradingSystemTimeStamp

DecodeTradeMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET price == ReadBytes(symbol.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET buyBrokerNumber == ReadBytes(volume.rest, 2) IN IF ~buyBrokerNumber.ok THEN Fail ELSE
    LET sellBrokerNumber == ReadBytes(buyBrokerNumber.rest, 2) IN IF ~sellBrokerNumber.ok THEN Fail ELSE
    LET bypass == ReadBytes(sellBrokerNumber.rest, 1) IN IF ~bypass.ok THEN Fail ELSE
    LET tradeTimeStamp == ReadBytes(bypass.rest, 4) IN IF ~tradeTimeStamp.ok THEN Fail ELSE
    LET settlementTerms == ReadBytes(tradeTimeStamp.rest, 1) IN IF ~settlementTerms.ok THEN Fail ELSE
    LET crossType == ReadBytes(settlementTerms.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET lastSale == ReadBytes(crossType.rest, 8) IN IF ~lastSale.ok THEN Fail ELSE
    LET openingTrade == ReadBytes(lastSale.rest, 1) IN IF ~openingTrade.ok THEN Fail ELSE
    LET isDark == ReadBytes(openingTrade.rest, 1) IN IF ~isDark.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(isDark.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(tradeNumber.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         buyBrokerNumber        |-> buyBrokerNumber.value,
         sellBrokerNumber       |-> sellBrokerNumber.value,
         bypass                 |-> bypass.value,
         tradeTimeStamp         |-> tradeTimeStamp.value,
         settlementTerms        |-> settlementTerms.value,
         crossType              |-> crossType.value,
         lastSale               |-> lastSale.value,
         openingTrade           |-> openingTrade.value,
         isDark                 |-> isDark.value,
         tradeNumber            |-> tradeNumber.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroTradeMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      buyBrokerNumber        |-> [i \in 1 .. 2 |-> 0],
      sellBrokerNumber       |-> [i \in 1 .. 2 |-> 0],
      bypass                 |-> [i \in 1 .. 1 |-> 0],
      tradeTimeStamp         |-> [i \in 1 .. 4 |-> 0],
      settlementTerms        |-> [i \in 1 .. 1 |-> 0],
      crossType              |-> [i \in 1 .. 1 |-> 0],
      lastSale               |-> [i \in 1 .. 8 |-> 0],
      openingTrade           |-> [i \in 1 .. 1 |-> 0],
      isDark                 |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.buyBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.sellBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.bypass = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeTimeStamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.settlementTerms = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.lastSale = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.openingTrade = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.isDark = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Cancelled Message: 52 bytes                                       *)
(***************************************************************************)

TradeCancelledMessage ==
    [ symbol                 : Sample(12),
      volume                 : Sample(4),
      price                  : Sample(8),
      buyBrokerNumber        : Sample(2),
      sellBrokerNumber       : Sample(2),
      tradeTimeStamp         : Sample(4),
      lastSale               : Sample(8),
      tradeNumber            : Sample(4),
      tradingSystemTimeStamp : Sample(8) ]

EncodeTradeCancelledMessage(message) ==
    message.symbol
        \o message.volume
        \o message.price
        \o message.buyBrokerNumber
        \o message.sellBrokerNumber
        \o message.tradeTimeStamp
        \o message.lastSale
        \o message.tradeNumber
        \o message.tradingSystemTimeStamp

DecodeTradeCancelledMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET volume == ReadBytes(symbol.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET price == ReadBytes(volume.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET buyBrokerNumber == ReadBytes(price.rest, 2) IN IF ~buyBrokerNumber.ok THEN Fail ELSE
    LET sellBrokerNumber == ReadBytes(buyBrokerNumber.rest, 2) IN IF ~sellBrokerNumber.ok THEN Fail ELSE
    LET tradeTimeStamp == ReadBytes(sellBrokerNumber.rest, 4) IN IF ~tradeTimeStamp.ok THEN Fail ELSE
    LET lastSale == ReadBytes(tradeTimeStamp.rest, 8) IN IF ~lastSale.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(lastSale.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(tradeNumber.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         volume                 |-> volume.value,
         price                  |-> price.value,
         buyBrokerNumber        |-> buyBrokerNumber.value,
         sellBrokerNumber       |-> sellBrokerNumber.value,
         tradeTimeStamp         |-> tradeTimeStamp.value,
         lastSale               |-> lastSale.value,
         tradeNumber            |-> tradeNumber.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroTradeCancelledMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      buyBrokerNumber        |-> [i \in 1 .. 2 |-> 0],
      sellBrokerNumber       |-> [i \in 1 .. 2 |-> 0],
      tradeTimeStamp         |-> [i \in 1 .. 4 |-> 0],
      lastSale               |-> [i \in 1 .. 8 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Cancelled Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelledMessage ==
    { ZeroTradeCancelledMessage }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.buyBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.sellBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.tradeTimeStamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.lastSale = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Stock Status Message: 66 bytes                                          *)
(***************************************************************************)

StockStatusMessage ==
    [ symbol                 : Sample(12),
      comment                : Sample(40),
      stockState             : Sample(2),
      tradingSystemTimeStamp : Sample(8),
      resumeTradeTime        : Sample(4) ]

EncodeStockStatusMessage(message) ==
    message.symbol
        \o message.comment
        \o message.stockState
        \o message.tradingSystemTimeStamp
        \o message.resumeTradeTime

DecodeStockStatusMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET comment == ReadBytes(symbol.rest, 40) IN IF ~comment.ok THEN Fail ELSE
    LET stockState == ReadBytes(comment.rest, 2) IN IF ~stockState.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(stockState.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    LET resumeTradeTime == ReadBytes(tradingSystemTimeStamp.rest, 4) IN IF ~resumeTradeTime.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         comment                |-> comment.value,
         stockState             |-> stockState.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value,
         resumeTradeTime        |-> resumeTradeTime.value ], resumeTradeTime.rest)

ZeroStockStatusMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      comment                |-> [i \in 1 .. 40 |-> 0],
      stockState             |-> [i \in 1 .. 2 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0],
      resumeTradeTime        |-> [i \in 1 .. 4 |-> 0] ]

(* Stock Status Message at zero, then each field in turn at the values it is checked at *)
CheckedStockStatusMessage ==
    { ZeroStockStatusMessage }
        \cup { [ZeroStockStatusMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroStockStatusMessage EXCEPT !.comment = one] : one \in Sample(40) }
        \cup { [ZeroStockStatusMessage EXCEPT !.stockState = one] : one \in Sample(2) }
        \cup { [ZeroStockStatusMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroStockStatusMessage EXCEPT !.resumeTradeTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Equity Quote Message: 44 bytes                                          *)
(***************************************************************************)

EquityQuoteMessage ==
    [ symbol                 : Sample(12),
      bidPrice               : Sample(8),
      bidSize                : Sample(4),
      askPrice               : Sample(8),
      askSize                : Sample(4),
      tradingSystemTimeStamp : Sample(8) ]

EncodeEquityQuoteMessage(message) ==
    message.symbol
        \o message.bidPrice
        \o message.bidSize
        \o message.askPrice
        \o message.askSize
        \o message.tradingSystemTimeStamp

DecodeEquityQuoteMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(symbol.rest, 8) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPrice.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidSize.rest, 8) IN IF ~askPrice.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPrice.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(askSize.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         bidPrice               |-> bidPrice.value,
         bidSize                |-> bidSize.value,
         askPrice               |-> askPrice.value,
         askSize                |-> askSize.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroEquityQuoteMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      bidPrice               |-> [i \in 1 .. 8 |-> 0],
      bidSize                |-> [i \in 1 .. 4 |-> 0],
      askPrice               |-> [i \in 1 .. 8 |-> 0],
      askSize                |-> [i \in 1 .. 4 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Equity Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedEquityQuoteMessage ==
    { ZeroEquityQuoteMessage }
        \cup { [ZeroEquityQuoteMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroEquityQuoteMessage EXCEPT !.bidPrice = one] : one \in Sample(8) }
        \cup { [ZeroEquityQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroEquityQuoteMessage EXCEPT !.askPrice = one] : one \in Sample(8) }
        \cup { [ZeroEquityQuoteMessage EXCEPT !.askSize = one] : one \in Sample(4) }
        \cup { [ZeroEquityQuoteMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Business Message, selected by Msg Type                                  *)
(***************************************************************************)

SymbolStatusMessageCode == 74  \* "J"
TradeMessageCode == 115  \* "s"
TradeCancelledMessageCode == 116  \* "t"
StockStatusMessageCode == 118  \* "v"
EquityQuoteMessageCode == 119  \* "w"

BusinessMessage ==
    [ tag : {SymbolStatusMessageCode}, body : SymbolStatusMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {TradeCancelledMessageCode}, body : TradeCancelledMessage ]
        \cup [ tag : {StockStatusMessageCode}, body : StockStatusMessage ]
        \cup [ tag : {EquityQuoteMessageCode}, body : EquityQuoteMessage ]

EncodeBusinessMessage(message) ==
    CASE message.tag = SymbolStatusMessageCode -> EncodeSymbolStatusMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = TradeCancelledMessageCode -> EncodeTradeCancelledMessage(message.body)
      [] message.tag = StockStatusMessageCode -> EncodeStockStatusMessage(message.body)
      [] message.tag = EquityQuoteMessageCode -> EncodeEquityQuoteMessage(message.body)

DecodeBusinessMessage(tag, bytes) ==
    LET read ==
            CASE tag = SymbolStatusMessageCode -> DecodeSymbolStatusMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = TradeCancelledMessageCode -> DecodeTradeCancelledMessage(bytes)
              [] tag = StockStatusMessageCode -> DecodeStockStatusMessage(bytes)
              [] tag = EquityQuoteMessageCode -> DecodeEquityQuoteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBusinessMessage == [tag |-> SymbolStatusMessageCode, body |-> ZeroSymbolStatusMessage]

(* Each Business Message in turn, at the values the message it names is checked at *)
CheckedBusinessMessage ==
    { [tag |-> SymbolStatusMessageCode, body |-> one] : one \in CheckedSymbolStatusMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> TradeCancelledMessageCode, body |-> one] : one \in CheckedTradeCancelledMessage }
        \cup { [tag |-> StockStatusMessageCode, body |-> one] : one \in CheckedStockStatusMessage }
        \cup { [tag |-> EquityQuoteMessageCode, body |-> one] : one \in CheckedEquityQuoteMessage }

(***************************************************************************)
(* Body, framed by Msg Length                                              *)
(***************************************************************************)

Body ==
    [ businessHeader  : BusinessHeader,
      businessMessage : BusinessMessage ]

EncodeBodyBody(message) ==
    EncodeUIntBE(message.businessMessage.tag, 1)
        \o EncodeBusinessHeader(message.businessHeader)
        \o EncodeBusinessMessage(message.businessMessage)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeBody(message) ==
    LET body == EncodeBodyBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeBodyBody(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET businessHeader == DecodeBusinessHeader(msgType.rest) IN IF ~businessHeader.ok THEN Fail ELSE
    LET businessMessage == DecodeBusinessMessage(msgType.value, businessHeader.rest) IN IF ~businessMessage.ok THEN Fail ELSE
    Ok([ businessHeader  |-> businessHeader.value,
         businessMessage |-> businessMessage.value ], businessMessage.rest)

DecodeBody(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeBodyBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroBody ==
    [ businessHeader  |-> ZeroBusinessHeader,
      businessMessage |-> ZeroBusinessMessage ]

(* Body at zero, then each field in turn at the values it is checked at *)
CheckedBody ==
    { ZeroBody }
        \cup { [ZeroBody EXCEPT !.businessHeader = one] : one \in CheckedBusinessHeader }
        \cup { [ZeroBody EXCEPT !.businessMessage = one] : one \in CheckedBusinessMessage }

(* A run of Body, written one after another *)
RECURSIVE EncodeBodyList(_)
EncodeBodyList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBody(Head(messages)) \o EncodeBodyList(Tail(messages))

(* As many Body as the field that counts them says *)
RECURSIVE ReadBodyList(_, _)
ReadBodyList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBody(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBodyList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Body of each kind, for the lists that carry them *)
OneBody ==
    { [ZeroBody EXCEPT !.businessMessage = [tag |-> SymbolStatusMessageCode, body |-> ZeroSymbolStatusMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeCancelledMessageCode, body |-> ZeroTradeCancelledMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> StockStatusMessageCode, body |-> ZeroStockStatusMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> EquityQuoteMessageCode, body |-> ZeroEquityQuoteMessage]] }

(***************************************************************************)
(* Packet Body, selected by Msg Type                                       *)
(***************************************************************************)

HeartbeatBodyCode == 48  \* "0"
BusinessBodiesCode == 0  \* stands for every value no other case names

PacketBody2 ==
    [ tag : {HeartbeatBodyCode}, body : HeartbeatBody ]
        \cup [ tag : (0 .. 255) \ {HeartbeatBodyCode}, body : { [entries |-> run] : run \in SampleLists(OneBody) } ]

EncodePacketBody2(message) ==
    CASE message.tag = HeartbeatBodyCode -> EncodeHeartbeatBody(message.body)
      [] OTHER -> EncodeBodyList(message.body.entries)

(* How many Body a Packet Body holds, which is what Num Body states. *)
(* A case that is no run of them says nothing about the number, so it holds whatever was stated. *)
CountPacketBody2(choice, stated) ==
    CASE choice.tag = HeartbeatBodyCode -> stated
      [] OTHER -> Len(choice.body.entries)

DecodePacketBody2(tag, count, bytes) ==
    LET read ==
            CASE tag = HeartbeatBodyCode -> DecodeHeartbeatBody(bytes)
              [] OTHER -> (LET listed == ReadBodyList(bytes, count) IN IF ~listed.ok THEN Fail ELSE Ok([entries |-> listed.value], listed.rest))
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPacketBody2 == [tag |-> HeartbeatBodyCode, body |-> ZeroHeartbeatBody]

(* Each Packet Body in turn, at the values the message it names is checked at *)
CheckedPacketBody2 ==
    { [tag |-> HeartbeatBodyCode, body |-> one] : one \in CheckedHeartbeatBody }
        \cup { choice \in { [tag |-> DecodeUIntBE(SubSeq(EncodeBodyList(one), 3, 3)), body |-> [entries |-> one]] : one \in { one \in SampleLists(OneBody) : Len(EncodeBodyList(one)) >= 3 } } : choice.tag \notin {HeartbeatBodyCode} }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

PacketTail ==
    [ packetBody : PacketBody2 ]

EncodePacketTail(message) ==
    EncodePacketBody2(message.packetBody)

DecodePacketTail(bytes, count) ==
    IF Len(bytes) < 3 THEN Fail ELSE
    LET packetBody == DecodePacketBody2(DecodeUIntBE(SubSeq(bytes, 3, 3)), count, bytes) IN IF ~packetBody.ok THEN Fail ELSE
    Ok([ packetBody |-> packetBody.value ], packetBody.rest)

ZeroPacketTail ==
    [ packetBody |-> ZeroPacketBody2 ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacketTail ==
    { ZeroPacketTail }
        \cup { [ZeroPacketTail EXCEPT !.packetBody = one] : one \in CheckedPacketBody2 }

(* Packet runs on only when bytes remain, so it is there or it is not *)
WithoutPacketTail == [there |-> FALSE, value |-> ZeroPacketTail]

MaybePacketTail ==
    { WithoutPacketTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedPacketTail }

ReadPacketTailMaybe(bytes, count) ==
    IF bytes = << >> THEN Ok(WithoutPacketTail, << >>)
    ELSE LET one == DecodePacketTail(bytes, count)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Packet, framed by Message Length                                        *)
(***************************************************************************)

Packet ==
    [ startOfFrame       : Sample(1),
      protocolName       : Sample(1),
      protocolVersion    : Sample(1),
      sessionId          : Sample(4),
      ackRequiredPossDup : Sample(1),
      numBody            : 0 .. 255,
      packetTail         : MaybePacketTail ]

EncodePacketBody(message) ==
    message.sessionId
        \o message.ackRequiredPossDup
        \o EncodeUIntBE(message.numBody, 1)
        \o IF message.packetTail.there THEN EncodePacketTail(message.packetTail.value) ELSE << >>

(* Message Length counts the bytes it frames, so it is written from them *)
EncodePacket(message) ==
    LET body == EncodePacketBody(message)
    IN  message.startOfFrame \o message.protocolName \o message.protocolVersion \o EncodeUIntLE(Len(body), 2) \o body

DecodePacket(bytes) ==
    LET startOfFrame == ReadBytes(bytes, 1) IN IF ~startOfFrame.ok THEN Fail ELSE
    LET protocolName == ReadBytes(startOfFrame.rest, 1) IN IF ~protocolName.ok THEN Fail ELSE
    LET protocolVersion == ReadBytes(protocolName.rest, 1) IN IF ~protocolVersion.ok THEN Fail ELSE
    LET length == ReadUIntLE(protocolVersion.rest, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
    IN
    LET sessionId == ReadBytes(framed, 4) IN IF ~sessionId.ok THEN Fail ELSE
    LET ackRequiredPossDup == ReadBytes(sessionId.rest, 1) IN IF ~ackRequiredPossDup.ok THEN Fail ELSE
    LET numBody == ReadUIntBE(ackRequiredPossDup.rest, 1) IN IF ~numBody.ok THEN Fail ELSE
    LET packetTail == ReadPacketTailMaybe(numBody.rest, numBody.value) IN IF ~packetTail.ok THEN Fail ELSE
    IF packetTail.rest # << >> THEN Fail ELSE
    Ok([ startOfFrame       |-> startOfFrame.value,
         protocolName       |-> protocolName.value,
         protocolVersion    |-> protocolVersion.value,
         sessionId          |-> sessionId.value,
         ackRequiredPossDup |-> ackRequiredPossDup.value,
         numBody            |-> numBody.value,
         packetTail         |-> packetTail.value ], beyond)

ZeroPacket ==
    [ startOfFrame       |-> [i \in 1 .. 1 |-> 0],
      protocolName       |-> [i \in 1 .. 1 |-> 0],
      protocolVersion    |-> [i \in 1 .. 1 |-> 0],
      sessionId          |-> [i \in 1 .. 4 |-> 0],
      ackRequiredPossDup |-> [i \in 1 .. 1 |-> 0],
      numBody            |-> 0,
      packetTail         |-> WithoutPacketTail ]

(* Packet at zero, then each field in turn at the values it is checked at *)
(* Num Body is varied with the Packet tail whose run it counts, which is read as many as it says *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.startOfFrame = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.protocolName = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.protocolVersion = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.ackRequiredPossDup = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.numBody = one] : one \in {0, 1, 255} }
        \cup { [ZeroPacket EXCEPT !.numBody = IF one.there THEN CountPacketBody2(one.value.packetBody, 0) ELSE 0, !.packetTail = one] : one \in MaybePacketTail }

(* A run of Packet, written one after another *)
RECURSIVE EncodePacketList(_)
EncodePacketList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePacket(Head(messages)) \o EncodePacketList(Tail(messages))

(* As many Packet as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadPacketAll(_)
ReadPacketAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodePacket(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPacketAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Packet of each kind, for the lists that carry them *)
OnePacket == { ZeroPacket }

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

(* Every Admin Body decodes back to what was encoded, and leaves nothing over *)
RoundTripAdminBody ==
    \A message \in CheckedAdminBody :
        LET read == DecodeAdminBody(EncodeAdminBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat Body decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeatBody ==
    \A message \in CheckedHeartbeatBody :
        LET read == DecodeHeartbeatBody(EncodeHeartbeatBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Business Header decodes back to what was encoded, and leaves nothing over *)
RoundTripBusinessHeader ==
    \A message \in CheckedBusinessHeader :
        LET read == DecodeBusinessHeader(EncodeBusinessHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolStatusMessage ==
    \A message \in CheckedSymbolStatusMessage :
        LET read == DecodeSymbolStatusMessage(EncodeSymbolStatusMessage(message))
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

(* Every Trade Cancelled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelledMessage ==
    \A message \in CheckedTradeCancelledMessage :
        LET read == DecodeTradeCancelledMessage(EncodeTradeCancelledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stock Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStockStatusMessage ==
    \A message \in CheckedStockStatusMessage :
        LET read == DecodeStockStatusMessage(EncodeStockStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Equity Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEquityQuoteMessage ==
    \A message \in CheckedEquityQuoteMessage :
        LET read == DecodeEquityQuoteMessage(EncodeEquityQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Body decodes back to what was encoded, and leaves nothing over *)
RoundTripBody ==
    \A message \in CheckedBody :
        LET read == DecodeBody(EncodeBody(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripPacketTail ==
    \A message \in CheckedPacketTail :
        LET read == DecodePacketTail(EncodePacketTail(message), CountPacketBody2(message.packetBody, 0))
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

(* A Business Message is selected by the Msg Type it is written under *)
SelectsBusinessMessage ==
    \A message \in CheckedBusinessMessage :
        LET sent == EncodeBusinessMessage(message)
            read == DecodeBusinessMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Packet Body written out and then looked at is selected by the Msg Type it wrote *)
SelectsPacketBody2 ==
    \A message \in CheckedPacketBody2 :
        LET sent == EncodePacketBody2(message)
            read == DecodePacketBody2(DecodeUIntBE(SubSeq(sent, 3, 3)), CountPacketBody2(message, 0), sent)
        IN  Len(sent) >= 3 /\ read.ok /\ read.value.tag = message.tag

(* Some Packet Body checked is one no named case selects, so the fallback is checked at all *)
FallsPacketBody2 == \E message \in CheckedPacketBody2 : message.tag \notin {HeartbeatBodyCode}

(* Msg Length is written from the bytes it frames *)
FramesHeartbeatBody ==
    \A message \in CheckedHeartbeatBody :
        LET bytes == EncodeHeartbeatBody(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesBody ==
    \A message \in CheckedBody :
        LET bytes == EncodeBody(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Message Length is written from the bytes it frames *)
FramesPacket ==
    \A message \in CheckedPacket :
        LET bytes == EncodePacket(message)
        IN  DecodeUIntLE(SubSeq(bytes, 4, 5)) = Len(bytes) - 5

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

(* Admin Body laid out: what each field holds, and the bytes the model sends it as *)
LaidAdminBody ==
    << [ value |-> [ sourceId  |-> Placed(1, 1),
                     streamId  |-> Placed(2, 2),
                     sequence0 |-> Placed(4, 1),
                     sequence1 |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Admin Body writes every byte where the model places it, and reads it from there *)
LayoutAdminBody ==
    \A at \in DOMAIN LaidAdminBody :
        LET laid == LaidAdminBody[at]
            read == DecodeAdminBody(laid.sent)
        IN  /\ EncodeAdminBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat Body laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeatBody ==
    << [ value |-> [ adminId    |-> Placed(4, 1),
                     hbInterval |-> Placed(5, 2),
                     adminBody  |-> <<LaidAdminBody[1].value, LaidAdminBody[1].value>> ],
         sent  |-> <<22, 0, 48>> \o Placed(4, 3) \o LaidAdminBody[1].sent \o LaidAdminBody[1].sent ] >>

(* Heartbeat Body writes every byte where the model places it, and reads it from there *)
LayoutHeartbeatBody ==
    \A at \in DOMAIN LaidHeartbeatBody :
        LET laid == LaidHeartbeatBody[at]
            read == DecodeHeartbeatBody(laid.sent)
        IN  /\ EncodeHeartbeatBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Business Header laid out: what each field holds, and the bytes the model sends it as *)
LaidBusinessHeader ==
    << [ value |-> [ msgVersion |-> Placed(1, 1),
                     sourceId   |-> Placed(2, 1),
                     streamId   |-> Placed(3, 2),
                     sequence0  |-> Placed(5, 1),
                     sequence1  |-> Placed(6, 4) ],
         sent  |-> Placed(1, 9) ] >>

(* Business Header writes every byte where the model places it, and reads it from there *)
LayoutBusinessHeader ==
    \A at \in DOMAIN LaidBusinessHeader :
        LET laid == LaidBusinessHeader[at]
            read == DecodeBusinessHeader(laid.sent)
        IN  /\ EncodeBusinessHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolStatusMessage ==
    << [ value |-> [ symbol        |-> Placed(1, 12),
                     stockGroup    |-> Placed(13, 1),
                     listingMarket |-> Placed(14, 1),
                     productType   |-> Placed(15, 1),
                     cusip         |-> Placed(16, 12),
                     boardLot      |-> Placed(28, 2),
                     currency      |-> Placed(30, 1),
                     faceValue     |-> Placed(31, 8),
                     lastSale      |-> Placed(39, 8),
                     minPoQty      |-> Placed(47, 4),
                     stockState    |-> Placed(51, 2),
                     testSymbol    |-> Placed(53, 1) ],
         sent  |-> Placed(1, 53) ] >>

(* Symbol Status Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolStatusMessage ==
    \A at \in DOMAIN LaidSymbolStatusMessage :
        LET laid == LaidSymbolStatusMessage[at]
            read == DecodeSymbolStatusMessage(laid.sent)
        IN  /\ EncodeSymbolStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     price                  |-> Placed(13, 8),
                     volume                 |-> Placed(21, 4),
                     buyBrokerNumber        |-> Placed(25, 2),
                     sellBrokerNumber       |-> Placed(27, 2),
                     bypass                 |-> Placed(29, 1),
                     tradeTimeStamp         |-> Placed(30, 4),
                     settlementTerms        |-> Placed(34, 1),
                     crossType              |-> Placed(35, 1),
                     lastSale               |-> Placed(36, 8),
                     openingTrade           |-> Placed(44, 1),
                     isDark                 |-> Placed(45, 1),
                     tradeNumber            |-> Placed(46, 4),
                     tradingSystemTimeStamp |-> Placed(50, 8) ],
         sent  |-> Placed(1, 57) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancelled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelledMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     volume                 |-> Placed(13, 4),
                     price                  |-> Placed(17, 8),
                     buyBrokerNumber        |-> Placed(25, 2),
                     sellBrokerNumber       |-> Placed(27, 2),
                     tradeTimeStamp         |-> Placed(29, 4),
                     lastSale               |-> Placed(33, 8),
                     tradeNumber            |-> Placed(41, 4),
                     tradingSystemTimeStamp |-> Placed(45, 8) ],
         sent  |-> Placed(1, 52) ] >>

(* Trade Cancelled Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelledMessage ==
    \A at \in DOMAIN LaidTradeCancelledMessage :
        LET laid == LaidTradeCancelledMessage[at]
            read == DecodeTradeCancelledMessage(laid.sent)
        IN  /\ EncodeTradeCancelledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStockStatusMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     comment                |-> Placed(13, 40),
                     stockState             |-> Placed(53, 2),
                     tradingSystemTimeStamp |-> Placed(55, 8),
                     resumeTradeTime        |-> Placed(63, 4) ],
         sent  |-> Placed(1, 66) ] >>

(* Stock Status Message writes every byte where the model places it, and reads it from there *)
LayoutStockStatusMessage ==
    \A at \in DOMAIN LaidStockStatusMessage :
        LET laid == LaidStockStatusMessage[at]
            read == DecodeStockStatusMessage(laid.sent)
        IN  /\ EncodeStockStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Equity Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEquityQuoteMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     bidPrice               |-> Placed(13, 8),
                     bidSize                |-> Placed(21, 4),
                     askPrice               |-> Placed(25, 8),
                     askSize                |-> Placed(33, 4),
                     tradingSystemTimeStamp |-> Placed(37, 8) ],
         sent  |-> Placed(1, 44) ] >>

(* Equity Quote Message writes every byte where the model places it, and reads it from there *)
LayoutEquityQuoteMessage ==
    \A at \in DOMAIN LaidEquityQuoteMessage :
        LET laid == LaidEquityQuoteMessage[at]
            read == DecodeEquityQuoteMessage(laid.sent)
        IN  /\ EncodeEquityQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Body laid out: what each field holds, and the bytes the model sends it as *)
LaidBody ==
    LET first ==
            [ businessHeader  |-> LaidBusinessHeader[1].value,
              businessMessage |-> [tag |-> SymbolStatusMessageCode, body |-> LaidSymbolStatusMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<65, 0, 74>> \o LaidBusinessHeader[1].sent \o LaidSymbolStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value]],
         sent  |-> <<69, 0, 115>> \o LaidBusinessHeader[1].sent \o LaidTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeCancelledMessageCode, body |-> LaidTradeCancelledMessage[1].value]],
         sent  |-> <<64, 0, 116>> \o LaidBusinessHeader[1].sent \o LaidTradeCancelledMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> StockStatusMessageCode, body |-> LaidStockStatusMessage[1].value]],
         sent  |-> <<78, 0, 118>> \o LaidBusinessHeader[1].sent \o LaidStockStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> EquityQuoteMessageCode, body |-> LaidEquityQuoteMessage[1].value]],
         sent  |-> <<56, 0, 119>> \o LaidBusinessHeader[1].sent \o LaidEquityQuoteMessage[1].sent ] >>

(* Body writes every byte where the model places it, and reads it from there *)
LayoutBody ==
    \A at \in DOMAIN LaidBody :
        LET laid == LaidBody[at]
            read == DecodeBody(laid.sent)
        IN  /\ EncodeBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacketTail ==
    << [ value |-> [ packetBody |-> [tag |-> HeartbeatBodyCode, body |-> LaidHeartbeatBody[1].value] ],
         count |-> 0,
         sent  |-> LaidHeartbeatBody[1].sent ],
       [ value |-> [ packetBody |-> [tag |-> 74, body |-> [entries |-> <<LaidBody[1].value, LaidBody[2].value>>]] ],
         count |-> 2,
         sent  |-> LaidBody[1].sent \o LaidBody[2].sent ] >>

(* Packet writes every byte where the model places it, and reads it from there *)
LayoutPacketTail ==
    \A at \in DOMAIN LaidPacketTail :
        LET laid == LaidPacketTail[at]
            read == DecodePacketTail(laid.sent, laid.count)
        IN  /\ EncodePacketTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    LET first ==
            [ startOfFrame       |-> Placed(1, 1),
              protocolName       |-> Placed(2, 1),
              protocolVersion    |-> Placed(3, 1),
              sessionId          |-> Placed(6, 4),
              ackRequiredPossDup |-> Placed(10, 1),
              numBody            |-> 11,
              packetTail         |-> [there |-> TRUE, value |-> LaidPacketTail[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 3) \o <<28, 0>> \o Placed(6, 5) \o <<11>> \o LaidPacketTail[1].sent ],
       [ value |-> [first EXCEPT !.packetTail = WithoutPacketTail],
         sent  |-> Placed(1, 3) \o <<6, 0>> \o Placed(6, 5) \o <<11>> ] >>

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

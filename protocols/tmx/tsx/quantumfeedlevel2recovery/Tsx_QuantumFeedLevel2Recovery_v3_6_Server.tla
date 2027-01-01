------------- MODULE Tsx_QuantumFeedLevel2Recovery_v3_6_Server -------------
(***************************************************************************)
(* TMX Group Quantum Feed Level 2 Recovery v3.6                            *)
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
(* Note: Server Body is chosen by the Msg Type each of its messages begins *)
(* with: those 1 bytes are read at offset 2 before one is picked, and each *)
(* message states its own.                                                 *)
(*                                                                         *)
(* Note: Admin Body closes the bytes Msg Length frames, so it is read to   *)
(* the end of them rather than from Num Body, which this record does not   *)
(* read.                                                                   *)
(*                                                                         *)
(* Note: Body closes the bytes Msg Length frames, so it is read to the end *)
(* of them rather than from Num Body, which this record does not read.     *)
(*                                                                         *)
(* Note: Body Message is read where it lies, so the choice it carries is   *)
(* read in the record holding the field it is keyed on.                    *)
(*                                                                         *)
(* Note: Cop Order is written as 15 slots, however many of them the count  *)
(* beside it says are in use.                                              *)
(*                                                                         *)
(* Note: Cop Limit is written as 15 slots, however many of them the count  *)
(* beside it says are in use.                                              *)
(*                                                                         *)
(* Note: Sequence Jump Record closes the bytes Msg Length frames, so it is *)
(* read to the end of them rather than from Num Body, which this record    *)
(* does not read.                                                          *)
(*                                                                         *)
(* Note: Rejected Business Header closes the bytes Msg Length frames, so   *)
(* it is read to the end of them rather than from Num Body, which this     *)
(* record does not read.                                                   *)
(*                                                                         *)
(* Note: Server Body and what follows it are read only when the message    *)
(* runs on past what precedes them.                                        *)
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
(* Login Response, framed by Msg Length                                    *)
(***************************************************************************)

LoginResponse ==
    [ adminId       : Sample(1),
      hbInterval    : Sample(2),
      replayWinSize : Sample(2),
      replayWinNum  : Sample(2),
      replayWin     : Sample(1),
      credits       : Sample(2) ]

EncodeLoginResponseBody(message) ==
    EncodeUIntBE(50, 1)
        \o message.adminId
        \o message.hbInterval
        \o message.replayWinSize
        \o message.replayWinNum
        \o message.replayWin
        \o message.credits

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeLoginResponse(message) ==
    LET body == EncodeLoginResponseBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeLoginResponseBody(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET adminId == ReadBytes(msgType.rest, 1) IN IF ~adminId.ok THEN Fail ELSE
    LET hbInterval == ReadBytes(adminId.rest, 2) IN IF ~hbInterval.ok THEN Fail ELSE
    LET replayWinSize == ReadBytes(hbInterval.rest, 2) IN IF ~replayWinSize.ok THEN Fail ELSE
    LET replayWinNum == ReadBytes(replayWinSize.rest, 2) IN IF ~replayWinNum.ok THEN Fail ELSE
    LET replayWin == ReadBytes(replayWinNum.rest, 1) IN IF ~replayWin.ok THEN Fail ELSE
    LET credits == ReadBytes(replayWin.rest, 2) IN IF ~credits.ok THEN Fail ELSE
    Ok([ adminId       |-> adminId.value,
         hbInterval    |-> hbInterval.value,
         replayWinSize |-> replayWinSize.value,
         replayWinNum  |-> replayWinNum.value,
         replayWin     |-> replayWin.value,
         credits       |-> credits.value ], credits.rest)

DecodeLoginResponse(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeLoginResponseBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroLoginResponse ==
    [ adminId       |-> [i \in 1 .. 1 |-> 0],
      hbInterval    |-> [i \in 1 .. 2 |-> 0],
      replayWinSize |-> [i \in 1 .. 2 |-> 0],
      replayWinNum  |-> [i \in 1 .. 2 |-> 0],
      replayWin     |-> [i \in 1 .. 1 |-> 0],
      credits       |-> [i \in 1 .. 2 |-> 0] ]

(* Login Response at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponse ==
    { ZeroLoginResponse }
        \cup { [ZeroLoginResponse EXCEPT !.adminId = one] : one \in Sample(1) }
        \cup { [ZeroLoginResponse EXCEPT !.hbInterval = one] : one \in Sample(2) }
        \cup { [ZeroLoginResponse EXCEPT !.replayWinSize = one] : one \in Sample(2) }
        \cup { [ZeroLoginResponse EXCEPT !.replayWinNum = one] : one \in Sample(2) }
        \cup { [ZeroLoginResponse EXCEPT !.replayWin = one] : one \in Sample(1) }
        \cup { [ZeroLoginResponse EXCEPT !.credits = one] : one \in Sample(2) }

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
(* Symbol Status Message: 66 bytes                                         *)
(***************************************************************************)

SymbolStatusMessage ==
    [ symbol              : Sample(12),
      stockGroup          : Sample(1),
      cusip               : Sample(12),
      boardLot            : Sample(2),
      currency            : Sample(1),
      faceValue           : Sample(8),
      lastSale            : Sample(8),
      listingMarket       : Sample(1),
      productType         : Sample(1),
      buyMaximumQuantity  : Sample(4),
      buyMinimumQuantity  : Sample(4),
      sellMaximumQuantity : Sample(4),
      sellMinimumQuantity : Sample(4),
      stockState          : Sample(2),
      testSymbol          : Sample(1),
      mocEligible         : Sample(1) ]

EncodeSymbolStatusMessage(message) ==
    message.symbol
        \o message.stockGroup
        \o message.cusip
        \o message.boardLot
        \o message.currency
        \o message.faceValue
        \o message.lastSale
        \o message.listingMarket
        \o message.productType
        \o message.buyMaximumQuantity
        \o message.buyMinimumQuantity
        \o message.sellMaximumQuantity
        \o message.sellMinimumQuantity
        \o message.stockState
        \o message.testSymbol
        \o message.mocEligible

DecodeSymbolStatusMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET stockGroup == ReadBytes(symbol.rest, 1) IN IF ~stockGroup.ok THEN Fail ELSE
    LET cusip == ReadBytes(stockGroup.rest, 12) IN IF ~cusip.ok THEN Fail ELSE
    LET boardLot == ReadBytes(cusip.rest, 2) IN IF ~boardLot.ok THEN Fail ELSE
    LET currency == ReadBytes(boardLot.rest, 1) IN IF ~currency.ok THEN Fail ELSE
    LET faceValue == ReadBytes(currency.rest, 8) IN IF ~faceValue.ok THEN Fail ELSE
    LET lastSale == ReadBytes(faceValue.rest, 8) IN IF ~lastSale.ok THEN Fail ELSE
    LET listingMarket == ReadBytes(lastSale.rest, 1) IN IF ~listingMarket.ok THEN Fail ELSE
    LET productType == ReadBytes(listingMarket.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET buyMaximumQuantity == ReadBytes(productType.rest, 4) IN IF ~buyMaximumQuantity.ok THEN Fail ELSE
    LET buyMinimumQuantity == ReadBytes(buyMaximumQuantity.rest, 4) IN IF ~buyMinimumQuantity.ok THEN Fail ELSE
    LET sellMaximumQuantity == ReadBytes(buyMinimumQuantity.rest, 4) IN IF ~sellMaximumQuantity.ok THEN Fail ELSE
    LET sellMinimumQuantity == ReadBytes(sellMaximumQuantity.rest, 4) IN IF ~sellMinimumQuantity.ok THEN Fail ELSE
    LET stockState == ReadBytes(sellMinimumQuantity.rest, 2) IN IF ~stockState.ok THEN Fail ELSE
    LET testSymbol == ReadBytes(stockState.rest, 1) IN IF ~testSymbol.ok THEN Fail ELSE
    LET mocEligible == ReadBytes(testSymbol.rest, 1) IN IF ~mocEligible.ok THEN Fail ELSE
    Ok([ symbol              |-> symbol.value,
         stockGroup          |-> stockGroup.value,
         cusip               |-> cusip.value,
         boardLot            |-> boardLot.value,
         currency            |-> currency.value,
         faceValue           |-> faceValue.value,
         lastSale            |-> lastSale.value,
         listingMarket       |-> listingMarket.value,
         productType         |-> productType.value,
         buyMaximumQuantity  |-> buyMaximumQuantity.value,
         buyMinimumQuantity  |-> buyMinimumQuantity.value,
         sellMaximumQuantity |-> sellMaximumQuantity.value,
         sellMinimumQuantity |-> sellMinimumQuantity.value,
         stockState          |-> stockState.value,
         testSymbol          |-> testSymbol.value,
         mocEligible         |-> mocEligible.value ], mocEligible.rest)

ZeroSymbolStatusMessage ==
    [ symbol              |-> [i \in 1 .. 12 |-> 0],
      stockGroup          |-> [i \in 1 .. 1 |-> 0],
      cusip               |-> [i \in 1 .. 12 |-> 0],
      boardLot            |-> [i \in 1 .. 2 |-> 0],
      currency            |-> [i \in 1 .. 1 |-> 0],
      faceValue           |-> [i \in 1 .. 8 |-> 0],
      lastSale            |-> [i \in 1 .. 8 |-> 0],
      listingMarket       |-> [i \in 1 .. 1 |-> 0],
      productType         |-> [i \in 1 .. 1 |-> 0],
      buyMaximumQuantity  |-> [i \in 1 .. 4 |-> 0],
      buyMinimumQuantity  |-> [i \in 1 .. 4 |-> 0],
      sellMaximumQuantity |-> [i \in 1 .. 4 |-> 0],
      sellMinimumQuantity |-> [i \in 1 .. 4 |-> 0],
      stockState          |-> [i \in 1 .. 2 |-> 0],
      testSymbol          |-> [i \in 1 .. 1 |-> 0],
      mocEligible         |-> [i \in 1 .. 1 |-> 0] ]

(* Symbol Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolStatusMessage ==
    { ZeroSymbolStatusMessage }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.stockGroup = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.cusip = one] : one \in Sample(12) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.boardLot = one] : one \in Sample(2) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.currency = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.faceValue = one] : one \in Sample(8) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.lastSale = one] : one \in Sample(8) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.listingMarket = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.buyMaximumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.buyMinimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.sellMaximumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.sellMinimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.stockState = one] : one \in Sample(2) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.testSymbol = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStatusMessage EXCEPT !.mocEligible = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Book Message: 43 bytes                                            *)
(***************************************************************************)

OrderBookMessage ==
    [ symbol            : Sample(12),
      brokerNumber      : Sample(2),
      orderSide         : Sample(1),
      orderId           : Sample(8),
      orderPrice        : Sample(8),
      volume            : Sample(4),
      priorityTimeStamp : Sample(8) ]

EncodeOrderBookMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.orderPrice
        \o message.volume
        \o message.priorityTimeStamp

DecodeOrderBookMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderPrice == ReadBytes(orderId.rest, 8) IN IF ~orderPrice.ok THEN Fail ELSE
    LET volume == ReadBytes(orderPrice.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET priorityTimeStamp == ReadBytes(volume.rest, 8) IN IF ~priorityTimeStamp.ok THEN Fail ELSE
    Ok([ symbol            |-> symbol.value,
         brokerNumber      |-> brokerNumber.value,
         orderSide         |-> orderSide.value,
         orderId           |-> orderId.value,
         orderPrice        |-> orderPrice.value,
         volume            |-> volume.value,
         priorityTimeStamp |-> priorityTimeStamp.value ], priorityTimeStamp.rest)

ZeroOrderBookMessage ==
    [ symbol            |-> [i \in 1 .. 12 |-> 0],
      brokerNumber      |-> [i \in 1 .. 2 |-> 0],
      orderSide         |-> [i \in 1 .. 1 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      orderPrice        |-> [i \in 1 .. 8 |-> 0],
      volume            |-> [i \in 1 .. 4 |-> 0],
      priorityTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Book Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookMessage ==
    { ZeroOrderBookMessage }
        \cup { [ZeroOrderBookMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderBookMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderBookMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookMessage EXCEPT !.orderPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookMessage EXCEPT !.priorityTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Book Terms Message: 49 bytes                                      *)
(***************************************************************************)

OrderBookTermsMessage ==
    [ symbol            : Sample(12),
      brokerNumber      : Sample(2),
      orderSide         : Sample(1),
      orderId           : Sample(8),
      price             : Sample(8),
      volume            : Sample(4),
      nonResident       : Sample(1),
      settlementTerms   : Sample(1),
      settlementDate    : Sample(4),
      priorityTimeStamp : Sample(8) ]

EncodeOrderBookTermsMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.nonResident
        \o message.settlementTerms
        \o message.settlementDate
        \o message.priorityTimeStamp

DecodeOrderBookTermsMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET nonResident == ReadBytes(volume.rest, 1) IN IF ~nonResident.ok THEN Fail ELSE
    LET settlementTerms == ReadBytes(nonResident.rest, 1) IN IF ~settlementTerms.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(settlementTerms.rest, 4) IN IF ~settlementDate.ok THEN Fail ELSE
    LET priorityTimeStamp == ReadBytes(settlementDate.rest, 8) IN IF ~priorityTimeStamp.ok THEN Fail ELSE
    Ok([ symbol            |-> symbol.value,
         brokerNumber      |-> brokerNumber.value,
         orderSide         |-> orderSide.value,
         orderId           |-> orderId.value,
         price             |-> price.value,
         volume            |-> volume.value,
         nonResident       |-> nonResident.value,
         settlementTerms   |-> settlementTerms.value,
         settlementDate    |-> settlementDate.value,
         priorityTimeStamp |-> priorityTimeStamp.value ], priorityTimeStamp.rest)

ZeroOrderBookTermsMessage ==
    [ symbol            |-> [i \in 1 .. 12 |-> 0],
      brokerNumber      |-> [i \in 1 .. 2 |-> 0],
      orderSide         |-> [i \in 1 .. 1 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      price             |-> [i \in 1 .. 8 |-> 0],
      volume            |-> [i \in 1 .. 4 |-> 0],
      nonResident       |-> [i \in 1 .. 1 |-> 0],
      settlementTerms   |-> [i \in 1 .. 1 |-> 0],
      settlementDate    |-> [i \in 1 .. 4 |-> 0],
      priorityTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Book Terms Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookTermsMessage ==
    { ZeroOrderBookTermsMessage }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.nonResident = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.settlementTerms = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.settlementDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookTermsMessage EXCEPT !.priorityTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Cop Order: 10 bytes                                                     *)
(***************************************************************************)

CopOrder ==
    [ brokerNumber : Sample(2),
      orderId      : Sample(8) ]

EncodeCopOrder(message) ==
    message.brokerNumber
        \o message.orderId

DecodeCopOrder(bytes) ==
    LET brokerNumber == ReadBytes(bytes, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderId == ReadBytes(brokerNumber.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ brokerNumber |-> brokerNumber.value,
         orderId      |-> orderId.value ], orderId.rest)

ZeroCopOrder ==
    [ brokerNumber |-> [i \in 1 .. 2 |-> 0],
      orderId      |-> [i \in 1 .. 8 |-> 0] ]

(* Cop Order at zero, then each field in turn at the values it is checked at *)
CheckedCopOrder ==
    { ZeroCopOrder }
        \cup { [ZeroCopOrder EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroCopOrder EXCEPT !.orderId = one] : one \in Sample(8) }

(* A run of Cop Order, written one after another *)
RECURSIVE EncodeCopOrderList(_)
EncodeCopOrderList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCopOrder(Head(messages)) \o EncodeCopOrderList(Tail(messages))

(* As many Cop Order as the field that counts them says *)
RECURSIVE ReadCopOrderList(_, _)
ReadCopOrderList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCopOrder(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCopOrderList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cop Order of each kind, for the lists that carry them *)
OneCopOrder == { ZeroCopOrder }

(* The 15 slots a run of Cop Order is written as, whatever the field beside it says are in use *)
SlotsCopOrder == { [i \in 1 .. 15 |-> one] : one \in OneCopOrder }

(***************************************************************************)
(* Assign Cop Orders Message                                               *)
(***************************************************************************)

AssignCopOrdersMessage ==
    [ symbol                 : Sample(12),
      calculatedOpeningPrice : Sample(8),
      orderSide              : Sample(1),
      copOrder               : SlotsCopOrder,
      tradingSystemTimeStamp : Sample(8) ]

EncodeAssignCopOrdersMessage(message) ==
    message.symbol
        \o message.calculatedOpeningPrice
        \o message.orderSide
        \o EncodeCopOrderList(message.copOrder)
        \o message.tradingSystemTimeStamp

DecodeAssignCopOrdersMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET calculatedOpeningPrice == ReadBytes(symbol.rest, 8) IN IF ~calculatedOpeningPrice.ok THEN Fail ELSE
    LET orderSide == ReadBytes(calculatedOpeningPrice.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET copOrder == ReadCopOrderList(orderSide.rest, 15) IN IF ~copOrder.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(copOrder.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         calculatedOpeningPrice |-> calculatedOpeningPrice.value,
         orderSide              |-> orderSide.value,
         copOrder               |-> copOrder.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroAssignCopOrdersMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      calculatedOpeningPrice |-> [i \in 1 .. 8 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      copOrder               |-> [i \in 1 .. 15 |-> ZeroCopOrder],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Assign Cop Orders Message at zero, then each field in turn at the values it is checked at *)
CheckedAssignCopOrdersMessage ==
    { ZeroAssignCopOrdersMessage }
        \cup { [ZeroAssignCopOrdersMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroAssignCopOrdersMessage EXCEPT !.calculatedOpeningPrice = one] : one \in Sample(8) }
        \cup { [ZeroAssignCopOrdersMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroAssignCopOrdersMessage EXCEPT !.copOrder = one] : one \in SlotsCopOrder }
        \cup { [ZeroAssignCopOrdersMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Assign Cop No Orders Message: 28 bytes                                  *)
(***************************************************************************)

AssignCopNoOrdersMessage ==
    [ symbol                 : Sample(12),
      calculatedOpeningPrice : Sample(8),
      tradingSystemTimeStamp : Sample(8) ]

EncodeAssignCopNoOrdersMessage(message) ==
    message.symbol
        \o message.calculatedOpeningPrice
        \o message.tradingSystemTimeStamp

DecodeAssignCopNoOrdersMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET calculatedOpeningPrice == ReadBytes(symbol.rest, 8) IN IF ~calculatedOpeningPrice.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(calculatedOpeningPrice.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         calculatedOpeningPrice |-> calculatedOpeningPrice.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroAssignCopNoOrdersMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      calculatedOpeningPrice |-> [i \in 1 .. 8 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Assign Cop No Orders Message at zero, then each field in turn at the values it is checked at *)
CheckedAssignCopNoOrdersMessage ==
    { ZeroAssignCopNoOrdersMessage }
        \cup { [ZeroAssignCopNoOrdersMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroAssignCopNoOrdersMessage EXCEPT !.calculatedOpeningPrice = one] : one \in Sample(8) }
        \cup { [ZeroAssignCopNoOrdersMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Cop Limit: 18 bytes                                                     *)
(***************************************************************************)

CopLimit ==
    [ brokerNumber : Sample(2),
      orderId      : Sample(8),
      price        : Sample(8) ]

EncodeCopLimit(message) ==
    message.brokerNumber
        \o message.orderId
        \o message.price

DecodeCopLimit(bytes) ==
    LET brokerNumber == ReadBytes(bytes, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderId == ReadBytes(brokerNumber.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ brokerNumber |-> brokerNumber.value,
         orderId      |-> orderId.value,
         price        |-> price.value ], price.rest)

ZeroCopLimit ==
    [ brokerNumber |-> [i \in 1 .. 2 |-> 0],
      orderId      |-> [i \in 1 .. 8 |-> 0],
      price        |-> [i \in 1 .. 8 |-> 0] ]

(* Cop Limit at zero, then each field in turn at the values it is checked at *)
CheckedCopLimit ==
    { ZeroCopLimit }
        \cup { [ZeroCopLimit EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroCopLimit EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroCopLimit EXCEPT !.price = one] : one \in Sample(8) }

(* A run of Cop Limit, written one after another *)
RECURSIVE EncodeCopLimitList(_)
EncodeCopLimitList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCopLimit(Head(messages)) \o EncodeCopLimitList(Tail(messages))

(* As many Cop Limit as the field that counts them says *)
RECURSIVE ReadCopLimitList(_, _)
ReadCopLimitList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCopLimit(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCopLimitList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cop Limit of each kind, for the lists that carry them *)
OneCopLimit == { ZeroCopLimit }

(* The 15 slots a run of Cop Limit is written as, whatever the field beside it says are in use *)
SlotsCopLimit == { [i \in 1 .. 15 |-> one] : one \in OneCopLimit }

(***************************************************************************)
(* Assign Limit Message                                                    *)
(***************************************************************************)

AssignLimitMessage ==
    [ symbol                 : Sample(12),
      calculatedOpeningPrice : Sample(8),
      orderSide              : Sample(1),
      copLimit               : SlotsCopLimit,
      tradingSystemTimeStamp : Sample(8) ]

EncodeAssignLimitMessage(message) ==
    message.symbol
        \o message.calculatedOpeningPrice
        \o message.orderSide
        \o EncodeCopLimitList(message.copLimit)
        \o message.tradingSystemTimeStamp

DecodeAssignLimitMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET calculatedOpeningPrice == ReadBytes(symbol.rest, 8) IN IF ~calculatedOpeningPrice.ok THEN Fail ELSE
    LET orderSide == ReadBytes(calculatedOpeningPrice.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET copLimit == ReadCopLimitList(orderSide.rest, 15) IN IF ~copLimit.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(copLimit.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         calculatedOpeningPrice |-> calculatedOpeningPrice.value,
         orderSide              |-> orderSide.value,
         copLimit               |-> copLimit.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroAssignLimitMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      calculatedOpeningPrice |-> [i \in 1 .. 8 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      copLimit               |-> [i \in 1 .. 15 |-> ZeroCopLimit],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Assign Limit Message at zero, then each field in turn at the values it is checked at *)
CheckedAssignLimitMessage ==
    { ZeroAssignLimitMessage }
        \cup { [ZeroAssignLimitMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroAssignLimitMessage EXCEPT !.calculatedOpeningPrice = one] : one \in Sample(8) }
        \cup { [ZeroAssignLimitMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroAssignLimitMessage EXCEPT !.copLimit = one] : one \in SlotsCopLimit }
        \cup { [ZeroAssignLimitMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Market State Update Message: 10 bytes                                   *)
(***************************************************************************)

MarketStateUpdateMessage ==
    [ marketState            : Sample(1),
      stockGroup             : Sample(1),
      tradingSystemTimeStamp : Sample(8) ]

EncodeMarketStateUpdateMessage(message) ==
    message.marketState
        \o message.stockGroup
        \o message.tradingSystemTimeStamp

DecodeMarketStateUpdateMessage(bytes) ==
    LET marketState == ReadBytes(bytes, 1) IN IF ~marketState.ok THEN Fail ELSE
    LET stockGroup == ReadBytes(marketState.rest, 1) IN IF ~stockGroup.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(stockGroup.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ marketState            |-> marketState.value,
         stockGroup             |-> stockGroup.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroMarketStateUpdateMessage ==
    [ marketState            |-> [i \in 1 .. 1 |-> 0],
      stockGroup             |-> [i \in 1 .. 1 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Market State Update Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStateUpdateMessage ==
    { ZeroMarketStateUpdateMessage }
        \cup { [ZeroMarketStateUpdateMessage EXCEPT !.marketState = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateUpdateMessage EXCEPT !.stockGroup = one] : one \in Sample(1) }
        \cup { [ZeroMarketStateUpdateMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Moc Imbalance Message: 62 bytes                                         *)
(***************************************************************************)

MocImbalanceMessage ==
    [ symbol                     : Sample(12),
      imbalanceSide              : Sample(1),
      imbalanceVolume            : Sample(4),
      tradingSystemTimeStamp     : Sample(8),
      imbalanceReferencePrice    : Sample(8),
      pairedVolume               : Sample(4),
      marketOrderImbalanceVolume : Sample(4),
      marketOrderImbalanceSide   : Sample(1),
      nearIndicativeClosingPrice : Sample(8),
      farIndicativeClosingPrice  : Sample(8),
      priceVariation             : Sample(4) ]

EncodeMocImbalanceMessage(message) ==
    message.symbol
        \o message.imbalanceSide
        \o message.imbalanceVolume
        \o message.tradingSystemTimeStamp
        \o message.imbalanceReferencePrice
        \o message.pairedVolume
        \o message.marketOrderImbalanceVolume
        \o message.marketOrderImbalanceSide
        \o message.nearIndicativeClosingPrice
        \o message.farIndicativeClosingPrice
        \o message.priceVariation

DecodeMocImbalanceMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET imbalanceSide == ReadBytes(symbol.rest, 1) IN IF ~imbalanceSide.ok THEN Fail ELSE
    LET imbalanceVolume == ReadBytes(imbalanceSide.rest, 4) IN IF ~imbalanceVolume.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(imbalanceVolume.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    LET imbalanceReferencePrice == ReadBytes(tradingSystemTimeStamp.rest, 8) IN IF ~imbalanceReferencePrice.ok THEN Fail ELSE
    LET pairedVolume == ReadBytes(imbalanceReferencePrice.rest, 4) IN IF ~pairedVolume.ok THEN Fail ELSE
    LET marketOrderImbalanceVolume == ReadBytes(pairedVolume.rest, 4) IN IF ~marketOrderImbalanceVolume.ok THEN Fail ELSE
    LET marketOrderImbalanceSide == ReadBytes(marketOrderImbalanceVolume.rest, 1) IN IF ~marketOrderImbalanceSide.ok THEN Fail ELSE
    LET nearIndicativeClosingPrice == ReadBytes(marketOrderImbalanceSide.rest, 8) IN IF ~nearIndicativeClosingPrice.ok THEN Fail ELSE
    LET farIndicativeClosingPrice == ReadBytes(nearIndicativeClosingPrice.rest, 8) IN IF ~farIndicativeClosingPrice.ok THEN Fail ELSE
    LET priceVariation == ReadBytes(farIndicativeClosingPrice.rest, 4) IN IF ~priceVariation.ok THEN Fail ELSE
    Ok([ symbol                     |-> symbol.value,
         imbalanceSide              |-> imbalanceSide.value,
         imbalanceVolume            |-> imbalanceVolume.value,
         tradingSystemTimeStamp     |-> tradingSystemTimeStamp.value,
         imbalanceReferencePrice    |-> imbalanceReferencePrice.value,
         pairedVolume               |-> pairedVolume.value,
         marketOrderImbalanceVolume |-> marketOrderImbalanceVolume.value,
         marketOrderImbalanceSide   |-> marketOrderImbalanceSide.value,
         nearIndicativeClosingPrice |-> nearIndicativeClosingPrice.value,
         farIndicativeClosingPrice  |-> farIndicativeClosingPrice.value,
         priceVariation             |-> priceVariation.value ], priceVariation.rest)

ZeroMocImbalanceMessage ==
    [ symbol                     |-> [i \in 1 .. 12 |-> 0],
      imbalanceSide              |-> [i \in 1 .. 1 |-> 0],
      imbalanceVolume            |-> [i \in 1 .. 4 |-> 0],
      tradingSystemTimeStamp     |-> [i \in 1 .. 8 |-> 0],
      imbalanceReferencePrice    |-> [i \in 1 .. 8 |-> 0],
      pairedVolume               |-> [i \in 1 .. 4 |-> 0],
      marketOrderImbalanceVolume |-> [i \in 1 .. 4 |-> 0],
      marketOrderImbalanceSide   |-> [i \in 1 .. 1 |-> 0],
      nearIndicativeClosingPrice |-> [i \in 1 .. 8 |-> 0],
      farIndicativeClosingPrice  |-> [i \in 1 .. 8 |-> 0],
      priceVariation             |-> [i \in 1 .. 4 |-> 0] ]

(* Moc Imbalance Message at zero, then each field in turn at the values it is checked at *)
CheckedMocImbalanceMessage ==
    { ZeroMocImbalanceMessage }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.imbalanceSide = one] : one \in Sample(1) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.imbalanceVolume = one] : one \in Sample(4) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.imbalanceReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.pairedVolume = one] : one \in Sample(4) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.marketOrderImbalanceVolume = one] : one \in Sample(4) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.marketOrderImbalanceSide = one] : one \in Sample(1) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.nearIndicativeClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.farIndicativeClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroMocImbalanceMessage EXCEPT !.priceVariation = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Booked Message: 51 bytes                                          *)
(***************************************************************************)

OrderBookedMessage ==
    [ symbol                 : Sample(12),
      brokerNumber           : Sample(2),
      orderSide              : Sample(1),
      orderId                : Sample(8),
      orderPrice             : Sample(8),
      volume                 : Sample(4),
      priorityTimeStamp      : Sample(8),
      tradingSystemTimeStamp : Sample(8) ]

EncodeOrderBookedMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.orderPrice
        \o message.volume
        \o message.priorityTimeStamp
        \o message.tradingSystemTimeStamp

DecodeOrderBookedMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderPrice == ReadBytes(orderId.rest, 8) IN IF ~orderPrice.ok THEN Fail ELSE
    LET volume == ReadBytes(orderPrice.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET priorityTimeStamp == ReadBytes(volume.rest, 8) IN IF ~priorityTimeStamp.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(priorityTimeStamp.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         brokerNumber           |-> brokerNumber.value,
         orderSide              |-> orderSide.value,
         orderId                |-> orderId.value,
         orderPrice             |-> orderPrice.value,
         volume                 |-> volume.value,
         priorityTimeStamp      |-> priorityTimeStamp.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroOrderBookedMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      brokerNumber           |-> [i \in 1 .. 2 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      orderPrice             |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      priorityTimeStamp      |-> [i \in 1 .. 8 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Booked Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookedMessage ==
    { ZeroOrderBookedMessage }
        \cup { [ZeroOrderBookedMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderBookedMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderBookedMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookedMessage EXCEPT !.orderPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookedMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookedMessage EXCEPT !.priorityTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookedMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Booked Terms Message: 57 bytes                                    *)
(***************************************************************************)

OrderBookedTermsMessage ==
    [ symbol                 : Sample(12),
      brokerNumber           : Sample(2),
      orderSide              : Sample(1),
      orderId                : Sample(8),
      price                  : Sample(8),
      volume                 : Sample(4),
      nonResident            : Sample(1),
      settlementTerms        : Sample(1),
      settlementDate         : Sample(4),
      priorityTimeStamp      : Sample(8),
      tradingSystemTimeStamp : Sample(8) ]

EncodeOrderBookedTermsMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.nonResident
        \o message.settlementTerms
        \o message.settlementDate
        \o message.priorityTimeStamp
        \o message.tradingSystemTimeStamp

DecodeOrderBookedTermsMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET nonResident == ReadBytes(volume.rest, 1) IN IF ~nonResident.ok THEN Fail ELSE
    LET settlementTerms == ReadBytes(nonResident.rest, 1) IN IF ~settlementTerms.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(settlementTerms.rest, 4) IN IF ~settlementDate.ok THEN Fail ELSE
    LET priorityTimeStamp == ReadBytes(settlementDate.rest, 8) IN IF ~priorityTimeStamp.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(priorityTimeStamp.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         brokerNumber           |-> brokerNumber.value,
         orderSide              |-> orderSide.value,
         orderId                |-> orderId.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         nonResident            |-> nonResident.value,
         settlementTerms        |-> settlementTerms.value,
         settlementDate         |-> settlementDate.value,
         priorityTimeStamp      |-> priorityTimeStamp.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroOrderBookedTermsMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      brokerNumber           |-> [i \in 1 .. 2 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      nonResident            |-> [i \in 1 .. 1 |-> 0],
      settlementTerms        |-> [i \in 1 .. 1 |-> 0],
      settlementDate         |-> [i \in 1 .. 4 |-> 0],
      priorityTimeStamp      |-> [i \in 1 .. 8 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Booked Terms Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookedTermsMessage ==
    { ZeroOrderBookedTermsMessage }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.nonResident = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.settlementTerms = one] : one \in Sample(1) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.settlementDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.priorityTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookedTermsMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Cancelled Message: 31 bytes                                       *)
(***************************************************************************)

OrderCancelledMessage ==
    [ symbol                 : Sample(12),
      brokerNumber           : Sample(2),
      orderSide              : Sample(1),
      orderId                : Sample(8),
      tradingSystemTimeStamp : Sample(8) ]

EncodeOrderCancelledMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.tradingSystemTimeStamp

DecodeOrderCancelledMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(orderId.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         brokerNumber           |-> brokerNumber.value,
         orderSide              |-> orderSide.value,
         orderId                |-> orderId.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroOrderCancelledMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      brokerNumber           |-> [i \in 1 .. 2 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancelled Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelledMessage ==
    { ZeroOrderCancelledMessage }
        \cup { [ZeroOrderCancelledMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelledMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelledMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelledMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelledMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Cancelled Terms Message: 31 bytes                                 *)
(***************************************************************************)

OrderCancelledTermsMessage ==
    [ symbol                 : Sample(12),
      brokerNumber           : Sample(2),
      orderSide              : Sample(1),
      orderId                : Sample(8),
      tradingSystemTimeStamp : Sample(8) ]

EncodeOrderCancelledTermsMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.tradingSystemTimeStamp

DecodeOrderCancelledTermsMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(orderId.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         brokerNumber           |-> brokerNumber.value,
         orderSide              |-> orderSide.value,
         orderId                |-> orderId.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroOrderCancelledTermsMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      brokerNumber           |-> [i \in 1 .. 2 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancelled Terms Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelledTermsMessage ==
    { ZeroOrderCancelledTermsMessage }
        \cup { [ZeroOrderCancelledTermsMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderCancelledTermsMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelledTermsMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderCancelledTermsMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelledTermsMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Price Time Assigned Message: 51 bytes                             *)
(***************************************************************************)

OrderPriceTimeAssignedMessage ==
    [ symbol                 : Sample(12),
      brokerNumber           : Sample(2),
      orderSide              : Sample(1),
      orderId                : Sample(8),
      price                  : Sample(8),
      volume                 : Sample(4),
      priorityTimeStamp      : Sample(8),
      tradingSystemTimeStamp : Sample(8) ]

EncodeOrderPriceTimeAssignedMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.priorityTimeStamp
        \o message.tradingSystemTimeStamp

DecodeOrderPriceTimeAssignedMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET priorityTimeStamp == ReadBytes(volume.rest, 8) IN IF ~priorityTimeStamp.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(priorityTimeStamp.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         brokerNumber           |-> brokerNumber.value,
         orderSide              |-> orderSide.value,
         orderId                |-> orderId.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         priorityTimeStamp      |-> priorityTimeStamp.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroOrderPriceTimeAssignedMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      brokerNumber           |-> [i \in 1 .. 2 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      priorityTimeStamp      |-> [i \in 1 .. 8 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Price Time Assigned Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderPriceTimeAssignedMessage ==
    { ZeroOrderPriceTimeAssignedMessage }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.priorityTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriceTimeAssignedMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Price Time Assigned Terms Message: 51 bytes                       *)
(***************************************************************************)

OrderPriceTimeAssignedTermsMessage ==
    [ symbol                 : Sample(12),
      brokerNumber           : Sample(2),
      orderSide              : Sample(1),
      orderId                : Sample(8),
      price                  : Sample(8),
      volume                 : Sample(4),
      priorityTimeStamp      : Sample(8),
      tradingSystemTimeStamp : Sample(8) ]

EncodeOrderPriceTimeAssignedTermsMessage(message) ==
    message.symbol
        \o message.brokerNumber
        \o message.orderSide
        \o message.orderId
        \o message.price
        \o message.volume
        \o message.priorityTimeStamp
        \o message.tradingSystemTimeStamp

DecodeOrderPriceTimeAssignedTermsMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET brokerNumber == ReadBytes(symbol.rest, 2) IN IF ~brokerNumber.ok THEN Fail ELSE
    LET orderSide == ReadBytes(brokerNumber.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderId == ReadBytes(orderSide.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET price == ReadBytes(orderId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET priorityTimeStamp == ReadBytes(volume.rest, 8) IN IF ~priorityTimeStamp.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(priorityTimeStamp.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         brokerNumber           |-> brokerNumber.value,
         orderSide              |-> orderSide.value,
         orderId                |-> orderId.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         priorityTimeStamp      |-> priorityTimeStamp.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroOrderPriceTimeAssignedTermsMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      brokerNumber           |-> [i \in 1 .. 2 |-> 0],
      orderSide              |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      priorityTimeStamp      |-> [i \in 1 .. 8 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Order Price Time Assigned Terms Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderPriceTimeAssignedTermsMessage ==
    { ZeroOrderPriceTimeAssignedTermsMessage }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.brokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.priorityTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriceTimeAssignedTermsMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Stock Status Message: 64 bytes                                          *)
(***************************************************************************)

StockStatusMessage ==
    [ symbol                 : Sample(12),
      comment                : Sample(40),
      stockState             : Sample(2),
      tradingSystemTimeStamp : Sample(8),
      listingMarket          : Sample(1),
      productType            : Sample(1) ]

EncodeStockStatusMessage(message) ==
    message.symbol
        \o message.comment
        \o message.stockState
        \o message.tradingSystemTimeStamp
        \o message.listingMarket
        \o message.productType

DecodeStockStatusMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET comment == ReadBytes(symbol.rest, 40) IN IF ~comment.ok THEN Fail ELSE
    LET stockState == ReadBytes(comment.rest, 2) IN IF ~stockState.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(stockState.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    LET listingMarket == ReadBytes(tradingSystemTimeStamp.rest, 1) IN IF ~listingMarket.ok THEN Fail ELSE
    LET productType == ReadBytes(listingMarket.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         comment                |-> comment.value,
         stockState             |-> stockState.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value,
         listingMarket          |-> listingMarket.value,
         productType            |-> productType.value ], productType.rest)

ZeroStockStatusMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      comment                |-> [i \in 1 .. 40 |-> 0],
      stockState             |-> [i \in 1 .. 2 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0],
      listingMarket          |-> [i \in 1 .. 1 |-> 0],
      productType            |-> [i \in 1 .. 1 |-> 0] ]

(* Stock Status Message at zero, then each field in turn at the values it is checked at *)
CheckedStockStatusMessage ==
    { ZeroStockStatusMessage }
        \cup { [ZeroStockStatusMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroStockStatusMessage EXCEPT !.comment = one] : one \in Sample(40) }
        \cup { [ZeroStockStatusMessage EXCEPT !.stockState = one] : one \in Sample(2) }
        \cup { [ZeroStockStatusMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroStockStatusMessage EXCEPT !.listingMarket = one] : one \in Sample(1) }
        \cup { [ZeroStockStatusMessage EXCEPT !.productType = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Report Message: 79 bytes                                          *)
(***************************************************************************)

TradeReportMessage ==
    [ symbol                 : Sample(12),
      tradeNumber            : Sample(4),
      price                  : Sample(8),
      volume                 : Sample(4),
      buyBrokerNumber        : Sample(2),
      buyOrderId             : Sample(8),
      buyDisplayVolume       : Sample(4),
      sellBrokerNumber       : Sample(2),
      sellOrderId            : Sample(8),
      sellDisplayVolume      : Sample(4),
      bypass                 : Sample(1),
      tradeTimeStamp         : Sample(4),
      crossType              : Sample(1),
      tradingSystemTimeStamp : Sample(8),
      listingMarket          : Sample(1),
      productType            : Sample(1),
      tradeDate              : Sample(4),
      isMidOnly              : Sample(1),
      isDark                 : Sample(1),
      isConditional          : Sample(1) ]

EncodeTradeReportMessage(message) ==
    message.symbol
        \o message.tradeNumber
        \o message.price
        \o message.volume
        \o message.buyBrokerNumber
        \o message.buyOrderId
        \o message.buyDisplayVolume
        \o message.sellBrokerNumber
        \o message.sellOrderId
        \o message.sellDisplayVolume
        \o message.bypass
        \o message.tradeTimeStamp
        \o message.crossType
        \o message.tradingSystemTimeStamp
        \o message.listingMarket
        \o message.productType
        \o message.tradeDate
        \o message.isMidOnly
        \o message.isDark
        \o message.isConditional

DecodeTradeReportMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(symbol.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET price == ReadBytes(tradeNumber.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET buyBrokerNumber == ReadBytes(volume.rest, 2) IN IF ~buyBrokerNumber.ok THEN Fail ELSE
    LET buyOrderId == ReadBytes(buyBrokerNumber.rest, 8) IN IF ~buyOrderId.ok THEN Fail ELSE
    LET buyDisplayVolume == ReadBytes(buyOrderId.rest, 4) IN IF ~buyDisplayVolume.ok THEN Fail ELSE
    LET sellBrokerNumber == ReadBytes(buyDisplayVolume.rest, 2) IN IF ~sellBrokerNumber.ok THEN Fail ELSE
    LET sellOrderId == ReadBytes(sellBrokerNumber.rest, 8) IN IF ~sellOrderId.ok THEN Fail ELSE
    LET sellDisplayVolume == ReadBytes(sellOrderId.rest, 4) IN IF ~sellDisplayVolume.ok THEN Fail ELSE
    LET bypass == ReadBytes(sellDisplayVolume.rest, 1) IN IF ~bypass.ok THEN Fail ELSE
    LET tradeTimeStamp == ReadBytes(bypass.rest, 4) IN IF ~tradeTimeStamp.ok THEN Fail ELSE
    LET crossType == ReadBytes(tradeTimeStamp.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(crossType.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    LET listingMarket == ReadBytes(tradingSystemTimeStamp.rest, 1) IN IF ~listingMarket.ok THEN Fail ELSE
    LET productType == ReadBytes(listingMarket.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(productType.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET isMidOnly == ReadBytes(tradeDate.rest, 1) IN IF ~isMidOnly.ok THEN Fail ELSE
    LET isDark == ReadBytes(isMidOnly.rest, 1) IN IF ~isDark.ok THEN Fail ELSE
    LET isConditional == ReadBytes(isDark.rest, 1) IN IF ~isConditional.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         tradeNumber            |-> tradeNumber.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         buyBrokerNumber        |-> buyBrokerNumber.value,
         buyOrderId             |-> buyOrderId.value,
         buyDisplayVolume       |-> buyDisplayVolume.value,
         sellBrokerNumber       |-> sellBrokerNumber.value,
         sellOrderId            |-> sellOrderId.value,
         sellDisplayVolume      |-> sellDisplayVolume.value,
         bypass                 |-> bypass.value,
         tradeTimeStamp         |-> tradeTimeStamp.value,
         crossType              |-> crossType.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value,
         listingMarket          |-> listingMarket.value,
         productType            |-> productType.value,
         tradeDate              |-> tradeDate.value,
         isMidOnly              |-> isMidOnly.value,
         isDark                 |-> isDark.value,
         isConditional          |-> isConditional.value ], isConditional.rest)

ZeroTradeReportMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      buyBrokerNumber        |-> [i \in 1 .. 2 |-> 0],
      buyOrderId             |-> [i \in 1 .. 8 |-> 0],
      buyDisplayVolume       |-> [i \in 1 .. 4 |-> 0],
      sellBrokerNumber       |-> [i \in 1 .. 2 |-> 0],
      sellOrderId            |-> [i \in 1 .. 8 |-> 0],
      sellDisplayVolume      |-> [i \in 1 .. 4 |-> 0],
      bypass                 |-> [i \in 1 .. 1 |-> 0],
      tradeTimeStamp         |-> [i \in 1 .. 4 |-> 0],
      crossType              |-> [i \in 1 .. 1 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0],
      listingMarket          |-> [i \in 1 .. 1 |-> 0],
      productType            |-> [i \in 1 .. 1 |-> 0],
      tradeDate              |-> [i \in 1 .. 4 |-> 0],
      isMidOnly              |-> [i \in 1 .. 1 |-> 0],
      isDark                 |-> [i \in 1 .. 1 |-> 0],
      isConditional          |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.buyBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessage EXCEPT !.buyOrderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.buyDisplayVolume = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.sellBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessage EXCEPT !.sellOrderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.sellDisplayVolume = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.bypass = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeTimeStamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.listingMarket = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.isMidOnly = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.isDark = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.isConditional = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Report Terms Message: 75 bytes                                    *)
(***************************************************************************)

TradeReportTermsMessage ==
    [ symbol                 : Sample(12),
      tradeNumber            : Sample(4),
      price                  : Sample(8),
      volume                 : Sample(4),
      buyBrokerNumber        : Sample(2),
      buyOrderId             : Sample(8),
      buyDisplayVolume       : Sample(4),
      sellBrokerNumber       : Sample(2),
      sellOrderId            : Sample(8),
      sellDisplayVolume      : Sample(4),
      tradeTimeStamp         : Sample(4),
      nonResident            : Sample(1),
      settlementTerms        : Sample(1),
      settlementDate         : Sample(4),
      crossType              : Sample(1),
      tradingSystemTimeStamp : Sample(8) ]

EncodeTradeReportTermsMessage(message) ==
    message.symbol
        \o message.tradeNumber
        \o message.price
        \o message.volume
        \o message.buyBrokerNumber
        \o message.buyOrderId
        \o message.buyDisplayVolume
        \o message.sellBrokerNumber
        \o message.sellOrderId
        \o message.sellDisplayVolume
        \o message.tradeTimeStamp
        \o message.nonResident
        \o message.settlementTerms
        \o message.settlementDate
        \o message.crossType
        \o message.tradingSystemTimeStamp

DecodeTradeReportTermsMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(symbol.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET price == ReadBytes(tradeNumber.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET buyBrokerNumber == ReadBytes(volume.rest, 2) IN IF ~buyBrokerNumber.ok THEN Fail ELSE
    LET buyOrderId == ReadBytes(buyBrokerNumber.rest, 8) IN IF ~buyOrderId.ok THEN Fail ELSE
    LET buyDisplayVolume == ReadBytes(buyOrderId.rest, 4) IN IF ~buyDisplayVolume.ok THEN Fail ELSE
    LET sellBrokerNumber == ReadBytes(buyDisplayVolume.rest, 2) IN IF ~sellBrokerNumber.ok THEN Fail ELSE
    LET sellOrderId == ReadBytes(sellBrokerNumber.rest, 8) IN IF ~sellOrderId.ok THEN Fail ELSE
    LET sellDisplayVolume == ReadBytes(sellOrderId.rest, 4) IN IF ~sellDisplayVolume.ok THEN Fail ELSE
    LET tradeTimeStamp == ReadBytes(sellDisplayVolume.rest, 4) IN IF ~tradeTimeStamp.ok THEN Fail ELSE
    LET nonResident == ReadBytes(tradeTimeStamp.rest, 1) IN IF ~nonResident.ok THEN Fail ELSE
    LET settlementTerms == ReadBytes(nonResident.rest, 1) IN IF ~settlementTerms.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(settlementTerms.rest, 4) IN IF ~settlementDate.ok THEN Fail ELSE
    LET crossType == ReadBytes(settlementDate.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(crossType.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         tradeNumber            |-> tradeNumber.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         buyBrokerNumber        |-> buyBrokerNumber.value,
         buyOrderId             |-> buyOrderId.value,
         buyDisplayVolume       |-> buyDisplayVolume.value,
         sellBrokerNumber       |-> sellBrokerNumber.value,
         sellOrderId            |-> sellOrderId.value,
         sellDisplayVolume      |-> sellDisplayVolume.value,
         tradeTimeStamp         |-> tradeTimeStamp.value,
         nonResident            |-> nonResident.value,
         settlementTerms        |-> settlementTerms.value,
         settlementDate         |-> settlementDate.value,
         crossType              |-> crossType.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroTradeReportTermsMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      buyBrokerNumber        |-> [i \in 1 .. 2 |-> 0],
      buyOrderId             |-> [i \in 1 .. 8 |-> 0],
      buyDisplayVolume       |-> [i \in 1 .. 4 |-> 0],
      sellBrokerNumber       |-> [i \in 1 .. 2 |-> 0],
      sellOrderId            |-> [i \in 1 .. 8 |-> 0],
      sellDisplayVolume      |-> [i \in 1 .. 4 |-> 0],
      tradeTimeStamp         |-> [i \in 1 .. 4 |-> 0],
      nonResident            |-> [i \in 1 .. 1 |-> 0],
      settlementTerms        |-> [i \in 1 .. 1 |-> 0],
      settlementDate         |-> [i \in 1 .. 4 |-> 0],
      crossType              |-> [i \in 1 .. 1 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Report Terms Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportTermsMessage ==
    { ZeroTradeReportTermsMessage }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.buyBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.buyOrderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.buyDisplayVolume = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.sellBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.sellOrderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.sellDisplayVolume = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.tradeTimeStamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.nonResident = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.settlementTerms = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.settlementDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportTermsMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Cancelled Message: 30 bytes                                       *)
(***************************************************************************)

TradeCancelledMessage ==
    [ symbol                 : Sample(12),
      tradeNumber            : Sample(4),
      tradingSystemTimeStamp : Sample(8),
      listingMarket          : Sample(1),
      productType            : Sample(1),
      tradeDate              : Sample(4) ]

EncodeTradeCancelledMessage(message) ==
    message.symbol
        \o message.tradeNumber
        \o message.tradingSystemTimeStamp
        \o message.listingMarket
        \o message.productType
        \o message.tradeDate

DecodeTradeCancelledMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(symbol.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(tradeNumber.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    LET listingMarket == ReadBytes(tradingSystemTimeStamp.rest, 1) IN IF ~listingMarket.ok THEN Fail ELSE
    LET productType == ReadBytes(listingMarket.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(productType.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         tradeNumber            |-> tradeNumber.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value,
         listingMarket          |-> listingMarket.value,
         productType            |-> productType.value,
         tradeDate              |-> tradeDate.value ], tradeDate.rest)

ZeroTradeCancelledMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0],
      listingMarket          |-> [i \in 1 .. 1 |-> 0],
      productType            |-> [i \in 1 .. 1 |-> 0],
      tradeDate              |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Cancelled Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelledMessage ==
    { ZeroTradeCancelledMessage }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.listingMarket = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelledMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Cancelled Terms Message: 24 bytes                                 *)
(***************************************************************************)

TradeCancelledTermsMessage ==
    [ symbol                 : Sample(12),
      tradeNumber            : Sample(4),
      tradingSystemTimeStamp : Sample(8) ]

EncodeTradeCancelledTermsMessage(message) ==
    message.symbol
        \o message.tradeNumber
        \o message.tradingSystemTimeStamp

DecodeTradeCancelledTermsMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(symbol.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(tradeNumber.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         tradeNumber            |-> tradeNumber.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroTradeCancelledTermsMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Cancelled Terms Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelledTermsMessage ==
    { ZeroTradeCancelledTermsMessage }
        \cup { [ZeroTradeCancelledTermsMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeCancelledTermsMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelledTermsMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Correction Message: 60 bytes                                      *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ symbol                 : Sample(12),
      tradeNumber            : Sample(4),
      price                  : Sample(8),
      volume                 : Sample(4),
      buyBrokerNumber        : Sample(2),
      sellBrokerNumber       : Sample(2),
      initiatedBy            : Sample(1),
      origTradeNumber        : Sample(4),
      bypass                 : Sample(1),
      tradeTimeStamp         : Sample(4),
      crossType              : Sample(1),
      tradingSystemTimeStamp : Sample(8),
      listingMarket          : Sample(1),
      productType            : Sample(1),
      tradeDate              : Sample(4),
      isMidOnly              : Sample(1),
      isDark                 : Sample(1),
      isConditional          : Sample(1) ]

EncodeTradeCorrectionMessage(message) ==
    message.symbol
        \o message.tradeNumber
        \o message.price
        \o message.volume
        \o message.buyBrokerNumber
        \o message.sellBrokerNumber
        \o message.initiatedBy
        \o message.origTradeNumber
        \o message.bypass
        \o message.tradeTimeStamp
        \o message.crossType
        \o message.tradingSystemTimeStamp
        \o message.listingMarket
        \o message.productType
        \o message.tradeDate
        \o message.isMidOnly
        \o message.isDark
        \o message.isConditional

DecodeTradeCorrectionMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(symbol.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET price == ReadBytes(tradeNumber.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET buyBrokerNumber == ReadBytes(volume.rest, 2) IN IF ~buyBrokerNumber.ok THEN Fail ELSE
    LET sellBrokerNumber == ReadBytes(buyBrokerNumber.rest, 2) IN IF ~sellBrokerNumber.ok THEN Fail ELSE
    LET initiatedBy == ReadBytes(sellBrokerNumber.rest, 1) IN IF ~initiatedBy.ok THEN Fail ELSE
    LET origTradeNumber == ReadBytes(initiatedBy.rest, 4) IN IF ~origTradeNumber.ok THEN Fail ELSE
    LET bypass == ReadBytes(origTradeNumber.rest, 1) IN IF ~bypass.ok THEN Fail ELSE
    LET tradeTimeStamp == ReadBytes(bypass.rest, 4) IN IF ~tradeTimeStamp.ok THEN Fail ELSE
    LET crossType == ReadBytes(tradeTimeStamp.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(crossType.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    LET listingMarket == ReadBytes(tradingSystemTimeStamp.rest, 1) IN IF ~listingMarket.ok THEN Fail ELSE
    LET productType == ReadBytes(listingMarket.rest, 1) IN IF ~productType.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(productType.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET isMidOnly == ReadBytes(tradeDate.rest, 1) IN IF ~isMidOnly.ok THEN Fail ELSE
    LET isDark == ReadBytes(isMidOnly.rest, 1) IN IF ~isDark.ok THEN Fail ELSE
    LET isConditional == ReadBytes(isDark.rest, 1) IN IF ~isConditional.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         tradeNumber            |-> tradeNumber.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         buyBrokerNumber        |-> buyBrokerNumber.value,
         sellBrokerNumber       |-> sellBrokerNumber.value,
         initiatedBy            |-> initiatedBy.value,
         origTradeNumber        |-> origTradeNumber.value,
         bypass                 |-> bypass.value,
         tradeTimeStamp         |-> tradeTimeStamp.value,
         crossType              |-> crossType.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value,
         listingMarket          |-> listingMarket.value,
         productType            |-> productType.value,
         tradeDate              |-> tradeDate.value,
         isMidOnly              |-> isMidOnly.value,
         isDark                 |-> isDark.value,
         isConditional          |-> isConditional.value ], isConditional.rest)

ZeroTradeCorrectionMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      buyBrokerNumber        |-> [i \in 1 .. 2 |-> 0],
      sellBrokerNumber       |-> [i \in 1 .. 2 |-> 0],
      initiatedBy            |-> [i \in 1 .. 1 |-> 0],
      origTradeNumber        |-> [i \in 1 .. 4 |-> 0],
      bypass                 |-> [i \in 1 .. 1 |-> 0],
      tradeTimeStamp         |-> [i \in 1 .. 4 |-> 0],
      crossType              |-> [i \in 1 .. 1 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0],
      listingMarket          |-> [i \in 1 .. 1 |-> 0],
      productType            |-> [i \in 1 .. 1 |-> 0],
      tradeDate              |-> [i \in 1 .. 4 |-> 0],
      isMidOnly              |-> [i \in 1 .. 1 |-> 0],
      isDark                 |-> [i \in 1 .. 1 |-> 0],
      isConditional          |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.buyBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.sellBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.initiatedBy = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.origTradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.bypass = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.tradeTimeStamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.listingMarket = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.productType = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.isMidOnly = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.isDark = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.isConditional = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Correction Terms Message: 56 bytes                                *)
(***************************************************************************)

TradeCorrectionTermsMessage ==
    [ symbol                 : Sample(12),
      tradeNumber            : Sample(4),
      price                  : Sample(8),
      volume                 : Sample(4),
      buyBrokerNumber        : Sample(2),
      sellBrokerNumber       : Sample(2),
      initiatedBy            : Sample(1),
      origTradeNumber        : Sample(4),
      tradeTimeStamp         : Sample(4),
      nonResident            : Sample(1),
      settlementTerms        : Sample(1),
      settlementDate         : Sample(4),
      crossType              : Sample(1),
      tradingSystemTimeStamp : Sample(8) ]

EncodeTradeCorrectionTermsMessage(message) ==
    message.symbol
        \o message.tradeNumber
        \o message.price
        \o message.volume
        \o message.buyBrokerNumber
        \o message.sellBrokerNumber
        \o message.initiatedBy
        \o message.origTradeNumber
        \o message.tradeTimeStamp
        \o message.nonResident
        \o message.settlementTerms
        \o message.settlementDate
        \o message.crossType
        \o message.tradingSystemTimeStamp

DecodeTradeCorrectionTermsMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(symbol.rest, 4) IN IF ~tradeNumber.ok THEN Fail ELSE
    LET price == ReadBytes(tradeNumber.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET buyBrokerNumber == ReadBytes(volume.rest, 2) IN IF ~buyBrokerNumber.ok THEN Fail ELSE
    LET sellBrokerNumber == ReadBytes(buyBrokerNumber.rest, 2) IN IF ~sellBrokerNumber.ok THEN Fail ELSE
    LET initiatedBy == ReadBytes(sellBrokerNumber.rest, 1) IN IF ~initiatedBy.ok THEN Fail ELSE
    LET origTradeNumber == ReadBytes(initiatedBy.rest, 4) IN IF ~origTradeNumber.ok THEN Fail ELSE
    LET tradeTimeStamp == ReadBytes(origTradeNumber.rest, 4) IN IF ~tradeTimeStamp.ok THEN Fail ELSE
    LET nonResident == ReadBytes(tradeTimeStamp.rest, 1) IN IF ~nonResident.ok THEN Fail ELSE
    LET settlementTerms == ReadBytes(nonResident.rest, 1) IN IF ~settlementTerms.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(settlementTerms.rest, 4) IN IF ~settlementDate.ok THEN Fail ELSE
    LET crossType == ReadBytes(settlementDate.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET tradingSystemTimeStamp == ReadBytes(crossType.rest, 8) IN IF ~tradingSystemTimeStamp.ok THEN Fail ELSE
    Ok([ symbol                 |-> symbol.value,
         tradeNumber            |-> tradeNumber.value,
         price                  |-> price.value,
         volume                 |-> volume.value,
         buyBrokerNumber        |-> buyBrokerNumber.value,
         sellBrokerNumber       |-> sellBrokerNumber.value,
         initiatedBy            |-> initiatedBy.value,
         origTradeNumber        |-> origTradeNumber.value,
         tradeTimeStamp         |-> tradeTimeStamp.value,
         nonResident            |-> nonResident.value,
         settlementTerms        |-> settlementTerms.value,
         settlementDate         |-> settlementDate.value,
         crossType              |-> crossType.value,
         tradingSystemTimeStamp |-> tradingSystemTimeStamp.value ], tradingSystemTimeStamp.rest)

ZeroTradeCorrectionTermsMessage ==
    [ symbol                 |-> [i \in 1 .. 12 |-> 0],
      tradeNumber            |-> [i \in 1 .. 4 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      volume                 |-> [i \in 1 .. 4 |-> 0],
      buyBrokerNumber        |-> [i \in 1 .. 2 |-> 0],
      sellBrokerNumber       |-> [i \in 1 .. 2 |-> 0],
      initiatedBy            |-> [i \in 1 .. 1 |-> 0],
      origTradeNumber        |-> [i \in 1 .. 4 |-> 0],
      tradeTimeStamp         |-> [i \in 1 .. 4 |-> 0],
      nonResident            |-> [i \in 1 .. 1 |-> 0],
      settlementTerms        |-> [i \in 1 .. 1 |-> 0],
      settlementDate         |-> [i \in 1 .. 4 |-> 0],
      crossType              |-> [i \in 1 .. 1 |-> 0],
      tradingSystemTimeStamp |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Correction Terms Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionTermsMessage ==
    { ZeroTradeCorrectionTermsMessage }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.tradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.buyBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.sellBrokerNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.initiatedBy = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.origTradeNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.tradeTimeStamp = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.nonResident = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.settlementTerms = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.settlementDate = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionTermsMessage EXCEPT !.tradingSystemTimeStamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Business Message, selected by Msg Type                                  *)
(***************************************************************************)

SymbolStatusMessageCode == 74  \* "J"
OrderBookMessageCode == 71  \* "G"
OrderBookTermsMessageCode == 106  \* "j"
AssignCopOrdersMessageCode == 65  \* "A"
AssignCopNoOrdersMessageCode == 66  \* "B"
AssignLimitMessageCode == 67  \* "C"
MarketStateUpdateMessageCode == 69  \* "E"
MocImbalanceMessageCode == 70  \* "F"
OrderBookedMessageCode == 80  \* "P"
OrderBookedTermsMessageCode == 109  \* "m"
OrderCancelledMessageCode == 81  \* "Q"
OrderCancelledTermsMessageCode == 110  \* "n"
OrderPriceTimeAssignedMessageCode == 82  \* "R"
OrderPriceTimeAssignedTermsMessageCode == 111  \* "o"
StockStatusMessageCode == 73  \* "I"
TradeReportMessageCode == 83  \* "S"
TradeReportTermsMessageCode == 112  \* "p"
TradeCancelledMessageCode == 84  \* "T"
TradeCancelledTermsMessageCode == 113  \* "q"
TradeCorrectionMessageCode == 85  \* "U"
TradeCorrectionTermsMessageCode == 114  \* "r"

BusinessMessage ==
    [ tag : {SymbolStatusMessageCode}, body : SymbolStatusMessage ]
        \cup [ tag : {OrderBookMessageCode}, body : OrderBookMessage ]
        \cup [ tag : {OrderBookTermsMessageCode}, body : OrderBookTermsMessage ]
        \cup [ tag : {AssignCopOrdersMessageCode}, body : AssignCopOrdersMessage ]
        \cup [ tag : {AssignCopNoOrdersMessageCode}, body : AssignCopNoOrdersMessage ]
        \cup [ tag : {AssignLimitMessageCode}, body : AssignLimitMessage ]
        \cup [ tag : {MarketStateUpdateMessageCode}, body : MarketStateUpdateMessage ]
        \cup [ tag : {MocImbalanceMessageCode}, body : MocImbalanceMessage ]
        \cup [ tag : {OrderBookedMessageCode}, body : OrderBookedMessage ]
        \cup [ tag : {OrderBookedTermsMessageCode}, body : OrderBookedTermsMessage ]
        \cup [ tag : {OrderCancelledMessageCode}, body : OrderCancelledMessage ]
        \cup [ tag : {OrderCancelledTermsMessageCode}, body : OrderCancelledTermsMessage ]
        \cup [ tag : {OrderPriceTimeAssignedMessageCode}, body : OrderPriceTimeAssignedMessage ]
        \cup [ tag : {OrderPriceTimeAssignedTermsMessageCode}, body : OrderPriceTimeAssignedTermsMessage ]
        \cup [ tag : {StockStatusMessageCode}, body : StockStatusMessage ]
        \cup [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {TradeReportTermsMessageCode}, body : TradeReportTermsMessage ]
        \cup [ tag : {TradeCancelledMessageCode}, body : TradeCancelledMessage ]
        \cup [ tag : {TradeCancelledTermsMessageCode}, body : TradeCancelledTermsMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]
        \cup [ tag : {TradeCorrectionTermsMessageCode}, body : TradeCorrectionTermsMessage ]

EncodeBusinessMessage(message) ==
    CASE message.tag = SymbolStatusMessageCode -> EncodeSymbolStatusMessage(message.body)
      [] message.tag = OrderBookMessageCode -> EncodeOrderBookMessage(message.body)
      [] message.tag = OrderBookTermsMessageCode -> EncodeOrderBookTermsMessage(message.body)
      [] message.tag = AssignCopOrdersMessageCode -> EncodeAssignCopOrdersMessage(message.body)
      [] message.tag = AssignCopNoOrdersMessageCode -> EncodeAssignCopNoOrdersMessage(message.body)
      [] message.tag = AssignLimitMessageCode -> EncodeAssignLimitMessage(message.body)
      [] message.tag = MarketStateUpdateMessageCode -> EncodeMarketStateUpdateMessage(message.body)
      [] message.tag = MocImbalanceMessageCode -> EncodeMocImbalanceMessage(message.body)
      [] message.tag = OrderBookedMessageCode -> EncodeOrderBookedMessage(message.body)
      [] message.tag = OrderBookedTermsMessageCode -> EncodeOrderBookedTermsMessage(message.body)
      [] message.tag = OrderCancelledMessageCode -> EncodeOrderCancelledMessage(message.body)
      [] message.tag = OrderCancelledTermsMessageCode -> EncodeOrderCancelledTermsMessage(message.body)
      [] message.tag = OrderPriceTimeAssignedMessageCode -> EncodeOrderPriceTimeAssignedMessage(message.body)
      [] message.tag = OrderPriceTimeAssignedTermsMessageCode -> EncodeOrderPriceTimeAssignedTermsMessage(message.body)
      [] message.tag = StockStatusMessageCode -> EncodeStockStatusMessage(message.body)
      [] message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = TradeReportTermsMessageCode -> EncodeTradeReportTermsMessage(message.body)
      [] message.tag = TradeCancelledMessageCode -> EncodeTradeCancelledMessage(message.body)
      [] message.tag = TradeCancelledTermsMessageCode -> EncodeTradeCancelledTermsMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)
      [] message.tag = TradeCorrectionTermsMessageCode -> EncodeTradeCorrectionTermsMessage(message.body)

DecodeBusinessMessage(tag, bytes) ==
    LET read ==
            CASE tag = SymbolStatusMessageCode -> DecodeSymbolStatusMessage(bytes)
              [] tag = OrderBookMessageCode -> DecodeOrderBookMessage(bytes)
              [] tag = OrderBookTermsMessageCode -> DecodeOrderBookTermsMessage(bytes)
              [] tag = AssignCopOrdersMessageCode -> DecodeAssignCopOrdersMessage(bytes)
              [] tag = AssignCopNoOrdersMessageCode -> DecodeAssignCopNoOrdersMessage(bytes)
              [] tag = AssignLimitMessageCode -> DecodeAssignLimitMessage(bytes)
              [] tag = MarketStateUpdateMessageCode -> DecodeMarketStateUpdateMessage(bytes)
              [] tag = MocImbalanceMessageCode -> DecodeMocImbalanceMessage(bytes)
              [] tag = OrderBookedMessageCode -> DecodeOrderBookedMessage(bytes)
              [] tag = OrderBookedTermsMessageCode -> DecodeOrderBookedTermsMessage(bytes)
              [] tag = OrderCancelledMessageCode -> DecodeOrderCancelledMessage(bytes)
              [] tag = OrderCancelledTermsMessageCode -> DecodeOrderCancelledTermsMessage(bytes)
              [] tag = OrderPriceTimeAssignedMessageCode -> DecodeOrderPriceTimeAssignedMessage(bytes)
              [] tag = OrderPriceTimeAssignedTermsMessageCode -> DecodeOrderPriceTimeAssignedTermsMessage(bytes)
              [] tag = StockStatusMessageCode -> DecodeStockStatusMessage(bytes)
              [] tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = TradeReportTermsMessageCode -> DecodeTradeReportTermsMessage(bytes)
              [] tag = TradeCancelledMessageCode -> DecodeTradeCancelledMessage(bytes)
              [] tag = TradeCancelledTermsMessageCode -> DecodeTradeCancelledTermsMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] tag = TradeCorrectionTermsMessageCode -> DecodeTradeCorrectionTermsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBusinessMessage == [tag |-> SymbolStatusMessageCode, body |-> ZeroSymbolStatusMessage]

(* Each Business Message in turn, at the values the message it names is checked at *)
CheckedBusinessMessage ==
    { [tag |-> SymbolStatusMessageCode, body |-> one] : one \in CheckedSymbolStatusMessage }
        \cup { [tag |-> OrderBookMessageCode, body |-> one] : one \in CheckedOrderBookMessage }
        \cup { [tag |-> OrderBookTermsMessageCode, body |-> one] : one \in CheckedOrderBookTermsMessage }
        \cup { [tag |-> AssignCopOrdersMessageCode, body |-> one] : one \in CheckedAssignCopOrdersMessage }
        \cup { [tag |-> AssignCopNoOrdersMessageCode, body |-> one] : one \in CheckedAssignCopNoOrdersMessage }
        \cup { [tag |-> AssignLimitMessageCode, body |-> one] : one \in CheckedAssignLimitMessage }
        \cup { [tag |-> MarketStateUpdateMessageCode, body |-> one] : one \in CheckedMarketStateUpdateMessage }
        \cup { [tag |-> MocImbalanceMessageCode, body |-> one] : one \in CheckedMocImbalanceMessage }
        \cup { [tag |-> OrderBookedMessageCode, body |-> one] : one \in CheckedOrderBookedMessage }
        \cup { [tag |-> OrderBookedTermsMessageCode, body |-> one] : one \in CheckedOrderBookedTermsMessage }
        \cup { [tag |-> OrderCancelledMessageCode, body |-> one] : one \in CheckedOrderCancelledMessage }
        \cup { [tag |-> OrderCancelledTermsMessageCode, body |-> one] : one \in CheckedOrderCancelledTermsMessage }
        \cup { [tag |-> OrderPriceTimeAssignedMessageCode, body |-> one] : one \in CheckedOrderPriceTimeAssignedMessage }
        \cup { [tag |-> OrderPriceTimeAssignedTermsMessageCode, body |-> one] : one \in CheckedOrderPriceTimeAssignedTermsMessage }
        \cup { [tag |-> StockStatusMessageCode, body |-> one] : one \in CheckedStockStatusMessage }
        \cup { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> TradeReportTermsMessageCode, body |-> one] : one \in CheckedTradeReportTermsMessage }
        \cup { [tag |-> TradeCancelledMessageCode, body |-> one] : one \in CheckedTradeCancelledMessage }
        \cup { [tag |-> TradeCancelledTermsMessageCode, body |-> one] : one \in CheckedTradeCancelledTermsMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }
        \cup { [tag |-> TradeCorrectionTermsMessageCode, body |-> one] : one \in CheckedTradeCorrectionTermsMessage }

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

(* As many Body as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadBodyAll(_)
ReadBodyAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeBody(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBodyAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Body of each kind, for the lists that carry them *)
OneBody ==
    { [ZeroBody EXCEPT !.businessMessage = [tag |-> SymbolStatusMessageCode, body |-> ZeroSymbolStatusMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderBookMessageCode, body |-> ZeroOrderBookMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderBookTermsMessageCode, body |-> ZeroOrderBookTermsMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> AssignCopOrdersMessageCode, body |-> ZeroAssignCopOrdersMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> AssignCopNoOrdersMessageCode, body |-> ZeroAssignCopNoOrdersMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> AssignLimitMessageCode, body |-> ZeroAssignLimitMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> MarketStateUpdateMessageCode, body |-> ZeroMarketStateUpdateMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> MocImbalanceMessageCode, body |-> ZeroMocImbalanceMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderBookedMessageCode, body |-> ZeroOrderBookedMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderBookedTermsMessageCode, body |-> ZeroOrderBookedTermsMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderCancelledMessageCode, body |-> ZeroOrderCancelledMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderCancelledTermsMessageCode, body |-> ZeroOrderCancelledTermsMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderPriceTimeAssignedMessageCode, body |-> ZeroOrderPriceTimeAssignedMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> OrderPriceTimeAssignedTermsMessageCode, body |-> ZeroOrderPriceTimeAssignedTermsMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> StockStatusMessageCode, body |-> ZeroStockStatusMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeReportMessageCode, body |-> ZeroTradeReportMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeReportTermsMessageCode, body |-> ZeroTradeReportTermsMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeCancelledMessageCode, body |-> ZeroTradeCancelledMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeCancelledTermsMessageCode, body |-> ZeroTradeCancelledTermsMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeCorrectionMessageCode, body |-> ZeroTradeCorrectionMessage]],
      [ZeroBody EXCEPT !.businessMessage = [tag |-> TradeCorrectionTermsMessageCode, body |-> ZeroTradeCorrectionTermsMessage]] }

(***************************************************************************)
(* Ack, framed by Msg Length                                               *)
(***************************************************************************)

Ack ==
    [ adminId : Sample(1),
      body    : SampleLists(OneBody) ]

EncodeAckBody(message) ==
    EncodeUIntBE(52, 1)
        \o message.adminId
        \o EncodeBodyList(message.body)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeAck(message) ==
    LET body == EncodeAckBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeAckBody(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET adminId == ReadBytes(msgType.rest, 1) IN IF ~adminId.ok THEN Fail ELSE
    LET body == ReadBodyAll(adminId.rest) IN IF ~body.ok THEN Fail ELSE
    Ok([ adminId |-> adminId.value,
         body    |-> body.value ], body.rest)

DecodeAck(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeAckBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroAck ==
    [ adminId |-> [i \in 1 .. 1 |-> 0],
      body    |-> << >> ]

(* Ack at zero, then each field in turn at the values it is checked at *)
CheckedAck ==
    { ZeroAck }
        \cup { [ZeroAck EXCEPT !.adminId = one] : one \in Sample(1) }
        \cup { [ZeroAck EXCEPT !.body = one] : one \in SampleLists(OneBody) }

(***************************************************************************)
(* Sequence Jump Record: 12 bytes                                          *)
(***************************************************************************)

SequenceJumpRecord ==
    [ sourceId         : Sample(1),
      streamId         : Sample(2),
      sequence0        : Sample(1),
      sequence1Current : Sample(4),
      sequence1New     : Sample(4) ]

EncodeSequenceJumpRecord(message) ==
    message.sourceId
        \o message.streamId
        \o message.sequence0
        \o message.sequence1Current
        \o message.sequence1New

DecodeSequenceJumpRecord(bytes) ==
    LET sourceId == ReadBytes(bytes, 1) IN IF ~sourceId.ok THEN Fail ELSE
    LET streamId == ReadBytes(sourceId.rest, 2) IN IF ~streamId.ok THEN Fail ELSE
    LET sequence0 == ReadBytes(streamId.rest, 1) IN IF ~sequence0.ok THEN Fail ELSE
    LET sequence1Current == ReadBytes(sequence0.rest, 4) IN IF ~sequence1Current.ok THEN Fail ELSE
    LET sequence1New == ReadBytes(sequence1Current.rest, 4) IN IF ~sequence1New.ok THEN Fail ELSE
    Ok([ sourceId         |-> sourceId.value,
         streamId         |-> streamId.value,
         sequence0        |-> sequence0.value,
         sequence1Current |-> sequence1Current.value,
         sequence1New     |-> sequence1New.value ], sequence1New.rest)

ZeroSequenceJumpRecord ==
    [ sourceId         |-> [i \in 1 .. 1 |-> 0],
      streamId         |-> [i \in 1 .. 2 |-> 0],
      sequence0        |-> [i \in 1 .. 1 |-> 0],
      sequence1Current |-> [i \in 1 .. 4 |-> 0],
      sequence1New     |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Jump Record at zero, then each field in turn at the values it is checked at *)
CheckedSequenceJumpRecord ==
    { ZeroSequenceJumpRecord }
        \cup { [ZeroSequenceJumpRecord EXCEPT !.sourceId = one] : one \in Sample(1) }
        \cup { [ZeroSequenceJumpRecord EXCEPT !.streamId = one] : one \in Sample(2) }
        \cup { [ZeroSequenceJumpRecord EXCEPT !.sequence0 = one] : one \in Sample(1) }
        \cup { [ZeroSequenceJumpRecord EXCEPT !.sequence1Current = one] : one \in Sample(4) }
        \cup { [ZeroSequenceJumpRecord EXCEPT !.sequence1New = one] : one \in Sample(4) }

(* A run of Sequence Jump Record, written one after another *)
RECURSIVE EncodeSequenceJumpRecordList(_)
EncodeSequenceJumpRecordList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSequenceJumpRecord(Head(messages)) \o EncodeSequenceJumpRecordList(Tail(messages))

(* As many Sequence Jump Record as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadSequenceJumpRecordAll(_)
ReadSequenceJumpRecordAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeSequenceJumpRecord(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSequenceJumpRecordAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Sequence Jump Record of each kind, for the lists that carry them *)
OneSequenceJumpRecord == { ZeroSequenceJumpRecord }

(***************************************************************************)
(* Sequence Jump, framed by Msg Length                                     *)
(***************************************************************************)

SequenceJump ==
    [ adminId            : Sample(1),
      reasonCode         : Sample(1),
      sequenceJumpRecord : SampleLists(OneSequenceJumpRecord) ]

EncodeSequenceJumpBody(message) ==
    EncodeUIntBE(54, 1)
        \o message.adminId
        \o message.reasonCode
        \o EncodeSequenceJumpRecordList(message.sequenceJumpRecord)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeSequenceJump(message) ==
    LET body == EncodeSequenceJumpBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeSequenceJumpBody(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET adminId == ReadBytes(msgType.rest, 1) IN IF ~adminId.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(adminId.rest, 1) IN IF ~reasonCode.ok THEN Fail ELSE
    LET sequenceJumpRecord == ReadSequenceJumpRecordAll(reasonCode.rest) IN IF ~sequenceJumpRecord.ok THEN Fail ELSE
    Ok([ adminId            |-> adminId.value,
         reasonCode         |-> reasonCode.value,
         sequenceJumpRecord |-> sequenceJumpRecord.value ], sequenceJumpRecord.rest)

DecodeSequenceJump(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeSequenceJumpBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroSequenceJump ==
    [ adminId            |-> [i \in 1 .. 1 |-> 0],
      reasonCode         |-> [i \in 1 .. 1 |-> 0],
      sequenceJumpRecord |-> << >> ]

(* Sequence Jump at zero, then each field in turn at the values it is checked at *)
CheckedSequenceJump ==
    { ZeroSequenceJump }
        \cup { [ZeroSequenceJump EXCEPT !.adminId = one] : one \in Sample(1) }
        \cup { [ZeroSequenceJump EXCEPT !.reasonCode = one] : one \in Sample(1) }
        \cup { [ZeroSequenceJump EXCEPT !.sequenceJumpRecord = one] : one \in SampleLists(OneSequenceJumpRecord) }

(***************************************************************************)
(* Rejected Business Header: 12 bytes                                      *)
(***************************************************************************)

RejectedBusinessHeader ==
    [ rejectedMsgLength : Sample(2),
      msgType           : Sample(1),
      msgVersion        : Sample(1),
      sourceId          : Sample(1),
      streamId          : Sample(2),
      sequence0         : Sample(1),
      rejectedSequence1 : Sample(4) ]

EncodeRejectedBusinessHeader(message) ==
    message.rejectedMsgLength
        \o message.msgType
        \o message.msgVersion
        \o message.sourceId
        \o message.streamId
        \o message.sequence0
        \o message.rejectedSequence1

DecodeRejectedBusinessHeader(bytes) ==
    LET rejectedMsgLength == ReadBytes(bytes, 2) IN IF ~rejectedMsgLength.ok THEN Fail ELSE
    LET msgType == ReadBytes(rejectedMsgLength.rest, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET msgVersion == ReadBytes(msgType.rest, 1) IN IF ~msgVersion.ok THEN Fail ELSE
    LET sourceId == ReadBytes(msgVersion.rest, 1) IN IF ~sourceId.ok THEN Fail ELSE
    LET streamId == ReadBytes(sourceId.rest, 2) IN IF ~streamId.ok THEN Fail ELSE
    LET sequence0 == ReadBytes(streamId.rest, 1) IN IF ~sequence0.ok THEN Fail ELSE
    LET rejectedSequence1 == ReadBytes(sequence0.rest, 4) IN IF ~rejectedSequence1.ok THEN Fail ELSE
    Ok([ rejectedMsgLength |-> rejectedMsgLength.value,
         msgType           |-> msgType.value,
         msgVersion        |-> msgVersion.value,
         sourceId          |-> sourceId.value,
         streamId          |-> streamId.value,
         sequence0         |-> sequence0.value,
         rejectedSequence1 |-> rejectedSequence1.value ], rejectedSequence1.rest)

ZeroRejectedBusinessHeader ==
    [ rejectedMsgLength |-> [i \in 1 .. 2 |-> 0],
      msgType           |-> [i \in 1 .. 1 |-> 0],
      msgVersion        |-> [i \in 1 .. 1 |-> 0],
      sourceId          |-> [i \in 1 .. 1 |-> 0],
      streamId          |-> [i \in 1 .. 2 |-> 0],
      sequence0         |-> [i \in 1 .. 1 |-> 0],
      rejectedSequence1 |-> [i \in 1 .. 4 |-> 0] ]

(* Rejected Business Header at zero, then each field in turn at the values it is checked at *)
CheckedRejectedBusinessHeader ==
    { ZeroRejectedBusinessHeader }
        \cup { [ZeroRejectedBusinessHeader EXCEPT !.rejectedMsgLength = one] : one \in Sample(2) }
        \cup { [ZeroRejectedBusinessHeader EXCEPT !.msgType = one] : one \in Sample(1) }
        \cup { [ZeroRejectedBusinessHeader EXCEPT !.msgVersion = one] : one \in Sample(1) }
        \cup { [ZeroRejectedBusinessHeader EXCEPT !.sourceId = one] : one \in Sample(1) }
        \cup { [ZeroRejectedBusinessHeader EXCEPT !.streamId = one] : one \in Sample(2) }
        \cup { [ZeroRejectedBusinessHeader EXCEPT !.sequence0 = one] : one \in Sample(1) }
        \cup { [ZeroRejectedBusinessHeader EXCEPT !.rejectedSequence1 = one] : one \in Sample(4) }

(* A run of Rejected Business Header, written one after another *)
RECURSIVE EncodeRejectedBusinessHeaderList(_)
EncodeRejectedBusinessHeaderList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRejectedBusinessHeader(Head(messages)) \o EncodeRejectedBusinessHeaderList(Tail(messages))

(* As many Rejected Business Header as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadRejectedBusinessHeaderAll(_)
ReadRejectedBusinessHeaderAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeRejectedBusinessHeader(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRejectedBusinessHeaderAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Rejected Business Header of each kind, for the lists that carry them *)
OneRejectedBusinessHeader == { ZeroRejectedBusinessHeader }

(***************************************************************************)
(* Reject, framed by Msg Length                                            *)
(***************************************************************************)

Reject ==
    [ adminId                : Sample(1),
      rejectCode             : Sample(1),
      rejectSubcode          : Sample(1),
      rejectMessage          : Sample(30),
      rejectedBusinessHeader : SampleLists(OneRejectedBusinessHeader) ]

EncodeRejectBody(message) ==
    EncodeUIntBE(57, 1)
        \o message.adminId
        \o message.rejectCode
        \o message.rejectSubcode
        \o message.rejectMessage
        \o EncodeRejectedBusinessHeaderList(message.rejectedBusinessHeader)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeReject(message) ==
    LET body == EncodeRejectBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeRejectBody(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET adminId == ReadBytes(msgType.rest, 1) IN IF ~adminId.ok THEN Fail ELSE
    LET rejectCode == ReadBytes(adminId.rest, 1) IN IF ~rejectCode.ok THEN Fail ELSE
    LET rejectSubcode == ReadBytes(rejectCode.rest, 1) IN IF ~rejectSubcode.ok THEN Fail ELSE
    LET rejectMessage == ReadBytes(rejectSubcode.rest, 30) IN IF ~rejectMessage.ok THEN Fail ELSE
    LET rejectedBusinessHeader == ReadRejectedBusinessHeaderAll(rejectMessage.rest) IN IF ~rejectedBusinessHeader.ok THEN Fail ELSE
    Ok([ adminId                |-> adminId.value,
         rejectCode             |-> rejectCode.value,
         rejectSubcode          |-> rejectSubcode.value,
         rejectMessage          |-> rejectMessage.value,
         rejectedBusinessHeader |-> rejectedBusinessHeader.value ], rejectedBusinessHeader.rest)

DecodeReject(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeRejectBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroReject ==
    [ adminId                |-> [i \in 1 .. 1 |-> 0],
      rejectCode             |-> [i \in 1 .. 1 |-> 0],
      rejectSubcode          |-> [i \in 1 .. 1 |-> 0],
      rejectMessage          |-> [i \in 1 .. 30 |-> 0],
      rejectedBusinessHeader |-> << >> ]

(* Reject at zero, then each field in turn at the values it is checked at *)
CheckedReject ==
    { ZeroReject }
        \cup { [ZeroReject EXCEPT !.adminId = one] : one \in Sample(1) }
        \cup { [ZeroReject EXCEPT !.rejectCode = one] : one \in Sample(1) }
        \cup { [ZeroReject EXCEPT !.rejectSubcode = one] : one \in Sample(1) }
        \cup { [ZeroReject EXCEPT !.rejectMessage = one] : one \in Sample(30) }
        \cup { [ZeroReject EXCEPT !.rejectedBusinessHeader = one] : one \in SampleLists(OneRejectedBusinessHeader) }

(***************************************************************************)
(* Server Body, selected by Msg Type                                       *)
(***************************************************************************)

HeartbeatBodyCode == 48  \* "0"
LoginResponseCode == 50  \* "2"
AckCode == 52  \* "4"
SequenceJumpCode == 54  \* "6"
RejectCode == 57  \* "9"

ServerBody ==
    [ tag : {HeartbeatBodyCode}, body : HeartbeatBody ]
        \cup [ tag : {LoginResponseCode}, body : LoginResponse ]
        \cup [ tag : {AckCode}, body : Ack ]
        \cup [ tag : {SequenceJumpCode}, body : SequenceJump ]
        \cup [ tag : {RejectCode}, body : Reject ]

EncodeServerBody(message) ==
    CASE message.tag = HeartbeatBodyCode -> EncodeHeartbeatBody(message.body)
      [] message.tag = LoginResponseCode -> EncodeLoginResponse(message.body)
      [] message.tag = AckCode -> EncodeAck(message.body)
      [] message.tag = SequenceJumpCode -> EncodeSequenceJump(message.body)
      [] message.tag = RejectCode -> EncodeReject(message.body)

DecodeServerBody(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatBodyCode -> DecodeHeartbeatBody(bytes)
              [] tag = LoginResponseCode -> DecodeLoginResponse(bytes)
              [] tag = AckCode -> DecodeAck(bytes)
              [] tag = SequenceJumpCode -> DecodeSequenceJump(bytes)
              [] tag = RejectCode -> DecodeReject(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerBody == [tag |-> HeartbeatBodyCode, body |-> ZeroHeartbeatBody]

(* Each Server Body in turn, at the values the message it names is checked at *)
CheckedServerBody ==
    { [tag |-> HeartbeatBodyCode, body |-> one] : one \in CheckedHeartbeatBody }
        \cup { [tag |-> LoginResponseCode, body |-> one] : one \in CheckedLoginResponse }
        \cup { [tag |-> AckCode, body |-> one] : one \in CheckedAck }
        \cup { [tag |-> SequenceJumpCode, body |-> one] : one \in CheckedSequenceJump }
        \cup { [tag |-> RejectCode, body |-> one] : one \in CheckedReject }

(***************************************************************************)
(* Server Frame                                                            *)
(***************************************************************************)

ServerFrameTail ==
    [ serverBody : ServerBody ]

EncodeServerFrameTail(message) ==
    EncodeServerBody(message.serverBody)

DecodeServerFrameTail(bytes) ==
    IF Len(bytes) < 3 THEN Fail ELSE
    LET serverBody == DecodeServerBody(DecodeUIntBE(SubSeq(bytes, 3, 3)), bytes) IN IF ~serverBody.ok THEN Fail ELSE
    Ok([ serverBody |-> serverBody.value ], serverBody.rest)

ZeroServerFrameTail ==
    [ serverBody |-> ZeroServerBody ]

(* Server Frame at zero, then each field in turn at the values it is checked at *)
CheckedServerFrameTail ==
    { ZeroServerFrameTail }
        \cup { [ZeroServerFrameTail EXCEPT !.serverBody = one] : one \in CheckedServerBody }

(* Server Frame runs on only when bytes remain, so it is there or it is not *)
WithoutServerFrameTail == [there |-> FALSE, value |-> ZeroServerFrameTail]

MaybeServerFrameTail ==
    { WithoutServerFrameTail }
        \cup { [there |-> TRUE, value |-> one] : one \in CheckedServerFrameTail }

ReadServerFrameTailMaybe(bytes) ==
    IF bytes = << >> THEN Ok(WithoutServerFrameTail, << >>)
    ELSE LET one == DecodeServerFrameTail(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE Ok([there |-> TRUE, value |-> one.value], one.rest)

(***************************************************************************)
(* Server Frame, framed by Message Length                                  *)
(***************************************************************************)

ServerFrame ==
    [ startOfFrame       : Sample(1),
      protocolName       : Sample(1),
      protocolVersion    : Sample(1),
      sessionId          : Sample(4),
      ackRequiredPossDup : Sample(1),
      numBody            : 0 .. 255,
      serverFrameTail    : MaybeServerFrameTail ]

EncodeServerFrameBody(message) ==
    message.sessionId
        \o message.ackRequiredPossDup
        \o EncodeUIntBE(message.numBody, 1)
        \o IF message.serverFrameTail.there THEN EncodeServerFrameTail(message.serverFrameTail.value) ELSE << >>

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeServerFrame(message) ==
    LET body == EncodeServerFrameBody(message)
    IN  message.startOfFrame \o message.protocolName \o message.protocolVersion \o EncodeUIntLE(Len(body), 2) \o body

DecodeServerFrame(bytes) ==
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
    LET serverFrameTail == ReadServerFrameTailMaybe(numBody.rest) IN IF ~serverFrameTail.ok THEN Fail ELSE
    IF serverFrameTail.rest # << >> THEN Fail ELSE
    Ok([ startOfFrame       |-> startOfFrame.value,
         protocolName       |-> protocolName.value,
         protocolVersion    |-> protocolVersion.value,
         sessionId          |-> sessionId.value,
         ackRequiredPossDup |-> ackRequiredPossDup.value,
         numBody            |-> numBody.value,
         serverFrameTail    |-> serverFrameTail.value ], beyond)

ZeroServerFrame ==
    [ startOfFrame       |-> [i \in 1 .. 1 |-> 0],
      protocolName       |-> [i \in 1 .. 1 |-> 0],
      protocolVersion    |-> [i \in 1 .. 1 |-> 0],
      sessionId          |-> [i \in 1 .. 4 |-> 0],
      ackRequiredPossDup |-> [i \in 1 .. 1 |-> 0],
      numBody            |-> 0,
      serverFrameTail    |-> WithoutServerFrameTail ]

(* Server Frame at zero, then each field in turn at the values it is checked at *)
CheckedServerFrame ==
    { ZeroServerFrame }
        \cup { [ZeroServerFrame EXCEPT !.startOfFrame = one] : one \in Sample(1) }
        \cup { [ZeroServerFrame EXCEPT !.protocolName = one] : one \in Sample(1) }
        \cup { [ZeroServerFrame EXCEPT !.protocolVersion = one] : one \in Sample(1) }
        \cup { [ZeroServerFrame EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroServerFrame EXCEPT !.ackRequiredPossDup = one] : one \in Sample(1) }
        \cup { [ZeroServerFrame EXCEPT !.numBody = one] : one \in {0, 1, 255} }
        \cup { [ZeroServerFrame EXCEPT !.serverFrameTail = one] : one \in MaybeServerFrameTail }

(* A run of Server Frame, written one after another *)
RECURSIVE EncodeServerFrameList(_)
EncodeServerFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerFrame(Head(messages)) \o EncodeServerFrameList(Tail(messages))

(* As many Server Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadServerFrameAll(_)
ReadServerFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadServerFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Frame of each kind, for the lists that carry them *)
OneServerFrame == { ZeroServerFrame }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverFrame : SampleLists(OneServerFrame) ]

EncodeServerPacket(message) ==
    EncodeServerFrameList(message.serverFrame)

DecodeServerPacket(bytes) ==
    LET serverFrame == ReadServerFrameAll(bytes) IN IF ~serverFrame.ok THEN Fail ELSE
    Ok([ serverFrame |-> serverFrame.value ], serverFrame.rest)

ZeroServerPacket ==
    [ serverFrame |-> << >> ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverFrame = one] : one \in SampleLists(OneServerFrame) }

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

(* Every Login Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginResponse ==
    \A message \in CheckedLoginResponse :
        LET read == DecodeLoginResponse(EncodeLoginResponse(message))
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

(* Every Order Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookMessage ==
    \A message \in CheckedOrderBookMessage :
        LET read == DecodeOrderBookMessage(EncodeOrderBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Book Terms Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookTermsMessage ==
    \A message \in CheckedOrderBookTermsMessage :
        LET read == DecodeOrderBookTermsMessage(EncodeOrderBookTermsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cop Order decodes back to what was encoded, and leaves nothing over *)
RoundTripCopOrder ==
    \A message \in CheckedCopOrder :
        LET read == DecodeCopOrder(EncodeCopOrder(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Assign Cop Orders Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAssignCopOrdersMessage ==
    \A message \in CheckedAssignCopOrdersMessage :
        LET read == DecodeAssignCopOrdersMessage(EncodeAssignCopOrdersMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Assign Cop No Orders Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAssignCopNoOrdersMessage ==
    \A message \in CheckedAssignCopNoOrdersMessage :
        LET read == DecodeAssignCopNoOrdersMessage(EncodeAssignCopNoOrdersMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cop Limit decodes back to what was encoded, and leaves nothing over *)
RoundTripCopLimit ==
    \A message \in CheckedCopLimit :
        LET read == DecodeCopLimit(EncodeCopLimit(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Assign Limit Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAssignLimitMessage ==
    \A message \in CheckedAssignLimitMessage :
        LET read == DecodeAssignLimitMessage(EncodeAssignLimitMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market State Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStateUpdateMessage ==
    \A message \in CheckedMarketStateUpdateMessage :
        LET read == DecodeMarketStateUpdateMessage(EncodeMarketStateUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Moc Imbalance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMocImbalanceMessage ==
    \A message \in CheckedMocImbalanceMessage :
        LET read == DecodeMocImbalanceMessage(EncodeMocImbalanceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Booked Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookedMessage ==
    \A message \in CheckedOrderBookedMessage :
        LET read == DecodeOrderBookedMessage(EncodeOrderBookedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Booked Terms Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookedTermsMessage ==
    \A message \in CheckedOrderBookedTermsMessage :
        LET read == DecodeOrderBookedTermsMessage(EncodeOrderBookedTermsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancelled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelledMessage ==
    \A message \in CheckedOrderCancelledMessage :
        LET read == DecodeOrderCancelledMessage(EncodeOrderCancelledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancelled Terms Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelledTermsMessage ==
    \A message \in CheckedOrderCancelledTermsMessage :
        LET read == DecodeOrderCancelledTermsMessage(EncodeOrderCancelledTermsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Price Time Assigned Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderPriceTimeAssignedMessage ==
    \A message \in CheckedOrderPriceTimeAssignedMessage :
        LET read == DecodeOrderPriceTimeAssignedMessage(EncodeOrderPriceTimeAssignedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Price Time Assigned Terms Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderPriceTimeAssignedTermsMessage ==
    \A message \in CheckedOrderPriceTimeAssignedTermsMessage :
        LET read == DecodeOrderPriceTimeAssignedTermsMessage(EncodeOrderPriceTimeAssignedTermsMessage(message))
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

(* Every Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportMessage ==
    \A message \in CheckedTradeReportMessage :
        LET read == DecodeTradeReportMessage(EncodeTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Report Terms Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportTermsMessage ==
    \A message \in CheckedTradeReportTermsMessage :
        LET read == DecodeTradeReportTermsMessage(EncodeTradeReportTermsMessage(message))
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

(* Every Trade Cancelled Terms Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelledTermsMessage ==
    \A message \in CheckedTradeCancelledTermsMessage :
        LET read == DecodeTradeCancelledTermsMessage(EncodeTradeCancelledTermsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCorrectionMessage ==
    \A message \in CheckedTradeCorrectionMessage :
        LET read == DecodeTradeCorrectionMessage(EncodeTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Correction Terms Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCorrectionTermsMessage ==
    \A message \in CheckedTradeCorrectionTermsMessage :
        LET read == DecodeTradeCorrectionTermsMessage(EncodeTradeCorrectionTermsMessage(message))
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

(* Every Ack decodes back to what was encoded, and leaves nothing over *)
RoundTripAck ==
    \A message \in CheckedAck :
        LET read == DecodeAck(EncodeAck(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Jump Record decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceJumpRecord ==
    \A message \in CheckedSequenceJumpRecord :
        LET read == DecodeSequenceJumpRecord(EncodeSequenceJumpRecord(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Jump decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceJump ==
    \A message \in CheckedSequenceJump :
        LET read == DecodeSequenceJump(EncodeSequenceJump(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rejected Business Header decodes back to what was encoded, and leaves nothing over *)
RoundTripRejectedBusinessHeader ==
    \A message \in CheckedRejectedBusinessHeader :
        LET read == DecodeRejectedBusinessHeader(EncodeRejectedBusinessHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reject decodes back to what was encoded, and leaves nothing over *)
RoundTripReject ==
    \A message \in CheckedReject :
        LET read == DecodeReject(EncodeReject(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripServerFrameTail ==
    \A message \in CheckedServerFrameTail :
        LET read == DecodeServerFrameTail(EncodeServerFrameTail(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripServerFrame ==
    \A message \in CheckedServerFrame :
        LET read == DecodeServerFrame(EncodeServerFrame(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripServerPacket ==
    \A message \in CheckedServerPacket :
        LET read == DecodeServerPacket(EncodeServerPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Business Message is selected by the Msg Type it is written under *)
SelectsBusinessMessage ==
    \A message \in CheckedBusinessMessage :
        LET sent == EncodeBusinessMessage(message)
            read == DecodeBusinessMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Server Body written out and then looked at is selected by the Msg Type it wrote *)
SelectsServerBody ==
    \A message \in CheckedServerBody :
        LET sent == EncodeServerBody(message)
            read == DecodeServerBody(DecodeUIntBE(SubSeq(sent, 3, 3)), sent)
        IN  Len(sent) >= 3 /\ read.ok /\ read.value.tag = message.tag

(* Msg Length is written from the bytes it frames *)
FramesHeartbeatBody ==
    \A message \in CheckedHeartbeatBody :
        LET bytes == EncodeHeartbeatBody(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesLoginResponse ==
    \A message \in CheckedLoginResponse :
        LET bytes == EncodeLoginResponse(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesBody ==
    \A message \in CheckedBody :
        LET bytes == EncodeBody(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesAck ==
    \A message \in CheckedAck :
        LET bytes == EncodeAck(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesSequenceJump ==
    \A message \in CheckedSequenceJump :
        LET bytes == EncodeSequenceJump(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesReject ==
    \A message \in CheckedReject :
        LET bytes == EncodeReject(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Message Length is written from the bytes it frames *)
FramesServerFrame ==
    \A message \in CheckedServerFrame :
        LET bytes == EncodeServerFrame(message)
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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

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

(* Login Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponse ==
    << [ value |-> [ adminId       |-> Placed(4, 1),
                     hbInterval    |-> Placed(5, 2),
                     replayWinSize |-> Placed(7, 2),
                     replayWinNum  |-> Placed(9, 2),
                     replayWin     |-> Placed(11, 1),
                     credits       |-> Placed(12, 2) ],
         sent  |-> <<13, 0, 50>> \o Placed(4, 10) ] >>

(* Login Response writes every byte where the model places it, and reads it from there *)
LayoutLoginResponse ==
    \A at \in DOMAIN LaidLoginResponse :
        LET laid == LaidLoginResponse[at]
            read == DecodeLoginResponse(laid.sent)
        IN  /\ EncodeLoginResponse(laid.value) = laid.sent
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
    << [ value |-> [ symbol              |-> Placed(1, 12),
                     stockGroup          |-> Placed(13, 1),
                     cusip               |-> Placed(14, 12),
                     boardLot            |-> Placed(26, 2),
                     currency            |-> Placed(28, 1),
                     faceValue           |-> Placed(29, 8),
                     lastSale            |-> Placed(37, 8),
                     listingMarket       |-> Placed(45, 1),
                     productType         |-> Placed(46, 1),
                     buyMaximumQuantity  |-> Placed(47, 4),
                     buyMinimumQuantity  |-> Placed(51, 4),
                     sellMaximumQuantity |-> Placed(55, 4),
                     sellMinimumQuantity |-> Placed(59, 4),
                     stockState          |-> Placed(63, 2),
                     testSymbol          |-> Placed(65, 1),
                     mocEligible         |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Symbol Status Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolStatusMessage ==
    \A at \in DOMAIN LaidSymbolStatusMessage :
        LET laid == LaidSymbolStatusMessage[at]
            read == DecodeSymbolStatusMessage(laid.sent)
        IN  /\ EncodeSymbolStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookMessage ==
    << [ value |-> [ symbol            |-> Placed(1, 12),
                     brokerNumber      |-> Placed(13, 2),
                     orderSide         |-> Placed(15, 1),
                     orderId           |-> Placed(16, 8),
                     orderPrice        |-> Placed(24, 8),
                     volume            |-> Placed(32, 4),
                     priorityTimeStamp |-> Placed(36, 8) ],
         sent  |-> Placed(1, 43) ] >>

(* Order Book Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookMessage ==
    \A at \in DOMAIN LaidOrderBookMessage :
        LET laid == LaidOrderBookMessage[at]
            read == DecodeOrderBookMessage(laid.sent)
        IN  /\ EncodeOrderBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Terms Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookTermsMessage ==
    << [ value |-> [ symbol            |-> Placed(1, 12),
                     brokerNumber      |-> Placed(13, 2),
                     orderSide         |-> Placed(15, 1),
                     orderId           |-> Placed(16, 8),
                     price             |-> Placed(24, 8),
                     volume            |-> Placed(32, 4),
                     nonResident       |-> Placed(36, 1),
                     settlementTerms   |-> Placed(37, 1),
                     settlementDate    |-> Placed(38, 4),
                     priorityTimeStamp |-> Placed(42, 8) ],
         sent  |-> Placed(1, 49) ] >>

(* Order Book Terms Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookTermsMessage ==
    \A at \in DOMAIN LaidOrderBookTermsMessage :
        LET laid == LaidOrderBookTermsMessage[at]
            read == DecodeOrderBookTermsMessage(laid.sent)
        IN  /\ EncodeOrderBookTermsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cop Order laid out: what each field holds, and the bytes the model sends it as *)
LaidCopOrder ==
    << [ value |-> [ brokerNumber |-> Placed(1, 2),
                     orderId      |-> Placed(3, 8) ],
         sent  |-> Placed(1, 10) ] >>

(* Cop Order writes every byte where the model places it, and reads it from there *)
LayoutCopOrder ==
    \A at \in DOMAIN LaidCopOrder :
        LET laid == LaidCopOrder[at]
            read == DecodeCopOrder(laid.sent)
        IN  /\ EncodeCopOrder(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Assign Cop Orders Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAssignCopOrdersMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     calculatedOpeningPrice |-> Placed(13, 8),
                     orderSide              |-> Placed(21, 1),
                     copOrder               |-> <<LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value, LaidCopOrder[1].value>>,
                     tradingSystemTimeStamp |-> Placed(172, 8) ],
         sent  |-> Placed(1, 21) \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o LaidCopOrder[1].sent \o Placed(172, 8) ] >>

(* Assign Cop Orders Message writes every byte where the model places it, and reads it from there *)
LayoutAssignCopOrdersMessage ==
    \A at \in DOMAIN LaidAssignCopOrdersMessage :
        LET laid == LaidAssignCopOrdersMessage[at]
            read == DecodeAssignCopOrdersMessage(laid.sent)
        IN  /\ EncodeAssignCopOrdersMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Assign Cop No Orders Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAssignCopNoOrdersMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     calculatedOpeningPrice |-> Placed(13, 8),
                     tradingSystemTimeStamp |-> Placed(21, 8) ],
         sent  |-> Placed(1, 28) ] >>

(* Assign Cop No Orders Message writes every byte where the model places it, and reads it from there *)
LayoutAssignCopNoOrdersMessage ==
    \A at \in DOMAIN LaidAssignCopNoOrdersMessage :
        LET laid == LaidAssignCopNoOrdersMessage[at]
            read == DecodeAssignCopNoOrdersMessage(laid.sent)
        IN  /\ EncodeAssignCopNoOrdersMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cop Limit laid out: what each field holds, and the bytes the model sends it as *)
LaidCopLimit ==
    << [ value |-> [ brokerNumber |-> Placed(1, 2),
                     orderId      |-> Placed(3, 8),
                     price        |-> Placed(11, 8) ],
         sent  |-> Placed(1, 18) ] >>

(* Cop Limit writes every byte where the model places it, and reads it from there *)
LayoutCopLimit ==
    \A at \in DOMAIN LaidCopLimit :
        LET laid == LaidCopLimit[at]
            read == DecodeCopLimit(laid.sent)
        IN  /\ EncodeCopLimit(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Assign Limit Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAssignLimitMessage ==
    LET first ==
            [ symbol                 |-> Placed(1, 12),
              calculatedOpeningPrice |-> Placed(13, 8),
              orderSide              |-> Placed(21, 1),
              copLimit               |-> <<LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value, LaidCopLimit[1].value>>,
              tradingSystemTimeStamp |-> Placed(292, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 21) \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o Placed(292, 8) ],
       [ value |-> [first EXCEPT !.symbol = Paged(1, 12), !.calculatedOpeningPrice = Paged(13, 8), !.orderSide = Paged(21, 1), !.tradingSystemTimeStamp = Paged(292, 8)],
         sent  |-> Paged(1, 21) \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o LaidCopLimit[1].sent \o Paged(292, 8) ] >>

(* Assign Limit Message writes every byte where the model places it, and reads it from there *)
LayoutAssignLimitMessage ==
    \A at \in DOMAIN LaidAssignLimitMessage :
        LET laid == LaidAssignLimitMessage[at]
            read == DecodeAssignLimitMessage(laid.sent)
        IN  /\ EncodeAssignLimitMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market State Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketStateUpdateMessage ==
    << [ value |-> [ marketState            |-> Placed(1, 1),
                     stockGroup             |-> Placed(2, 1),
                     tradingSystemTimeStamp |-> Placed(3, 8) ],
         sent  |-> Placed(1, 10) ] >>

(* Market State Update Message writes every byte where the model places it, and reads it from there *)
LayoutMarketStateUpdateMessage ==
    \A at \in DOMAIN LaidMarketStateUpdateMessage :
        LET laid == LaidMarketStateUpdateMessage[at]
            read == DecodeMarketStateUpdateMessage(laid.sent)
        IN  /\ EncodeMarketStateUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Moc Imbalance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMocImbalanceMessage ==
    << [ value |-> [ symbol                     |-> Placed(1, 12),
                     imbalanceSide              |-> Placed(13, 1),
                     imbalanceVolume            |-> Placed(14, 4),
                     tradingSystemTimeStamp     |-> Placed(18, 8),
                     imbalanceReferencePrice    |-> Placed(26, 8),
                     pairedVolume               |-> Placed(34, 4),
                     marketOrderImbalanceVolume |-> Placed(38, 4),
                     marketOrderImbalanceSide   |-> Placed(42, 1),
                     nearIndicativeClosingPrice |-> Placed(43, 8),
                     farIndicativeClosingPrice  |-> Placed(51, 8),
                     priceVariation             |-> Placed(59, 4) ],
         sent  |-> Placed(1, 62) ] >>

(* Moc Imbalance Message writes every byte where the model places it, and reads it from there *)
LayoutMocImbalanceMessage ==
    \A at \in DOMAIN LaidMocImbalanceMessage :
        LET laid == LaidMocImbalanceMessage[at]
            read == DecodeMocImbalanceMessage(laid.sent)
        IN  /\ EncodeMocImbalanceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Booked Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookedMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     brokerNumber           |-> Placed(13, 2),
                     orderSide              |-> Placed(15, 1),
                     orderId                |-> Placed(16, 8),
                     orderPrice             |-> Placed(24, 8),
                     volume                 |-> Placed(32, 4),
                     priorityTimeStamp      |-> Placed(36, 8),
                     tradingSystemTimeStamp |-> Placed(44, 8) ],
         sent  |-> Placed(1, 51) ] >>

(* Order Booked Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookedMessage ==
    \A at \in DOMAIN LaidOrderBookedMessage :
        LET laid == LaidOrderBookedMessage[at]
            read == DecodeOrderBookedMessage(laid.sent)
        IN  /\ EncodeOrderBookedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Booked Terms Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookedTermsMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     brokerNumber           |-> Placed(13, 2),
                     orderSide              |-> Placed(15, 1),
                     orderId                |-> Placed(16, 8),
                     price                  |-> Placed(24, 8),
                     volume                 |-> Placed(32, 4),
                     nonResident            |-> Placed(36, 1),
                     settlementTerms        |-> Placed(37, 1),
                     settlementDate         |-> Placed(38, 4),
                     priorityTimeStamp      |-> Placed(42, 8),
                     tradingSystemTimeStamp |-> Placed(50, 8) ],
         sent  |-> Placed(1, 57) ] >>

(* Order Booked Terms Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookedTermsMessage ==
    \A at \in DOMAIN LaidOrderBookedTermsMessage :
        LET laid == LaidOrderBookedTermsMessage[at]
            read == DecodeOrderBookedTermsMessage(laid.sent)
        IN  /\ EncodeOrderBookedTermsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancelled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelledMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     brokerNumber           |-> Placed(13, 2),
                     orderSide              |-> Placed(15, 1),
                     orderId                |-> Placed(16, 8),
                     tradingSystemTimeStamp |-> Placed(24, 8) ],
         sent  |-> Placed(1, 31) ] >>

(* Order Cancelled Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelledMessage ==
    \A at \in DOMAIN LaidOrderCancelledMessage :
        LET laid == LaidOrderCancelledMessage[at]
            read == DecodeOrderCancelledMessage(laid.sent)
        IN  /\ EncodeOrderCancelledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancelled Terms Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelledTermsMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     brokerNumber           |-> Placed(13, 2),
                     orderSide              |-> Placed(15, 1),
                     orderId                |-> Placed(16, 8),
                     tradingSystemTimeStamp |-> Placed(24, 8) ],
         sent  |-> Placed(1, 31) ] >>

(* Order Cancelled Terms Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelledTermsMessage ==
    \A at \in DOMAIN LaidOrderCancelledTermsMessage :
        LET laid == LaidOrderCancelledTermsMessage[at]
            read == DecodeOrderCancelledTermsMessage(laid.sent)
        IN  /\ EncodeOrderCancelledTermsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Price Time Assigned Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderPriceTimeAssignedMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     brokerNumber           |-> Placed(13, 2),
                     orderSide              |-> Placed(15, 1),
                     orderId                |-> Placed(16, 8),
                     price                  |-> Placed(24, 8),
                     volume                 |-> Placed(32, 4),
                     priorityTimeStamp      |-> Placed(36, 8),
                     tradingSystemTimeStamp |-> Placed(44, 8) ],
         sent  |-> Placed(1, 51) ] >>

(* Order Price Time Assigned Message writes every byte where the model places it, and reads it from there *)
LayoutOrderPriceTimeAssignedMessage ==
    \A at \in DOMAIN LaidOrderPriceTimeAssignedMessage :
        LET laid == LaidOrderPriceTimeAssignedMessage[at]
            read == DecodeOrderPriceTimeAssignedMessage(laid.sent)
        IN  /\ EncodeOrderPriceTimeAssignedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Price Time Assigned Terms Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderPriceTimeAssignedTermsMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     brokerNumber           |-> Placed(13, 2),
                     orderSide              |-> Placed(15, 1),
                     orderId                |-> Placed(16, 8),
                     price                  |-> Placed(24, 8),
                     volume                 |-> Placed(32, 4),
                     priorityTimeStamp      |-> Placed(36, 8),
                     tradingSystemTimeStamp |-> Placed(44, 8) ],
         sent  |-> Placed(1, 51) ] >>

(* Order Price Time Assigned Terms Message writes every byte where the model places it, and reads it from there *)
LayoutOrderPriceTimeAssignedTermsMessage ==
    \A at \in DOMAIN LaidOrderPriceTimeAssignedTermsMessage :
        LET laid == LaidOrderPriceTimeAssignedTermsMessage[at]
            read == DecodeOrderPriceTimeAssignedTermsMessage(laid.sent)
        IN  /\ EncodeOrderPriceTimeAssignedTermsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStockStatusMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     comment                |-> Placed(13, 40),
                     stockState             |-> Placed(53, 2),
                     tradingSystemTimeStamp |-> Placed(55, 8),
                     listingMarket          |-> Placed(63, 1),
                     productType            |-> Placed(64, 1) ],
         sent  |-> Placed(1, 64) ] >>

(* Stock Status Message writes every byte where the model places it, and reads it from there *)
LayoutStockStatusMessage ==
    \A at \in DOMAIN LaidStockStatusMessage :
        LET laid == LaidStockStatusMessage[at]
            read == DecodeStockStatusMessage(laid.sent)
        IN  /\ EncodeStockStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     tradeNumber            |-> Placed(13, 4),
                     price                  |-> Placed(17, 8),
                     volume                 |-> Placed(25, 4),
                     buyBrokerNumber        |-> Placed(29, 2),
                     buyOrderId             |-> Placed(31, 8),
                     buyDisplayVolume       |-> Placed(39, 4),
                     sellBrokerNumber       |-> Placed(43, 2),
                     sellOrderId            |-> Placed(45, 8),
                     sellDisplayVolume      |-> Placed(53, 4),
                     bypass                 |-> Placed(57, 1),
                     tradeTimeStamp         |-> Placed(58, 4),
                     crossType              |-> Placed(62, 1),
                     tradingSystemTimeStamp |-> Placed(63, 8),
                     listingMarket          |-> Placed(71, 1),
                     productType            |-> Placed(72, 1),
                     tradeDate              |-> Placed(73, 4),
                     isMidOnly              |-> Placed(77, 1),
                     isDark                 |-> Placed(78, 1),
                     isConditional          |-> Placed(79, 1) ],
         sent  |-> Placed(1, 79) ] >>

(* Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessage ==
    \A at \in DOMAIN LaidTradeReportMessage :
        LET laid == LaidTradeReportMessage[at]
            read == DecodeTradeReportMessage(laid.sent)
        IN  /\ EncodeTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Terms Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportTermsMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     tradeNumber            |-> Placed(13, 4),
                     price                  |-> Placed(17, 8),
                     volume                 |-> Placed(25, 4),
                     buyBrokerNumber        |-> Placed(29, 2),
                     buyOrderId             |-> Placed(31, 8),
                     buyDisplayVolume       |-> Placed(39, 4),
                     sellBrokerNumber       |-> Placed(43, 2),
                     sellOrderId            |-> Placed(45, 8),
                     sellDisplayVolume      |-> Placed(53, 4),
                     tradeTimeStamp         |-> Placed(57, 4),
                     nonResident            |-> Placed(61, 1),
                     settlementTerms        |-> Placed(62, 1),
                     settlementDate         |-> Placed(63, 4),
                     crossType              |-> Placed(67, 1),
                     tradingSystemTimeStamp |-> Placed(68, 8) ],
         sent  |-> Placed(1, 75) ] >>

(* Trade Report Terms Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportTermsMessage ==
    \A at \in DOMAIN LaidTradeReportTermsMessage :
        LET laid == LaidTradeReportTermsMessage[at]
            read == DecodeTradeReportTermsMessage(laid.sent)
        IN  /\ EncodeTradeReportTermsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancelled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelledMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     tradeNumber            |-> Placed(13, 4),
                     tradingSystemTimeStamp |-> Placed(17, 8),
                     listingMarket          |-> Placed(25, 1),
                     productType            |-> Placed(26, 1),
                     tradeDate              |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Trade Cancelled Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelledMessage ==
    \A at \in DOMAIN LaidTradeCancelledMessage :
        LET laid == LaidTradeCancelledMessage[at]
            read == DecodeTradeCancelledMessage(laid.sent)
        IN  /\ EncodeTradeCancelledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancelled Terms Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelledTermsMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     tradeNumber            |-> Placed(13, 4),
                     tradingSystemTimeStamp |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Trade Cancelled Terms Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelledTermsMessage ==
    \A at \in DOMAIN LaidTradeCancelledTermsMessage :
        LET laid == LaidTradeCancelledTermsMessage[at]
            read == DecodeTradeCancelledTermsMessage(laid.sent)
        IN  /\ EncodeTradeCancelledTermsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     tradeNumber            |-> Placed(13, 4),
                     price                  |-> Placed(17, 8),
                     volume                 |-> Placed(25, 4),
                     buyBrokerNumber        |-> Placed(29, 2),
                     sellBrokerNumber       |-> Placed(31, 2),
                     initiatedBy            |-> Placed(33, 1),
                     origTradeNumber        |-> Placed(34, 4),
                     bypass                 |-> Placed(38, 1),
                     tradeTimeStamp         |-> Placed(39, 4),
                     crossType              |-> Placed(43, 1),
                     tradingSystemTimeStamp |-> Placed(44, 8),
                     listingMarket          |-> Placed(52, 1),
                     productType            |-> Placed(53, 1),
                     tradeDate              |-> Placed(54, 4),
                     isMidOnly              |-> Placed(58, 1),
                     isDark                 |-> Placed(59, 1),
                     isConditional          |-> Placed(60, 1) ],
         sent  |-> Placed(1, 60) ] >>

(* Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionMessage ==
    \A at \in DOMAIN LaidTradeCorrectionMessage :
        LET laid == LaidTradeCorrectionMessage[at]
            read == DecodeTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Terms Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionTermsMessage ==
    << [ value |-> [ symbol                 |-> Placed(1, 12),
                     tradeNumber            |-> Placed(13, 4),
                     price                  |-> Placed(17, 8),
                     volume                 |-> Placed(25, 4),
                     buyBrokerNumber        |-> Placed(29, 2),
                     sellBrokerNumber       |-> Placed(31, 2),
                     initiatedBy            |-> Placed(33, 1),
                     origTradeNumber        |-> Placed(34, 4),
                     tradeTimeStamp         |-> Placed(38, 4),
                     nonResident            |-> Placed(42, 1),
                     settlementTerms        |-> Placed(43, 1),
                     settlementDate         |-> Placed(44, 4),
                     crossType              |-> Placed(48, 1),
                     tradingSystemTimeStamp |-> Placed(49, 8) ],
         sent  |-> Placed(1, 56) ] >>

(* Trade Correction Terms Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionTermsMessage ==
    \A at \in DOMAIN LaidTradeCorrectionTermsMessage :
        LET laid == LaidTradeCorrectionTermsMessage[at]
            read == DecodeTradeCorrectionTermsMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionTermsMessage(laid.value) = laid.sent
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
         sent  |-> <<78, 0, 74>> \o LaidBusinessHeader[1].sent \o LaidSymbolStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderBookMessageCode, body |-> LaidOrderBookMessage[1].value]],
         sent  |-> <<55, 0, 71>> \o LaidBusinessHeader[1].sent \o LaidOrderBookMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderBookTermsMessageCode, body |-> LaidOrderBookTermsMessage[1].value]],
         sent  |-> <<61, 0, 106>> \o LaidBusinessHeader[1].sent \o LaidOrderBookTermsMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> AssignCopOrdersMessageCode, body |-> LaidAssignCopOrdersMessage[1].value]],
         sent  |-> <<191, 0, 65>> \o LaidBusinessHeader[1].sent \o LaidAssignCopOrdersMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> AssignCopNoOrdersMessageCode, body |-> LaidAssignCopNoOrdersMessage[1].value]],
         sent  |-> <<40, 0, 66>> \o LaidBusinessHeader[1].sent \o LaidAssignCopNoOrdersMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> AssignLimitMessageCode, body |-> LaidAssignLimitMessage[1].value]],
         sent  |-> <<55, 1, 67>> \o LaidBusinessHeader[1].sent \o LaidAssignLimitMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> MarketStateUpdateMessageCode, body |-> LaidMarketStateUpdateMessage[1].value]],
         sent  |-> <<22, 0, 69>> \o LaidBusinessHeader[1].sent \o LaidMarketStateUpdateMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> MocImbalanceMessageCode, body |-> LaidMocImbalanceMessage[1].value]],
         sent  |-> <<74, 0, 70>> \o LaidBusinessHeader[1].sent \o LaidMocImbalanceMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderBookedMessageCode, body |-> LaidOrderBookedMessage[1].value]],
         sent  |-> <<63, 0, 80>> \o LaidBusinessHeader[1].sent \o LaidOrderBookedMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderBookedTermsMessageCode, body |-> LaidOrderBookedTermsMessage[1].value]],
         sent  |-> <<69, 0, 109>> \o LaidBusinessHeader[1].sent \o LaidOrderBookedTermsMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderCancelledMessageCode, body |-> LaidOrderCancelledMessage[1].value]],
         sent  |-> <<43, 0, 81>> \o LaidBusinessHeader[1].sent \o LaidOrderCancelledMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderCancelledTermsMessageCode, body |-> LaidOrderCancelledTermsMessage[1].value]],
         sent  |-> <<43, 0, 110>> \o LaidBusinessHeader[1].sent \o LaidOrderCancelledTermsMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderPriceTimeAssignedMessageCode, body |-> LaidOrderPriceTimeAssignedMessage[1].value]],
         sent  |-> <<63, 0, 82>> \o LaidBusinessHeader[1].sent \o LaidOrderPriceTimeAssignedMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> OrderPriceTimeAssignedTermsMessageCode, body |-> LaidOrderPriceTimeAssignedTermsMessage[1].value]],
         sent  |-> <<63, 0, 111>> \o LaidBusinessHeader[1].sent \o LaidOrderPriceTimeAssignedTermsMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> StockStatusMessageCode, body |-> LaidStockStatusMessage[1].value]],
         sent  |-> <<76, 0, 73>> \o LaidBusinessHeader[1].sent \o LaidStockStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value]],
         sent  |-> <<91, 0, 83>> \o LaidBusinessHeader[1].sent \o LaidTradeReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeReportTermsMessageCode, body |-> LaidTradeReportTermsMessage[1].value]],
         sent  |-> <<87, 0, 112>> \o LaidBusinessHeader[1].sent \o LaidTradeReportTermsMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeCancelledMessageCode, body |-> LaidTradeCancelledMessage[1].value]],
         sent  |-> <<42, 0, 84>> \o LaidBusinessHeader[1].sent \o LaidTradeCancelledMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeCancelledTermsMessageCode, body |-> LaidTradeCancelledTermsMessage[1].value]],
         sent  |-> <<36, 0, 113>> \o LaidBusinessHeader[1].sent \o LaidTradeCancelledTermsMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value]],
         sent  |-> <<72, 0, 85>> \o LaidBusinessHeader[1].sent \o LaidTradeCorrectionMessage[1].sent ],
       [ value |-> [first EXCEPT !.businessMessage = [tag |-> TradeCorrectionTermsMessageCode, body |-> LaidTradeCorrectionTermsMessage[1].value]],
         sent  |-> <<68, 0, 114>> \o LaidBusinessHeader[1].sent \o LaidTradeCorrectionTermsMessage[1].sent ] >>

(* Body writes every byte where the model places it, and reads it from there *)
LayoutBody ==
    \A at \in DOMAIN LaidBody :
        LET laid == LaidBody[at]
            read == DecodeBody(laid.sent)
        IN  /\ EncodeBody(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ack laid out: what each field holds, and the bytes the model sends it as *)
LaidAck ==
    << [ value |-> [ adminId |-> Placed(4, 1),
                     body    |-> <<LaidBody[1].value, LaidBody[2].value>> ],
         sent  |-> <<137, 0, 52>> \o Placed(4, 1) \o LaidBody[1].sent \o LaidBody[2].sent ] >>

(* Ack writes every byte where the model places it, and reads it from there *)
LayoutAck ==
    \A at \in DOMAIN LaidAck :
        LET laid == LaidAck[at]
            read == DecodeAck(laid.sent)
        IN  /\ EncodeAck(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Jump Record laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceJumpRecord ==
    << [ value |-> [ sourceId         |-> Placed(1, 1),
                     streamId         |-> Placed(2, 2),
                     sequence0        |-> Placed(4, 1),
                     sequence1Current |-> Placed(5, 4),
                     sequence1New     |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Sequence Jump Record writes every byte where the model places it, and reads it from there *)
LayoutSequenceJumpRecord ==
    \A at \in DOMAIN LaidSequenceJumpRecord :
        LET laid == LaidSequenceJumpRecord[at]
            read == DecodeSequenceJumpRecord(laid.sent)
        IN  /\ EncodeSequenceJumpRecord(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Jump laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceJump ==
    << [ value |-> [ adminId            |-> Placed(4, 1),
                     reasonCode         |-> Placed(5, 1),
                     sequenceJumpRecord |-> <<LaidSequenceJumpRecord[1].value, LaidSequenceJumpRecord[1].value>> ],
         sent  |-> <<29, 0, 54>> \o Placed(4, 2) \o LaidSequenceJumpRecord[1].sent \o LaidSequenceJumpRecord[1].sent ] >>

(* Sequence Jump writes every byte where the model places it, and reads it from there *)
LayoutSequenceJump ==
    \A at \in DOMAIN LaidSequenceJump :
        LET laid == LaidSequenceJump[at]
            read == DecodeSequenceJump(laid.sent)
        IN  /\ EncodeSequenceJump(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rejected Business Header laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectedBusinessHeader ==
    << [ value |-> [ rejectedMsgLength |-> Placed(1, 2),
                     msgType           |-> Placed(3, 1),
                     msgVersion        |-> Placed(4, 1),
                     sourceId          |-> Placed(5, 1),
                     streamId          |-> Placed(6, 2),
                     sequence0         |-> Placed(8, 1),
                     rejectedSequence1 |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Rejected Business Header writes every byte where the model places it, and reads it from there *)
LayoutRejectedBusinessHeader ==
    \A at \in DOMAIN LaidRejectedBusinessHeader :
        LET laid == LaidRejectedBusinessHeader[at]
            read == DecodeRejectedBusinessHeader(laid.sent)
        IN  /\ EncodeRejectedBusinessHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject laid out: what each field holds, and the bytes the model sends it as *)
LaidReject ==
    << [ value |-> [ adminId                |-> Placed(4, 1),
                     rejectCode             |-> Placed(5, 1),
                     rejectSubcode          |-> Placed(6, 1),
                     rejectMessage          |-> Placed(7, 30),
                     rejectedBusinessHeader |-> <<LaidRejectedBusinessHeader[1].value, LaidRejectedBusinessHeader[1].value>> ],
         sent  |-> <<60, 0, 57>> \o Placed(4, 33) \o LaidRejectedBusinessHeader[1].sent \o LaidRejectedBusinessHeader[1].sent ] >>

(* Reject writes every byte where the model places it, and reads it from there *)
LayoutReject ==
    \A at \in DOMAIN LaidReject :
        LET laid == LaidReject[at]
            read == DecodeReject(laid.sent)
        IN  /\ EncodeReject(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidServerFrameTail ==
    << [ value |-> [ serverBody |-> [tag |-> HeartbeatBodyCode, body |-> LaidHeartbeatBody[1].value] ],
         sent  |-> LaidHeartbeatBody[1].sent ],
       [ value |-> [ serverBody |-> [tag |-> LoginResponseCode, body |-> LaidLoginResponse[1].value] ],
         sent  |-> LaidLoginResponse[1].sent ],
       [ value |-> [ serverBody |-> [tag |-> AckCode, body |-> LaidAck[1].value] ],
         sent  |-> LaidAck[1].sent ],
       [ value |-> [ serverBody |-> [tag |-> SequenceJumpCode, body |-> LaidSequenceJump[1].value] ],
         sent  |-> LaidSequenceJump[1].sent ],
       [ value |-> [ serverBody |-> [tag |-> RejectCode, body |-> LaidReject[1].value] ],
         sent  |-> LaidReject[1].sent ] >>

(* Server Frame writes every byte where the model places it, and reads it from there *)
LayoutServerFrameTail ==
    \A at \in DOMAIN LaidServerFrameTail :
        LET laid == LaidServerFrameTail[at]
            read == DecodeServerFrameTail(laid.sent)
        IN  /\ EncodeServerFrameTail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidServerFrame ==
    LET first ==
            [ startOfFrame       |-> Placed(1, 1),
              protocolName       |-> Placed(2, 1),
              protocolVersion    |-> Placed(3, 1),
              sessionId          |-> Placed(6, 4),
              ackRequiredPossDup |-> Placed(10, 1),
              numBody            |-> 11,
              serverFrameTail    |-> [there |-> TRUE, value |-> LaidServerFrameTail[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 3) \o <<28, 0>> \o Placed(6, 5) \o <<11>> \o LaidServerFrameTail[1].sent ],
       [ value |-> [first EXCEPT !.serverFrameTail = WithoutServerFrameTail],
         sent  |-> Placed(1, 3) \o <<6, 0>> \o Placed(6, 5) \o <<11>> ] >>

(* Server Frame writes every byte where the model places it, and reads it from there *)
LayoutServerFrame ==
    \A at \in DOMAIN LaidServerFrame :
        LET laid == LaidServerFrame[at]
            read == DecodeServerFrame(laid.sent)
        IN  /\ EncodeServerFrame(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverFrame |-> <<LaidServerFrame[1].value, LaidServerFrame[2].value>> ],
         sent  |-> LaidServerFrame[1].sent \o LaidServerFrame[2].sent ] >>

(* Server Packet writes every byte where the model places it, and reads it from there *)
LayoutServerPacket ==
    \A at \in DOMAIN LaidServerPacket :
        LET laid == LaidServerPacket[at]
            read == DecodeServerPacket(laid.sent)
        IN  /\ EncodeServerPacket(laid.value) = laid.sent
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

-------------- MODULE C1Options_MulticastDepthOfBook_v2_41_64 --------------
(***************************************************************************)
(* Chicago Board Options Exchange Multicast Depth Of Book v2.41.64         *)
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
(* Ox Time Reference Message: 16 bytes                                     *)
(***************************************************************************)

OxTimeReferenceMessage ==
    [ midnightReference : Sample(4),
      time              : Sample(4),
      timeOffset        : Sample(4),
      tradeDate         : Sample(4) ]

EncodeOxTimeReferenceMessage(message) ==
    message.midnightReference
        \o message.time
        \o message.timeOffset
        \o message.tradeDate

DecodeOxTimeReferenceMessage(bytes) ==
    LET midnightReference == ReadBytes(bytes, 4) IN IF ~midnightReference.ok THEN Fail ELSE
    LET time == ReadBytes(midnightReference.rest, 4) IN IF ~time.ok THEN Fail ELSE
    LET timeOffset == ReadBytes(time.rest, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(timeOffset.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    Ok([ midnightReference |-> midnightReference.value,
         time              |-> time.value,
         timeOffset        |-> timeOffset.value,
         tradeDate         |-> tradeDate.value ], tradeDate.rest)

ZeroOxTimeReferenceMessage ==
    [ midnightReference |-> [i \in 1 .. 4 |-> 0],
      time              |-> [i \in 1 .. 4 |-> 0],
      timeOffset        |-> [i \in 1 .. 4 |-> 0],
      tradeDate         |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Time Reference Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTimeReferenceMessage ==
    { ZeroOxTimeReferenceMessage }
        \cup { [ZeroOxTimeReferenceMessage EXCEPT !.midnightReference = one] : one \in Sample(4) }
        \cup { [ZeroOxTimeReferenceMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroOxTimeReferenceMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxTimeReferenceMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Time Message: 8 bytes                                                *)
(***************************************************************************)

OxTimeMessage ==
    [ time      : Sample(4),
      epochTime : Sample(4) ]

EncodeOxTimeMessage(message) ==
    message.time
        \o message.epochTime

DecodeOxTimeMessage(bytes) ==
    LET time == ReadBytes(bytes, 4) IN IF ~time.ok THEN Fail ELSE
    LET epochTime == ReadBytes(time.rest, 4) IN IF ~epochTime.ok THEN Fail ELSE
    Ok([ time      |-> time.value,
         epochTime |-> epochTime.value ], epochTime.rest)

ZeroOxTimeMessage ==
    [ time      |-> [i \in 1 .. 4 |-> 0],
      epochTime |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Time Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTimeMessage ==
    { ZeroOxTimeMessage }
        \cup { [ZeroOxTimeMessage EXCEPT !.time = one] : one \in Sample(4) }
        \cup { [ZeroOxTimeMessage EXCEPT !.epochTime = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Unit Clear Message: 4 bytes                                          *)
(***************************************************************************)

OxUnitClearMessage ==
    [ timeOffset : Sample(4) ]

EncodeOxUnitClearMessage(message) ==
    message.timeOffset

DecodeOxUnitClearMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroOxUnitClearMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Unit Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedOxUnitClearMessage ==
    { ZeroOxUnitClearMessage }
        \cup { [ZeroOxUnitClearMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Transaction Begin Message: 4 bytes                                   *)
(***************************************************************************)

OxTransactionBeginMessage ==
    [ timeOffset : Sample(4) ]

EncodeOxTransactionBeginMessage(message) ==
    message.timeOffset

DecodeOxTransactionBeginMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroOxTransactionBeginMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Transaction Begin Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTransactionBeginMessage ==
    { ZeroOxTransactionBeginMessage }
        \cup { [ZeroOxTransactionBeginMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Transaction End Message: 4 bytes                                     *)
(***************************************************************************)

OxTransactionEndMessage ==
    [ timeOffset : Sample(4) ]

EncodeOxTransactionEndMessage(message) ==
    message.timeOffset

DecodeOxTransactionEndMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroOxTransactionEndMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Transaction End Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTransactionEndMessage ==
    { ZeroOxTransactionEndMessage }
        \cup { [ZeroOxTransactionEndMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Add Order Long Message: 32 bytes                                     *)
(***************************************************************************)

OxAddOrderLongMessage ==
    [ timeOffset    : Sample(4),
      orderId       : Sample(8),
      sideIndicator : Sample(1),
      quantityLong  : Sample(4),
      symbol        : Sample(6),
      priceLong     : Sample(8),
      addFlags      : Sample(1) ]

EncodeOxAddOrderLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.symbol
        \o message.priceLong
        \o message.addFlags

DecodeOxAddOrderLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET symbol == ReadBytes(quantityLong.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET priceLong == ReadBytes(symbol.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET addFlags == ReadBytes(priceLong.rest, 1) IN IF ~addFlags.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         orderId       |-> orderId.value,
         sideIndicator |-> sideIndicator.value,
         quantityLong  |-> quantityLong.value,
         symbol        |-> symbol.value,
         priceLong     |-> priceLong.value,
         addFlags      |-> addFlags.value ], addFlags.rest)

ZeroOxAddOrderLongMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      sideIndicator |-> [i \in 1 .. 1 |-> 0],
      quantityLong  |-> [i \in 1 .. 4 |-> 0],
      symbol        |-> [i \in 1 .. 6 |-> 0],
      priceLong     |-> [i \in 1 .. 8 |-> 0],
      addFlags      |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Add Order Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOxAddOrderLongMessage ==
    { ZeroOxAddOrderLongMessage }
        \cup { [ZeroOxAddOrderLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAddOrderLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxAddOrderLongMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxAddOrderLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroOxAddOrderLongMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroOxAddOrderLongMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxAddOrderLongMessage EXCEPT !.addFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Add Order Short Message: 24 bytes                                    *)
(***************************************************************************)

OxAddOrderShortMessage ==
    [ timeOffset    : Sample(4),
      orderId       : Sample(8),
      sideIndicator : Sample(1),
      quantityShort : Sample(2),
      symbol        : Sample(6),
      priceShort    : Sample(2),
      addFlags      : Sample(1) ]

EncodeOxAddOrderShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityShort
        \o message.symbol
        \o message.priceShort
        \o message.addFlags

DecodeOxAddOrderShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(sideIndicator.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    LET symbol == ReadBytes(quantityShort.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET priceShort == ReadBytes(symbol.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET addFlags == ReadBytes(priceShort.rest, 1) IN IF ~addFlags.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         orderId       |-> orderId.value,
         sideIndicator |-> sideIndicator.value,
         quantityShort |-> quantityShort.value,
         symbol        |-> symbol.value,
         priceShort    |-> priceShort.value,
         addFlags      |-> addFlags.value ], addFlags.rest)

ZeroOxAddOrderShortMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      sideIndicator |-> [i \in 1 .. 1 |-> 0],
      quantityShort |-> [i \in 1 .. 2 |-> 0],
      symbol        |-> [i \in 1 .. 6 |-> 0],
      priceShort    |-> [i \in 1 .. 2 |-> 0],
      addFlags      |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Add Order Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOxAddOrderShortMessage ==
    { ZeroOxAddOrderShortMessage }
        \cup { [ZeroOxAddOrderShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAddOrderShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxAddOrderShortMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxAddOrderShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }
        \cup { [ZeroOxAddOrderShortMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroOxAddOrderShortMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroOxAddOrderShortMessage EXCEPT !.addFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Add Order Expanded Message: 48 bytes                                 *)
(***************************************************************************)

OxAddOrderExpandedMessage ==
    [ timeOffset        : Sample(4),
      orderId           : Sample(8),
      sideIndicator     : Sample(1),
      quantityLong      : Sample(4),
      expandedSymbol    : Sample(8),
      priceLong         : Sample(8),
      addFlags          : Sample(1),
      participantId     : Sample(4),
      customerIndicator : Sample(1),
      clientId          : Sample(4),
      reserved5         : Sample(5) ]

EncodeOxAddOrderExpandedMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.expandedSymbol
        \o message.priceLong
        \o message.addFlags
        \o message.participantId
        \o message.customerIndicator
        \o message.clientId
        \o message.reserved5

DecodeOxAddOrderExpandedMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET expandedSymbol == ReadBytes(quantityLong.rest, 8) IN IF ~expandedSymbol.ok THEN Fail ELSE
    LET priceLong == ReadBytes(expandedSymbol.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET addFlags == ReadBytes(priceLong.rest, 1) IN IF ~addFlags.ok THEN Fail ELSE
    LET participantId == ReadBytes(addFlags.rest, 4) IN IF ~participantId.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(participantId.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET clientId == ReadBytes(customerIndicator.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    LET reserved5 == ReadBytes(clientId.rest, 5) IN IF ~reserved5.ok THEN Fail ELSE
    Ok([ timeOffset        |-> timeOffset.value,
         orderId           |-> orderId.value,
         sideIndicator     |-> sideIndicator.value,
         quantityLong      |-> quantityLong.value,
         expandedSymbol    |-> expandedSymbol.value,
         priceLong         |-> priceLong.value,
         addFlags          |-> addFlags.value,
         participantId     |-> participantId.value,
         customerIndicator |-> customerIndicator.value,
         clientId          |-> clientId.value,
         reserved5         |-> reserved5.value ], reserved5.rest)

ZeroOxAddOrderExpandedMessage ==
    [ timeOffset        |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      sideIndicator     |-> [i \in 1 .. 1 |-> 0],
      quantityLong      |-> [i \in 1 .. 4 |-> 0],
      expandedSymbol    |-> [i \in 1 .. 8 |-> 0],
      priceLong         |-> [i \in 1 .. 8 |-> 0],
      addFlags          |-> [i \in 1 .. 1 |-> 0],
      participantId     |-> [i \in 1 .. 4 |-> 0],
      customerIndicator |-> [i \in 1 .. 1 |-> 0],
      clientId          |-> [i \in 1 .. 4 |-> 0],
      reserved5         |-> [i \in 1 .. 5 |-> 0] ]

(* Ox Add Order Expanded Message at zero, then each field in turn at the values it is checked at *)
CheckedOxAddOrderExpandedMessage ==
    { ZeroOxAddOrderExpandedMessage }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.expandedSymbol = one] : one \in Sample(8) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.addFlags = one] : one \in Sample(1) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.participantId = one] : one \in Sample(4) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.clientId = one] : one \in Sample(4) }
        \cup { [ZeroOxAddOrderExpandedMessage EXCEPT !.reserved5 = one] : one \in Sample(5) }

(***************************************************************************)
(* Ox Order Executed Message: 25 bytes                                     *)
(***************************************************************************)

OxOrderExecutedMessage ==
    [ timeOffset       : Sample(4),
      orderId          : Sample(8),
      executedQuantity : Sample(4),
      executionId      : Sample(8),
      tradeCondition   : Sample(1) ]

EncodeOxOrderExecutedMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.executedQuantity
        \o message.executionId
        \o message.tradeCondition

DecodeOxOrderExecutedMessage(bytes) ==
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

ZeroOxOrderExecutedMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 4 |-> 0],
      executionId      |-> [i \in 1 .. 8 |-> 0],
      tradeCondition   |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOxOrderExecutedMessage ==
    { ZeroOxOrderExecutedMessage }
        \cup { [ZeroOxOrderExecutedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxOrderExecutedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxOrderExecutedMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOxOrderExecutedMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOxOrderExecutedMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Order Executed At Price Size Message: 37 bytes                       *)
(***************************************************************************)

OxOrderExecutedAtPriceSizeMessage ==
    [ timeOffset        : Sample(4),
      orderId           : Sample(8),
      executedQuantity  : Sample(4),
      remainingQuantity : Sample(4),
      executionId       : Sample(8),
      priceLong         : Sample(8),
      tradeCondition    : Sample(1) ]

EncodeOxOrderExecutedAtPriceSizeMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.executedQuantity
        \o message.remainingQuantity
        \o message.executionId
        \o message.priceLong
        \o message.tradeCondition

DecodeOxOrderExecutedAtPriceSizeMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderId.rest, 4) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET remainingQuantity == ReadBytes(executedQuantity.rest, 4) IN IF ~remainingQuantity.ok THEN Fail ELSE
    LET executionId == ReadBytes(remainingQuantity.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET priceLong == ReadBytes(executionId.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(priceLong.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset        |-> timeOffset.value,
         orderId           |-> orderId.value,
         executedQuantity  |-> executedQuantity.value,
         remainingQuantity |-> remainingQuantity.value,
         executionId       |-> executionId.value,
         priceLong         |-> priceLong.value,
         tradeCondition    |-> tradeCondition.value ], tradeCondition.rest)

ZeroOxOrderExecutedAtPriceSizeMessage ==
    [ timeOffset        |-> [i \in 1 .. 4 |-> 0],
      orderId           |-> [i \in 1 .. 8 |-> 0],
      executedQuantity  |-> [i \in 1 .. 4 |-> 0],
      remainingQuantity |-> [i \in 1 .. 4 |-> 0],
      executionId       |-> [i \in 1 .. 8 |-> 0],
      priceLong         |-> [i \in 1 .. 8 |-> 0],
      tradeCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Order Executed At Price Size Message at zero, then each field in turn at the values it is checked at *)
CheckedOxOrderExecutedAtPriceSizeMessage ==
    { ZeroOxOrderExecutedAtPriceSizeMessage }
        \cup { [ZeroOxOrderExecutedAtPriceSizeMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxOrderExecutedAtPriceSizeMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxOrderExecutedAtPriceSizeMessage EXCEPT !.executedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOxOrderExecutedAtPriceSizeMessage EXCEPT !.remainingQuantity = one] : one \in Sample(4) }
        \cup { [ZeroOxOrderExecutedAtPriceSizeMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOxOrderExecutedAtPriceSizeMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxOrderExecutedAtPriceSizeMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Reduce Size Long Message: 16 bytes                                   *)
(***************************************************************************)

OxReduceSizeLongMessage ==
    [ timeOffset           : Sample(4),
      orderId              : Sample(8),
      canceledQuantityLong : Sample(4) ]

EncodeOxReduceSizeLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.canceledQuantityLong

DecodeOxReduceSizeLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET canceledQuantityLong == ReadBytes(orderId.rest, 4) IN IF ~canceledQuantityLong.ok THEN Fail ELSE
    Ok([ timeOffset           |-> timeOffset.value,
         orderId              |-> orderId.value,
         canceledQuantityLong |-> canceledQuantityLong.value ], canceledQuantityLong.rest)

ZeroOxReduceSizeLongMessage ==
    [ timeOffset           |-> [i \in 1 .. 4 |-> 0],
      orderId              |-> [i \in 1 .. 8 |-> 0],
      canceledQuantityLong |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Reduce Size Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOxReduceSizeLongMessage ==
    { ZeroOxReduceSizeLongMessage }
        \cup { [ZeroOxReduceSizeLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxReduceSizeLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxReduceSizeLongMessage EXCEPT !.canceledQuantityLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Reduce Size Short Message: 14 bytes                                  *)
(***************************************************************************)

OxReduceSizeShortMessage ==
    [ timeOffset            : Sample(4),
      orderId               : Sample(8),
      canceledQuantityShort : Sample(2) ]

EncodeOxReduceSizeShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.canceledQuantityShort

DecodeOxReduceSizeShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET canceledQuantityShort == ReadBytes(orderId.rest, 2) IN IF ~canceledQuantityShort.ok THEN Fail ELSE
    Ok([ timeOffset            |-> timeOffset.value,
         orderId               |-> orderId.value,
         canceledQuantityShort |-> canceledQuantityShort.value ], canceledQuantityShort.rest)

ZeroOxReduceSizeShortMessage ==
    [ timeOffset            |-> [i \in 1 .. 4 |-> 0],
      orderId               |-> [i \in 1 .. 8 |-> 0],
      canceledQuantityShort |-> [i \in 1 .. 2 |-> 0] ]

(* Ox Reduce Size Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOxReduceSizeShortMessage ==
    { ZeroOxReduceSizeShortMessage }
        \cup { [ZeroOxReduceSizeShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxReduceSizeShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxReduceSizeShortMessage EXCEPT !.canceledQuantityShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Ox Modify Order Long Message: 25 bytes                                  *)
(***************************************************************************)

OxModifyOrderLongMessage ==
    [ timeOffset   : Sample(4),
      orderId      : Sample(8),
      quantityLong : Sample(4),
      priceLong    : Sample(8),
      modifyFlags  : Sample(1) ]

EncodeOxModifyOrderLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.quantityLong
        \o message.priceLong
        \o message.modifyFlags

DecodeOxModifyOrderLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(orderId.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET priceLong == ReadBytes(quantityLong.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET modifyFlags == ReadBytes(priceLong.rest, 1) IN IF ~modifyFlags.ok THEN Fail ELSE
    Ok([ timeOffset   |-> timeOffset.value,
         orderId      |-> orderId.value,
         quantityLong |-> quantityLong.value,
         priceLong    |-> priceLong.value,
         modifyFlags  |-> modifyFlags.value ], modifyFlags.rest)

ZeroOxModifyOrderLongMessage ==
    [ timeOffset   |-> [i \in 1 .. 4 |-> 0],
      orderId      |-> [i \in 1 .. 8 |-> 0],
      quantityLong |-> [i \in 1 .. 4 |-> 0],
      priceLong    |-> [i \in 1 .. 8 |-> 0],
      modifyFlags  |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Modify Order Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOxModifyOrderLongMessage ==
    { ZeroOxModifyOrderLongMessage }
        \cup { [ZeroOxModifyOrderLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxModifyOrderLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxModifyOrderLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroOxModifyOrderLongMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxModifyOrderLongMessage EXCEPT !.modifyFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Modify Order Short Message: 17 bytes                                 *)
(***************************************************************************)

OxModifyOrderShortMessage ==
    [ timeOffset    : Sample(4),
      orderId       : Sample(8),
      quantityShort : Sample(2),
      priceShort    : Sample(2),
      modifyFlags   : Sample(1) ]

EncodeOxModifyOrderShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.quantityShort
        \o message.priceShort
        \o message.modifyFlags

DecodeOxModifyOrderShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(orderId.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    LET priceShort == ReadBytes(quantityShort.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET modifyFlags == ReadBytes(priceShort.rest, 1) IN IF ~modifyFlags.ok THEN Fail ELSE
    Ok([ timeOffset    |-> timeOffset.value,
         orderId       |-> orderId.value,
         quantityShort |-> quantityShort.value,
         priceShort    |-> priceShort.value,
         modifyFlags   |-> modifyFlags.value ], modifyFlags.rest)

ZeroOxModifyOrderShortMessage ==
    [ timeOffset    |-> [i \in 1 .. 4 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      quantityShort |-> [i \in 1 .. 2 |-> 0],
      priceShort    |-> [i \in 1 .. 2 |-> 0],
      modifyFlags   |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Modify Order Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOxModifyOrderShortMessage ==
    { ZeroOxModifyOrderShortMessage }
        \cup { [ZeroOxModifyOrderShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxModifyOrderShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxModifyOrderShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }
        \cup { [ZeroOxModifyOrderShortMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroOxModifyOrderShortMessage EXCEPT !.modifyFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Delete Order Message: 12 bytes                                       *)
(***************************************************************************)

OxDeleteOrderMessage ==
    [ timeOffset : Sample(4),
      orderId    : Sample(8) ]

EncodeOxDeleteOrderMessage(message) ==
    message.timeOffset
        \o message.orderId

DecodeOxDeleteOrderMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value,
         orderId    |-> orderId.value ], orderId.rest)

ZeroOxDeleteOrderMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0],
      orderId    |-> [i \in 1 .. 8 |-> 0] ]

(* Ox Delete Order Message at zero, then each field in turn at the values it is checked at *)
CheckedOxDeleteOrderMessage ==
    { ZeroOxDeleteOrderMessage }
        \cup { [ZeroOxDeleteOrderMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxDeleteOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Ox Trade Long Message: 40 bytes                                         *)
(***************************************************************************)

OxTradeLongMessage ==
    [ timeOffset     : Sample(4),
      orderId        : Sample(8),
      sideIndicator  : Sample(1),
      quantityLong   : Sample(4),
      symbol         : Sample(6),
      priceLong      : Sample(8),
      executionId    : Sample(8),
      tradeCondition : Sample(1) ]

EncodeOxTradeLongMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.symbol
        \o message.priceLong
        \o message.executionId
        \o message.tradeCondition

DecodeOxTradeLongMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET symbol == ReadBytes(quantityLong.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET priceLong == ReadBytes(symbol.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET executionId == ReadBytes(priceLong.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset     |-> timeOffset.value,
         orderId        |-> orderId.value,
         sideIndicator  |-> sideIndicator.value,
         quantityLong   |-> quantityLong.value,
         symbol         |-> symbol.value,
         priceLong      |-> priceLong.value,
         executionId    |-> executionId.value,
         tradeCondition |-> tradeCondition.value ], tradeCondition.rest)

ZeroOxTradeLongMessage ==
    [ timeOffset     |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      sideIndicator  |-> [i \in 1 .. 1 |-> 0],
      quantityLong   |-> [i \in 1 .. 4 |-> 0],
      symbol         |-> [i \in 1 .. 6 |-> 0],
      priceLong      |-> [i \in 1 .. 8 |-> 0],
      executionId    |-> [i \in 1 .. 8 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Trade Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTradeLongMessage ==
    { ZeroOxTradeLongMessage }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeLongMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Trade Short Message: 32 bytes                                        *)
(***************************************************************************)

OxTradeShortMessage ==
    [ timeOffset     : Sample(4),
      orderId        : Sample(8),
      sideIndicator  : Sample(1),
      quantityShort  : Sample(2),
      symbol         : Sample(6),
      priceShort     : Sample(2),
      executionId    : Sample(8),
      tradeCondition : Sample(1) ]

EncodeOxTradeShortMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityShort
        \o message.symbol
        \o message.priceShort
        \o message.executionId
        \o message.tradeCondition

DecodeOxTradeShortMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(sideIndicator.rest, 2) IN IF ~quantityShort.ok THEN Fail ELSE
    LET symbol == ReadBytes(quantityShort.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET priceShort == ReadBytes(symbol.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET executionId == ReadBytes(priceShort.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset     |-> timeOffset.value,
         orderId        |-> orderId.value,
         sideIndicator  |-> sideIndicator.value,
         quantityShort  |-> quantityShort.value,
         symbol         |-> symbol.value,
         priceShort     |-> priceShort.value,
         executionId    |-> executionId.value,
         tradeCondition |-> tradeCondition.value ], tradeCondition.rest)

ZeroOxTradeShortMessage ==
    [ timeOffset     |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      sideIndicator  |-> [i \in 1 .. 1 |-> 0],
      quantityShort  |-> [i \in 1 .. 2 |-> 0],
      symbol         |-> [i \in 1 .. 6 |-> 0],
      priceShort     |-> [i \in 1 .. 2 |-> 0],
      executionId    |-> [i \in 1 .. 8 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Trade Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTradeShortMessage ==
    { ZeroOxTradeShortMessage }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.quantityShort = one] : one \in Sample(2) }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeShortMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Trade Expanded Message: 42 bytes                                     *)
(***************************************************************************)

OxTradeExpandedMessage ==
    [ timeOffset     : Sample(4),
      orderId        : Sample(8),
      sideIndicator  : Sample(1),
      quantityLong   : Sample(4),
      expandedSymbol : Sample(8),
      priceLong      : Sample(8),
      executionId    : Sample(8),
      tradeCondition : Sample(1) ]

EncodeOxTradeExpandedMessage(message) ==
    message.timeOffset
        \o message.orderId
        \o message.sideIndicator
        \o message.quantityLong
        \o message.expandedSymbol
        \o message.priceLong
        \o message.executionId
        \o message.tradeCondition

DecodeOxTradeExpandedMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET orderId == ReadBytes(timeOffset.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(orderId.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(sideIndicator.rest, 4) IN IF ~quantityLong.ok THEN Fail ELSE
    LET expandedSymbol == ReadBytes(quantityLong.rest, 8) IN IF ~expandedSymbol.ok THEN Fail ELSE
    LET priceLong == ReadBytes(expandedSymbol.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET executionId == ReadBytes(priceLong.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(executionId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    Ok([ timeOffset     |-> timeOffset.value,
         orderId        |-> orderId.value,
         sideIndicator  |-> sideIndicator.value,
         quantityLong   |-> quantityLong.value,
         expandedSymbol |-> expandedSymbol.value,
         priceLong      |-> priceLong.value,
         executionId    |-> executionId.value,
         tradeCondition |-> tradeCondition.value ], tradeCondition.rest)

ZeroOxTradeExpandedMessage ==
    [ timeOffset     |-> [i \in 1 .. 4 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      sideIndicator  |-> [i \in 1 .. 1 |-> 0],
      quantityLong   |-> [i \in 1 .. 4 |-> 0],
      expandedSymbol |-> [i \in 1 .. 8 |-> 0],
      priceLong      |-> [i \in 1 .. 8 |-> 0],
      executionId    |-> [i \in 1 .. 8 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Trade Expanded Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTradeExpandedMessage ==
    { ZeroOxTradeExpandedMessage }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.quantityLong = one] : one \in Sample(4) }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.expandedSymbol = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOxTradeExpandedMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Trade Break Message: 12 bytes                                        *)
(***************************************************************************)

OxTradeBreakMessage ==
    [ timeOffset  : Sample(4),
      executionId : Sample(8) ]

EncodeOxTradeBreakMessage(message) ==
    message.timeOffset
        \o message.executionId

DecodeOxTradeBreakMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET executionId == ReadBytes(timeOffset.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    Ok([ timeOffset  |-> timeOffset.value,
         executionId |-> executionId.value ], executionId.rest)

ZeroOxTradeBreakMessage ==
    [ timeOffset  |-> [i \in 1 .. 4 |-> 0],
      executionId |-> [i \in 1 .. 8 |-> 0] ]

(* Ox Trade Break Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTradeBreakMessage ==
    { ZeroOxTradeBreakMessage }
        \cup { [ZeroOxTradeBreakMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxTradeBreakMessage EXCEPT !.executionId = one] : one \in Sample(8) }

(***************************************************************************)
(* Ox End Of Session: 4 bytes                                              *)
(***************************************************************************)

OxEndOfSession ==
    [ timeOffset : Sample(4) ]

EncodeOxEndOfSession(message) ==
    message.timeOffset

DecodeOxEndOfSession(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value ], timeOffset.rest)

ZeroOxEndOfSession ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0] ]

(* Ox End Of Session at zero, then each field in turn at the values it is checked at *)
CheckedOxEndOfSession ==
    { ZeroOxEndOfSession }
        \cup { [ZeroOxEndOfSession EXCEPT !.timeOffset = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Symbol Mapping Message: 36 bytes                                     *)
(***************************************************************************)

OxSymbolMappingMessage ==
    [ feedSymbol      : Sample(6),
      osiSymbol       : Sample(21),
      symbolCondition : Sample(1),
      underlying      : Sample(8) ]

EncodeOxSymbolMappingMessage(message) ==
    message.feedSymbol
        \o message.osiSymbol
        \o message.symbolCondition
        \o message.underlying

DecodeOxSymbolMappingMessage(bytes) ==
    LET feedSymbol == ReadBytes(bytes, 6) IN IF ~feedSymbol.ok THEN Fail ELSE
    LET osiSymbol == ReadBytes(feedSymbol.rest, 21) IN IF ~osiSymbol.ok THEN Fail ELSE
    LET symbolCondition == ReadBytes(osiSymbol.rest, 1) IN IF ~symbolCondition.ok THEN Fail ELSE
    LET underlying == ReadBytes(symbolCondition.rest, 8) IN IF ~underlying.ok THEN Fail ELSE
    Ok([ feedSymbol      |-> feedSymbol.value,
         osiSymbol       |-> osiSymbol.value,
         symbolCondition |-> symbolCondition.value,
         underlying      |-> underlying.value ], underlying.rest)

ZeroOxSymbolMappingMessage ==
    [ feedSymbol      |-> [i \in 1 .. 6 |-> 0],
      osiSymbol       |-> [i \in 1 .. 21 |-> 0],
      symbolCondition |-> [i \in 1 .. 1 |-> 0],
      underlying      |-> [i \in 1 .. 8 |-> 0] ]

(* Ox Symbol Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedOxSymbolMappingMessage ==
    { ZeroOxSymbolMappingMessage }
        \cup { [ZeroOxSymbolMappingMessage EXCEPT !.feedSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOxSymbolMappingMessage EXCEPT !.osiSymbol = one] : one \in Sample(21) }
        \cup { [ZeroOxSymbolMappingMessage EXCEPT !.symbolCondition = one] : one \in Sample(1) }
        \cup { [ZeroOxSymbolMappingMessage EXCEPT !.underlying = one] : one \in Sample(8) }

(***************************************************************************)
(* Ox Trading Status Message: 16 bytes                                     *)
(***************************************************************************)

OxTradingStatusMessage ==
    [ timeOffset       : Sample(4),
      symbol           : Sample(6),
      reserved2        : Sample(2),
      tradingStatus    : Sample(1),
      reserved1        : Sample(1),
      gthTradingStatus : Sample(1),
      secondReserved1  : Sample(1) ]

EncodeOxTradingStatusMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.reserved2
        \o message.tradingStatus
        \o message.reserved1
        \o message.gthTradingStatus
        \o message.secondReserved1

DecodeOxTradingStatusMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(symbol.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(reserved2.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(tradingStatus.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET gthTradingStatus == ReadBytes(reserved1.rest, 1) IN IF ~gthTradingStatus.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(gthTradingStatus.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    Ok([ timeOffset       |-> timeOffset.value,
         symbol           |-> symbol.value,
         reserved2        |-> reserved2.value,
         tradingStatus    |-> tradingStatus.value,
         reserved1        |-> reserved1.value,
         gthTradingStatus |-> gthTradingStatus.value,
         secondReserved1  |-> secondReserved1.value ], secondReserved1.rest)

ZeroOxTradingStatusMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      symbol           |-> [i \in 1 .. 6 |-> 0],
      reserved2        |-> [i \in 1 .. 2 |-> 0],
      tradingStatus    |-> [i \in 1 .. 1 |-> 0],
      reserved1        |-> [i \in 1 .. 1 |-> 0],
      gthTradingStatus |-> [i \in 1 .. 1 |-> 0],
      secondReserved1  |-> [i \in 1 .. 1 |-> 0] ]

(* Ox Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedOxTradingStatusMessage ==
    { ZeroOxTradingStatusMessage }
        \cup { [ZeroOxTradingStatusMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxTradingStatusMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroOxTradingStatusMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroOxTradingStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroOxTradingStatusMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOxTradingStatusMessage EXCEPT !.gthTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroOxTradingStatusMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Ox Width Update Message: 17 bytes                                       *)
(***************************************************************************)

OxWidthUpdateMessage ==
    [ timeOffset : Sample(4),
      underlying : Sample(8),
      widthType  : Sample(1),
      multiplier : Sample(4) ]

EncodeOxWidthUpdateMessage(message) ==
    message.timeOffset
        \o message.underlying
        \o message.widthType
        \o message.multiplier

DecodeOxWidthUpdateMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET underlying == ReadBytes(timeOffset.rest, 8) IN IF ~underlying.ok THEN Fail ELSE
    LET widthType == ReadBytes(underlying.rest, 1) IN IF ~widthType.ok THEN Fail ELSE
    LET multiplier == ReadBytes(widthType.rest, 4) IN IF ~multiplier.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value,
         underlying |-> underlying.value,
         widthType  |-> widthType.value,
         multiplier |-> multiplier.value ], multiplier.rest)

ZeroOxWidthUpdateMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0],
      underlying |-> [i \in 1 .. 8 |-> 0],
      widthType  |-> [i \in 1 .. 1 |-> 0],
      multiplier |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Width Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOxWidthUpdateMessage ==
    { ZeroOxWidthUpdateMessage }
        \cup { [ZeroOxWidthUpdateMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxWidthUpdateMessage EXCEPT !.underlying = one] : one \in Sample(8) }
        \cup { [ZeroOxWidthUpdateMessage EXCEPT !.widthType = one] : one \in Sample(1) }
        \cup { [ZeroOxWidthUpdateMessage EXCEPT !.multiplier = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Options Auction Update Message: 62 bytes                             *)
(***************************************************************************)

OxOptionsAuctionUpdateMessage ==
    [ timeOffset                : Sample(4),
      expandedSymbol            : Sample(8),
      auctionType               : Sample(1),
      referencePrice            : Sample(8),
      buyContracts              : Sample(4),
      sellContracts             : Sample(4),
      indicativePrice           : Sample(8),
      auctionOnlyPrice          : Sample(8),
      openingCondition          : Sample(1),
      compositeMarketBidPrice   : Sample(8),
      compositeMarketOfferPrice : Sample(8) ]

EncodeOxOptionsAuctionUpdateMessage(message) ==
    message.timeOffset
        \o message.expandedSymbol
        \o message.auctionType
        \o message.referencePrice
        \o message.buyContracts
        \o message.sellContracts
        \o message.indicativePrice
        \o message.auctionOnlyPrice
        \o message.openingCondition
        \o message.compositeMarketBidPrice
        \o message.compositeMarketOfferPrice

DecodeOxOptionsAuctionUpdateMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET expandedSymbol == ReadBytes(timeOffset.rest, 8) IN IF ~expandedSymbol.ok THEN Fail ELSE
    LET auctionType == ReadBytes(expandedSymbol.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(auctionType.rest, 8) IN IF ~referencePrice.ok THEN Fail ELSE
    LET buyContracts == ReadBytes(referencePrice.rest, 4) IN IF ~buyContracts.ok THEN Fail ELSE
    LET sellContracts == ReadBytes(buyContracts.rest, 4) IN IF ~sellContracts.ok THEN Fail ELSE
    LET indicativePrice == ReadBytes(sellContracts.rest, 8) IN IF ~indicativePrice.ok THEN Fail ELSE
    LET auctionOnlyPrice == ReadBytes(indicativePrice.rest, 8) IN IF ~auctionOnlyPrice.ok THEN Fail ELSE
    LET openingCondition == ReadBytes(auctionOnlyPrice.rest, 1) IN IF ~openingCondition.ok THEN Fail ELSE
    LET compositeMarketBidPrice == ReadBytes(openingCondition.rest, 8) IN IF ~compositeMarketBidPrice.ok THEN Fail ELSE
    LET compositeMarketOfferPrice == ReadBytes(compositeMarketBidPrice.rest, 8) IN IF ~compositeMarketOfferPrice.ok THEN Fail ELSE
    Ok([ timeOffset                |-> timeOffset.value,
         expandedSymbol            |-> expandedSymbol.value,
         auctionType               |-> auctionType.value,
         referencePrice            |-> referencePrice.value,
         buyContracts              |-> buyContracts.value,
         sellContracts             |-> sellContracts.value,
         indicativePrice           |-> indicativePrice.value,
         auctionOnlyPrice          |-> auctionOnlyPrice.value,
         openingCondition          |-> openingCondition.value,
         compositeMarketBidPrice   |-> compositeMarketBidPrice.value,
         compositeMarketOfferPrice |-> compositeMarketOfferPrice.value ], compositeMarketOfferPrice.rest)

ZeroOxOptionsAuctionUpdateMessage ==
    [ timeOffset                |-> [i \in 1 .. 4 |-> 0],
      expandedSymbol            |-> [i \in 1 .. 8 |-> 0],
      auctionType               |-> [i \in 1 .. 1 |-> 0],
      referencePrice            |-> [i \in 1 .. 8 |-> 0],
      buyContracts              |-> [i \in 1 .. 4 |-> 0],
      sellContracts             |-> [i \in 1 .. 4 |-> 0],
      indicativePrice           |-> [i \in 1 .. 8 |-> 0],
      auctionOnlyPrice          |-> [i \in 1 .. 8 |-> 0],
      openingCondition          |-> [i \in 1 .. 1 |-> 0],
      compositeMarketBidPrice   |-> [i \in 1 .. 8 |-> 0],
      compositeMarketOfferPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Ox Options Auction Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOxOptionsAuctionUpdateMessage ==
    { ZeroOxOptionsAuctionUpdateMessage }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.expandedSymbol = one] : one \in Sample(8) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.referencePrice = one] : one \in Sample(8) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.buyContracts = one] : one \in Sample(4) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.sellContracts = one] : one \in Sample(4) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.indicativePrice = one] : one \in Sample(8) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.auctionOnlyPrice = one] : one \in Sample(8) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.openingCondition = one] : one \in Sample(1) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.compositeMarketBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroOxOptionsAuctionUpdateMessage EXCEPT !.compositeMarketOfferPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Ox Auction Summary Message: 25 bytes                                    *)
(***************************************************************************)

OxAuctionSummaryMessage ==
    [ timeOffset      : Sample(4),
      stockSymbol     : Sample(8),
      auctionType     : Sample(1),
      priceLong       : Sample(8),
      sharesContracts : Sample(4) ]

EncodeOxAuctionSummaryMessage(message) ==
    message.timeOffset
        \o message.stockSymbol
        \o message.auctionType
        \o message.priceLong
        \o message.sharesContracts

DecodeOxAuctionSummaryMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET stockSymbol == ReadBytes(timeOffset.rest, 8) IN IF ~stockSymbol.ok THEN Fail ELSE
    LET auctionType == ReadBytes(stockSymbol.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET priceLong == ReadBytes(auctionType.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET sharesContracts == ReadBytes(priceLong.rest, 4) IN IF ~sharesContracts.ok THEN Fail ELSE
    Ok([ timeOffset      |-> timeOffset.value,
         stockSymbol     |-> stockSymbol.value,
         auctionType     |-> auctionType.value,
         priceLong       |-> priceLong.value,
         sharesContracts |-> sharesContracts.value ], sharesContracts.rest)

ZeroOxAuctionSummaryMessage ==
    [ timeOffset      |-> [i \in 1 .. 4 |-> 0],
      stockSymbol     |-> [i \in 1 .. 8 |-> 0],
      auctionType     |-> [i \in 1 .. 1 |-> 0],
      priceLong       |-> [i \in 1 .. 8 |-> 0],
      sharesContracts |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Auction Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedOxAuctionSummaryMessage ==
    { ZeroOxAuctionSummaryMessage }
        \cup { [ZeroOxAuctionSummaryMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAuctionSummaryMessage EXCEPT !.stockSymbol = one] : one \in Sample(8) }
        \cup { [ZeroOxAuctionSummaryMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroOxAuctionSummaryMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxAuctionSummaryMessage EXCEPT !.sharesContracts = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Auction Notification Message: 45 bytes                               *)
(***************************************************************************)

OxAuctionNotificationMessage ==
    [ timeOffset        : Sample(4),
      symbol            : Sample(6),
      auctionId         : Sample(8),
      auctionType       : Sample(1),
      side              : Sample(1),
      priceLong         : Sample(8),
      contracts         : Sample(4),
      customerIndicator : Sample(1),
      participantId     : Sample(4),
      auctionEndOffset  : Sample(4),
      clientId          : Sample(4) ]

EncodeOxAuctionNotificationMessage(message) ==
    message.timeOffset
        \o message.symbol
        \o message.auctionId
        \o message.auctionType
        \o message.side
        \o message.priceLong
        \o message.contracts
        \o message.customerIndicator
        \o message.participantId
        \o message.auctionEndOffset
        \o message.clientId

DecodeOxAuctionNotificationMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET symbol == ReadBytes(timeOffset.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET auctionId == ReadBytes(symbol.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET auctionType == ReadBytes(auctionId.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET side == ReadBytes(auctionType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET contracts == ReadBytes(priceLong.rest, 4) IN IF ~contracts.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(contracts.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET participantId == ReadBytes(customerIndicator.rest, 4) IN IF ~participantId.ok THEN Fail ELSE
    LET auctionEndOffset == ReadBytes(participantId.rest, 4) IN IF ~auctionEndOffset.ok THEN Fail ELSE
    LET clientId == ReadBytes(auctionEndOffset.rest, 4) IN IF ~clientId.ok THEN Fail ELSE
    Ok([ timeOffset        |-> timeOffset.value,
         symbol            |-> symbol.value,
         auctionId         |-> auctionId.value,
         auctionType       |-> auctionType.value,
         side              |-> side.value,
         priceLong         |-> priceLong.value,
         contracts         |-> contracts.value,
         customerIndicator |-> customerIndicator.value,
         participantId     |-> participantId.value,
         auctionEndOffset  |-> auctionEndOffset.value,
         clientId          |-> clientId.value ], clientId.rest)

ZeroOxAuctionNotificationMessage ==
    [ timeOffset        |-> [i \in 1 .. 4 |-> 0],
      symbol            |-> [i \in 1 .. 6 |-> 0],
      auctionId         |-> [i \in 1 .. 8 |-> 0],
      auctionType       |-> [i \in 1 .. 1 |-> 0],
      side              |-> [i \in 1 .. 1 |-> 0],
      priceLong         |-> [i \in 1 .. 8 |-> 0],
      contracts         |-> [i \in 1 .. 4 |-> 0],
      customerIndicator |-> [i \in 1 .. 1 |-> 0],
      participantId     |-> [i \in 1 .. 4 |-> 0],
      auctionEndOffset  |-> [i \in 1 .. 4 |-> 0],
      clientId          |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Auction Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedOxAuctionNotificationMessage ==
    { ZeroOxAuctionNotificationMessage }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.contracts = one] : one \in Sample(4) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.participantId = one] : one \in Sample(4) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.auctionEndOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAuctionNotificationMessage EXCEPT !.clientId = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Auction Cancel Message: 12 bytes                                     *)
(***************************************************************************)

OxAuctionCancelMessage ==
    [ timeOffset : Sample(4),
      auctionId  : Sample(8) ]

EncodeOxAuctionCancelMessage(message) ==
    message.timeOffset
        \o message.auctionId

DecodeOxAuctionCancelMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET auctionId == ReadBytes(timeOffset.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    Ok([ timeOffset |-> timeOffset.value,
         auctionId  |-> auctionId.value ], auctionId.rest)

ZeroOxAuctionCancelMessage ==
    [ timeOffset |-> [i \in 1 .. 4 |-> 0],
      auctionId  |-> [i \in 1 .. 8 |-> 0] ]

(* Ox Auction Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedOxAuctionCancelMessage ==
    { ZeroOxAuctionCancelMessage }
        \cup { [ZeroOxAuctionCancelMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAuctionCancelMessage EXCEPT !.auctionId = one] : one \in Sample(8) }

(***************************************************************************)
(* Ox Auction Trade Message: 32 bytes                                      *)
(***************************************************************************)

OxAuctionTradeMessage ==
    [ timeOffset  : Sample(4),
      auctionId   : Sample(8),
      executionId : Sample(8),
      priceLong   : Sample(8),
      contracts   : Sample(4) ]

EncodeOxAuctionTradeMessage(message) ==
    message.timeOffset
        \o message.auctionId
        \o message.executionId
        \o message.priceLong
        \o message.contracts

DecodeOxAuctionTradeMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET auctionId == ReadBytes(timeOffset.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET executionId == ReadBytes(auctionId.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET priceLong == ReadBytes(executionId.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET contracts == ReadBytes(priceLong.rest, 4) IN IF ~contracts.ok THEN Fail ELSE
    Ok([ timeOffset  |-> timeOffset.value,
         auctionId   |-> auctionId.value,
         executionId |-> executionId.value,
         priceLong   |-> priceLong.value,
         contracts   |-> contracts.value ], contracts.rest)

ZeroOxAuctionTradeMessage ==
    [ timeOffset  |-> [i \in 1 .. 4 |-> 0],
      auctionId   |-> [i \in 1 .. 8 |-> 0],
      executionId |-> [i \in 1 .. 8 |-> 0],
      priceLong   |-> [i \in 1 .. 8 |-> 0],
      contracts   |-> [i \in 1 .. 4 |-> 0] ]

(* Ox Auction Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedOxAuctionTradeMessage ==
    { ZeroOxAuctionTradeMessage }
        \cup { [ZeroOxAuctionTradeMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxAuctionTradeMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroOxAuctionTradeMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOxAuctionTradeMessage EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroOxAuctionTradeMessage EXCEPT !.contracts = one] : one \in Sample(4) }

(***************************************************************************)
(* Ox Soq Strike Range Update Message: 40 bytes                            *)
(***************************************************************************)

OxSoqStrikeRangeUpdateMessage ==
    [ timeOffset       : Sample(4),
      soqIdentifier    : Sample(20),
      lowerStrikePrice : Sample(8),
      upperStrikePrice : Sample(8) ]

EncodeOxSoqStrikeRangeUpdateMessage(message) ==
    message.timeOffset
        \o message.soqIdentifier
        \o message.lowerStrikePrice
        \o message.upperStrikePrice

DecodeOxSoqStrikeRangeUpdateMessage(bytes) ==
    LET timeOffset == ReadBytes(bytes, 4) IN IF ~timeOffset.ok THEN Fail ELSE
    LET soqIdentifier == ReadBytes(timeOffset.rest, 20) IN IF ~soqIdentifier.ok THEN Fail ELSE
    LET lowerStrikePrice == ReadBytes(soqIdentifier.rest, 8) IN IF ~lowerStrikePrice.ok THEN Fail ELSE
    LET upperStrikePrice == ReadBytes(lowerStrikePrice.rest, 8) IN IF ~upperStrikePrice.ok THEN Fail ELSE
    Ok([ timeOffset       |-> timeOffset.value,
         soqIdentifier    |-> soqIdentifier.value,
         lowerStrikePrice |-> lowerStrikePrice.value,
         upperStrikePrice |-> upperStrikePrice.value ], upperStrikePrice.rest)

ZeroOxSoqStrikeRangeUpdateMessage ==
    [ timeOffset       |-> [i \in 1 .. 4 |-> 0],
      soqIdentifier    |-> [i \in 1 .. 20 |-> 0],
      lowerStrikePrice |-> [i \in 1 .. 8 |-> 0],
      upperStrikePrice |-> [i \in 1 .. 8 |-> 0] ]

(* Ox Soq Strike Range Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOxSoqStrikeRangeUpdateMessage ==
    { ZeroOxSoqStrikeRangeUpdateMessage }
        \cup { [ZeroOxSoqStrikeRangeUpdateMessage EXCEPT !.timeOffset = one] : one \in Sample(4) }
        \cup { [ZeroOxSoqStrikeRangeUpdateMessage EXCEPT !.soqIdentifier = one] : one \in Sample(20) }
        \cup { [ZeroOxSoqStrikeRangeUpdateMessage EXCEPT !.lowerStrikePrice = one] : one \in Sample(8) }
        \cup { [ZeroOxSoqStrikeRangeUpdateMessage EXCEPT !.upperStrikePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Ox Constituent Symbol Mapping Message: 56 bytes                         *)
(***************************************************************************)

OxConstituentSymbolMappingMessage ==
    [ feedSymbol      : Sample(6),
      osiSymbol       : Sample(21),
      symbolCondition : Sample(1),
      underlying      : Sample(8),
      soqIdentifier   : Sample(20) ]

EncodeOxConstituentSymbolMappingMessage(message) ==
    message.feedSymbol
        \o message.osiSymbol
        \o message.symbolCondition
        \o message.underlying
        \o message.soqIdentifier

DecodeOxConstituentSymbolMappingMessage(bytes) ==
    LET feedSymbol == ReadBytes(bytes, 6) IN IF ~feedSymbol.ok THEN Fail ELSE
    LET osiSymbol == ReadBytes(feedSymbol.rest, 21) IN IF ~osiSymbol.ok THEN Fail ELSE
    LET symbolCondition == ReadBytes(osiSymbol.rest, 1) IN IF ~symbolCondition.ok THEN Fail ELSE
    LET underlying == ReadBytes(symbolCondition.rest, 8) IN IF ~underlying.ok THEN Fail ELSE
    LET soqIdentifier == ReadBytes(underlying.rest, 20) IN IF ~soqIdentifier.ok THEN Fail ELSE
    Ok([ feedSymbol      |-> feedSymbol.value,
         osiSymbol       |-> osiSymbol.value,
         symbolCondition |-> symbolCondition.value,
         underlying      |-> underlying.value,
         soqIdentifier   |-> soqIdentifier.value ], soqIdentifier.rest)

ZeroOxConstituentSymbolMappingMessage ==
    [ feedSymbol      |-> [i \in 1 .. 6 |-> 0],
      osiSymbol       |-> [i \in 1 .. 21 |-> 0],
      symbolCondition |-> [i \in 1 .. 1 |-> 0],
      underlying      |-> [i \in 1 .. 8 |-> 0],
      soqIdentifier   |-> [i \in 1 .. 20 |-> 0] ]

(* Ox Constituent Symbol Mapping Message at zero, then each field in turn at the values it is checked at *)
CheckedOxConstituentSymbolMappingMessage ==
    { ZeroOxConstituentSymbolMappingMessage }
        \cup { [ZeroOxConstituentSymbolMappingMessage EXCEPT !.feedSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOxConstituentSymbolMappingMessage EXCEPT !.osiSymbol = one] : one \in Sample(21) }
        \cup { [ZeroOxConstituentSymbolMappingMessage EXCEPT !.symbolCondition = one] : one \in Sample(1) }
        \cup { [ZeroOxConstituentSymbolMappingMessage EXCEPT !.underlying = one] : one \in Sample(8) }
        \cup { [ZeroOxConstituentSymbolMappingMessage EXCEPT !.soqIdentifier = one] : one \in Sample(20) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

OxTimeReferenceMessageCode == 177  \* 0xb1
OxTimeMessageCode == 32  \* 0x20
OxUnitClearMessageCode == 151  \* 0x97
OxTransactionBeginMessageCode == 188  \* 0xbc
OxTransactionEndMessageCode == 189  \* 0xbd
OxAddOrderLongMessageCode == 33  \* 0x21
OxAddOrderShortMessageCode == 34  \* 0x22
OxAddOrderExpandedMessageCode == 47  \* 0x2f
OxOrderExecutedMessageCode == 35  \* 0x23
OxOrderExecutedAtPriceSizeMessageCode == 36  \* 0x24
OxReduceSizeLongMessageCode == 37  \* 0x25
OxReduceSizeShortMessageCode == 38  \* 0x26
OxModifyOrderLongMessageCode == 39  \* 0x27
OxModifyOrderShortMessageCode == 40  \* 0x28
OxDeleteOrderMessageCode == 41  \* 0x29
OxTradeLongMessageCode == 42  \* 0x2a
OxTradeShortMessageCode == 43  \* 0x2b
OxTradeExpandedMessageCode == 48  \* 0x30
OxTradeBreakMessageCode == 44  \* 0x2c
OxEndOfSessionCode == 45  \* 0x2d
OxSymbolMappingMessageCode == 46  \* 0x2e
OxTradingStatusMessageCode == 49  \* 0x31
OxWidthUpdateMessageCode == 210  \* 0xd2
OxOptionsAuctionUpdateMessageCode == 209  \* 0xd1
OxAuctionSummaryMessageCode == 150  \* 0x96
OxAuctionNotificationMessageCode == 173  \* 0xad
OxAuctionCancelMessageCode == 174  \* 0xae
OxAuctionTradeMessageCode == 175  \* 0xaf
OxSoqStrikeRangeUpdateMessageCode == 157  \* 0x9d
OxConstituentSymbolMappingMessageCode == 158  \* 0x9e

Payload ==
    [ tag : {OxTimeReferenceMessageCode}, body : OxTimeReferenceMessage ]
        \cup [ tag : {OxTimeMessageCode}, body : OxTimeMessage ]
        \cup [ tag : {OxUnitClearMessageCode}, body : OxUnitClearMessage ]
        \cup [ tag : {OxTransactionBeginMessageCode}, body : OxTransactionBeginMessage ]
        \cup [ tag : {OxTransactionEndMessageCode}, body : OxTransactionEndMessage ]
        \cup [ tag : {OxAddOrderLongMessageCode}, body : OxAddOrderLongMessage ]
        \cup [ tag : {OxAddOrderShortMessageCode}, body : OxAddOrderShortMessage ]
        \cup [ tag : {OxAddOrderExpandedMessageCode}, body : OxAddOrderExpandedMessage ]
        \cup [ tag : {OxOrderExecutedMessageCode}, body : OxOrderExecutedMessage ]
        \cup [ tag : {OxOrderExecutedAtPriceSizeMessageCode}, body : OxOrderExecutedAtPriceSizeMessage ]
        \cup [ tag : {OxReduceSizeLongMessageCode}, body : OxReduceSizeLongMessage ]
        \cup [ tag : {OxReduceSizeShortMessageCode}, body : OxReduceSizeShortMessage ]
        \cup [ tag : {OxModifyOrderLongMessageCode}, body : OxModifyOrderLongMessage ]
        \cup [ tag : {OxModifyOrderShortMessageCode}, body : OxModifyOrderShortMessage ]
        \cup [ tag : {OxDeleteOrderMessageCode}, body : OxDeleteOrderMessage ]
        \cup [ tag : {OxTradeLongMessageCode}, body : OxTradeLongMessage ]
        \cup [ tag : {OxTradeShortMessageCode}, body : OxTradeShortMessage ]
        \cup [ tag : {OxTradeExpandedMessageCode}, body : OxTradeExpandedMessage ]
        \cup [ tag : {OxTradeBreakMessageCode}, body : OxTradeBreakMessage ]
        \cup [ tag : {OxEndOfSessionCode}, body : OxEndOfSession ]
        \cup [ tag : {OxSymbolMappingMessageCode}, body : OxSymbolMappingMessage ]
        \cup [ tag : {OxTradingStatusMessageCode}, body : OxTradingStatusMessage ]
        \cup [ tag : {OxWidthUpdateMessageCode}, body : OxWidthUpdateMessage ]
        \cup [ tag : {OxOptionsAuctionUpdateMessageCode}, body : OxOptionsAuctionUpdateMessage ]
        \cup [ tag : {OxAuctionSummaryMessageCode}, body : OxAuctionSummaryMessage ]
        \cup [ tag : {OxAuctionNotificationMessageCode}, body : OxAuctionNotificationMessage ]
        \cup [ tag : {OxAuctionCancelMessageCode}, body : OxAuctionCancelMessage ]
        \cup [ tag : {OxAuctionTradeMessageCode}, body : OxAuctionTradeMessage ]
        \cup [ tag : {OxSoqStrikeRangeUpdateMessageCode}, body : OxSoqStrikeRangeUpdateMessage ]
        \cup [ tag : {OxConstituentSymbolMappingMessageCode}, body : OxConstituentSymbolMappingMessage ]

EncodePayload(message) ==
    CASE message.tag = OxTimeReferenceMessageCode -> EncodeOxTimeReferenceMessage(message.body)
      [] message.tag = OxTimeMessageCode -> EncodeOxTimeMessage(message.body)
      [] message.tag = OxUnitClearMessageCode -> EncodeOxUnitClearMessage(message.body)
      [] message.tag = OxTransactionBeginMessageCode -> EncodeOxTransactionBeginMessage(message.body)
      [] message.tag = OxTransactionEndMessageCode -> EncodeOxTransactionEndMessage(message.body)
      [] message.tag = OxAddOrderLongMessageCode -> EncodeOxAddOrderLongMessage(message.body)
      [] message.tag = OxAddOrderShortMessageCode -> EncodeOxAddOrderShortMessage(message.body)
      [] message.tag = OxAddOrderExpandedMessageCode -> EncodeOxAddOrderExpandedMessage(message.body)
      [] message.tag = OxOrderExecutedMessageCode -> EncodeOxOrderExecutedMessage(message.body)
      [] message.tag = OxOrderExecutedAtPriceSizeMessageCode -> EncodeOxOrderExecutedAtPriceSizeMessage(message.body)
      [] message.tag = OxReduceSizeLongMessageCode -> EncodeOxReduceSizeLongMessage(message.body)
      [] message.tag = OxReduceSizeShortMessageCode -> EncodeOxReduceSizeShortMessage(message.body)
      [] message.tag = OxModifyOrderLongMessageCode -> EncodeOxModifyOrderLongMessage(message.body)
      [] message.tag = OxModifyOrderShortMessageCode -> EncodeOxModifyOrderShortMessage(message.body)
      [] message.tag = OxDeleteOrderMessageCode -> EncodeOxDeleteOrderMessage(message.body)
      [] message.tag = OxTradeLongMessageCode -> EncodeOxTradeLongMessage(message.body)
      [] message.tag = OxTradeShortMessageCode -> EncodeOxTradeShortMessage(message.body)
      [] message.tag = OxTradeExpandedMessageCode -> EncodeOxTradeExpandedMessage(message.body)
      [] message.tag = OxTradeBreakMessageCode -> EncodeOxTradeBreakMessage(message.body)
      [] message.tag = OxEndOfSessionCode -> EncodeOxEndOfSession(message.body)
      [] message.tag = OxSymbolMappingMessageCode -> EncodeOxSymbolMappingMessage(message.body)
      [] message.tag = OxTradingStatusMessageCode -> EncodeOxTradingStatusMessage(message.body)
      [] message.tag = OxWidthUpdateMessageCode -> EncodeOxWidthUpdateMessage(message.body)
      [] message.tag = OxOptionsAuctionUpdateMessageCode -> EncodeOxOptionsAuctionUpdateMessage(message.body)
      [] message.tag = OxAuctionSummaryMessageCode -> EncodeOxAuctionSummaryMessage(message.body)
      [] message.tag = OxAuctionNotificationMessageCode -> EncodeOxAuctionNotificationMessage(message.body)
      [] message.tag = OxAuctionCancelMessageCode -> EncodeOxAuctionCancelMessage(message.body)
      [] message.tag = OxAuctionTradeMessageCode -> EncodeOxAuctionTradeMessage(message.body)
      [] message.tag = OxSoqStrikeRangeUpdateMessageCode -> EncodeOxSoqStrikeRangeUpdateMessage(message.body)
      [] message.tag = OxConstituentSymbolMappingMessageCode -> EncodeOxConstituentSymbolMappingMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = OxTimeReferenceMessageCode -> DecodeOxTimeReferenceMessage(bytes)
              [] tag = OxTimeMessageCode -> DecodeOxTimeMessage(bytes)
              [] tag = OxUnitClearMessageCode -> DecodeOxUnitClearMessage(bytes)
              [] tag = OxTransactionBeginMessageCode -> DecodeOxTransactionBeginMessage(bytes)
              [] tag = OxTransactionEndMessageCode -> DecodeOxTransactionEndMessage(bytes)
              [] tag = OxAddOrderLongMessageCode -> DecodeOxAddOrderLongMessage(bytes)
              [] tag = OxAddOrderShortMessageCode -> DecodeOxAddOrderShortMessage(bytes)
              [] tag = OxAddOrderExpandedMessageCode -> DecodeOxAddOrderExpandedMessage(bytes)
              [] tag = OxOrderExecutedMessageCode -> DecodeOxOrderExecutedMessage(bytes)
              [] tag = OxOrderExecutedAtPriceSizeMessageCode -> DecodeOxOrderExecutedAtPriceSizeMessage(bytes)
              [] tag = OxReduceSizeLongMessageCode -> DecodeOxReduceSizeLongMessage(bytes)
              [] tag = OxReduceSizeShortMessageCode -> DecodeOxReduceSizeShortMessage(bytes)
              [] tag = OxModifyOrderLongMessageCode -> DecodeOxModifyOrderLongMessage(bytes)
              [] tag = OxModifyOrderShortMessageCode -> DecodeOxModifyOrderShortMessage(bytes)
              [] tag = OxDeleteOrderMessageCode -> DecodeOxDeleteOrderMessage(bytes)
              [] tag = OxTradeLongMessageCode -> DecodeOxTradeLongMessage(bytes)
              [] tag = OxTradeShortMessageCode -> DecodeOxTradeShortMessage(bytes)
              [] tag = OxTradeExpandedMessageCode -> DecodeOxTradeExpandedMessage(bytes)
              [] tag = OxTradeBreakMessageCode -> DecodeOxTradeBreakMessage(bytes)
              [] tag = OxEndOfSessionCode -> DecodeOxEndOfSession(bytes)
              [] tag = OxSymbolMappingMessageCode -> DecodeOxSymbolMappingMessage(bytes)
              [] tag = OxTradingStatusMessageCode -> DecodeOxTradingStatusMessage(bytes)
              [] tag = OxWidthUpdateMessageCode -> DecodeOxWidthUpdateMessage(bytes)
              [] tag = OxOptionsAuctionUpdateMessageCode -> DecodeOxOptionsAuctionUpdateMessage(bytes)
              [] tag = OxAuctionSummaryMessageCode -> DecodeOxAuctionSummaryMessage(bytes)
              [] tag = OxAuctionNotificationMessageCode -> DecodeOxAuctionNotificationMessage(bytes)
              [] tag = OxAuctionCancelMessageCode -> DecodeOxAuctionCancelMessage(bytes)
              [] tag = OxAuctionTradeMessageCode -> DecodeOxAuctionTradeMessage(bytes)
              [] tag = OxSoqStrikeRangeUpdateMessageCode -> DecodeOxSoqStrikeRangeUpdateMessage(bytes)
              [] tag = OxConstituentSymbolMappingMessageCode -> DecodeOxConstituentSymbolMappingMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> OxTimeReferenceMessageCode, body |-> ZeroOxTimeReferenceMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> OxTimeReferenceMessageCode, body |-> one] : one \in CheckedOxTimeReferenceMessage }
        \cup { [tag |-> OxTimeMessageCode, body |-> one] : one \in CheckedOxTimeMessage }
        \cup { [tag |-> OxUnitClearMessageCode, body |-> one] : one \in CheckedOxUnitClearMessage }
        \cup { [tag |-> OxTransactionBeginMessageCode, body |-> one] : one \in CheckedOxTransactionBeginMessage }
        \cup { [tag |-> OxTransactionEndMessageCode, body |-> one] : one \in CheckedOxTransactionEndMessage }
        \cup { [tag |-> OxAddOrderLongMessageCode, body |-> one] : one \in CheckedOxAddOrderLongMessage }
        \cup { [tag |-> OxAddOrderShortMessageCode, body |-> one] : one \in CheckedOxAddOrderShortMessage }
        \cup { [tag |-> OxAddOrderExpandedMessageCode, body |-> one] : one \in CheckedOxAddOrderExpandedMessage }
        \cup { [tag |-> OxOrderExecutedMessageCode, body |-> one] : one \in CheckedOxOrderExecutedMessage }
        \cup { [tag |-> OxOrderExecutedAtPriceSizeMessageCode, body |-> one] : one \in CheckedOxOrderExecutedAtPriceSizeMessage }
        \cup { [tag |-> OxReduceSizeLongMessageCode, body |-> one] : one \in CheckedOxReduceSizeLongMessage }
        \cup { [tag |-> OxReduceSizeShortMessageCode, body |-> one] : one \in CheckedOxReduceSizeShortMessage }
        \cup { [tag |-> OxModifyOrderLongMessageCode, body |-> one] : one \in CheckedOxModifyOrderLongMessage }
        \cup { [tag |-> OxModifyOrderShortMessageCode, body |-> one] : one \in CheckedOxModifyOrderShortMessage }
        \cup { [tag |-> OxDeleteOrderMessageCode, body |-> one] : one \in CheckedOxDeleteOrderMessage }
        \cup { [tag |-> OxTradeLongMessageCode, body |-> one] : one \in CheckedOxTradeLongMessage }
        \cup { [tag |-> OxTradeShortMessageCode, body |-> one] : one \in CheckedOxTradeShortMessage }
        \cup { [tag |-> OxTradeExpandedMessageCode, body |-> one] : one \in CheckedOxTradeExpandedMessage }
        \cup { [tag |-> OxTradeBreakMessageCode, body |-> one] : one \in CheckedOxTradeBreakMessage }
        \cup { [tag |-> OxEndOfSessionCode, body |-> one] : one \in CheckedOxEndOfSession }
        \cup { [tag |-> OxSymbolMappingMessageCode, body |-> one] : one \in CheckedOxSymbolMappingMessage }
        \cup { [tag |-> OxTradingStatusMessageCode, body |-> one] : one \in CheckedOxTradingStatusMessage }
        \cup { [tag |-> OxWidthUpdateMessageCode, body |-> one] : one \in CheckedOxWidthUpdateMessage }
        \cup { [tag |-> OxOptionsAuctionUpdateMessageCode, body |-> one] : one \in CheckedOxOptionsAuctionUpdateMessage }
        \cup { [tag |-> OxAuctionSummaryMessageCode, body |-> one] : one \in CheckedOxAuctionSummaryMessage }
        \cup { [tag |-> OxAuctionNotificationMessageCode, body |-> one] : one \in CheckedOxAuctionNotificationMessage }
        \cup { [tag |-> OxAuctionCancelMessageCode, body |-> one] : one \in CheckedOxAuctionCancelMessage }
        \cup { [tag |-> OxAuctionTradeMessageCode, body |-> one] : one \in CheckedOxAuctionTradeMessage }
        \cup { [tag |-> OxSoqStrikeRangeUpdateMessageCode, body |-> one] : one \in CheckedOxSoqStrikeRangeUpdateMessage }
        \cup { [tag |-> OxConstituentSymbolMappingMessageCode, body |-> one] : one \in CheckedOxConstituentSymbolMappingMessage }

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
    { [ZeroMessage EXCEPT !.payload = [tag |-> OxTimeReferenceMessageCode, body |-> ZeroOxTimeReferenceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTimeMessageCode, body |-> ZeroOxTimeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxUnitClearMessageCode, body |-> ZeroOxUnitClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTransactionBeginMessageCode, body |-> ZeroOxTransactionBeginMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTransactionEndMessageCode, body |-> ZeroOxTransactionEndMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxAddOrderLongMessageCode, body |-> ZeroOxAddOrderLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxAddOrderShortMessageCode, body |-> ZeroOxAddOrderShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxAddOrderExpandedMessageCode, body |-> ZeroOxAddOrderExpandedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxOrderExecutedMessageCode, body |-> ZeroOxOrderExecutedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxOrderExecutedAtPriceSizeMessageCode, body |-> ZeroOxOrderExecutedAtPriceSizeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxReduceSizeLongMessageCode, body |-> ZeroOxReduceSizeLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxReduceSizeShortMessageCode, body |-> ZeroOxReduceSizeShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxModifyOrderLongMessageCode, body |-> ZeroOxModifyOrderLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxModifyOrderShortMessageCode, body |-> ZeroOxModifyOrderShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxDeleteOrderMessageCode, body |-> ZeroOxDeleteOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTradeLongMessageCode, body |-> ZeroOxTradeLongMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTradeShortMessageCode, body |-> ZeroOxTradeShortMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTradeExpandedMessageCode, body |-> ZeroOxTradeExpandedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTradeBreakMessageCode, body |-> ZeroOxTradeBreakMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxEndOfSessionCode, body |-> ZeroOxEndOfSession]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxSymbolMappingMessageCode, body |-> ZeroOxSymbolMappingMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxTradingStatusMessageCode, body |-> ZeroOxTradingStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxWidthUpdateMessageCode, body |-> ZeroOxWidthUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxOptionsAuctionUpdateMessageCode, body |-> ZeroOxOptionsAuctionUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxAuctionSummaryMessageCode, body |-> ZeroOxAuctionSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxAuctionNotificationMessageCode, body |-> ZeroOxAuctionNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxAuctionCancelMessageCode, body |-> ZeroOxAuctionCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxAuctionTradeMessageCode, body |-> ZeroOxAuctionTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxSoqStrikeRangeUpdateMessageCode, body |-> ZeroOxSoqStrikeRangeUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OxConstituentSymbolMappingMessageCode, body |-> ZeroOxConstituentSymbolMappingMessage]] }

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

(* Every Ox Time Reference Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTimeReferenceMessage ==
    \A message \in CheckedOxTimeReferenceMessage :
        LET read == DecodeOxTimeReferenceMessage(EncodeOxTimeReferenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTimeMessage ==
    \A message \in CheckedOxTimeMessage :
        LET read == DecodeOxTimeMessage(EncodeOxTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Unit Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxUnitClearMessage ==
    \A message \in CheckedOxUnitClearMessage :
        LET read == DecodeOxUnitClearMessage(EncodeOxUnitClearMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Transaction Begin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTransactionBeginMessage ==
    \A message \in CheckedOxTransactionBeginMessage :
        LET read == DecodeOxTransactionBeginMessage(EncodeOxTransactionBeginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Transaction End Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTransactionEndMessage ==
    \A message \in CheckedOxTransactionEndMessage :
        LET read == DecodeOxTransactionEndMessage(EncodeOxTransactionEndMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Add Order Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxAddOrderLongMessage ==
    \A message \in CheckedOxAddOrderLongMessage :
        LET read == DecodeOxAddOrderLongMessage(EncodeOxAddOrderLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Add Order Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxAddOrderShortMessage ==
    \A message \in CheckedOxAddOrderShortMessage :
        LET read == DecodeOxAddOrderShortMessage(EncodeOxAddOrderShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Add Order Expanded Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxAddOrderExpandedMessage ==
    \A message \in CheckedOxAddOrderExpandedMessage :
        LET read == DecodeOxAddOrderExpandedMessage(EncodeOxAddOrderExpandedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Order Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxOrderExecutedMessage ==
    \A message \in CheckedOxOrderExecutedMessage :
        LET read == DecodeOxOrderExecutedMessage(EncodeOxOrderExecutedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Order Executed At Price Size Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxOrderExecutedAtPriceSizeMessage ==
    \A message \in CheckedOxOrderExecutedAtPriceSizeMessage :
        LET read == DecodeOxOrderExecutedAtPriceSizeMessage(EncodeOxOrderExecutedAtPriceSizeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Reduce Size Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxReduceSizeLongMessage ==
    \A message \in CheckedOxReduceSizeLongMessage :
        LET read == DecodeOxReduceSizeLongMessage(EncodeOxReduceSizeLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Reduce Size Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxReduceSizeShortMessage ==
    \A message \in CheckedOxReduceSizeShortMessage :
        LET read == DecodeOxReduceSizeShortMessage(EncodeOxReduceSizeShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Modify Order Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxModifyOrderLongMessage ==
    \A message \in CheckedOxModifyOrderLongMessage :
        LET read == DecodeOxModifyOrderLongMessage(EncodeOxModifyOrderLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Modify Order Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxModifyOrderShortMessage ==
    \A message \in CheckedOxModifyOrderShortMessage :
        LET read == DecodeOxModifyOrderShortMessage(EncodeOxModifyOrderShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Delete Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxDeleteOrderMessage ==
    \A message \in CheckedOxDeleteOrderMessage :
        LET read == DecodeOxDeleteOrderMessage(EncodeOxDeleteOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Trade Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTradeLongMessage ==
    \A message \in CheckedOxTradeLongMessage :
        LET read == DecodeOxTradeLongMessage(EncodeOxTradeLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Trade Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTradeShortMessage ==
    \A message \in CheckedOxTradeShortMessage :
        LET read == DecodeOxTradeShortMessage(EncodeOxTradeShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Trade Expanded Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTradeExpandedMessage ==
    \A message \in CheckedOxTradeExpandedMessage :
        LET read == DecodeOxTradeExpandedMessage(EncodeOxTradeExpandedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Trade Break Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTradeBreakMessage ==
    \A message \in CheckedOxTradeBreakMessage :
        LET read == DecodeOxTradeBreakMessage(EncodeOxTradeBreakMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox End Of Session decodes back to what was encoded, and leaves nothing over *)
RoundTripOxEndOfSession ==
    \A message \in CheckedOxEndOfSession :
        LET read == DecodeOxEndOfSession(EncodeOxEndOfSession(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Symbol Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxSymbolMappingMessage ==
    \A message \in CheckedOxSymbolMappingMessage :
        LET read == DecodeOxSymbolMappingMessage(EncodeOxSymbolMappingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Trading Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxTradingStatusMessage ==
    \A message \in CheckedOxTradingStatusMessage :
        LET read == DecodeOxTradingStatusMessage(EncodeOxTradingStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Width Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxWidthUpdateMessage ==
    \A message \in CheckedOxWidthUpdateMessage :
        LET read == DecodeOxWidthUpdateMessage(EncodeOxWidthUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Options Auction Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxOptionsAuctionUpdateMessage ==
    \A message \in CheckedOxOptionsAuctionUpdateMessage :
        LET read == DecodeOxOptionsAuctionUpdateMessage(EncodeOxOptionsAuctionUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Auction Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxAuctionSummaryMessage ==
    \A message \in CheckedOxAuctionSummaryMessage :
        LET read == DecodeOxAuctionSummaryMessage(EncodeOxAuctionSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Auction Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxAuctionNotificationMessage ==
    \A message \in CheckedOxAuctionNotificationMessage :
        LET read == DecodeOxAuctionNotificationMessage(EncodeOxAuctionNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Auction Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxAuctionCancelMessage ==
    \A message \in CheckedOxAuctionCancelMessage :
        LET read == DecodeOxAuctionCancelMessage(EncodeOxAuctionCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Auction Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxAuctionTradeMessage ==
    \A message \in CheckedOxAuctionTradeMessage :
        LET read == DecodeOxAuctionTradeMessage(EncodeOxAuctionTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Soq Strike Range Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxSoqStrikeRangeUpdateMessage ==
    \A message \in CheckedOxSoqStrikeRangeUpdateMessage :
        LET read == DecodeOxSoqStrikeRangeUpdateMessage(EncodeOxSoqStrikeRangeUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ox Constituent Symbol Mapping Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOxConstituentSymbolMappingMessage ==
    \A message \in CheckedOxConstituentSymbolMappingMessage :
        LET read == DecodeOxConstituentSymbolMappingMessage(EncodeOxConstituentSymbolMappingMessage(message))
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

(* Ox Time Reference Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTimeReferenceMessage ==
    << [ value |-> [ midnightReference |-> Placed(1, 4),
                     time              |-> Placed(5, 4),
                     timeOffset        |-> Placed(9, 4),
                     tradeDate         |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Ox Time Reference Message writes every byte where the model places it, and reads it from there *)
LayoutOxTimeReferenceMessage ==
    \A at \in DOMAIN LaidOxTimeReferenceMessage :
        LET laid == LaidOxTimeReferenceMessage[at]
            read == DecodeOxTimeReferenceMessage(laid.sent)
        IN  /\ EncodeOxTimeReferenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTimeMessage ==
    << [ value |-> [ time      |-> Placed(1, 4),
                     epochTime |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Ox Time Message writes every byte where the model places it, and reads it from there *)
LayoutOxTimeMessage ==
    \A at \in DOMAIN LaidOxTimeMessage :
        LET laid == LaidOxTimeMessage[at]
            read == DecodeOxTimeMessage(laid.sent)
        IN  /\ EncodeOxTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Unit Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxUnitClearMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Ox Unit Clear Message writes every byte where the model places it, and reads it from there *)
LayoutOxUnitClearMessage ==
    \A at \in DOMAIN LaidOxUnitClearMessage :
        LET laid == LaidOxUnitClearMessage[at]
            read == DecodeOxUnitClearMessage(laid.sent)
        IN  /\ EncodeOxUnitClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Transaction Begin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTransactionBeginMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Ox Transaction Begin Message writes every byte where the model places it, and reads it from there *)
LayoutOxTransactionBeginMessage ==
    \A at \in DOMAIN LaidOxTransactionBeginMessage :
        LET laid == LaidOxTransactionBeginMessage[at]
            read == DecodeOxTransactionBeginMessage(laid.sent)
        IN  /\ EncodeOxTransactionBeginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Transaction End Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTransactionEndMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Ox Transaction End Message writes every byte where the model places it, and reads it from there *)
LayoutOxTransactionEndMessage ==
    \A at \in DOMAIN LaidOxTransactionEndMessage :
        LET laid == LaidOxTransactionEndMessage[at]
            read == DecodeOxTransactionEndMessage(laid.sent)
        IN  /\ EncodeOxTransactionEndMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Add Order Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxAddOrderLongMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     orderId       |-> Placed(5, 8),
                     sideIndicator |-> Placed(13, 1),
                     quantityLong  |-> Placed(14, 4),
                     symbol        |-> Placed(18, 6),
                     priceLong     |-> Placed(24, 8),
                     addFlags      |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Ox Add Order Long Message writes every byte where the model places it, and reads it from there *)
LayoutOxAddOrderLongMessage ==
    \A at \in DOMAIN LaidOxAddOrderLongMessage :
        LET laid == LaidOxAddOrderLongMessage[at]
            read == DecodeOxAddOrderLongMessage(laid.sent)
        IN  /\ EncodeOxAddOrderLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Add Order Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxAddOrderShortMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     orderId       |-> Placed(5, 8),
                     sideIndicator |-> Placed(13, 1),
                     quantityShort |-> Placed(14, 2),
                     symbol        |-> Placed(16, 6),
                     priceShort    |-> Placed(22, 2),
                     addFlags      |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

(* Ox Add Order Short Message writes every byte where the model places it, and reads it from there *)
LayoutOxAddOrderShortMessage ==
    \A at \in DOMAIN LaidOxAddOrderShortMessage :
        LET laid == LaidOxAddOrderShortMessage[at]
            read == DecodeOxAddOrderShortMessage(laid.sent)
        IN  /\ EncodeOxAddOrderShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Add Order Expanded Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxAddOrderExpandedMessage ==
    << [ value |-> [ timeOffset        |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     sideIndicator     |-> Placed(13, 1),
                     quantityLong      |-> Placed(14, 4),
                     expandedSymbol    |-> Placed(18, 8),
                     priceLong         |-> Placed(26, 8),
                     addFlags          |-> Placed(34, 1),
                     participantId     |-> Placed(35, 4),
                     customerIndicator |-> Placed(39, 1),
                     clientId          |-> Placed(40, 4),
                     reserved5         |-> Placed(44, 5) ],
         sent  |-> Placed(1, 48) ] >>

(* Ox Add Order Expanded Message writes every byte where the model places it, and reads it from there *)
LayoutOxAddOrderExpandedMessage ==
    \A at \in DOMAIN LaidOxAddOrderExpandedMessage :
        LET laid == LaidOxAddOrderExpandedMessage[at]
            read == DecodeOxAddOrderExpandedMessage(laid.sent)
        IN  /\ EncodeOxAddOrderExpandedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxOrderExecutedMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     orderId          |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 4),
                     executionId      |-> Placed(17, 8),
                     tradeCondition   |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Ox Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOxOrderExecutedMessage ==
    \A at \in DOMAIN LaidOxOrderExecutedMessage :
        LET laid == LaidOxOrderExecutedMessage[at]
            read == DecodeOxOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOxOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Order Executed At Price Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxOrderExecutedAtPriceSizeMessage ==
    << [ value |-> [ timeOffset        |-> Placed(1, 4),
                     orderId           |-> Placed(5, 8),
                     executedQuantity  |-> Placed(13, 4),
                     remainingQuantity |-> Placed(17, 4),
                     executionId       |-> Placed(21, 8),
                     priceLong         |-> Placed(29, 8),
                     tradeCondition    |-> Placed(37, 1) ],
         sent  |-> Placed(1, 37) ] >>

(* Ox Order Executed At Price Size Message writes every byte where the model places it, and reads it from there *)
LayoutOxOrderExecutedAtPriceSizeMessage ==
    \A at \in DOMAIN LaidOxOrderExecutedAtPriceSizeMessage :
        LET laid == LaidOxOrderExecutedAtPriceSizeMessage[at]
            read == DecodeOxOrderExecutedAtPriceSizeMessage(laid.sent)
        IN  /\ EncodeOxOrderExecutedAtPriceSizeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Reduce Size Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxReduceSizeLongMessage ==
    << [ value |-> [ timeOffset           |-> Placed(1, 4),
                     orderId              |-> Placed(5, 8),
                     canceledQuantityLong |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Ox Reduce Size Long Message writes every byte where the model places it, and reads it from there *)
LayoutOxReduceSizeLongMessage ==
    \A at \in DOMAIN LaidOxReduceSizeLongMessage :
        LET laid == LaidOxReduceSizeLongMessage[at]
            read == DecodeOxReduceSizeLongMessage(laid.sent)
        IN  /\ EncodeOxReduceSizeLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Reduce Size Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxReduceSizeShortMessage ==
    << [ value |-> [ timeOffset            |-> Placed(1, 4),
                     orderId               |-> Placed(5, 8),
                     canceledQuantityShort |-> Placed(13, 2) ],
         sent  |-> Placed(1, 14) ] >>

(* Ox Reduce Size Short Message writes every byte where the model places it, and reads it from there *)
LayoutOxReduceSizeShortMessage ==
    \A at \in DOMAIN LaidOxReduceSizeShortMessage :
        LET laid == LaidOxReduceSizeShortMessage[at]
            read == DecodeOxReduceSizeShortMessage(laid.sent)
        IN  /\ EncodeOxReduceSizeShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Modify Order Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxModifyOrderLongMessage ==
    << [ value |-> [ timeOffset   |-> Placed(1, 4),
                     orderId      |-> Placed(5, 8),
                     quantityLong |-> Placed(13, 4),
                     priceLong    |-> Placed(17, 8),
                     modifyFlags  |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* Ox Modify Order Long Message writes every byte where the model places it, and reads it from there *)
LayoutOxModifyOrderLongMessage ==
    \A at \in DOMAIN LaidOxModifyOrderLongMessage :
        LET laid == LaidOxModifyOrderLongMessage[at]
            read == DecodeOxModifyOrderLongMessage(laid.sent)
        IN  /\ EncodeOxModifyOrderLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Modify Order Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxModifyOrderShortMessage ==
    << [ value |-> [ timeOffset    |-> Placed(1, 4),
                     orderId       |-> Placed(5, 8),
                     quantityShort |-> Placed(13, 2),
                     priceShort    |-> Placed(15, 2),
                     modifyFlags   |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Ox Modify Order Short Message writes every byte where the model places it, and reads it from there *)
LayoutOxModifyOrderShortMessage ==
    \A at \in DOMAIN LaidOxModifyOrderShortMessage :
        LET laid == LaidOxModifyOrderShortMessage[at]
            read == DecodeOxModifyOrderShortMessage(laid.sent)
        IN  /\ EncodeOxModifyOrderShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Delete Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxDeleteOrderMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4),
                     orderId    |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Ox Delete Order Message writes every byte where the model places it, and reads it from there *)
LayoutOxDeleteOrderMessage ==
    \A at \in DOMAIN LaidOxDeleteOrderMessage :
        LET laid == LaidOxDeleteOrderMessage[at]
            read == DecodeOxDeleteOrderMessage(laid.sent)
        IN  /\ EncodeOxDeleteOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Trade Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTradeLongMessage ==
    << [ value |-> [ timeOffset     |-> Placed(1, 4),
                     orderId        |-> Placed(5, 8),
                     sideIndicator  |-> Placed(13, 1),
                     quantityLong   |-> Placed(14, 4),
                     symbol         |-> Placed(18, 6),
                     priceLong      |-> Placed(24, 8),
                     executionId    |-> Placed(32, 8),
                     tradeCondition |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Ox Trade Long Message writes every byte where the model places it, and reads it from there *)
LayoutOxTradeLongMessage ==
    \A at \in DOMAIN LaidOxTradeLongMessage :
        LET laid == LaidOxTradeLongMessage[at]
            read == DecodeOxTradeLongMessage(laid.sent)
        IN  /\ EncodeOxTradeLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Trade Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTradeShortMessage ==
    << [ value |-> [ timeOffset     |-> Placed(1, 4),
                     orderId        |-> Placed(5, 8),
                     sideIndicator  |-> Placed(13, 1),
                     quantityShort  |-> Placed(14, 2),
                     symbol         |-> Placed(16, 6),
                     priceShort     |-> Placed(22, 2),
                     executionId    |-> Placed(24, 8),
                     tradeCondition |-> Placed(32, 1) ],
         sent  |-> Placed(1, 32) ] >>

(* Ox Trade Short Message writes every byte where the model places it, and reads it from there *)
LayoutOxTradeShortMessage ==
    \A at \in DOMAIN LaidOxTradeShortMessage :
        LET laid == LaidOxTradeShortMessage[at]
            read == DecodeOxTradeShortMessage(laid.sent)
        IN  /\ EncodeOxTradeShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Trade Expanded Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTradeExpandedMessage ==
    << [ value |-> [ timeOffset     |-> Placed(1, 4),
                     orderId        |-> Placed(5, 8),
                     sideIndicator  |-> Placed(13, 1),
                     quantityLong   |-> Placed(14, 4),
                     expandedSymbol |-> Placed(18, 8),
                     priceLong      |-> Placed(26, 8),
                     executionId    |-> Placed(34, 8),
                     tradeCondition |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Ox Trade Expanded Message writes every byte where the model places it, and reads it from there *)
LayoutOxTradeExpandedMessage ==
    \A at \in DOMAIN LaidOxTradeExpandedMessage :
        LET laid == LaidOxTradeExpandedMessage[at]
            read == DecodeOxTradeExpandedMessage(laid.sent)
        IN  /\ EncodeOxTradeExpandedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Trade Break Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTradeBreakMessage ==
    << [ value |-> [ timeOffset  |-> Placed(1, 4),
                     executionId |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Ox Trade Break Message writes every byte where the model places it, and reads it from there *)
LayoutOxTradeBreakMessage ==
    \A at \in DOMAIN LaidOxTradeBreakMessage :
        LET laid == LaidOxTradeBreakMessage[at]
            read == DecodeOxTradeBreakMessage(laid.sent)
        IN  /\ EncodeOxTradeBreakMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox End Of Session laid out: what each field holds, and the bytes the model sends it as *)
LaidOxEndOfSession ==
    << [ value |-> [ timeOffset |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Ox End Of Session writes every byte where the model places it, and reads it from there *)
LayoutOxEndOfSession ==
    \A at \in DOMAIN LaidOxEndOfSession :
        LET laid == LaidOxEndOfSession[at]
            read == DecodeOxEndOfSession(laid.sent)
        IN  /\ EncodeOxEndOfSession(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Symbol Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxSymbolMappingMessage ==
    << [ value |-> [ feedSymbol      |-> Placed(1, 6),
                     osiSymbol       |-> Placed(7, 21),
                     symbolCondition |-> Placed(28, 1),
                     underlying      |-> Placed(29, 8) ],
         sent  |-> Placed(1, 36) ] >>

(* Ox Symbol Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutOxSymbolMappingMessage ==
    \A at \in DOMAIN LaidOxSymbolMappingMessage :
        LET laid == LaidOxSymbolMappingMessage[at]
            read == DecodeOxSymbolMappingMessage(laid.sent)
        IN  /\ EncodeOxSymbolMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxTradingStatusMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     symbol           |-> Placed(5, 6),
                     reserved2        |-> Placed(11, 2),
                     tradingStatus    |-> Placed(13, 1),
                     reserved1        |-> Placed(14, 1),
                     gthTradingStatus |-> Placed(15, 1),
                     secondReserved1  |-> Placed(16, 1) ],
         sent  |-> Placed(1, 16) ] >>

(* Ox Trading Status Message writes every byte where the model places it, and reads it from there *)
LayoutOxTradingStatusMessage ==
    \A at \in DOMAIN LaidOxTradingStatusMessage :
        LET laid == LaidOxTradingStatusMessage[at]
            read == DecodeOxTradingStatusMessage(laid.sent)
        IN  /\ EncodeOxTradingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Width Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxWidthUpdateMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4),
                     underlying |-> Placed(5, 8),
                     widthType  |-> Placed(13, 1),
                     multiplier |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Ox Width Update Message writes every byte where the model places it, and reads it from there *)
LayoutOxWidthUpdateMessage ==
    \A at \in DOMAIN LaidOxWidthUpdateMessage :
        LET laid == LaidOxWidthUpdateMessage[at]
            read == DecodeOxWidthUpdateMessage(laid.sent)
        IN  /\ EncodeOxWidthUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Options Auction Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxOptionsAuctionUpdateMessage ==
    << [ value |-> [ timeOffset                |-> Placed(1, 4),
                     expandedSymbol            |-> Placed(5, 8),
                     auctionType               |-> Placed(13, 1),
                     referencePrice            |-> Placed(14, 8),
                     buyContracts              |-> Placed(22, 4),
                     sellContracts             |-> Placed(26, 4),
                     indicativePrice           |-> Placed(30, 8),
                     auctionOnlyPrice          |-> Placed(38, 8),
                     openingCondition          |-> Placed(46, 1),
                     compositeMarketBidPrice   |-> Placed(47, 8),
                     compositeMarketOfferPrice |-> Placed(55, 8) ],
         sent  |-> Placed(1, 62) ] >>

(* Ox Options Auction Update Message writes every byte where the model places it, and reads it from there *)
LayoutOxOptionsAuctionUpdateMessage ==
    \A at \in DOMAIN LaidOxOptionsAuctionUpdateMessage :
        LET laid == LaidOxOptionsAuctionUpdateMessage[at]
            read == DecodeOxOptionsAuctionUpdateMessage(laid.sent)
        IN  /\ EncodeOxOptionsAuctionUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Auction Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxAuctionSummaryMessage ==
    << [ value |-> [ timeOffset      |-> Placed(1, 4),
                     stockSymbol     |-> Placed(5, 8),
                     auctionType     |-> Placed(13, 1),
                     priceLong       |-> Placed(14, 8),
                     sharesContracts |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Ox Auction Summary Message writes every byte where the model places it, and reads it from there *)
LayoutOxAuctionSummaryMessage ==
    \A at \in DOMAIN LaidOxAuctionSummaryMessage :
        LET laid == LaidOxAuctionSummaryMessage[at]
            read == DecodeOxAuctionSummaryMessage(laid.sent)
        IN  /\ EncodeOxAuctionSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Auction Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxAuctionNotificationMessage ==
    << [ value |-> [ timeOffset        |-> Placed(1, 4),
                     symbol            |-> Placed(5, 6),
                     auctionId         |-> Placed(11, 8),
                     auctionType       |-> Placed(19, 1),
                     side              |-> Placed(20, 1),
                     priceLong         |-> Placed(21, 8),
                     contracts         |-> Placed(29, 4),
                     customerIndicator |-> Placed(33, 1),
                     participantId     |-> Placed(34, 4),
                     auctionEndOffset  |-> Placed(38, 4),
                     clientId          |-> Placed(42, 4) ],
         sent  |-> Placed(1, 45) ] >>

(* Ox Auction Notification Message writes every byte where the model places it, and reads it from there *)
LayoutOxAuctionNotificationMessage ==
    \A at \in DOMAIN LaidOxAuctionNotificationMessage :
        LET laid == LaidOxAuctionNotificationMessage[at]
            read == DecodeOxAuctionNotificationMessage(laid.sent)
        IN  /\ EncodeOxAuctionNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Auction Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxAuctionCancelMessage ==
    << [ value |-> [ timeOffset |-> Placed(1, 4),
                     auctionId  |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Ox Auction Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutOxAuctionCancelMessage ==
    \A at \in DOMAIN LaidOxAuctionCancelMessage :
        LET laid == LaidOxAuctionCancelMessage[at]
            read == DecodeOxAuctionCancelMessage(laid.sent)
        IN  /\ EncodeOxAuctionCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Auction Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxAuctionTradeMessage ==
    << [ value |-> [ timeOffset  |-> Placed(1, 4),
                     auctionId   |-> Placed(5, 8),
                     executionId |-> Placed(13, 8),
                     priceLong   |-> Placed(21, 8),
                     contracts   |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Ox Auction Trade Message writes every byte where the model places it, and reads it from there *)
LayoutOxAuctionTradeMessage ==
    \A at \in DOMAIN LaidOxAuctionTradeMessage :
        LET laid == LaidOxAuctionTradeMessage[at]
            read == DecodeOxAuctionTradeMessage(laid.sent)
        IN  /\ EncodeOxAuctionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Soq Strike Range Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxSoqStrikeRangeUpdateMessage ==
    << [ value |-> [ timeOffset       |-> Placed(1, 4),
                     soqIdentifier    |-> Placed(5, 20),
                     lowerStrikePrice |-> Placed(25, 8),
                     upperStrikePrice |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Ox Soq Strike Range Update Message writes every byte where the model places it, and reads it from there *)
LayoutOxSoqStrikeRangeUpdateMessage ==
    \A at \in DOMAIN LaidOxSoqStrikeRangeUpdateMessage :
        LET laid == LaidOxSoqStrikeRangeUpdateMessage[at]
            read == DecodeOxSoqStrikeRangeUpdateMessage(laid.sent)
        IN  /\ EncodeOxSoqStrikeRangeUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ox Constituent Symbol Mapping Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOxConstituentSymbolMappingMessage ==
    << [ value |-> [ feedSymbol      |-> Placed(1, 6),
                     osiSymbol       |-> Placed(7, 21),
                     symbolCondition |-> Placed(28, 1),
                     underlying      |-> Placed(29, 8),
                     soqIdentifier   |-> Placed(37, 20) ],
         sent  |-> Placed(1, 56) ] >>

(* Ox Constituent Symbol Mapping Message writes every byte where the model places it, and reads it from there *)
LayoutOxConstituentSymbolMappingMessage ==
    \A at \in DOMAIN LaidOxConstituentSymbolMappingMessage :
        LET laid == LaidOxConstituentSymbolMappingMessage[at]
            read == DecodeOxConstituentSymbolMappingMessage(laid.sent)
        IN  /\ EncodeOxConstituentSymbolMappingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> OxTimeReferenceMessageCode, body |-> LaidOxTimeReferenceMessage[1].value] ],
         sent  |-> <<18, 177>> \o LaidOxTimeReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTimeMessageCode, body |-> LaidOxTimeMessage[1].value] ],
         sent  |-> <<10, 32>> \o LaidOxTimeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxUnitClearMessageCode, body |-> LaidOxUnitClearMessage[1].value] ],
         sent  |-> <<6, 151>> \o LaidOxUnitClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTransactionBeginMessageCode, body |-> LaidOxTransactionBeginMessage[1].value] ],
         sent  |-> <<6, 188>> \o LaidOxTransactionBeginMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTransactionEndMessageCode, body |-> LaidOxTransactionEndMessage[1].value] ],
         sent  |-> <<6, 189>> \o LaidOxTransactionEndMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxAddOrderLongMessageCode, body |-> LaidOxAddOrderLongMessage[1].value] ],
         sent  |-> <<34, 33>> \o LaidOxAddOrderLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxAddOrderShortMessageCode, body |-> LaidOxAddOrderShortMessage[1].value] ],
         sent  |-> <<26, 34>> \o LaidOxAddOrderShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxAddOrderExpandedMessageCode, body |-> LaidOxAddOrderExpandedMessage[1].value] ],
         sent  |-> <<50, 47>> \o LaidOxAddOrderExpandedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxOrderExecutedMessageCode, body |-> LaidOxOrderExecutedMessage[1].value] ],
         sent  |-> <<27, 35>> \o LaidOxOrderExecutedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxOrderExecutedAtPriceSizeMessageCode, body |-> LaidOxOrderExecutedAtPriceSizeMessage[1].value] ],
         sent  |-> <<39, 36>> \o LaidOxOrderExecutedAtPriceSizeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxReduceSizeLongMessageCode, body |-> LaidOxReduceSizeLongMessage[1].value] ],
         sent  |-> <<18, 37>> \o LaidOxReduceSizeLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxReduceSizeShortMessageCode, body |-> LaidOxReduceSizeShortMessage[1].value] ],
         sent  |-> <<16, 38>> \o LaidOxReduceSizeShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxModifyOrderLongMessageCode, body |-> LaidOxModifyOrderLongMessage[1].value] ],
         sent  |-> <<27, 39>> \o LaidOxModifyOrderLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxModifyOrderShortMessageCode, body |-> LaidOxModifyOrderShortMessage[1].value] ],
         sent  |-> <<19, 40>> \o LaidOxModifyOrderShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxDeleteOrderMessageCode, body |-> LaidOxDeleteOrderMessage[1].value] ],
         sent  |-> <<14, 41>> \o LaidOxDeleteOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTradeLongMessageCode, body |-> LaidOxTradeLongMessage[1].value] ],
         sent  |-> <<42, 42>> \o LaidOxTradeLongMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTradeShortMessageCode, body |-> LaidOxTradeShortMessage[1].value] ],
         sent  |-> <<34, 43>> \o LaidOxTradeShortMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTradeExpandedMessageCode, body |-> LaidOxTradeExpandedMessage[1].value] ],
         sent  |-> <<44, 48>> \o LaidOxTradeExpandedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTradeBreakMessageCode, body |-> LaidOxTradeBreakMessage[1].value] ],
         sent  |-> <<14, 44>> \o LaidOxTradeBreakMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxEndOfSessionCode, body |-> LaidOxEndOfSession[1].value] ],
         sent  |-> <<6, 45>> \o LaidOxEndOfSession[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxSymbolMappingMessageCode, body |-> LaidOxSymbolMappingMessage[1].value] ],
         sent  |-> <<38, 46>> \o LaidOxSymbolMappingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxTradingStatusMessageCode, body |-> LaidOxTradingStatusMessage[1].value] ],
         sent  |-> <<18, 49>> \o LaidOxTradingStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxWidthUpdateMessageCode, body |-> LaidOxWidthUpdateMessage[1].value] ],
         sent  |-> <<19, 210>> \o LaidOxWidthUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxOptionsAuctionUpdateMessageCode, body |-> LaidOxOptionsAuctionUpdateMessage[1].value] ],
         sent  |-> <<64, 209>> \o LaidOxOptionsAuctionUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxAuctionSummaryMessageCode, body |-> LaidOxAuctionSummaryMessage[1].value] ],
         sent  |-> <<27, 150>> \o LaidOxAuctionSummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxAuctionNotificationMessageCode, body |-> LaidOxAuctionNotificationMessage[1].value] ],
         sent  |-> <<47, 173>> \o LaidOxAuctionNotificationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxAuctionCancelMessageCode, body |-> LaidOxAuctionCancelMessage[1].value] ],
         sent  |-> <<14, 174>> \o LaidOxAuctionCancelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxAuctionTradeMessageCode, body |-> LaidOxAuctionTradeMessage[1].value] ],
         sent  |-> <<34, 175>> \o LaidOxAuctionTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxSoqStrikeRangeUpdateMessageCode, body |-> LaidOxSoqStrikeRangeUpdateMessage[1].value] ],
         sent  |-> <<42, 157>> \o LaidOxSoqStrikeRangeUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OxConstituentSymbolMappingMessageCode, body |-> LaidOxConstituentSymbolMappingMessage[1].value] ],
         sent  |-> <<58, 158>> \o LaidOxConstituentSymbolMappingMessage[1].sent ] >>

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

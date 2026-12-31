-------------- MODULE IntelligentCross_Snapshot_v1_08_Server ---------------
(***************************************************************************)
(* Imperative Execution Intelligent Cross Tcp Snapshot v1.08               *)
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
(* Successful Login Message: 30 bytes                                      *)
(***************************************************************************)

SuccessfulLoginMessage ==
    [ marketDayIdentifier : Sample(9),
      feedIdentifier      : Sample(1),
      loginSequence       : Sample(20) ]

EncodeSuccessfulLoginMessage(message) ==
    message.marketDayIdentifier
        \o message.feedIdentifier
        \o message.loginSequence

DecodeSuccessfulLoginMessage(bytes) ==
    LET marketDayIdentifier == ReadBytes(bytes, 9) IN IF ~marketDayIdentifier.ok THEN Fail ELSE
    LET feedIdentifier == ReadBytes(marketDayIdentifier.rest, 1) IN IF ~feedIdentifier.ok THEN Fail ELSE
    LET loginSequence == ReadBytes(feedIdentifier.rest, 20) IN IF ~loginSequence.ok THEN Fail ELSE
    Ok([ marketDayIdentifier |-> marketDayIdentifier.value,
         feedIdentifier      |-> feedIdentifier.value,
         loginSequence       |-> loginSequence.value ], loginSequence.rest)

ZeroSuccessfulLoginMessage ==
    [ marketDayIdentifier |-> [i \in 1 .. 9 |-> 0],
      feedIdentifier      |-> [i \in 1 .. 1 |-> 0],
      loginSequence       |-> [i \in 1 .. 20 |-> 0] ]

(* Successful Login Message at zero, then each field in turn at the values it is checked at *)
CheckedSuccessfulLoginMessage ==
    { ZeroSuccessfulLoginMessage }
        \cup { [ZeroSuccessfulLoginMessage EXCEPT !.marketDayIdentifier = one] : one \in Sample(9) }
        \cup { [ZeroSuccessfulLoginMessage EXCEPT !.feedIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroSuccessfulLoginMessage EXCEPT !.loginSequence = one] : one \in Sample(20) }

(***************************************************************************)
(* Login Reject Message: 1 bytes                                           *)
(***************************************************************************)

LoginRejectMessage ==
    [ reasonCode : Sample(1) ]

EncodeLoginRejectMessage(message) ==
    message.reasonCode

DecodeLoginRejectMessage(bytes) ==
    LET reasonCode == ReadBytes(bytes, 1) IN IF ~reasonCode.ok THEN Fail ELSE
    Ok([ reasonCode |-> reasonCode.value ], reasonCode.rest)

ZeroLoginRejectMessage ==
    [ reasonCode |-> [i \in 1 .. 1 |-> 0] ]

(* Login Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginRejectMessage ==
    { ZeroLoginRejectMessage }
        \cup { [ZeroLoginRejectMessage EXCEPT !.reasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* End Of Snapshot Message: 8 bytes                                        *)
(***************************************************************************)

EndOfSnapshotMessage ==
    [ sequence : Sample(8) ]

EncodeEndOfSnapshotMessage(message) ==
    message.sequence

DecodeEndOfSnapshotMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 8) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroEndOfSnapshotMessage ==
    [ sequence |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSnapshotMessage ==
    { ZeroEndOfSnapshotMessage }
        \cup { [ZeroEndOfSnapshotMessage EXCEPT !.sequence = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Event Message: 11 bytes                                          *)
(***************************************************************************)

MarketEventMessage ==
    [ reserved2 : Sample(2),
      timestamp : Sample(8),
      event     : Sample(1) ]

EncodeMarketEventMessage(message) ==
    message.reserved2
        \o message.timestamp
        \o message.event

DecodeMarketEventMessage(bytes) ==
    LET reserved2 == ReadBytes(bytes, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET timestamp == ReadBytes(reserved2.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET event == ReadBytes(timestamp.rest, 1) IN IF ~event.ok THEN Fail ELSE
    Ok([ reserved2 |-> reserved2.value,
         timestamp |-> timestamp.value,
         event     |-> event.value ], event.rest)

ZeroMarketEventMessage ==
    [ reserved2 |-> [i \in 1 .. 2 |-> 0],
      timestamp |-> [i \in 1 .. 8 |-> 0],
      event     |-> [i \in 1 .. 1 |-> 0] ]

(* Market Event Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketEventMessage ==
    { ZeroMarketEventMessage }
        \cup { [ZeroMarketEventMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroMarketEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketEventMessage EXCEPT !.event = one] : one \in Sample(1) }

(***************************************************************************)
(* Symbol Information Message: 27 bytes                                    *)
(***************************************************************************)

SymbolInformationMessage ==
    [ symbolId      : Sample(2),
      timestamp     : Sample(8),
      symbol        : Sample(11),
      listingMarket : Sample(1),
      reserved1     : Sample(1),
      roundLotSize  : Sample(4) ]

EncodeSymbolInformationMessage(message) ==
    message.symbolId
        \o message.timestamp
        \o message.symbol
        \o message.listingMarket
        \o message.reserved1
        \o message.roundLotSize

DecodeSymbolInformationMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 2) IN IF ~symbolId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(symbolId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET listingMarket == ReadBytes(symbol.rest, 1) IN IF ~listingMarket.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(listingMarket.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(reserved1.rest, 4) IN IF ~roundLotSize.ok THEN Fail ELSE
    Ok([ symbolId      |-> symbolId.value,
         timestamp     |-> timestamp.value,
         symbol        |-> symbol.value,
         listingMarket |-> listingMarket.value,
         reserved1     |-> reserved1.value,
         roundLotSize  |-> roundLotSize.value ], roundLotSize.rest)

ZeroSymbolInformationMessage ==
    [ symbolId      |-> [i \in 1 .. 2 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> [i \in 1 .. 11 |-> 0],
      listingMarket |-> [i \in 1 .. 1 |-> 0],
      reserved1     |-> [i \in 1 .. 1 |-> 0],
      roundLotSize  |-> [i \in 1 .. 4 |-> 0] ]

(* Symbol Information Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolInformationMessage ==
    { ZeroSymbolInformationMessage }
        \cup { [ZeroSymbolInformationMessage EXCEPT !.symbolId = one] : one \in Sample(2) }
        \cup { [ZeroSymbolInformationMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSymbolInformationMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroSymbolInformationMessage EXCEPT !.listingMarket = one] : one \in Sample(1) }
        \cup { [ZeroSymbolInformationMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroSymbolInformationMessage EXCEPT !.roundLotSize = one] : one \in Sample(4) }

(***************************************************************************)
(* Symbol State Message: 27 bytes                                          *)
(***************************************************************************)

SymbolStateMessage ==
    [ symbolId  : Sample(2),
      timestamp : Sample(8),
      symbol    : Sample(11),
      state     : Sample(1),
      reserved1 : Sample(1),
      info      : Sample(4) ]

EncodeSymbolStateMessage(message) ==
    message.symbolId
        \o message.timestamp
        \o message.symbol
        \o message.state
        \o message.reserved1
        \o message.info

DecodeSymbolStateMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 2) IN IF ~symbolId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(symbolId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET state == ReadBytes(symbol.rest, 1) IN IF ~state.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(state.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET info == ReadBytes(reserved1.rest, 4) IN IF ~info.ok THEN Fail ELSE
    Ok([ symbolId  |-> symbolId.value,
         timestamp |-> timestamp.value,
         symbol    |-> symbol.value,
         state     |-> state.value,
         reserved1 |-> reserved1.value,
         info      |-> info.value ], info.rest)

ZeroSymbolStateMessage ==
    [ symbolId  |-> [i \in 1 .. 2 |-> 0],
      timestamp |-> [i \in 1 .. 8 |-> 0],
      symbol    |-> [i \in 1 .. 11 |-> 0],
      state     |-> [i \in 1 .. 1 |-> 0],
      reserved1 |-> [i \in 1 .. 1 |-> 0],
      info      |-> [i \in 1 .. 4 |-> 0] ]

(* Symbol State Message at zero, then each field in turn at the values it is checked at *)
CheckedSymbolStateMessage ==
    { ZeroSymbolStateMessage }
        \cup { [ZeroSymbolStateMessage EXCEPT !.symbolId = one] : one \in Sample(2) }
        \cup { [ZeroSymbolStateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSymbolStateMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroSymbolStateMessage EXCEPT !.state = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStateMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroSymbolStateMessage EXCEPT !.info = one] : one \in Sample(4) }

(***************************************************************************)
(* New Order Add Message: 46 bytes                                         *)
(***************************************************************************)

NewOrderAddMessage ==
    [ symbolId  : Sample(2),
      timestamp : Sample(8),
      orderId   : Sample(8),
      side      : Sample(1),
      shares    : Sample(4),
      symbol    : Sample(11),
      price     : Sample(8),
      reserved4 : Sample(4) ]

EncodeNewOrderAddMessage(message) ==
    message.symbolId
        \o message.timestamp
        \o message.orderId
        \o message.side
        \o message.shares
        \o message.symbol
        \o message.price
        \o message.reserved4

DecodeNewOrderAddMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 2) IN IF ~symbolId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(symbolId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET shares == ReadBytes(side.rest, 4) IN IF ~shares.ok THEN Fail ELSE
    LET symbol == ReadBytes(shares.rest, 11) IN IF ~symbol.ok THEN Fail ELSE
    LET price == ReadBytes(symbol.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(price.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    Ok([ symbolId  |-> symbolId.value,
         timestamp |-> timestamp.value,
         orderId   |-> orderId.value,
         side      |-> side.value,
         shares    |-> shares.value,
         symbol    |-> symbol.value,
         price     |-> price.value,
         reserved4 |-> reserved4.value ], reserved4.rest)

ZeroNewOrderAddMessage ==
    [ symbolId  |-> [i \in 1 .. 2 |-> 0],
      timestamp |-> [i \in 1 .. 8 |-> 0],
      orderId   |-> [i \in 1 .. 8 |-> 0],
      side      |-> [i \in 1 .. 1 |-> 0],
      shares    |-> [i \in 1 .. 4 |-> 0],
      symbol    |-> [i \in 1 .. 11 |-> 0],
      price     |-> [i \in 1 .. 8 |-> 0],
      reserved4 |-> [i \in 1 .. 4 |-> 0] ]

(* New Order Add Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderAddMessage ==
    { ZeroNewOrderAddMessage }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.symbolId = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.shares = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.symbol = one] : one \in Sample(11) }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderAddMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Partial Cancel Message: 22 bytes                                  *)
(***************************************************************************)

OrderPartialCancelMessage ==
    [ symbolId       : Sample(2),
      timestamp      : Sample(8),
      orderId        : Sample(8),
      sharesCanceled : Sample(4) ]

EncodeOrderPartialCancelMessage(message) ==
    message.symbolId
        \o message.timestamp
        \o message.orderId
        \o message.sharesCanceled

DecodeOrderPartialCancelMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 2) IN IF ~symbolId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(symbolId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET sharesCanceled == ReadBytes(orderId.rest, 4) IN IF ~sharesCanceled.ok THEN Fail ELSE
    Ok([ symbolId       |-> symbolId.value,
         timestamp      |-> timestamp.value,
         orderId        |-> orderId.value,
         sharesCanceled |-> sharesCanceled.value ], sharesCanceled.rest)

ZeroOrderPartialCancelMessage ==
    [ symbolId       |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 8 |-> 0],
      orderId        |-> [i \in 1 .. 8 |-> 0],
      sharesCanceled |-> [i \in 1 .. 4 |-> 0] ]

(* Order Partial Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderPartialCancelMessage ==
    { ZeroOrderPartialCancelMessage }
        \cup { [ZeroOrderPartialCancelMessage EXCEPT !.symbolId = one] : one \in Sample(2) }
        \cup { [ZeroOrderPartialCancelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderPartialCancelMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPartialCancelMessage EXCEPT !.sharesCanceled = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel All Message: 18 bytes                                      *)
(***************************************************************************)

OrderCancelAllMessage ==
    [ symbolId  : Sample(2),
      timestamp : Sample(8),
      orderId   : Sample(8) ]

EncodeOrderCancelAllMessage(message) ==
    message.symbolId
        \o message.timestamp
        \o message.orderId

DecodeOrderCancelAllMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 2) IN IF ~symbolId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(symbolId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ symbolId  |-> symbolId.value,
         timestamp |-> timestamp.value,
         orderId   |-> orderId.value ], orderId.rest)

ZeroOrderCancelAllMessage ==
    [ symbolId  |-> [i \in 1 .. 2 |-> 0],
      timestamp |-> [i \in 1 .. 8 |-> 0],
      orderId   |-> [i \in 1 .. 8 |-> 0] ]

(* Order Cancel All Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelAllMessage ==
    { ZeroOrderCancelAllMessage }
        \cup { [ZeroOrderCancelAllMessage EXCEPT !.symbolId = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelAllMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelAllMessage EXCEPT !.orderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Updated Message: 30 bytes                                         *)
(***************************************************************************)

OrderUpdatedMessage ==
    [ symbolId  : Sample(2),
      timestamp : Sample(8),
      orderId   : Sample(8),
      shares    : Sample(4),
      price     : Sample(8) ]

EncodeOrderUpdatedMessage(message) ==
    message.symbolId
        \o message.timestamp
        \o message.orderId
        \o message.shares
        \o message.price

DecodeOrderUpdatedMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 2) IN IF ~symbolId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(symbolId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET shares == ReadBytes(orderId.rest, 4) IN IF ~shares.ok THEN Fail ELSE
    LET price == ReadBytes(shares.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ symbolId  |-> symbolId.value,
         timestamp |-> timestamp.value,
         orderId   |-> orderId.value,
         shares    |-> shares.value,
         price     |-> price.value ], price.rest)

ZeroOrderUpdatedMessage ==
    [ symbolId  |-> [i \in 1 .. 2 |-> 0],
      timestamp |-> [i \in 1 .. 8 |-> 0],
      orderId   |-> [i \in 1 .. 8 |-> 0],
      shares    |-> [i \in 1 .. 4 |-> 0],
      price     |-> [i \in 1 .. 8 |-> 0] ]

(* Order Updated Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderUpdatedMessage ==
    { ZeroOrderUpdatedMessage }
        \cup { [ZeroOrderUpdatedMessage EXCEPT !.symbolId = one] : one \in Sample(2) }
        \cup { [ZeroOrderUpdatedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderUpdatedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderUpdatedMessage EXCEPT !.shares = one] : one \in Sample(4) }
        \cup { [ZeroOrderUpdatedMessage EXCEPT !.price = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Executed Message: 39 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ symbolId    : Sample(2),
      timestamp   : Sample(8),
      orderId     : Sample(8),
      shares      : Sample(4),
      executionId : Sample(8),
      reserved1   : Sample(1),
      price       : Sample(8) ]

EncodeOrderExecutedMessage(message) ==
    message.symbolId
        \o message.timestamp
        \o message.orderId
        \o message.shares
        \o message.executionId
        \o message.reserved1
        \o message.price

DecodeOrderExecutedMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 2) IN IF ~symbolId.ok THEN Fail ELSE
    LET timestamp == ReadBytes(symbolId.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET shares == ReadBytes(orderId.rest, 4) IN IF ~shares.ok THEN Fail ELSE
    LET executionId == ReadBytes(shares.rest, 8) IN IF ~executionId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(executionId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET price == ReadBytes(reserved1.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ symbolId    |-> symbolId.value,
         timestamp   |-> timestamp.value,
         orderId     |-> orderId.value,
         shares      |-> shares.value,
         executionId |-> executionId.value,
         reserved1   |-> reserved1.value,
         price       |-> price.value ], price.rest)

ZeroOrderExecutedMessage ==
    [ symbolId    |-> [i \in 1 .. 2 |-> 0],
      timestamp   |-> [i \in 1 .. 8 |-> 0],
      orderId     |-> [i \in 1 .. 8 |-> 0],
      shares      |-> [i \in 1 .. 4 |-> 0],
      executionId |-> [i \in 1 .. 8 |-> 0],
      reserved1   |-> [i \in 1 .. 1 |-> 0],
      price       |-> [i \in 1 .. 8 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.symbolId = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.shares = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executionId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.price = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

EndOfSnapshotMessageCode == 88  \* "X"
MarketEventMessageCode == 65  \* "A"
SymbolInformationMessageCode == 66  \* "B"
SymbolStateMessageCode == 67  \* "C"
NewOrderAddMessageCode == 68  \* "D"
OrderPartialCancelMessageCode == 70  \* "F"
OrderCancelAllMessageCode == 71  \* "G"
OrderUpdatedMessageCode == 72  \* "H"
OrderExecutedMessageCode == 74  \* "J"

Payload ==
    [ tag : {EndOfSnapshotMessageCode}, body : EndOfSnapshotMessage ]
        \cup [ tag : {MarketEventMessageCode}, body : MarketEventMessage ]
        \cup [ tag : {SymbolInformationMessageCode}, body : SymbolInformationMessage ]
        \cup [ tag : {SymbolStateMessageCode}, body : SymbolStateMessage ]
        \cup [ tag : {NewOrderAddMessageCode}, body : NewOrderAddMessage ]
        \cup [ tag : {OrderPartialCancelMessageCode}, body : OrderPartialCancelMessage ]
        \cup [ tag : {OrderCancelAllMessageCode}, body : OrderCancelAllMessage ]
        \cup [ tag : {OrderUpdatedMessageCode}, body : OrderUpdatedMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]

EncodePayload(message) ==
    CASE message.tag = EndOfSnapshotMessageCode -> EncodeEndOfSnapshotMessage(message.body)
      [] message.tag = MarketEventMessageCode -> EncodeMarketEventMessage(message.body)
      [] message.tag = SymbolInformationMessageCode -> EncodeSymbolInformationMessage(message.body)
      [] message.tag = SymbolStateMessageCode -> EncodeSymbolStateMessage(message.body)
      [] message.tag = NewOrderAddMessageCode -> EncodeNewOrderAddMessage(message.body)
      [] message.tag = OrderPartialCancelMessageCode -> EncodeOrderPartialCancelMessage(message.body)
      [] message.tag = OrderCancelAllMessageCode -> EncodeOrderCancelAllMessage(message.body)
      [] message.tag = OrderUpdatedMessageCode -> EncodeOrderUpdatedMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = EndOfSnapshotMessageCode -> DecodeEndOfSnapshotMessage(bytes)
              [] tag = MarketEventMessageCode -> DecodeMarketEventMessage(bytes)
              [] tag = SymbolInformationMessageCode -> DecodeSymbolInformationMessage(bytes)
              [] tag = SymbolStateMessageCode -> DecodeSymbolStateMessage(bytes)
              [] tag = NewOrderAddMessageCode -> DecodeNewOrderAddMessage(bytes)
              [] tag = OrderPartialCancelMessageCode -> DecodeOrderPartialCancelMessage(bytes)
              [] tag = OrderCancelAllMessageCode -> DecodeOrderCancelAllMessage(bytes)
              [] tag = OrderUpdatedMessageCode -> DecodeOrderUpdatedMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> EndOfSnapshotMessageCode, body |-> ZeroEndOfSnapshotMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> EndOfSnapshotMessageCode, body |-> one] : one \in CheckedEndOfSnapshotMessage }
        \cup { [tag |-> MarketEventMessageCode, body |-> one] : one \in CheckedMarketEventMessage }
        \cup { [tag |-> SymbolInformationMessageCode, body |-> one] : one \in CheckedSymbolInformationMessage }
        \cup { [tag |-> SymbolStateMessageCode, body |-> one] : one \in CheckedSymbolStateMessage }
        \cup { [tag |-> NewOrderAddMessageCode, body |-> one] : one \in CheckedNewOrderAddMessage }
        \cup { [tag |-> OrderPartialCancelMessageCode, body |-> one] : one \in CheckedOrderPartialCancelMessage }
        \cup { [tag |-> OrderCancelAllMessageCode, body |-> one] : one \in CheckedOrderCancelAllMessage }
        \cup { [tag |-> OrderUpdatedMessageCode, body |-> one] : one \in CheckedOrderUpdatedMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }

(***************************************************************************)
(* Binary Data Message                                                     *)
(***************************************************************************)

BinaryDataMessage ==
    [ payload : Payload ]

EncodeBinaryDataMessage(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

DecodeBinaryDataMessage(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

ZeroBinaryDataMessage ==
    [ payload |-> ZeroPayload ]

(* Binary Data Message at zero, then each field in turn at the values it is checked at *)
CheckedBinaryDataMessage ==
    { ZeroBinaryDataMessage }
        \cup { [ZeroBinaryDataMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(***************************************************************************)
(* Server Payload, selected by Server Message Type                         *)
(***************************************************************************)

SuccessfulLoginMessageCode == 65  \* "A"
LoginRejectMessageCode == 74  \* "J"
BinaryDataMessageCode == 83  \* "S"

ServerPayload ==
    [ tag : {SuccessfulLoginMessageCode}, body : SuccessfulLoginMessage ]
        \cup [ tag : {LoginRejectMessageCode}, body : LoginRejectMessage ]
        \cup [ tag : {BinaryDataMessageCode}, body : BinaryDataMessage ]

EncodeServerPayload(message) ==
    CASE message.tag = SuccessfulLoginMessageCode -> EncodeSuccessfulLoginMessage(message.body)
      [] message.tag = LoginRejectMessageCode -> EncodeLoginRejectMessage(message.body)
      [] message.tag = BinaryDataMessageCode -> EncodeBinaryDataMessage(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = SuccessfulLoginMessageCode -> DecodeSuccessfulLoginMessage(bytes)
              [] tag = LoginRejectMessageCode -> DecodeLoginRejectMessage(bytes)
              [] tag = BinaryDataMessageCode -> DecodeBinaryDataMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> SuccessfulLoginMessageCode, body |-> ZeroSuccessfulLoginMessage]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> SuccessfulLoginMessageCode, body |-> one] : one \in CheckedSuccessfulLoginMessage }
        \cup { [tag |-> LoginRejectMessageCode, body |-> one] : one \in CheckedLoginRejectMessage }
        \cup { [tag |-> BinaryDataMessageCode, body |-> one] : one \in CheckedBinaryDataMessage }

(***************************************************************************)
(* Server Packet, framed by Length                                         *)
(***************************************************************************)

ServerPacket ==
    [ serverPayload : ServerPayload ]

EncodeServerPacketBody(message) ==
    EncodeUIntBE(message.serverPayload.tag, 1)
        \o EncodeServerPayload(message.serverPayload)

(* Length counts the bytes it frames, so it is written from them *)
EncodeServerPacket(message) ==
    LET body == EncodeServerPacketBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeServerPacketBody(bytes) ==
    LET serverMessageType == ReadUIntBE(bytes, 1) IN IF ~serverMessageType.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(serverMessageType.value, serverMessageType.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerPacket(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeServerPacketBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerPacket ==
    [ serverPayload |-> ZeroServerPayload ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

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

(* Every Successful Login Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSuccessfulLoginMessage ==
    \A message \in CheckedSuccessfulLoginMessage :
        LET read == DecodeSuccessfulLoginMessage(EncodeSuccessfulLoginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRejectMessage ==
    \A message \in CheckedLoginRejectMessage :
        LET read == DecodeLoginRejectMessage(EncodeLoginRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSnapshotMessage ==
    \A message \in CheckedEndOfSnapshotMessage :
        LET read == DecodeEndOfSnapshotMessage(EncodeEndOfSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketEventMessage ==
    \A message \in CheckedMarketEventMessage :
        LET read == DecodeMarketEventMessage(EncodeMarketEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolInformationMessage ==
    \A message \in CheckedSymbolInformationMessage :
        LET read == DecodeSymbolInformationMessage(EncodeSymbolInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Symbol State Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSymbolStateMessage ==
    \A message \in CheckedSymbolStateMessage :
        LET read == DecodeSymbolStateMessage(EncodeSymbolStateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Add Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderAddMessage ==
    \A message \in CheckedNewOrderAddMessage :
        LET read == DecodeNewOrderAddMessage(EncodeNewOrderAddMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Partial Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderPartialCancelMessage ==
    \A message \in CheckedOrderPartialCancelMessage :
        LET read == DecodeOrderPartialCancelMessage(EncodeOrderPartialCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Cancel All Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelAllMessage ==
    \A message \in CheckedOrderCancelAllMessage :
        LET read == DecodeOrderCancelAllMessage(EncodeOrderCancelAllMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Updated Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderUpdatedMessage ==
    \A message \in CheckedOrderUpdatedMessage :
        LET read == DecodeOrderUpdatedMessage(EncodeOrderUpdatedMessage(message))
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

(* Every Binary Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBinaryDataMessage ==
    \A message \in CheckedBinaryDataMessage :
        LET read == DecodeBinaryDataMessage(EncodeBinaryDataMessage(message))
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

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Server Payload is selected by the Server Message Type it is written under *)
SelectsServerPayload ==
    \A message \in CheckedServerPayload :
        LET sent == EncodeServerPayload(message)
            read == DecodeServerPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Length is written from the bytes it frames *)
FramesServerPacket ==
    \A message \in CheckedServerPacket :
        LET bytes == EncodeServerPacket(message)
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

(* Successful Login Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSuccessfulLoginMessage ==
    << [ value |-> [ marketDayIdentifier |-> Placed(1, 9),
                     feedIdentifier      |-> Placed(10, 1),
                     loginSequence       |-> Placed(11, 20) ],
         sent  |-> Placed(1, 30) ] >>

(* Successful Login Message writes every byte where the model places it, and reads it from there *)
LayoutSuccessfulLoginMessage ==
    \A at \in DOMAIN LaidSuccessfulLoginMessage :
        LET laid == LaidSuccessfulLoginMessage[at]
            read == DecodeSuccessfulLoginMessage(laid.sent)
        IN  /\ EncodeSuccessfulLoginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRejectMessage ==
    << [ value |-> [ reasonCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Reject Message writes every byte where the model places it, and reads it from there *)
LayoutLoginRejectMessage ==
    \A at \in DOMAIN LaidLoginRejectMessage :
        LET laid == LaidLoginRejectMessage[at]
            read == DecodeLoginRejectMessage(laid.sent)
        IN  /\ EncodeLoginRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfSnapshotMessage ==
    << [ value |-> [ sequence |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* End Of Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfSnapshotMessage ==
    \A at \in DOMAIN LaidEndOfSnapshotMessage :
        LET laid == LaidEndOfSnapshotMessage[at]
            read == DecodeEndOfSnapshotMessage(laid.sent)
        IN  /\ EncodeEndOfSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketEventMessage ==
    << [ value |-> [ reserved2 |-> Placed(1, 2),
                     timestamp |-> Placed(3, 8),
                     event     |-> Placed(11, 1) ],
         sent  |-> Placed(1, 11) ] >>

(* Market Event Message writes every byte where the model places it, and reads it from there *)
LayoutMarketEventMessage ==
    \A at \in DOMAIN LaidMarketEventMessage :
        LET laid == LaidMarketEventMessage[at]
            read == DecodeMarketEventMessage(laid.sent)
        IN  /\ EncodeMarketEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolInformationMessage ==
    << [ value |-> [ symbolId      |-> Placed(1, 2),
                     timestamp     |-> Placed(3, 8),
                     symbol        |-> Placed(11, 11),
                     listingMarket |-> Placed(22, 1),
                     reserved1     |-> Placed(23, 1),
                     roundLotSize  |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* Symbol Information Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolInformationMessage ==
    \A at \in DOMAIN LaidSymbolInformationMessage :
        LET laid == LaidSymbolInformationMessage[at]
            read == DecodeSymbolInformationMessage(laid.sent)
        IN  /\ EncodeSymbolInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Symbol State Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSymbolStateMessage ==
    << [ value |-> [ symbolId  |-> Placed(1, 2),
                     timestamp |-> Placed(3, 8),
                     symbol    |-> Placed(11, 11),
                     state     |-> Placed(22, 1),
                     reserved1 |-> Placed(23, 1),
                     info      |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* Symbol State Message writes every byte where the model places it, and reads it from there *)
LayoutSymbolStateMessage ==
    \A at \in DOMAIN LaidSymbolStateMessage :
        LET laid == LaidSymbolStateMessage[at]
            read == DecodeSymbolStateMessage(laid.sent)
        IN  /\ EncodeSymbolStateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Add Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderAddMessage ==
    << [ value |-> [ symbolId  |-> Placed(1, 2),
                     timestamp |-> Placed(3, 8),
                     orderId   |-> Placed(11, 8),
                     side      |-> Placed(19, 1),
                     shares    |-> Placed(20, 4),
                     symbol    |-> Placed(24, 11),
                     price     |-> Placed(35, 8),
                     reserved4 |-> Placed(43, 4) ],
         sent  |-> Placed(1, 46) ] >>

(* New Order Add Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderAddMessage ==
    \A at \in DOMAIN LaidNewOrderAddMessage :
        LET laid == LaidNewOrderAddMessage[at]
            read == DecodeNewOrderAddMessage(laid.sent)
        IN  /\ EncodeNewOrderAddMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Partial Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderPartialCancelMessage ==
    << [ value |-> [ symbolId       |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 8),
                     orderId        |-> Placed(11, 8),
                     sharesCanceled |-> Placed(19, 4) ],
         sent  |-> Placed(1, 22) ] >>

(* Order Partial Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutOrderPartialCancelMessage ==
    \A at \in DOMAIN LaidOrderPartialCancelMessage :
        LET laid == LaidOrderPartialCancelMessage[at]
            read == DecodeOrderPartialCancelMessage(laid.sent)
        IN  /\ EncodeOrderPartialCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel All Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelAllMessage ==
    << [ value |-> [ symbolId  |-> Placed(1, 2),
                     timestamp |-> Placed(3, 8),
                     orderId   |-> Placed(11, 8) ],
         sent  |-> Placed(1, 18) ] >>

(* Order Cancel All Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelAllMessage ==
    \A at \in DOMAIN LaidOrderCancelAllMessage :
        LET laid == LaidOrderCancelAllMessage[at]
            read == DecodeOrderCancelAllMessage(laid.sent)
        IN  /\ EncodeOrderCancelAllMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Updated Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderUpdatedMessage ==
    << [ value |-> [ symbolId  |-> Placed(1, 2),
                     timestamp |-> Placed(3, 8),
                     orderId   |-> Placed(11, 8),
                     shares    |-> Placed(19, 4),
                     price     |-> Placed(23, 8) ],
         sent  |-> Placed(1, 30) ] >>

(* Order Updated Message writes every byte where the model places it, and reads it from there *)
LayoutOrderUpdatedMessage ==
    \A at \in DOMAIN LaidOrderUpdatedMessage :
        LET laid == LaidOrderUpdatedMessage[at]
            read == DecodeOrderUpdatedMessage(laid.sent)
        IN  /\ EncodeOrderUpdatedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedMessage ==
    << [ value |-> [ symbolId    |-> Placed(1, 2),
                     timestamp   |-> Placed(3, 8),
                     orderId     |-> Placed(11, 8),
                     shares      |-> Placed(19, 4),
                     executionId |-> Placed(23, 8),
                     reserved1   |-> Placed(31, 1),
                     price       |-> Placed(32, 8) ],
         sent  |-> Placed(1, 39) ] >>

(* Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedMessage ==
    \A at \in DOMAIN LaidOrderExecutedMessage :
        LET laid == LaidOrderExecutedMessage[at]
            read == DecodeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Binary Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBinaryDataMessage ==
    << [ value |-> [ payload |-> [tag |-> EndOfSnapshotMessageCode, body |-> LaidEndOfSnapshotMessage[1].value] ],
         sent  |-> <<88>> \o LaidEndOfSnapshotMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketEventMessageCode, body |-> LaidMarketEventMessage[1].value] ],
         sent  |-> <<65>> \o LaidMarketEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolInformationMessageCode, body |-> LaidSymbolInformationMessage[1].value] ],
         sent  |-> <<66>> \o LaidSymbolInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SymbolStateMessageCode, body |-> LaidSymbolStateMessage[1].value] ],
         sent  |-> <<67>> \o LaidSymbolStateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NewOrderAddMessageCode, body |-> LaidNewOrderAddMessage[1].value] ],
         sent  |-> <<68>> \o LaidNewOrderAddMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderPartialCancelMessageCode, body |-> LaidOrderPartialCancelMessage[1].value] ],
         sent  |-> <<70>> \o LaidOrderPartialCancelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderCancelAllMessageCode, body |-> LaidOrderCancelAllMessage[1].value] ],
         sent  |-> <<71>> \o LaidOrderCancelAllMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderUpdatedMessageCode, body |-> LaidOrderUpdatedMessage[1].value] ],
         sent  |-> <<72>> \o LaidOrderUpdatedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value] ],
         sent  |-> <<74>> \o LaidOrderExecutedMessage[1].sent ] >>

(* Binary Data Message writes every byte where the model places it, and reads it from there *)
LayoutBinaryDataMessage ==
    \A at \in DOMAIN LaidBinaryDataMessage :
        LET laid == LaidBinaryDataMessage[at]
            read == DecodeBinaryDataMessage(laid.sent)
        IN  /\ EncodeBinaryDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverPayload |-> [tag |-> SuccessfulLoginMessageCode, body |-> LaidSuccessfulLoginMessage[1].value] ],
         sent  |-> <<33, 0, 65>> \o LaidSuccessfulLoginMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LoginRejectMessageCode, body |-> LaidLoginRejectMessage[1].value] ],
         sent  |-> <<4, 0, 74>> \o LaidLoginRejectMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> BinaryDataMessageCode, body |-> LaidBinaryDataMessage[1].value] ],
         sent  |-> <<12, 0, 83>> \o LaidBinaryDataMessage[1].sent ] >>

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

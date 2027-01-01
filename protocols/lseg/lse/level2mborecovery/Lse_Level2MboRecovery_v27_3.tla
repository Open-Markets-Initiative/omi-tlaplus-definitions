-------------------- MODULE Lse_Level2MboRecovery_v27_3 --------------------
(***************************************************************************)
(* London Stock Exchange Level 2 MBO Recovery v27.3                        *)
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
(* Login Request Message: 8 bytes                                          *)
(***************************************************************************)

LoginRequestMessage ==
    [ username : Sample(8) ]

EncodeLoginRequestMessage(message) ==
    message.username

DecodeLoginRequestMessage(bytes) ==
    LET username == ReadBytes(bytes, 8) IN IF ~username.ok THEN Fail ELSE
    Ok([ username |-> username.value ], username.rest)

ZeroLoginRequestMessage ==
    [ username |-> [i \in 1 .. 8 |-> 0] ]

(* Login Request Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginRequestMessage ==
    { ZeroLoginRequestMessage }
        \cup { [ZeroLoginRequestMessage EXCEPT !.username = one] : one \in Sample(8) }

(***************************************************************************)
(* Recovery Request Message: 27 bytes                                      *)
(***************************************************************************)

RecoveryRequestMessage ==
    [ requestLevel         : Sample(1),
      instrument           : Sample(8),
      groupId              : Sample(6),
      requestOrderBookType : Sample(1),
      sourceVenue          : Sample(2),
      recoveryType         : Sample(1),
      sequenceNumber       : Sample(4),
      requestId            : Sample(4) ]

EncodeRecoveryRequestMessage(message) ==
    message.requestLevel
        \o message.instrument
        \o message.groupId
        \o message.requestOrderBookType
        \o message.sourceVenue
        \o message.recoveryType
        \o message.sequenceNumber
        \o message.requestId

DecodeRecoveryRequestMessage(bytes) ==
    LET requestLevel == ReadBytes(bytes, 1) IN IF ~requestLevel.ok THEN Fail ELSE
    LET instrument == ReadBytes(requestLevel.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET groupId == ReadBytes(instrument.rest, 6) IN IF ~groupId.ok THEN Fail ELSE
    LET requestOrderBookType == ReadBytes(groupId.rest, 1) IN IF ~requestOrderBookType.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(requestOrderBookType.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET recoveryType == ReadBytes(sourceVenue.rest, 1) IN IF ~recoveryType.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(recoveryType.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET requestId == ReadBytes(sequenceNumber.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    Ok([ requestLevel         |-> requestLevel.value,
         instrument           |-> instrument.value,
         groupId              |-> groupId.value,
         requestOrderBookType |-> requestOrderBookType.value,
         sourceVenue          |-> sourceVenue.value,
         recoveryType         |-> recoveryType.value,
         sequenceNumber       |-> sequenceNumber.value,
         requestId            |-> requestId.value ], requestId.rest)

ZeroRecoveryRequestMessage ==
    [ requestLevel         |-> [i \in 1 .. 1 |-> 0],
      instrument           |-> [i \in 1 .. 8 |-> 0],
      groupId              |-> [i \in 1 .. 6 |-> 0],
      requestOrderBookType |-> [i \in 1 .. 1 |-> 0],
      sourceVenue          |-> [i \in 1 .. 2 |-> 0],
      recoveryType         |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber       |-> [i \in 1 .. 4 |-> 0],
      requestId            |-> [i \in 1 .. 4 |-> 0] ]

(* Recovery Request Message at zero, then each field in turn at the values it is checked at *)
CheckedRecoveryRequestMessage ==
    { ZeroRecoveryRequestMessage }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.requestLevel = one] : one \in Sample(1) }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.groupId = one] : one \in Sample(6) }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.requestOrderBookType = one] : one \in Sample(1) }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.recoveryType = one] : one \in Sample(1) }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroRecoveryRequestMessage EXCEPT !.requestId = one] : one \in Sample(4) }

(***************************************************************************)
(* Login Response Message: 1 bytes                                         *)
(***************************************************************************)

LoginResponseMessage ==
    [ loginStatus : Sample(1) ]

EncodeLoginResponseMessage(message) ==
    message.loginStatus

DecodeLoginResponseMessage(bytes) ==
    LET loginStatus == ReadBytes(bytes, 1) IN IF ~loginStatus.ok THEN Fail ELSE
    Ok([ loginStatus |-> loginStatus.value ], loginStatus.rest)

ZeroLoginResponseMessage ==
    [ loginStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.loginStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Recovery Response Message: 13 bytes                                     *)
(***************************************************************************)

RecoveryResponseMessage ==
    [ sequenceNumber : Sample(4),
      count          : Sample(4),
      recoveryStatus : Sample(1),
      requestId      : Sample(4) ]

EncodeRecoveryResponseMessage(message) ==
    message.sequenceNumber
        \o message.count
        \o message.recoveryStatus
        \o message.requestId

DecodeRecoveryResponseMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET count == ReadBytes(sequenceNumber.rest, 4) IN IF ~count.ok THEN Fail ELSE
    LET recoveryStatus == ReadBytes(count.rest, 1) IN IF ~recoveryStatus.ok THEN Fail ELSE
    LET requestId == ReadBytes(recoveryStatus.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    Ok([ sequenceNumber |-> sequenceNumber.value,
         count          |-> count.value,
         recoveryStatus |-> recoveryStatus.value,
         requestId      |-> requestId.value ], requestId.rest)

ZeroRecoveryResponseMessage ==
    [ sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      count          |-> [i \in 1 .. 4 |-> 0],
      recoveryStatus |-> [i \in 1 .. 1 |-> 0],
      requestId      |-> [i \in 1 .. 4 |-> 0] ]

(* Recovery Response Message at zero, then each field in turn at the values it is checked at *)
CheckedRecoveryResponseMessage ==
    { ZeroRecoveryResponseMessage }
        \cup { [ZeroRecoveryResponseMessage EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroRecoveryResponseMessage EXCEPT !.count = one] : one \in Sample(4) }
        \cup { [ZeroRecoveryResponseMessage EXCEPT !.recoveryStatus = one] : one \in Sample(1) }
        \cup { [ZeroRecoveryResponseMessage EXCEPT !.requestId = one] : one \in Sample(4) }

(***************************************************************************)
(* Replay And Recovery Complete Message: 5 bytes                           *)
(***************************************************************************)

ReplayAndRecoveryCompleteMessage ==
    [ requestId     : Sample(4),
      tradingStatus : Sample(1) ]

EncodeReplayAndRecoveryCompleteMessage(message) ==
    message.requestId
        \o message.tradingStatus

DecodeReplayAndRecoveryCompleteMessage(bytes) ==
    LET requestId == ReadBytes(bytes, 4) IN IF ~requestId.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(requestId.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    Ok([ requestId     |-> requestId.value,
         tradingStatus |-> tradingStatus.value ], tradingStatus.rest)

ZeroReplayAndRecoveryCompleteMessage ==
    [ requestId     |-> [i \in 1 .. 4 |-> 0],
      tradingStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Replay And Recovery Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedReplayAndRecoveryCompleteMessage ==
    { ZeroReplayAndRecoveryCompleteMessage }
        \cup { [ZeroReplayAndRecoveryCompleteMessage EXCEPT !.requestId = one] : one \in Sample(4) }
        \cup { [ZeroReplayAndRecoveryCompleteMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* System Event Message: 11 bytes                                          *)
(***************************************************************************)

SystemEventMessage ==
    [ timestamp   : Sample(8),
      eventCode   : Sample(1),
      sourceVenue : Sample(2) ]

EncodeSystemEventMessage(message) ==
    message.timestamp
        \o message.eventCode
        \o message.sourceVenue

DecodeSystemEventMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(eventCode.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    Ok([ timestamp   |-> timestamp.value,
         eventCode   |-> eventCode.value,
         sourceVenue |-> sourceVenue.value ], sourceVenue.rest)

ZeroSystemEventMessage ==
    [ timestamp   |-> [i \in 1 .. 8 |-> 0],
      eventCode   |-> [i \in 1 .. 1 |-> 0],
      sourceVenue |-> [i \in 1 .. 2 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }

(***************************************************************************)
(* Instrument Status Message: 27 bytes                                     *)
(***************************************************************************)

InstrumentStatusMessage ==
    [ timestamp           : Sample(8),
      instrument          : Sample(8),
      sourceVenue         : Sample(2),
      tradingStatus       : Sample(1),
      sessionChangeReason : Sample(1),
      newEndTime          : Sample(6),
      orderBookType       : Sample(1) ]

EncodeInstrumentStatusMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.sourceVenue
        \o message.tradingStatus
        \o message.sessionChangeReason
        \o message.newEndTime
        \o message.orderBookType

DecodeInstrumentStatusMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(instrument.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(sourceVenue.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET sessionChangeReason == ReadBytes(tradingStatus.rest, 1) IN IF ~sessionChangeReason.ok THEN Fail ELSE
    LET newEndTime == ReadBytes(sessionChangeReason.rest, 6) IN IF ~newEndTime.ok THEN Fail ELSE
    LET orderBookType == ReadBytes(newEndTime.rest, 1) IN IF ~orderBookType.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         instrument          |-> instrument.value,
         sourceVenue         |-> sourceVenue.value,
         tradingStatus       |-> tradingStatus.value,
         sessionChangeReason |-> sessionChangeReason.value,
         newEndTime          |-> newEndTime.value,
         orderBookType       |-> orderBookType.value ], orderBookType.rest)

ZeroInstrumentStatusMessage ==
    [ timestamp           |-> [i \in 1 .. 8 |-> 0],
      instrument          |-> [i \in 1 .. 8 |-> 0],
      sourceVenue         |-> [i \in 1 .. 2 |-> 0],
      tradingStatus       |-> [i \in 1 .. 1 |-> 0],
      sessionChangeReason |-> [i \in 1 .. 1 |-> 0],
      newEndTime          |-> [i \in 1 .. 6 |-> 0],
      orderBookType       |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Status Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentStatusMessage ==
    { ZeroInstrumentStatusMessage }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.sessionChangeReason = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.newEndTime = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentStatusMessage EXCEPT !.orderBookType = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Mbo Message: 64 bytes                                         *)
(***************************************************************************)

AddOrderMboMessage ==
    [ timestamp     : Sample(8),
      orderId       : Sample(8),
      side          : Sample(1),
      size          : Sample(8),
      instrument    : Sample(8),
      price         : Sample(8),
      reserved8     : Sample(8),
      sourceVenue   : Sample(2),
      orderBookType : Sample(1),
      participant   : Sample(11),
      depth         : Sample(1) ]

EncodeAddOrderMboMessage(message) ==
    message.timestamp
        \o message.orderId
        \o message.side
        \o message.size
        \o message.instrument
        \o message.price
        \o message.reserved8
        \o message.sourceVenue
        \o message.orderBookType
        \o message.participant
        \o message.depth

DecodeAddOrderMboMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET size == ReadBytes(side.rest, 8) IN IF ~size.ok THEN Fail ELSE
    LET instrument == ReadBytes(size.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET price == ReadBytes(instrument.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(price.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(reserved8.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET orderBookType == ReadBytes(sourceVenue.rest, 1) IN IF ~orderBookType.ok THEN Fail ELSE
    LET participant == ReadBytes(orderBookType.rest, 11) IN IF ~participant.ok THEN Fail ELSE
    LET depth == ReadBytes(participant.rest, 1) IN IF ~depth.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         orderId       |-> orderId.value,
         side          |-> side.value,
         size          |-> size.value,
         instrument    |-> instrument.value,
         price         |-> price.value,
         reserved8     |-> reserved8.value,
         sourceVenue   |-> sourceVenue.value,
         orderBookType |-> orderBookType.value,
         participant   |-> participant.value,
         depth         |-> depth.value ], depth.rest)

ZeroAddOrderMboMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      orderId       |-> [i \in 1 .. 8 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      size          |-> [i \in 1 .. 8 |-> 0],
      instrument    |-> [i \in 1 .. 8 |-> 0],
      price         |-> [i \in 1 .. 8 |-> 0],
      reserved8     |-> [i \in 1 .. 8 |-> 0],
      sourceVenue   |-> [i \in 1 .. 2 |-> 0],
      orderBookType |-> [i \in 1 .. 1 |-> 0],
      participant   |-> [i \in 1 .. 11 |-> 0],
      depth         |-> [i \in 1 .. 1 |-> 0] ]

(* Add Order Mbo Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMboMessage ==
    { ZeroAddOrderMboMessage }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.size = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.orderBookType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.participant = one] : one \in Sample(11) }
        \cup { [ZeroAddOrderMboMessage EXCEPT !.depth = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Short Mbo Message: 43 bytes                                   *)
(***************************************************************************)

AddOrderShortMboMessage ==
    [ orderId     : Sample(8),
      size        : Sample(8),
      price       : Sample(8),
      reserved8   : Sample(8),
      participant : Sample(11) ]

EncodeAddOrderShortMboMessage(message) ==
    message.orderId
        \o message.size
        \o message.price
        \o message.reserved8
        \o message.participant

DecodeAddOrderShortMboMessage(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET size == ReadBytes(orderId.rest, 8) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(price.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET participant == ReadBytes(reserved8.rest, 11) IN IF ~participant.ok THEN Fail ELSE
    Ok([ orderId     |-> orderId.value,
         size        |-> size.value,
         price       |-> price.value,
         reserved8   |-> reserved8.value,
         participant |-> participant.value ], participant.rest)

ZeroAddOrderShortMboMessage ==
    [ orderId     |-> [i \in 1 .. 8 |-> 0],
      size        |-> [i \in 1 .. 8 |-> 0],
      price       |-> [i \in 1 .. 8 |-> 0],
      reserved8   |-> [i \in 1 .. 8 |-> 0],
      participant |-> [i \in 1 .. 11 |-> 0] ]

(* Add Order Short Mbo Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderShortMboMessage ==
    { ZeroAddOrderShortMboMessage }
        \cup { [ZeroAddOrderShortMboMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortMboMessage EXCEPT !.size = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortMboMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortMboMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortMboMessage EXCEPT !.participant = one] : one \in Sample(11) }

(***************************************************************************)
(* Order Book Clear Message: 19 bytes                                      *)
(***************************************************************************)

OrderBookClearMessage ==
    [ timestamp     : Sample(8),
      sourceVenue   : Sample(2),
      instrument    : Sample(8),
      orderBookType : Sample(1) ]

EncodeOrderBookClearMessage(message) ==
    message.timestamp
        \o message.sourceVenue
        \o message.instrument
        \o message.orderBookType

DecodeOrderBookClearMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(timestamp.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET instrument == ReadBytes(sourceVenue.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET orderBookType == ReadBytes(instrument.rest, 1) IN IF ~orderBookType.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         sourceVenue   |-> sourceVenue.value,
         instrument    |-> instrument.value,
         orderBookType |-> orderBookType.value ], orderBookType.rest)

ZeroOrderBookClearMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      sourceVenue   |-> [i \in 1 .. 2 |-> 0],
      instrument    |-> [i \in 1 .. 8 |-> 0],
      orderBookType |-> [i \in 1 .. 1 |-> 0] ]

(* Order Book Clear Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookClearMessage ==
    { ZeroOrderBookClearMessage }
        \cup { [ZeroOrderBookClearMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookClearMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroOrderBookClearMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookClearMessage EXCEPT !.orderBookType = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Message: 63 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ timestamp                : Sample(8),
      transactionTime          : Sample(8),
      sourceVenue              : Sample(2),
      executedSize             : Sample(8),
      instrument               : Sample(8),
      price                    : Sample(8),
      venueOfExecution         : Sample(1),
      reserved7                : Sample(7),
      tradeId                  : Sample(8),
      tradeType                : Sample(1),
      auctionType              : Sample(1),
      tradeFlags               : Sample(1),
      hiddenExecutionIndicator : Sample(1),
      tradeQualifier           : Sample(1) ]

EncodeTradeMessage(message) ==
    message.timestamp
        \o message.transactionTime
        \o message.sourceVenue
        \o message.executedSize
        \o message.instrument
        \o message.price
        \o message.venueOfExecution
        \o message.reserved7
        \o message.tradeId
        \o message.tradeType
        \o message.auctionType
        \o message.tradeFlags
        \o message.hiddenExecutionIndicator
        \o message.tradeQualifier

DecodeTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(timestamp.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(transactionTime.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET executedSize == ReadBytes(sourceVenue.rest, 8) IN IF ~executedSize.ok THEN Fail ELSE
    LET instrument == ReadBytes(executedSize.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET price == ReadBytes(instrument.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(price.rest, 1) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET reserved7 == ReadBytes(venueOfExecution.rest, 7) IN IF ~reserved7.ok THEN Fail ELSE
    LET tradeId == ReadBytes(reserved7.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradeType == ReadBytes(tradeId.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET auctionType == ReadBytes(tradeType.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET tradeFlags == ReadBytes(auctionType.rest, 1) IN IF ~tradeFlags.ok THEN Fail ELSE
    LET hiddenExecutionIndicator == ReadBytes(tradeFlags.rest, 1) IN IF ~hiddenExecutionIndicator.ok THEN Fail ELSE
    LET tradeQualifier == ReadBytes(hiddenExecutionIndicator.rest, 1) IN IF ~tradeQualifier.ok THEN Fail ELSE
    Ok([ timestamp                |-> timestamp.value,
         transactionTime          |-> transactionTime.value,
         sourceVenue              |-> sourceVenue.value,
         executedSize             |-> executedSize.value,
         instrument               |-> instrument.value,
         price                    |-> price.value,
         venueOfExecution         |-> venueOfExecution.value,
         reserved7                |-> reserved7.value,
         tradeId                  |-> tradeId.value,
         tradeType                |-> tradeType.value,
         auctionType              |-> auctionType.value,
         tradeFlags               |-> tradeFlags.value,
         hiddenExecutionIndicator |-> hiddenExecutionIndicator.value,
         tradeQualifier           |-> tradeQualifier.value ], tradeQualifier.rest)

ZeroTradeMessage ==
    [ timestamp                |-> [i \in 1 .. 8 |-> 0],
      transactionTime          |-> [i \in 1 .. 8 |-> 0],
      sourceVenue              |-> [i \in 1 .. 2 |-> 0],
      executedSize             |-> [i \in 1 .. 8 |-> 0],
      instrument               |-> [i \in 1 .. 8 |-> 0],
      price                    |-> [i \in 1 .. 8 |-> 0],
      venueOfExecution         |-> [i \in 1 .. 1 |-> 0],
      reserved7                |-> [i \in 1 .. 7 |-> 0],
      tradeId                  |-> [i \in 1 .. 8 |-> 0],
      tradeType                |-> [i \in 1 .. 1 |-> 0],
      auctionType              |-> [i \in 1 .. 1 |-> 0],
      tradeFlags               |-> [i \in 1 .. 1 |-> 0],
      hiddenExecutionIndicator |-> [i \in 1 .. 1 |-> 0],
      tradeQualifier           |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.executedSize = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.venueOfExecution = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.reserved7 = one] : one \in Sample(7) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeFlags = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.hiddenExecutionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeQualifier = one] : one \in Sample(1) }

(***************************************************************************)
(* Instrument Directory Extended Message: 310 bytes                        *)
(***************************************************************************)

InstrumentDirectoryExtendedMessage ==
    [ timestamp                       : Sample(8),
      instrument                      : Sample(8),
      isin                            : Sample(12),
      sedol                           : Sample(8),
      allowedBookTypes                : Sample(1),
      sourceVenue                     : Sample(2),
      venueInstrumentId               : Sample(11),
      segment                         : Sample(6),
      currency                        : Sample(3),
      tickId                          : Sample(2),
      previousDaysClosingPrice        : Sample(8),
      reserved8                       : Sample(8),
      dynamicCircuitBreakerTolerances : Sample(8),
      staticCircuitBreakerTolerances  : Sample(8),
      firstReserved1                  : Sample(1),
      secondReserved1                 : Sample(1),
      expirationDate                  : Sample(8),
      listingStartDate                : Sample(8),
      listingEndDate                  : Sample(8),
      minimumLotMinimumExecutionSize  : Sample(8),
      lastPriceInPrecedingSession     : Sample(8),
      lastPriceInPrecedingSessionDate : Sample(8),
      thirdReserved1                  : Sample(1),
      secondReserved8                 : Sample(8),
      thirdReserved8                  : Sample(8),
      exMarkerCode                    : Sample(2),
      securityType                    : Sample(1),
      countryOfRegister               : Sample(3),
      exchangeMarketSize              : Sample(8),
      minimumPeakSizeMultiplier       : Sample(8),
      securityMaximumSpread           : Sample(8),
      clearingType                    : Sample(1),
      strikePrice                     : Sample(8),
      securityExchange                : Sample(11),
      reserved12                      : Sample(12),
      reserved1                       : Sample(1),
      fourthReserved8                 : Sample(8),
      fifthReserved8                  : Sample(8),
      partitionId                     : Sample(1),
      sixthReserved8                  : Sample(8),
      seventhReserved8                : Sample(8),
      reserved4                       : Sample(4),
      reserved2                       : Sample(2),
      symbol                          : Sample(8),
      description                     : Sample(40) ]

EncodeInstrumentDirectoryExtendedMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.isin
        \o message.sedol
        \o message.allowedBookTypes
        \o message.sourceVenue
        \o message.venueInstrumentId
        \o message.segment
        \o message.currency
        \o message.tickId
        \o message.previousDaysClosingPrice
        \o message.reserved8
        \o message.dynamicCircuitBreakerTolerances
        \o message.staticCircuitBreakerTolerances
        \o message.firstReserved1
        \o message.secondReserved1
        \o message.expirationDate
        \o message.listingStartDate
        \o message.listingEndDate
        \o message.minimumLotMinimumExecutionSize
        \o message.lastPriceInPrecedingSession
        \o message.lastPriceInPrecedingSessionDate
        \o message.thirdReserved1
        \o message.secondReserved8
        \o message.thirdReserved8
        \o message.exMarkerCode
        \o message.securityType
        \o message.countryOfRegister
        \o message.exchangeMarketSize
        \o message.minimumPeakSizeMultiplier
        \o message.securityMaximumSpread
        \o message.clearingType
        \o message.strikePrice
        \o message.securityExchange
        \o message.reserved12
        \o message.reserved1
        \o message.fourthReserved8
        \o message.fifthReserved8
        \o message.partitionId
        \o message.sixthReserved8
        \o message.seventhReserved8
        \o message.reserved4
        \o message.reserved2
        \o message.symbol
        \o message.description

DecodeInstrumentDirectoryExtendedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET isin == ReadBytes(instrument.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET sedol == ReadBytes(isin.rest, 8) IN IF ~sedol.ok THEN Fail ELSE
    LET allowedBookTypes == ReadBytes(sedol.rest, 1) IN IF ~allowedBookTypes.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(allowedBookTypes.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET venueInstrumentId == ReadBytes(sourceVenue.rest, 11) IN IF ~venueInstrumentId.ok THEN Fail ELSE
    LET segment == ReadBytes(venueInstrumentId.rest, 6) IN IF ~segment.ok THEN Fail ELSE
    LET currency == ReadBytes(segment.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET tickId == ReadBytes(currency.rest, 2) IN IF ~tickId.ok THEN Fail ELSE
    LET previousDaysClosingPrice == ReadBytes(tickId.rest, 8) IN IF ~previousDaysClosingPrice.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(previousDaysClosingPrice.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET dynamicCircuitBreakerTolerances == ReadBytes(reserved8.rest, 8) IN IF ~dynamicCircuitBreakerTolerances.ok THEN Fail ELSE
    LET staticCircuitBreakerTolerances == ReadBytes(dynamicCircuitBreakerTolerances.rest, 8) IN IF ~staticCircuitBreakerTolerances.ok THEN Fail ELSE
    LET firstReserved1 == ReadBytes(staticCircuitBreakerTolerances.rest, 1) IN IF ~firstReserved1.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(firstReserved1.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(secondReserved1.rest, 8) IN IF ~expirationDate.ok THEN Fail ELSE
    LET listingStartDate == ReadBytes(expirationDate.rest, 8) IN IF ~listingStartDate.ok THEN Fail ELSE
    LET listingEndDate == ReadBytes(listingStartDate.rest, 8) IN IF ~listingEndDate.ok THEN Fail ELSE
    LET minimumLotMinimumExecutionSize == ReadBytes(listingEndDate.rest, 8) IN IF ~minimumLotMinimumExecutionSize.ok THEN Fail ELSE
    LET lastPriceInPrecedingSession == ReadBytes(minimumLotMinimumExecutionSize.rest, 8) IN IF ~lastPriceInPrecedingSession.ok THEN Fail ELSE
    LET lastPriceInPrecedingSessionDate == ReadBytes(lastPriceInPrecedingSession.rest, 8) IN IF ~lastPriceInPrecedingSessionDate.ok THEN Fail ELSE
    LET thirdReserved1 == ReadBytes(lastPriceInPrecedingSessionDate.rest, 1) IN IF ~thirdReserved1.ok THEN Fail ELSE
    LET secondReserved8 == ReadBytes(thirdReserved1.rest, 8) IN IF ~secondReserved8.ok THEN Fail ELSE
    LET thirdReserved8 == ReadBytes(secondReserved8.rest, 8) IN IF ~thirdReserved8.ok THEN Fail ELSE
    LET exMarkerCode == ReadBytes(thirdReserved8.rest, 2) IN IF ~exMarkerCode.ok THEN Fail ELSE
    LET securityType == ReadBytes(exMarkerCode.rest, 1) IN IF ~securityType.ok THEN Fail ELSE
    LET countryOfRegister == ReadBytes(securityType.rest, 3) IN IF ~countryOfRegister.ok THEN Fail ELSE
    LET exchangeMarketSize == ReadBytes(countryOfRegister.rest, 8) IN IF ~exchangeMarketSize.ok THEN Fail ELSE
    LET minimumPeakSizeMultiplier == ReadBytes(exchangeMarketSize.rest, 8) IN IF ~minimumPeakSizeMultiplier.ok THEN Fail ELSE
    LET securityMaximumSpread == ReadBytes(minimumPeakSizeMultiplier.rest, 8) IN IF ~securityMaximumSpread.ok THEN Fail ELSE
    LET clearingType == ReadBytes(securityMaximumSpread.rest, 1) IN IF ~clearingType.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(clearingType.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(strikePrice.rest, 11) IN IF ~securityExchange.ok THEN Fail ELSE
    LET reserved12 == ReadBytes(securityExchange.rest, 12) IN IF ~reserved12.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(reserved12.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET fourthReserved8 == ReadBytes(reserved1.rest, 8) IN IF ~fourthReserved8.ok THEN Fail ELSE
    LET fifthReserved8 == ReadBytes(fourthReserved8.rest, 8) IN IF ~fifthReserved8.ok THEN Fail ELSE
    LET partitionId == ReadBytes(fifthReserved8.rest, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET sixthReserved8 == ReadBytes(partitionId.rest, 8) IN IF ~sixthReserved8.ok THEN Fail ELSE
    LET seventhReserved8 == ReadBytes(sixthReserved8.rest, 8) IN IF ~seventhReserved8.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(seventhReserved8.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(reserved4.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET symbol == ReadBytes(reserved2.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET description == ReadBytes(symbol.rest, 40) IN IF ~description.ok THEN Fail ELSE
    Ok([ timestamp                       |-> timestamp.value,
         instrument                      |-> instrument.value,
         isin                            |-> isin.value,
         sedol                           |-> sedol.value,
         allowedBookTypes                |-> allowedBookTypes.value,
         sourceVenue                     |-> sourceVenue.value,
         venueInstrumentId               |-> venueInstrumentId.value,
         segment                         |-> segment.value,
         currency                        |-> currency.value,
         tickId                          |-> tickId.value,
         previousDaysClosingPrice        |-> previousDaysClosingPrice.value,
         reserved8                       |-> reserved8.value,
         dynamicCircuitBreakerTolerances |-> dynamicCircuitBreakerTolerances.value,
         staticCircuitBreakerTolerances  |-> staticCircuitBreakerTolerances.value,
         firstReserved1                  |-> firstReserved1.value,
         secondReserved1                 |-> secondReserved1.value,
         expirationDate                  |-> expirationDate.value,
         listingStartDate                |-> listingStartDate.value,
         listingEndDate                  |-> listingEndDate.value,
         minimumLotMinimumExecutionSize  |-> minimumLotMinimumExecutionSize.value,
         lastPriceInPrecedingSession     |-> lastPriceInPrecedingSession.value,
         lastPriceInPrecedingSessionDate |-> lastPriceInPrecedingSessionDate.value,
         thirdReserved1                  |-> thirdReserved1.value,
         secondReserved8                 |-> secondReserved8.value,
         thirdReserved8                  |-> thirdReserved8.value,
         exMarkerCode                    |-> exMarkerCode.value,
         securityType                    |-> securityType.value,
         countryOfRegister               |-> countryOfRegister.value,
         exchangeMarketSize              |-> exchangeMarketSize.value,
         minimumPeakSizeMultiplier       |-> minimumPeakSizeMultiplier.value,
         securityMaximumSpread           |-> securityMaximumSpread.value,
         clearingType                    |-> clearingType.value,
         strikePrice                     |-> strikePrice.value,
         securityExchange                |-> securityExchange.value,
         reserved12                      |-> reserved12.value,
         reserved1                       |-> reserved1.value,
         fourthReserved8                 |-> fourthReserved8.value,
         fifthReserved8                  |-> fifthReserved8.value,
         partitionId                     |-> partitionId.value,
         sixthReserved8                  |-> sixthReserved8.value,
         seventhReserved8                |-> seventhReserved8.value,
         reserved4                       |-> reserved4.value,
         reserved2                       |-> reserved2.value,
         symbol                          |-> symbol.value,
         description                     |-> description.value ], description.rest)

ZeroInstrumentDirectoryExtendedMessage ==
    [ timestamp                       |-> [i \in 1 .. 8 |-> 0],
      instrument                      |-> [i \in 1 .. 8 |-> 0],
      isin                            |-> [i \in 1 .. 12 |-> 0],
      sedol                           |-> [i \in 1 .. 8 |-> 0],
      allowedBookTypes                |-> [i \in 1 .. 1 |-> 0],
      sourceVenue                     |-> [i \in 1 .. 2 |-> 0],
      venueInstrumentId               |-> [i \in 1 .. 11 |-> 0],
      segment                         |-> [i \in 1 .. 6 |-> 0],
      currency                        |-> [i \in 1 .. 3 |-> 0],
      tickId                          |-> [i \in 1 .. 2 |-> 0],
      previousDaysClosingPrice        |-> [i \in 1 .. 8 |-> 0],
      reserved8                       |-> [i \in 1 .. 8 |-> 0],
      dynamicCircuitBreakerTolerances |-> [i \in 1 .. 8 |-> 0],
      staticCircuitBreakerTolerances  |-> [i \in 1 .. 8 |-> 0],
      firstReserved1                  |-> [i \in 1 .. 1 |-> 0],
      secondReserved1                 |-> [i \in 1 .. 1 |-> 0],
      expirationDate                  |-> [i \in 1 .. 8 |-> 0],
      listingStartDate                |-> [i \in 1 .. 8 |-> 0],
      listingEndDate                  |-> [i \in 1 .. 8 |-> 0],
      minimumLotMinimumExecutionSize  |-> [i \in 1 .. 8 |-> 0],
      lastPriceInPrecedingSession     |-> [i \in 1 .. 8 |-> 0],
      lastPriceInPrecedingSessionDate |-> [i \in 1 .. 8 |-> 0],
      thirdReserved1                  |-> [i \in 1 .. 1 |-> 0],
      secondReserved8                 |-> [i \in 1 .. 8 |-> 0],
      thirdReserved8                  |-> [i \in 1 .. 8 |-> 0],
      exMarkerCode                    |-> [i \in 1 .. 2 |-> 0],
      securityType                    |-> [i \in 1 .. 1 |-> 0],
      countryOfRegister               |-> [i \in 1 .. 3 |-> 0],
      exchangeMarketSize              |-> [i \in 1 .. 8 |-> 0],
      minimumPeakSizeMultiplier       |-> [i \in 1 .. 8 |-> 0],
      securityMaximumSpread           |-> [i \in 1 .. 8 |-> 0],
      clearingType                    |-> [i \in 1 .. 1 |-> 0],
      strikePrice                     |-> [i \in 1 .. 8 |-> 0],
      securityExchange                |-> [i \in 1 .. 11 |-> 0],
      reserved12                      |-> [i \in 1 .. 12 |-> 0],
      reserved1                       |-> [i \in 1 .. 1 |-> 0],
      fourthReserved8                 |-> [i \in 1 .. 8 |-> 0],
      fifthReserved8                  |-> [i \in 1 .. 8 |-> 0],
      partitionId                     |-> [i \in 1 .. 1 |-> 0],
      sixthReserved8                  |-> [i \in 1 .. 8 |-> 0],
      seventhReserved8                |-> [i \in 1 .. 8 |-> 0],
      reserved4                       |-> [i \in 1 .. 4 |-> 0],
      reserved2                       |-> [i \in 1 .. 2 |-> 0],
      symbol                          |-> [i \in 1 .. 8 |-> 0],
      description                     |-> [i \in 1 .. 40 |-> 0] ]

(* Instrument Directory Extended Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDirectoryExtendedMessage ==
    { ZeroInstrumentDirectoryExtendedMessage }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.sedol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.allowedBookTypes = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.venueInstrumentId = one] : one \in Sample(11) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.segment = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.tickId = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.previousDaysClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.dynamicCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.staticCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.firstReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.expirationDate = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.listingStartDate = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.listingEndDate = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.minimumLotMinimumExecutionSize = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.lastPriceInPrecedingSession = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.lastPriceInPrecedingSessionDate = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.thirdReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.secondReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.thirdReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.exMarkerCode = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.securityType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.countryOfRegister = one] : one \in Sample(3) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.exchangeMarketSize = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.minimumPeakSizeMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.securityMaximumSpread = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.clearingType = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.securityExchange = one] : one \in Sample(11) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.reserved12 = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.fourthReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.fifthReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.sixthReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.seventhReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryExtendedMessage EXCEPT !.description = one] : one \in Sample(40) }

(***************************************************************************)
(* Statistics Snapshot Message: 270 bytes                                  *)
(***************************************************************************)

StatisticsSnapshotMessage ==
    [ timestamp                : Sample(8),
      instrument               : Sample(8),
      sourceVenue              : Sample(2),
      volume                   : Sample(8),
      volumeOnBookOnly         : Sample(8),
      vwap                     : Sample(8),
      vwapOnBookOnly           : Sample(8),
      numberOfTrades           : Sample(4),
      numberOfTradesOnBookOnly : Sample(4),
      turnover                 : Sample(8),
      turnoverOnBookOnly       : Sample(8),
      officialOpeningPrice     : Sample(8),
      officialClosingPrice     : Sample(8),
      tradeHighOnBookOnly      : Sample(8),
      tradeLowOnBookOnly       : Sample(8),
      tradeHigh                : Sample(8),
      tradeLow                 : Sample(8),
      fiftyTwoWeekTradeHigh    : Sample(8),
      fiftyTwoWeekTradeLow     : Sample(8),
      openingPriceIndicator    : Sample(1),
      closingPriceIndicator    : Sample(1),
      iauPrice                 : Sample(8),
      iauPairedSize            : Sample(8),
      imbalanceQuantity        : Sample(8),
      imbalanceDirection       : Sample(1),
      bestClosingBidPrice      : Sample(8),
      bestClosingAskPrice      : Sample(8),
      bestClosingBidSize       : Sample(8),
      bestClosingAskSize       : Sample(8),
      reserved8                : Sample(8),
      secondReserved8          : Sample(8),
      thirdReserved8           : Sample(8),
      fourthReserved8          : Sample(8),
      auctionType              : Sample(1),
      lastTradePrice           : Sample(8),
      lastTradeQuantity        : Sample(8),
      lastTradeTime            : Sample(8),
      staticReferencePrice     : Sample(8),
      dynamicReferencePrice    : Sample(8) ]

EncodeStatisticsSnapshotMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.sourceVenue
        \o message.volume
        \o message.volumeOnBookOnly
        \o message.vwap
        \o message.vwapOnBookOnly
        \o message.numberOfTrades
        \o message.numberOfTradesOnBookOnly
        \o message.turnover
        \o message.turnoverOnBookOnly
        \o message.officialOpeningPrice
        \o message.officialClosingPrice
        \o message.tradeHighOnBookOnly
        \o message.tradeLowOnBookOnly
        \o message.tradeHigh
        \o message.tradeLow
        \o message.fiftyTwoWeekTradeHigh
        \o message.fiftyTwoWeekTradeLow
        \o message.openingPriceIndicator
        \o message.closingPriceIndicator
        \o message.iauPrice
        \o message.iauPairedSize
        \o message.imbalanceQuantity
        \o message.imbalanceDirection
        \o message.bestClosingBidPrice
        \o message.bestClosingAskPrice
        \o message.bestClosingBidSize
        \o message.bestClosingAskSize
        \o message.reserved8
        \o message.secondReserved8
        \o message.thirdReserved8
        \o message.fourthReserved8
        \o message.auctionType
        \o message.lastTradePrice
        \o message.lastTradeQuantity
        \o message.lastTradeTime
        \o message.staticReferencePrice
        \o message.dynamicReferencePrice

DecodeStatisticsSnapshotMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(instrument.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET volume == ReadBytes(sourceVenue.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET volumeOnBookOnly == ReadBytes(volume.rest, 8) IN IF ~volumeOnBookOnly.ok THEN Fail ELSE
    LET vwap == ReadBytes(volumeOnBookOnly.rest, 8) IN IF ~vwap.ok THEN Fail ELSE
    LET vwapOnBookOnly == ReadBytes(vwap.rest, 8) IN IF ~vwapOnBookOnly.ok THEN Fail ELSE
    LET numberOfTrades == ReadBytes(vwapOnBookOnly.rest, 4) IN IF ~numberOfTrades.ok THEN Fail ELSE
    LET numberOfTradesOnBookOnly == ReadBytes(numberOfTrades.rest, 4) IN IF ~numberOfTradesOnBookOnly.ok THEN Fail ELSE
    LET turnover == ReadBytes(numberOfTradesOnBookOnly.rest, 8) IN IF ~turnover.ok THEN Fail ELSE
    LET turnoverOnBookOnly == ReadBytes(turnover.rest, 8) IN IF ~turnoverOnBookOnly.ok THEN Fail ELSE
    LET officialOpeningPrice == ReadBytes(turnoverOnBookOnly.rest, 8) IN IF ~officialOpeningPrice.ok THEN Fail ELSE
    LET officialClosingPrice == ReadBytes(officialOpeningPrice.rest, 8) IN IF ~officialClosingPrice.ok THEN Fail ELSE
    LET tradeHighOnBookOnly == ReadBytes(officialClosingPrice.rest, 8) IN IF ~tradeHighOnBookOnly.ok THEN Fail ELSE
    LET tradeLowOnBookOnly == ReadBytes(tradeHighOnBookOnly.rest, 8) IN IF ~tradeLowOnBookOnly.ok THEN Fail ELSE
    LET tradeHigh == ReadBytes(tradeLowOnBookOnly.rest, 8) IN IF ~tradeHigh.ok THEN Fail ELSE
    LET tradeLow == ReadBytes(tradeHigh.rest, 8) IN IF ~tradeLow.ok THEN Fail ELSE
    LET fiftyTwoWeekTradeHigh == ReadBytes(tradeLow.rest, 8) IN IF ~fiftyTwoWeekTradeHigh.ok THEN Fail ELSE
    LET fiftyTwoWeekTradeLow == ReadBytes(fiftyTwoWeekTradeHigh.rest, 8) IN IF ~fiftyTwoWeekTradeLow.ok THEN Fail ELSE
    LET openingPriceIndicator == ReadBytes(fiftyTwoWeekTradeLow.rest, 1) IN IF ~openingPriceIndicator.ok THEN Fail ELSE
    LET closingPriceIndicator == ReadBytes(openingPriceIndicator.rest, 1) IN IF ~closingPriceIndicator.ok THEN Fail ELSE
    LET iauPrice == ReadBytes(closingPriceIndicator.rest, 8) IN IF ~iauPrice.ok THEN Fail ELSE
    LET iauPairedSize == ReadBytes(iauPrice.rest, 8) IN IF ~iauPairedSize.ok THEN Fail ELSE
    LET imbalanceQuantity == ReadBytes(iauPairedSize.rest, 8) IN IF ~imbalanceQuantity.ok THEN Fail ELSE
    LET imbalanceDirection == ReadBytes(imbalanceQuantity.rest, 1) IN IF ~imbalanceDirection.ok THEN Fail ELSE
    LET bestClosingBidPrice == ReadBytes(imbalanceDirection.rest, 8) IN IF ~bestClosingBidPrice.ok THEN Fail ELSE
    LET bestClosingAskPrice == ReadBytes(bestClosingBidPrice.rest, 8) IN IF ~bestClosingAskPrice.ok THEN Fail ELSE
    LET bestClosingBidSize == ReadBytes(bestClosingAskPrice.rest, 8) IN IF ~bestClosingBidSize.ok THEN Fail ELSE
    LET bestClosingAskSize == ReadBytes(bestClosingBidSize.rest, 8) IN IF ~bestClosingAskSize.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(bestClosingAskSize.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET secondReserved8 == ReadBytes(reserved8.rest, 8) IN IF ~secondReserved8.ok THEN Fail ELSE
    LET thirdReserved8 == ReadBytes(secondReserved8.rest, 8) IN IF ~thirdReserved8.ok THEN Fail ELSE
    LET fourthReserved8 == ReadBytes(thirdReserved8.rest, 8) IN IF ~fourthReserved8.ok THEN Fail ELSE
    LET auctionType == ReadBytes(fourthReserved8.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET lastTradePrice == ReadBytes(auctionType.rest, 8) IN IF ~lastTradePrice.ok THEN Fail ELSE
    LET lastTradeQuantity == ReadBytes(lastTradePrice.rest, 8) IN IF ~lastTradeQuantity.ok THEN Fail ELSE
    LET lastTradeTime == ReadBytes(lastTradeQuantity.rest, 8) IN IF ~lastTradeTime.ok THEN Fail ELSE
    LET staticReferencePrice == ReadBytes(lastTradeTime.rest, 8) IN IF ~staticReferencePrice.ok THEN Fail ELSE
    LET dynamicReferencePrice == ReadBytes(staticReferencePrice.rest, 8) IN IF ~dynamicReferencePrice.ok THEN Fail ELSE
    Ok([ timestamp                |-> timestamp.value,
         instrument               |-> instrument.value,
         sourceVenue              |-> sourceVenue.value,
         volume                   |-> volume.value,
         volumeOnBookOnly         |-> volumeOnBookOnly.value,
         vwap                     |-> vwap.value,
         vwapOnBookOnly           |-> vwapOnBookOnly.value,
         numberOfTrades           |-> numberOfTrades.value,
         numberOfTradesOnBookOnly |-> numberOfTradesOnBookOnly.value,
         turnover                 |-> turnover.value,
         turnoverOnBookOnly       |-> turnoverOnBookOnly.value,
         officialOpeningPrice     |-> officialOpeningPrice.value,
         officialClosingPrice     |-> officialClosingPrice.value,
         tradeHighOnBookOnly      |-> tradeHighOnBookOnly.value,
         tradeLowOnBookOnly       |-> tradeLowOnBookOnly.value,
         tradeHigh                |-> tradeHigh.value,
         tradeLow                 |-> tradeLow.value,
         fiftyTwoWeekTradeHigh    |-> fiftyTwoWeekTradeHigh.value,
         fiftyTwoWeekTradeLow     |-> fiftyTwoWeekTradeLow.value,
         openingPriceIndicator    |-> openingPriceIndicator.value,
         closingPriceIndicator    |-> closingPriceIndicator.value,
         iauPrice                 |-> iauPrice.value,
         iauPairedSize            |-> iauPairedSize.value,
         imbalanceQuantity        |-> imbalanceQuantity.value,
         imbalanceDirection       |-> imbalanceDirection.value,
         bestClosingBidPrice      |-> bestClosingBidPrice.value,
         bestClosingAskPrice      |-> bestClosingAskPrice.value,
         bestClosingBidSize       |-> bestClosingBidSize.value,
         bestClosingAskSize       |-> bestClosingAskSize.value,
         reserved8                |-> reserved8.value,
         secondReserved8          |-> secondReserved8.value,
         thirdReserved8           |-> thirdReserved8.value,
         fourthReserved8          |-> fourthReserved8.value,
         auctionType              |-> auctionType.value,
         lastTradePrice           |-> lastTradePrice.value,
         lastTradeQuantity        |-> lastTradeQuantity.value,
         lastTradeTime            |-> lastTradeTime.value,
         staticReferencePrice     |-> staticReferencePrice.value,
         dynamicReferencePrice    |-> dynamicReferencePrice.value ], dynamicReferencePrice.rest)

ZeroStatisticsSnapshotMessage ==
    [ timestamp                |-> [i \in 1 .. 8 |-> 0],
      instrument               |-> [i \in 1 .. 8 |-> 0],
      sourceVenue              |-> [i \in 1 .. 2 |-> 0],
      volume                   |-> [i \in 1 .. 8 |-> 0],
      volumeOnBookOnly         |-> [i \in 1 .. 8 |-> 0],
      vwap                     |-> [i \in 1 .. 8 |-> 0],
      vwapOnBookOnly           |-> [i \in 1 .. 8 |-> 0],
      numberOfTrades           |-> [i \in 1 .. 4 |-> 0],
      numberOfTradesOnBookOnly |-> [i \in 1 .. 4 |-> 0],
      turnover                 |-> [i \in 1 .. 8 |-> 0],
      turnoverOnBookOnly       |-> [i \in 1 .. 8 |-> 0],
      officialOpeningPrice     |-> [i \in 1 .. 8 |-> 0],
      officialClosingPrice     |-> [i \in 1 .. 8 |-> 0],
      tradeHighOnBookOnly      |-> [i \in 1 .. 8 |-> 0],
      tradeLowOnBookOnly       |-> [i \in 1 .. 8 |-> 0],
      tradeHigh                |-> [i \in 1 .. 8 |-> 0],
      tradeLow                 |-> [i \in 1 .. 8 |-> 0],
      fiftyTwoWeekTradeHigh    |-> [i \in 1 .. 8 |-> 0],
      fiftyTwoWeekTradeLow     |-> [i \in 1 .. 8 |-> 0],
      openingPriceIndicator    |-> [i \in 1 .. 1 |-> 0],
      closingPriceIndicator    |-> [i \in 1 .. 1 |-> 0],
      iauPrice                 |-> [i \in 1 .. 8 |-> 0],
      iauPairedSize            |-> [i \in 1 .. 8 |-> 0],
      imbalanceQuantity        |-> [i \in 1 .. 8 |-> 0],
      imbalanceDirection       |-> [i \in 1 .. 1 |-> 0],
      bestClosingBidPrice      |-> [i \in 1 .. 8 |-> 0],
      bestClosingAskPrice      |-> [i \in 1 .. 8 |-> 0],
      bestClosingBidSize       |-> [i \in 1 .. 8 |-> 0],
      bestClosingAskSize       |-> [i \in 1 .. 8 |-> 0],
      reserved8                |-> [i \in 1 .. 8 |-> 0],
      secondReserved8          |-> [i \in 1 .. 8 |-> 0],
      thirdReserved8           |-> [i \in 1 .. 8 |-> 0],
      fourthReserved8          |-> [i \in 1 .. 8 |-> 0],
      auctionType              |-> [i \in 1 .. 1 |-> 0],
      lastTradePrice           |-> [i \in 1 .. 8 |-> 0],
      lastTradeQuantity        |-> [i \in 1 .. 8 |-> 0],
      lastTradeTime            |-> [i \in 1 .. 8 |-> 0],
      staticReferencePrice     |-> [i \in 1 .. 8 |-> 0],
      dynamicReferencePrice    |-> [i \in 1 .. 8 |-> 0] ]

(* Statistics Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsSnapshotMessage ==
    { ZeroStatisticsSnapshotMessage }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.volumeOnBookOnly = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.vwap = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.vwapOnBookOnly = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.numberOfTrades = one] : one \in Sample(4) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.numberOfTradesOnBookOnly = one] : one \in Sample(4) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.turnover = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.turnoverOnBookOnly = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.officialOpeningPrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.officialClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.tradeHighOnBookOnly = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.tradeLowOnBookOnly = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.tradeHigh = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.tradeLow = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.fiftyTwoWeekTradeHigh = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.fiftyTwoWeekTradeLow = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.openingPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.closingPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.iauPrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.iauPairedSize = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.imbalanceQuantity = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.imbalanceDirection = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.bestClosingBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.bestClosingAskPrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.bestClosingBidSize = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.bestClosingAskSize = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.secondReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.thirdReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.fourthReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.lastTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.lastTradeQuantity = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.lastTradeTime = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.staticReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.dynamicReferencePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LoginRequestMessageCode == 1  \* 0x01
RecoveryRequestMessageCode == 129  \* 0x81
LoginResponseMessageCode == 2  \* 0x02
RecoveryResponseMessageCode == 130  \* 0x82
ReplayAndRecoveryCompleteMessageCode == 131  \* 0x83
SystemEventMessageCode == 83  \* 0x53
InstrumentStatusMessageCode == 72  \* 0x48
AddOrderMboMessageCode == 65  \* 0x41
AddOrderShortMboMessageCode == 101  \* 0x65
OrderBookClearMessageCode == 121  \* 0x79
TradeMessageCode == 80  \* 0x50
InstrumentDirectoryExtendedMessageCode == 82  \* 0x52
StatisticsSnapshotMessageCode == 107  \* 0x6b

Payload ==
    [ tag : {LoginRequestMessageCode}, body : LoginRequestMessage ]
        \cup [ tag : {RecoveryRequestMessageCode}, body : RecoveryRequestMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {RecoveryResponseMessageCode}, body : RecoveryResponseMessage ]
        \cup [ tag : {ReplayAndRecoveryCompleteMessageCode}, body : ReplayAndRecoveryCompleteMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {InstrumentStatusMessageCode}, body : InstrumentStatusMessage ]
        \cup [ tag : {AddOrderMboMessageCode}, body : AddOrderMboMessage ]
        \cup [ tag : {AddOrderShortMboMessageCode}, body : AddOrderShortMboMessage ]
        \cup [ tag : {OrderBookClearMessageCode}, body : OrderBookClearMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {InstrumentDirectoryExtendedMessageCode}, body : InstrumentDirectoryExtendedMessage ]
        \cup [ tag : {StatisticsSnapshotMessageCode}, body : StatisticsSnapshotMessage ]

EncodePayload(message) ==
    CASE message.tag = LoginRequestMessageCode -> EncodeLoginRequestMessage(message.body)
      [] message.tag = RecoveryRequestMessageCode -> EncodeRecoveryRequestMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = RecoveryResponseMessageCode -> EncodeRecoveryResponseMessage(message.body)
      [] message.tag = ReplayAndRecoveryCompleteMessageCode -> EncodeReplayAndRecoveryCompleteMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = InstrumentStatusMessageCode -> EncodeInstrumentStatusMessage(message.body)
      [] message.tag = AddOrderMboMessageCode -> EncodeAddOrderMboMessage(message.body)
      [] message.tag = AddOrderShortMboMessageCode -> EncodeAddOrderShortMboMessage(message.body)
      [] message.tag = OrderBookClearMessageCode -> EncodeOrderBookClearMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = InstrumentDirectoryExtendedMessageCode -> EncodeInstrumentDirectoryExtendedMessage(message.body)
      [] message.tag = StatisticsSnapshotMessageCode -> EncodeStatisticsSnapshotMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LoginRequestMessageCode -> DecodeLoginRequestMessage(bytes)
              [] tag = RecoveryRequestMessageCode -> DecodeRecoveryRequestMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = RecoveryResponseMessageCode -> DecodeRecoveryResponseMessage(bytes)
              [] tag = ReplayAndRecoveryCompleteMessageCode -> DecodeReplayAndRecoveryCompleteMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = InstrumentStatusMessageCode -> DecodeInstrumentStatusMessage(bytes)
              [] tag = AddOrderMboMessageCode -> DecodeAddOrderMboMessage(bytes)
              [] tag = AddOrderShortMboMessageCode -> DecodeAddOrderShortMboMessage(bytes)
              [] tag = OrderBookClearMessageCode -> DecodeOrderBookClearMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = InstrumentDirectoryExtendedMessageCode -> DecodeInstrumentDirectoryExtendedMessage(bytes)
              [] tag = StatisticsSnapshotMessageCode -> DecodeStatisticsSnapshotMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LoginRequestMessageCode, body |-> one] : one \in CheckedLoginRequestMessage }
        \cup { [tag |-> RecoveryRequestMessageCode, body |-> one] : one \in CheckedRecoveryRequestMessage }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> RecoveryResponseMessageCode, body |-> one] : one \in CheckedRecoveryResponseMessage }
        \cup { [tag |-> ReplayAndRecoveryCompleteMessageCode, body |-> one] : one \in CheckedReplayAndRecoveryCompleteMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> InstrumentStatusMessageCode, body |-> one] : one \in CheckedInstrumentStatusMessage }
        \cup { [tag |-> AddOrderMboMessageCode, body |-> one] : one \in CheckedAddOrderMboMessage }
        \cup { [tag |-> AddOrderShortMboMessageCode, body |-> one] : one \in CheckedAddOrderShortMboMessage }
        \cup { [tag |-> OrderBookClearMessageCode, body |-> one] : one \in CheckedOrderBookClearMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> InstrumentDirectoryExtendedMessageCode, body |-> one] : one \in CheckedInstrumentDirectoryExtendedMessage }
        \cup { [tag |-> StatisticsSnapshotMessageCode, body |-> one] : one \in CheckedStatisticsSnapshotMessage }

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
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RecoveryRequestMessageCode, body |-> ZeroRecoveryRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RecoveryResponseMessageCode, body |-> ZeroRecoveryResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReplayAndRecoveryCompleteMessageCode, body |-> ZeroReplayAndRecoveryCompleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentStatusMessageCode, body |-> ZeroInstrumentStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMboMessageCode, body |-> ZeroAddOrderMboMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderShortMboMessageCode, body |-> ZeroAddOrderShortMboMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderBookClearMessageCode, body |-> ZeroOrderBookClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDirectoryExtendedMessageCode, body |-> ZeroInstrumentDirectoryExtendedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StatisticsSnapshotMessageCode, body |-> ZeroStatisticsSnapshotMessage]] }

(***************************************************************************)
(* Tcp Unit, framed by Length                                              *)
(***************************************************************************)

TcpUnit ==
    [ marketDataGroup : Sample(1),
      sequenceNumber  : Sample(4),
      message         : SampleLists(OneMessage) ]

EncodeTcpUnitBody(message) ==
    EncodeUIntBE(Len(message.message), 1)
        \o message.marketDataGroup
        \o message.sequenceNumber
        \o EncodeMessageList(message.message)

(* Length counts the bytes it frames, so it is written from them *)
EncodeTcpUnit(message) ==
    LET body == EncodeTcpUnitBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeTcpUnitBody(bytes) ==
    LET messageCount == ReadUIntBE(bytes, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET marketDataGroup == ReadBytes(messageCount.rest, 1) IN IF ~marketDataGroup.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(marketDataGroup.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET message == ReadMessageList(sequenceNumber.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ marketDataGroup |-> marketDataGroup.value,
         sequenceNumber  |-> sequenceNumber.value,
         message         |-> message.value ], message.rest)

DecodeTcpUnit(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeTcpUnitBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroTcpUnit ==
    [ marketDataGroup |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber  |-> [i \in 1 .. 4 |-> 0],
      message         |-> << >> ]

(* Tcp Unit at zero, then each field in turn at the values it is checked at *)
CheckedTcpUnit ==
    { ZeroTcpUnit }
        \cup { [ZeroTcpUnit EXCEPT !.marketDataGroup = one] : one \in Sample(1) }
        \cup { [ZeroTcpUnit EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTcpUnit EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

(* A run of Tcp Unit, written one after another *)
RECURSIVE EncodeTcpUnitList(_)
EncodeTcpUnitList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTcpUnit(Head(messages)) \o EncodeTcpUnitList(Tail(messages))

(* As many Tcp Unit as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadTcpUnitAll(_)
ReadTcpUnitAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeTcpUnit(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTcpUnitAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Tcp Unit of each kind, for the lists that carry them *)
OneTcpUnit == { ZeroTcpUnit }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ tcpUnit : SampleLists(OneTcpUnit) ]

EncodePacket(message) ==
    EncodeTcpUnitList(message.tcpUnit)

DecodePacket(bytes) ==
    LET tcpUnit == ReadTcpUnitAll(bytes) IN IF ~tcpUnit.ok THEN Fail ELSE
    Ok([ tcpUnit |-> tcpUnit.value ], tcpUnit.rest)

ZeroPacket ==
    [ tcpUnit |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.tcpUnit = one] : one \in SampleLists(OneTcpUnit) }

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

(* Every Login Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRequestMessage ==
    \A message \in CheckedLoginRequestMessage :
        LET read == DecodeLoginRequestMessage(EncodeLoginRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Recovery Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRecoveryRequestMessage ==
    \A message \in CheckedRecoveryRequestMessage :
        LET read == DecodeRecoveryRequestMessage(EncodeRecoveryRequestMessage(message))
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

(* Every Recovery Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRecoveryResponseMessage ==
    \A message \in CheckedRecoveryResponseMessage :
        LET read == DecodeRecoveryResponseMessage(EncodeRecoveryResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replay And Recovery Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplayAndRecoveryCompleteMessage ==
    \A message \in CheckedReplayAndRecoveryCompleteMessage :
        LET read == DecodeReplayAndRecoveryCompleteMessage(EncodeReplayAndRecoveryCompleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every System Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventMessage ==
    \A message \in CheckedSystemEventMessage :
        LET read == DecodeSystemEventMessage(EncodeSystemEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentStatusMessage ==
    \A message \in CheckedInstrumentStatusMessage :
        LET read == DecodeInstrumentStatusMessage(EncodeInstrumentStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Mbo Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMboMessage ==
    \A message \in CheckedAddOrderMboMessage :
        LET read == DecodeAddOrderMboMessage(EncodeAddOrderMboMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Short Mbo Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderShortMboMessage ==
    \A message \in CheckedAddOrderShortMboMessage :
        LET read == DecodeAddOrderShortMboMessage(EncodeAddOrderShortMboMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Book Clear Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookClearMessage ==
    \A message \in CheckedOrderBookClearMessage :
        LET read == DecodeOrderBookClearMessage(EncodeOrderBookClearMessage(message))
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

(* Every Instrument Directory Extended Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDirectoryExtendedMessage ==
    \A message \in CheckedInstrumentDirectoryExtendedMessage :
        LET read == DecodeInstrumentDirectoryExtendedMessage(EncodeInstrumentDirectoryExtendedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistics Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsSnapshotMessage ==
    \A message \in CheckedStatisticsSnapshotMessage :
        LET read == DecodeStatisticsSnapshotMessage(EncodeStatisticsSnapshotMessage(message))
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

(* Every Tcp Unit decodes back to what was encoded, and leaves nothing over *)
RoundTripTcpUnit ==
    \A message \in CheckedTcpUnit :
        LET read == DecodeTcpUnit(EncodeTcpUnit(message))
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
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

(* Length is written from the bytes it frames *)
FramesTcpUnit ==
    \A message \in CheckedTcpUnit :
        LET bytes == EncodeTcpUnit(message)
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

(* Login Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRequestMessage ==
    << [ value |-> [ username |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Login Request Message writes every byte where the model places it, and reads it from there *)
LayoutLoginRequestMessage ==
    \A at \in DOMAIN LaidLoginRequestMessage :
        LET laid == LaidLoginRequestMessage[at]
            read == DecodeLoginRequestMessage(laid.sent)
        IN  /\ EncodeLoginRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Recovery Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRecoveryRequestMessage ==
    << [ value |-> [ requestLevel         |-> Placed(1, 1),
                     instrument           |-> Placed(2, 8),
                     groupId              |-> Placed(10, 6),
                     requestOrderBookType |-> Placed(16, 1),
                     sourceVenue          |-> Placed(17, 2),
                     recoveryType         |-> Placed(19, 1),
                     sequenceNumber       |-> Placed(20, 4),
                     requestId            |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* Recovery Request Message writes every byte where the model places it, and reads it from there *)
LayoutRecoveryRequestMessage ==
    \A at \in DOMAIN LaidRecoveryRequestMessage :
        LET laid == LaidRecoveryRequestMessage[at]
            read == DecodeRecoveryRequestMessage(laid.sent)
        IN  /\ EncodeRecoveryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponseMessage ==
    << [ value |-> [ loginStatus |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Recovery Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRecoveryResponseMessage ==
    << [ value |-> [ sequenceNumber |-> Placed(1, 4),
                     count          |-> Placed(5, 4),
                     recoveryStatus |-> Placed(9, 1),
                     requestId      |-> Placed(10, 4) ],
         sent  |-> Placed(1, 13) ] >>

(* Recovery Response Message writes every byte where the model places it, and reads it from there *)
LayoutRecoveryResponseMessage ==
    \A at \in DOMAIN LaidRecoveryResponseMessage :
        LET laid == LaidRecoveryResponseMessage[at]
            read == DecodeRecoveryResponseMessage(laid.sent)
        IN  /\ EncodeRecoveryResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replay And Recovery Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplayAndRecoveryCompleteMessage ==
    << [ value |-> [ requestId     |-> Placed(1, 4),
                     tradingStatus |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Replay And Recovery Complete Message writes every byte where the model places it, and reads it from there *)
LayoutReplayAndRecoveryCompleteMessage ==
    \A at \in DOMAIN LaidReplayAndRecoveryCompleteMessage :
        LET laid == LaidReplayAndRecoveryCompleteMessage[at]
            read == DecodeReplayAndRecoveryCompleteMessage(laid.sent)
        IN  /\ EncodeReplayAndRecoveryCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ timestamp   |-> Placed(1, 8),
                     eventCode   |-> Placed(9, 1),
                     sourceVenue |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentStatusMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 8),
                     instrument          |-> Placed(9, 8),
                     sourceVenue         |-> Placed(17, 2),
                     tradingStatus       |-> Placed(19, 1),
                     sessionChangeReason |-> Placed(20, 1),
                     newEndTime          |-> Placed(21, 6),
                     orderBookType       |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Instrument Status Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentStatusMessage ==
    \A at \in DOMAIN LaidInstrumentStatusMessage :
        LET laid == LaidInstrumentStatusMessage[at]
            read == DecodeInstrumentStatusMessage(laid.sent)
        IN  /\ EncodeInstrumentStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Mbo Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMboMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     orderId       |-> Placed(9, 8),
                     side          |-> Placed(17, 1),
                     size          |-> Placed(18, 8),
                     instrument    |-> Placed(26, 8),
                     price         |-> Placed(34, 8),
                     reserved8     |-> Placed(42, 8),
                     sourceVenue   |-> Placed(50, 2),
                     orderBookType |-> Placed(52, 1),
                     participant   |-> Placed(53, 11),
                     depth         |-> Placed(64, 1) ],
         sent  |-> Placed(1, 64) ] >>

(* Add Order Mbo Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMboMessage ==
    \A at \in DOMAIN LaidAddOrderMboMessage :
        LET laid == LaidAddOrderMboMessage[at]
            read == DecodeAddOrderMboMessage(laid.sent)
        IN  /\ EncodeAddOrderMboMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Short Mbo Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderShortMboMessage ==
    << [ value |-> [ orderId     |-> Placed(1, 8),
                     size        |-> Placed(9, 8),
                     price       |-> Placed(17, 8),
                     reserved8   |-> Placed(25, 8),
                     participant |-> Placed(33, 11) ],
         sent  |-> Placed(1, 43) ] >>

(* Add Order Short Mbo Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderShortMboMessage ==
    \A at \in DOMAIN LaidAddOrderShortMboMessage :
        LET laid == LaidAddOrderShortMboMessage[at]
            read == DecodeAddOrderShortMboMessage(laid.sent)
        IN  /\ EncodeAddOrderShortMboMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Clear Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookClearMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     sourceVenue   |-> Placed(9, 2),
                     instrument    |-> Placed(11, 8),
                     orderBookType |-> Placed(19, 1) ],
         sent  |-> Placed(1, 19) ] >>

(* Order Book Clear Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookClearMessage ==
    \A at \in DOMAIN LaidOrderBookClearMessage :
        LET laid == LaidOrderBookClearMessage[at]
            read == DecodeOrderBookClearMessage(laid.sent)
        IN  /\ EncodeOrderBookClearMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ timestamp                |-> Placed(1, 8),
                     transactionTime          |-> Placed(9, 8),
                     sourceVenue              |-> Placed(17, 2),
                     executedSize             |-> Placed(19, 8),
                     instrument               |-> Placed(27, 8),
                     price                    |-> Placed(35, 8),
                     venueOfExecution         |-> Placed(43, 1),
                     reserved7                |-> Placed(44, 7),
                     tradeId                  |-> Placed(51, 8),
                     tradeType                |-> Placed(59, 1),
                     auctionType              |-> Placed(60, 1),
                     tradeFlags               |-> Placed(61, 1),
                     hiddenExecutionIndicator |-> Placed(62, 1),
                     tradeQualifier           |-> Placed(63, 1) ],
         sent  |-> Placed(1, 63) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Directory Extended Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDirectoryExtendedMessage ==
    LET first ==
            [ timestamp                       |-> Placed(1, 8),
              instrument                      |-> Placed(9, 8),
              isin                            |-> Placed(17, 12),
              sedol                           |-> Placed(29, 8),
              allowedBookTypes                |-> Placed(37, 1),
              sourceVenue                     |-> Placed(38, 2),
              venueInstrumentId               |-> Placed(40, 11),
              segment                         |-> Placed(51, 6),
              currency                        |-> Placed(57, 3),
              tickId                          |-> Placed(60, 2),
              previousDaysClosingPrice        |-> Placed(62, 8),
              reserved8                       |-> Placed(70, 8),
              dynamicCircuitBreakerTolerances |-> Placed(78, 8),
              staticCircuitBreakerTolerances  |-> Placed(86, 8),
              firstReserved1                  |-> Placed(94, 1),
              secondReserved1                 |-> Placed(95, 1),
              expirationDate                  |-> Placed(96, 8),
              listingStartDate                |-> Placed(104, 8),
              listingEndDate                  |-> Placed(112, 8),
              minimumLotMinimumExecutionSize  |-> Placed(120, 8),
              lastPriceInPrecedingSession     |-> Placed(128, 8),
              lastPriceInPrecedingSessionDate |-> Placed(136, 8),
              thirdReserved1                  |-> Placed(144, 1),
              secondReserved8                 |-> Placed(145, 8),
              thirdReserved8                  |-> Placed(153, 8),
              exMarkerCode                    |-> Placed(161, 2),
              securityType                    |-> Placed(163, 1),
              countryOfRegister               |-> Placed(164, 3),
              exchangeMarketSize              |-> Placed(167, 8),
              minimumPeakSizeMultiplier       |-> Placed(175, 8),
              securityMaximumSpread           |-> Placed(183, 8),
              clearingType                    |-> Placed(191, 1),
              strikePrice                     |-> Placed(192, 8),
              securityExchange                |-> Placed(200, 11),
              reserved12                      |-> Placed(211, 12),
              reserved1                       |-> Placed(223, 1),
              fourthReserved8                 |-> Placed(224, 8),
              fifthReserved8                  |-> Placed(232, 8),
              partitionId                     |-> Placed(240, 1),
              sixthReserved8                  |-> Placed(241, 8),
              seventhReserved8                |-> Placed(249, 8),
              reserved4                       |-> Placed(257, 4),
              reserved2                       |-> Placed(261, 2),
              symbol                          |-> Placed(263, 8),
              description                     |-> Placed(271, 40) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 310) ],
       [ value |-> [first EXCEPT !.timestamp = Paged(1, 8), !.instrument = Paged(9, 8), !.isin = Paged(17, 12), !.sedol = Paged(29, 8), !.allowedBookTypes = Paged(37, 1), !.sourceVenue = Paged(38, 2), !.venueInstrumentId = Paged(40, 11), !.segment = Paged(51, 6), !.currency = Paged(57, 3), !.tickId = Paged(60, 2), !.previousDaysClosingPrice = Paged(62, 8), !.reserved8 = Paged(70, 8), !.dynamicCircuitBreakerTolerances = Paged(78, 8), !.staticCircuitBreakerTolerances = Paged(86, 8), !.firstReserved1 = Paged(94, 1), !.secondReserved1 = Paged(95, 1), !.expirationDate = Paged(96, 8), !.listingStartDate = Paged(104, 8), !.listingEndDate = Paged(112, 8), !.minimumLotMinimumExecutionSize = Paged(120, 8), !.lastPriceInPrecedingSession = Paged(128, 8), !.lastPriceInPrecedingSessionDate = Paged(136, 8), !.thirdReserved1 = Paged(144, 1), !.secondReserved8 = Paged(145, 8), !.thirdReserved8 = Paged(153, 8), !.exMarkerCode = Paged(161, 2), !.securityType = Paged(163, 1), !.countryOfRegister = Paged(164, 3), !.exchangeMarketSize = Paged(167, 8), !.minimumPeakSizeMultiplier = Paged(175, 8), !.securityMaximumSpread = Paged(183, 8), !.clearingType = Paged(191, 1), !.strikePrice = Paged(192, 8), !.securityExchange = Paged(200, 11), !.reserved12 = Paged(211, 12), !.reserved1 = Paged(223, 1), !.fourthReserved8 = Paged(224, 8), !.fifthReserved8 = Paged(232, 8), !.partitionId = Paged(240, 1), !.sixthReserved8 = Paged(241, 8), !.seventhReserved8 = Paged(249, 8), !.reserved4 = Paged(257, 4), !.reserved2 = Paged(261, 2), !.symbol = Paged(263, 8), !.description = Paged(271, 40)],
         sent  |-> Paged(1, 310) ] >>

(* Instrument Directory Extended Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDirectoryExtendedMessage ==
    \A at \in DOMAIN LaidInstrumentDirectoryExtendedMessage :
        LET laid == LaidInstrumentDirectoryExtendedMessage[at]
            read == DecodeInstrumentDirectoryExtendedMessage(laid.sent)
        IN  /\ EncodeInstrumentDirectoryExtendedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Statistics Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStatisticsSnapshotMessage ==
    LET first ==
            [ timestamp                |-> Placed(1, 8),
              instrument               |-> Placed(9, 8),
              sourceVenue              |-> Placed(17, 2),
              volume                   |-> Placed(19, 8),
              volumeOnBookOnly         |-> Placed(27, 8),
              vwap                     |-> Placed(35, 8),
              vwapOnBookOnly           |-> Placed(43, 8),
              numberOfTrades           |-> Placed(51, 4),
              numberOfTradesOnBookOnly |-> Placed(55, 4),
              turnover                 |-> Placed(59, 8),
              turnoverOnBookOnly       |-> Placed(67, 8),
              officialOpeningPrice     |-> Placed(75, 8),
              officialClosingPrice     |-> Placed(83, 8),
              tradeHighOnBookOnly      |-> Placed(91, 8),
              tradeLowOnBookOnly       |-> Placed(99, 8),
              tradeHigh                |-> Placed(107, 8),
              tradeLow                 |-> Placed(115, 8),
              fiftyTwoWeekTradeHigh    |-> Placed(123, 8),
              fiftyTwoWeekTradeLow     |-> Placed(131, 8),
              openingPriceIndicator    |-> Placed(139, 1),
              closingPriceIndicator    |-> Placed(140, 1),
              iauPrice                 |-> Placed(141, 8),
              iauPairedSize            |-> Placed(149, 8),
              imbalanceQuantity        |-> Placed(157, 8),
              imbalanceDirection       |-> Placed(165, 1),
              bestClosingBidPrice      |-> Placed(166, 8),
              bestClosingAskPrice      |-> Placed(174, 8),
              bestClosingBidSize       |-> Placed(182, 8),
              bestClosingAskSize       |-> Placed(190, 8),
              reserved8                |-> Placed(198, 8),
              secondReserved8          |-> Placed(206, 8),
              thirdReserved8           |-> Placed(214, 8),
              fourthReserved8          |-> Placed(222, 8),
              auctionType              |-> Placed(230, 1),
              lastTradePrice           |-> Placed(231, 8),
              lastTradeQuantity        |-> Placed(239, 8),
              lastTradeTime            |-> Placed(247, 8),
              staticReferencePrice     |-> Placed(255, 8),
              dynamicReferencePrice    |-> Placed(263, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 270) ],
       [ value |-> [first EXCEPT !.timestamp = Paged(1, 8), !.instrument = Paged(9, 8), !.sourceVenue = Paged(17, 2), !.volume = Paged(19, 8), !.volumeOnBookOnly = Paged(27, 8), !.vwap = Paged(35, 8), !.vwapOnBookOnly = Paged(43, 8), !.numberOfTrades = Paged(51, 4), !.numberOfTradesOnBookOnly = Paged(55, 4), !.turnover = Paged(59, 8), !.turnoverOnBookOnly = Paged(67, 8), !.officialOpeningPrice = Paged(75, 8), !.officialClosingPrice = Paged(83, 8), !.tradeHighOnBookOnly = Paged(91, 8), !.tradeLowOnBookOnly = Paged(99, 8), !.tradeHigh = Paged(107, 8), !.tradeLow = Paged(115, 8), !.fiftyTwoWeekTradeHigh = Paged(123, 8), !.fiftyTwoWeekTradeLow = Paged(131, 8), !.openingPriceIndicator = Paged(139, 1), !.closingPriceIndicator = Paged(140, 1), !.iauPrice = Paged(141, 8), !.iauPairedSize = Paged(149, 8), !.imbalanceQuantity = Paged(157, 8), !.imbalanceDirection = Paged(165, 1), !.bestClosingBidPrice = Paged(166, 8), !.bestClosingAskPrice = Paged(174, 8), !.bestClosingBidSize = Paged(182, 8), !.bestClosingAskSize = Paged(190, 8), !.reserved8 = Paged(198, 8), !.secondReserved8 = Paged(206, 8), !.thirdReserved8 = Paged(214, 8), !.fourthReserved8 = Paged(222, 8), !.auctionType = Paged(230, 1), !.lastTradePrice = Paged(231, 8), !.lastTradeQuantity = Paged(239, 8), !.lastTradeTime = Paged(247, 8), !.staticReferencePrice = Paged(255, 8), !.dynamicReferencePrice = Paged(263, 8)],
         sent  |-> Paged(1, 270) ] >>

(* Statistics Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutStatisticsSnapshotMessage ==
    \A at \in DOMAIN LaidStatisticsSnapshotMessage :
        LET laid == LaidStatisticsSnapshotMessage[at]
            read == DecodeStatisticsSnapshotMessage(laid.sent)
        IN  /\ EncodeStatisticsSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> LoginRequestMessageCode, body |-> LaidLoginRequestMessage[1].value] ],
         sent  |-> <<11, 0, 1>> \o LaidLoginRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RecoveryRequestMessageCode, body |-> LaidRecoveryRequestMessage[1].value] ],
         sent  |-> <<30, 0, 129>> \o LaidRecoveryRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value] ],
         sent  |-> <<4, 0, 2>> \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RecoveryResponseMessageCode, body |-> LaidRecoveryResponseMessage[1].value] ],
         sent  |-> <<16, 0, 130>> \o LaidRecoveryResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReplayAndRecoveryCompleteMessageCode, body |-> LaidReplayAndRecoveryCompleteMessage[1].value] ],
         sent  |-> <<8, 0, 131>> \o LaidReplayAndRecoveryCompleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<14, 0, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentStatusMessageCode, body |-> LaidInstrumentStatusMessage[1].value] ],
         sent  |-> <<30, 0, 72>> \o LaidInstrumentStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderMboMessageCode, body |-> LaidAddOrderMboMessage[1].value] ],
         sent  |-> <<67, 0, 65>> \o LaidAddOrderMboMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderShortMboMessageCode, body |-> LaidAddOrderShortMboMessage[1].value] ],
         sent  |-> <<46, 0, 101>> \o LaidAddOrderShortMboMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderBookClearMessageCode, body |-> LaidOrderBookClearMessage[1].value] ],
         sent  |-> <<22, 0, 121>> \o LaidOrderBookClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<66, 0, 80>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDirectoryExtendedMessageCode, body |-> LaidInstrumentDirectoryExtendedMessage[1].value] ],
         sent  |-> <<57, 1, 82>> \o LaidInstrumentDirectoryExtendedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StatisticsSnapshotMessageCode, body |-> LaidStatisticsSnapshotMessage[1].value] ],
         sent  |-> <<17, 1, 107>> \o LaidStatisticsSnapshotMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tcp Unit laid out: what each field holds, and the bytes the model sends it as *)
LaidTcpUnit ==
    << [ value |-> [ marketDataGroup |-> Placed(4, 1),
                     sequenceNumber  |-> Placed(5, 4),
                     message         |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> <<49, 0, 2>> \o Placed(4, 5) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

(* Tcp Unit writes every byte where the model places it, and reads it from there *)
LayoutTcpUnit ==
    \A at \in DOMAIN LaidTcpUnit :
        LET laid == LaidTcpUnit[at]
            read == DecodeTcpUnit(laid.sent)
        IN  /\ EncodeTcpUnit(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ tcpUnit |-> <<LaidTcpUnit[1].value, LaidTcpUnit[1].value>> ],
         sent  |-> LaidTcpUnit[1].sent \o LaidTcpUnit[1].sent ] >>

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

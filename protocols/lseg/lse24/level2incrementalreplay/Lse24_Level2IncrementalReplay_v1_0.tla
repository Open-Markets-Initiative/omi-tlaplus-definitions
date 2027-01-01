---------------- MODULE Lse24_Level2IncrementalReplay_v1_0 -----------------
(***************************************************************************)
(* London Stock Exchange Level 2 Incremental Replay v1.0                   *)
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
(* Replay Request Message: 12 bytes                                        *)
(***************************************************************************)

ReplayRequestMessage ==
    [ firstMessage : Sample(4),
      count        : Sample(4),
      requestId    : Sample(4) ]

EncodeReplayRequestMessage(message) ==
    message.firstMessage
        \o message.count
        \o message.requestId

DecodeReplayRequestMessage(bytes) ==
    LET firstMessage == ReadBytes(bytes, 4) IN IF ~firstMessage.ok THEN Fail ELSE
    LET count == ReadBytes(firstMessage.rest, 4) IN IF ~count.ok THEN Fail ELSE
    LET requestId == ReadBytes(count.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    Ok([ firstMessage |-> firstMessage.value,
         count        |-> count.value,
         requestId    |-> requestId.value ], requestId.rest)

ZeroReplayRequestMessage ==
    [ firstMessage |-> [i \in 1 .. 4 |-> 0],
      count        |-> [i \in 1 .. 4 |-> 0],
      requestId    |-> [i \in 1 .. 4 |-> 0] ]

(* Replay Request Message at zero, then each field in turn at the values it is checked at *)
CheckedReplayRequestMessage ==
    { ZeroReplayRequestMessage }
        \cup { [ZeroReplayRequestMessage EXCEPT !.firstMessage = one] : one \in Sample(4) }
        \cup { [ZeroReplayRequestMessage EXCEPT !.count = one] : one \in Sample(4) }
        \cup { [ZeroReplayRequestMessage EXCEPT !.requestId = one] : one \in Sample(4) }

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
(* Replay Response Message: 13 bytes                                       *)
(***************************************************************************)

ReplayResponseMessage ==
    [ firstMessage : Sample(4),
      count        : Sample(4),
      replayStatus : Sample(1),
      requestId    : Sample(4) ]

EncodeReplayResponseMessage(message) ==
    message.firstMessage
        \o message.count
        \o message.replayStatus
        \o message.requestId

DecodeReplayResponseMessage(bytes) ==
    LET firstMessage == ReadBytes(bytes, 4) IN IF ~firstMessage.ok THEN Fail ELSE
    LET count == ReadBytes(firstMessage.rest, 4) IN IF ~count.ok THEN Fail ELSE
    LET replayStatus == ReadBytes(count.rest, 1) IN IF ~replayStatus.ok THEN Fail ELSE
    LET requestId == ReadBytes(replayStatus.rest, 4) IN IF ~requestId.ok THEN Fail ELSE
    Ok([ firstMessage |-> firstMessage.value,
         count        |-> count.value,
         replayStatus |-> replayStatus.value,
         requestId    |-> requestId.value ], requestId.rest)

ZeroReplayResponseMessage ==
    [ firstMessage |-> [i \in 1 .. 4 |-> 0],
      count        |-> [i \in 1 .. 4 |-> 0],
      replayStatus |-> [i \in 1 .. 1 |-> 0],
      requestId    |-> [i \in 1 .. 4 |-> 0] ]

(* Replay Response Message at zero, then each field in turn at the values it is checked at *)
CheckedReplayResponseMessage ==
    { ZeroReplayResponseMessage }
        \cup { [ZeroReplayResponseMessage EXCEPT !.firstMessage = one] : one \in Sample(4) }
        \cup { [ZeroReplayResponseMessage EXCEPT !.count = one] : one \in Sample(4) }
        \cup { [ZeroReplayResponseMessage EXCEPT !.replayStatus = one] : one \in Sample(1) }
        \cup { [ZeroReplayResponseMessage EXCEPT !.requestId = one] : one \in Sample(4) }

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
(* Instrument Directory Message: 138 bytes                                 *)
(***************************************************************************)

InstrumentDirectoryMessage ==
    [ timestamp                       : Sample(8),
      instrument                      : Sample(8),
      isin                            : Sample(12),
      allowedBookTypes                : Sample(1),
      sourceVenue                     : Sample(2),
      venueInstrumentId               : Sample(11),
      tickId                          : Sample(2),
      reserved8                       : Sample(8),
      dynamicCircuitBreakerTolerances : Sample(8),
      staticCircuitBreakerTolerances  : Sample(8),
      segment                         : Sample(6),
      reserved12                      : Sample(12),
      securityExchange                : Sample(11),
      currency                        : Sample(3),
      partitionId                     : Sample(1),
      reserved4                       : Sample(4),
      averageDailyTurnoverAdt         : Sample(8),
      secondReserved8                 : Sample(8),
      reserved1                       : Sample(1),
      thirdReserved8                  : Sample(8),
      fourthReserved8                 : Sample(8) ]

EncodeInstrumentDirectoryMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.isin
        \o message.allowedBookTypes
        \o message.sourceVenue
        \o message.venueInstrumentId
        \o message.tickId
        \o message.reserved8
        \o message.dynamicCircuitBreakerTolerances
        \o message.staticCircuitBreakerTolerances
        \o message.segment
        \o message.reserved12
        \o message.securityExchange
        \o message.currency
        \o message.partitionId
        \o message.reserved4
        \o message.averageDailyTurnoverAdt
        \o message.secondReserved8
        \o message.reserved1
        \o message.thirdReserved8
        \o message.fourthReserved8

DecodeInstrumentDirectoryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET isin == ReadBytes(instrument.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET allowedBookTypes == ReadBytes(isin.rest, 1) IN IF ~allowedBookTypes.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(allowedBookTypes.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET venueInstrumentId == ReadBytes(sourceVenue.rest, 11) IN IF ~venueInstrumentId.ok THEN Fail ELSE
    LET tickId == ReadBytes(venueInstrumentId.rest, 2) IN IF ~tickId.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(tickId.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET dynamicCircuitBreakerTolerances == ReadBytes(reserved8.rest, 8) IN IF ~dynamicCircuitBreakerTolerances.ok THEN Fail ELSE
    LET staticCircuitBreakerTolerances == ReadBytes(dynamicCircuitBreakerTolerances.rest, 8) IN IF ~staticCircuitBreakerTolerances.ok THEN Fail ELSE
    LET segment == ReadBytes(staticCircuitBreakerTolerances.rest, 6) IN IF ~segment.ok THEN Fail ELSE
    LET reserved12 == ReadBytes(segment.rest, 12) IN IF ~reserved12.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(reserved12.rest, 11) IN IF ~securityExchange.ok THEN Fail ELSE
    LET currency == ReadBytes(securityExchange.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET partitionId == ReadBytes(currency.rest, 1) IN IF ~partitionId.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(partitionId.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET averageDailyTurnoverAdt == ReadBytes(reserved4.rest, 8) IN IF ~averageDailyTurnoverAdt.ok THEN Fail ELSE
    LET secondReserved8 == ReadBytes(averageDailyTurnoverAdt.rest, 8) IN IF ~secondReserved8.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(secondReserved8.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET thirdReserved8 == ReadBytes(reserved1.rest, 8) IN IF ~thirdReserved8.ok THEN Fail ELSE
    LET fourthReserved8 == ReadBytes(thirdReserved8.rest, 8) IN IF ~fourthReserved8.ok THEN Fail ELSE
    Ok([ timestamp                       |-> timestamp.value,
         instrument                      |-> instrument.value,
         isin                            |-> isin.value,
         allowedBookTypes                |-> allowedBookTypes.value,
         sourceVenue                     |-> sourceVenue.value,
         venueInstrumentId               |-> venueInstrumentId.value,
         tickId                          |-> tickId.value,
         reserved8                       |-> reserved8.value,
         dynamicCircuitBreakerTolerances |-> dynamicCircuitBreakerTolerances.value,
         staticCircuitBreakerTolerances  |-> staticCircuitBreakerTolerances.value,
         segment                         |-> segment.value,
         reserved12                      |-> reserved12.value,
         securityExchange                |-> securityExchange.value,
         currency                        |-> currency.value,
         partitionId                     |-> partitionId.value,
         reserved4                       |-> reserved4.value,
         averageDailyTurnoverAdt         |-> averageDailyTurnoverAdt.value,
         secondReserved8                 |-> secondReserved8.value,
         reserved1                       |-> reserved1.value,
         thirdReserved8                  |-> thirdReserved8.value,
         fourthReserved8                 |-> fourthReserved8.value ], fourthReserved8.rest)

ZeroInstrumentDirectoryMessage ==
    [ timestamp                       |-> [i \in 1 .. 8 |-> 0],
      instrument                      |-> [i \in 1 .. 8 |-> 0],
      isin                            |-> [i \in 1 .. 12 |-> 0],
      allowedBookTypes                |-> [i \in 1 .. 1 |-> 0],
      sourceVenue                     |-> [i \in 1 .. 2 |-> 0],
      venueInstrumentId               |-> [i \in 1 .. 11 |-> 0],
      tickId                          |-> [i \in 1 .. 2 |-> 0],
      reserved8                       |-> [i \in 1 .. 8 |-> 0],
      dynamicCircuitBreakerTolerances |-> [i \in 1 .. 8 |-> 0],
      staticCircuitBreakerTolerances  |-> [i \in 1 .. 8 |-> 0],
      segment                         |-> [i \in 1 .. 6 |-> 0],
      reserved12                      |-> [i \in 1 .. 12 |-> 0],
      securityExchange                |-> [i \in 1 .. 11 |-> 0],
      currency                        |-> [i \in 1 .. 3 |-> 0],
      partitionId                     |-> [i \in 1 .. 1 |-> 0],
      reserved4                       |-> [i \in 1 .. 4 |-> 0],
      averageDailyTurnoverAdt         |-> [i \in 1 .. 8 |-> 0],
      secondReserved8                 |-> [i \in 1 .. 8 |-> 0],
      reserved1                       |-> [i \in 1 .. 1 |-> 0],
      thirdReserved8                  |-> [i \in 1 .. 8 |-> 0],
      fourthReserved8                 |-> [i \in 1 .. 8 |-> 0] ]

(* Instrument Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDirectoryMessage ==
    { ZeroInstrumentDirectoryMessage }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.allowedBookTypes = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.venueInstrumentId = one] : one \in Sample(11) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.tickId = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.dynamicCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.staticCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.segment = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved12 = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.securityExchange = one] : one \in Sample(11) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.partitionId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.averageDailyTurnoverAdt = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.secondReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.thirdReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.fourthReserved8 = one] : one \in Sample(8) }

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
(* Add Order Incremental Message: 74 bytes                                 *)
(***************************************************************************)

AddOrderIncrementalMessage ==
    [ timestamp       : Sample(8),
      orderId         : Sample(8),
      side            : Sample(1),
      size            : Sample(8),
      instrument      : Sample(8),
      price           : Sample(8),
      transactionTime : Sample(8),
      sourceVenue     : Sample(2),
      orderBookType   : Sample(1),
      participant     : Sample(11),
      orderType       : Sample(1),
      rfqId           : Sample(10) ]

EncodeAddOrderIncrementalMessage(message) ==
    message.timestamp
        \o message.orderId
        \o message.side
        \o message.size
        \o message.instrument
        \o message.price
        \o message.transactionTime
        \o message.sourceVenue
        \o message.orderBookType
        \o message.participant
        \o message.orderType
        \o message.rfqId

DecodeAddOrderIncrementalMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET size == ReadBytes(side.rest, 8) IN IF ~size.ok THEN Fail ELSE
    LET instrument == ReadBytes(size.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET price == ReadBytes(instrument.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(price.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(transactionTime.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET orderBookType == ReadBytes(sourceVenue.rest, 1) IN IF ~orderBookType.ok THEN Fail ELSE
    LET participant == ReadBytes(orderBookType.rest, 11) IN IF ~participant.ok THEN Fail ELSE
    LET orderType == ReadBytes(participant.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET rfqId == ReadBytes(orderType.rest, 10) IN IF ~rfqId.ok THEN Fail ELSE
    Ok([ timestamp       |-> timestamp.value,
         orderId         |-> orderId.value,
         side            |-> side.value,
         size            |-> size.value,
         instrument      |-> instrument.value,
         price           |-> price.value,
         transactionTime |-> transactionTime.value,
         sourceVenue     |-> sourceVenue.value,
         orderBookType   |-> orderBookType.value,
         participant     |-> participant.value,
         orderType       |-> orderType.value,
         rfqId           |-> rfqId.value ], rfqId.rest)

ZeroAddOrderIncrementalMessage ==
    [ timestamp       |-> [i \in 1 .. 8 |-> 0],
      orderId         |-> [i \in 1 .. 8 |-> 0],
      side            |-> [i \in 1 .. 1 |-> 0],
      size            |-> [i \in 1 .. 8 |-> 0],
      instrument      |-> [i \in 1 .. 8 |-> 0],
      price           |-> [i \in 1 .. 8 |-> 0],
      transactionTime |-> [i \in 1 .. 8 |-> 0],
      sourceVenue     |-> [i \in 1 .. 2 |-> 0],
      orderBookType   |-> [i \in 1 .. 1 |-> 0],
      participant     |-> [i \in 1 .. 11 |-> 0],
      orderType       |-> [i \in 1 .. 1 |-> 0],
      rfqId           |-> [i \in 1 .. 10 |-> 0] ]

(* Add Order Incremental Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderIncrementalMessage ==
    { ZeroAddOrderIncrementalMessage }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.size = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.orderBookType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.participant = one] : one \in Sample(11) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderIncrementalMessage EXCEPT !.rfqId = one] : one \in Sample(10) }

(***************************************************************************)
(* Order Modify Message: 77 bytes                                          *)
(***************************************************************************)

OrderModifyMessage ==
    [ timestamp        : Sample(8),
      orderId          : Sample(8),
      instrument       : Sample(8),
      side             : Sample(1),
      orderModifyFlags : Sample(1),
      orderBookType    : Sample(1),
      newQuantity      : Sample(8),
      newPrice         : Sample(8),
      reserved8        : Sample(8),
      sourceVenue      : Sample(2),
      previousPrice    : Sample(8),
      previousQuantity : Sample(8),
      transactionTime  : Sample(8) ]

EncodeOrderModifyMessage(message) ==
    message.timestamp
        \o message.orderId
        \o message.instrument
        \o message.side
        \o message.orderModifyFlags
        \o message.orderBookType
        \o message.newQuantity
        \o message.newPrice
        \o message.reserved8
        \o message.sourceVenue
        \o message.previousPrice
        \o message.previousQuantity
        \o message.transactionTime

DecodeOrderModifyMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrument == ReadBytes(orderId.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET side == ReadBytes(instrument.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderModifyFlags == ReadBytes(side.rest, 1) IN IF ~orderModifyFlags.ok THEN Fail ELSE
    LET orderBookType == ReadBytes(orderModifyFlags.rest, 1) IN IF ~orderBookType.ok THEN Fail ELSE
    LET newQuantity == ReadBytes(orderBookType.rest, 8) IN IF ~newQuantity.ok THEN Fail ELSE
    LET newPrice == ReadBytes(newQuantity.rest, 8) IN IF ~newPrice.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(newPrice.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(reserved8.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET previousPrice == ReadBytes(sourceVenue.rest, 8) IN IF ~previousPrice.ok THEN Fail ELSE
    LET previousQuantity == ReadBytes(previousPrice.rest, 8) IN IF ~previousQuantity.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(previousQuantity.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         orderId          |-> orderId.value,
         instrument       |-> instrument.value,
         side             |-> side.value,
         orderModifyFlags |-> orderModifyFlags.value,
         orderBookType    |-> orderBookType.value,
         newQuantity      |-> newQuantity.value,
         newPrice         |-> newPrice.value,
         reserved8        |-> reserved8.value,
         sourceVenue      |-> sourceVenue.value,
         previousPrice    |-> previousPrice.value,
         previousQuantity |-> previousQuantity.value,
         transactionTime  |-> transactionTime.value ], transactionTime.rest)

ZeroOrderModifyMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      instrument       |-> [i \in 1 .. 8 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0],
      orderModifyFlags |-> [i \in 1 .. 1 |-> 0],
      orderBookType    |-> [i \in 1 .. 1 |-> 0],
      newQuantity      |-> [i \in 1 .. 8 |-> 0],
      newPrice         |-> [i \in 1 .. 8 |-> 0],
      reserved8        |-> [i \in 1 .. 8 |-> 0],
      sourceVenue      |-> [i \in 1 .. 2 |-> 0],
      previousPrice    |-> [i \in 1 .. 8 |-> 0],
      previousQuantity |-> [i \in 1 .. 8 |-> 0],
      transactionTime  |-> [i \in 1 .. 8 |-> 0] ]

(* Order Modify Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifyMessage ==
    { ZeroOrderModifyMessage }
        \cup { [ZeroOrderModifyMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.orderModifyFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.orderBookType = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.newQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.newPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.previousPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.previousQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Delete Message: 52 bytes                                          *)
(***************************************************************************)

OrderDeleteMessage ==
    [ timestamp        : Sample(8),
      orderId          : Sample(8),
      instrument       : Sample(8),
      side             : Sample(1),
      orderBookType    : Sample(1),
      sourceVenue      : Sample(2),
      previousPrice    : Sample(8),
      previousQuantity : Sample(8),
      transactionTime  : Sample(8) ]

EncodeOrderDeleteMessage(message) ==
    message.timestamp
        \o message.orderId
        \o message.instrument
        \o message.side
        \o message.orderBookType
        \o message.sourceVenue
        \o message.previousPrice
        \o message.previousQuantity
        \o message.transactionTime

DecodeOrderDeleteMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderId == ReadBytes(timestamp.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET instrument == ReadBytes(orderId.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET side == ReadBytes(instrument.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderBookType == ReadBytes(side.rest, 1) IN IF ~orderBookType.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(orderBookType.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET previousPrice == ReadBytes(sourceVenue.rest, 8) IN IF ~previousPrice.ok THEN Fail ELSE
    LET previousQuantity == ReadBytes(previousPrice.rest, 8) IN IF ~previousQuantity.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(previousQuantity.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         orderId          |-> orderId.value,
         instrument       |-> instrument.value,
         side             |-> side.value,
         orderBookType    |-> orderBookType.value,
         sourceVenue      |-> sourceVenue.value,
         previousPrice    |-> previousPrice.value,
         previousQuantity |-> previousQuantity.value,
         transactionTime  |-> transactionTime.value ], transactionTime.rest)

ZeroOrderDeleteMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      orderId          |-> [i \in 1 .. 8 |-> 0],
      instrument       |-> [i \in 1 .. 8 |-> 0],
      side             |-> [i \in 1 .. 1 |-> 0],
      orderBookType    |-> [i \in 1 .. 1 |-> 0],
      sourceVenue      |-> [i \in 1 .. 2 |-> 0],
      previousPrice    |-> [i \in 1 .. 8 |-> 0],
      previousQuantity |-> [i \in 1 .. 8 |-> 0],
      transactionTime  |-> [i \in 1 .. 8 |-> 0] ]

(* Order Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderDeleteMessage ==
    { ZeroOrderDeleteMessage }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.orderBookType = one] : one \in Sample(1) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.previousPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.previousQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }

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
(* Statistics Message: 74 bytes                                            *)
(***************************************************************************)

StatisticsMessage ==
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
      turnoverOnBookOnly       : Sample(8) ]

EncodeStatisticsMessage(message) ==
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

DecodeStatisticsMessage(bytes) ==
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
         turnoverOnBookOnly       |-> turnoverOnBookOnly.value ], turnoverOnBookOnly.rest)

ZeroStatisticsMessage ==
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
      turnoverOnBookOnly       |-> [i \in 1 .. 8 |-> 0] ]

(* Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsMessage ==
    { ZeroStatisticsMessage }
        \cup { [ZeroStatisticsMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroStatisticsMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.volumeOnBookOnly = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.vwap = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.vwapOnBookOnly = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.numberOfTrades = one] : one \in Sample(4) }
        \cup { [ZeroStatisticsMessage EXCEPT !.numberOfTradesOnBookOnly = one] : one \in Sample(4) }
        \cup { [ZeroStatisticsMessage EXCEPT !.turnover = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.turnoverOnBookOnly = one] : one \in Sample(8) }

(***************************************************************************)
(* Statistics Update Message: 47 bytes                                     *)
(***************************************************************************)

StatisticsUpdateMessage ==
    [ timestamp                    : Sample(8),
      instrument                   : Sample(8),
      sourceVenue                  : Sample(2),
      statisticType                : Sample(2),
      statisticPrice               : Sample(8),
      statisticSize                : Sample(8),
      auctionType                  : Sample(1),
      imbalanceQuantity            : Sample(8),
      auctionInfo                  : Sample(1),
      openingClosingPriceIndicator : Sample(1) ]

EncodeStatisticsUpdateMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.sourceVenue
        \o message.statisticType
        \o message.statisticPrice
        \o message.statisticSize
        \o message.auctionType
        \o message.imbalanceQuantity
        \o message.auctionInfo
        \o message.openingClosingPriceIndicator

DecodeStatisticsUpdateMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(instrument.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET statisticType == ReadBytes(sourceVenue.rest, 2) IN IF ~statisticType.ok THEN Fail ELSE
    LET statisticPrice == ReadBytes(statisticType.rest, 8) IN IF ~statisticPrice.ok THEN Fail ELSE
    LET statisticSize == ReadBytes(statisticPrice.rest, 8) IN IF ~statisticSize.ok THEN Fail ELSE
    LET auctionType == ReadBytes(statisticSize.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET imbalanceQuantity == ReadBytes(auctionType.rest, 8) IN IF ~imbalanceQuantity.ok THEN Fail ELSE
    LET auctionInfo == ReadBytes(imbalanceQuantity.rest, 1) IN IF ~auctionInfo.ok THEN Fail ELSE
    LET openingClosingPriceIndicator == ReadBytes(auctionInfo.rest, 1) IN IF ~openingClosingPriceIndicator.ok THEN Fail ELSE
    Ok([ timestamp                    |-> timestamp.value,
         instrument                   |-> instrument.value,
         sourceVenue                  |-> sourceVenue.value,
         statisticType                |-> statisticType.value,
         statisticPrice               |-> statisticPrice.value,
         statisticSize                |-> statisticSize.value,
         auctionType                  |-> auctionType.value,
         imbalanceQuantity            |-> imbalanceQuantity.value,
         auctionInfo                  |-> auctionInfo.value,
         openingClosingPriceIndicator |-> openingClosingPriceIndicator.value ], openingClosingPriceIndicator.rest)

ZeroStatisticsUpdateMessage ==
    [ timestamp                    |-> [i \in 1 .. 8 |-> 0],
      instrument                   |-> [i \in 1 .. 8 |-> 0],
      sourceVenue                  |-> [i \in 1 .. 2 |-> 0],
      statisticType                |-> [i \in 1 .. 2 |-> 0],
      statisticPrice               |-> [i \in 1 .. 8 |-> 0],
      statisticSize                |-> [i \in 1 .. 8 |-> 0],
      auctionType                  |-> [i \in 1 .. 1 |-> 0],
      imbalanceQuantity            |-> [i \in 1 .. 8 |-> 0],
      auctionInfo                  |-> [i \in 1 .. 1 |-> 0],
      openingClosingPriceIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Statistics Update Message at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsUpdateMessage ==
    { ZeroStatisticsUpdateMessage }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.statisticType = one] : one \in Sample(2) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.statisticPrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.statisticSize = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.imbalanceQuantity = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.auctionInfo = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsUpdateMessage EXCEPT !.openingClosingPriceIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Summary Message: 91 bytes                                         *)
(***************************************************************************)

TradeSummaryMessage ==
    [ timestamp                   : Sample(8),
      instrument                  : Sample(8),
      sourceVenue                 : Sample(2),
      transactionTime             : Sample(8),
      farPrice                    : Sample(8),
      totalExecutedQuantity       : Sample(8),
      totalHiddenExecutedQuantity : Sample(8),
      deletedOrderQuantity        : Sample(8),
      tradeSummarySide            : Sample(1),
      bestBidSize                 : Sample(8),
      bestBidPrice                : Sample(8),
      bestOfferSize               : Sample(8),
      bestOfferPrice              : Sample(8) ]

EncodeTradeSummaryMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.sourceVenue
        \o message.transactionTime
        \o message.farPrice
        \o message.totalExecutedQuantity
        \o message.totalHiddenExecutedQuantity
        \o message.deletedOrderQuantity
        \o message.tradeSummarySide
        \o message.bestBidSize
        \o message.bestBidPrice
        \o message.bestOfferSize
        \o message.bestOfferPrice

DecodeTradeSummaryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(instrument.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET transactionTime == ReadBytes(sourceVenue.rest, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET farPrice == ReadBytes(transactionTime.rest, 8) IN IF ~farPrice.ok THEN Fail ELSE
    LET totalExecutedQuantity == ReadBytes(farPrice.rest, 8) IN IF ~totalExecutedQuantity.ok THEN Fail ELSE
    LET totalHiddenExecutedQuantity == ReadBytes(totalExecutedQuantity.rest, 8) IN IF ~totalHiddenExecutedQuantity.ok THEN Fail ELSE
    LET deletedOrderQuantity == ReadBytes(totalHiddenExecutedQuantity.rest, 8) IN IF ~deletedOrderQuantity.ok THEN Fail ELSE
    LET tradeSummarySide == ReadBytes(deletedOrderQuantity.rest, 1) IN IF ~tradeSummarySide.ok THEN Fail ELSE
    LET bestBidSize == ReadBytes(tradeSummarySide.rest, 8) IN IF ~bestBidSize.ok THEN Fail ELSE
    LET bestBidPrice == ReadBytes(bestBidSize.rest, 8) IN IF ~bestBidPrice.ok THEN Fail ELSE
    LET bestOfferSize == ReadBytes(bestBidPrice.rest, 8) IN IF ~bestOfferSize.ok THEN Fail ELSE
    LET bestOfferPrice == ReadBytes(bestOfferSize.rest, 8) IN IF ~bestOfferPrice.ok THEN Fail ELSE
    Ok([ timestamp                   |-> timestamp.value,
         instrument                  |-> instrument.value,
         sourceVenue                 |-> sourceVenue.value,
         transactionTime             |-> transactionTime.value,
         farPrice                    |-> farPrice.value,
         totalExecutedQuantity       |-> totalExecutedQuantity.value,
         totalHiddenExecutedQuantity |-> totalHiddenExecutedQuantity.value,
         deletedOrderQuantity        |-> deletedOrderQuantity.value,
         tradeSummarySide            |-> tradeSummarySide.value,
         bestBidSize                 |-> bestBidSize.value,
         bestBidPrice                |-> bestBidPrice.value,
         bestOfferSize               |-> bestOfferSize.value,
         bestOfferPrice              |-> bestOfferPrice.value ], bestOfferPrice.rest)

ZeroTradeSummaryMessage ==
    [ timestamp                   |-> [i \in 1 .. 8 |-> 0],
      instrument                  |-> [i \in 1 .. 8 |-> 0],
      sourceVenue                 |-> [i \in 1 .. 2 |-> 0],
      transactionTime             |-> [i \in 1 .. 8 |-> 0],
      farPrice                    |-> [i \in 1 .. 8 |-> 0],
      totalExecutedQuantity       |-> [i \in 1 .. 8 |-> 0],
      totalHiddenExecutedQuantity |-> [i \in 1 .. 8 |-> 0],
      deletedOrderQuantity        |-> [i \in 1 .. 8 |-> 0],
      tradeSummarySide            |-> [i \in 1 .. 1 |-> 0],
      bestBidSize                 |-> [i \in 1 .. 8 |-> 0],
      bestBidPrice                |-> [i \in 1 .. 8 |-> 0],
      bestOfferSize               |-> [i \in 1 .. 8 |-> 0],
      bestOfferPrice              |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeSummaryMessage ==
    { ZeroTradeSummaryMessage }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.farPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.totalExecutedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.totalHiddenExecutedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.deletedOrderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.tradeSummarySide = one] : one \in Sample(1) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.bestBidSize = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.bestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.bestOfferSize = one] : one \in Sample(8) }
        \cup { [ZeroTradeSummaryMessage EXCEPT !.bestOfferPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LoginRequestMessageCode == 1  \* 0x01
ReplayRequestMessageCode == 3  \* 0x03
LoginResponseMessageCode == 2  \* 0x02
ReplayResponseMessageCode == 4  \* 0x04
ReplayAndRecoveryCompleteMessageCode == 131  \* 0x83
SystemEventMessageCode == 83  \* 0x53
InstrumentDirectoryMessageCode == 112  \* 0x70
InstrumentStatusMessageCode == 72  \* 0x48
AddOrderIncrementalMessageCode == 70  \* 0x46
OrderModifyMessageCode == 85  \* 0x55
OrderDeleteMessageCode == 68  \* 0x44
OrderBookClearMessageCode == 121  \* 0x79
TradeMessageCode == 80  \* 0x50
StatisticsMessageCode == 119  \* 0x77
StatisticsUpdateMessageCode == 106  \* 0x6a
TradeSummaryMessageCode == 87  \* 0x57

Payload ==
    [ tag : {LoginRequestMessageCode}, body : LoginRequestMessage ]
        \cup [ tag : {ReplayRequestMessageCode}, body : ReplayRequestMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {ReplayResponseMessageCode}, body : ReplayResponseMessage ]
        \cup [ tag : {ReplayAndRecoveryCompleteMessageCode}, body : ReplayAndRecoveryCompleteMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {InstrumentDirectoryMessageCode}, body : InstrumentDirectoryMessage ]
        \cup [ tag : {InstrumentStatusMessageCode}, body : InstrumentStatusMessage ]
        \cup [ tag : {AddOrderIncrementalMessageCode}, body : AddOrderIncrementalMessage ]
        \cup [ tag : {OrderModifyMessageCode}, body : OrderModifyMessage ]
        \cup [ tag : {OrderDeleteMessageCode}, body : OrderDeleteMessage ]
        \cup [ tag : {OrderBookClearMessageCode}, body : OrderBookClearMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {StatisticsMessageCode}, body : StatisticsMessage ]
        \cup [ tag : {StatisticsUpdateMessageCode}, body : StatisticsUpdateMessage ]
        \cup [ tag : {TradeSummaryMessageCode}, body : TradeSummaryMessage ]

EncodePayload(message) ==
    CASE message.tag = LoginRequestMessageCode -> EncodeLoginRequestMessage(message.body)
      [] message.tag = ReplayRequestMessageCode -> EncodeReplayRequestMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = ReplayResponseMessageCode -> EncodeReplayResponseMessage(message.body)
      [] message.tag = ReplayAndRecoveryCompleteMessageCode -> EncodeReplayAndRecoveryCompleteMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = InstrumentDirectoryMessageCode -> EncodeInstrumentDirectoryMessage(message.body)
      [] message.tag = InstrumentStatusMessageCode -> EncodeInstrumentStatusMessage(message.body)
      [] message.tag = AddOrderIncrementalMessageCode -> EncodeAddOrderIncrementalMessage(message.body)
      [] message.tag = OrderModifyMessageCode -> EncodeOrderModifyMessage(message.body)
      [] message.tag = OrderDeleteMessageCode -> EncodeOrderDeleteMessage(message.body)
      [] message.tag = OrderBookClearMessageCode -> EncodeOrderBookClearMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = StatisticsMessageCode -> EncodeStatisticsMessage(message.body)
      [] message.tag = StatisticsUpdateMessageCode -> EncodeStatisticsUpdateMessage(message.body)
      [] message.tag = TradeSummaryMessageCode -> EncodeTradeSummaryMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LoginRequestMessageCode -> DecodeLoginRequestMessage(bytes)
              [] tag = ReplayRequestMessageCode -> DecodeReplayRequestMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = ReplayResponseMessageCode -> DecodeReplayResponseMessage(bytes)
              [] tag = ReplayAndRecoveryCompleteMessageCode -> DecodeReplayAndRecoveryCompleteMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = InstrumentDirectoryMessageCode -> DecodeInstrumentDirectoryMessage(bytes)
              [] tag = InstrumentStatusMessageCode -> DecodeInstrumentStatusMessage(bytes)
              [] tag = AddOrderIncrementalMessageCode -> DecodeAddOrderIncrementalMessage(bytes)
              [] tag = OrderModifyMessageCode -> DecodeOrderModifyMessage(bytes)
              [] tag = OrderDeleteMessageCode -> DecodeOrderDeleteMessage(bytes)
              [] tag = OrderBookClearMessageCode -> DecodeOrderBookClearMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = StatisticsMessageCode -> DecodeStatisticsMessage(bytes)
              [] tag = StatisticsUpdateMessageCode -> DecodeStatisticsUpdateMessage(bytes)
              [] tag = TradeSummaryMessageCode -> DecodeTradeSummaryMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> LoginRequestMessageCode, body |-> ZeroLoginRequestMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> LoginRequestMessageCode, body |-> one] : one \in CheckedLoginRequestMessage }
        \cup { [tag |-> ReplayRequestMessageCode, body |-> one] : one \in CheckedReplayRequestMessage }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> ReplayResponseMessageCode, body |-> one] : one \in CheckedReplayResponseMessage }
        \cup { [tag |-> ReplayAndRecoveryCompleteMessageCode, body |-> one] : one \in CheckedReplayAndRecoveryCompleteMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> InstrumentDirectoryMessageCode, body |-> one] : one \in CheckedInstrumentDirectoryMessage }
        \cup { [tag |-> InstrumentStatusMessageCode, body |-> one] : one \in CheckedInstrumentStatusMessage }
        \cup { [tag |-> AddOrderIncrementalMessageCode, body |-> one] : one \in CheckedAddOrderIncrementalMessage }
        \cup { [tag |-> OrderModifyMessageCode, body |-> one] : one \in CheckedOrderModifyMessage }
        \cup { [tag |-> OrderDeleteMessageCode, body |-> one] : one \in CheckedOrderDeleteMessage }
        \cup { [tag |-> OrderBookClearMessageCode, body |-> one] : one \in CheckedOrderBookClearMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> StatisticsMessageCode, body |-> one] : one \in CheckedStatisticsMessage }
        \cup { [tag |-> StatisticsUpdateMessageCode, body |-> one] : one \in CheckedStatisticsUpdateMessage }
        \cup { [tag |-> TradeSummaryMessageCode, body |-> one] : one \in CheckedTradeSummaryMessage }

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
      [ZeroMessage EXCEPT !.payload = [tag |-> ReplayRequestMessageCode, body |-> ZeroReplayRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReplayResponseMessageCode, body |-> ZeroReplayResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReplayAndRecoveryCompleteMessageCode, body |-> ZeroReplayAndRecoveryCompleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDirectoryMessageCode, body |-> ZeroInstrumentDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentStatusMessageCode, body |-> ZeroInstrumentStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderIncrementalMessageCode, body |-> ZeroAddOrderIncrementalMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderModifyMessageCode, body |-> ZeroOrderModifyMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderDeleteMessageCode, body |-> ZeroOrderDeleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderBookClearMessageCode, body |-> ZeroOrderBookClearMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StatisticsMessageCode, body |-> ZeroStatisticsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StatisticsUpdateMessageCode, body |-> ZeroStatisticsUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeSummaryMessageCode, body |-> ZeroTradeSummaryMessage]] }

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

(* Every Replay Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplayRequestMessage ==
    \A message \in CheckedReplayRequestMessage :
        LET read == DecodeReplayRequestMessage(EncodeReplayRequestMessage(message))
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

(* Every Replay Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplayResponseMessage ==
    \A message \in CheckedReplayResponseMessage :
        LET read == DecodeReplayResponseMessage(EncodeReplayResponseMessage(message))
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

(* Every Instrument Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDirectoryMessage ==
    \A message \in CheckedInstrumentDirectoryMessage :
        LET read == DecodeInstrumentDirectoryMessage(EncodeInstrumentDirectoryMessage(message))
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

(* Every Add Order Incremental Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderIncrementalMessage ==
    \A message \in CheckedAddOrderIncrementalMessage :
        LET read == DecodeAddOrderIncrementalMessage(EncodeAddOrderIncrementalMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modify Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModifyMessage ==
    \A message \in CheckedOrderModifyMessage :
        LET read == DecodeOrderModifyMessage(EncodeOrderModifyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderDeleteMessage ==
    \A message \in CheckedOrderDeleteMessage :
        LET read == DecodeOrderDeleteMessage(EncodeOrderDeleteMessage(message))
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

(* Every Statistics Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsMessage ==
    \A message \in CheckedStatisticsMessage :
        LET read == DecodeStatisticsMessage(EncodeStatisticsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistics Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsUpdateMessage ==
    \A message \in CheckedStatisticsUpdateMessage :
        LET read == DecodeStatisticsUpdateMessage(EncodeStatisticsUpdateMessage(message))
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

(* Replay Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplayRequestMessage ==
    << [ value |-> [ firstMessage |-> Placed(1, 4),
                     count        |-> Placed(5, 4),
                     requestId    |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Replay Request Message writes every byte where the model places it, and reads it from there *)
LayoutReplayRequestMessage ==
    \A at \in DOMAIN LaidReplayRequestMessage :
        LET laid == LaidReplayRequestMessage[at]
            read == DecodeReplayRequestMessage(laid.sent)
        IN  /\ EncodeReplayRequestMessage(laid.value) = laid.sent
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

(* Replay Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplayResponseMessage ==
    << [ value |-> [ firstMessage |-> Placed(1, 4),
                     count        |-> Placed(5, 4),
                     replayStatus |-> Placed(9, 1),
                     requestId    |-> Placed(10, 4) ],
         sent  |-> Placed(1, 13) ] >>

(* Replay Response Message writes every byte where the model places it, and reads it from there *)
LayoutReplayResponseMessage ==
    \A at \in DOMAIN LaidReplayResponseMessage :
        LET laid == LaidReplayResponseMessage[at]
            read == DecodeReplayResponseMessage(laid.sent)
        IN  /\ EncodeReplayResponseMessage(laid.value) = laid.sent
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

(* Instrument Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDirectoryMessage ==
    << [ value |-> [ timestamp                       |-> Placed(1, 8),
                     instrument                      |-> Placed(9, 8),
                     isin                            |-> Placed(17, 12),
                     allowedBookTypes                |-> Placed(29, 1),
                     sourceVenue                     |-> Placed(30, 2),
                     venueInstrumentId               |-> Placed(32, 11),
                     tickId                          |-> Placed(43, 2),
                     reserved8                       |-> Placed(45, 8),
                     dynamicCircuitBreakerTolerances |-> Placed(53, 8),
                     staticCircuitBreakerTolerances  |-> Placed(61, 8),
                     segment                         |-> Placed(69, 6),
                     reserved12                      |-> Placed(75, 12),
                     securityExchange                |-> Placed(87, 11),
                     currency                        |-> Placed(98, 3),
                     partitionId                     |-> Placed(101, 1),
                     reserved4                       |-> Placed(102, 4),
                     averageDailyTurnoverAdt         |-> Placed(106, 8),
                     secondReserved8                 |-> Placed(114, 8),
                     reserved1                       |-> Placed(122, 1),
                     thirdReserved8                  |-> Placed(123, 8),
                     fourthReserved8                 |-> Placed(131, 8) ],
         sent  |-> Placed(1, 138) ] >>

(* Instrument Directory Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDirectoryMessage ==
    \A at \in DOMAIN LaidInstrumentDirectoryMessage :
        LET laid == LaidInstrumentDirectoryMessage[at]
            read == DecodeInstrumentDirectoryMessage(laid.sent)
        IN  /\ EncodeInstrumentDirectoryMessage(laid.value) = laid.sent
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

(* Add Order Incremental Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderIncrementalMessage ==
    << [ value |-> [ timestamp       |-> Placed(1, 8),
                     orderId         |-> Placed(9, 8),
                     side            |-> Placed(17, 1),
                     size            |-> Placed(18, 8),
                     instrument      |-> Placed(26, 8),
                     price           |-> Placed(34, 8),
                     transactionTime |-> Placed(42, 8),
                     sourceVenue     |-> Placed(50, 2),
                     orderBookType   |-> Placed(52, 1),
                     participant     |-> Placed(53, 11),
                     orderType       |-> Placed(64, 1),
                     rfqId           |-> Placed(65, 10) ],
         sent  |-> Placed(1, 74) ] >>

(* Add Order Incremental Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderIncrementalMessage ==
    \A at \in DOMAIN LaidAddOrderIncrementalMessage :
        LET laid == LaidAddOrderIncrementalMessage[at]
            read == DecodeAddOrderIncrementalMessage(laid.sent)
        IN  /\ EncodeAddOrderIncrementalMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modify Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifyMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     orderId          |-> Placed(9, 8),
                     instrument       |-> Placed(17, 8),
                     side             |-> Placed(25, 1),
                     orderModifyFlags |-> Placed(26, 1),
                     orderBookType    |-> Placed(27, 1),
                     newQuantity      |-> Placed(28, 8),
                     newPrice         |-> Placed(36, 8),
                     reserved8        |-> Placed(44, 8),
                     sourceVenue      |-> Placed(52, 2),
                     previousPrice    |-> Placed(54, 8),
                     previousQuantity |-> Placed(62, 8),
                     transactionTime  |-> Placed(70, 8) ],
         sent  |-> Placed(1, 77) ] >>

(* Order Modify Message writes every byte where the model places it, and reads it from there *)
LayoutOrderModifyMessage ==
    \A at \in DOMAIN LaidOrderModifyMessage :
        LET laid == LaidOrderModifyMessage[at]
            read == DecodeOrderModifyMessage(laid.sent)
        IN  /\ EncodeOrderModifyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderDeleteMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     orderId          |-> Placed(9, 8),
                     instrument       |-> Placed(17, 8),
                     side             |-> Placed(25, 1),
                     orderBookType    |-> Placed(26, 1),
                     sourceVenue      |-> Placed(27, 2),
                     previousPrice    |-> Placed(29, 8),
                     previousQuantity |-> Placed(37, 8),
                     transactionTime  |-> Placed(45, 8) ],
         sent  |-> Placed(1, 52) ] >>

(* Order Delete Message writes every byte where the model places it, and reads it from there *)
LayoutOrderDeleteMessage ==
    \A at \in DOMAIN LaidOrderDeleteMessage :
        LET laid == LaidOrderDeleteMessage[at]
            read == DecodeOrderDeleteMessage(laid.sent)
        IN  /\ EncodeOrderDeleteMessage(laid.value) = laid.sent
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

(* Statistics Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStatisticsMessage ==
    << [ value |-> [ timestamp                |-> Placed(1, 8),
                     instrument               |-> Placed(9, 8),
                     sourceVenue              |-> Placed(17, 2),
                     volume                   |-> Placed(19, 8),
                     volumeOnBookOnly         |-> Placed(27, 8),
                     vwap                     |-> Placed(35, 8),
                     vwapOnBookOnly           |-> Placed(43, 8),
                     numberOfTrades           |-> Placed(51, 4),
                     numberOfTradesOnBookOnly |-> Placed(55, 4),
                     turnover                 |-> Placed(59, 8),
                     turnoverOnBookOnly       |-> Placed(67, 8) ],
         sent  |-> Placed(1, 74) ] >>

(* Statistics Message writes every byte where the model places it, and reads it from there *)
LayoutStatisticsMessage ==
    \A at \in DOMAIN LaidStatisticsMessage :
        LET laid == LaidStatisticsMessage[at]
            read == DecodeStatisticsMessage(laid.sent)
        IN  /\ EncodeStatisticsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Statistics Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStatisticsUpdateMessage ==
    << [ value |-> [ timestamp                    |-> Placed(1, 8),
                     instrument                   |-> Placed(9, 8),
                     sourceVenue                  |-> Placed(17, 2),
                     statisticType                |-> Placed(19, 2),
                     statisticPrice               |-> Placed(21, 8),
                     statisticSize                |-> Placed(29, 8),
                     auctionType                  |-> Placed(37, 1),
                     imbalanceQuantity            |-> Placed(38, 8),
                     auctionInfo                  |-> Placed(46, 1),
                     openingClosingPriceIndicator |-> Placed(47, 1) ],
         sent  |-> Placed(1, 47) ] >>

(* Statistics Update Message writes every byte where the model places it, and reads it from there *)
LayoutStatisticsUpdateMessage ==
    \A at \in DOMAIN LaidStatisticsUpdateMessage :
        LET laid == LaidStatisticsUpdateMessage[at]
            read == DecodeStatisticsUpdateMessage(laid.sent)
        IN  /\ EncodeStatisticsUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeSummaryMessage ==
    << [ value |-> [ timestamp                   |-> Placed(1, 8),
                     instrument                  |-> Placed(9, 8),
                     sourceVenue                 |-> Placed(17, 2),
                     transactionTime             |-> Placed(19, 8),
                     farPrice                    |-> Placed(27, 8),
                     totalExecutedQuantity       |-> Placed(35, 8),
                     totalHiddenExecutedQuantity |-> Placed(43, 8),
                     deletedOrderQuantity        |-> Placed(51, 8),
                     tradeSummarySide            |-> Placed(59, 1),
                     bestBidSize                 |-> Placed(60, 8),
                     bestBidPrice                |-> Placed(68, 8),
                     bestOfferSize               |-> Placed(76, 8),
                     bestOfferPrice              |-> Placed(84, 8) ],
         sent  |-> Placed(1, 91) ] >>

(* Trade Summary Message writes every byte where the model places it, and reads it from there *)
LayoutTradeSummaryMessage ==
    \A at \in DOMAIN LaidTradeSummaryMessage :
        LET laid == LaidTradeSummaryMessage[at]
            read == DecodeTradeSummaryMessage(laid.sent)
        IN  /\ EncodeTradeSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> LoginRequestMessageCode, body |-> LaidLoginRequestMessage[1].value] ],
         sent  |-> <<11, 0, 1>> \o LaidLoginRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReplayRequestMessageCode, body |-> LaidReplayRequestMessage[1].value] ],
         sent  |-> <<15, 0, 3>> \o LaidReplayRequestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value] ],
         sent  |-> <<4, 0, 2>> \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReplayResponseMessageCode, body |-> LaidReplayResponseMessage[1].value] ],
         sent  |-> <<16, 0, 4>> \o LaidReplayResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReplayAndRecoveryCompleteMessageCode, body |-> LaidReplayAndRecoveryCompleteMessage[1].value] ],
         sent  |-> <<8, 0, 131>> \o LaidReplayAndRecoveryCompleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<14, 0, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentDirectoryMessageCode, body |-> LaidInstrumentDirectoryMessage[1].value] ],
         sent  |-> <<141, 0, 112>> \o LaidInstrumentDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentStatusMessageCode, body |-> LaidInstrumentStatusMessage[1].value] ],
         sent  |-> <<30, 0, 72>> \o LaidInstrumentStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderIncrementalMessageCode, body |-> LaidAddOrderIncrementalMessage[1].value] ],
         sent  |-> <<77, 0, 70>> \o LaidAddOrderIncrementalMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderModifyMessageCode, body |-> LaidOrderModifyMessage[1].value] ],
         sent  |-> <<80, 0, 85>> \o LaidOrderModifyMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderDeleteMessageCode, body |-> LaidOrderDeleteMessage[1].value] ],
         sent  |-> <<55, 0, 68>> \o LaidOrderDeleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderBookClearMessageCode, body |-> LaidOrderBookClearMessage[1].value] ],
         sent  |-> <<22, 0, 121>> \o LaidOrderBookClearMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<66, 0, 80>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StatisticsMessageCode, body |-> LaidStatisticsMessage[1].value] ],
         sent  |-> <<77, 0, 119>> \o LaidStatisticsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StatisticsUpdateMessageCode, body |-> LaidStatisticsUpdateMessage[1].value] ],
         sent  |-> <<50, 0, 106>> \o LaidStatisticsUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeSummaryMessageCode, body |-> LaidTradeSummaryMessage[1].value] ],
         sent  |-> <<94, 0, 87>> \o LaidTradeSummaryMessage[1].sent ] >>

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
         sent  |-> <<34, 0, 2>> \o Placed(4, 5) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

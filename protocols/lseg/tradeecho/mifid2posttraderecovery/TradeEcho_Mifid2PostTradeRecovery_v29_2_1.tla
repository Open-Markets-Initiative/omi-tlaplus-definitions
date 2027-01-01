------------- MODULE TradeEcho_Mifid2PostTradeRecovery_v29_2_1 -------------
(***************************************************************************)
(* London Stock Exchange MiFID II Post Trade Recovery v29.2.1              *)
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
      priceBandTolerances             : Sample(8),
      dynamicCircuitBreakerTolerances : Sample(8),
      staticCircuitBreakerTolerances  : Sample(8),
      segment                         : Sample(6),
      reserved12                      : Sample(12),
      securityExchange                : Sample(11),
      currency                        : Sample(3),
      reserved1                       : Sample(1),
      reserved4                       : Sample(4),
      averageDailyTurnoverAdt         : Sample(8),
      reserved8                       : Sample(8),
      secondReserved1                 : Sample(1),
      secondReserved8                 : Sample(8),
      thirdReserved8                  : Sample(8) ]

EncodeInstrumentDirectoryMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.isin
        \o message.allowedBookTypes
        \o message.sourceVenue
        \o message.venueInstrumentId
        \o message.tickId
        \o message.priceBandTolerances
        \o message.dynamicCircuitBreakerTolerances
        \o message.staticCircuitBreakerTolerances
        \o message.segment
        \o message.reserved12
        \o message.securityExchange
        \o message.currency
        \o message.reserved1
        \o message.reserved4
        \o message.averageDailyTurnoverAdt
        \o message.reserved8
        \o message.secondReserved1
        \o message.secondReserved8
        \o message.thirdReserved8

DecodeInstrumentDirectoryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET isin == ReadBytes(instrument.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET allowedBookTypes == ReadBytes(isin.rest, 1) IN IF ~allowedBookTypes.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(allowedBookTypes.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET venueInstrumentId == ReadBytes(sourceVenue.rest, 11) IN IF ~venueInstrumentId.ok THEN Fail ELSE
    LET tickId == ReadBytes(venueInstrumentId.rest, 2) IN IF ~tickId.ok THEN Fail ELSE
    LET priceBandTolerances == ReadBytes(tickId.rest, 8) IN IF ~priceBandTolerances.ok THEN Fail ELSE
    LET dynamicCircuitBreakerTolerances == ReadBytes(priceBandTolerances.rest, 8) IN IF ~dynamicCircuitBreakerTolerances.ok THEN Fail ELSE
    LET staticCircuitBreakerTolerances == ReadBytes(dynamicCircuitBreakerTolerances.rest, 8) IN IF ~staticCircuitBreakerTolerances.ok THEN Fail ELSE
    LET segment == ReadBytes(staticCircuitBreakerTolerances.rest, 6) IN IF ~segment.ok THEN Fail ELSE
    LET reserved12 == ReadBytes(segment.rest, 12) IN IF ~reserved12.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(reserved12.rest, 11) IN IF ~securityExchange.ok THEN Fail ELSE
    LET currency == ReadBytes(securityExchange.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(currency.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(reserved1.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET averageDailyTurnoverAdt == ReadBytes(reserved4.rest, 8) IN IF ~averageDailyTurnoverAdt.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(averageDailyTurnoverAdt.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET secondReserved1 == ReadBytes(reserved8.rest, 1) IN IF ~secondReserved1.ok THEN Fail ELSE
    LET secondReserved8 == ReadBytes(secondReserved1.rest, 8) IN IF ~secondReserved8.ok THEN Fail ELSE
    LET thirdReserved8 == ReadBytes(secondReserved8.rest, 8) IN IF ~thirdReserved8.ok THEN Fail ELSE
    Ok([ timestamp                       |-> timestamp.value,
         instrument                      |-> instrument.value,
         isin                            |-> isin.value,
         allowedBookTypes                |-> allowedBookTypes.value,
         sourceVenue                     |-> sourceVenue.value,
         venueInstrumentId               |-> venueInstrumentId.value,
         tickId                          |-> tickId.value,
         priceBandTolerances             |-> priceBandTolerances.value,
         dynamicCircuitBreakerTolerances |-> dynamicCircuitBreakerTolerances.value,
         staticCircuitBreakerTolerances  |-> staticCircuitBreakerTolerances.value,
         segment                         |-> segment.value,
         reserved12                      |-> reserved12.value,
         securityExchange                |-> securityExchange.value,
         currency                        |-> currency.value,
         reserved1                       |-> reserved1.value,
         reserved4                       |-> reserved4.value,
         averageDailyTurnoverAdt         |-> averageDailyTurnoverAdt.value,
         reserved8                       |-> reserved8.value,
         secondReserved1                 |-> secondReserved1.value,
         secondReserved8                 |-> secondReserved8.value,
         thirdReserved8                  |-> thirdReserved8.value ], thirdReserved8.rest)

ZeroInstrumentDirectoryMessage ==
    [ timestamp                       |-> [i \in 1 .. 8 |-> 0],
      instrument                      |-> [i \in 1 .. 8 |-> 0],
      isin                            |-> [i \in 1 .. 12 |-> 0],
      allowedBookTypes                |-> [i \in 1 .. 1 |-> 0],
      sourceVenue                     |-> [i \in 1 .. 2 |-> 0],
      venueInstrumentId               |-> [i \in 1 .. 11 |-> 0],
      tickId                          |-> [i \in 1 .. 2 |-> 0],
      priceBandTolerances             |-> [i \in 1 .. 8 |-> 0],
      dynamicCircuitBreakerTolerances |-> [i \in 1 .. 8 |-> 0],
      staticCircuitBreakerTolerances  |-> [i \in 1 .. 8 |-> 0],
      segment                         |-> [i \in 1 .. 6 |-> 0],
      reserved12                      |-> [i \in 1 .. 12 |-> 0],
      securityExchange                |-> [i \in 1 .. 11 |-> 0],
      currency                        |-> [i \in 1 .. 3 |-> 0],
      reserved1                       |-> [i \in 1 .. 1 |-> 0],
      reserved4                       |-> [i \in 1 .. 4 |-> 0],
      averageDailyTurnoverAdt         |-> [i \in 1 .. 8 |-> 0],
      reserved8                       |-> [i \in 1 .. 8 |-> 0],
      secondReserved1                 |-> [i \in 1 .. 1 |-> 0],
      secondReserved8                 |-> [i \in 1 .. 8 |-> 0],
      thirdReserved8                  |-> [i \in 1 .. 8 |-> 0] ]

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
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.priceBandTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.dynamicCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.staticCircuitBreakerTolerances = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.segment = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved12 = one] : one \in Sample(12) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.securityExchange = one] : one \in Sample(11) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.averageDailyTurnoverAdt = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.secondReserved1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.secondReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.thirdReserved8 = one] : one \in Sample(8) }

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
      tradeHighOffBook         : Sample(8),
      tradeLowOffBook          : Sample(8),
      reserved8                : Sample(8),
      secondReserved8          : Sample(8),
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
        \o message.tradeHighOffBook
        \o message.tradeLowOffBook
        \o message.reserved8
        \o message.secondReserved8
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
    LET tradeHighOffBook == ReadBytes(bestClosingAskSize.rest, 8) IN IF ~tradeHighOffBook.ok THEN Fail ELSE
    LET tradeLowOffBook == ReadBytes(tradeHighOffBook.rest, 8) IN IF ~tradeLowOffBook.ok THEN Fail ELSE
    LET reserved8 == ReadBytes(tradeLowOffBook.rest, 8) IN IF ~reserved8.ok THEN Fail ELSE
    LET secondReserved8 == ReadBytes(reserved8.rest, 8) IN IF ~secondReserved8.ok THEN Fail ELSE
    LET auctionType == ReadBytes(secondReserved8.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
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
         tradeHighOffBook         |-> tradeHighOffBook.value,
         tradeLowOffBook          |-> tradeLowOffBook.value,
         reserved8                |-> reserved8.value,
         secondReserved8          |-> secondReserved8.value,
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
      tradeHighOffBook         |-> [i \in 1 .. 8 |-> 0],
      tradeLowOffBook          |-> [i \in 1 .. 8 |-> 0],
      reserved8                |-> [i \in 1 .. 8 |-> 0],
      secondReserved8          |-> [i \in 1 .. 8 |-> 0],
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
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.tradeHighOffBook = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.tradeLowOffBook = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.reserved8 = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.secondReserved8 = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.lastTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.lastTradeQuantity = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.lastTradeTime = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.staticReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsSnapshotMessage EXCEPT !.dynamicReferencePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Mifid Ii Trade Report Message: 609 bytes                                *)
(***************************************************************************)

MifidIiTradeReportMessage ==
    [ timestamp                              : Sample(8),
      instrument                             : Sample(8),
      transactionIdentificationCode          : Sample(52),
      totalNumberOfTransactions              : Sample(4),
      assetClass                             : Sample(4),
      instrumentType                         : Sample(4),
      sourceVenue                            : Sample(2),
      price                                  : Sample(20),
      quantity                               : Sample(20),
      tradingDateAndTime                     : Sample(27),
      instrumentIdentificationCodeType       : Sample(4),
      instrumentIdentificationCode           : Sample(12),
      priceNotation                          : Sample(4),
      priceMajorCurrencyPriceCurrency        : Sample(3),
      notionalAmount                         : Sample(20),
      notionalCurrency                       : Sample(3),
      venueOfExecution                       : Sample(4),
      publicationDateAndTime                 : Sample(27),
      benchmarkTransactionFlag               : Sample(4),
      underlyingAssetType                    : Sample(4),
      nonPriceFormingTransactionsFlag        : Sample(4),
      nonPriceContributionToDiscovery        : Sample(4),
      specialDividendFlag                    : Sample(4),
      ptDeferralReasonFlag                   : Sample(4),
      referencePriceTransactionFlag          : Sample(4),
      ntLiquidityFlag                        : Sample(4),
      ntPriceConditionsFlag                  : Sample(4),
      algoTransactionFlag                    : Sample(4),
      ptIlliquidFlag                         : Sample(4),
      deliveryType                           : Sample(4),
      cancellationFlag                       : Sample(4),
      amendmentFlag                          : Sample(4),
      notionalSchedule                       : Sample(4),
      exchangeForPhysicalsFlag               : Sample(4),
      limitedDetailsFlag                     : Sample(4),
      ldFullDetailsFlag                      : Sample(4),
      dailyAggregatedTransactionFlag         : Sample(4),
      daFullDetailsFlag                      : Sample(4),
      volumeOmissionFlag                     : Sample(4),
      voFullDetailsFlag                      : Sample(4),
      fourWeeksAggregationFlag               : Sample(4),
      faFullDetailsFlag                      : Sample(4),
      tradeReportId                          : Sample(12),
      reserved1                              : Sample(1),
      venueType                              : Sample(1),
      venueBookDefinitionId                  : Sample(1),
      notationOfTheQuantityInMeasurementUnit : Sample(25),
      quantityInMeasurementUnit              : Sample(20),
      transactionToBeCleared                 : Sample(1),
      emissionAllowanceType                  : Sample(4),
      venueOfPublication                     : Sample(4),
      marketMechanism                        : Sample(1),
      tradingMode                            : Sample(1),
      transactionCategory                    : Sample(1),
      negotiationIndicator                   : Sample(1),
      agencyCrossIndicator                   : Sample(1),
      modificationIndicator                  : Sample(1),
      referencePriceIndicator                : Sample(1),
      specialDividendIndicator               : Sample(1),
      offBookAutomatedIndicator              : Sample(1),
      priceFormationIndicator                : Sample(1),
      algorithmicIndicator                   : Sample(1),
      postTradeDeferralReason                : Sample(1),
      deferralEnrichmentType                 : Sample(1),
      duplicativeIndicator                   : Sample(1),
      thirdCountryTradingVenueOfExecution    : Sample(4),
      portfolioTransactionFlag               : Sample(4),
      contingentTransactionFlag              : Sample(4),
      missingPricePriceConditions            : Sample(4),
      marketClosingPriceFlag                 : Sample(4),
      ntLargeInScaleFlag                     : Sample(4),
      ntPreTradeTransparencyFlag             : Sample(4),
      effectiveDateOfTheContract             : Sample(10),
      maturityDateOfTheContract              : Sample(10),
      spread                                 : Sample(20),
      upfrontPayment                         : Sample(20),
      leiOfClearingHouse                     : Sample(20),
      matchedPrincipalTradeFlag              : Sample(4),
      esmaStandardDeferralFlags              : Sample(4),
      negotiationTradeFlag                   : Sample(4),
      esmaSupplementaryDeferralFlags         : Sample(4),
      tradingSystem                          : Sample(4),
      apaReceivedDateAndTime                 : Sample(27),
      underlyingReferenceRate                : Sample(25),
      termOfUnderlyingReferenceRate          : Sample(7),
      contractualTerm                        : Sample(4),
      effectiveDateOffset                    : Sample(4),
      standardBusinessTerms                  : Sample(5),
      rollConvention                         : Sample(4) ]

EncodeMifidIiTradeReportMessage(message) ==
    message.timestamp
        \o message.instrument
        \o message.transactionIdentificationCode
        \o message.totalNumberOfTransactions
        \o message.assetClass
        \o message.instrumentType
        \o message.sourceVenue
        \o message.price
        \o message.quantity
        \o message.tradingDateAndTime
        \o message.instrumentIdentificationCodeType
        \o message.instrumentIdentificationCode
        \o message.priceNotation
        \o message.priceMajorCurrencyPriceCurrency
        \o message.notionalAmount
        \o message.notionalCurrency
        \o message.venueOfExecution
        \o message.publicationDateAndTime
        \o message.benchmarkTransactionFlag
        \o message.underlyingAssetType
        \o message.nonPriceFormingTransactionsFlag
        \o message.nonPriceContributionToDiscovery
        \o message.specialDividendFlag
        \o message.ptDeferralReasonFlag
        \o message.referencePriceTransactionFlag
        \o message.ntLiquidityFlag
        \o message.ntPriceConditionsFlag
        \o message.algoTransactionFlag
        \o message.ptIlliquidFlag
        \o message.deliveryType
        \o message.cancellationFlag
        \o message.amendmentFlag
        \o message.notionalSchedule
        \o message.exchangeForPhysicalsFlag
        \o message.limitedDetailsFlag
        \o message.ldFullDetailsFlag
        \o message.dailyAggregatedTransactionFlag
        \o message.daFullDetailsFlag
        \o message.volumeOmissionFlag
        \o message.voFullDetailsFlag
        \o message.fourWeeksAggregationFlag
        \o message.faFullDetailsFlag
        \o message.tradeReportId
        \o message.reserved1
        \o message.venueType
        \o message.venueBookDefinitionId
        \o message.notationOfTheQuantityInMeasurementUnit
        \o message.quantityInMeasurementUnit
        \o message.transactionToBeCleared
        \o message.emissionAllowanceType
        \o message.venueOfPublication
        \o message.marketMechanism
        \o message.tradingMode
        \o message.transactionCategory
        \o message.negotiationIndicator
        \o message.agencyCrossIndicator
        \o message.modificationIndicator
        \o message.referencePriceIndicator
        \o message.specialDividendIndicator
        \o message.offBookAutomatedIndicator
        \o message.priceFormationIndicator
        \o message.algorithmicIndicator
        \o message.postTradeDeferralReason
        \o message.deferralEnrichmentType
        \o message.duplicativeIndicator
        \o message.thirdCountryTradingVenueOfExecution
        \o message.portfolioTransactionFlag
        \o message.contingentTransactionFlag
        \o message.missingPricePriceConditions
        \o message.marketClosingPriceFlag
        \o message.ntLargeInScaleFlag
        \o message.ntPreTradeTransparencyFlag
        \o message.effectiveDateOfTheContract
        \o message.maturityDateOfTheContract
        \o message.spread
        \o message.upfrontPayment
        \o message.leiOfClearingHouse
        \o message.matchedPrincipalTradeFlag
        \o message.esmaStandardDeferralFlags
        \o message.negotiationTradeFlag
        \o message.esmaSupplementaryDeferralFlags
        \o message.tradingSystem
        \o message.apaReceivedDateAndTime
        \o message.underlyingReferenceRate
        \o message.termOfUnderlyingReferenceRate
        \o message.contractualTerm
        \o message.effectiveDateOffset
        \o message.standardBusinessTerms
        \o message.rollConvention

DecodeMifidIiTradeReportMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrument == ReadBytes(timestamp.rest, 8) IN IF ~instrument.ok THEN Fail ELSE
    LET transactionIdentificationCode == ReadBytes(instrument.rest, 52) IN IF ~transactionIdentificationCode.ok THEN Fail ELSE
    LET totalNumberOfTransactions == ReadBytes(transactionIdentificationCode.rest, 4) IN IF ~totalNumberOfTransactions.ok THEN Fail ELSE
    LET assetClass == ReadBytes(totalNumberOfTransactions.rest, 4) IN IF ~assetClass.ok THEN Fail ELSE
    LET instrumentType == ReadBytes(assetClass.rest, 4) IN IF ~instrumentType.ok THEN Fail ELSE
    LET sourceVenue == ReadBytes(instrumentType.rest, 2) IN IF ~sourceVenue.ok THEN Fail ELSE
    LET price == ReadBytes(sourceVenue.rest, 20) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 20) IN IF ~quantity.ok THEN Fail ELSE
    LET tradingDateAndTime == ReadBytes(quantity.rest, 27) IN IF ~tradingDateAndTime.ok THEN Fail ELSE
    LET instrumentIdentificationCodeType == ReadBytes(tradingDateAndTime.rest, 4) IN IF ~instrumentIdentificationCodeType.ok THEN Fail ELSE
    LET instrumentIdentificationCode == ReadBytes(instrumentIdentificationCodeType.rest, 12) IN IF ~instrumentIdentificationCode.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(instrumentIdentificationCode.rest, 4) IN IF ~priceNotation.ok THEN Fail ELSE
    LET priceMajorCurrencyPriceCurrency == ReadBytes(priceNotation.rest, 3) IN IF ~priceMajorCurrencyPriceCurrency.ok THEN Fail ELSE
    LET notionalAmount == ReadBytes(priceMajorCurrencyPriceCurrency.rest, 20) IN IF ~notionalAmount.ok THEN Fail ELSE
    LET notionalCurrency == ReadBytes(notionalAmount.rest, 3) IN IF ~notionalCurrency.ok THEN Fail ELSE
    LET venueOfExecution == ReadBytes(notionalCurrency.rest, 4) IN IF ~venueOfExecution.ok THEN Fail ELSE
    LET publicationDateAndTime == ReadBytes(venueOfExecution.rest, 27) IN IF ~publicationDateAndTime.ok THEN Fail ELSE
    LET benchmarkTransactionFlag == ReadBytes(publicationDateAndTime.rest, 4) IN IF ~benchmarkTransactionFlag.ok THEN Fail ELSE
    LET underlyingAssetType == ReadBytes(benchmarkTransactionFlag.rest, 4) IN IF ~underlyingAssetType.ok THEN Fail ELSE
    LET nonPriceFormingTransactionsFlag == ReadBytes(underlyingAssetType.rest, 4) IN IF ~nonPriceFormingTransactionsFlag.ok THEN Fail ELSE
    LET nonPriceContributionToDiscovery == ReadBytes(nonPriceFormingTransactionsFlag.rest, 4) IN IF ~nonPriceContributionToDiscovery.ok THEN Fail ELSE
    LET specialDividendFlag == ReadBytes(nonPriceContributionToDiscovery.rest, 4) IN IF ~specialDividendFlag.ok THEN Fail ELSE
    LET ptDeferralReasonFlag == ReadBytes(specialDividendFlag.rest, 4) IN IF ~ptDeferralReasonFlag.ok THEN Fail ELSE
    LET referencePriceTransactionFlag == ReadBytes(ptDeferralReasonFlag.rest, 4) IN IF ~referencePriceTransactionFlag.ok THEN Fail ELSE
    LET ntLiquidityFlag == ReadBytes(referencePriceTransactionFlag.rest, 4) IN IF ~ntLiquidityFlag.ok THEN Fail ELSE
    LET ntPriceConditionsFlag == ReadBytes(ntLiquidityFlag.rest, 4) IN IF ~ntPriceConditionsFlag.ok THEN Fail ELSE
    LET algoTransactionFlag == ReadBytes(ntPriceConditionsFlag.rest, 4) IN IF ~algoTransactionFlag.ok THEN Fail ELSE
    LET ptIlliquidFlag == ReadBytes(algoTransactionFlag.rest, 4) IN IF ~ptIlliquidFlag.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(ptIlliquidFlag.rest, 4) IN IF ~deliveryType.ok THEN Fail ELSE
    LET cancellationFlag == ReadBytes(deliveryType.rest, 4) IN IF ~cancellationFlag.ok THEN Fail ELSE
    LET amendmentFlag == ReadBytes(cancellationFlag.rest, 4) IN IF ~amendmentFlag.ok THEN Fail ELSE
    LET notionalSchedule == ReadBytes(amendmentFlag.rest, 4) IN IF ~notionalSchedule.ok THEN Fail ELSE
    LET exchangeForPhysicalsFlag == ReadBytes(notionalSchedule.rest, 4) IN IF ~exchangeForPhysicalsFlag.ok THEN Fail ELSE
    LET limitedDetailsFlag == ReadBytes(exchangeForPhysicalsFlag.rest, 4) IN IF ~limitedDetailsFlag.ok THEN Fail ELSE
    LET ldFullDetailsFlag == ReadBytes(limitedDetailsFlag.rest, 4) IN IF ~ldFullDetailsFlag.ok THEN Fail ELSE
    LET dailyAggregatedTransactionFlag == ReadBytes(ldFullDetailsFlag.rest, 4) IN IF ~dailyAggregatedTransactionFlag.ok THEN Fail ELSE
    LET daFullDetailsFlag == ReadBytes(dailyAggregatedTransactionFlag.rest, 4) IN IF ~daFullDetailsFlag.ok THEN Fail ELSE
    LET volumeOmissionFlag == ReadBytes(daFullDetailsFlag.rest, 4) IN IF ~volumeOmissionFlag.ok THEN Fail ELSE
    LET voFullDetailsFlag == ReadBytes(volumeOmissionFlag.rest, 4) IN IF ~voFullDetailsFlag.ok THEN Fail ELSE
    LET fourWeeksAggregationFlag == ReadBytes(voFullDetailsFlag.rest, 4) IN IF ~fourWeeksAggregationFlag.ok THEN Fail ELSE
    LET faFullDetailsFlag == ReadBytes(fourWeeksAggregationFlag.rest, 4) IN IF ~faFullDetailsFlag.ok THEN Fail ELSE
    LET tradeReportId == ReadBytes(faFullDetailsFlag.rest, 12) IN IF ~tradeReportId.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(tradeReportId.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET venueType == ReadBytes(reserved1.rest, 1) IN IF ~venueType.ok THEN Fail ELSE
    LET venueBookDefinitionId == ReadBytes(venueType.rest, 1) IN IF ~venueBookDefinitionId.ok THEN Fail ELSE
    LET notationOfTheQuantityInMeasurementUnit == ReadBytes(venueBookDefinitionId.rest, 25) IN IF ~notationOfTheQuantityInMeasurementUnit.ok THEN Fail ELSE
    LET quantityInMeasurementUnit == ReadBytes(notationOfTheQuantityInMeasurementUnit.rest, 20) IN IF ~quantityInMeasurementUnit.ok THEN Fail ELSE
    LET transactionToBeCleared == ReadBytes(quantityInMeasurementUnit.rest, 1) IN IF ~transactionToBeCleared.ok THEN Fail ELSE
    LET emissionAllowanceType == ReadBytes(transactionToBeCleared.rest, 4) IN IF ~emissionAllowanceType.ok THEN Fail ELSE
    LET venueOfPublication == ReadBytes(emissionAllowanceType.rest, 4) IN IF ~venueOfPublication.ok THEN Fail ELSE
    LET marketMechanism == ReadBytes(venueOfPublication.rest, 1) IN IF ~marketMechanism.ok THEN Fail ELSE
    LET tradingMode == ReadBytes(marketMechanism.rest, 1) IN IF ~tradingMode.ok THEN Fail ELSE
    LET transactionCategory == ReadBytes(tradingMode.rest, 1) IN IF ~transactionCategory.ok THEN Fail ELSE
    LET negotiationIndicator == ReadBytes(transactionCategory.rest, 1) IN IF ~negotiationIndicator.ok THEN Fail ELSE
    LET agencyCrossIndicator == ReadBytes(negotiationIndicator.rest, 1) IN IF ~agencyCrossIndicator.ok THEN Fail ELSE
    LET modificationIndicator == ReadBytes(agencyCrossIndicator.rest, 1) IN IF ~modificationIndicator.ok THEN Fail ELSE
    LET referencePriceIndicator == ReadBytes(modificationIndicator.rest, 1) IN IF ~referencePriceIndicator.ok THEN Fail ELSE
    LET specialDividendIndicator == ReadBytes(referencePriceIndicator.rest, 1) IN IF ~specialDividendIndicator.ok THEN Fail ELSE
    LET offBookAutomatedIndicator == ReadBytes(specialDividendIndicator.rest, 1) IN IF ~offBookAutomatedIndicator.ok THEN Fail ELSE
    LET priceFormationIndicator == ReadBytes(offBookAutomatedIndicator.rest, 1) IN IF ~priceFormationIndicator.ok THEN Fail ELSE
    LET algorithmicIndicator == ReadBytes(priceFormationIndicator.rest, 1) IN IF ~algorithmicIndicator.ok THEN Fail ELSE
    LET postTradeDeferralReason == ReadBytes(algorithmicIndicator.rest, 1) IN IF ~postTradeDeferralReason.ok THEN Fail ELSE
    LET deferralEnrichmentType == ReadBytes(postTradeDeferralReason.rest, 1) IN IF ~deferralEnrichmentType.ok THEN Fail ELSE
    LET duplicativeIndicator == ReadBytes(deferralEnrichmentType.rest, 1) IN IF ~duplicativeIndicator.ok THEN Fail ELSE
    LET thirdCountryTradingVenueOfExecution == ReadBytes(duplicativeIndicator.rest, 4) IN IF ~thirdCountryTradingVenueOfExecution.ok THEN Fail ELSE
    LET portfolioTransactionFlag == ReadBytes(thirdCountryTradingVenueOfExecution.rest, 4) IN IF ~portfolioTransactionFlag.ok THEN Fail ELSE
    LET contingentTransactionFlag == ReadBytes(portfolioTransactionFlag.rest, 4) IN IF ~contingentTransactionFlag.ok THEN Fail ELSE
    LET missingPricePriceConditions == ReadBytes(contingentTransactionFlag.rest, 4) IN IF ~missingPricePriceConditions.ok THEN Fail ELSE
    LET marketClosingPriceFlag == ReadBytes(missingPricePriceConditions.rest, 4) IN IF ~marketClosingPriceFlag.ok THEN Fail ELSE
    LET ntLargeInScaleFlag == ReadBytes(marketClosingPriceFlag.rest, 4) IN IF ~ntLargeInScaleFlag.ok THEN Fail ELSE
    LET ntPreTradeTransparencyFlag == ReadBytes(ntLargeInScaleFlag.rest, 4) IN IF ~ntPreTradeTransparencyFlag.ok THEN Fail ELSE
    LET effectiveDateOfTheContract == ReadBytes(ntPreTradeTransparencyFlag.rest, 10) IN IF ~effectiveDateOfTheContract.ok THEN Fail ELSE
    LET maturityDateOfTheContract == ReadBytes(effectiveDateOfTheContract.rest, 10) IN IF ~maturityDateOfTheContract.ok THEN Fail ELSE
    LET spread == ReadBytes(maturityDateOfTheContract.rest, 20) IN IF ~spread.ok THEN Fail ELSE
    LET upfrontPayment == ReadBytes(spread.rest, 20) IN IF ~upfrontPayment.ok THEN Fail ELSE
    LET leiOfClearingHouse == ReadBytes(upfrontPayment.rest, 20) IN IF ~leiOfClearingHouse.ok THEN Fail ELSE
    LET matchedPrincipalTradeFlag == ReadBytes(leiOfClearingHouse.rest, 4) IN IF ~matchedPrincipalTradeFlag.ok THEN Fail ELSE
    LET esmaStandardDeferralFlags == ReadBytes(matchedPrincipalTradeFlag.rest, 4) IN IF ~esmaStandardDeferralFlags.ok THEN Fail ELSE
    LET negotiationTradeFlag == ReadBytes(esmaStandardDeferralFlags.rest, 4) IN IF ~negotiationTradeFlag.ok THEN Fail ELSE
    LET esmaSupplementaryDeferralFlags == ReadBytes(negotiationTradeFlag.rest, 4) IN IF ~esmaSupplementaryDeferralFlags.ok THEN Fail ELSE
    LET tradingSystem == ReadBytes(esmaSupplementaryDeferralFlags.rest, 4) IN IF ~tradingSystem.ok THEN Fail ELSE
    LET apaReceivedDateAndTime == ReadBytes(tradingSystem.rest, 27) IN IF ~apaReceivedDateAndTime.ok THEN Fail ELSE
    LET underlyingReferenceRate == ReadBytes(apaReceivedDateAndTime.rest, 25) IN IF ~underlyingReferenceRate.ok THEN Fail ELSE
    LET termOfUnderlyingReferenceRate == ReadBytes(underlyingReferenceRate.rest, 7) IN IF ~termOfUnderlyingReferenceRate.ok THEN Fail ELSE
    LET contractualTerm == ReadBytes(termOfUnderlyingReferenceRate.rest, 4) IN IF ~contractualTerm.ok THEN Fail ELSE
    LET effectiveDateOffset == ReadBytes(contractualTerm.rest, 4) IN IF ~effectiveDateOffset.ok THEN Fail ELSE
    LET standardBusinessTerms == ReadBytes(effectiveDateOffset.rest, 5) IN IF ~standardBusinessTerms.ok THEN Fail ELSE
    LET rollConvention == ReadBytes(standardBusinessTerms.rest, 4) IN IF ~rollConvention.ok THEN Fail ELSE
    Ok([ timestamp                              |-> timestamp.value,
         instrument                             |-> instrument.value,
         transactionIdentificationCode          |-> transactionIdentificationCode.value,
         totalNumberOfTransactions              |-> totalNumberOfTransactions.value,
         assetClass                             |-> assetClass.value,
         instrumentType                         |-> instrumentType.value,
         sourceVenue                            |-> sourceVenue.value,
         price                                  |-> price.value,
         quantity                               |-> quantity.value,
         tradingDateAndTime                     |-> tradingDateAndTime.value,
         instrumentIdentificationCodeType       |-> instrumentIdentificationCodeType.value,
         instrumentIdentificationCode           |-> instrumentIdentificationCode.value,
         priceNotation                          |-> priceNotation.value,
         priceMajorCurrencyPriceCurrency        |-> priceMajorCurrencyPriceCurrency.value,
         notionalAmount                         |-> notionalAmount.value,
         notionalCurrency                       |-> notionalCurrency.value,
         venueOfExecution                       |-> venueOfExecution.value,
         publicationDateAndTime                 |-> publicationDateAndTime.value,
         benchmarkTransactionFlag               |-> benchmarkTransactionFlag.value,
         underlyingAssetType                    |-> underlyingAssetType.value,
         nonPriceFormingTransactionsFlag        |-> nonPriceFormingTransactionsFlag.value,
         nonPriceContributionToDiscovery        |-> nonPriceContributionToDiscovery.value,
         specialDividendFlag                    |-> specialDividendFlag.value,
         ptDeferralReasonFlag                   |-> ptDeferralReasonFlag.value,
         referencePriceTransactionFlag          |-> referencePriceTransactionFlag.value,
         ntLiquidityFlag                        |-> ntLiquidityFlag.value,
         ntPriceConditionsFlag                  |-> ntPriceConditionsFlag.value,
         algoTransactionFlag                    |-> algoTransactionFlag.value,
         ptIlliquidFlag                         |-> ptIlliquidFlag.value,
         deliveryType                           |-> deliveryType.value,
         cancellationFlag                       |-> cancellationFlag.value,
         amendmentFlag                          |-> amendmentFlag.value,
         notionalSchedule                       |-> notionalSchedule.value,
         exchangeForPhysicalsFlag               |-> exchangeForPhysicalsFlag.value,
         limitedDetailsFlag                     |-> limitedDetailsFlag.value,
         ldFullDetailsFlag                      |-> ldFullDetailsFlag.value,
         dailyAggregatedTransactionFlag         |-> dailyAggregatedTransactionFlag.value,
         daFullDetailsFlag                      |-> daFullDetailsFlag.value,
         volumeOmissionFlag                     |-> volumeOmissionFlag.value,
         voFullDetailsFlag                      |-> voFullDetailsFlag.value,
         fourWeeksAggregationFlag               |-> fourWeeksAggregationFlag.value,
         faFullDetailsFlag                      |-> faFullDetailsFlag.value,
         tradeReportId                          |-> tradeReportId.value,
         reserved1                              |-> reserved1.value,
         venueType                              |-> venueType.value,
         venueBookDefinitionId                  |-> venueBookDefinitionId.value,
         notationOfTheQuantityInMeasurementUnit |-> notationOfTheQuantityInMeasurementUnit.value,
         quantityInMeasurementUnit              |-> quantityInMeasurementUnit.value,
         transactionToBeCleared                 |-> transactionToBeCleared.value,
         emissionAllowanceType                  |-> emissionAllowanceType.value,
         venueOfPublication                     |-> venueOfPublication.value,
         marketMechanism                        |-> marketMechanism.value,
         tradingMode                            |-> tradingMode.value,
         transactionCategory                    |-> transactionCategory.value,
         negotiationIndicator                   |-> negotiationIndicator.value,
         agencyCrossIndicator                   |-> agencyCrossIndicator.value,
         modificationIndicator                  |-> modificationIndicator.value,
         referencePriceIndicator                |-> referencePriceIndicator.value,
         specialDividendIndicator               |-> specialDividendIndicator.value,
         offBookAutomatedIndicator              |-> offBookAutomatedIndicator.value,
         priceFormationIndicator                |-> priceFormationIndicator.value,
         algorithmicIndicator                   |-> algorithmicIndicator.value,
         postTradeDeferralReason                |-> postTradeDeferralReason.value,
         deferralEnrichmentType                 |-> deferralEnrichmentType.value,
         duplicativeIndicator                   |-> duplicativeIndicator.value,
         thirdCountryTradingVenueOfExecution    |-> thirdCountryTradingVenueOfExecution.value,
         portfolioTransactionFlag               |-> portfolioTransactionFlag.value,
         contingentTransactionFlag              |-> contingentTransactionFlag.value,
         missingPricePriceConditions            |-> missingPricePriceConditions.value,
         marketClosingPriceFlag                 |-> marketClosingPriceFlag.value,
         ntLargeInScaleFlag                     |-> ntLargeInScaleFlag.value,
         ntPreTradeTransparencyFlag             |-> ntPreTradeTransparencyFlag.value,
         effectiveDateOfTheContract             |-> effectiveDateOfTheContract.value,
         maturityDateOfTheContract              |-> maturityDateOfTheContract.value,
         spread                                 |-> spread.value,
         upfrontPayment                         |-> upfrontPayment.value,
         leiOfClearingHouse                     |-> leiOfClearingHouse.value,
         matchedPrincipalTradeFlag              |-> matchedPrincipalTradeFlag.value,
         esmaStandardDeferralFlags              |-> esmaStandardDeferralFlags.value,
         negotiationTradeFlag                   |-> negotiationTradeFlag.value,
         esmaSupplementaryDeferralFlags         |-> esmaSupplementaryDeferralFlags.value,
         tradingSystem                          |-> tradingSystem.value,
         apaReceivedDateAndTime                 |-> apaReceivedDateAndTime.value,
         underlyingReferenceRate                |-> underlyingReferenceRate.value,
         termOfUnderlyingReferenceRate          |-> termOfUnderlyingReferenceRate.value,
         contractualTerm                        |-> contractualTerm.value,
         effectiveDateOffset                    |-> effectiveDateOffset.value,
         standardBusinessTerms                  |-> standardBusinessTerms.value,
         rollConvention                         |-> rollConvention.value ], rollConvention.rest)

ZeroMifidIiTradeReportMessage ==
    [ timestamp                              |-> [i \in 1 .. 8 |-> 0],
      instrument                             |-> [i \in 1 .. 8 |-> 0],
      transactionIdentificationCode          |-> [i \in 1 .. 52 |-> 0],
      totalNumberOfTransactions              |-> [i \in 1 .. 4 |-> 0],
      assetClass                             |-> [i \in 1 .. 4 |-> 0],
      instrumentType                         |-> [i \in 1 .. 4 |-> 0],
      sourceVenue                            |-> [i \in 1 .. 2 |-> 0],
      price                                  |-> [i \in 1 .. 20 |-> 0],
      quantity                               |-> [i \in 1 .. 20 |-> 0],
      tradingDateAndTime                     |-> [i \in 1 .. 27 |-> 0],
      instrumentIdentificationCodeType       |-> [i \in 1 .. 4 |-> 0],
      instrumentIdentificationCode           |-> [i \in 1 .. 12 |-> 0],
      priceNotation                          |-> [i \in 1 .. 4 |-> 0],
      priceMajorCurrencyPriceCurrency        |-> [i \in 1 .. 3 |-> 0],
      notionalAmount                         |-> [i \in 1 .. 20 |-> 0],
      notionalCurrency                       |-> [i \in 1 .. 3 |-> 0],
      venueOfExecution                       |-> [i \in 1 .. 4 |-> 0],
      publicationDateAndTime                 |-> [i \in 1 .. 27 |-> 0],
      benchmarkTransactionFlag               |-> [i \in 1 .. 4 |-> 0],
      underlyingAssetType                    |-> [i \in 1 .. 4 |-> 0],
      nonPriceFormingTransactionsFlag        |-> [i \in 1 .. 4 |-> 0],
      nonPriceContributionToDiscovery        |-> [i \in 1 .. 4 |-> 0],
      specialDividendFlag                    |-> [i \in 1 .. 4 |-> 0],
      ptDeferralReasonFlag                   |-> [i \in 1 .. 4 |-> 0],
      referencePriceTransactionFlag          |-> [i \in 1 .. 4 |-> 0],
      ntLiquidityFlag                        |-> [i \in 1 .. 4 |-> 0],
      ntPriceConditionsFlag                  |-> [i \in 1 .. 4 |-> 0],
      algoTransactionFlag                    |-> [i \in 1 .. 4 |-> 0],
      ptIlliquidFlag                         |-> [i \in 1 .. 4 |-> 0],
      deliveryType                           |-> [i \in 1 .. 4 |-> 0],
      cancellationFlag                       |-> [i \in 1 .. 4 |-> 0],
      amendmentFlag                          |-> [i \in 1 .. 4 |-> 0],
      notionalSchedule                       |-> [i \in 1 .. 4 |-> 0],
      exchangeForPhysicalsFlag               |-> [i \in 1 .. 4 |-> 0],
      limitedDetailsFlag                     |-> [i \in 1 .. 4 |-> 0],
      ldFullDetailsFlag                      |-> [i \in 1 .. 4 |-> 0],
      dailyAggregatedTransactionFlag         |-> [i \in 1 .. 4 |-> 0],
      daFullDetailsFlag                      |-> [i \in 1 .. 4 |-> 0],
      volumeOmissionFlag                     |-> [i \in 1 .. 4 |-> 0],
      voFullDetailsFlag                      |-> [i \in 1 .. 4 |-> 0],
      fourWeeksAggregationFlag               |-> [i \in 1 .. 4 |-> 0],
      faFullDetailsFlag                      |-> [i \in 1 .. 4 |-> 0],
      tradeReportId                          |-> [i \in 1 .. 12 |-> 0],
      reserved1                              |-> [i \in 1 .. 1 |-> 0],
      venueType                              |-> [i \in 1 .. 1 |-> 0],
      venueBookDefinitionId                  |-> [i \in 1 .. 1 |-> 0],
      notationOfTheQuantityInMeasurementUnit |-> [i \in 1 .. 25 |-> 0],
      quantityInMeasurementUnit              |-> [i \in 1 .. 20 |-> 0],
      transactionToBeCleared                 |-> [i \in 1 .. 1 |-> 0],
      emissionAllowanceType                  |-> [i \in 1 .. 4 |-> 0],
      venueOfPublication                     |-> [i \in 1 .. 4 |-> 0],
      marketMechanism                        |-> [i \in 1 .. 1 |-> 0],
      tradingMode                            |-> [i \in 1 .. 1 |-> 0],
      transactionCategory                    |-> [i \in 1 .. 1 |-> 0],
      negotiationIndicator                   |-> [i \in 1 .. 1 |-> 0],
      agencyCrossIndicator                   |-> [i \in 1 .. 1 |-> 0],
      modificationIndicator                  |-> [i \in 1 .. 1 |-> 0],
      referencePriceIndicator                |-> [i \in 1 .. 1 |-> 0],
      specialDividendIndicator               |-> [i \in 1 .. 1 |-> 0],
      offBookAutomatedIndicator              |-> [i \in 1 .. 1 |-> 0],
      priceFormationIndicator                |-> [i \in 1 .. 1 |-> 0],
      algorithmicIndicator                   |-> [i \in 1 .. 1 |-> 0],
      postTradeDeferralReason                |-> [i \in 1 .. 1 |-> 0],
      deferralEnrichmentType                 |-> [i \in 1 .. 1 |-> 0],
      duplicativeIndicator                   |-> [i \in 1 .. 1 |-> 0],
      thirdCountryTradingVenueOfExecution    |-> [i \in 1 .. 4 |-> 0],
      portfolioTransactionFlag               |-> [i \in 1 .. 4 |-> 0],
      contingentTransactionFlag              |-> [i \in 1 .. 4 |-> 0],
      missingPricePriceConditions            |-> [i \in 1 .. 4 |-> 0],
      marketClosingPriceFlag                 |-> [i \in 1 .. 4 |-> 0],
      ntLargeInScaleFlag                     |-> [i \in 1 .. 4 |-> 0],
      ntPreTradeTransparencyFlag             |-> [i \in 1 .. 4 |-> 0],
      effectiveDateOfTheContract             |-> [i \in 1 .. 10 |-> 0],
      maturityDateOfTheContract              |-> [i \in 1 .. 10 |-> 0],
      spread                                 |-> [i \in 1 .. 20 |-> 0],
      upfrontPayment                         |-> [i \in 1 .. 20 |-> 0],
      leiOfClearingHouse                     |-> [i \in 1 .. 20 |-> 0],
      matchedPrincipalTradeFlag              |-> [i \in 1 .. 4 |-> 0],
      esmaStandardDeferralFlags              |-> [i \in 1 .. 4 |-> 0],
      negotiationTradeFlag                   |-> [i \in 1 .. 4 |-> 0],
      esmaSupplementaryDeferralFlags         |-> [i \in 1 .. 4 |-> 0],
      tradingSystem                          |-> [i \in 1 .. 4 |-> 0],
      apaReceivedDateAndTime                 |-> [i \in 1 .. 27 |-> 0],
      underlyingReferenceRate                |-> [i \in 1 .. 25 |-> 0],
      termOfUnderlyingReferenceRate          |-> [i \in 1 .. 7 |-> 0],
      contractualTerm                        |-> [i \in 1 .. 4 |-> 0],
      effectiveDateOffset                    |-> [i \in 1 .. 4 |-> 0],
      standardBusinessTerms                  |-> [i \in 1 .. 5 |-> 0],
      rollConvention                         |-> [i \in 1 .. 4 |-> 0] ]

(* Mifid Ii Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedMifidIiTradeReportMessage ==
    { ZeroMifidIiTradeReportMessage }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.instrument = one] : one \in Sample(8) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.transactionIdentificationCode = one] : one \in Sample(52) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.totalNumberOfTransactions = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.assetClass = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.instrumentType = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.sourceVenue = one] : one \in Sample(2) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.price = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.quantity = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.tradingDateAndTime = one] : one \in Sample(27) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.instrumentIdentificationCodeType = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.instrumentIdentificationCode = one] : one \in Sample(12) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.priceNotation = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.priceMajorCurrencyPriceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.notionalAmount = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.notionalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.venueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.publicationDateAndTime = one] : one \in Sample(27) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.benchmarkTransactionFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.underlyingAssetType = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.nonPriceFormingTransactionsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.nonPriceContributionToDiscovery = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.specialDividendFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.ptDeferralReasonFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.referencePriceTransactionFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.ntLiquidityFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.ntPriceConditionsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.algoTransactionFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.ptIlliquidFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.deliveryType = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.cancellationFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.amendmentFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.notionalSchedule = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.exchangeForPhysicalsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.limitedDetailsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.ldFullDetailsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.dailyAggregatedTransactionFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.daFullDetailsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.volumeOmissionFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.voFullDetailsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.fourWeeksAggregationFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.faFullDetailsFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.tradeReportId = one] : one \in Sample(12) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.venueType = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.venueBookDefinitionId = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.notationOfTheQuantityInMeasurementUnit = one] : one \in Sample(25) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.quantityInMeasurementUnit = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.transactionToBeCleared = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.emissionAllowanceType = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.venueOfPublication = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.marketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.tradingMode = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.transactionCategory = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.negotiationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.agencyCrossIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.modificationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.referencePriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.specialDividendIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.offBookAutomatedIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.priceFormationIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.algorithmicIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.postTradeDeferralReason = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.deferralEnrichmentType = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.duplicativeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.thirdCountryTradingVenueOfExecution = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.portfolioTransactionFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.contingentTransactionFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.missingPricePriceConditions = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.marketClosingPriceFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.ntLargeInScaleFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.ntPreTradeTransparencyFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.effectiveDateOfTheContract = one] : one \in Sample(10) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.maturityDateOfTheContract = one] : one \in Sample(10) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.spread = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.upfrontPayment = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.leiOfClearingHouse = one] : one \in Sample(20) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.matchedPrincipalTradeFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.esmaStandardDeferralFlags = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.negotiationTradeFlag = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.esmaSupplementaryDeferralFlags = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.tradingSystem = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.apaReceivedDateAndTime = one] : one \in Sample(27) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.underlyingReferenceRate = one] : one \in Sample(25) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.termOfUnderlyingReferenceRate = one] : one \in Sample(7) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.contractualTerm = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.effectiveDateOffset = one] : one \in Sample(4) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.standardBusinessTerms = one] : one \in Sample(5) }
        \cup { [ZeroMifidIiTradeReportMessage EXCEPT !.rollConvention = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

LoginRequestMessageCode == 1  \* 0x01
RecoveryRequestMessageCode == 129  \* 0x81
LoginResponseMessageCode == 2  \* 0x02
RecoveryResponseMessageCode == 130  \* 0x82
ReplayAndRecoveryCompleteMessageCode == 131  \* 0x83
SystemEventMessageCode == 83  \* 0x53
InstrumentDirectoryMessageCode == 112  \* 0x70
InstrumentStatusMessageCode == 72  \* 0x48
StatisticsSnapshotMessageCode == 107  \* 0x6b
MifidIiTradeReportMessageCode == 84  \* 0x54

Payload ==
    [ tag : {LoginRequestMessageCode}, body : LoginRequestMessage ]
        \cup [ tag : {RecoveryRequestMessageCode}, body : RecoveryRequestMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {RecoveryResponseMessageCode}, body : RecoveryResponseMessage ]
        \cup [ tag : {ReplayAndRecoveryCompleteMessageCode}, body : ReplayAndRecoveryCompleteMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {InstrumentDirectoryMessageCode}, body : InstrumentDirectoryMessage ]
        \cup [ tag : {InstrumentStatusMessageCode}, body : InstrumentStatusMessage ]
        \cup [ tag : {StatisticsSnapshotMessageCode}, body : StatisticsSnapshotMessage ]
        \cup [ tag : {MifidIiTradeReportMessageCode}, body : MifidIiTradeReportMessage ]

EncodePayload(message) ==
    CASE message.tag = LoginRequestMessageCode -> EncodeLoginRequestMessage(message.body)
      [] message.tag = RecoveryRequestMessageCode -> EncodeRecoveryRequestMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = RecoveryResponseMessageCode -> EncodeRecoveryResponseMessage(message.body)
      [] message.tag = ReplayAndRecoveryCompleteMessageCode -> EncodeReplayAndRecoveryCompleteMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = InstrumentDirectoryMessageCode -> EncodeInstrumentDirectoryMessage(message.body)
      [] message.tag = InstrumentStatusMessageCode -> EncodeInstrumentStatusMessage(message.body)
      [] message.tag = StatisticsSnapshotMessageCode -> EncodeStatisticsSnapshotMessage(message.body)
      [] message.tag = MifidIiTradeReportMessageCode -> EncodeMifidIiTradeReportMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = LoginRequestMessageCode -> DecodeLoginRequestMessage(bytes)
              [] tag = RecoveryRequestMessageCode -> DecodeRecoveryRequestMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = RecoveryResponseMessageCode -> DecodeRecoveryResponseMessage(bytes)
              [] tag = ReplayAndRecoveryCompleteMessageCode -> DecodeReplayAndRecoveryCompleteMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = InstrumentDirectoryMessageCode -> DecodeInstrumentDirectoryMessage(bytes)
              [] tag = InstrumentStatusMessageCode -> DecodeInstrumentStatusMessage(bytes)
              [] tag = StatisticsSnapshotMessageCode -> DecodeStatisticsSnapshotMessage(bytes)
              [] tag = MifidIiTradeReportMessageCode -> DecodeMifidIiTradeReportMessage(bytes)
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
        \cup { [tag |-> InstrumentDirectoryMessageCode, body |-> one] : one \in CheckedInstrumentDirectoryMessage }
        \cup { [tag |-> InstrumentStatusMessageCode, body |-> one] : one \in CheckedInstrumentStatusMessage }
        \cup { [tag |-> StatisticsSnapshotMessageCode, body |-> one] : one \in CheckedStatisticsSnapshotMessage }
        \cup { [tag |-> MifidIiTradeReportMessageCode, body |-> one] : one \in CheckedMifidIiTradeReportMessage }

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
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentDirectoryMessageCode, body |-> ZeroInstrumentDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentStatusMessageCode, body |-> ZeroInstrumentStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StatisticsSnapshotMessageCode, body |-> ZeroStatisticsSnapshotMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MifidIiTradeReportMessageCode, body |-> ZeroMifidIiTradeReportMessage]] }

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

(* Every Statistics Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsSnapshotMessage ==
    \A message \in CheckedStatisticsSnapshotMessage :
        LET read == DecodeStatisticsSnapshotMessage(EncodeStatisticsSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Ii Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidIiTradeReportMessage ==
    \A message \in CheckedMifidIiTradeReportMessage :
        LET read == DecodeMifidIiTradeReportMessage(EncodeMifidIiTradeReportMessage(message))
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

(* Instrument Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDirectoryMessage ==
    << [ value |-> [ timestamp                       |-> Placed(1, 8),
                     instrument                      |-> Placed(9, 8),
                     isin                            |-> Placed(17, 12),
                     allowedBookTypes                |-> Placed(29, 1),
                     sourceVenue                     |-> Placed(30, 2),
                     venueInstrumentId               |-> Placed(32, 11),
                     tickId                          |-> Placed(43, 2),
                     priceBandTolerances             |-> Placed(45, 8),
                     dynamicCircuitBreakerTolerances |-> Placed(53, 8),
                     staticCircuitBreakerTolerances  |-> Placed(61, 8),
                     segment                         |-> Placed(69, 6),
                     reserved12                      |-> Placed(75, 12),
                     securityExchange                |-> Placed(87, 11),
                     currency                        |-> Placed(98, 3),
                     reserved1                       |-> Placed(101, 1),
                     reserved4                       |-> Placed(102, 4),
                     averageDailyTurnoverAdt         |-> Placed(106, 8),
                     reserved8                       |-> Placed(114, 8),
                     secondReserved1                 |-> Placed(122, 1),
                     secondReserved8                 |-> Placed(123, 8),
                     thirdReserved8                  |-> Placed(131, 8) ],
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
              tradeHighOffBook         |-> Placed(198, 8),
              tradeLowOffBook          |-> Placed(206, 8),
              reserved8                |-> Placed(214, 8),
              secondReserved8          |-> Placed(222, 8),
              auctionType              |-> Placed(230, 1),
              lastTradePrice           |-> Placed(231, 8),
              lastTradeQuantity        |-> Placed(239, 8),
              lastTradeTime            |-> Placed(247, 8),
              staticReferencePrice     |-> Placed(255, 8),
              dynamicReferencePrice    |-> Placed(263, 8) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 270) ],
       [ value |-> [first EXCEPT !.timestamp = Paged(1, 8), !.instrument = Paged(9, 8), !.sourceVenue = Paged(17, 2), !.volume = Paged(19, 8), !.volumeOnBookOnly = Paged(27, 8), !.vwap = Paged(35, 8), !.vwapOnBookOnly = Paged(43, 8), !.numberOfTrades = Paged(51, 4), !.numberOfTradesOnBookOnly = Paged(55, 4), !.turnover = Paged(59, 8), !.turnoverOnBookOnly = Paged(67, 8), !.officialOpeningPrice = Paged(75, 8), !.officialClosingPrice = Paged(83, 8), !.tradeHighOnBookOnly = Paged(91, 8), !.tradeLowOnBookOnly = Paged(99, 8), !.tradeHigh = Paged(107, 8), !.tradeLow = Paged(115, 8), !.fiftyTwoWeekTradeHigh = Paged(123, 8), !.fiftyTwoWeekTradeLow = Paged(131, 8), !.openingPriceIndicator = Paged(139, 1), !.closingPriceIndicator = Paged(140, 1), !.iauPrice = Paged(141, 8), !.iauPairedSize = Paged(149, 8), !.imbalanceQuantity = Paged(157, 8), !.imbalanceDirection = Paged(165, 1), !.bestClosingBidPrice = Paged(166, 8), !.bestClosingAskPrice = Paged(174, 8), !.bestClosingBidSize = Paged(182, 8), !.bestClosingAskSize = Paged(190, 8), !.tradeHighOffBook = Paged(198, 8), !.tradeLowOffBook = Paged(206, 8), !.reserved8 = Paged(214, 8), !.secondReserved8 = Paged(222, 8), !.auctionType = Paged(230, 1), !.lastTradePrice = Paged(231, 8), !.lastTradeQuantity = Paged(239, 8), !.lastTradeTime = Paged(247, 8), !.staticReferencePrice = Paged(255, 8), !.dynamicReferencePrice = Paged(263, 8)],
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

(* Mifid Ii Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidIiTradeReportMessage ==
    LET first ==
            [ timestamp                              |-> Placed(1, 8),
              instrument                             |-> Placed(9, 8),
              transactionIdentificationCode          |-> Placed(17, 52),
              totalNumberOfTransactions              |-> Placed(69, 4),
              assetClass                             |-> Placed(73, 4),
              instrumentType                         |-> Placed(77, 4),
              sourceVenue                            |-> Placed(81, 2),
              price                                  |-> Placed(83, 20),
              quantity                               |-> Placed(103, 20),
              tradingDateAndTime                     |-> Placed(123, 27),
              instrumentIdentificationCodeType       |-> Placed(150, 4),
              instrumentIdentificationCode           |-> Placed(154, 12),
              priceNotation                          |-> Placed(166, 4),
              priceMajorCurrencyPriceCurrency        |-> Placed(170, 3),
              notionalAmount                         |-> Placed(173, 20),
              notionalCurrency                       |-> Placed(193, 3),
              venueOfExecution                       |-> Placed(196, 4),
              publicationDateAndTime                 |-> Placed(200, 27),
              benchmarkTransactionFlag               |-> Placed(227, 4),
              underlyingAssetType                    |-> Placed(231, 4),
              nonPriceFormingTransactionsFlag        |-> Placed(235, 4),
              nonPriceContributionToDiscovery        |-> Placed(239, 4),
              specialDividendFlag                    |-> Placed(243, 4),
              ptDeferralReasonFlag                   |-> Placed(247, 4),
              referencePriceTransactionFlag          |-> Placed(251, 4),
              ntLiquidityFlag                        |-> Placed(255, 4),
              ntPriceConditionsFlag                  |-> Placed(259, 4),
              algoTransactionFlag                    |-> Placed(263, 4),
              ptIlliquidFlag                         |-> Placed(267, 4),
              deliveryType                           |-> Placed(271, 4),
              cancellationFlag                       |-> Placed(275, 4),
              amendmentFlag                          |-> Placed(279, 4),
              notionalSchedule                       |-> Placed(283, 4),
              exchangeForPhysicalsFlag               |-> Placed(287, 4),
              limitedDetailsFlag                     |-> Placed(291, 4),
              ldFullDetailsFlag                      |-> Placed(295, 4),
              dailyAggregatedTransactionFlag         |-> Placed(299, 4),
              daFullDetailsFlag                      |-> Placed(303, 4),
              volumeOmissionFlag                     |-> Placed(307, 4),
              voFullDetailsFlag                      |-> Placed(311, 4),
              fourWeeksAggregationFlag               |-> Placed(315, 4),
              faFullDetailsFlag                      |-> Placed(319, 4),
              tradeReportId                          |-> Placed(323, 12),
              reserved1                              |-> Placed(335, 1),
              venueType                              |-> Placed(336, 1),
              venueBookDefinitionId                  |-> Placed(337, 1),
              notationOfTheQuantityInMeasurementUnit |-> Placed(338, 25),
              quantityInMeasurementUnit              |-> Placed(363, 20),
              transactionToBeCleared                 |-> Placed(383, 1),
              emissionAllowanceType                  |-> Placed(384, 4),
              venueOfPublication                     |-> Placed(388, 4),
              marketMechanism                        |-> Placed(392, 1),
              tradingMode                            |-> Placed(393, 1),
              transactionCategory                    |-> Placed(394, 1),
              negotiationIndicator                   |-> Placed(395, 1),
              agencyCrossIndicator                   |-> Placed(396, 1),
              modificationIndicator                  |-> Placed(397, 1),
              referencePriceIndicator                |-> Placed(398, 1),
              specialDividendIndicator               |-> Placed(399, 1),
              offBookAutomatedIndicator              |-> Placed(400, 1),
              priceFormationIndicator                |-> Placed(401, 1),
              algorithmicIndicator                   |-> Placed(402, 1),
              postTradeDeferralReason                |-> Placed(403, 1),
              deferralEnrichmentType                 |-> Placed(404, 1),
              duplicativeIndicator                   |-> Placed(405, 1),
              thirdCountryTradingVenueOfExecution    |-> Placed(406, 4),
              portfolioTransactionFlag               |-> Placed(410, 4),
              contingentTransactionFlag              |-> Placed(414, 4),
              missingPricePriceConditions            |-> Placed(418, 4),
              marketClosingPriceFlag                 |-> Placed(422, 4),
              ntLargeInScaleFlag                     |-> Placed(426, 4),
              ntPreTradeTransparencyFlag             |-> Placed(430, 4),
              effectiveDateOfTheContract             |-> Placed(434, 10),
              maturityDateOfTheContract              |-> Placed(444, 10),
              spread                                 |-> Placed(454, 20),
              upfrontPayment                         |-> Placed(474, 20),
              leiOfClearingHouse                     |-> Placed(494, 20),
              matchedPrincipalTradeFlag              |-> Placed(514, 4),
              esmaStandardDeferralFlags              |-> Placed(518, 4),
              negotiationTradeFlag                   |-> Placed(522, 4),
              esmaSupplementaryDeferralFlags         |-> Placed(526, 4),
              tradingSystem                          |-> Placed(530, 4),
              apaReceivedDateAndTime                 |-> Placed(534, 27),
              underlyingReferenceRate                |-> Placed(561, 25),
              termOfUnderlyingReferenceRate          |-> Placed(586, 7),
              contractualTerm                        |-> Placed(593, 4),
              effectiveDateOffset                    |-> Placed(597, 4),
              standardBusinessTerms                  |-> Placed(601, 5),
              rollConvention                         |-> Placed(606, 4) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 609) ],
       [ value |-> [first EXCEPT !.timestamp = Paged(1, 8), !.instrument = Paged(9, 8), !.transactionIdentificationCode = Paged(17, 52), !.totalNumberOfTransactions = Paged(69, 4), !.assetClass = Paged(73, 4), !.instrumentType = Paged(77, 4), !.sourceVenue = Paged(81, 2), !.price = Paged(83, 20), !.quantity = Paged(103, 20), !.tradingDateAndTime = Paged(123, 27), !.instrumentIdentificationCodeType = Paged(150, 4), !.instrumentIdentificationCode = Paged(154, 12), !.priceNotation = Paged(166, 4), !.priceMajorCurrencyPriceCurrency = Paged(170, 3), !.notionalAmount = Paged(173, 20), !.notionalCurrency = Paged(193, 3), !.venueOfExecution = Paged(196, 4), !.publicationDateAndTime = Paged(200, 27), !.benchmarkTransactionFlag = Paged(227, 4), !.underlyingAssetType = Paged(231, 4), !.nonPriceFormingTransactionsFlag = Paged(235, 4), !.nonPriceContributionToDiscovery = Paged(239, 4), !.specialDividendFlag = Paged(243, 4), !.ptDeferralReasonFlag = Paged(247, 4), !.referencePriceTransactionFlag = Paged(251, 4), !.ntLiquidityFlag = Paged(255, 4), !.ntPriceConditionsFlag = Paged(259, 4), !.algoTransactionFlag = Paged(263, 4), !.ptIlliquidFlag = Paged(267, 4), !.deliveryType = Paged(271, 4), !.cancellationFlag = Paged(275, 4), !.amendmentFlag = Paged(279, 4), !.notionalSchedule = Paged(283, 4), !.exchangeForPhysicalsFlag = Paged(287, 4), !.limitedDetailsFlag = Paged(291, 4), !.ldFullDetailsFlag = Paged(295, 4), !.dailyAggregatedTransactionFlag = Paged(299, 4), !.daFullDetailsFlag = Paged(303, 4), !.volumeOmissionFlag = Paged(307, 4), !.voFullDetailsFlag = Paged(311, 4), !.fourWeeksAggregationFlag = Paged(315, 4), !.faFullDetailsFlag = Paged(319, 4), !.tradeReportId = Paged(323, 12), !.reserved1 = Paged(335, 1), !.venueType = Paged(336, 1), !.venueBookDefinitionId = Paged(337, 1), !.notationOfTheQuantityInMeasurementUnit = Paged(338, 25), !.quantityInMeasurementUnit = Paged(363, 20), !.transactionToBeCleared = Paged(383, 1), !.emissionAllowanceType = Paged(384, 4), !.venueOfPublication = Paged(388, 4), !.marketMechanism = Paged(392, 1), !.tradingMode = Paged(393, 1), !.transactionCategory = Paged(394, 1), !.negotiationIndicator = Paged(395, 1), !.agencyCrossIndicator = Paged(396, 1), !.modificationIndicator = Paged(397, 1), !.referencePriceIndicator = Paged(398, 1), !.specialDividendIndicator = Paged(399, 1), !.offBookAutomatedIndicator = Paged(400, 1), !.priceFormationIndicator = Paged(401, 1), !.algorithmicIndicator = Paged(402, 1), !.postTradeDeferralReason = Paged(403, 1), !.deferralEnrichmentType = Paged(404, 1), !.duplicativeIndicator = Paged(405, 1), !.thirdCountryTradingVenueOfExecution = Paged(406, 4), !.portfolioTransactionFlag = Paged(410, 4), !.contingentTransactionFlag = Paged(414, 4), !.missingPricePriceConditions = Paged(418, 4), !.marketClosingPriceFlag = Paged(422, 4), !.ntLargeInScaleFlag = Paged(426, 4), !.ntPreTradeTransparencyFlag = Paged(430, 4), !.effectiveDateOfTheContract = Paged(434, 10), !.maturityDateOfTheContract = Paged(444, 10), !.spread = Paged(454, 20), !.upfrontPayment = Paged(474, 20), !.leiOfClearingHouse = Paged(494, 20), !.matchedPrincipalTradeFlag = Paged(514, 4), !.esmaStandardDeferralFlags = Paged(518, 4), !.negotiationTradeFlag = Paged(522, 4), !.esmaSupplementaryDeferralFlags = Paged(526, 4), !.tradingSystem = Paged(530, 4), !.apaReceivedDateAndTime = Paged(534, 27), !.underlyingReferenceRate = Paged(561, 25), !.termOfUnderlyingReferenceRate = Paged(586, 7), !.contractualTerm = Paged(593, 4), !.effectiveDateOffset = Paged(597, 4), !.standardBusinessTerms = Paged(601, 5), !.rollConvention = Paged(606, 4)],
         sent  |-> Paged(1, 609) ] >>

(* Mifid Ii Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutMifidIiTradeReportMessage ==
    \A at \in DOMAIN LaidMifidIiTradeReportMessage :
        LET laid == LaidMifidIiTradeReportMessage[at]
            read == DecodeMifidIiTradeReportMessage(laid.sent)
        IN  /\ EncodeMifidIiTradeReportMessage(laid.value) = laid.sent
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
       [ value |-> [ payload |-> [tag |-> InstrumentDirectoryMessageCode, body |-> LaidInstrumentDirectoryMessage[1].value] ],
         sent  |-> <<141, 0, 112>> \o LaidInstrumentDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InstrumentStatusMessageCode, body |-> LaidInstrumentStatusMessage[1].value] ],
         sent  |-> <<30, 0, 72>> \o LaidInstrumentStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StatisticsSnapshotMessageCode, body |-> LaidStatisticsSnapshotMessage[1].value] ],
         sent  |-> <<17, 1, 107>> \o LaidStatisticsSnapshotMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MifidIiTradeReportMessageCode, body |-> LaidMifidIiTradeReportMessage[1].value] ],
         sent  |-> <<100, 2, 84>> \o LaidMifidIiTradeReportMessage[1].sent ] >>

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

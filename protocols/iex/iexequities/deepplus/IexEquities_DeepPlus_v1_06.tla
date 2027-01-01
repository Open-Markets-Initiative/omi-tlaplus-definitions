-------------------- MODULE IexEquities_DeepPlus_v1_06 ---------------------
(***************************************************************************)
(* Investors Exchange DeepPlus v1.06                                       *)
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
(* Snapshot Request Message: 56 bytes                                      *)
(***************************************************************************)

SnapshotRequestMessage ==
    [ authenticationToken   : Sample(40),
      channelId             : Sample(4),
      sessionId             : Sample(4),
      minimumSequenceNumber : Sample(8) ]

EncodeSnapshotRequestMessage(message) ==
    message.authenticationToken
        \o message.channelId
        \o message.sessionId
        \o message.minimumSequenceNumber

DecodeSnapshotRequestMessage(bytes) ==
    LET authenticationToken == ReadBytes(bytes, 40) IN IF ~authenticationToken.ok THEN Fail ELSE
    LET channelId == ReadBytes(authenticationToken.rest, 4) IN IF ~channelId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(channelId.rest, 4) IN IF ~sessionId.ok THEN Fail ELSE
    LET minimumSequenceNumber == ReadBytes(sessionId.rest, 8) IN IF ~minimumSequenceNumber.ok THEN Fail ELSE
    Ok([ authenticationToken   |-> authenticationToken.value,
         channelId             |-> channelId.value,
         sessionId             |-> sessionId.value,
         minimumSequenceNumber |-> minimumSequenceNumber.value ], minimumSequenceNumber.rest)

ZeroSnapshotRequestMessage ==
    [ authenticationToken   |-> [i \in 1 .. 40 |-> 0],
      channelId             |-> [i \in 1 .. 4 |-> 0],
      sessionId             |-> [i \in 1 .. 4 |-> 0],
      minimumSequenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotRequestMessage ==
    { ZeroSnapshotRequestMessage }
        \cup { [ZeroSnapshotRequestMessage EXCEPT !.authenticationToken = one] : one \in Sample(40) }
        \cup { [ZeroSnapshotRequestMessage EXCEPT !.channelId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotRequestMessage EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotRequestMessage EXCEPT !.minimumSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Error Response Message: 1 bytes                                         *)
(***************************************************************************)

ErrorResponseMessage ==
    [ rejectReasonCode : Sample(1) ]

EncodeErrorResponseMessage(message) ==
    message.rejectReasonCode

DecodeErrorResponseMessage(bytes) ==
    LET rejectReasonCode == ReadBytes(bytes, 1) IN IF ~rejectReasonCode.ok THEN Fail ELSE
    Ok([ rejectReasonCode |-> rejectReasonCode.value ], rejectReasonCode.rest)

ZeroErrorResponseMessage ==
    [ rejectReasonCode |-> [i \in 1 .. 1 |-> 0] ]

(* Error Response Message at zero, then each field in turn at the values it is checked at *)
CheckedErrorResponseMessage ==
    { ZeroErrorResponseMessage }
        \cup { [ZeroErrorResponseMessage EXCEPT !.rejectReasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Snapshot Start Message: 8 bytes                                         *)
(***************************************************************************)

SnapshotStartMessage ==
    [ snapshotLength : Sample(8) ]

EncodeSnapshotStartMessage(message) ==
    message.snapshotLength

DecodeSnapshotStartMessage(bytes) ==
    LET snapshotLength == ReadBytes(bytes, 8) IN IF ~snapshotLength.ok THEN Fail ELSE
    Ok([ snapshotLength |-> snapshotLength.value ], snapshotLength.rest)

ZeroSnapshotStartMessage ==
    [ snapshotLength |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Start Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotStartMessage ==
    { ZeroSnapshotStartMessage }
        \cup { [ZeroSnapshotStartMessage EXCEPT !.snapshotLength = one] : one \in Sample(8) }

(***************************************************************************)
(* Iextp Header: 40 bytes                                                  *)
(***************************************************************************)

IextpHeader ==
    [ version                    : Sample(1),
      reserved                   : Sample(1),
      messageProtocolId          : Sample(2),
      channelId                  : Sample(4),
      sessionId                  : Sample(4),
      payloadLength              : Sample(2),
      messageCount               : Sample(2),
      streamOffset               : Sample(8),
      firstMessageSequenceNumber : Sample(8),
      sendTime                   : Sample(8) ]

EncodeIextpHeader(message) ==
    message.version
        \o message.reserved
        \o message.messageProtocolId
        \o message.channelId
        \o message.sessionId
        \o message.payloadLength
        \o message.messageCount
        \o message.streamOffset
        \o message.firstMessageSequenceNumber
        \o message.sendTime

DecodeIextpHeader(bytes) ==
    LET version == ReadBytes(bytes, 1) IN IF ~version.ok THEN Fail ELSE
    LET reserved == ReadBytes(version.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET messageProtocolId == ReadBytes(reserved.rest, 2) IN IF ~messageProtocolId.ok THEN Fail ELSE
    LET channelId == ReadBytes(messageProtocolId.rest, 4) IN IF ~channelId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(channelId.rest, 4) IN IF ~sessionId.ok THEN Fail ELSE
    LET payloadLength == ReadBytes(sessionId.rest, 2) IN IF ~payloadLength.ok THEN Fail ELSE
    LET messageCount == ReadBytes(payloadLength.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET streamOffset == ReadBytes(messageCount.rest, 8) IN IF ~streamOffset.ok THEN Fail ELSE
    LET firstMessageSequenceNumber == ReadBytes(streamOffset.rest, 8) IN IF ~firstMessageSequenceNumber.ok THEN Fail ELSE
    LET sendTime == ReadBytes(firstMessageSequenceNumber.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    Ok([ version                    |-> version.value,
         reserved                   |-> reserved.value,
         messageProtocolId          |-> messageProtocolId.value,
         channelId                  |-> channelId.value,
         sessionId                  |-> sessionId.value,
         payloadLength              |-> payloadLength.value,
         messageCount               |-> messageCount.value,
         streamOffset               |-> streamOffset.value,
         firstMessageSequenceNumber |-> firstMessageSequenceNumber.value,
         sendTime                   |-> sendTime.value ], sendTime.rest)

ZeroIextpHeader ==
    [ version                    |-> [i \in 1 .. 1 |-> 0],
      reserved                   |-> [i \in 1 .. 1 |-> 0],
      messageProtocolId          |-> [i \in 1 .. 2 |-> 0],
      channelId                  |-> [i \in 1 .. 4 |-> 0],
      sessionId                  |-> [i \in 1 .. 4 |-> 0],
      payloadLength              |-> [i \in 1 .. 2 |-> 0],
      messageCount               |-> [i \in 1 .. 2 |-> 0],
      streamOffset               |-> [i \in 1 .. 8 |-> 0],
      firstMessageSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      sendTime                   |-> [i \in 1 .. 8 |-> 0] ]

(* Iextp Header at zero, then each field in turn at the values it is checked at *)
CheckedIextpHeader ==
    { ZeroIextpHeader }
        \cup { [ZeroIextpHeader EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroIextpHeader EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroIextpHeader EXCEPT !.messageProtocolId = one] : one \in Sample(2) }
        \cup { [ZeroIextpHeader EXCEPT !.channelId = one] : one \in Sample(4) }
        \cup { [ZeroIextpHeader EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroIextpHeader EXCEPT !.payloadLength = one] : one \in Sample(2) }
        \cup { [ZeroIextpHeader EXCEPT !.messageCount = one] : one \in Sample(2) }
        \cup { [ZeroIextpHeader EXCEPT !.streamOffset = one] : one \in Sample(8) }
        \cup { [ZeroIextpHeader EXCEPT !.firstMessageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroIextpHeader EXCEPT !.sendTime = one] : one \in Sample(8) }

(***************************************************************************)
(* System Event Message: 9 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ systemEvent : Sample(1),
      timestamp   : Sample(8) ]

EncodeSystemEventMessage(message) ==
    message.systemEvent
        \o message.timestamp

DecodeSystemEventMessage(bytes) ==
    LET systemEvent == ReadBytes(bytes, 1) IN IF ~systemEvent.ok THEN Fail ELSE
    LET timestamp == ReadBytes(systemEvent.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    Ok([ systemEvent |-> systemEvent.value,
         timestamp   |-> timestamp.value ], timestamp.rest)

ZeroSystemEventMessage ==
    [ systemEvent |-> [i \in 1 .. 1 |-> 0],
      timestamp   |-> [i \in 1 .. 8 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.systemEvent = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Security Directory Message: 30 bytes                                    *)
(***************************************************************************)

SecurityDirectoryMessage ==
    [ securityDirectoryFlags : Sample(1),
      timestamp              : Sample(8),
      symbol                 : Sample(8),
      roundLotSize           : Sample(4),
      adjustedPocPrice       : Sample(8),
      luldTier               : Sample(1) ]

EncodeSecurityDirectoryMessage(message) ==
    message.securityDirectoryFlags
        \o message.timestamp
        \o message.symbol
        \o message.roundLotSize
        \o message.adjustedPocPrice
        \o message.luldTier

DecodeSecurityDirectoryMessage(bytes) ==
    LET securityDirectoryFlags == ReadBytes(bytes, 1) IN IF ~securityDirectoryFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(securityDirectoryFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(symbol.rest, 4) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET adjustedPocPrice == ReadBytes(roundLotSize.rest, 8) IN IF ~adjustedPocPrice.ok THEN Fail ELSE
    LET luldTier == ReadBytes(adjustedPocPrice.rest, 1) IN IF ~luldTier.ok THEN Fail ELSE
    Ok([ securityDirectoryFlags |-> securityDirectoryFlags.value,
         timestamp              |-> timestamp.value,
         symbol                 |-> symbol.value,
         roundLotSize           |-> roundLotSize.value,
         adjustedPocPrice       |-> adjustedPocPrice.value,
         luldTier               |-> luldTier.value ], luldTier.rest)

ZeroSecurityDirectoryMessage ==
    [ securityDirectoryFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp              |-> [i \in 1 .. 8 |-> 0],
      symbol                 |-> [i \in 1 .. 8 |-> 0],
      roundLotSize           |-> [i \in 1 .. 4 |-> 0],
      adjustedPocPrice       |-> [i \in 1 .. 8 |-> 0],
      luldTier               |-> [i \in 1 .. 1 |-> 0] ]

(* Security Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDirectoryMessage ==
    { ZeroSecurityDirectoryMessage }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.securityDirectoryFlags = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.roundLotSize = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.adjustedPocPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.luldTier = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Status Message: 21 bytes                                        *)
(***************************************************************************)

TradingStatusMessage ==
    [ tradingStatus : Sample(1),
      timestamp     : Sample(8),
      symbol        : Sample(8),
      reason        : Sample(4) ]

EncodeTradingStatusMessage(message) ==
    message.tradingStatus
        \o message.timestamp
        \o message.symbol
        \o message.reason

DecodeTradingStatusMessage(bytes) ==
    LET tradingStatus == ReadBytes(bytes, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET timestamp == ReadBytes(tradingStatus.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET reason == ReadBytes(symbol.rest, 4) IN IF ~reason.ok THEN Fail ELSE
    Ok([ tradingStatus |-> tradingStatus.value,
         timestamp     |-> timestamp.value,
         symbol        |-> symbol.value,
         reason        |-> reason.value ], reason.rest)

ZeroTradingStatusMessage ==
    [ tradingStatus |-> [i \in 1 .. 1 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> [i \in 1 .. 8 |-> 0],
      reason        |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingStatusMessage ==
    { ZeroTradingStatusMessage }
        \cup { [ZeroTradingStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reason = one] : one \in Sample(4) }

(***************************************************************************)
(* Retail Liquidity Indicator Message: 17 bytes                            *)
(***************************************************************************)

RetailLiquidityIndicatorMessage ==
    [ retailLiquidityIndicator : Sample(1),
      timestamp                : Sample(8),
      symbol                   : Sample(8) ]

EncodeRetailLiquidityIndicatorMessage(message) ==
    message.retailLiquidityIndicator
        \o message.timestamp
        \o message.symbol

DecodeRetailLiquidityIndicatorMessage(bytes) ==
    LET retailLiquidityIndicator == ReadBytes(bytes, 1) IN IF ~retailLiquidityIndicator.ok THEN Fail ELSE
    LET timestamp == ReadBytes(retailLiquidityIndicator.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ retailLiquidityIndicator |-> retailLiquidityIndicator.value,
         timestamp                |-> timestamp.value,
         symbol                   |-> symbol.value ], symbol.rest)

ZeroRetailLiquidityIndicatorMessage ==
    [ retailLiquidityIndicator |-> [i \in 1 .. 1 |-> 0],
      timestamp                |-> [i \in 1 .. 8 |-> 0],
      symbol                   |-> [i \in 1 .. 8 |-> 0] ]

(* Retail Liquidity Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRetailLiquidityIndicatorMessage ==
    { ZeroRetailLiquidityIndicatorMessage }
        \cup { [ZeroRetailLiquidityIndicatorMessage EXCEPT !.retailLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRetailLiquidityIndicatorMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroRetailLiquidityIndicatorMessage EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Operational Halt Status Message: 17 bytes                               *)
(***************************************************************************)

OperationalHaltStatusMessage ==
    [ operationalHaltStatus : Sample(1),
      timestamp             : Sample(8),
      symbol                : Sample(8) ]

EncodeOperationalHaltStatusMessage(message) ==
    message.operationalHaltStatus
        \o message.timestamp
        \o message.symbol

DecodeOperationalHaltStatusMessage(bytes) ==
    LET operationalHaltStatus == ReadBytes(bytes, 1) IN IF ~operationalHaltStatus.ok THEN Fail ELSE
    LET timestamp == ReadBytes(operationalHaltStatus.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ operationalHaltStatus |-> operationalHaltStatus.value,
         timestamp             |-> timestamp.value,
         symbol                |-> symbol.value ], symbol.rest)

ZeroOperationalHaltStatusMessage ==
    [ operationalHaltStatus |-> [i \in 1 .. 1 |-> 0],
      timestamp             |-> [i \in 1 .. 8 |-> 0],
      symbol                |-> [i \in 1 .. 8 |-> 0] ]

(* Operational Halt Status Message at zero, then each field in turn at the values it is checked at *)
CheckedOperationalHaltStatusMessage ==
    { ZeroOperationalHaltStatusMessage }
        \cup { [ZeroOperationalHaltStatusMessage EXCEPT !.operationalHaltStatus = one] : one \in Sample(1) }
        \cup { [ZeroOperationalHaltStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOperationalHaltStatusMessage EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Short Sale Price Test Status Message: 18 bytes                          *)
(***************************************************************************)

ShortSalePriceTestStatusMessage ==
    [ shortSalePriceTestStatus : Sample(1),
      timestamp                : Sample(8),
      symbol                   : Sample(8),
      detail                   : Sample(1) ]

EncodeShortSalePriceTestStatusMessage(message) ==
    message.shortSalePriceTestStatus
        \o message.timestamp
        \o message.symbol
        \o message.detail

DecodeShortSalePriceTestStatusMessage(bytes) ==
    LET shortSalePriceTestStatus == ReadBytes(bytes, 1) IN IF ~shortSalePriceTestStatus.ok THEN Fail ELSE
    LET timestamp == ReadBytes(shortSalePriceTestStatus.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET detail == ReadBytes(symbol.rest, 1) IN IF ~detail.ok THEN Fail ELSE
    Ok([ shortSalePriceTestStatus |-> shortSalePriceTestStatus.value,
         timestamp                |-> timestamp.value,
         symbol                   |-> symbol.value,
         detail                   |-> detail.value ], detail.rest)

ZeroShortSalePriceTestStatusMessage ==
    [ shortSalePriceTestStatus |-> [i \in 1 .. 1 |-> 0],
      timestamp                |-> [i \in 1 .. 8 |-> 0],
      symbol                   |-> [i \in 1 .. 8 |-> 0],
      detail                   |-> [i \in 1 .. 1 |-> 0] ]

(* Short Sale Price Test Status Message at zero, then each field in turn at the values it is checked at *)
CheckedShortSalePriceTestStatusMessage ==
    { ZeroShortSalePriceTestStatusMessage }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.shortSalePriceTestStatus = one] : one \in Sample(1) }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.detail = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Event Message: 17 bytes                                        *)
(***************************************************************************)

SecurityEventMessage ==
    [ securityEvent : Sample(1),
      timestamp     : Sample(8),
      symbol        : Sample(8) ]

EncodeSecurityEventMessage(message) ==
    message.securityEvent
        \o message.timestamp
        \o message.symbol

DecodeSecurityEventMessage(bytes) ==
    LET securityEvent == ReadBytes(bytes, 1) IN IF ~securityEvent.ok THEN Fail ELSE
    LET timestamp == ReadBytes(securityEvent.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ securityEvent |-> securityEvent.value,
         timestamp     |-> timestamp.value,
         symbol        |-> symbol.value ], symbol.rest)

ZeroSecurityEventMessage ==
    [ securityEvent |-> [i \in 1 .. 1 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> [i \in 1 .. 8 |-> 0] ]

(* Security Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityEventMessage ==
    { ZeroSecurityEventMessage }
        \cup { [ZeroSecurityEventMessage EXCEPT !.securityEvent = one] : one \in Sample(1) }
        \cup { [ZeroSecurityEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityEventMessage EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Add Order Message: 37 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ side      : Sample(1),
      timestamp : Sample(8),
      symbol    : Sample(8),
      orderId   : Sample(8),
      size      : Sample(4),
      price     : Sample(8) ]

EncodeAddOrderMessage(message) ==
    message.side
        \o message.timestamp
        \o message.symbol
        \o message.orderId
        \o message.size
        \o message.price

DecodeAddOrderMessage(bytes) ==
    LET side == ReadBytes(bytes, 1) IN IF ~side.ok THEN Fail ELSE
    LET timestamp == ReadBytes(side.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET orderId == ReadBytes(symbol.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET size == ReadBytes(orderId.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ side      |-> side.value,
         timestamp |-> timestamp.value,
         symbol    |-> symbol.value,
         orderId   |-> orderId.value,
         size      |-> size.value,
         price     |-> price.value ], price.rest)

ZeroAddOrderMessage ==
    [ side      |-> [i \in 1 .. 1 |-> 0],
      timestamp |-> [i \in 1 .. 8 |-> 0],
      symbol    |-> [i \in 1 .. 8 |-> 0],
      orderId   |-> [i \in 1 .. 8 |-> 0],
      size      |-> [i \in 1 .. 4 |-> 0],
      price     |-> [i \in 1 .. 8 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.price = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Modify Message: 37 bytes                                          *)
(***************************************************************************)

OrderModifyMessage ==
    [ modifyFlags      : Sample(1),
      timestamp        : Sample(8),
      symbol           : Sample(8),
      orderIdReference : Sample(8),
      size             : Sample(4),
      price            : Sample(8) ]

EncodeOrderModifyMessage(message) ==
    message.modifyFlags
        \o message.timestamp
        \o message.symbol
        \o message.orderIdReference
        \o message.size
        \o message.price

DecodeOrderModifyMessage(bytes) ==
    LET modifyFlags == ReadBytes(bytes, 1) IN IF ~modifyFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(modifyFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET orderIdReference == ReadBytes(symbol.rest, 8) IN IF ~orderIdReference.ok THEN Fail ELSE
    LET size == ReadBytes(orderIdReference.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ modifyFlags      |-> modifyFlags.value,
         timestamp        |-> timestamp.value,
         symbol           |-> symbol.value,
         orderIdReference |-> orderIdReference.value,
         size             |-> size.value,
         price            |-> price.value ], price.rest)

ZeroOrderModifyMessage ==
    [ modifyFlags      |-> [i \in 1 .. 1 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      symbol           |-> [i \in 1 .. 8 |-> 0],
      orderIdReference |-> [i \in 1 .. 8 |-> 0],
      size             |-> [i \in 1 .. 4 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0] ]

(* Order Modify Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifyMessage ==
    { ZeroOrderModifyMessage }
        \cup { [ZeroOrderModifyMessage EXCEPT !.modifyFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.orderIdReference = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroOrderModifyMessage EXCEPT !.price = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Delete Message: 25 bytes                                          *)
(***************************************************************************)

OrderDeleteMessage ==
    [ reserved1        : Sample(1),
      timestamp        : Sample(8),
      symbol           : Sample(8),
      orderIdReference : Sample(8) ]

EncodeOrderDeleteMessage(message) ==
    message.reserved1
        \o message.timestamp
        \o message.symbol
        \o message.orderIdReference

DecodeOrderDeleteMessage(bytes) ==
    LET reserved1 == ReadBytes(bytes, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET timestamp == ReadBytes(reserved1.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET orderIdReference == ReadBytes(symbol.rest, 8) IN IF ~orderIdReference.ok THEN Fail ELSE
    Ok([ reserved1        |-> reserved1.value,
         timestamp        |-> timestamp.value,
         symbol           |-> symbol.value,
         orderIdReference |-> orderIdReference.value ], orderIdReference.rest)

ZeroOrderDeleteMessage ==
    [ reserved1        |-> [i \in 1 .. 1 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      symbol           |-> [i \in 1 .. 8 |-> 0],
      orderIdReference |-> [i \in 1 .. 8 |-> 0] ]

(* Order Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderDeleteMessage ==
    { ZeroOrderDeleteMessage }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.orderIdReference = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Executed Message: 45 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ saleConditionFlags : Sample(1),
      timestamp          : Sample(8),
      symbol             : Sample(8),
      orderIdReference   : Sample(8),
      size               : Sample(4),
      price              : Sample(8),
      tradeId            : Sample(8) ]

EncodeOrderExecutedMessage(message) ==
    message.saleConditionFlags
        \o message.timestamp
        \o message.symbol
        \o message.orderIdReference
        \o message.size
        \o message.price
        \o message.tradeId

DecodeOrderExecutedMessage(bytes) ==
    LET saleConditionFlags == ReadBytes(bytes, 1) IN IF ~saleConditionFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(saleConditionFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET orderIdReference == ReadBytes(symbol.rest, 8) IN IF ~orderIdReference.ok THEN Fail ELSE
    LET size == ReadBytes(orderIdReference.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET tradeId == ReadBytes(price.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    Ok([ saleConditionFlags |-> saleConditionFlags.value,
         timestamp          |-> timestamp.value,
         symbol             |-> symbol.value,
         orderIdReference   |-> orderIdReference.value,
         size               |-> size.value,
         price              |-> price.value,
         tradeId            |-> tradeId.value ], tradeId.rest)

ZeroOrderExecutedMessage ==
    [ saleConditionFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      orderIdReference   |-> [i \in 1 .. 8 |-> 0],
      size               |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      tradeId            |-> [i \in 1 .. 8 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.saleConditionFlags = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.orderIdReference = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.tradeId = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Message: 37 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ saleConditionFlags : Sample(1),
      timestamp          : Sample(8),
      symbol             : Sample(8),
      size               : Sample(4),
      price              : Sample(8),
      tradeId            : Sample(8) ]

EncodeTradeMessage(message) ==
    message.saleConditionFlags
        \o message.timestamp
        \o message.symbol
        \o message.size
        \o message.price
        \o message.tradeId

DecodeTradeMessage(bytes) ==
    LET saleConditionFlags == ReadBytes(bytes, 1) IN IF ~saleConditionFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(saleConditionFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET size == ReadBytes(symbol.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET tradeId == ReadBytes(price.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    Ok([ saleConditionFlags |-> saleConditionFlags.value,
         timestamp          |-> timestamp.value,
         symbol             |-> symbol.value,
         size               |-> size.value,
         price              |-> price.value,
         tradeId            |-> tradeId.value ], tradeId.rest)

ZeroTradeMessage ==
    [ saleConditionFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      size               |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      tradeId            |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.saleConditionFlags = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Break Message: 37 bytes                                           *)
(***************************************************************************)

TradeBreakMessage ==
    [ saleConditionFlags : Sample(1),
      timestamp          : Sample(8),
      symbol             : Sample(8),
      size               : Sample(4),
      price              : Sample(8),
      tradeId            : Sample(8) ]

EncodeTradeBreakMessage(message) ==
    message.saleConditionFlags
        \o message.timestamp
        \o message.symbol
        \o message.size
        \o message.price
        \o message.tradeId

DecodeTradeBreakMessage(bytes) ==
    LET saleConditionFlags == ReadBytes(bytes, 1) IN IF ~saleConditionFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(saleConditionFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET size == ReadBytes(symbol.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET tradeId == ReadBytes(price.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    Ok([ saleConditionFlags |-> saleConditionFlags.value,
         timestamp          |-> timestamp.value,
         symbol             |-> symbol.value,
         size               |-> size.value,
         price              |-> price.value,
         tradeId            |-> tradeId.value ], tradeId.rest)

ZeroTradeBreakMessage ==
    [ saleConditionFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      size               |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      tradeId            |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Break Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBreakMessage ==
    { ZeroTradeBreakMessage }
        \cup { [ZeroTradeBreakMessage EXCEPT !.saleConditionFlags = one] : one \in Sample(1) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.tradeId = one] : one \in Sample(8) }

(***************************************************************************)
(* Clear Book Message: 17 bytes                                            *)
(***************************************************************************)

ClearBookMessage ==
    [ reserved1 : Sample(1),
      timestamp : Sample(8),
      symbol    : Sample(8) ]

EncodeClearBookMessage(message) ==
    message.reserved1
        \o message.timestamp
        \o message.symbol

DecodeClearBookMessage(bytes) ==
    LET reserved1 == ReadBytes(bytes, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET timestamp == ReadBytes(reserved1.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ reserved1 |-> reserved1.value,
         timestamp |-> timestamp.value,
         symbol    |-> symbol.value ], symbol.rest)

ZeroClearBookMessage ==
    [ reserved1 |-> [i \in 1 .. 1 |-> 0],
      timestamp |-> [i \in 1 .. 8 |-> 0],
      symbol    |-> [i \in 1 .. 8 |-> 0] ]

(* Clear Book Message at zero, then each field in turn at the values it is checked at *)
CheckedClearBookMessage ==
    { ZeroClearBookMessage }
        \cup { [ZeroClearBookMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroClearBookMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroClearBookMessage EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Iex Tp Message Data, selected by Iex Tp Message Type                    *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
SecurityDirectoryMessageCode == 68  \* "D"
TradingStatusMessageCode == 72  \* "H"
RetailLiquidityIndicatorMessageCode == 73  \* "I"
OperationalHaltStatusMessageCode == 79  \* "O"
ShortSalePriceTestStatusMessageCode == 80  \* "P"
SecurityEventMessageCode == 69  \* "E"
AddOrderMessageCode == 97  \* "a"
OrderModifyMessageCode == 77  \* "M"
OrderDeleteMessageCode == 82  \* "R"
OrderExecutedMessageCode == 76  \* "L"
TradeMessageCode == 84  \* "T"
TradeBreakMessageCode == 66  \* "B"
ClearBookMessageCode == 67  \* "C"

IexTpMessageData ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {SecurityDirectoryMessageCode}, body : SecurityDirectoryMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]
        \cup [ tag : {RetailLiquidityIndicatorMessageCode}, body : RetailLiquidityIndicatorMessage ]
        \cup [ tag : {OperationalHaltStatusMessageCode}, body : OperationalHaltStatusMessage ]
        \cup [ tag : {ShortSalePriceTestStatusMessageCode}, body : ShortSalePriceTestStatusMessage ]
        \cup [ tag : {SecurityEventMessageCode}, body : SecurityEventMessage ]
        \cup [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {OrderModifyMessageCode}, body : OrderModifyMessage ]
        \cup [ tag : {OrderDeleteMessageCode}, body : OrderDeleteMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {TradeBreakMessageCode}, body : TradeBreakMessage ]
        \cup [ tag : {ClearBookMessageCode}, body : ClearBookMessage ]

EncodeIexTpMessageData(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = SecurityDirectoryMessageCode -> EncodeSecurityDirectoryMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)
      [] message.tag = RetailLiquidityIndicatorMessageCode -> EncodeRetailLiquidityIndicatorMessage(message.body)
      [] message.tag = OperationalHaltStatusMessageCode -> EncodeOperationalHaltStatusMessage(message.body)
      [] message.tag = ShortSalePriceTestStatusMessageCode -> EncodeShortSalePriceTestStatusMessage(message.body)
      [] message.tag = SecurityEventMessageCode -> EncodeSecurityEventMessage(message.body)
      [] message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = OrderModifyMessageCode -> EncodeOrderModifyMessage(message.body)
      [] message.tag = OrderDeleteMessageCode -> EncodeOrderDeleteMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = TradeBreakMessageCode -> EncodeTradeBreakMessage(message.body)
      [] message.tag = ClearBookMessageCode -> EncodeClearBookMessage(message.body)

DecodeIexTpMessageData(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = SecurityDirectoryMessageCode -> DecodeSecurityDirectoryMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] tag = RetailLiquidityIndicatorMessageCode -> DecodeRetailLiquidityIndicatorMessage(bytes)
              [] tag = OperationalHaltStatusMessageCode -> DecodeOperationalHaltStatusMessage(bytes)
              [] tag = ShortSalePriceTestStatusMessageCode -> DecodeShortSalePriceTestStatusMessage(bytes)
              [] tag = SecurityEventMessageCode -> DecodeSecurityEventMessage(bytes)
              [] tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = OrderModifyMessageCode -> DecodeOrderModifyMessage(bytes)
              [] tag = OrderDeleteMessageCode -> DecodeOrderDeleteMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = TradeBreakMessageCode -> DecodeTradeBreakMessage(bytes)
              [] tag = ClearBookMessageCode -> DecodeClearBookMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroIexTpMessageData == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Iex Tp Message Data in turn, at the values the message it names is checked at *)
CheckedIexTpMessageData ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> SecurityDirectoryMessageCode, body |-> one] : one \in CheckedSecurityDirectoryMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }
        \cup { [tag |-> RetailLiquidityIndicatorMessageCode, body |-> one] : one \in CheckedRetailLiquidityIndicatorMessage }
        \cup { [tag |-> OperationalHaltStatusMessageCode, body |-> one] : one \in CheckedOperationalHaltStatusMessage }
        \cup { [tag |-> ShortSalePriceTestStatusMessageCode, body |-> one] : one \in CheckedShortSalePriceTestStatusMessage }
        \cup { [tag |-> SecurityEventMessageCode, body |-> one] : one \in CheckedSecurityEventMessage }
        \cup { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> OrderModifyMessageCode, body |-> one] : one \in CheckedOrderModifyMessage }
        \cup { [tag |-> OrderDeleteMessageCode, body |-> one] : one \in CheckedOrderDeleteMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> TradeBreakMessageCode, body |-> one] : one \in CheckedTradeBreakMessage }
        \cup { [tag |-> ClearBookMessageCode, body |-> one] : one \in CheckedClearBookMessage }

(***************************************************************************)
(* Snapshot Data Message, framed by Iex Tp Message Block Length            *)
(***************************************************************************)

SnapshotDataMessage ==
    [ iextpHeader        : IextpHeader,
      iexTpMessageLength : 0 .. 255,
      iexTpMessageData   : IexTpMessageData ]

EncodeSnapshotDataMessageBody(message) ==
    EncodeUIntLE(message.iexTpMessageLength, 2)
        \o EncodeUIntBE(message.iexTpMessageData.tag, 1)
        \o EncodeIexTpMessageData(message.iexTpMessageData)

(* Iex Tp Message Block Length counts the bytes it frames, so it is written from them *)
EncodeSnapshotDataMessage(message) ==
    LET body == EncodeSnapshotDataMessageBody(message)
    IN  EncodeIextpHeader(message.iextpHeader) \o EncodeUIntLE(Len(body), 2) \o body

DecodeSnapshotDataMessage(bytes) ==
    LET iextpHeader == DecodeIextpHeader(bytes) IN IF ~iextpHeader.ok THEN Fail ELSE
    LET length == ReadUIntLE(iextpHeader.rest, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
    IN
    LET iexTpMessageLength == ReadUIntLE(framed, 2) IN IF ~iexTpMessageLength.ok THEN Fail ELSE
    LET iexTpMessageType == ReadUIntBE(iexTpMessageLength.rest, 1) IN IF ~iexTpMessageType.ok THEN Fail ELSE
    LET iexTpMessageData == DecodeIexTpMessageData(iexTpMessageType.value, iexTpMessageType.rest) IN IF ~iexTpMessageData.ok THEN Fail ELSE
    IF iexTpMessageData.rest # << >> THEN Fail ELSE
    Ok([ iextpHeader        |-> iextpHeader.value,
         iexTpMessageLength |-> iexTpMessageLength.value,
         iexTpMessageData   |-> iexTpMessageData.value ], beyond)

ZeroSnapshotDataMessage ==
    [ iextpHeader        |-> ZeroIextpHeader,
      iexTpMessageLength |-> 0,
      iexTpMessageData   |-> ZeroIexTpMessageData ]

(* Snapshot Data Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotDataMessage ==
    { ZeroSnapshotDataMessage }
        \cup { [ZeroSnapshotDataMessage EXCEPT !.iextpHeader = one] : one \in CheckedIextpHeader }
        \cup { [ZeroSnapshotDataMessage EXCEPT !.iexTpMessageLength = one] : one \in {0, 1, 255} }
        \cup { [ZeroSnapshotDataMessage EXCEPT !.iexTpMessageData = one] : one \in CheckedIexTpMessageData }

(***************************************************************************)
(* Snapshot End Message: 8 bytes                                           *)
(***************************************************************************)

SnapshotEndMessage ==
    [ snapshotSequenceNumber : Sample(8) ]

EncodeSnapshotEndMessage(message) ==
    message.snapshotSequenceNumber

DecodeSnapshotEndMessage(bytes) ==
    LET snapshotSequenceNumber == ReadBytes(bytes, 8) IN IF ~snapshotSequenceNumber.ok THEN Fail ELSE
    Ok([ snapshotSequenceNumber |-> snapshotSequenceNumber.value ], snapshotSequenceNumber.rest)

ZeroSnapshotEndMessage ==
    [ snapshotSequenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot End Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotEndMessage ==
    { ZeroSnapshotEndMessage }
        \cup { [ZeroSnapshotEndMessage EXCEPT !.snapshotSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Message Data, selected by Message Type                                  *)
(***************************************************************************)

SnapshotRequestMessageCode == 114  \* "r"
ErrorResponseMessageCode == 101  \* "e"
SnapshotStartMessageCode == 115  \* "s"
SnapshotDataMessageCode == 100  \* "d"
SnapshotEndMessageCode == 120  \* "x"

MessageData ==
    [ tag : {SnapshotRequestMessageCode}, body : SnapshotRequestMessage ]
        \cup [ tag : {ErrorResponseMessageCode}, body : ErrorResponseMessage ]
        \cup [ tag : {SnapshotStartMessageCode}, body : SnapshotStartMessage ]
        \cup [ tag : {SnapshotDataMessageCode}, body : SnapshotDataMessage ]
        \cup [ tag : {SnapshotEndMessageCode}, body : SnapshotEndMessage ]

EncodeMessageData(message) ==
    CASE message.tag = SnapshotRequestMessageCode -> EncodeSnapshotRequestMessage(message.body)
      [] message.tag = ErrorResponseMessageCode -> EncodeErrorResponseMessage(message.body)
      [] message.tag = SnapshotStartMessageCode -> EncodeSnapshotStartMessage(message.body)
      [] message.tag = SnapshotDataMessageCode -> EncodeSnapshotDataMessage(message.body)
      [] message.tag = SnapshotEndMessageCode -> EncodeSnapshotEndMessage(message.body)

DecodeMessageData(tag, bytes) ==
    LET read ==
            CASE tag = SnapshotRequestMessageCode -> DecodeSnapshotRequestMessage(bytes)
              [] tag = ErrorResponseMessageCode -> DecodeErrorResponseMessage(bytes)
              [] tag = SnapshotStartMessageCode -> DecodeSnapshotStartMessage(bytes)
              [] tag = SnapshotDataMessageCode -> DecodeSnapshotDataMessage(bytes)
              [] tag = SnapshotEndMessageCode -> DecodeSnapshotEndMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageData == [tag |-> SnapshotRequestMessageCode, body |-> ZeroSnapshotRequestMessage]

(* Each Message Data in turn, at the values the message it names is checked at *)
CheckedMessageData ==
    { [tag |-> SnapshotRequestMessageCode, body |-> one] : one \in CheckedSnapshotRequestMessage }
        \cup { [tag |-> ErrorResponseMessageCode, body |-> one] : one \in CheckedErrorResponseMessage }
        \cup { [tag |-> SnapshotStartMessageCode, body |-> one] : one \in CheckedSnapshotStartMessage }
        \cup { [tag |-> SnapshotDataMessageCode, body |-> one] : one \in CheckedSnapshotDataMessage }
        \cup { [tag |-> SnapshotEndMessageCode, body |-> one] : one \in CheckedSnapshotEndMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ messageData : MessageData ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.messageData.tag, 1)
        \o EncodeMessageData(message.messageData)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET messageData == DecodeMessageData(messageType.value, messageType.rest) IN IF ~messageData.ok THEN Fail ELSE
    Ok([ messageData |-> messageData.value ], messageData.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ messageData |-> ZeroMessageData ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.messageData = one] : one \in CheckedMessageData }

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMessageAll(_)
ReadMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.messageData = [tag |-> SnapshotRequestMessageCode, body |-> ZeroSnapshotRequestMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> ErrorResponseMessageCode, body |-> ZeroErrorResponseMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> SnapshotStartMessageCode, body |-> ZeroSnapshotStartMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> SnapshotDataMessageCode, body |-> ZeroSnapshotDataMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> SnapshotEndMessageCode, body |-> ZeroSnapshotEndMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ message : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET message == ReadMessageAll(bytes) IN IF ~message.ok THEN Fail ELSE
    Ok([ message |-> message.value ], message.rest)

ZeroPacket ==
    [ message |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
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

(* Every Snapshot Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotRequestMessage ==
    \A message \in CheckedSnapshotRequestMessage :
        LET read == DecodeSnapshotRequestMessage(EncodeSnapshotRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Error Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripErrorResponseMessage ==
    \A message \in CheckedErrorResponseMessage :
        LET read == DecodeErrorResponseMessage(EncodeErrorResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Start Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotStartMessage ==
    \A message \in CheckedSnapshotStartMessage :
        LET read == DecodeSnapshotStartMessage(EncodeSnapshotStartMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Iextp Header decodes back to what was encoded, and leaves nothing over *)
RoundTripIextpHeader ==
    \A message \in CheckedIextpHeader :
        LET read == DecodeIextpHeader(EncodeIextpHeader(message))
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

(* Every Security Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDirectoryMessage ==
    \A message \in CheckedSecurityDirectoryMessage :
        LET read == DecodeSecurityDirectoryMessage(EncodeSecurityDirectoryMessage(message))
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

(* Every Retail Liquidity Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetailLiquidityIndicatorMessage ==
    \A message \in CheckedRetailLiquidityIndicatorMessage :
        LET read == DecodeRetailLiquidityIndicatorMessage(EncodeRetailLiquidityIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Operational Halt Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOperationalHaltStatusMessage ==
    \A message \in CheckedOperationalHaltStatusMessage :
        LET read == DecodeOperationalHaltStatusMessage(EncodeOperationalHaltStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Sale Price Test Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripShortSalePriceTestStatusMessage ==
    \A message \in CheckedShortSalePriceTestStatusMessage :
        LET read == DecodeShortSalePriceTestStatusMessage(EncodeShortSalePriceTestStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityEventMessage ==
    \A message \in CheckedSecurityEventMessage :
        LET read == DecodeSecurityEventMessage(EncodeSecurityEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessage ==
    \A message \in CheckedAddOrderMessage :
        LET read == DecodeAddOrderMessage(EncodeAddOrderMessage(message))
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

(* Every Order Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedMessage ==
    \A message \in CheckedOrderExecutedMessage :
        LET read == DecodeOrderExecutedMessage(EncodeOrderExecutedMessage(message))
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

(* Every Trade Break Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBreakMessage ==
    \A message \in CheckedTradeBreakMessage :
        LET read == DecodeTradeBreakMessage(EncodeTradeBreakMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clear Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClearBookMessage ==
    \A message \in CheckedClearBookMessage :
        LET read == DecodeClearBookMessage(EncodeClearBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotDataMessage ==
    \A message \in CheckedSnapshotDataMessage :
        LET read == DecodeSnapshotDataMessage(EncodeSnapshotDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot End Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotEndMessage ==
    \A message \in CheckedSnapshotEndMessage :
        LET read == DecodeSnapshotEndMessage(EncodeSnapshotEndMessage(message))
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

(* A Iex Tp Message Data is selected by the Iex Tp Message Type it is written under *)
SelectsIexTpMessageData ==
    \A message \in CheckedIexTpMessageData :
        LET sent == EncodeIexTpMessageData(message)
            read == DecodeIexTpMessageData(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Message Data is selected by the Message Type it is written under *)
SelectsMessageData ==
    \A message \in CheckedMessageData :
        LET sent == EncodeMessageData(message)
            read == DecodeMessageData(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Iex Tp Message Block Length is written from the bytes it frames *)
FramesSnapshotDataMessage ==
    \A message \in CheckedSnapshotDataMessage :
        LET bytes == EncodeSnapshotDataMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 41, 42)) = Len(bytes) - 42

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* Snapshot Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotRequestMessage ==
    << [ value |-> [ authenticationToken   |-> Placed(1, 40),
                     channelId             |-> Placed(41, 4),
                     sessionId             |-> Placed(45, 4),
                     minimumSequenceNumber |-> Placed(49, 8) ],
         sent  |-> Placed(1, 56) ] >>

(* Snapshot Request Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotRequestMessage ==
    \A at \in DOMAIN LaidSnapshotRequestMessage :
        LET laid == LaidSnapshotRequestMessage[at]
            read == DecodeSnapshotRequestMessage(laid.sent)
        IN  /\ EncodeSnapshotRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Error Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidErrorResponseMessage ==
    << [ value |-> [ rejectReasonCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Error Response Message writes every byte where the model places it, and reads it from there *)
LayoutErrorResponseMessage ==
    \A at \in DOMAIN LaidErrorResponseMessage :
        LET laid == LaidErrorResponseMessage[at]
            read == DecodeErrorResponseMessage(laid.sent)
        IN  /\ EncodeErrorResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Start Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotStartMessage ==
    << [ value |-> [ snapshotLength |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Snapshot Start Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotStartMessage ==
    \A at \in DOMAIN LaidSnapshotStartMessage :
        LET laid == LaidSnapshotStartMessage[at]
            read == DecodeSnapshotStartMessage(laid.sent)
        IN  /\ EncodeSnapshotStartMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Iextp Header laid out: what each field holds, and the bytes the model sends it as *)
LaidIextpHeader ==
    << [ value |-> [ version                    |-> Placed(1, 1),
                     reserved                   |-> Placed(2, 1),
                     messageProtocolId          |-> Placed(3, 2),
                     channelId                  |-> Placed(5, 4),
                     sessionId                  |-> Placed(9, 4),
                     payloadLength              |-> Placed(13, 2),
                     messageCount               |-> Placed(15, 2),
                     streamOffset               |-> Placed(17, 8),
                     firstMessageSequenceNumber |-> Placed(25, 8),
                     sendTime                   |-> Placed(33, 8) ],
         sent  |-> Placed(1, 40) ] >>

(* Iextp Header writes every byte where the model places it, and reads it from there *)
LayoutIextpHeader ==
    \A at \in DOMAIN LaidIextpHeader :
        LET laid == LaidIextpHeader[at]
            read == DecodeIextpHeader(laid.sent)
        IN  /\ EncodeIextpHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ systemEvent |-> Placed(1, 1),
                     timestamp   |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDirectoryMessage ==
    << [ value |-> [ securityDirectoryFlags |-> Placed(1, 1),
                     timestamp              |-> Placed(2, 8),
                     symbol                 |-> Placed(10, 8),
                     roundLotSize           |-> Placed(18, 4),
                     adjustedPocPrice       |-> Placed(22, 8),
                     luldTier               |-> Placed(30, 1) ],
         sent  |-> Placed(1, 30) ] >>

(* Security Directory Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDirectoryMessage ==
    \A at \in DOMAIN LaidSecurityDirectoryMessage :
        LET laid == LaidSecurityDirectoryMessage[at]
            read == DecodeSecurityDirectoryMessage(laid.sent)
        IN  /\ EncodeSecurityDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingStatusMessage ==
    << [ value |-> [ tradingStatus |-> Placed(1, 1),
                     timestamp     |-> Placed(2, 8),
                     symbol        |-> Placed(10, 8),
                     reason        |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Trading Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingStatusMessage ==
    \A at \in DOMAIN LaidTradingStatusMessage :
        LET laid == LaidTradingStatusMessage[at]
            read == DecodeTradingStatusMessage(laid.sent)
        IN  /\ EncodeTradingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retail Liquidity Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetailLiquidityIndicatorMessage ==
    << [ value |-> [ retailLiquidityIndicator |-> Placed(1, 1),
                     timestamp                |-> Placed(2, 8),
                     symbol                   |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Retail Liquidity Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutRetailLiquidityIndicatorMessage ==
    \A at \in DOMAIN LaidRetailLiquidityIndicatorMessage :
        LET laid == LaidRetailLiquidityIndicatorMessage[at]
            read == DecodeRetailLiquidityIndicatorMessage(laid.sent)
        IN  /\ EncodeRetailLiquidityIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Operational Halt Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOperationalHaltStatusMessage ==
    << [ value |-> [ operationalHaltStatus |-> Placed(1, 1),
                     timestamp             |-> Placed(2, 8),
                     symbol                |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Operational Halt Status Message writes every byte where the model places it, and reads it from there *)
LayoutOperationalHaltStatusMessage ==
    \A at \in DOMAIN LaidOperationalHaltStatusMessage :
        LET laid == LaidOperationalHaltStatusMessage[at]
            read == DecodeOperationalHaltStatusMessage(laid.sent)
        IN  /\ EncodeOperationalHaltStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Sale Price Test Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidShortSalePriceTestStatusMessage ==
    << [ value |-> [ shortSalePriceTestStatus |-> Placed(1, 1),
                     timestamp                |-> Placed(2, 8),
                     symbol                   |-> Placed(10, 8),
                     detail                   |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Short Sale Price Test Status Message writes every byte where the model places it, and reads it from there *)
LayoutShortSalePriceTestStatusMessage ==
    \A at \in DOMAIN LaidShortSalePriceTestStatusMessage :
        LET laid == LaidShortSalePriceTestStatusMessage[at]
            read == DecodeShortSalePriceTestStatusMessage(laid.sent)
        IN  /\ EncodeShortSalePriceTestStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityEventMessage ==
    << [ value |-> [ securityEvent |-> Placed(1, 1),
                     timestamp     |-> Placed(2, 8),
                     symbol        |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Security Event Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityEventMessage ==
    \A at \in DOMAIN LaidSecurityEventMessage :
        LET laid == LaidSecurityEventMessage[at]
            read == DecodeSecurityEventMessage(laid.sent)
        IN  /\ EncodeSecurityEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessage ==
    << [ value |-> [ side      |-> Placed(1, 1),
                     timestamp |-> Placed(2, 8),
                     symbol    |-> Placed(10, 8),
                     orderId   |-> Placed(18, 8),
                     size      |-> Placed(26, 4),
                     price     |-> Placed(30, 8) ],
         sent  |-> Placed(1, 37) ] >>

(* Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessage ==
    \A at \in DOMAIN LaidAddOrderMessage :
        LET laid == LaidAddOrderMessage[at]
            read == DecodeAddOrderMessage(laid.sent)
        IN  /\ EncodeAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modify Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifyMessage ==
    << [ value |-> [ modifyFlags      |-> Placed(1, 1),
                     timestamp        |-> Placed(2, 8),
                     symbol           |-> Placed(10, 8),
                     orderIdReference |-> Placed(18, 8),
                     size             |-> Placed(26, 4),
                     price            |-> Placed(30, 8) ],
         sent  |-> Placed(1, 37) ] >>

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
    << [ value |-> [ reserved1        |-> Placed(1, 1),
                     timestamp        |-> Placed(2, 8),
                     symbol           |-> Placed(10, 8),
                     orderIdReference |-> Placed(18, 8) ],
         sent  |-> Placed(1, 25) ] >>

(* Order Delete Message writes every byte where the model places it, and reads it from there *)
LayoutOrderDeleteMessage ==
    \A at \in DOMAIN LaidOrderDeleteMessage :
        LET laid == LaidOrderDeleteMessage[at]
            read == DecodeOrderDeleteMessage(laid.sent)
        IN  /\ EncodeOrderDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedMessage ==
    << [ value |-> [ saleConditionFlags |-> Placed(1, 1),
                     timestamp          |-> Placed(2, 8),
                     symbol             |-> Placed(10, 8),
                     orderIdReference   |-> Placed(18, 8),
                     size               |-> Placed(26, 4),
                     price              |-> Placed(30, 8),
                     tradeId            |-> Placed(38, 8) ],
         sent  |-> Placed(1, 45) ] >>

(* Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedMessage ==
    \A at \in DOMAIN LaidOrderExecutedMessage :
        LET laid == LaidOrderExecutedMessage[at]
            read == DecodeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ saleConditionFlags |-> Placed(1, 1),
                     timestamp          |-> Placed(2, 8),
                     symbol             |-> Placed(10, 8),
                     size               |-> Placed(18, 4),
                     price              |-> Placed(22, 8),
                     tradeId            |-> Placed(30, 8) ],
         sent  |-> Placed(1, 37) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Break Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBreakMessage ==
    << [ value |-> [ saleConditionFlags |-> Placed(1, 1),
                     timestamp          |-> Placed(2, 8),
                     symbol             |-> Placed(10, 8),
                     size               |-> Placed(18, 4),
                     price              |-> Placed(22, 8),
                     tradeId            |-> Placed(30, 8) ],
         sent  |-> Placed(1, 37) ] >>

(* Trade Break Message writes every byte where the model places it, and reads it from there *)
LayoutTradeBreakMessage ==
    \A at \in DOMAIN LaidTradeBreakMessage :
        LET laid == LaidTradeBreakMessage[at]
            read == DecodeTradeBreakMessage(laid.sent)
        IN  /\ EncodeTradeBreakMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clear Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClearBookMessage ==
    << [ value |-> [ reserved1 |-> Placed(1, 1),
                     timestamp |-> Placed(2, 8),
                     symbol    |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Clear Book Message writes every byte where the model places it, and reads it from there *)
LayoutClearBookMessage ==
    \A at \in DOMAIN LaidClearBookMessage :
        LET laid == LaidClearBookMessage[at]
            read == DecodeClearBookMessage(laid.sent)
        IN  /\ EncodeClearBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotDataMessage ==
    LET first ==
            [ iextpHeader        |-> LaidIextpHeader[1].value,
              iexTpMessageLength |-> 11307,
              iexTpMessageData   |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> LaidIextpHeader[1].sent \o <<12, 0, 43, 44, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> SecurityDirectoryMessageCode, body |-> LaidSecurityDirectoryMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<33, 0, 43, 44, 68>> \o LaidSecurityDirectoryMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<24, 0, 43, 44, 72>> \o LaidTradingStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> RetailLiquidityIndicatorMessageCode, body |-> LaidRetailLiquidityIndicatorMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<20, 0, 43, 44, 73>> \o LaidRetailLiquidityIndicatorMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> OperationalHaltStatusMessageCode, body |-> LaidOperationalHaltStatusMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<20, 0, 43, 44, 79>> \o LaidOperationalHaltStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> ShortSalePriceTestStatusMessageCode, body |-> LaidShortSalePriceTestStatusMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<21, 0, 43, 44, 80>> \o LaidShortSalePriceTestStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> SecurityEventMessageCode, body |-> LaidSecurityEventMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<20, 0, 43, 44, 69>> \o LaidSecurityEventMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<40, 0, 43, 44, 97>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> OrderModifyMessageCode, body |-> LaidOrderModifyMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<40, 0, 43, 44, 77>> \o LaidOrderModifyMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> OrderDeleteMessageCode, body |-> LaidOrderDeleteMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<28, 0, 43, 44, 82>> \o LaidOrderDeleteMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<48, 0, 43, 44, 76>> \o LaidOrderExecutedMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<40, 0, 43, 44, 84>> \o LaidTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> TradeBreakMessageCode, body |-> LaidTradeBreakMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<40, 0, 43, 44, 66>> \o LaidTradeBreakMessage[1].sent ],
       [ value |-> [first EXCEPT !.iexTpMessageData = [tag |-> ClearBookMessageCode, body |-> LaidClearBookMessage[1].value]],
         sent  |-> LaidIextpHeader[1].sent \o <<20, 0, 43, 44, 67>> \o LaidClearBookMessage[1].sent ] >>

(* Snapshot Data Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotDataMessage ==
    \A at \in DOMAIN LaidSnapshotDataMessage :
        LET laid == LaidSnapshotDataMessage[at]
            read == DecodeSnapshotDataMessage(laid.sent)
        IN  /\ EncodeSnapshotDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Snapshot End Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotEndMessage ==
    << [ value |-> [ snapshotSequenceNumber |-> Placed(1, 8) ],
         sent  |-> Placed(1, 8) ] >>

(* Snapshot End Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotEndMessage ==
    \A at \in DOMAIN LaidSnapshotEndMessage :
        LET laid == LaidSnapshotEndMessage[at]
            read == DecodeSnapshotEndMessage(laid.sent)
        IN  /\ EncodeSnapshotEndMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ messageData |-> [tag |-> SnapshotRequestMessageCode, body |-> LaidSnapshotRequestMessage[1].value] ],
         sent  |-> <<57, 0, 114>> \o LaidSnapshotRequestMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> ErrorResponseMessageCode, body |-> LaidErrorResponseMessage[1].value] ],
         sent  |-> <<2, 0, 101>> \o LaidErrorResponseMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> SnapshotStartMessageCode, body |-> LaidSnapshotStartMessage[1].value] ],
         sent  |-> <<9, 0, 115>> \o LaidSnapshotStartMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> SnapshotDataMessageCode, body |-> LaidSnapshotDataMessage[1].value] ],
         sent  |-> <<55, 0, 100>> \o LaidSnapshotDataMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> SnapshotEndMessageCode, body |-> LaidSnapshotEndMessage[1].value] ],
         sent  |-> <<9, 0, 120>> \o LaidSnapshotEndMessage[1].sent ] >>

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
    << [ value |-> [ message |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

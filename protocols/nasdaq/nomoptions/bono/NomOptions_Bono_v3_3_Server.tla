-------------------- MODULE NomOptions_Bono_v3_3_Server --------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Best Of Nasdaq Options v3.3                                    *)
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
(* Note: Sequenced Data Packet fills what is left of the frame Packet      *)
(* Length states, which is what it is read from.                           *)
(*                                                                         *)
(* Note: a Server Soup Bin Tcp Packet that ends the session is the last of *)
(* its Server Packet: nothing may follow it.                               *)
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
(* Debug Packet                                                            *)
(***************************************************************************)

DebugPacket ==
    [ debugText : SampleBytes ]

EncodeDebugPacket(message) ==
    message.debugText

DecodeDebugPacket(bytes) ==
    LET debugText == Ok(bytes, << >>) IN IF ~debugText.ok THEN Fail ELSE
    Ok([ debugText |-> debugText.value ], debugText.rest)

ZeroDebugPacket ==
    [ debugText |-> << >> ]

(* Debug Packet at zero, then each field in turn at the values it is checked at *)
CheckedDebugPacket ==
    { ZeroDebugPacket }
        \cup { [ZeroDebugPacket EXCEPT !.debugText = one] : one \in SampleBytes }

(***************************************************************************)
(* Login Accepted Packet: 30 bytes                                         *)
(***************************************************************************)

LoginAcceptedPacket ==
    [ acceptedSession        : Sample(10),
      acceptedSequenceNumber : Sample(20) ]

EncodeLoginAcceptedPacket(message) ==
    message.acceptedSession
        \o message.acceptedSequenceNumber

DecodeLoginAcceptedPacket(bytes) ==
    LET acceptedSession == ReadBytes(bytes, 10) IN IF ~acceptedSession.ok THEN Fail ELSE
    LET acceptedSequenceNumber == ReadBytes(acceptedSession.rest, 20) IN IF ~acceptedSequenceNumber.ok THEN Fail ELSE
    Ok([ acceptedSession        |-> acceptedSession.value,
         acceptedSequenceNumber |-> acceptedSequenceNumber.value ], acceptedSequenceNumber.rest)

ZeroLoginAcceptedPacket ==
    [ acceptedSession        |-> [i \in 1 .. 10 |-> 0],
      acceptedSequenceNumber |-> [i \in 1 .. 20 |-> 0] ]

(* Login Accepted Packet at zero, then each field in turn at the values it is checked at *)
CheckedLoginAcceptedPacket ==
    { ZeroLoginAcceptedPacket }
        \cup { [ZeroLoginAcceptedPacket EXCEPT !.acceptedSession = one] : one \in Sample(10) }
        \cup { [ZeroLoginAcceptedPacket EXCEPT !.acceptedSequenceNumber = one] : one \in Sample(20) }

(***************************************************************************)
(* Login Rejected Packet: 1 bytes                                          *)
(***************************************************************************)

LoginRejectedPacket ==
    [ rejectReasonCode : Sample(1) ]

EncodeLoginRejectedPacket(message) ==
    message.rejectReasonCode

DecodeLoginRejectedPacket(bytes) ==
    LET rejectReasonCode == ReadBytes(bytes, 1) IN IF ~rejectReasonCode.ok THEN Fail ELSE
    Ok([ rejectReasonCode |-> rejectReasonCode.value ], rejectReasonCode.rest)

ZeroLoginRejectedPacket ==
    [ rejectReasonCode |-> [i \in 1 .. 1 |-> 0] ]

(* Login Rejected Packet at zero, then each field in turn at the values it is checked at *)
CheckedLoginRejectedPacket ==
    { ZeroLoginRejectedPacket }
        \cup { [ZeroLoginRejectedPacket EXCEPT !.rejectReasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Timestamp Message: 4 bytes                                              *)
(***************************************************************************)

TimestampMessage ==
    [ second : Sample(4) ]

EncodeTimestampMessage(message) ==
    message.second

DecodeTimestampMessage(bytes) ==
    LET second == ReadBytes(bytes, 4) IN IF ~second.ok THEN Fail ELSE
    Ok([ second |-> second.value ], second.rest)

ZeroTimestampMessage ==
    [ second |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp Message at zero, then each field in turn at the values it is checked at *)
CheckedTimestampMessage ==
    { ZeroTimestampMessage }
        \cup { [ZeroTimestampMessage EXCEPT !.second = one] : one \in Sample(4) }

(***************************************************************************)
(* System Event Message: 7 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ nanoseconds : Sample(4),
      eventCode   : Sample(1),
      version     : Sample(1),
      subVersion  : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.nanoseconds
        \o message.eventCode
        \o message.version
        \o message.subVersion

DecodeSystemEventMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET eventCode == ReadBytes(nanoseconds.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    LET version == ReadBytes(eventCode.rest, 1) IN IF ~version.ok THEN Fail ELSE
    LET subVersion == ReadBytes(version.rest, 1) IN IF ~subVersion.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         eventCode   |-> eventCode.value,
         version     |-> version.value,
         subVersion  |-> subVersion.value ], subVersion.rest)

ZeroSystemEventMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      eventCode   |-> [i \in 1 .. 1 |-> 0],
      version     |-> [i \in 1 .. 1 |-> 0],
      subVersion  |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.subVersion = one] : one \in Sample(1) }

(***************************************************************************)
(* Options Directory Message: 39 bytes                                     *)
(***************************************************************************)

OptionsDirectoryMessage ==
    [ nanoseconds       : Sample(4),
      optionId          : Sample(4),
      securitySymbol    : Sample(6),
      expirationYear    : Sample(1),
      expirationMonth   : Sample(1),
      expirationDay     : Sample(1),
      strikePrice       : Sample(4),
      optionType        : Sample(1),
      source            : Sample(1),
      underlyingSymbol  : Sample(13),
      optionClosingType : Sample(1),
      tradable          : Sample(1),
      mpv               : Sample(1) ]

EncodeOptionsDirectoryMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.securitySymbol
        \o message.expirationYear
        \o message.expirationMonth
        \o message.expirationDay
        \o message.strikePrice
        \o message.optionType
        \o message.source
        \o message.underlyingSymbol
        \o message.optionClosingType
        \o message.tradable
        \o message.mpv

DecodeOptionsDirectoryMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(optionId.rest, 6) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET expirationYear == ReadBytes(securitySymbol.rest, 1) IN IF ~expirationYear.ok THEN Fail ELSE
    LET expirationMonth == ReadBytes(expirationYear.rest, 1) IN IF ~expirationMonth.ok THEN Fail ELSE
    LET expirationDay == ReadBytes(expirationMonth.rest, 1) IN IF ~expirationDay.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(expirationDay.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(strikePrice.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET source == ReadBytes(optionType.rest, 1) IN IF ~source.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(source.rest, 13) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET optionClosingType == ReadBytes(underlyingSymbol.rest, 1) IN IF ~optionClosingType.ok THEN Fail ELSE
    LET tradable == ReadBytes(optionClosingType.rest, 1) IN IF ~tradable.ok THEN Fail ELSE
    LET mpv == ReadBytes(tradable.rest, 1) IN IF ~mpv.ok THEN Fail ELSE
    Ok([ nanoseconds       |-> nanoseconds.value,
         optionId          |-> optionId.value,
         securitySymbol    |-> securitySymbol.value,
         expirationYear    |-> expirationYear.value,
         expirationMonth   |-> expirationMonth.value,
         expirationDay     |-> expirationDay.value,
         strikePrice       |-> strikePrice.value,
         optionType        |-> optionType.value,
         source            |-> source.value,
         underlyingSymbol  |-> underlyingSymbol.value,
         optionClosingType |-> optionClosingType.value,
         tradable          |-> tradable.value,
         mpv               |-> mpv.value ], mpv.rest)

ZeroOptionsDirectoryMessage ==
    [ nanoseconds       |-> [i \in 1 .. 4 |-> 0],
      optionId          |-> [i \in 1 .. 4 |-> 0],
      securitySymbol    |-> [i \in 1 .. 6 |-> 0],
      expirationYear    |-> [i \in 1 .. 1 |-> 0],
      expirationMonth   |-> [i \in 1 .. 1 |-> 0],
      expirationDay     |-> [i \in 1 .. 1 |-> 0],
      strikePrice       |-> [i \in 1 .. 4 |-> 0],
      optionType        |-> [i \in 1 .. 1 |-> 0],
      source            |-> [i \in 1 .. 1 |-> 0],
      underlyingSymbol  |-> [i \in 1 .. 13 |-> 0],
      optionClosingType |-> [i \in 1 .. 1 |-> 0],
      tradable          |-> [i \in 1 .. 1 |-> 0],
      mpv               |-> [i \in 1 .. 1 |-> 0] ]

(* Options Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsDirectoryMessage ==
    { ZeroOptionsDirectoryMessage }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.securitySymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.expirationYear = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.expirationMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.expirationDay = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.source = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(13) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.optionClosingType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.tradable = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.mpv = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Action Message: 9 bytes                                         *)
(***************************************************************************)

TradingActionMessage ==
    [ nanoseconds         : Sample(4),
      optionId            : Sample(4),
      currentTradingState : Sample(1) ]

EncodeTradingActionMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.currentTradingState

DecodeTradingActionMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET currentTradingState == ReadBytes(optionId.rest, 1) IN IF ~currentTradingState.ok THEN Fail ELSE
    Ok([ nanoseconds         |-> nanoseconds.value,
         optionId            |-> optionId.value,
         currentTradingState |-> currentTradingState.value ], currentTradingState.rest)

ZeroTradingActionMessage ==
    [ nanoseconds         |-> [i \in 1 .. 4 |-> 0],
      optionId            |-> [i \in 1 .. 4 |-> 0],
      currentTradingState |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingActionMessage ==
    { ZeroTradingActionMessage }
        \cup { [ZeroTradingActionMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroTradingActionMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroTradingActionMessage EXCEPT !.currentTradingState = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Open Closed Message: 9 bytes                                   *)
(***************************************************************************)

SecurityOpenClosedMessage ==
    [ nanoseconds : Sample(4),
      optionId    : Sample(4),
      openState   : Sample(1) ]

EncodeSecurityOpenClosedMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.openState

DecodeSecurityOpenClosedMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET openState == ReadBytes(optionId.rest, 1) IN IF ~openState.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         optionId    |-> optionId.value,
         openState   |-> openState.value ], openState.rest)

ZeroSecurityOpenClosedMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      optionId    |-> [i \in 1 .. 4 |-> 0],
      openState   |-> [i \in 1 .. 1 |-> 0] ]

(* Security Open Closed Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityOpenClosedMessage ==
    { ZeroSecurityOpenClosedMessage }
        \cup { [ZeroSecurityOpenClosedMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSecurityOpenClosedMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityOpenClosedMessage EXCEPT !.openState = one] : one \in Sample(1) }

(***************************************************************************)
(* Short Best Bid And Ask Update Message: 17 bytes                         *)
(***************************************************************************)

ShortBestBidAndAskUpdateMessage ==
    [ nanoseconds    : Sample(4),
      optionId       : Sample(4),
      quoteCondition : Sample(1),
      bidPrice2      : Sample(2),
      bidSize2       : Sample(2),
      askPrice2      : Sample(2),
      askSize2       : Sample(2) ]

EncodeShortBestBidAndAskUpdateMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.quoteCondition
        \o message.bidPrice2
        \o message.bidSize2
        \o message.askPrice2
        \o message.askSize2

DecodeShortBestBidAndAskUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(optionId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET bidPrice2 == ReadBytes(quoteCondition.rest, 2) IN IF ~bidPrice2.ok THEN Fail ELSE
    LET bidSize2 == ReadBytes(bidPrice2.rest, 2) IN IF ~bidSize2.ok THEN Fail ELSE
    LET askPrice2 == ReadBytes(bidSize2.rest, 2) IN IF ~askPrice2.ok THEN Fail ELSE
    LET askSize2 == ReadBytes(askPrice2.rest, 2) IN IF ~askSize2.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         optionId       |-> optionId.value,
         quoteCondition |-> quoteCondition.value,
         bidPrice2      |-> bidPrice2.value,
         bidSize2       |-> bidSize2.value,
         askPrice2      |-> askPrice2.value,
         askSize2       |-> askSize2.value ], askSize2.rest)

ZeroShortBestBidAndAskUpdateMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      bidPrice2      |-> [i \in 1 .. 2 |-> 0],
      bidSize2       |-> [i \in 1 .. 2 |-> 0],
      askPrice2      |-> [i \in 1 .. 2 |-> 0],
      askSize2       |-> [i \in 1 .. 2 |-> 0] ]

(* Short Best Bid And Ask Update Message at zero, then each field in turn at the values it is checked at *)
CheckedShortBestBidAndAskUpdateMessage ==
    { ZeroShortBestBidAndAskUpdateMessage }
        \cup { [ZeroShortBestBidAndAskUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroShortBestBidAndAskUpdateMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroShortBestBidAndAskUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroShortBestBidAndAskUpdateMessage EXCEPT !.bidPrice2 = one] : one \in Sample(2) }
        \cup { [ZeroShortBestBidAndAskUpdateMessage EXCEPT !.bidSize2 = one] : one \in Sample(2) }
        \cup { [ZeroShortBestBidAndAskUpdateMessage EXCEPT !.askPrice2 = one] : one \in Sample(2) }
        \cup { [ZeroShortBestBidAndAskUpdateMessage EXCEPT !.askSize2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Long Best Bid And Ask Update Message: 25 bytes                          *)
(***************************************************************************)

LongBestBidAndAskUpdateMessage ==
    [ nanoseconds    : Sample(4),
      optionId       : Sample(4),
      quoteCondition : Sample(1),
      bidPrice4      : Sample(4),
      bidSize4       : Sample(4),
      askPrice4      : Sample(4),
      askSize4       : Sample(4) ]

EncodeLongBestBidAndAskUpdateMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.quoteCondition
        \o message.bidPrice4
        \o message.bidSize4
        \o message.askPrice4
        \o message.askSize4

DecodeLongBestBidAndAskUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(optionId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET bidPrice4 == ReadBytes(quoteCondition.rest, 4) IN IF ~bidPrice4.ok THEN Fail ELSE
    LET bidSize4 == ReadBytes(bidPrice4.rest, 4) IN IF ~bidSize4.ok THEN Fail ELSE
    LET askPrice4 == ReadBytes(bidSize4.rest, 4) IN IF ~askPrice4.ok THEN Fail ELSE
    LET askSize4 == ReadBytes(askPrice4.rest, 4) IN IF ~askSize4.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         optionId       |-> optionId.value,
         quoteCondition |-> quoteCondition.value,
         bidPrice4      |-> bidPrice4.value,
         bidSize4       |-> bidSize4.value,
         askPrice4      |-> askPrice4.value,
         askSize4       |-> askSize4.value ], askSize4.rest)

ZeroLongBestBidAndAskUpdateMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      bidPrice4      |-> [i \in 1 .. 4 |-> 0],
      bidSize4       |-> [i \in 1 .. 4 |-> 0],
      askPrice4      |-> [i \in 1 .. 4 |-> 0],
      askSize4       |-> [i \in 1 .. 4 |-> 0] ]

(* Long Best Bid And Ask Update Message at zero, then each field in turn at the values it is checked at *)
CheckedLongBestBidAndAskUpdateMessage ==
    { ZeroLongBestBidAndAskUpdateMessage }
        \cup { [ZeroLongBestBidAndAskUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidAndAskUpdateMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidAndAskUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroLongBestBidAndAskUpdateMessage EXCEPT !.bidPrice4 = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidAndAskUpdateMessage EXCEPT !.bidSize4 = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidAndAskUpdateMessage EXCEPT !.askPrice4 = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidAndAskUpdateMessage EXCEPT !.askSize4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Short Best Ask Update Message: 13 bytes                                 *)
(***************************************************************************)

ShortBestAskUpdateMessage ==
    [ nanoseconds    : Sample(4),
      optionId       : Sample(4),
      quoteCondition : Sample(1),
      price2         : Sample(2),
      size2          : Sample(2) ]

EncodeShortBestAskUpdateMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.quoteCondition
        \o message.price2
        \o message.size2

DecodeShortBestAskUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(optionId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET price2 == ReadBytes(quoteCondition.rest, 2) IN IF ~price2.ok THEN Fail ELSE
    LET size2 == ReadBytes(price2.rest, 2) IN IF ~size2.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         optionId       |-> optionId.value,
         quoteCondition |-> quoteCondition.value,
         price2         |-> price2.value,
         size2          |-> size2.value ], size2.rest)

ZeroShortBestAskUpdateMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      price2         |-> [i \in 1 .. 2 |-> 0],
      size2          |-> [i \in 1 .. 2 |-> 0] ]

(* Short Best Ask Update Message at zero, then each field in turn at the values it is checked at *)
CheckedShortBestAskUpdateMessage ==
    { ZeroShortBestAskUpdateMessage }
        \cup { [ZeroShortBestAskUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroShortBestAskUpdateMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroShortBestAskUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroShortBestAskUpdateMessage EXCEPT !.price2 = one] : one \in Sample(2) }
        \cup { [ZeroShortBestAskUpdateMessage EXCEPT !.size2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Short Best Bid Update Message: 13 bytes                                 *)
(***************************************************************************)

ShortBestBidUpdateMessage ==
    [ nanoseconds    : Sample(4),
      optionId       : Sample(4),
      quoteCondition : Sample(1),
      price2         : Sample(2),
      size2          : Sample(2) ]

EncodeShortBestBidUpdateMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.quoteCondition
        \o message.price2
        \o message.size2

DecodeShortBestBidUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(optionId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET price2 == ReadBytes(quoteCondition.rest, 2) IN IF ~price2.ok THEN Fail ELSE
    LET size2 == ReadBytes(price2.rest, 2) IN IF ~size2.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         optionId       |-> optionId.value,
         quoteCondition |-> quoteCondition.value,
         price2         |-> price2.value,
         size2          |-> size2.value ], size2.rest)

ZeroShortBestBidUpdateMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      price2         |-> [i \in 1 .. 2 |-> 0],
      size2          |-> [i \in 1 .. 2 |-> 0] ]

(* Short Best Bid Update Message at zero, then each field in turn at the values it is checked at *)
CheckedShortBestBidUpdateMessage ==
    { ZeroShortBestBidUpdateMessage }
        \cup { [ZeroShortBestBidUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroShortBestBidUpdateMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroShortBestBidUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroShortBestBidUpdateMessage EXCEPT !.price2 = one] : one \in Sample(2) }
        \cup { [ZeroShortBestBidUpdateMessage EXCEPT !.size2 = one] : one \in Sample(2) }

(***************************************************************************)
(* Long Best Ask Update Message: 17 bytes                                  *)
(***************************************************************************)

LongBestAskUpdateMessage ==
    [ nanoseconds    : Sample(4),
      optionId       : Sample(4),
      quoteCondition : Sample(1),
      price4         : Sample(4),
      size4          : Sample(4) ]

EncodeLongBestAskUpdateMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.quoteCondition
        \o message.price4
        \o message.size4

DecodeLongBestAskUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(optionId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET price4 == ReadBytes(quoteCondition.rest, 4) IN IF ~price4.ok THEN Fail ELSE
    LET size4 == ReadBytes(price4.rest, 4) IN IF ~size4.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         optionId       |-> optionId.value,
         quoteCondition |-> quoteCondition.value,
         price4         |-> price4.value,
         size4          |-> size4.value ], size4.rest)

ZeroLongBestAskUpdateMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      price4         |-> [i \in 1 .. 4 |-> 0],
      size4          |-> [i \in 1 .. 4 |-> 0] ]

(* Long Best Ask Update Message at zero, then each field in turn at the values it is checked at *)
CheckedLongBestAskUpdateMessage ==
    { ZeroLongBestAskUpdateMessage }
        \cup { [ZeroLongBestAskUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroLongBestAskUpdateMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroLongBestAskUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroLongBestAskUpdateMessage EXCEPT !.price4 = one] : one \in Sample(4) }
        \cup { [ZeroLongBestAskUpdateMessage EXCEPT !.size4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Long Best Bid Update Message: 17 bytes                                  *)
(***************************************************************************)

LongBestBidUpdateMessage ==
    [ nanoseconds    : Sample(4),
      optionId       : Sample(4),
      quoteCondition : Sample(1),
      price4         : Sample(4),
      size4          : Sample(4) ]

EncodeLongBestBidUpdateMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.quoteCondition
        \o message.price4
        \o message.size4

DecodeLongBestBidUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(optionId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET price4 == ReadBytes(quoteCondition.rest, 4) IN IF ~price4.ok THEN Fail ELSE
    LET size4 == ReadBytes(price4.rest, 4) IN IF ~size4.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         optionId       |-> optionId.value,
         quoteCondition |-> quoteCondition.value,
         price4         |-> price4.value,
         size4          |-> size4.value ], size4.rest)

ZeroLongBestBidUpdateMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      price4         |-> [i \in 1 .. 4 |-> 0],
      size4          |-> [i \in 1 .. 4 |-> 0] ]

(* Long Best Bid Update Message at zero, then each field in turn at the values it is checked at *)
CheckedLongBestBidUpdateMessage ==
    { ZeroLongBestBidUpdateMessage }
        \cup { [ZeroLongBestBidUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidUpdateMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroLongBestBidUpdateMessage EXCEPT !.price4 = one] : one \in Sample(4) }
        \cup { [ZeroLongBestBidUpdateMessage EXCEPT !.size4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Report Message: 21 bytes                                          *)
(***************************************************************************)

TradeReportMessage ==
    [ nanoseconds    : Sample(4),
      optionId       : Sample(4),
      crossId        : Sample(4),
      tradeCondition : Sample(1),
      price4         : Sample(4),
      volume         : Sample(4) ]

EncodeTradeReportMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.crossId
        \o message.tradeCondition
        \o message.price4
        \o message.volume

DecodeTradeReportMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET crossId == ReadBytes(optionId.rest, 4) IN IF ~crossId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(crossId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET price4 == ReadBytes(tradeCondition.rest, 4) IN IF ~price4.ok THEN Fail ELSE
    LET volume == ReadBytes(price4.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         optionId       |-> optionId.value,
         crossId        |-> crossId.value,
         tradeCondition |-> tradeCondition.value,
         price4         |-> price4.value,
         volume         |-> volume.value ], volume.rest)

ZeroTradeReportMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      crossId        |-> [i \in 1 .. 4 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0],
      price4         |-> [i \in 1 .. 4 |-> 0],
      volume         |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.crossId = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.price4 = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Broken Trade Report Message: 20 bytes                                   *)
(***************************************************************************)

BrokenTradeReportMessage ==
    [ nanoseconds     : Sample(4),
      optionId        : Sample(4),
      originalCrossId : Sample(4),
      originalPrice   : Sample(4),
      originalVolume  : Sample(4) ]

EncodeBrokenTradeReportMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.originalCrossId
        \o message.originalPrice
        \o message.originalVolume

DecodeBrokenTradeReportMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET originalCrossId == ReadBytes(optionId.rest, 4) IN IF ~originalCrossId.ok THEN Fail ELSE
    LET originalPrice == ReadBytes(originalCrossId.rest, 4) IN IF ~originalPrice.ok THEN Fail ELSE
    LET originalVolume == ReadBytes(originalPrice.rest, 4) IN IF ~originalVolume.ok THEN Fail ELSE
    Ok([ nanoseconds     |-> nanoseconds.value,
         optionId        |-> optionId.value,
         originalCrossId |-> originalCrossId.value,
         originalPrice   |-> originalPrice.value,
         originalVolume  |-> originalVolume.value ], originalVolume.rest)

ZeroBrokenTradeReportMessage ==
    [ nanoseconds     |-> [i \in 1 .. 4 |-> 0],
      optionId        |-> [i \in 1 .. 4 |-> 0],
      originalCrossId |-> [i \in 1 .. 4 |-> 0],
      originalPrice   |-> [i \in 1 .. 4 |-> 0],
      originalVolume  |-> [i \in 1 .. 4 |-> 0] ]

(* Broken Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeReportMessage ==
    { ZeroBrokenTradeReportMessage }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.originalCrossId = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.originalPrice = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.originalVolume = one] : one \in Sample(4) }

(***************************************************************************)
(* End Of Replay Sequence Message: 20 bytes                                *)
(***************************************************************************)

EndOfReplaySequenceMessage ==
    [ endOfReplaySequenceNumber : Sample(20) ]

EncodeEndOfReplaySequenceMessage(message) ==
    message.endOfReplaySequenceNumber

DecodeEndOfReplaySequenceMessage(bytes) ==
    LET endOfReplaySequenceNumber == ReadBytes(bytes, 20) IN IF ~endOfReplaySequenceNumber.ok THEN Fail ELSE
    Ok([ endOfReplaySequenceNumber |-> endOfReplaySequenceNumber.value ], endOfReplaySequenceNumber.rest)

ZeroEndOfReplaySequenceMessage ==
    [ endOfReplaySequenceNumber |-> [i \in 1 .. 20 |-> 0] ]

(* End Of Replay Sequence Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfReplaySequenceMessage ==
    { ZeroEndOfReplaySequenceMessage }
        \cup { [ZeroEndOfReplaySequenceMessage EXCEPT !.endOfReplaySequenceNumber = one] : one \in Sample(20) }

(***************************************************************************)
(* Sequenced Message, selected by Sequenced Message Type                   *)
(***************************************************************************)

TimestampMessageCode == 84  \* "T"
SystemEventMessageCode == 83  \* "S"
OptionsDirectoryMessageCode == 68  \* "D"
TradingActionMessageCode == 72  \* "H"
SecurityOpenClosedMessageCode == 79  \* "O"
ShortBestBidAndAskUpdateMessageCode == 113  \* "q"
LongBestBidAndAskUpdateMessageCode == 81  \* "Q"
ShortBestAskUpdateMessageCode == 97  \* "a"
ShortBestBidUpdateMessageCode == 98  \* "b"
LongBestAskUpdateMessageCode == 65  \* "A"
LongBestBidUpdateMessageCode == 66  \* "B"
TradeReportMessageCode == 82  \* "R"
BrokenTradeReportMessageCode == 88  \* "X"
EndOfReplaySequenceMessageCode == 77  \* "M"

SequencedMessage ==
    [ tag : {TimestampMessageCode}, body : TimestampMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {OptionsDirectoryMessageCode}, body : OptionsDirectoryMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {SecurityOpenClosedMessageCode}, body : SecurityOpenClosedMessage ]
        \cup [ tag : {ShortBestBidAndAskUpdateMessageCode}, body : ShortBestBidAndAskUpdateMessage ]
        \cup [ tag : {LongBestBidAndAskUpdateMessageCode}, body : LongBestBidAndAskUpdateMessage ]
        \cup [ tag : {ShortBestAskUpdateMessageCode}, body : ShortBestAskUpdateMessage ]
        \cup [ tag : {ShortBestBidUpdateMessageCode}, body : ShortBestBidUpdateMessage ]
        \cup [ tag : {LongBestAskUpdateMessageCode}, body : LongBestAskUpdateMessage ]
        \cup [ tag : {LongBestBidUpdateMessageCode}, body : LongBestBidUpdateMessage ]
        \cup [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {BrokenTradeReportMessageCode}, body : BrokenTradeReportMessage ]
        \cup [ tag : {EndOfReplaySequenceMessageCode}, body : EndOfReplaySequenceMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = TimestampMessageCode -> EncodeTimestampMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = OptionsDirectoryMessageCode -> EncodeOptionsDirectoryMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = SecurityOpenClosedMessageCode -> EncodeSecurityOpenClosedMessage(message.body)
      [] message.tag = ShortBestBidAndAskUpdateMessageCode -> EncodeShortBestBidAndAskUpdateMessage(message.body)
      [] message.tag = LongBestBidAndAskUpdateMessageCode -> EncodeLongBestBidAndAskUpdateMessage(message.body)
      [] message.tag = ShortBestAskUpdateMessageCode -> EncodeShortBestAskUpdateMessage(message.body)
      [] message.tag = ShortBestBidUpdateMessageCode -> EncodeShortBestBidUpdateMessage(message.body)
      [] message.tag = LongBestAskUpdateMessageCode -> EncodeLongBestAskUpdateMessage(message.body)
      [] message.tag = LongBestBidUpdateMessageCode -> EncodeLongBestBidUpdateMessage(message.body)
      [] message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = BrokenTradeReportMessageCode -> EncodeBrokenTradeReportMessage(message.body)
      [] message.tag = EndOfReplaySequenceMessageCode -> EncodeEndOfReplaySequenceMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = TimestampMessageCode -> DecodeTimestampMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = OptionsDirectoryMessageCode -> DecodeOptionsDirectoryMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = SecurityOpenClosedMessageCode -> DecodeSecurityOpenClosedMessage(bytes)
              [] tag = ShortBestBidAndAskUpdateMessageCode -> DecodeShortBestBidAndAskUpdateMessage(bytes)
              [] tag = LongBestBidAndAskUpdateMessageCode -> DecodeLongBestBidAndAskUpdateMessage(bytes)
              [] tag = ShortBestAskUpdateMessageCode -> DecodeShortBestAskUpdateMessage(bytes)
              [] tag = ShortBestBidUpdateMessageCode -> DecodeShortBestBidUpdateMessage(bytes)
              [] tag = LongBestAskUpdateMessageCode -> DecodeLongBestAskUpdateMessage(bytes)
              [] tag = LongBestBidUpdateMessageCode -> DecodeLongBestBidUpdateMessage(bytes)
              [] tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = BrokenTradeReportMessageCode -> DecodeBrokenTradeReportMessage(bytes)
              [] tag = EndOfReplaySequenceMessageCode -> DecodeEndOfReplaySequenceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> TimestampMessageCode, body |-> ZeroTimestampMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> TimestampMessageCode, body |-> one] : one \in CheckedTimestampMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> OptionsDirectoryMessageCode, body |-> one] : one \in CheckedOptionsDirectoryMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> SecurityOpenClosedMessageCode, body |-> one] : one \in CheckedSecurityOpenClosedMessage }
        \cup { [tag |-> ShortBestBidAndAskUpdateMessageCode, body |-> one] : one \in CheckedShortBestBidAndAskUpdateMessage }
        \cup { [tag |-> LongBestBidAndAskUpdateMessageCode, body |-> one] : one \in CheckedLongBestBidAndAskUpdateMessage }
        \cup { [tag |-> ShortBestAskUpdateMessageCode, body |-> one] : one \in CheckedShortBestAskUpdateMessage }
        \cup { [tag |-> ShortBestBidUpdateMessageCode, body |-> one] : one \in CheckedShortBestBidUpdateMessage }
        \cup { [tag |-> LongBestAskUpdateMessageCode, body |-> one] : one \in CheckedLongBestAskUpdateMessage }
        \cup { [tag |-> LongBestBidUpdateMessageCode, body |-> one] : one \in CheckedLongBestBidUpdateMessage }
        \cup { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> BrokenTradeReportMessageCode, body |-> one] : one \in CheckedBrokenTradeReportMessage }
        \cup { [tag |-> EndOfReplaySequenceMessageCode, body |-> one] : one \in CheckedEndOfReplaySequenceMessage }

(***************************************************************************)
(* Sequenced Data Packet                                                   *)
(***************************************************************************)

SequencedDataPacket ==
    [ sequencedMessage : SequencedMessage ]

EncodeSequencedDataPacket(message) ==
    EncodeUIntBE(message.sequencedMessage.tag, 1)
        \o EncodeSequencedMessage(message.sequencedMessage)

DecodeSequencedDataPacket(bytes) ==
    LET sequencedMessageType == ReadUIntBE(bytes, 1) IN IF ~sequencedMessageType.ok THEN Fail ELSE
    LET sequencedMessage == DecodeSequencedMessage(sequencedMessageType.value, sequencedMessageType.rest) IN IF ~sequencedMessage.ok THEN Fail ELSE
    Ok([ sequencedMessage |-> sequencedMessage.value ], sequencedMessage.rest)

ZeroSequencedDataPacket ==
    [ sequencedMessage |-> ZeroSequencedMessage ]

(* Sequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedSequencedDataPacket ==
    { ZeroSequencedDataPacket }
        \cup { [ZeroSequencedDataPacket EXCEPT !.sequencedMessage = one] : one \in CheckedSequencedMessage }

(***************************************************************************)
(* Server Payload, selected by Server Packet Type                          *)
(***************************************************************************)

DebugPacketCode == 43  \* "+"
LoginAcceptedPacketCode == 65  \* "A"
LoginRejectedPacketCode == 74  \* "J"
SequencedDataPacketCode == 83  \* "S"
ServerHeartbeatPacketCode == 72  \* "H"
EndOfSessionPacketCode == 90  \* "Z"

ServerPayload ==
    [ tag : {DebugPacketCode}, body : DebugPacket ]
        \cup [ tag : {LoginAcceptedPacketCode}, body : LoginAcceptedPacket ]
        \cup [ tag : {LoginRejectedPacketCode}, body : LoginRejectedPacket ]
        \cup [ tag : {SequencedDataPacketCode}, body : SequencedDataPacket ]
        \cup [ tag : {ServerHeartbeatPacketCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {EndOfSessionPacketCode}, body : {[empty |-> 0]} ]

EncodeServerPayload(message) ==
    CASE message.tag = DebugPacketCode -> EncodeDebugPacket(message.body)
      [] message.tag = LoginAcceptedPacketCode -> EncodeLoginAcceptedPacket(message.body)
      [] message.tag = LoginRejectedPacketCode -> EncodeLoginRejectedPacket(message.body)
      [] message.tag = SequencedDataPacketCode -> EncodeSequencedDataPacket(message.body)
      [] message.tag = ServerHeartbeatPacketCode -> << >>
      [] message.tag = EndOfSessionPacketCode -> << >>

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = DebugPacketCode -> DecodeDebugPacket(bytes)
              [] tag = LoginAcceptedPacketCode -> DecodeLoginAcceptedPacket(bytes)
              [] tag = LoginRejectedPacketCode -> DecodeLoginRejectedPacket(bytes)
              [] tag = SequencedDataPacketCode -> DecodeSequencedDataPacket(bytes)
              [] tag = ServerHeartbeatPacketCode -> Ok([empty |-> 0], bytes)
              [] tag = EndOfSessionPacketCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> DebugPacketCode, body |-> one] : one \in CheckedDebugPacket }
        \cup { [tag |-> LoginAcceptedPacketCode, body |-> one] : one \in CheckedLoginAcceptedPacket }
        \cup { [tag |-> LoginRejectedPacketCode, body |-> one] : one \in CheckedLoginRejectedPacket }
        \cup { [tag |-> SequencedDataPacketCode, body |-> one] : one \in CheckedSequencedDataPacket }
        \cup { [tag |-> ServerHeartbeatPacketCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> EndOfSessionPacketCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Server Soup Bin Tcp Packet, framed by Packet Length                     *)
(***************************************************************************)

ServerSoupBinTcpPacket ==
    [ serverPayload : ServerPayload ]

EncodeServerSoupBinTcpPacketBody(message) ==
    EncodeUIntBE(message.serverPayload.tag, 1)
        \o EncodeServerPayload(message.serverPayload)

(* Packet Length counts the bytes it frames, so it is written from them *)
EncodeServerSoupBinTcpPacket(message) ==
    LET body == EncodeServerSoupBinTcpPacketBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeServerSoupBinTcpPacketBody(bytes) ==
    LET serverPacketType == ReadUIntBE(bytes, 1) IN IF ~serverPacketType.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(serverPacketType.value, serverPacketType.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ serverPayload |-> serverPayload.value ], serverPayload.rest)

DecodeServerSoupBinTcpPacket(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeServerSoupBinTcpPacketBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroServerSoupBinTcpPacket ==
    [ serverPayload |-> ZeroServerPayload ]

(* Server Soup Bin Tcp Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerSoupBinTcpPacket ==
    { ZeroServerSoupBinTcpPacket }
        \cup { [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

(* Does a Server Soup Bin Tcp Packet end the session? Nothing may follow one that does *)
EndsSessionServerSoupBinTcpPacket(message) == message.serverPayload.tag \in {EndOfSessionPacketCode}

(* A run of Server Soup Bin Tcp Packet, written one after another *)
RECURSIVE EncodeServerSoupBinTcpPacketList(_)
EncodeServerSoupBinTcpPacketList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerSoupBinTcpPacket(Head(messages)) \o EncodeServerSoupBinTcpPacketList(Tail(messages))

(* As many Server Soup Bin Tcp Packet as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
(* Only the last of them may end the session, so one that does with bytes left fails *)
RECURSIVE ReadServerSoupBinTcpPacketAll(_)
ReadServerSoupBinTcpPacketAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerSoupBinTcpPacket(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE IF EndsSessionServerSoupBinTcpPacket(one.value) /\ one.rest # << >> THEN Fail
             ELSE LET more == ReadServerSoupBinTcpPacketAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Soup Bin Tcp Packet of each kind, for the lists that carry them *)
OneServerSoupBinTcpPacket ==
    { [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> LoginAcceptedPacketCode, body |-> ZeroLoginAcceptedPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> LoginRejectedPacketCode, body |-> ZeroLoginRejectedPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> SequencedDataPacketCode, body |-> ZeroSequencedDataPacket]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> ServerHeartbeatPacketCode, body |-> [empty |-> 0]]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> EndOfSessionPacketCode, body |-> [empty |-> 0]]] }

(* The runs of Server Soup Bin Tcp Packet checked: none, one, two of a kind and each kind followed by *)
(* another, keeping those in which only the last may end the session *)
SampleServerSoupBinTcpPacketLists ==
    { run \in SampleLists(OneServerSoupBinTcpPacket) \cup { <<one, other>> : one \in OneServerSoupBinTcpPacket, other \in OneServerSoupBinTcpPacket } :
          \A at \in 1 .. Len(run) - 1 : ~EndsSessionServerSoupBinTcpPacket(run[at]) }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverSoupBinTcpPacket : SampleServerSoupBinTcpPacketLists ]

EncodeServerPacket(message) ==
    EncodeServerSoupBinTcpPacketList(message.serverSoupBinTcpPacket)

DecodeServerPacket(bytes) ==
    LET serverSoupBinTcpPacket == ReadServerSoupBinTcpPacketAll(bytes) IN IF ~serverSoupBinTcpPacket.ok THEN Fail ELSE
    Ok([ serverSoupBinTcpPacket |-> serverSoupBinTcpPacket.value ], serverSoupBinTcpPacket.rest)

ZeroServerPacket ==
    [ serverSoupBinTcpPacket |-> << >> ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverSoupBinTcpPacket = one] : one \in SampleServerSoupBinTcpPacketLists }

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

(* Every Debug Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripDebugPacket ==
    \A message \in CheckedDebugPacket :
        LET read == DecodeDebugPacket(EncodeDebugPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Accepted Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginAcceptedPacket ==
    \A message \in CheckedLoginAcceptedPacket :
        LET read == DecodeLoginAcceptedPacket(EncodeLoginAcceptedPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Rejected Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginRejectedPacket ==
    \A message \in CheckedLoginRejectedPacket :
        LET read == DecodeLoginRejectedPacket(EncodeLoginRejectedPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timestamp Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestampMessage ==
    \A message \in CheckedTimestampMessage :
        LET read == DecodeTimestampMessage(EncodeTimestampMessage(message))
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

(* Every Options Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsDirectoryMessage ==
    \A message \in CheckedOptionsDirectoryMessage :
        LET read == DecodeOptionsDirectoryMessage(EncodeOptionsDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingActionMessage ==
    \A message \in CheckedTradingActionMessage :
        LET read == DecodeTradingActionMessage(EncodeTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Open Closed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityOpenClosedMessage ==
    \A message \in CheckedSecurityOpenClosedMessage :
        LET read == DecodeSecurityOpenClosedMessage(EncodeSecurityOpenClosedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Best Bid And Ask Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripShortBestBidAndAskUpdateMessage ==
    \A message \in CheckedShortBestBidAndAskUpdateMessage :
        LET read == DecodeShortBestBidAndAskUpdateMessage(EncodeShortBestBidAndAskUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Best Bid And Ask Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongBestBidAndAskUpdateMessage ==
    \A message \in CheckedLongBestBidAndAskUpdateMessage :
        LET read == DecodeLongBestBidAndAskUpdateMessage(EncodeLongBestBidAndAskUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Best Ask Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripShortBestAskUpdateMessage ==
    \A message \in CheckedShortBestAskUpdateMessage :
        LET read == DecodeShortBestAskUpdateMessage(EncodeShortBestAskUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Best Bid Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripShortBestBidUpdateMessage ==
    \A message \in CheckedShortBestBidUpdateMessage :
        LET read == DecodeShortBestBidUpdateMessage(EncodeShortBestBidUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Best Ask Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongBestAskUpdateMessage ==
    \A message \in CheckedLongBestAskUpdateMessage :
        LET read == DecodeLongBestAskUpdateMessage(EncodeLongBestAskUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Best Bid Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongBestBidUpdateMessage ==
    \A message \in CheckedLongBestBidUpdateMessage :
        LET read == DecodeLongBestBidUpdateMessage(EncodeLongBestBidUpdateMessage(message))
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

(* Every Broken Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenTradeReportMessage ==
    \A message \in CheckedBrokenTradeReportMessage :
        LET read == DecodeBrokenTradeReportMessage(EncodeBrokenTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Replay Sequence Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfReplaySequenceMessage ==
    \A message \in CheckedEndOfReplaySequenceMessage :
        LET read == DecodeEndOfReplaySequenceMessage(EncodeEndOfReplaySequenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequenced Data Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedDataPacket ==
    \A message \in CheckedSequencedDataPacket :
        LET read == DecodeSequencedDataPacket(EncodeSequencedDataPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Soup Bin Tcp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripServerSoupBinTcpPacket ==
    \A message \in CheckedServerSoupBinTcpPacket :
        LET read == DecodeServerSoupBinTcpPacket(EncodeServerSoupBinTcpPacket(message))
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

(* A Sequenced Message is selected by the Sequenced Message Type it is written under *)
SelectsSequencedMessage ==
    \A message \in CheckedSequencedMessage :
        LET sent == EncodeSequencedMessage(message)
            read == DecodeSequencedMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Server Payload is selected by the Server Packet Type it is written under *)
SelectsServerPayload ==
    \A message \in CheckedServerPayload :
        LET sent == EncodeServerPayload(message)
            read == DecodeServerPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Packet Length is written from the bytes it frames *)
FramesServerSoupBinTcpPacket ==
    \A message \in CheckedServerSoupBinTcpPacket :
        LET bytes == EncodeServerSoupBinTcpPacket(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

(* A Server Soup Bin Tcp Packet that ends the session is the last of its Server Packet: a run with one after it does not decode *)
EndsSessionLastServerSoupBinTcpPacket ==
    \A last \in { one \in OneServerSoupBinTcpPacket : EndsSessionServerSoupBinTcpPacket(one) } :
        \A after \in OneServerSoupBinTcpPacket :
            ~ReadServerSoupBinTcpPacketAll(EncodeServerSoupBinTcpPacketList(<<last, after>>)).ok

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

(* Debug Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidDebugPacket ==
    << [ value |-> [ debugText |-> Placed(1, 3) ],
         sent  |-> Placed(1, 3) ] >>

(* Debug Packet writes every byte where the model places it, and reads it from there *)
LayoutDebugPacket ==
    \A at \in DOMAIN LaidDebugPacket :
        LET laid == LaidDebugPacket[at]
            read == DecodeDebugPacket(laid.sent)
        IN  /\ EncodeDebugPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Accepted Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginAcceptedPacket ==
    << [ value |-> [ acceptedSession        |-> Placed(1, 10),
                     acceptedSequenceNumber |-> Placed(11, 20) ],
         sent  |-> Placed(1, 30) ] >>

(* Login Accepted Packet writes every byte where the model places it, and reads it from there *)
LayoutLoginAcceptedPacket ==
    \A at \in DOMAIN LaidLoginAcceptedPacket :
        LET laid == LaidLoginAcceptedPacket[at]
            read == DecodeLoginAcceptedPacket(laid.sent)
        IN  /\ EncodeLoginAcceptedPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Rejected Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginRejectedPacket ==
    << [ value |-> [ rejectReasonCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Rejected Packet writes every byte where the model places it, and reads it from there *)
LayoutLoginRejectedPacket ==
    \A at \in DOMAIN LaidLoginRejectedPacket :
        LET laid == LaidLoginRejectedPacket[at]
            read == DecodeLoginRejectedPacket(laid.sent)
        IN  /\ EncodeLoginRejectedPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timestamp Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestampMessage ==
    << [ value |-> [ second |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Timestamp Message writes every byte where the model places it, and reads it from there *)
LayoutTimestampMessage ==
    \A at \in DOMAIN LaidTimestampMessage :
        LET laid == LaidTimestampMessage[at]
            read == DecodeTimestampMessage(laid.sent)
        IN  /\ EncodeTimestampMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     eventCode   |-> Placed(5, 1),
                     version     |-> Placed(6, 1),
                     subVersion  |-> Placed(7, 1) ],
         sent  |-> Placed(1, 7) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsDirectoryMessage ==
    << [ value |-> [ nanoseconds       |-> Placed(1, 4),
                     optionId          |-> Placed(5, 4),
                     securitySymbol    |-> Placed(9, 6),
                     expirationYear    |-> Placed(15, 1),
                     expirationMonth   |-> Placed(16, 1),
                     expirationDay     |-> Placed(17, 1),
                     strikePrice       |-> Placed(18, 4),
                     optionType        |-> Placed(22, 1),
                     source            |-> Placed(23, 1),
                     underlyingSymbol  |-> Placed(24, 13),
                     optionClosingType |-> Placed(37, 1),
                     tradable          |-> Placed(38, 1),
                     mpv               |-> Placed(39, 1) ],
         sent  |-> Placed(1, 39) ] >>

(* Options Directory Message writes every byte where the model places it, and reads it from there *)
LayoutOptionsDirectoryMessage ==
    \A at \in DOMAIN LaidOptionsDirectoryMessage :
        LET laid == LaidOptionsDirectoryMessage[at]
            read == DecodeOptionsDirectoryMessage(laid.sent)
        IN  /\ EncodeOptionsDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingActionMessage ==
    << [ value |-> [ nanoseconds         |-> Placed(1, 4),
                     optionId            |-> Placed(5, 4),
                     currentTradingState |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutTradingActionMessage ==
    \A at \in DOMAIN LaidTradingActionMessage :
        LET laid == LaidTradingActionMessage[at]
            read == DecodeTradingActionMessage(laid.sent)
        IN  /\ EncodeTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Open Closed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityOpenClosedMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     optionId    |-> Placed(5, 4),
                     openState   |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Security Open Closed Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityOpenClosedMessage ==
    \A at \in DOMAIN LaidSecurityOpenClosedMessage :
        LET laid == LaidSecurityOpenClosedMessage[at]
            read == DecodeSecurityOpenClosedMessage(laid.sent)
        IN  /\ EncodeSecurityOpenClosedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Best Bid And Ask Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidShortBestBidAndAskUpdateMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     optionId       |-> Placed(5, 4),
                     quoteCondition |-> Placed(9, 1),
                     bidPrice2      |-> Placed(10, 2),
                     bidSize2       |-> Placed(12, 2),
                     askPrice2      |-> Placed(14, 2),
                     askSize2       |-> Placed(16, 2) ],
         sent  |-> Placed(1, 17) ] >>

(* Short Best Bid And Ask Update Message writes every byte where the model places it, and reads it from there *)
LayoutShortBestBidAndAskUpdateMessage ==
    \A at \in DOMAIN LaidShortBestBidAndAskUpdateMessage :
        LET laid == LaidShortBestBidAndAskUpdateMessage[at]
            read == DecodeShortBestBidAndAskUpdateMessage(laid.sent)
        IN  /\ EncodeShortBestBidAndAskUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Best Bid And Ask Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongBestBidAndAskUpdateMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     optionId       |-> Placed(5, 4),
                     quoteCondition |-> Placed(9, 1),
                     bidPrice4      |-> Placed(10, 4),
                     bidSize4       |-> Placed(14, 4),
                     askPrice4      |-> Placed(18, 4),
                     askSize4       |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Long Best Bid And Ask Update Message writes every byte where the model places it, and reads it from there *)
LayoutLongBestBidAndAskUpdateMessage ==
    \A at \in DOMAIN LaidLongBestBidAndAskUpdateMessage :
        LET laid == LaidLongBestBidAndAskUpdateMessage[at]
            read == DecodeLongBestBidAndAskUpdateMessage(laid.sent)
        IN  /\ EncodeLongBestBidAndAskUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Best Ask Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidShortBestAskUpdateMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     optionId       |-> Placed(5, 4),
                     quoteCondition |-> Placed(9, 1),
                     price2         |-> Placed(10, 2),
                     size2          |-> Placed(12, 2) ],
         sent  |-> Placed(1, 13) ] >>

(* Short Best Ask Update Message writes every byte where the model places it, and reads it from there *)
LayoutShortBestAskUpdateMessage ==
    \A at \in DOMAIN LaidShortBestAskUpdateMessage :
        LET laid == LaidShortBestAskUpdateMessage[at]
            read == DecodeShortBestAskUpdateMessage(laid.sent)
        IN  /\ EncodeShortBestAskUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Best Bid Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidShortBestBidUpdateMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     optionId       |-> Placed(5, 4),
                     quoteCondition |-> Placed(9, 1),
                     price2         |-> Placed(10, 2),
                     size2          |-> Placed(12, 2) ],
         sent  |-> Placed(1, 13) ] >>

(* Short Best Bid Update Message writes every byte where the model places it, and reads it from there *)
LayoutShortBestBidUpdateMessage ==
    \A at \in DOMAIN LaidShortBestBidUpdateMessage :
        LET laid == LaidShortBestBidUpdateMessage[at]
            read == DecodeShortBestBidUpdateMessage(laid.sent)
        IN  /\ EncodeShortBestBidUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Best Ask Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongBestAskUpdateMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     optionId       |-> Placed(5, 4),
                     quoteCondition |-> Placed(9, 1),
                     price4         |-> Placed(10, 4),
                     size4          |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Long Best Ask Update Message writes every byte where the model places it, and reads it from there *)
LayoutLongBestAskUpdateMessage ==
    \A at \in DOMAIN LaidLongBestAskUpdateMessage :
        LET laid == LaidLongBestAskUpdateMessage[at]
            read == DecodeLongBestAskUpdateMessage(laid.sent)
        IN  /\ EncodeLongBestAskUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Best Bid Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongBestBidUpdateMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     optionId       |-> Placed(5, 4),
                     quoteCondition |-> Placed(9, 1),
                     price4         |-> Placed(10, 4),
                     size4          |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Long Best Bid Update Message writes every byte where the model places it, and reads it from there *)
LayoutLongBestBidUpdateMessage ==
    \A at \in DOMAIN LaidLongBestBidUpdateMessage :
        LET laid == LaidLongBestBidUpdateMessage[at]
            read == DecodeLongBestBidUpdateMessage(laid.sent)
        IN  /\ EncodeLongBestBidUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     optionId       |-> Placed(5, 4),
                     crossId        |-> Placed(9, 4),
                     tradeCondition |-> Placed(13, 1),
                     price4         |-> Placed(14, 4),
                     volume         |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessage ==
    \A at \in DOMAIN LaidTradeReportMessage :
        LET laid == LaidTradeReportMessage[at]
            read == DecodeTradeReportMessage(laid.sent)
        IN  /\ EncodeTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenTradeReportMessage ==
    << [ value |-> [ nanoseconds     |-> Placed(1, 4),
                     optionId        |-> Placed(5, 4),
                     originalCrossId |-> Placed(9, 4),
                     originalPrice   |-> Placed(13, 4),
                     originalVolume  |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Broken Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutBrokenTradeReportMessage ==
    \A at \in DOMAIN LaidBrokenTradeReportMessage :
        LET laid == LaidBrokenTradeReportMessage[at]
            read == DecodeBrokenTradeReportMessage(laid.sent)
        IN  /\ EncodeBrokenTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Replay Sequence Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfReplaySequenceMessage ==
    << [ value |-> [ endOfReplaySequenceNumber |-> Placed(1, 20) ],
         sent  |-> Placed(1, 20) ] >>

(* End Of Replay Sequence Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfReplaySequenceMessage ==
    \A at \in DOMAIN LaidEndOfReplaySequenceMessage :
        LET laid == LaidEndOfReplaySequenceMessage[at]
            read == DecodeEndOfReplaySequenceMessage(laid.sent)
        IN  /\ EncodeEndOfReplaySequenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedDataPacket ==
    << [ value |-> [ sequencedMessage |-> [tag |-> TimestampMessageCode, body |-> LaidTimestampMessage[1].value] ],
         sent  |-> <<84>> \o LaidTimestampMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OptionsDirectoryMessageCode, body |-> LaidOptionsDirectoryMessage[1].value] ],
         sent  |-> <<68>> \o LaidOptionsDirectoryMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SecurityOpenClosedMessageCode, body |-> LaidSecurityOpenClosedMessage[1].value] ],
         sent  |-> <<79>> \o LaidSecurityOpenClosedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> ShortBestBidAndAskUpdateMessageCode, body |-> LaidShortBestBidAndAskUpdateMessage[1].value] ],
         sent  |-> <<113>> \o LaidShortBestBidAndAskUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> LongBestBidAndAskUpdateMessageCode, body |-> LaidLongBestBidAndAskUpdateMessage[1].value] ],
         sent  |-> <<81>> \o LaidLongBestBidAndAskUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> ShortBestAskUpdateMessageCode, body |-> LaidShortBestAskUpdateMessage[1].value] ],
         sent  |-> <<97>> \o LaidShortBestAskUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> ShortBestBidUpdateMessageCode, body |-> LaidShortBestBidUpdateMessage[1].value] ],
         sent  |-> <<98>> \o LaidShortBestBidUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> LongBestAskUpdateMessageCode, body |-> LaidLongBestAskUpdateMessage[1].value] ],
         sent  |-> <<65>> \o LaidLongBestAskUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> LongBestBidUpdateMessageCode, body |-> LaidLongBestBidUpdateMessage[1].value] ],
         sent  |-> <<66>> \o LaidLongBestBidUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value] ],
         sent  |-> <<82>> \o LaidTradeReportMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BrokenTradeReportMessageCode, body |-> LaidBrokenTradeReportMessage[1].value] ],
         sent  |-> <<88>> \o LaidBrokenTradeReportMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> EndOfReplaySequenceMessageCode, body |-> LaidEndOfReplaySequenceMessage[1].value] ],
         sent  |-> <<77>> \o LaidEndOfReplaySequenceMessage[1].sent ] >>

(* Sequenced Data Packet writes every byte where the model places it, and reads it from there *)
LayoutSequencedDataPacket ==
    \A at \in DOMAIN LaidSequencedDataPacket :
        LET laid == LaidSequencedDataPacket[at]
            read == DecodeSequencedDataPacket(laid.sent)
        IN  /\ EncodeSequencedDataPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Soup Bin Tcp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerSoupBinTcpPacket ==
    << [ value |-> [ serverPayload |-> [tag |-> DebugPacketCode, body |-> LaidDebugPacket[1].value] ],
         sent  |-> <<0, 4, 43>> \o LaidDebugPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LoginAcceptedPacketCode, body |-> LaidLoginAcceptedPacket[1].value] ],
         sent  |-> <<0, 31, 65>> \o LaidLoginAcceptedPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> LoginRejectedPacketCode, body |-> LaidLoginRejectedPacket[1].value] ],
         sent  |-> <<0, 2, 74>> \o LaidLoginRejectedPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> SequencedDataPacketCode, body |-> LaidSequencedDataPacket[1].value] ],
         sent  |-> <<0, 6, 83>> \o LaidSequencedDataPacket[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerHeartbeatPacketCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 72>> ],
       [ value |-> [ serverPayload |-> [tag |-> EndOfSessionPacketCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 90>> ] >>

(* Server Soup Bin Tcp Packet writes every byte where the model places it, and reads it from there *)
LayoutServerSoupBinTcpPacket ==
    \A at \in DOMAIN LaidServerSoupBinTcpPacket :
        LET laid == LaidServerSoupBinTcpPacket[at]
            read == DecodeServerSoupBinTcpPacket(laid.sent)
        IN  /\ EncodeServerSoupBinTcpPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverSoupBinTcpPacket |-> <<LaidServerSoupBinTcpPacket[1].value, LaidServerSoupBinTcpPacket[2].value>> ],
         sent  |-> LaidServerSoupBinTcpPacket[1].sent \o LaidServerSoupBinTcpPacket[2].sent ] >>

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

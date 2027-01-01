----------- MODULE MrxOptions_SpreadTopOfMarket_Itch_v2_1_Server -----------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) MRX Options Spread Top Of Market v2.1                          *)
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
(* System Event Message: 11 bytes                                          *)
(***************************************************************************)

SystemEventMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(8),
      eventCode      : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         eventCode      |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 8 |-> 0],
      eventCode      |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Leg Information: 25 bytes                                               *)
(***************************************************************************)

LegInformation ==
    [ optionId            : Sample(4),
      securitySymbol      : Sample(8),
      expirationYear      : Sample(1),
      expirationMonth     : Sample(1),
      expirationDay       : Sample(1),
      explicitStrikePrice : Sample(4),
      optionType          : Sample(1),
      side                : Sample(1),
      legRatio            : Sample(4) ]

EncodeLegInformation(message) ==
    message.optionId
        \o message.securitySymbol
        \o message.expirationYear
        \o message.expirationMonth
        \o message.expirationDay
        \o message.explicitStrikePrice
        \o message.optionType
        \o message.side
        \o message.legRatio

DecodeLegInformation(bytes) ==
    LET optionId == ReadBytes(bytes, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(optionId.rest, 8) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET expirationYear == ReadBytes(securitySymbol.rest, 1) IN IF ~expirationYear.ok THEN Fail ELSE
    LET expirationMonth == ReadBytes(expirationYear.rest, 1) IN IF ~expirationMonth.ok THEN Fail ELSE
    LET expirationDay == ReadBytes(expirationMonth.rest, 1) IN IF ~expirationDay.ok THEN Fail ELSE
    LET explicitStrikePrice == ReadBytes(expirationDay.rest, 4) IN IF ~explicitStrikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(explicitStrikePrice.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET side == ReadBytes(optionType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET legRatio == ReadBytes(side.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    Ok([ optionId            |-> optionId.value,
         securitySymbol      |-> securitySymbol.value,
         expirationYear      |-> expirationYear.value,
         expirationMonth     |-> expirationMonth.value,
         expirationDay       |-> expirationDay.value,
         explicitStrikePrice |-> explicitStrikePrice.value,
         optionType          |-> optionType.value,
         side                |-> side.value,
         legRatio            |-> legRatio.value ], legRatio.rest)

ZeroLegInformation ==
    [ optionId            |-> [i \in 1 .. 4 |-> 0],
      securitySymbol      |-> [i \in 1 .. 8 |-> 0],
      expirationYear      |-> [i \in 1 .. 1 |-> 0],
      expirationMonth     |-> [i \in 1 .. 1 |-> 0],
      expirationDay       |-> [i \in 1 .. 1 |-> 0],
      explicitStrikePrice |-> [i \in 1 .. 4 |-> 0],
      optionType          |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      legRatio            |-> [i \in 1 .. 4 |-> 0] ]

(* Leg Information at zero, then each field in turn at the values it is checked at *)
CheckedLegInformation ==
    { ZeroLegInformation }
        \cup { [ZeroLegInformation EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroLegInformation EXCEPT !.securitySymbol = one] : one \in Sample(8) }
        \cup { [ZeroLegInformation EXCEPT !.expirationYear = one] : one \in Sample(1) }
        \cup { [ZeroLegInformation EXCEPT !.expirationMonth = one] : one \in Sample(1) }
        \cup { [ZeroLegInformation EXCEPT !.expirationDay = one] : one \in Sample(1) }
        \cup { [ZeroLegInformation EXCEPT !.explicitStrikePrice = one] : one \in Sample(4) }
        \cup { [ZeroLegInformation EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroLegInformation EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroLegInformation EXCEPT !.legRatio = one] : one \in Sample(4) }

(* A run of Leg Information, written one after another *)
RECURSIVE EncodeLegInformationList(_)
EncodeLegInformationList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegInformation(Head(messages)) \o EncodeLegInformationList(Tail(messages))

(* As many Leg Information as the field that counts them says *)
RECURSIVE ReadLegInformationList(_, _)
ReadLegInformationList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegInformation(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegInformationList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Leg Information of each kind, for the lists that carry them *)
OneLegInformation == { ZeroLegInformation }

(***************************************************************************)
(* Complex Strategy Directory Message                                      *)
(***************************************************************************)

ComplexStrategyDirectoryMessage ==
    [ trackingNumber   : Sample(2),
      timestamp        : Sample(8),
      strategyId       : Sample(4),
      strategyType     : Sample(1),
      underlyingSymbol : Sample(13),
      reserved16       : Sample(16),
      legInformation   : SampleLists(OneLegInformation) ]

EncodeComplexStrategyDirectoryMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.strategyId
        \o message.strategyType
        \o message.underlyingSymbol
        \o message.reserved16
        \o EncodeUIntBE(Len(message.legInformation), 1)
        \o EncodeLegInformationList(message.legInformation)

DecodeComplexStrategyDirectoryMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET strategyId == ReadBytes(timestamp.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET strategyType == ReadBytes(strategyId.rest, 1) IN IF ~strategyType.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(strategyType.rest, 13) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET reserved16 == ReadBytes(underlyingSymbol.rest, 16) IN IF ~reserved16.ok THEN Fail ELSE
    LET numberOfLegs == ReadUIntBE(reserved16.rest, 1) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET legInformation == ReadLegInformationList(numberOfLegs.rest, numberOfLegs.value) IN IF ~legInformation.ok THEN Fail ELSE
    Ok([ trackingNumber   |-> trackingNumber.value,
         timestamp        |-> timestamp.value,
         strategyId       |-> strategyId.value,
         strategyType     |-> strategyType.value,
         underlyingSymbol |-> underlyingSymbol.value,
         reserved16       |-> reserved16.value,
         legInformation   |-> legInformation.value ], legInformation.rest)

ZeroComplexStrategyDirectoryMessage ==
    [ trackingNumber   |-> [i \in 1 .. 2 |-> 0],
      timestamp        |-> [i \in 1 .. 8 |-> 0],
      strategyId       |-> [i \in 1 .. 4 |-> 0],
      strategyType     |-> [i \in 1 .. 1 |-> 0],
      underlyingSymbol |-> [i \in 1 .. 13 |-> 0],
      reserved16       |-> [i \in 1 .. 16 |-> 0],
      legInformation   |-> << >> ]

(* Complex Strategy Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexStrategyDirectoryMessage ==
    { ZeroComplexStrategyDirectoryMessage }
        \cup { [ZeroComplexStrategyDirectoryMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroComplexStrategyDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroComplexStrategyDirectoryMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroComplexStrategyDirectoryMessage EXCEPT !.strategyType = one] : one \in Sample(1) }
        \cup { [ZeroComplexStrategyDirectoryMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(13) }
        \cup { [ZeroComplexStrategyDirectoryMessage EXCEPT !.reserved16 = one] : one \in Sample(16) }
        \cup { [ZeroComplexStrategyDirectoryMessage EXCEPT !.legInformation = one] : one \in SampleLists(OneLegInformation) }

(***************************************************************************)
(* Strategy Trading Action Message: 15 bytes                               *)
(***************************************************************************)

StrategyTradingActionMessage ==
    [ trackingNumber      : Sample(2),
      timestamp           : Sample(8),
      strategyId          : Sample(4),
      currentTradingState : Sample(1) ]

EncodeStrategyTradingActionMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.strategyId
        \o message.currentTradingState

DecodeStrategyTradingActionMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET strategyId == ReadBytes(timestamp.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET currentTradingState == ReadBytes(strategyId.rest, 1) IN IF ~currentTradingState.ok THEN Fail ELSE
    Ok([ trackingNumber      |-> trackingNumber.value,
         timestamp           |-> timestamp.value,
         strategyId          |-> strategyId.value,
         currentTradingState |-> currentTradingState.value ], currentTradingState.rest)

ZeroStrategyTradingActionMessage ==
    [ trackingNumber      |-> [i \in 1 .. 2 |-> 0],
      timestamp           |-> [i \in 1 .. 8 |-> 0],
      strategyId          |-> [i \in 1 .. 4 |-> 0],
      currentTradingState |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyTradingActionMessage ==
    { ZeroStrategyTradingActionMessage }
        \cup { [ZeroStrategyTradingActionMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroStrategyTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradingActionMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyTradingActionMessage EXCEPT !.currentTradingState = one] : one \in Sample(1) }

(***************************************************************************)
(* Strategy Best Bid And Ask Update Message: 71 bytes                      *)
(***************************************************************************)

StrategyBestBidAndAskUpdateMessage ==
    [ trackingNumber    : Sample(2),
      timestamp         : Sample(8),
      strategyId        : Sample(4),
      quoteCondition    : Sample(1),
      bidMarketSize     : Sample(4),
      bidPrice          : Sample(4),
      bidSize           : Sample(4),
      bidCustSize       : Sample(4),
      bidProCustSize    : Sample(4),
      bidDnttSize       : Sample(4),
      bidDnttMarketSize : Sample(4),
      askMarketSize     : Sample(4),
      askPrice          : Sample(4),
      askSize           : Sample(4),
      askCustSize       : Sample(4),
      askProCustSize    : Sample(4),
      askDnttSize       : Sample(4),
      askDnttMarketSize : Sample(4) ]

EncodeStrategyBestBidAndAskUpdateMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.strategyId
        \o message.quoteCondition
        \o message.bidMarketSize
        \o message.bidPrice
        \o message.bidSize
        \o message.bidCustSize
        \o message.bidProCustSize
        \o message.bidDnttSize
        \o message.bidDnttMarketSize
        \o message.askMarketSize
        \o message.askPrice
        \o message.askSize
        \o message.askCustSize
        \o message.askProCustSize
        \o message.askDnttSize
        \o message.askDnttMarketSize

DecodeStrategyBestBidAndAskUpdateMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET strategyId == ReadBytes(timestamp.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(strategyId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET bidMarketSize == ReadBytes(quoteCondition.rest, 4) IN IF ~bidMarketSize.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(bidMarketSize.rest, 4) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPrice.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET bidCustSize == ReadBytes(bidSize.rest, 4) IN IF ~bidCustSize.ok THEN Fail ELSE
    LET bidProCustSize == ReadBytes(bidCustSize.rest, 4) IN IF ~bidProCustSize.ok THEN Fail ELSE
    LET bidDnttSize == ReadBytes(bidProCustSize.rest, 4) IN IF ~bidDnttSize.ok THEN Fail ELSE
    LET bidDnttMarketSize == ReadBytes(bidDnttSize.rest, 4) IN IF ~bidDnttMarketSize.ok THEN Fail ELSE
    LET askMarketSize == ReadBytes(bidDnttMarketSize.rest, 4) IN IF ~askMarketSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(askMarketSize.rest, 4) IN IF ~askPrice.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPrice.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    LET askCustSize == ReadBytes(askSize.rest, 4) IN IF ~askCustSize.ok THEN Fail ELSE
    LET askProCustSize == ReadBytes(askCustSize.rest, 4) IN IF ~askProCustSize.ok THEN Fail ELSE
    LET askDnttSize == ReadBytes(askProCustSize.rest, 4) IN IF ~askDnttSize.ok THEN Fail ELSE
    LET askDnttMarketSize == ReadBytes(askDnttSize.rest, 4) IN IF ~askDnttMarketSize.ok THEN Fail ELSE
    Ok([ trackingNumber    |-> trackingNumber.value,
         timestamp         |-> timestamp.value,
         strategyId        |-> strategyId.value,
         quoteCondition    |-> quoteCondition.value,
         bidMarketSize     |-> bidMarketSize.value,
         bidPrice          |-> bidPrice.value,
         bidSize           |-> bidSize.value,
         bidCustSize       |-> bidCustSize.value,
         bidProCustSize    |-> bidProCustSize.value,
         bidDnttSize       |-> bidDnttSize.value,
         bidDnttMarketSize |-> bidDnttMarketSize.value,
         askMarketSize     |-> askMarketSize.value,
         askPrice          |-> askPrice.value,
         askSize           |-> askSize.value,
         askCustSize       |-> askCustSize.value,
         askProCustSize    |-> askProCustSize.value,
         askDnttSize       |-> askDnttSize.value,
         askDnttMarketSize |-> askDnttMarketSize.value ], askDnttMarketSize.rest)

ZeroStrategyBestBidAndAskUpdateMessage ==
    [ trackingNumber    |-> [i \in 1 .. 2 |-> 0],
      timestamp         |-> [i \in 1 .. 8 |-> 0],
      strategyId        |-> [i \in 1 .. 4 |-> 0],
      quoteCondition    |-> [i \in 1 .. 1 |-> 0],
      bidMarketSize     |-> [i \in 1 .. 4 |-> 0],
      bidPrice          |-> [i \in 1 .. 4 |-> 0],
      bidSize           |-> [i \in 1 .. 4 |-> 0],
      bidCustSize       |-> [i \in 1 .. 4 |-> 0],
      bidProCustSize    |-> [i \in 1 .. 4 |-> 0],
      bidDnttSize       |-> [i \in 1 .. 4 |-> 0],
      bidDnttMarketSize |-> [i \in 1 .. 4 |-> 0],
      askMarketSize     |-> [i \in 1 .. 4 |-> 0],
      askPrice          |-> [i \in 1 .. 4 |-> 0],
      askSize           |-> [i \in 1 .. 4 |-> 0],
      askCustSize       |-> [i \in 1 .. 4 |-> 0],
      askProCustSize    |-> [i \in 1 .. 4 |-> 0],
      askDnttSize       |-> [i \in 1 .. 4 |-> 0],
      askDnttMarketSize |-> [i \in 1 .. 4 |-> 0] ]

(* Strategy Best Bid And Ask Update Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyBestBidAndAskUpdateMessage ==
    { ZeroStrategyBestBidAndAskUpdateMessage }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.bidMarketSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.bidPrice = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.bidCustSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.bidProCustSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.bidDnttSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.bidDnttMarketSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.askMarketSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.askPrice = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.askSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.askCustSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.askProCustSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.askDnttSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidAndAskUpdateMessage EXCEPT !.askDnttMarketSize = one] : one \in Sample(4) }

(***************************************************************************)
(* Strategy Best Bid Update Message: 43 bytes                              *)
(***************************************************************************)

StrategyBestBidUpdateMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(8),
      strategyId     : Sample(4),
      quoteCondition : Sample(1),
      marketSize     : Sample(4),
      price          : Sample(4),
      size           : Sample(4),
      custSize       : Sample(4),
      proCustSize    : Sample(4),
      dnttSize       : Sample(4),
      dnttMarketSize : Sample(4) ]

EncodeStrategyBestBidUpdateMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.strategyId
        \o message.quoteCondition
        \o message.marketSize
        \o message.price
        \o message.size
        \o message.custSize
        \o message.proCustSize
        \o message.dnttSize
        \o message.dnttMarketSize

DecodeStrategyBestBidUpdateMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET strategyId == ReadBytes(timestamp.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(strategyId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET marketSize == ReadBytes(quoteCondition.rest, 4) IN IF ~marketSize.ok THEN Fail ELSE
    LET price == ReadBytes(marketSize.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET size == ReadBytes(price.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET custSize == ReadBytes(size.rest, 4) IN IF ~custSize.ok THEN Fail ELSE
    LET proCustSize == ReadBytes(custSize.rest, 4) IN IF ~proCustSize.ok THEN Fail ELSE
    LET dnttSize == ReadBytes(proCustSize.rest, 4) IN IF ~dnttSize.ok THEN Fail ELSE
    LET dnttMarketSize == ReadBytes(dnttSize.rest, 4) IN IF ~dnttMarketSize.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         strategyId     |-> strategyId.value,
         quoteCondition |-> quoteCondition.value,
         marketSize     |-> marketSize.value,
         price          |-> price.value,
         size           |-> size.value,
         custSize       |-> custSize.value,
         proCustSize    |-> proCustSize.value,
         dnttSize       |-> dnttSize.value,
         dnttMarketSize |-> dnttMarketSize.value ], dnttMarketSize.rest)

ZeroStrategyBestBidUpdateMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 8 |-> 0],
      strategyId     |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      marketSize     |-> [i \in 1 .. 4 |-> 0],
      price          |-> [i \in 1 .. 4 |-> 0],
      size           |-> [i \in 1 .. 4 |-> 0],
      custSize       |-> [i \in 1 .. 4 |-> 0],
      proCustSize    |-> [i \in 1 .. 4 |-> 0],
      dnttSize       |-> [i \in 1 .. 4 |-> 0],
      dnttMarketSize |-> [i \in 1 .. 4 |-> 0] ]

(* Strategy Best Bid Update Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyBestBidUpdateMessage ==
    { ZeroStrategyBestBidUpdateMessage }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.marketSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.custSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.proCustSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.dnttSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestBidUpdateMessage EXCEPT !.dnttMarketSize = one] : one \in Sample(4) }

(***************************************************************************)
(* Strategy Best Ask Update Message: 43 bytes                              *)
(***************************************************************************)

StrategyBestAskUpdateMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(8),
      strategyId     : Sample(4),
      quoteCondition : Sample(1),
      marketSize     : Sample(4),
      price          : Sample(4),
      size           : Sample(4),
      custSize       : Sample(4),
      proCustSize    : Sample(4),
      dnttSize       : Sample(4),
      dnttMarketSize : Sample(4) ]

EncodeStrategyBestAskUpdateMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.strategyId
        \o message.quoteCondition
        \o message.marketSize
        \o message.price
        \o message.size
        \o message.custSize
        \o message.proCustSize
        \o message.dnttSize
        \o message.dnttMarketSize

DecodeStrategyBestAskUpdateMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET strategyId == ReadBytes(timestamp.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(strategyId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET marketSize == ReadBytes(quoteCondition.rest, 4) IN IF ~marketSize.ok THEN Fail ELSE
    LET price == ReadBytes(marketSize.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET size == ReadBytes(price.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET custSize == ReadBytes(size.rest, 4) IN IF ~custSize.ok THEN Fail ELSE
    LET proCustSize == ReadBytes(custSize.rest, 4) IN IF ~proCustSize.ok THEN Fail ELSE
    LET dnttSize == ReadBytes(proCustSize.rest, 4) IN IF ~dnttSize.ok THEN Fail ELSE
    LET dnttMarketSize == ReadBytes(dnttSize.rest, 4) IN IF ~dnttMarketSize.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         strategyId     |-> strategyId.value,
         quoteCondition |-> quoteCondition.value,
         marketSize     |-> marketSize.value,
         price          |-> price.value,
         size           |-> size.value,
         custSize       |-> custSize.value,
         proCustSize    |-> proCustSize.value,
         dnttSize       |-> dnttSize.value,
         dnttMarketSize |-> dnttMarketSize.value ], dnttMarketSize.rest)

ZeroStrategyBestAskUpdateMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 8 |-> 0],
      strategyId     |-> [i \in 1 .. 4 |-> 0],
      quoteCondition |-> [i \in 1 .. 1 |-> 0],
      marketSize     |-> [i \in 1 .. 4 |-> 0],
      price          |-> [i \in 1 .. 4 |-> 0],
      size           |-> [i \in 1 .. 4 |-> 0],
      custSize       |-> [i \in 1 .. 4 |-> 0],
      proCustSize    |-> [i \in 1 .. 4 |-> 0],
      dnttSize       |-> [i \in 1 .. 4 |-> 0],
      dnttMarketSize |-> [i \in 1 .. 4 |-> 0] ]

(* Strategy Best Ask Update Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyBestAskUpdateMessage ==
    { ZeroStrategyBestAskUpdateMessage }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.marketSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.custSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.proCustSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.dnttSize = one] : one \in Sample(4) }
        \cup { [ZeroStrategyBestAskUpdateMessage EXCEPT !.dnttMarketSize = one] : one \in Sample(4) }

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

SystemEventMessageCode == 83  \* "S"
ComplexStrategyDirectoryMessageCode == 115  \* "s"
StrategyTradingActionMessageCode == 72  \* "H"
StrategyBestBidAndAskUpdateMessageCode == 69  \* "E"
StrategyBestBidUpdateMessageCode == 99  \* "c"
StrategyBestAskUpdateMessageCode == 100  \* "d"
EndOfReplaySequenceMessageCode == 77  \* "M"

SequencedMessage ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {ComplexStrategyDirectoryMessageCode}, body : ComplexStrategyDirectoryMessage ]
        \cup [ tag : {StrategyTradingActionMessageCode}, body : StrategyTradingActionMessage ]
        \cup [ tag : {StrategyBestBidAndAskUpdateMessageCode}, body : StrategyBestBidAndAskUpdateMessage ]
        \cup [ tag : {StrategyBestBidUpdateMessageCode}, body : StrategyBestBidUpdateMessage ]
        \cup [ tag : {StrategyBestAskUpdateMessageCode}, body : StrategyBestAskUpdateMessage ]
        \cup [ tag : {EndOfReplaySequenceMessageCode}, body : EndOfReplaySequenceMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = ComplexStrategyDirectoryMessageCode -> EncodeComplexStrategyDirectoryMessage(message.body)
      [] message.tag = StrategyTradingActionMessageCode -> EncodeStrategyTradingActionMessage(message.body)
      [] message.tag = StrategyBestBidAndAskUpdateMessageCode -> EncodeStrategyBestBidAndAskUpdateMessage(message.body)
      [] message.tag = StrategyBestBidUpdateMessageCode -> EncodeStrategyBestBidUpdateMessage(message.body)
      [] message.tag = StrategyBestAskUpdateMessageCode -> EncodeStrategyBestAskUpdateMessage(message.body)
      [] message.tag = EndOfReplaySequenceMessageCode -> EncodeEndOfReplaySequenceMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = ComplexStrategyDirectoryMessageCode -> DecodeComplexStrategyDirectoryMessage(bytes)
              [] tag = StrategyTradingActionMessageCode -> DecodeStrategyTradingActionMessage(bytes)
              [] tag = StrategyBestBidAndAskUpdateMessageCode -> DecodeStrategyBestBidAndAskUpdateMessage(bytes)
              [] tag = StrategyBestBidUpdateMessageCode -> DecodeStrategyBestBidUpdateMessage(bytes)
              [] tag = StrategyBestAskUpdateMessageCode -> DecodeStrategyBestAskUpdateMessage(bytes)
              [] tag = EndOfReplaySequenceMessageCode -> DecodeEndOfReplaySequenceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> ComplexStrategyDirectoryMessageCode, body |-> one] : one \in CheckedComplexStrategyDirectoryMessage }
        \cup { [tag |-> StrategyTradingActionMessageCode, body |-> one] : one \in CheckedStrategyTradingActionMessage }
        \cup { [tag |-> StrategyBestBidAndAskUpdateMessageCode, body |-> one] : one \in CheckedStrategyBestBidAndAskUpdateMessage }
        \cup { [tag |-> StrategyBestBidUpdateMessageCode, body |-> one] : one \in CheckedStrategyBestBidUpdateMessage }
        \cup { [tag |-> StrategyBestAskUpdateMessageCode, body |-> one] : one \in CheckedStrategyBestAskUpdateMessage }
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

(* Every System Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventMessage ==
    \A message \in CheckedSystemEventMessage :
        LET read == DecodeSystemEventMessage(EncodeSystemEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Information decodes back to what was encoded, and leaves nothing over *)
RoundTripLegInformation ==
    \A message \in CheckedLegInformation :
        LET read == DecodeLegInformation(EncodeLegInformation(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Strategy Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexStrategyDirectoryMessage ==
    \A message \in CheckedComplexStrategyDirectoryMessage :
        LET read == DecodeComplexStrategyDirectoryMessage(EncodeComplexStrategyDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyTradingActionMessage ==
    \A message \in CheckedStrategyTradingActionMessage :
        LET read == DecodeStrategyTradingActionMessage(EncodeStrategyTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Best Bid And Ask Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyBestBidAndAskUpdateMessage ==
    \A message \in CheckedStrategyBestBidAndAskUpdateMessage :
        LET read == DecodeStrategyBestBidAndAskUpdateMessage(EncodeStrategyBestBidAndAskUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Best Bid Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyBestBidUpdateMessage ==
    \A message \in CheckedStrategyBestBidUpdateMessage :
        LET read == DecodeStrategyBestBidUpdateMessage(EncodeStrategyBestBidUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Best Ask Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyBestAskUpdateMessage ==
    \A message \in CheckedStrategyBestAskUpdateMessage :
        LET read == DecodeStrategyBestAskUpdateMessage(EncodeStrategyBestAskUpdateMessage(message))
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

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 8),
                     eventCode      |-> Placed(11, 1) ],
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

(* Leg Information laid out: what each field holds, and the bytes the model sends it as *)
LaidLegInformation ==
    << [ value |-> [ optionId            |-> Placed(1, 4),
                     securitySymbol      |-> Placed(5, 8),
                     expirationYear      |-> Placed(13, 1),
                     expirationMonth     |-> Placed(14, 1),
                     expirationDay       |-> Placed(15, 1),
                     explicitStrikePrice |-> Placed(16, 4),
                     optionType          |-> Placed(20, 1),
                     side                |-> Placed(21, 1),
                     legRatio            |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Leg Information writes every byte where the model places it, and reads it from there *)
LayoutLegInformation ==
    \A at \in DOMAIN LaidLegInformation :
        LET laid == LaidLegInformation[at]
            read == DecodeLegInformation(laid.sent)
        IN  /\ EncodeLegInformation(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Strategy Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexStrategyDirectoryMessage ==
    << [ value |-> [ trackingNumber   |-> Placed(1, 2),
                     timestamp        |-> Placed(3, 8),
                     strategyId       |-> Placed(11, 4),
                     strategyType     |-> Placed(15, 1),
                     underlyingSymbol |-> Placed(16, 13),
                     reserved16       |-> Placed(29, 16),
                     legInformation   |-> <<LaidLegInformation[1].value, LaidLegInformation[1].value>> ],
         sent  |-> Placed(1, 44) \o <<2>> \o LaidLegInformation[1].sent \o LaidLegInformation[1].sent ] >>

(* Complex Strategy Directory Message writes every byte where the model places it, and reads it from there *)
LayoutComplexStrategyDirectoryMessage ==
    \A at \in DOMAIN LaidComplexStrategyDirectoryMessage :
        LET laid == LaidComplexStrategyDirectoryMessage[at]
            read == DecodeComplexStrategyDirectoryMessage(laid.sent)
        IN  /\ EncodeComplexStrategyDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyTradingActionMessage ==
    << [ value |-> [ trackingNumber      |-> Placed(1, 2),
                     timestamp           |-> Placed(3, 8),
                     strategyId          |-> Placed(11, 4),
                     currentTradingState |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Strategy Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyTradingActionMessage ==
    \A at \in DOMAIN LaidStrategyTradingActionMessage :
        LET laid == LaidStrategyTradingActionMessage[at]
            read == DecodeStrategyTradingActionMessage(laid.sent)
        IN  /\ EncodeStrategyTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Best Bid And Ask Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyBestBidAndAskUpdateMessage ==
    << [ value |-> [ trackingNumber    |-> Placed(1, 2),
                     timestamp         |-> Placed(3, 8),
                     strategyId        |-> Placed(11, 4),
                     quoteCondition    |-> Placed(15, 1),
                     bidMarketSize     |-> Placed(16, 4),
                     bidPrice          |-> Placed(20, 4),
                     bidSize           |-> Placed(24, 4),
                     bidCustSize       |-> Placed(28, 4),
                     bidProCustSize    |-> Placed(32, 4),
                     bidDnttSize       |-> Placed(36, 4),
                     bidDnttMarketSize |-> Placed(40, 4),
                     askMarketSize     |-> Placed(44, 4),
                     askPrice          |-> Placed(48, 4),
                     askSize           |-> Placed(52, 4),
                     askCustSize       |-> Placed(56, 4),
                     askProCustSize    |-> Placed(60, 4),
                     askDnttSize       |-> Placed(64, 4),
                     askDnttMarketSize |-> Placed(68, 4) ],
         sent  |-> Placed(1, 71) ] >>

(* Strategy Best Bid And Ask Update Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyBestBidAndAskUpdateMessage ==
    \A at \in DOMAIN LaidStrategyBestBidAndAskUpdateMessage :
        LET laid == LaidStrategyBestBidAndAskUpdateMessage[at]
            read == DecodeStrategyBestBidAndAskUpdateMessage(laid.sent)
        IN  /\ EncodeStrategyBestBidAndAskUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Best Bid Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyBestBidUpdateMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 8),
                     strategyId     |-> Placed(11, 4),
                     quoteCondition |-> Placed(15, 1),
                     marketSize     |-> Placed(16, 4),
                     price          |-> Placed(20, 4),
                     size           |-> Placed(24, 4),
                     custSize       |-> Placed(28, 4),
                     proCustSize    |-> Placed(32, 4),
                     dnttSize       |-> Placed(36, 4),
                     dnttMarketSize |-> Placed(40, 4) ],
         sent  |-> Placed(1, 43) ] >>

(* Strategy Best Bid Update Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyBestBidUpdateMessage ==
    \A at \in DOMAIN LaidStrategyBestBidUpdateMessage :
        LET laid == LaidStrategyBestBidUpdateMessage[at]
            read == DecodeStrategyBestBidUpdateMessage(laid.sent)
        IN  /\ EncodeStrategyBestBidUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Best Ask Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyBestAskUpdateMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 8),
                     strategyId     |-> Placed(11, 4),
                     quoteCondition |-> Placed(15, 1),
                     marketSize     |-> Placed(16, 4),
                     price          |-> Placed(20, 4),
                     size           |-> Placed(24, 4),
                     custSize       |-> Placed(28, 4),
                     proCustSize    |-> Placed(32, 4),
                     dnttSize       |-> Placed(36, 4),
                     dnttMarketSize |-> Placed(40, 4) ],
         sent  |-> Placed(1, 43) ] >>

(* Strategy Best Ask Update Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyBestAskUpdateMessage ==
    \A at \in DOMAIN LaidStrategyBestAskUpdateMessage :
        LET laid == LaidStrategyBestAskUpdateMessage[at]
            read == DecodeStrategyBestAskUpdateMessage(laid.sent)
        IN  /\ EncodeStrategyBestAskUpdateMessage(laid.value) = laid.sent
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
    << [ value |-> [ sequencedMessage |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> ComplexStrategyDirectoryMessageCode, body |-> LaidComplexStrategyDirectoryMessage[1].value] ],
         sent  |-> <<115>> \o LaidComplexStrategyDirectoryMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> StrategyTradingActionMessageCode, body |-> LaidStrategyTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidStrategyTradingActionMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> StrategyBestBidAndAskUpdateMessageCode, body |-> LaidStrategyBestBidAndAskUpdateMessage[1].value] ],
         sent  |-> <<69>> \o LaidStrategyBestBidAndAskUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> StrategyBestBidUpdateMessageCode, body |-> LaidStrategyBestBidUpdateMessage[1].value] ],
         sent  |-> <<99>> \o LaidStrategyBestBidUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> StrategyBestAskUpdateMessageCode, body |-> LaidStrategyBestAskUpdateMessage[1].value] ],
         sent  |-> <<100>> \o LaidStrategyBestAskUpdateMessage[1].sent ],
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
         sent  |-> <<0, 13, 83>> \o LaidSequencedDataPacket[1].sent ],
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

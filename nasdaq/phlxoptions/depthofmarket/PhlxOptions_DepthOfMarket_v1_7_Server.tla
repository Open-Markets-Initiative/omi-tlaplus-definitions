--------------- MODULE PhlxOptions_DepthOfMarket_v1_7_Server ---------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Depth Of Market v1.7                                           *)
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
(* Seconds Message: 4 bytes                                                *)
(***************************************************************************)

SecondsMessage ==
    [ second : Sample(4) ]

EncodeSecondsMessage(message) ==
    message.second

DecodeSecondsMessage(bytes) ==
    LET second == ReadBytes(bytes, 4) IN IF ~second.ok THEN Fail ELSE
    Ok([ second |-> second.value ], second.rest)

ZeroSecondsMessage ==
    [ second |-> [i \in 1 .. 4 |-> 0] ]

(* Seconds Message at zero, then each field in turn at the values it is checked at *)
CheckedSecondsMessage ==
    { ZeroSecondsMessage }
        \cup { [ZeroSecondsMessage EXCEPT !.second = one] : one \in Sample(4) }

(***************************************************************************)
(* System Event Message: 5 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ nanoseconds : Sample(4),
      eventCode   : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.nanoseconds
        \o message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET eventCode == ReadBytes(nanoseconds.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         eventCode   |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      eventCode   |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Base Reference Message: 12 bytes                                        *)
(***************************************************************************)

BaseReferenceMessage ==
    [ nanoseconds         : Sample(4),
      baseReferenceNumber : Sample(8) ]

EncodeBaseReferenceMessage(message) ==
    message.nanoseconds
        \o message.baseReferenceNumber

DecodeBaseReferenceMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET baseReferenceNumber == ReadBytes(nanoseconds.rest, 8) IN IF ~baseReferenceNumber.ok THEN Fail ELSE
    Ok([ nanoseconds         |-> nanoseconds.value,
         baseReferenceNumber |-> baseReferenceNumber.value ], baseReferenceNumber.rest)

ZeroBaseReferenceMessage ==
    [ nanoseconds         |-> [i \in 1 .. 4 |-> 0],
      baseReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Base Reference Message at zero, then each field in turn at the values it is checked at *)
CheckedBaseReferenceMessage ==
    { ZeroBaseReferenceMessage }
        \cup { [ZeroBaseReferenceMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroBaseReferenceMessage EXCEPT !.baseReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Option Directory Message: 39 bytes                                      *)
(***************************************************************************)

OptionDirectoryMessage ==
    [ nanoseconds         : Sample(4),
      optionId            : Sample(4),
      securitySymbol      : Sample(6),
      expirationYear      : Sample(1),
      expirationMonth     : Sample(1),
      expirationDate      : Sample(1),
      explicitStrikePrice : Sample(4),
      optionType          : Sample(1),
      source              : Sample(1),
      underlyingSymbol    : Sample(13),
      optionsClosingType  : Sample(1),
      tradable            : Sample(1),
      mpv                 : Sample(1) ]

EncodeOptionDirectoryMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.securitySymbol
        \o message.expirationYear
        \o message.expirationMonth
        \o message.expirationDate
        \o message.explicitStrikePrice
        \o message.optionType
        \o message.source
        \o message.underlyingSymbol
        \o message.optionsClosingType
        \o message.tradable
        \o message.mpv

DecodeOptionDirectoryMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(optionId.rest, 6) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET expirationYear == ReadBytes(securitySymbol.rest, 1) IN IF ~expirationYear.ok THEN Fail ELSE
    LET expirationMonth == ReadBytes(expirationYear.rest, 1) IN IF ~expirationMonth.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(expirationMonth.rest, 1) IN IF ~expirationDate.ok THEN Fail ELSE
    LET explicitStrikePrice == ReadBytes(expirationDate.rest, 4) IN IF ~explicitStrikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(explicitStrikePrice.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET source == ReadBytes(optionType.rest, 1) IN IF ~source.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(source.rest, 13) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET optionsClosingType == ReadBytes(underlyingSymbol.rest, 1) IN IF ~optionsClosingType.ok THEN Fail ELSE
    LET tradable == ReadBytes(optionsClosingType.rest, 1) IN IF ~tradable.ok THEN Fail ELSE
    LET mpv == ReadBytes(tradable.rest, 1) IN IF ~mpv.ok THEN Fail ELSE
    Ok([ nanoseconds         |-> nanoseconds.value,
         optionId            |-> optionId.value,
         securitySymbol      |-> securitySymbol.value,
         expirationYear      |-> expirationYear.value,
         expirationMonth     |-> expirationMonth.value,
         expirationDate      |-> expirationDate.value,
         explicitStrikePrice |-> explicitStrikePrice.value,
         optionType          |-> optionType.value,
         source              |-> source.value,
         underlyingSymbol    |-> underlyingSymbol.value,
         optionsClosingType  |-> optionsClosingType.value,
         tradable            |-> tradable.value,
         mpv                 |-> mpv.value ], mpv.rest)

ZeroOptionDirectoryMessage ==
    [ nanoseconds         |-> [i \in 1 .. 4 |-> 0],
      optionId            |-> [i \in 1 .. 4 |-> 0],
      securitySymbol      |-> [i \in 1 .. 6 |-> 0],
      expirationYear      |-> [i \in 1 .. 1 |-> 0],
      expirationMonth     |-> [i \in 1 .. 1 |-> 0],
      expirationDate      |-> [i \in 1 .. 1 |-> 0],
      explicitStrikePrice |-> [i \in 1 .. 4 |-> 0],
      optionType          |-> [i \in 1 .. 1 |-> 0],
      source              |-> [i \in 1 .. 1 |-> 0],
      underlyingSymbol    |-> [i \in 1 .. 13 |-> 0],
      optionsClosingType  |-> [i \in 1 .. 1 |-> 0],
      tradable            |-> [i \in 1 .. 1 |-> 0],
      mpv                 |-> [i \in 1 .. 1 |-> 0] ]

(* Option Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionDirectoryMessage ==
    { ZeroOptionDirectoryMessage }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.securitySymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.expirationYear = one] : one \in Sample(1) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.expirationMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.expirationDate = one] : one \in Sample(1) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.explicitStrikePrice = one] : one \in Sample(4) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.source = one] : one \in Sample(1) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(13) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.optionsClosingType = one] : one \in Sample(1) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.tradable = one] : one \in Sample(1) }
        \cup { [ZeroOptionDirectoryMessage EXCEPT !.mpv = one] : one \in Sample(1) }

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
(* Security Open Message: 9 bytes                                          *)
(***************************************************************************)

SecurityOpenMessage ==
    [ nanoseconds : Sample(4),
      optionId    : Sample(4),
      openState   : Sample(1) ]

EncodeSecurityOpenMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.openState

DecodeSecurityOpenMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET openState == ReadBytes(optionId.rest, 1) IN IF ~openState.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         optionId    |-> optionId.value,
         openState   |-> openState.value ], openState.rest)

ZeroSecurityOpenMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      optionId    |-> [i \in 1 .. 4 |-> 0],
      openState   |-> [i \in 1 .. 1 |-> 0] ]

(* Security Open Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityOpenMessage ==
    { ZeroSecurityOpenMessage }
        \cup { [ZeroSecurityOpenMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSecurityOpenMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityOpenMessage EXCEPT !.openState = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Short Message: 21 bytes                                       *)
(***************************************************************************)

AddOrderShortMessage ==
    [ nanoseconds               : Sample(4),
      orderReferenceNumberDelta : Sample(4),
      marketSide                : Sample(1),
      optionId                  : Sample(4),
      shortPrice                : Sample(2),
      shortVolume               : Sample(2),
      orderId                   : Sample(4) ]

EncodeAddOrderShortMessage(message) ==
    message.nanoseconds
        \o message.orderReferenceNumberDelta
        \o message.marketSide
        \o message.optionId
        \o message.shortPrice
        \o message.shortVolume
        \o message.orderId

DecodeAddOrderShortMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~orderReferenceNumberDelta.ok THEN Fail ELSE
    LET marketSide == ReadBytes(orderReferenceNumberDelta.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    LET optionId == ReadBytes(marketSide.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET shortPrice == ReadBytes(optionId.rest, 2) IN IF ~shortPrice.ok THEN Fail ELSE
    LET shortVolume == ReadBytes(shortPrice.rest, 2) IN IF ~shortVolume.ok THEN Fail ELSE
    LET orderId == ReadBytes(shortVolume.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ nanoseconds               |-> nanoseconds.value,
         orderReferenceNumberDelta |-> orderReferenceNumberDelta.value,
         marketSide                |-> marketSide.value,
         optionId                  |-> optionId.value,
         shortPrice                |-> shortPrice.value,
         shortVolume               |-> shortVolume.value,
         orderId                   |-> orderId.value ], orderId.rest)

ZeroAddOrderShortMessage ==
    [ nanoseconds               |-> [i \in 1 .. 4 |-> 0],
      orderReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      marketSide                |-> [i \in 1 .. 1 |-> 0],
      optionId                  |-> [i \in 1 .. 4 |-> 0],
      shortPrice                |-> [i \in 1 .. 2 |-> 0],
      shortVolume               |-> [i \in 1 .. 2 |-> 0],
      orderId                   |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Short Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderShortMessage ==
    { ZeroAddOrderShortMessage }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.orderReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.shortPrice = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.shortVolume = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortMessage EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Order Long Message: 25 bytes                                        *)
(***************************************************************************)

AddOrderLongMessage ==
    [ nanoseconds               : Sample(4),
      orderReferenceNumberDelta : Sample(4),
      marketSide                : Sample(1),
      optionId                  : Sample(4),
      price                     : Sample(4),
      volume                    : Sample(4),
      orderId                   : Sample(4) ]

EncodeAddOrderLongMessage(message) ==
    message.nanoseconds
        \o message.orderReferenceNumberDelta
        \o message.marketSide
        \o message.optionId
        \o message.price
        \o message.volume
        \o message.orderId

DecodeAddOrderLongMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~orderReferenceNumberDelta.ok THEN Fail ELSE
    LET marketSide == ReadBytes(orderReferenceNumberDelta.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    LET optionId == ReadBytes(marketSide.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET price == ReadBytes(optionId.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET orderId == ReadBytes(volume.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ nanoseconds               |-> nanoseconds.value,
         orderReferenceNumberDelta |-> orderReferenceNumberDelta.value,
         marketSide                |-> marketSide.value,
         optionId                  |-> optionId.value,
         price                     |-> price.value,
         volume                    |-> volume.value,
         orderId                   |-> orderId.value ], orderId.rest)

ZeroAddOrderLongMessage ==
    [ nanoseconds               |-> [i \in 1 .. 4 |-> 0],
      orderReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      marketSide                |-> [i \in 1 .. 1 |-> 0],
      optionId                  |-> [i \in 1 .. 4 |-> 0],
      price                     |-> [i \in 1 .. 4 |-> 0],
      volume                    |-> [i \in 1 .. 4 |-> 0],
      orderId                   |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Long Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderLongMessage ==
    { ZeroAddOrderLongMessage }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.orderReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongMessage EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Quote Short Message: 24 bytes                                       *)
(***************************************************************************)

AddQuoteShortMessage ==
    [ nanoseconds             : Sample(4),
      bidReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta : Sample(4),
      optionId                : Sample(4),
      shortBidPrice           : Sample(2),
      shortBidSize            : Sample(2),
      shortAskPrice           : Sample(2),
      shortAskSize            : Sample(2) ]

EncodeAddQuoteShortMessage(message) ==
    message.nanoseconds
        \o message.bidReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.optionId
        \o message.shortBidPrice
        \o message.shortBidSize
        \o message.shortAskPrice
        \o message.shortAskSize

DecodeAddQuoteShortMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET optionId == ReadBytes(askReferenceNumberDelta.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET shortBidPrice == ReadBytes(optionId.rest, 2) IN IF ~shortBidPrice.ok THEN Fail ELSE
    LET shortBidSize == ReadBytes(shortBidPrice.rest, 2) IN IF ~shortBidSize.ok THEN Fail ELSE
    LET shortAskPrice == ReadBytes(shortBidSize.rest, 2) IN IF ~shortAskPrice.ok THEN Fail ELSE
    LET shortAskSize == ReadBytes(shortAskPrice.rest, 2) IN IF ~shortAskSize.ok THEN Fail ELSE
    Ok([ nanoseconds             |-> nanoseconds.value,
         bidReferenceNumberDelta |-> bidReferenceNumberDelta.value,
         askReferenceNumberDelta |-> askReferenceNumberDelta.value,
         optionId                |-> optionId.value,
         shortBidPrice           |-> shortBidPrice.value,
         shortBidSize            |-> shortBidSize.value,
         shortAskPrice           |-> shortAskPrice.value,
         shortAskSize            |-> shortAskSize.value ], shortAskSize.rest)

ZeroAddQuoteShortMessage ==
    [ nanoseconds             |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      optionId                |-> [i \in 1 .. 4 |-> 0],
      shortBidPrice           |-> [i \in 1 .. 2 |-> 0],
      shortBidSize            |-> [i \in 1 .. 2 |-> 0],
      shortAskPrice           |-> [i \in 1 .. 2 |-> 0],
      shortAskSize            |-> [i \in 1 .. 2 |-> 0] ]

(* Add Quote Short Message at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteShortMessage ==
    { ZeroAddQuoteShortMessage }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.shortBidPrice = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.shortBidSize = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.shortAskPrice = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteShortMessage EXCEPT !.shortAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Quote Long Message: 32 bytes                                        *)
(***************************************************************************)

AddQuoteLongMessage ==
    [ nanoseconds             : Sample(4),
      bidReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta : Sample(4),
      optionId                : Sample(4),
      bidPrice                : Sample(4),
      bidSize                 : Sample(4),
      askPrice                : Sample(4),
      askSize                 : Sample(4) ]

EncodeAddQuoteLongMessage(message) ==
    message.nanoseconds
        \o message.bidReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.optionId
        \o message.bidPrice
        \o message.bidSize
        \o message.askPrice
        \o message.askSize

DecodeAddQuoteLongMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET optionId == ReadBytes(askReferenceNumberDelta.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(optionId.rest, 4) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPrice.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidSize.rest, 4) IN IF ~askPrice.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPrice.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    Ok([ nanoseconds             |-> nanoseconds.value,
         bidReferenceNumberDelta |-> bidReferenceNumberDelta.value,
         askReferenceNumberDelta |-> askReferenceNumberDelta.value,
         optionId                |-> optionId.value,
         bidPrice                |-> bidPrice.value,
         bidSize                 |-> bidSize.value,
         askPrice                |-> askPrice.value,
         askSize                 |-> askSize.value ], askSize.rest)

ZeroAddQuoteLongMessage ==
    [ nanoseconds             |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      optionId                |-> [i \in 1 .. 4 |-> 0],
      bidPrice                |-> [i \in 1 .. 4 |-> 0],
      bidSize                 |-> [i \in 1 .. 4 |-> 0],
      askPrice                |-> [i \in 1 .. 4 |-> 0],
      askSize                 |-> [i \in 1 .. 4 |-> 0] ]

(* Add Quote Long Message at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteLongMessage ==
    { ZeroAddQuoteLongMessage }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.bidPrice = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.askPrice = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongMessage EXCEPT !.askSize = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Executed Message: 20 bytes                                  *)
(***************************************************************************)

SingleSideExecutedMessage ==
    [ nanoseconds          : Sample(4),
      referenceNumberDelta : Sample(4),
      executedContracts    : Sample(4),
      crossNumber          : Sample(4),
      matchNumber          : Sample(4) ]

EncodeSingleSideExecutedMessage(message) ==
    message.nanoseconds
        \o message.referenceNumberDelta
        \o message.executedContracts
        \o message.crossNumber
        \o message.matchNumber

DecodeSingleSideExecutedMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET referenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~referenceNumberDelta.ok THEN Fail ELSE
    LET executedContracts == ReadBytes(referenceNumberDelta.rest, 4) IN IF ~executedContracts.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(executedContracts.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ nanoseconds          |-> nanoseconds.value,
         referenceNumberDelta |-> referenceNumberDelta.value,
         executedContracts    |-> executedContracts.value,
         crossNumber          |-> crossNumber.value,
         matchNumber          |-> matchNumber.value ], matchNumber.rest)

ZeroSingleSideExecutedMessage ==
    [ nanoseconds          |-> [i \in 1 .. 4 |-> 0],
      referenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      executedContracts    |-> [i \in 1 .. 4 |-> 0],
      crossNumber          |-> [i \in 1 .. 4 |-> 0],
      matchNumber          |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideExecutedMessage ==
    { ZeroSingleSideExecutedMessage }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.referenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.executedContracts = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Executed With Price Message: 25 bytes                       *)
(***************************************************************************)

SingleSideExecutedWithPriceMessage ==
    [ nanoseconds          : Sample(4),
      referenceNumberDelta : Sample(4),
      crossNumber          : Sample(4),
      matchNumber          : Sample(4),
      printable            : Sample(1),
      price                : Sample(4),
      volume               : Sample(4) ]

EncodeSingleSideExecutedWithPriceMessage(message) ==
    message.nanoseconds
        \o message.referenceNumberDelta
        \o message.crossNumber
        \o message.matchNumber
        \o message.printable
        \o message.price
        \o message.volume

DecodeSingleSideExecutedWithPriceMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET referenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~referenceNumberDelta.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(referenceNumberDelta.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET printable == ReadBytes(matchNumber.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET price == ReadBytes(printable.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ nanoseconds          |-> nanoseconds.value,
         referenceNumberDelta |-> referenceNumberDelta.value,
         crossNumber          |-> crossNumber.value,
         matchNumber          |-> matchNumber.value,
         printable            |-> printable.value,
         price                |-> price.value,
         volume               |-> volume.value ], volume.rest)

ZeroSingleSideExecutedWithPriceMessage ==
    [ nanoseconds          |-> [i \in 1 .. 4 |-> 0],
      referenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      crossNumber          |-> [i \in 1 .. 4 |-> 0],
      matchNumber          |-> [i \in 1 .. 4 |-> 0],
      printable            |-> [i \in 1 .. 1 |-> 0],
      price                |-> [i \in 1 .. 4 |-> 0],
      volume               |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Executed With Price Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideExecutedWithPriceMessage ==
    { ZeroSingleSideExecutedWithPriceMessage }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.referenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Cancel Message: 12 bytes                                    *)
(***************************************************************************)

SingleSideCancelMessage ==
    [ nanoseconds          : Sample(4),
      referenceNumberDelta : Sample(4),
      cancelledContracts   : Sample(4) ]

EncodeSingleSideCancelMessage(message) ==
    message.nanoseconds
        \o message.referenceNumberDelta
        \o message.cancelledContracts

DecodeSingleSideCancelMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET referenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~referenceNumberDelta.ok THEN Fail ELSE
    LET cancelledContracts == ReadBytes(referenceNumberDelta.rest, 4) IN IF ~cancelledContracts.ok THEN Fail ELSE
    Ok([ nanoseconds          |-> nanoseconds.value,
         referenceNumberDelta |-> referenceNumberDelta.value,
         cancelledContracts   |-> cancelledContracts.value ], cancelledContracts.rest)

ZeroSingleSideCancelMessage ==
    [ nanoseconds          |-> [i \in 1 .. 4 |-> 0],
      referenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      cancelledContracts   |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideCancelMessage ==
    { ZeroSingleSideCancelMessage }
        \cup { [ZeroSingleSideCancelMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideCancelMessage EXCEPT !.referenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideCancelMessage EXCEPT !.cancelledContracts = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Replace Short Message: 16 bytes                             *)
(***************************************************************************)

SingleSideReplaceShortMessage ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      shortPrice                   : Sample(2),
      shortVolume                  : Sample(2) ]

EncodeSingleSideReplaceShortMessage(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.shortPrice
        \o message.shortVolume

DecodeSingleSideReplaceShortMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalReferenceNumberDelta.ok THEN Fail ELSE
    LET newReferenceNumberDelta == ReadBytes(originalReferenceNumberDelta.rest, 4) IN IF ~newReferenceNumberDelta.ok THEN Fail ELSE
    LET shortPrice == ReadBytes(newReferenceNumberDelta.rest, 2) IN IF ~shortPrice.ok THEN Fail ELSE
    LET shortVolume == ReadBytes(shortPrice.rest, 2) IN IF ~shortVolume.ok THEN Fail ELSE
    Ok([ nanoseconds                  |-> nanoseconds.value,
         originalReferenceNumberDelta |-> originalReferenceNumberDelta.value,
         newReferenceNumberDelta      |-> newReferenceNumberDelta.value,
         shortPrice                   |-> shortPrice.value,
         shortVolume                  |-> shortVolume.value ], shortVolume.rest)

ZeroSingleSideReplaceShortMessage ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      shortPrice                   |-> [i \in 1 .. 2 |-> 0],
      shortVolume                  |-> [i \in 1 .. 2 |-> 0] ]

(* Single Side Replace Short Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideReplaceShortMessage ==
    { ZeroSingleSideReplaceShortMessage }
        \cup { [ZeroSingleSideReplaceShortMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceShortMessage EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceShortMessage EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceShortMessage EXCEPT !.shortPrice = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideReplaceShortMessage EXCEPT !.shortVolume = one] : one \in Sample(2) }

(***************************************************************************)
(* Single Side Replace Long Message: 20 bytes                              *)
(***************************************************************************)

SingleSideReplaceLongMessage ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      price                        : Sample(4),
      volume                       : Sample(4) ]

EncodeSingleSideReplaceLongMessage(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.price
        \o message.volume

DecodeSingleSideReplaceLongMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalReferenceNumberDelta.ok THEN Fail ELSE
    LET newReferenceNumberDelta == ReadBytes(originalReferenceNumberDelta.rest, 4) IN IF ~newReferenceNumberDelta.ok THEN Fail ELSE
    LET price == ReadBytes(newReferenceNumberDelta.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ nanoseconds                  |-> nanoseconds.value,
         originalReferenceNumberDelta |-> originalReferenceNumberDelta.value,
         newReferenceNumberDelta      |-> newReferenceNumberDelta.value,
         price                        |-> price.value,
         volume                       |-> volume.value ], volume.rest)

ZeroSingleSideReplaceLongMessage ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      price                        |-> [i \in 1 .. 4 |-> 0],
      volume                       |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Replace Long Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideReplaceLongMessage ==
    { ZeroSingleSideReplaceLongMessage }
        \cup { [ZeroSingleSideReplaceLongMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongMessage EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongMessage EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Replace Short Message: 20 bytes                                   *)
(***************************************************************************)

OrderReplaceShortMessage ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      shortPrice                   : Sample(2),
      shortVolume                  : Sample(2),
      orderId                      : Sample(4) ]

EncodeOrderReplaceShortMessage(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.shortPrice
        \o message.shortVolume
        \o message.orderId

DecodeOrderReplaceShortMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalReferenceNumberDelta.ok THEN Fail ELSE
    LET newReferenceNumberDelta == ReadBytes(originalReferenceNumberDelta.rest, 4) IN IF ~newReferenceNumberDelta.ok THEN Fail ELSE
    LET shortPrice == ReadBytes(newReferenceNumberDelta.rest, 2) IN IF ~shortPrice.ok THEN Fail ELSE
    LET shortVolume == ReadBytes(shortPrice.rest, 2) IN IF ~shortVolume.ok THEN Fail ELSE
    LET orderId == ReadBytes(shortVolume.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ nanoseconds                  |-> nanoseconds.value,
         originalReferenceNumberDelta |-> originalReferenceNumberDelta.value,
         newReferenceNumberDelta      |-> newReferenceNumberDelta.value,
         shortPrice                   |-> shortPrice.value,
         shortVolume                  |-> shortVolume.value,
         orderId                      |-> orderId.value ], orderId.rest)

ZeroOrderReplaceShortMessage ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      shortPrice                   |-> [i \in 1 .. 2 |-> 0],
      shortVolume                  |-> [i \in 1 .. 2 |-> 0],
      orderId                      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Replace Short Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceShortMessage ==
    { ZeroOrderReplaceShortMessage }
        \cup { [ZeroOrderReplaceShortMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceShortMessage EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceShortMessage EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceShortMessage EXCEPT !.shortPrice = one] : one \in Sample(2) }
        \cup { [ZeroOrderReplaceShortMessage EXCEPT !.shortVolume = one] : one \in Sample(2) }
        \cup { [ZeroOrderReplaceShortMessage EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Replace Long Message: 24 bytes                                    *)
(***************************************************************************)

OrderReplaceLongMessage ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      price                        : Sample(4),
      volume                       : Sample(4),
      orderId                      : Sample(4) ]

EncodeOrderReplaceLongMessage(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.price
        \o message.volume
        \o message.orderId

DecodeOrderReplaceLongMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalReferenceNumberDelta.ok THEN Fail ELSE
    LET newReferenceNumberDelta == ReadBytes(originalReferenceNumberDelta.rest, 4) IN IF ~newReferenceNumberDelta.ok THEN Fail ELSE
    LET price == ReadBytes(newReferenceNumberDelta.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    LET orderId == ReadBytes(volume.rest, 4) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ nanoseconds                  |-> nanoseconds.value,
         originalReferenceNumberDelta |-> originalReferenceNumberDelta.value,
         newReferenceNumberDelta      |-> newReferenceNumberDelta.value,
         price                        |-> price.value,
         volume                       |-> volume.value,
         orderId                      |-> orderId.value ], orderId.rest)

ZeroOrderReplaceLongMessage ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      price                        |-> [i \in 1 .. 4 |-> 0],
      volume                       |-> [i \in 1 .. 4 |-> 0],
      orderId                      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Replace Long Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceLongMessage ==
    { ZeroOrderReplaceLongMessage }
        \cup { [ZeroOrderReplaceLongMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceLongMessage EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceLongMessage EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceLongMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceLongMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceLongMessage EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Delete Message: 8 bytes                                     *)
(***************************************************************************)

SingleSideDeleteMessage ==
    [ nanoseconds          : Sample(4),
      referenceNumberDelta : Sample(4) ]

EncodeSingleSideDeleteMessage(message) ==
    message.nanoseconds
        \o message.referenceNumberDelta

DecodeSingleSideDeleteMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET referenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~referenceNumberDelta.ok THEN Fail ELSE
    Ok([ nanoseconds          |-> nanoseconds.value,
         referenceNumberDelta |-> referenceNumberDelta.value ], referenceNumberDelta.rest)

ZeroSingleSideDeleteMessage ==
    [ nanoseconds          |-> [i \in 1 .. 4 |-> 0],
      referenceNumberDelta |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideDeleteMessage ==
    { ZeroSingleSideDeleteMessage }
        \cup { [ZeroSingleSideDeleteMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideDeleteMessage EXCEPT !.referenceNumberDelta = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Update Message: 17 bytes                                    *)
(***************************************************************************)

SingleSideUpdateMessage ==
    [ nanoseconds          : Sample(4),
      referenceNumberDelta : Sample(4),
      changeReason         : Sample(1),
      price                : Sample(4),
      volume               : Sample(4) ]

EncodeSingleSideUpdateMessage(message) ==
    message.nanoseconds
        \o message.referenceNumberDelta
        \o message.changeReason
        \o message.price
        \o message.volume

DecodeSingleSideUpdateMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET referenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~referenceNumberDelta.ok THEN Fail ELSE
    LET changeReason == ReadBytes(referenceNumberDelta.rest, 1) IN IF ~changeReason.ok THEN Fail ELSE
    LET price == ReadBytes(changeReason.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ nanoseconds          |-> nanoseconds.value,
         referenceNumberDelta |-> referenceNumberDelta.value,
         changeReason         |-> changeReason.value,
         price                |-> price.value,
         volume               |-> volume.value ], volume.rest)

ZeroSingleSideUpdateMessage ==
    [ nanoseconds          |-> [i \in 1 .. 4 |-> 0],
      referenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      changeReason         |-> [i \in 1 .. 1 |-> 0],
      price                |-> [i \in 1 .. 4 |-> 0],
      volume               |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Update Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideUpdateMessage ==
    { ZeroSingleSideUpdateMessage }
        \cup { [ZeroSingleSideUpdateMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateMessage EXCEPT !.referenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateMessage EXCEPT !.changeReason = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideUpdateMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideUpdateMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Replace Short Message: 28 bytes                                   *)
(***************************************************************************)

QuoteReplaceShortMessage ==
    [ nanoseconds                     : Sample(4),
      originalBidReferenceNumberDelta : Sample(4),
      bidReferenceNumberDelta         : Sample(4),
      originalAskReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta         : Sample(4),
      shortBidPrice                   : Sample(2),
      shortBidSize                    : Sample(2),
      shortAskPrice                   : Sample(2),
      shortAskSize                    : Sample(2) ]

EncodeQuoteReplaceShortMessage(message) ==
    message.nanoseconds
        \o message.originalBidReferenceNumberDelta
        \o message.bidReferenceNumberDelta
        \o message.originalAskReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.shortBidPrice
        \o message.shortBidSize
        \o message.shortAskPrice
        \o message.shortAskSize

DecodeQuoteReplaceShortMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalBidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalBidReferenceNumberDelta.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(originalBidReferenceNumberDelta.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET originalAskReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~originalAskReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(originalAskReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET shortBidPrice == ReadBytes(askReferenceNumberDelta.rest, 2) IN IF ~shortBidPrice.ok THEN Fail ELSE
    LET shortBidSize == ReadBytes(shortBidPrice.rest, 2) IN IF ~shortBidSize.ok THEN Fail ELSE
    LET shortAskPrice == ReadBytes(shortBidSize.rest, 2) IN IF ~shortAskPrice.ok THEN Fail ELSE
    LET shortAskSize == ReadBytes(shortAskPrice.rest, 2) IN IF ~shortAskSize.ok THEN Fail ELSE
    Ok([ nanoseconds                     |-> nanoseconds.value,
         originalBidReferenceNumberDelta |-> originalBidReferenceNumberDelta.value,
         bidReferenceNumberDelta         |-> bidReferenceNumberDelta.value,
         originalAskReferenceNumberDelta |-> originalAskReferenceNumberDelta.value,
         askReferenceNumberDelta         |-> askReferenceNumberDelta.value,
         shortBidPrice                   |-> shortBidPrice.value,
         shortBidSize                    |-> shortBidSize.value,
         shortAskPrice                   |-> shortAskPrice.value,
         shortAskSize                    |-> shortAskSize.value ], shortAskSize.rest)

ZeroQuoteReplaceShortMessage ==
    [ nanoseconds                     |-> [i \in 1 .. 4 |-> 0],
      originalBidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      originalAskReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      shortBidPrice                   |-> [i \in 1 .. 2 |-> 0],
      shortBidSize                    |-> [i \in 1 .. 2 |-> 0],
      shortAskPrice                   |-> [i \in 1 .. 2 |-> 0],
      shortAskSize                    |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Replace Short Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceShortMessage ==
    { ZeroQuoteReplaceShortMessage }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.originalBidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.originalAskReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.shortBidPrice = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.shortBidSize = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.shortAskPrice = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortMessage EXCEPT !.shortAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Quote Replace Long Message: 36 bytes                                    *)
(***************************************************************************)

QuoteReplaceLongMessage ==
    [ nanoseconds                     : Sample(4),
      originalBidReferenceNumberDelta : Sample(4),
      bidReferenceNumberDelta         : Sample(4),
      originalAskReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta         : Sample(4),
      bidPrice                        : Sample(4),
      bidSize                         : Sample(4),
      askPrice                        : Sample(4),
      askSize                         : Sample(4) ]

EncodeQuoteReplaceLongMessage(message) ==
    message.nanoseconds
        \o message.originalBidReferenceNumberDelta
        \o message.bidReferenceNumberDelta
        \o message.originalAskReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.bidPrice
        \o message.bidSize
        \o message.askPrice
        \o message.askSize

DecodeQuoteReplaceLongMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalBidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalBidReferenceNumberDelta.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(originalBidReferenceNumberDelta.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET originalAskReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~originalAskReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(originalAskReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askReferenceNumberDelta.rest, 4) IN IF ~bidPrice.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPrice.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidSize.rest, 4) IN IF ~askPrice.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPrice.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    Ok([ nanoseconds                     |-> nanoseconds.value,
         originalBidReferenceNumberDelta |-> originalBidReferenceNumberDelta.value,
         bidReferenceNumberDelta         |-> bidReferenceNumberDelta.value,
         originalAskReferenceNumberDelta |-> originalAskReferenceNumberDelta.value,
         askReferenceNumberDelta         |-> askReferenceNumberDelta.value,
         bidPrice                        |-> bidPrice.value,
         bidSize                         |-> bidSize.value,
         askPrice                        |-> askPrice.value,
         askSize                         |-> askSize.value ], askSize.rest)

ZeroQuoteReplaceLongMessage ==
    [ nanoseconds                     |-> [i \in 1 .. 4 |-> 0],
      originalBidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      originalAskReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      bidPrice                        |-> [i \in 1 .. 4 |-> 0],
      bidSize                         |-> [i \in 1 .. 4 |-> 0],
      askPrice                        |-> [i \in 1 .. 4 |-> 0],
      askSize                         |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Replace Long Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceLongMessage ==
    { ZeroQuoteReplaceLongMessage }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.originalBidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.originalAskReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.bidPrice = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.askPrice = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongMessage EXCEPT !.askSize = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Delete Message: 12 bytes                                          *)
(***************************************************************************)

QuoteDeleteMessage ==
    [ nanoseconds             : Sample(4),
      bidReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta : Sample(4) ]

EncodeQuoteDeleteMessage(message) ==
    message.nanoseconds
        \o message.bidReferenceNumberDelta
        \o message.askReferenceNumberDelta

DecodeQuoteDeleteMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    Ok([ nanoseconds             |-> nanoseconds.value,
         bidReferenceNumberDelta |-> bidReferenceNumberDelta.value,
         askReferenceNumberDelta |-> askReferenceNumberDelta.value ], askReferenceNumberDelta.rest)

ZeroQuoteDeleteMessage ==
    [ nanoseconds             |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteDeleteMessage ==
    { ZeroQuoteDeleteMessage }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }

(***************************************************************************)
(* Block Delete Message: 10 bytes                                          *)
(***************************************************************************)

BlockDeleteMessage ==
    [ nanoseconds                   : Sample(4),
      numberOfReferenceNumberDeltas : Sample(2),
      referenceNumberDelta          : Sample(4) ]

EncodeBlockDeleteMessage(message) ==
    message.nanoseconds
        \o message.numberOfReferenceNumberDeltas
        \o message.referenceNumberDelta

DecodeBlockDeleteMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET numberOfReferenceNumberDeltas == ReadBytes(nanoseconds.rest, 2) IN IF ~numberOfReferenceNumberDeltas.ok THEN Fail ELSE
    LET referenceNumberDelta == ReadBytes(numberOfReferenceNumberDeltas.rest, 4) IN IF ~referenceNumberDelta.ok THEN Fail ELSE
    Ok([ nanoseconds                   |-> nanoseconds.value,
         numberOfReferenceNumberDeltas |-> numberOfReferenceNumberDeltas.value,
         referenceNumberDelta          |-> referenceNumberDelta.value ], referenceNumberDelta.rest)

ZeroBlockDeleteMessage ==
    [ nanoseconds                   |-> [i \in 1 .. 4 |-> 0],
      numberOfReferenceNumberDeltas |-> [i \in 1 .. 2 |-> 0],
      referenceNumberDelta          |-> [i \in 1 .. 4 |-> 0] ]

(* Block Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedBlockDeleteMessage ==
    { ZeroBlockDeleteMessage }
        \cup { [ZeroBlockDeleteMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroBlockDeleteMessage EXCEPT !.numberOfReferenceNumberDeltas = one] : one \in Sample(2) }
        \cup { [ZeroBlockDeleteMessage EXCEPT !.referenceNumberDelta = one] : one \in Sample(4) }

(***************************************************************************)
(* Non Auction Options Trade Message: 25 bytes                             *)
(***************************************************************************)

NonAuctionOptionsTradeMessage ==
    [ nanoseconds    : Sample(4),
      tradeIndicator : Sample(1),
      optionId       : Sample(4),
      crossNumber    : Sample(4),
      matchNumber    : Sample(4),
      price          : Sample(4),
      volume         : Sample(4) ]

EncodeNonAuctionOptionsTradeMessage(message) ==
    message.nanoseconds
        \o message.tradeIndicator
        \o message.optionId
        \o message.crossNumber
        \o message.matchNumber
        \o message.price
        \o message.volume

DecodeNonAuctionOptionsTradeMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET tradeIndicator == ReadBytes(nanoseconds.rest, 1) IN IF ~tradeIndicator.ok THEN Fail ELSE
    LET optionId == ReadBytes(tradeIndicator.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(optionId.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET price == ReadBytes(matchNumber.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ nanoseconds    |-> nanoseconds.value,
         tradeIndicator |-> tradeIndicator.value,
         optionId       |-> optionId.value,
         crossNumber    |-> crossNumber.value,
         matchNumber    |-> matchNumber.value,
         price          |-> price.value,
         volume         |-> volume.value ], volume.rest)

ZeroNonAuctionOptionsTradeMessage ==
    [ nanoseconds    |-> [i \in 1 .. 4 |-> 0],
      tradeIndicator |-> [i \in 1 .. 1 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      crossNumber    |-> [i \in 1 .. 4 |-> 0],
      matchNumber    |-> [i \in 1 .. 4 |-> 0],
      price          |-> [i \in 1 .. 4 |-> 0],
      volume         |-> [i \in 1 .. 4 |-> 0] ]

(* Non Auction Options Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedNonAuctionOptionsTradeMessage ==
    { ZeroNonAuctionOptionsTradeMessage }
        \cup { [ZeroNonAuctionOptionsTradeMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroNonAuctionOptionsTradeMessage EXCEPT !.tradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNonAuctionOptionsTradeMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroNonAuctionOptionsTradeMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroNonAuctionOptionsTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroNonAuctionOptionsTradeMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroNonAuctionOptionsTradeMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Options Cross Trade Message: 25 bytes                                   *)
(***************************************************************************)

OptionsCrossTradeMessage ==
    [ nanoseconds : Sample(4),
      optionId    : Sample(4),
      crossNumber : Sample(4),
      matchNumber : Sample(4),
      crossType   : Sample(1),
      price       : Sample(4),
      volume      : Sample(4) ]

EncodeOptionsCrossTradeMessage(message) ==
    message.nanoseconds
        \o message.optionId
        \o message.crossNumber
        \o message.matchNumber
        \o message.crossType
        \o message.price
        \o message.volume

DecodeOptionsCrossTradeMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET optionId == ReadBytes(nanoseconds.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(optionId.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET crossType == ReadBytes(matchNumber.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET price == ReadBytes(crossType.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET volume == ReadBytes(price.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         optionId    |-> optionId.value,
         crossNumber |-> crossNumber.value,
         matchNumber |-> matchNumber.value,
         crossType   |-> crossType.value,
         price       |-> price.value,
         volume      |-> volume.value ], volume.rest)

ZeroOptionsCrossTradeMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      optionId    |-> [i \in 1 .. 4 |-> 0],
      crossNumber |-> [i \in 1 .. 4 |-> 0],
      matchNumber |-> [i \in 1 .. 4 |-> 0],
      crossType   |-> [i \in 1 .. 1 |-> 0],
      price       |-> [i \in 1 .. 4 |-> 0],
      volume      |-> [i \in 1 .. 4 |-> 0] ]

(* Options Cross Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsCrossTradeMessage ==
    { ZeroOptionsCrossTradeMessage }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Broken Trade Order Executed Message: 12 bytes                           *)
(***************************************************************************)

BrokenTradeOrderExecutedMessage ==
    [ nanoseconds : Sample(4),
      crossNumber : Sample(4),
      matchNumber : Sample(4) ]

EncodeBrokenTradeOrderExecutedMessage(message) ==
    message.nanoseconds
        \o message.crossNumber
        \o message.matchNumber

DecodeBrokenTradeOrderExecutedMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(nanoseconds.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         crossNumber |-> crossNumber.value,
         matchNumber |-> matchNumber.value ], matchNumber.rest)

ZeroBrokenTradeOrderExecutedMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      crossNumber |-> [i \in 1 .. 4 |-> 0],
      matchNumber |-> [i \in 1 .. 4 |-> 0] ]

(* Broken Trade Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeOrderExecutedMessage ==
    { ZeroBrokenTradeOrderExecutedMessage }
        \cup { [ZeroBrokenTradeOrderExecutedMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeOrderExecutedMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeOrderExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Auction Notification Message: 30 bytes                                  *)
(***************************************************************************)

AuctionNotificationMessage ==
    [ nanoseconds        : Sample(4),
      auctionId          : Sample(4),
      auctionType        : Sample(1),
      pairedContracts    : Sample(4),
      imbalanceDirection : Sample(1),
      optionId           : Sample(4),
      imbalancePrice     : Sample(4),
      imbalanceVolume    : Sample(4),
      customerIndicator  : Sample(1),
      reserved3          : Sample(3) ]

EncodeAuctionNotificationMessage(message) ==
    message.nanoseconds
        \o message.auctionId
        \o message.auctionType
        \o message.pairedContracts
        \o message.imbalanceDirection
        \o message.optionId
        \o message.imbalancePrice
        \o message.imbalanceVolume
        \o message.customerIndicator
        \o message.reserved3

DecodeAuctionNotificationMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET auctionId == ReadBytes(nanoseconds.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET auctionType == ReadBytes(auctionId.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET pairedContracts == ReadBytes(auctionType.rest, 4) IN IF ~pairedContracts.ok THEN Fail ELSE
    LET imbalanceDirection == ReadBytes(pairedContracts.rest, 1) IN IF ~imbalanceDirection.ok THEN Fail ELSE
    LET optionId == ReadBytes(imbalanceDirection.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET imbalancePrice == ReadBytes(optionId.rest, 4) IN IF ~imbalancePrice.ok THEN Fail ELSE
    LET imbalanceVolume == ReadBytes(imbalancePrice.rest, 4) IN IF ~imbalanceVolume.ok THEN Fail ELSE
    LET customerIndicator == ReadBytes(imbalanceVolume.rest, 1) IN IF ~customerIndicator.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(customerIndicator.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    Ok([ nanoseconds        |-> nanoseconds.value,
         auctionId          |-> auctionId.value,
         auctionType        |-> auctionType.value,
         pairedContracts    |-> pairedContracts.value,
         imbalanceDirection |-> imbalanceDirection.value,
         optionId           |-> optionId.value,
         imbalancePrice     |-> imbalancePrice.value,
         imbalanceVolume    |-> imbalanceVolume.value,
         customerIndicator  |-> customerIndicator.value,
         reserved3          |-> reserved3.value ], reserved3.rest)

ZeroAuctionNotificationMessage ==
    [ nanoseconds        |-> [i \in 1 .. 4 |-> 0],
      auctionId          |-> [i \in 1 .. 4 |-> 0],
      auctionType        |-> [i \in 1 .. 1 |-> 0],
      pairedContracts    |-> [i \in 1 .. 4 |-> 0],
      imbalanceDirection |-> [i \in 1 .. 1 |-> 0],
      optionId           |-> [i \in 1 .. 4 |-> 0],
      imbalancePrice     |-> [i \in 1 .. 4 |-> 0],
      imbalanceVolume    |-> [i \in 1 .. 4 |-> 0],
      customerIndicator  |-> [i \in 1 .. 1 |-> 0],
      reserved3          |-> [i \in 1 .. 3 |-> 0] ]

(* Auction Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionNotificationMessage ==
    { ZeroAuctionNotificationMessage }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.pairedContracts = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.imbalanceDirection = one] : one \in Sample(1) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.imbalancePrice = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.imbalanceVolume = one] : one \in Sample(4) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.customerIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAuctionNotificationMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }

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

SecondsMessageCode == 84  \* "T"
SystemEventMessageCode == 83  \* "S"
BaseReferenceMessageCode == 76  \* "L"
OptionDirectoryMessageCode == 82  \* "R"
TradingActionMessageCode == 72  \* "H"
SecurityOpenMessageCode == 79  \* "O"
AddOrderShortMessageCode == 97  \* "a"
AddOrderLongMessageCode == 65  \* "A"
AddQuoteShortMessageCode == 106  \* "j"
AddQuoteLongMessageCode == 74  \* "J"
SingleSideExecutedMessageCode == 69  \* "E"
SingleSideExecutedWithPriceMessageCode == 67  \* "C"
SingleSideCancelMessageCode == 88  \* "X"
SingleSideReplaceShortMessageCode == 117  \* "u"
SingleSideReplaceLongMessageCode == 85  \* "U"
OrderReplaceShortMessageCode == 118  \* "v"
OrderReplaceLongMessageCode == 86  \* "V"
SingleSideDeleteMessageCode == 68  \* "D"
SingleSideUpdateMessageCode == 71  \* "G"
QuoteReplaceShortMessageCode == 107  \* "k"
QuoteReplaceLongMessageCode == 75  \* "K"
QuoteDeleteMessageCode == 89  \* "Y"
BlockDeleteMessageCode == 90  \* "Z"
NonAuctionOptionsTradeMessageCode == 80  \* "P"
OptionsCrossTradeMessageCode == 81  \* "Q"
BrokenTradeOrderExecutedMessageCode == 66  \* "B"
AuctionNotificationMessageCode == 73  \* "I"
EndOfReplaySequenceMessageCode == 77  \* "M"

SequencedMessage ==
    [ tag : {SecondsMessageCode}, body : SecondsMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {BaseReferenceMessageCode}, body : BaseReferenceMessage ]
        \cup [ tag : {OptionDirectoryMessageCode}, body : OptionDirectoryMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {SecurityOpenMessageCode}, body : SecurityOpenMessage ]
        \cup [ tag : {AddOrderShortMessageCode}, body : AddOrderShortMessage ]
        \cup [ tag : {AddOrderLongMessageCode}, body : AddOrderLongMessage ]
        \cup [ tag : {AddQuoteShortMessageCode}, body : AddQuoteShortMessage ]
        \cup [ tag : {AddQuoteLongMessageCode}, body : AddQuoteLongMessage ]
        \cup [ tag : {SingleSideExecutedMessageCode}, body : SingleSideExecutedMessage ]
        \cup [ tag : {SingleSideExecutedWithPriceMessageCode}, body : SingleSideExecutedWithPriceMessage ]
        \cup [ tag : {SingleSideCancelMessageCode}, body : SingleSideCancelMessage ]
        \cup [ tag : {SingleSideReplaceShortMessageCode}, body : SingleSideReplaceShortMessage ]
        \cup [ tag : {SingleSideReplaceLongMessageCode}, body : SingleSideReplaceLongMessage ]
        \cup [ tag : {OrderReplaceShortMessageCode}, body : OrderReplaceShortMessage ]
        \cup [ tag : {OrderReplaceLongMessageCode}, body : OrderReplaceLongMessage ]
        \cup [ tag : {SingleSideDeleteMessageCode}, body : SingleSideDeleteMessage ]
        \cup [ tag : {SingleSideUpdateMessageCode}, body : SingleSideUpdateMessage ]
        \cup [ tag : {QuoteReplaceShortMessageCode}, body : QuoteReplaceShortMessage ]
        \cup [ tag : {QuoteReplaceLongMessageCode}, body : QuoteReplaceLongMessage ]
        \cup [ tag : {QuoteDeleteMessageCode}, body : QuoteDeleteMessage ]
        \cup [ tag : {BlockDeleteMessageCode}, body : BlockDeleteMessage ]
        \cup [ tag : {NonAuctionOptionsTradeMessageCode}, body : NonAuctionOptionsTradeMessage ]
        \cup [ tag : {OptionsCrossTradeMessageCode}, body : OptionsCrossTradeMessage ]
        \cup [ tag : {BrokenTradeOrderExecutedMessageCode}, body : BrokenTradeOrderExecutedMessage ]
        \cup [ tag : {AuctionNotificationMessageCode}, body : AuctionNotificationMessage ]
        \cup [ tag : {EndOfReplaySequenceMessageCode}, body : EndOfReplaySequenceMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = SecondsMessageCode -> EncodeSecondsMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = BaseReferenceMessageCode -> EncodeBaseReferenceMessage(message.body)
      [] message.tag = OptionDirectoryMessageCode -> EncodeOptionDirectoryMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = SecurityOpenMessageCode -> EncodeSecurityOpenMessage(message.body)
      [] message.tag = AddOrderShortMessageCode -> EncodeAddOrderShortMessage(message.body)
      [] message.tag = AddOrderLongMessageCode -> EncodeAddOrderLongMessage(message.body)
      [] message.tag = AddQuoteShortMessageCode -> EncodeAddQuoteShortMessage(message.body)
      [] message.tag = AddQuoteLongMessageCode -> EncodeAddQuoteLongMessage(message.body)
      [] message.tag = SingleSideExecutedMessageCode -> EncodeSingleSideExecutedMessage(message.body)
      [] message.tag = SingleSideExecutedWithPriceMessageCode -> EncodeSingleSideExecutedWithPriceMessage(message.body)
      [] message.tag = SingleSideCancelMessageCode -> EncodeSingleSideCancelMessage(message.body)
      [] message.tag = SingleSideReplaceShortMessageCode -> EncodeSingleSideReplaceShortMessage(message.body)
      [] message.tag = SingleSideReplaceLongMessageCode -> EncodeSingleSideReplaceLongMessage(message.body)
      [] message.tag = OrderReplaceShortMessageCode -> EncodeOrderReplaceShortMessage(message.body)
      [] message.tag = OrderReplaceLongMessageCode -> EncodeOrderReplaceLongMessage(message.body)
      [] message.tag = SingleSideDeleteMessageCode -> EncodeSingleSideDeleteMessage(message.body)
      [] message.tag = SingleSideUpdateMessageCode -> EncodeSingleSideUpdateMessage(message.body)
      [] message.tag = QuoteReplaceShortMessageCode -> EncodeQuoteReplaceShortMessage(message.body)
      [] message.tag = QuoteReplaceLongMessageCode -> EncodeQuoteReplaceLongMessage(message.body)
      [] message.tag = QuoteDeleteMessageCode -> EncodeQuoteDeleteMessage(message.body)
      [] message.tag = BlockDeleteMessageCode -> EncodeBlockDeleteMessage(message.body)
      [] message.tag = NonAuctionOptionsTradeMessageCode -> EncodeNonAuctionOptionsTradeMessage(message.body)
      [] message.tag = OptionsCrossTradeMessageCode -> EncodeOptionsCrossTradeMessage(message.body)
      [] message.tag = BrokenTradeOrderExecutedMessageCode -> EncodeBrokenTradeOrderExecutedMessage(message.body)
      [] message.tag = AuctionNotificationMessageCode -> EncodeAuctionNotificationMessage(message.body)
      [] message.tag = EndOfReplaySequenceMessageCode -> EncodeEndOfReplaySequenceMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = SecondsMessageCode -> DecodeSecondsMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = BaseReferenceMessageCode -> DecodeBaseReferenceMessage(bytes)
              [] tag = OptionDirectoryMessageCode -> DecodeOptionDirectoryMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = SecurityOpenMessageCode -> DecodeSecurityOpenMessage(bytes)
              [] tag = AddOrderShortMessageCode -> DecodeAddOrderShortMessage(bytes)
              [] tag = AddOrderLongMessageCode -> DecodeAddOrderLongMessage(bytes)
              [] tag = AddQuoteShortMessageCode -> DecodeAddQuoteShortMessage(bytes)
              [] tag = AddQuoteLongMessageCode -> DecodeAddQuoteLongMessage(bytes)
              [] tag = SingleSideExecutedMessageCode -> DecodeSingleSideExecutedMessage(bytes)
              [] tag = SingleSideExecutedWithPriceMessageCode -> DecodeSingleSideExecutedWithPriceMessage(bytes)
              [] tag = SingleSideCancelMessageCode -> DecodeSingleSideCancelMessage(bytes)
              [] tag = SingleSideReplaceShortMessageCode -> DecodeSingleSideReplaceShortMessage(bytes)
              [] tag = SingleSideReplaceLongMessageCode -> DecodeSingleSideReplaceLongMessage(bytes)
              [] tag = OrderReplaceShortMessageCode -> DecodeOrderReplaceShortMessage(bytes)
              [] tag = OrderReplaceLongMessageCode -> DecodeOrderReplaceLongMessage(bytes)
              [] tag = SingleSideDeleteMessageCode -> DecodeSingleSideDeleteMessage(bytes)
              [] tag = SingleSideUpdateMessageCode -> DecodeSingleSideUpdateMessage(bytes)
              [] tag = QuoteReplaceShortMessageCode -> DecodeQuoteReplaceShortMessage(bytes)
              [] tag = QuoteReplaceLongMessageCode -> DecodeQuoteReplaceLongMessage(bytes)
              [] tag = QuoteDeleteMessageCode -> DecodeQuoteDeleteMessage(bytes)
              [] tag = BlockDeleteMessageCode -> DecodeBlockDeleteMessage(bytes)
              [] tag = NonAuctionOptionsTradeMessageCode -> DecodeNonAuctionOptionsTradeMessage(bytes)
              [] tag = OptionsCrossTradeMessageCode -> DecodeOptionsCrossTradeMessage(bytes)
              [] tag = BrokenTradeOrderExecutedMessageCode -> DecodeBrokenTradeOrderExecutedMessage(bytes)
              [] tag = AuctionNotificationMessageCode -> DecodeAuctionNotificationMessage(bytes)
              [] tag = EndOfReplaySequenceMessageCode -> DecodeEndOfReplaySequenceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> SecondsMessageCode, body |-> ZeroSecondsMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> SecondsMessageCode, body |-> one] : one \in CheckedSecondsMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> BaseReferenceMessageCode, body |-> one] : one \in CheckedBaseReferenceMessage }
        \cup { [tag |-> OptionDirectoryMessageCode, body |-> one] : one \in CheckedOptionDirectoryMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> SecurityOpenMessageCode, body |-> one] : one \in CheckedSecurityOpenMessage }
        \cup { [tag |-> AddOrderShortMessageCode, body |-> one] : one \in CheckedAddOrderShortMessage }
        \cup { [tag |-> AddOrderLongMessageCode, body |-> one] : one \in CheckedAddOrderLongMessage }
        \cup { [tag |-> AddQuoteShortMessageCode, body |-> one] : one \in CheckedAddQuoteShortMessage }
        \cup { [tag |-> AddQuoteLongMessageCode, body |-> one] : one \in CheckedAddQuoteLongMessage }
        \cup { [tag |-> SingleSideExecutedMessageCode, body |-> one] : one \in CheckedSingleSideExecutedMessage }
        \cup { [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> one] : one \in CheckedSingleSideExecutedWithPriceMessage }
        \cup { [tag |-> SingleSideCancelMessageCode, body |-> one] : one \in CheckedSingleSideCancelMessage }
        \cup { [tag |-> SingleSideReplaceShortMessageCode, body |-> one] : one \in CheckedSingleSideReplaceShortMessage }
        \cup { [tag |-> SingleSideReplaceLongMessageCode, body |-> one] : one \in CheckedSingleSideReplaceLongMessage }
        \cup { [tag |-> OrderReplaceShortMessageCode, body |-> one] : one \in CheckedOrderReplaceShortMessage }
        \cup { [tag |-> OrderReplaceLongMessageCode, body |-> one] : one \in CheckedOrderReplaceLongMessage }
        \cup { [tag |-> SingleSideDeleteMessageCode, body |-> one] : one \in CheckedSingleSideDeleteMessage }
        \cup { [tag |-> SingleSideUpdateMessageCode, body |-> one] : one \in CheckedSingleSideUpdateMessage }
        \cup { [tag |-> QuoteReplaceShortMessageCode, body |-> one] : one \in CheckedQuoteReplaceShortMessage }
        \cup { [tag |-> QuoteReplaceLongMessageCode, body |-> one] : one \in CheckedQuoteReplaceLongMessage }
        \cup { [tag |-> QuoteDeleteMessageCode, body |-> one] : one \in CheckedQuoteDeleteMessage }
        \cup { [tag |-> BlockDeleteMessageCode, body |-> one] : one \in CheckedBlockDeleteMessage }
        \cup { [tag |-> NonAuctionOptionsTradeMessageCode, body |-> one] : one \in CheckedNonAuctionOptionsTradeMessage }
        \cup { [tag |-> OptionsCrossTradeMessageCode, body |-> one] : one \in CheckedOptionsCrossTradeMessage }
        \cup { [tag |-> BrokenTradeOrderExecutedMessageCode, body |-> one] : one \in CheckedBrokenTradeOrderExecutedMessage }
        \cup { [tag |-> AuctionNotificationMessageCode, body |-> one] : one \in CheckedAuctionNotificationMessage }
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

(* Every Seconds Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecondsMessage ==
    \A message \in CheckedSecondsMessage :
        LET read == DecodeSecondsMessage(EncodeSecondsMessage(message))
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

(* Every Base Reference Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBaseReferenceMessage ==
    \A message \in CheckedBaseReferenceMessage :
        LET read == DecodeBaseReferenceMessage(EncodeBaseReferenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionDirectoryMessage ==
    \A message \in CheckedOptionDirectoryMessage :
        LET read == DecodeOptionDirectoryMessage(EncodeOptionDirectoryMessage(message))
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

(* Every Security Open Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityOpenMessage ==
    \A message \in CheckedSecurityOpenMessage :
        LET read == DecodeSecurityOpenMessage(EncodeSecurityOpenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderShortMessage ==
    \A message \in CheckedAddOrderShortMessage :
        LET read == DecodeAddOrderShortMessage(EncodeAddOrderShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderLongMessage ==
    \A message \in CheckedAddOrderLongMessage :
        LET read == DecodeAddOrderLongMessage(EncodeAddOrderLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteShortMessage ==
    \A message \in CheckedAddQuoteShortMessage :
        LET read == DecodeAddQuoteShortMessage(EncodeAddQuoteShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteLongMessage ==
    \A message \in CheckedAddQuoteLongMessage :
        LET read == DecodeAddQuoteLongMessage(EncodeAddQuoteLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideExecutedMessage ==
    \A message \in CheckedSingleSideExecutedMessage :
        LET read == DecodeSingleSideExecutedMessage(EncodeSingleSideExecutedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Executed With Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideExecutedWithPriceMessage ==
    \A message \in CheckedSingleSideExecutedWithPriceMessage :
        LET read == DecodeSingleSideExecutedWithPriceMessage(EncodeSingleSideExecutedWithPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideCancelMessage ==
    \A message \in CheckedSingleSideCancelMessage :
        LET read == DecodeSingleSideCancelMessage(EncodeSingleSideCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Replace Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideReplaceShortMessage ==
    \A message \in CheckedSingleSideReplaceShortMessage :
        LET read == DecodeSingleSideReplaceShortMessage(EncodeSingleSideReplaceShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Replace Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideReplaceLongMessage ==
    \A message \in CheckedSingleSideReplaceLongMessage :
        LET read == DecodeSingleSideReplaceLongMessage(EncodeSingleSideReplaceLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Replace Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceShortMessage ==
    \A message \in CheckedOrderReplaceShortMessage :
        LET read == DecodeOrderReplaceShortMessage(EncodeOrderReplaceShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Replace Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceLongMessage ==
    \A message \in CheckedOrderReplaceLongMessage :
        LET read == DecodeOrderReplaceLongMessage(EncodeOrderReplaceLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideDeleteMessage ==
    \A message \in CheckedSingleSideDeleteMessage :
        LET read == DecodeSingleSideDeleteMessage(EncodeSingleSideDeleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideUpdateMessage ==
    \A message \in CheckedSingleSideUpdateMessage :
        LET read == DecodeSingleSideUpdateMessage(EncodeSingleSideUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Replace Short Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteReplaceShortMessage ==
    \A message \in CheckedQuoteReplaceShortMessage :
        LET read == DecodeQuoteReplaceShortMessage(EncodeQuoteReplaceShortMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Replace Long Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteReplaceLongMessage ==
    \A message \in CheckedQuoteReplaceLongMessage :
        LET read == DecodeQuoteReplaceLongMessage(EncodeQuoteReplaceLongMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteDeleteMessage ==
    \A message \in CheckedQuoteDeleteMessage :
        LET read == DecodeQuoteDeleteMessage(EncodeQuoteDeleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockDeleteMessage ==
    \A message \in CheckedBlockDeleteMessage :
        LET read == DecodeBlockDeleteMessage(EncodeBlockDeleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Non Auction Options Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNonAuctionOptionsTradeMessage ==
    \A message \in CheckedNonAuctionOptionsTradeMessage :
        LET read == DecodeNonAuctionOptionsTradeMessage(EncodeNonAuctionOptionsTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Options Cross Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsCrossTradeMessage ==
    \A message \in CheckedOptionsCrossTradeMessage :
        LET read == DecodeOptionsCrossTradeMessage(EncodeOptionsCrossTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Trade Order Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenTradeOrderExecutedMessage ==
    \A message \in CheckedBrokenTradeOrderExecutedMessage :
        LET read == DecodeBrokenTradeOrderExecutedMessage(EncodeBrokenTradeOrderExecutedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionNotificationMessage ==
    \A message \in CheckedAuctionNotificationMessage :
        LET read == DecodeAuctionNotificationMessage(EncodeAuctionNotificationMessage(message))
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

(* Seconds Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecondsMessage ==
    << [ value |-> [ second |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Seconds Message writes every byte where the model places it, and reads it from there *)
LayoutSecondsMessage ==
    \A at \in DOMAIN LaidSecondsMessage :
        LET laid == LaidSecondsMessage[at]
            read == DecodeSecondsMessage(laid.sent)
        IN  /\ EncodeSecondsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     eventCode   |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Base Reference Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBaseReferenceMessage ==
    << [ value |-> [ nanoseconds         |-> Placed(1, 4),
                     baseReferenceNumber |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Base Reference Message writes every byte where the model places it, and reads it from there *)
LayoutBaseReferenceMessage ==
    \A at \in DOMAIN LaidBaseReferenceMessage :
        LET laid == LaidBaseReferenceMessage[at]
            read == DecodeBaseReferenceMessage(laid.sent)
        IN  /\ EncodeBaseReferenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionDirectoryMessage ==
    << [ value |-> [ nanoseconds         |-> Placed(1, 4),
                     optionId            |-> Placed(5, 4),
                     securitySymbol      |-> Placed(9, 6),
                     expirationYear      |-> Placed(15, 1),
                     expirationMonth     |-> Placed(16, 1),
                     expirationDate      |-> Placed(17, 1),
                     explicitStrikePrice |-> Placed(18, 4),
                     optionType          |-> Placed(22, 1),
                     source              |-> Placed(23, 1),
                     underlyingSymbol    |-> Placed(24, 13),
                     optionsClosingType  |-> Placed(37, 1),
                     tradable            |-> Placed(38, 1),
                     mpv                 |-> Placed(39, 1) ],
         sent  |-> Placed(1, 39) ] >>

(* Option Directory Message writes every byte where the model places it, and reads it from there *)
LayoutOptionDirectoryMessage ==
    \A at \in DOMAIN LaidOptionDirectoryMessage :
        LET laid == LaidOptionDirectoryMessage[at]
            read == DecodeOptionDirectoryMessage(laid.sent)
        IN  /\ EncodeOptionDirectoryMessage(laid.value) = laid.sent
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

(* Security Open Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityOpenMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     optionId    |-> Placed(5, 4),
                     openState   |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Security Open Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityOpenMessage ==
    \A at \in DOMAIN LaidSecurityOpenMessage :
        LET laid == LaidSecurityOpenMessage[at]
            read == DecodeSecurityOpenMessage(laid.sent)
        IN  /\ EncodeSecurityOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderShortMessage ==
    << [ value |-> [ nanoseconds               |-> Placed(1, 4),
                     orderReferenceNumberDelta |-> Placed(5, 4),
                     marketSide                |-> Placed(9, 1),
                     optionId                  |-> Placed(10, 4),
                     shortPrice                |-> Placed(14, 2),
                     shortVolume               |-> Placed(16, 2),
                     orderId                   |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Add Order Short Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderShortMessage ==
    \A at \in DOMAIN LaidAddOrderShortMessage :
        LET laid == LaidAddOrderShortMessage[at]
            read == DecodeAddOrderShortMessage(laid.sent)
        IN  /\ EncodeAddOrderShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderLongMessage ==
    << [ value |-> [ nanoseconds               |-> Placed(1, 4),
                     orderReferenceNumberDelta |-> Placed(5, 4),
                     marketSide                |-> Placed(9, 1),
                     optionId                  |-> Placed(10, 4),
                     price                     |-> Placed(14, 4),
                     volume                    |-> Placed(18, 4),
                     orderId                   |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Add Order Long Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderLongMessage ==
    \A at \in DOMAIN LaidAddOrderLongMessage :
        LET laid == LaidAddOrderLongMessage[at]
            read == DecodeAddOrderLongMessage(laid.sent)
        IN  /\ EncodeAddOrderLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteShortMessage ==
    << [ value |-> [ nanoseconds             |-> Placed(1, 4),
                     bidReferenceNumberDelta |-> Placed(5, 4),
                     askReferenceNumberDelta |-> Placed(9, 4),
                     optionId                |-> Placed(13, 4),
                     shortBidPrice           |-> Placed(17, 2),
                     shortBidSize            |-> Placed(19, 2),
                     shortAskPrice           |-> Placed(21, 2),
                     shortAskSize            |-> Placed(23, 2) ],
         sent  |-> Placed(1, 24) ] >>

(* Add Quote Short Message writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteShortMessage ==
    \A at \in DOMAIN LaidAddQuoteShortMessage :
        LET laid == LaidAddQuoteShortMessage[at]
            read == DecodeAddQuoteShortMessage(laid.sent)
        IN  /\ EncodeAddQuoteShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteLongMessage ==
    << [ value |-> [ nanoseconds             |-> Placed(1, 4),
                     bidReferenceNumberDelta |-> Placed(5, 4),
                     askReferenceNumberDelta |-> Placed(9, 4),
                     optionId                |-> Placed(13, 4),
                     bidPrice                |-> Placed(17, 4),
                     bidSize                 |-> Placed(21, 4),
                     askPrice                |-> Placed(25, 4),
                     askSize                 |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Add Quote Long Message writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteLongMessage ==
    \A at \in DOMAIN LaidAddQuoteLongMessage :
        LET laid == LaidAddQuoteLongMessage[at]
            read == DecodeAddQuoteLongMessage(laid.sent)
        IN  /\ EncodeAddQuoteLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideExecutedMessage ==
    << [ value |-> [ nanoseconds          |-> Placed(1, 4),
                     referenceNumberDelta |-> Placed(5, 4),
                     executedContracts    |-> Placed(9, 4),
                     crossNumber          |-> Placed(13, 4),
                     matchNumber          |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Single Side Executed Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideExecutedMessage ==
    \A at \in DOMAIN LaidSingleSideExecutedMessage :
        LET laid == LaidSingleSideExecutedMessage[at]
            read == DecodeSingleSideExecutedMessage(laid.sent)
        IN  /\ EncodeSingleSideExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Executed With Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideExecutedWithPriceMessage ==
    << [ value |-> [ nanoseconds          |-> Placed(1, 4),
                     referenceNumberDelta |-> Placed(5, 4),
                     crossNumber          |-> Placed(9, 4),
                     matchNumber          |-> Placed(13, 4),
                     printable            |-> Placed(17, 1),
                     price                |-> Placed(18, 4),
                     volume               |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Single Side Executed With Price Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideExecutedWithPriceMessage ==
    \A at \in DOMAIN LaidSingleSideExecutedWithPriceMessage :
        LET laid == LaidSingleSideExecutedWithPriceMessage[at]
            read == DecodeSingleSideExecutedWithPriceMessage(laid.sent)
        IN  /\ EncodeSingleSideExecutedWithPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideCancelMessage ==
    << [ value |-> [ nanoseconds          |-> Placed(1, 4),
                     referenceNumberDelta |-> Placed(5, 4),
                     cancelledContracts   |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Single Side Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideCancelMessage ==
    \A at \in DOMAIN LaidSingleSideCancelMessage :
        LET laid == LaidSingleSideCancelMessage[at]
            read == DecodeSingleSideCancelMessage(laid.sent)
        IN  /\ EncodeSingleSideCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Replace Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideReplaceShortMessage ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     shortPrice                   |-> Placed(13, 2),
                     shortVolume                  |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Single Side Replace Short Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideReplaceShortMessage ==
    \A at \in DOMAIN LaidSingleSideReplaceShortMessage :
        LET laid == LaidSingleSideReplaceShortMessage[at]
            read == DecodeSingleSideReplaceShortMessage(laid.sent)
        IN  /\ EncodeSingleSideReplaceShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Replace Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideReplaceLongMessage ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     price                        |-> Placed(13, 4),
                     volume                       |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Single Side Replace Long Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideReplaceLongMessage ==
    \A at \in DOMAIN LaidSingleSideReplaceLongMessage :
        LET laid == LaidSingleSideReplaceLongMessage[at]
            read == DecodeSingleSideReplaceLongMessage(laid.sent)
        IN  /\ EncodeSingleSideReplaceLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceShortMessage ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     shortPrice                   |-> Placed(13, 2),
                     shortVolume                  |-> Placed(15, 2),
                     orderId                      |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Order Replace Short Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceShortMessage ==
    \A at \in DOMAIN LaidOrderReplaceShortMessage :
        LET laid == LaidOrderReplaceShortMessage[at]
            read == DecodeOrderReplaceShortMessage(laid.sent)
        IN  /\ EncodeOrderReplaceShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceLongMessage ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     price                        |-> Placed(13, 4),
                     volume                       |-> Placed(17, 4),
                     orderId                      |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Order Replace Long Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceLongMessage ==
    \A at \in DOMAIN LaidOrderReplaceLongMessage :
        LET laid == LaidOrderReplaceLongMessage[at]
            read == DecodeOrderReplaceLongMessage(laid.sent)
        IN  /\ EncodeOrderReplaceLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideDeleteMessage ==
    << [ value |-> [ nanoseconds          |-> Placed(1, 4),
                     referenceNumberDelta |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Single Side Delete Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideDeleteMessage ==
    \A at \in DOMAIN LaidSingleSideDeleteMessage :
        LET laid == LaidSingleSideDeleteMessage[at]
            read == DecodeSingleSideDeleteMessage(laid.sent)
        IN  /\ EncodeSingleSideDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideUpdateMessage ==
    << [ value |-> [ nanoseconds          |-> Placed(1, 4),
                     referenceNumberDelta |-> Placed(5, 4),
                     changeReason         |-> Placed(9, 1),
                     price                |-> Placed(10, 4),
                     volume               |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Single Side Update Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideUpdateMessage ==
    \A at \in DOMAIN LaidSingleSideUpdateMessage :
        LET laid == LaidSingleSideUpdateMessage[at]
            read == DecodeSingleSideUpdateMessage(laid.sent)
        IN  /\ EncodeSingleSideUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Replace Short Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReplaceShortMessage ==
    << [ value |-> [ nanoseconds                     |-> Placed(1, 4),
                     originalBidReferenceNumberDelta |-> Placed(5, 4),
                     bidReferenceNumberDelta         |-> Placed(9, 4),
                     originalAskReferenceNumberDelta |-> Placed(13, 4),
                     askReferenceNumberDelta         |-> Placed(17, 4),
                     shortBidPrice                   |-> Placed(21, 2),
                     shortBidSize                    |-> Placed(23, 2),
                     shortAskPrice                   |-> Placed(25, 2),
                     shortAskSize                    |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Quote Replace Short Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteReplaceShortMessage ==
    \A at \in DOMAIN LaidQuoteReplaceShortMessage :
        LET laid == LaidQuoteReplaceShortMessage[at]
            read == DecodeQuoteReplaceShortMessage(laid.sent)
        IN  /\ EncodeQuoteReplaceShortMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Replace Long Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReplaceLongMessage ==
    << [ value |-> [ nanoseconds                     |-> Placed(1, 4),
                     originalBidReferenceNumberDelta |-> Placed(5, 4),
                     bidReferenceNumberDelta         |-> Placed(9, 4),
                     originalAskReferenceNumberDelta |-> Placed(13, 4),
                     askReferenceNumberDelta         |-> Placed(17, 4),
                     bidPrice                        |-> Placed(21, 4),
                     bidSize                         |-> Placed(25, 4),
                     askPrice                        |-> Placed(29, 4),
                     askSize                         |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Quote Replace Long Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteReplaceLongMessage ==
    \A at \in DOMAIN LaidQuoteReplaceLongMessage :
        LET laid == LaidQuoteReplaceLongMessage[at]
            read == DecodeQuoteReplaceLongMessage(laid.sent)
        IN  /\ EncodeQuoteReplaceLongMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteDeleteMessage ==
    << [ value |-> [ nanoseconds             |-> Placed(1, 4),
                     bidReferenceNumberDelta |-> Placed(5, 4),
                     askReferenceNumberDelta |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Quote Delete Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteDeleteMessage ==
    \A at \in DOMAIN LaidQuoteDeleteMessage :
        LET laid == LaidQuoteDeleteMessage[at]
            read == DecodeQuoteDeleteMessage(laid.sent)
        IN  /\ EncodeQuoteDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockDeleteMessage ==
    << [ value |-> [ nanoseconds                   |-> Placed(1, 4),
                     numberOfReferenceNumberDeltas |-> Placed(5, 2),
                     referenceNumberDelta          |-> Placed(7, 4) ],
         sent  |-> Placed(1, 10) ] >>

(* Block Delete Message writes every byte where the model places it, and reads it from there *)
LayoutBlockDeleteMessage ==
    \A at \in DOMAIN LaidBlockDeleteMessage :
        LET laid == LaidBlockDeleteMessage[at]
            read == DecodeBlockDeleteMessage(laid.sent)
        IN  /\ EncodeBlockDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Non Auction Options Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNonAuctionOptionsTradeMessage ==
    << [ value |-> [ nanoseconds    |-> Placed(1, 4),
                     tradeIndicator |-> Placed(5, 1),
                     optionId       |-> Placed(6, 4),
                     crossNumber    |-> Placed(10, 4),
                     matchNumber    |-> Placed(14, 4),
                     price          |-> Placed(18, 4),
                     volume         |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Non Auction Options Trade Message writes every byte where the model places it, and reads it from there *)
LayoutNonAuctionOptionsTradeMessage ==
    \A at \in DOMAIN LaidNonAuctionOptionsTradeMessage :
        LET laid == LaidNonAuctionOptionsTradeMessage[at]
            read == DecodeNonAuctionOptionsTradeMessage(laid.sent)
        IN  /\ EncodeNonAuctionOptionsTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Cross Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsCrossTradeMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     optionId    |-> Placed(5, 4),
                     crossNumber |-> Placed(9, 4),
                     matchNumber |-> Placed(13, 4),
                     crossType   |-> Placed(17, 1),
                     price       |-> Placed(18, 4),
                     volume      |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Options Cross Trade Message writes every byte where the model places it, and reads it from there *)
LayoutOptionsCrossTradeMessage ==
    \A at \in DOMAIN LaidOptionsCrossTradeMessage :
        LET laid == LaidOptionsCrossTradeMessage[at]
            read == DecodeOptionsCrossTradeMessage(laid.sent)
        IN  /\ EncodeOptionsCrossTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Trade Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenTradeOrderExecutedMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     crossNumber |-> Placed(5, 4),
                     matchNumber |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Broken Trade Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutBrokenTradeOrderExecutedMessage ==
    \A at \in DOMAIN LaidBrokenTradeOrderExecutedMessage :
        LET laid == LaidBrokenTradeOrderExecutedMessage[at]
            read == DecodeBrokenTradeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeBrokenTradeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionNotificationMessage ==
    << [ value |-> [ nanoseconds        |-> Placed(1, 4),
                     auctionId          |-> Placed(5, 4),
                     auctionType        |-> Placed(9, 1),
                     pairedContracts    |-> Placed(10, 4),
                     imbalanceDirection |-> Placed(14, 1),
                     optionId           |-> Placed(15, 4),
                     imbalancePrice     |-> Placed(19, 4),
                     imbalanceVolume    |-> Placed(23, 4),
                     customerIndicator  |-> Placed(27, 1),
                     reserved3          |-> Placed(28, 3) ],
         sent  |-> Placed(1, 30) ] >>

(* Auction Notification Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionNotificationMessage ==
    \A at \in DOMAIN LaidAuctionNotificationMessage :
        LET laid == LaidAuctionNotificationMessage[at]
            read == DecodeAuctionNotificationMessage(laid.sent)
        IN  /\ EncodeAuctionNotificationMessage(laid.value) = laid.sent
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
    << [ value |-> [ sequencedMessage |-> [tag |-> SecondsMessageCode, body |-> LaidSecondsMessage[1].value] ],
         sent  |-> <<84>> \o LaidSecondsMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BaseReferenceMessageCode, body |-> LaidBaseReferenceMessage[1].value] ],
         sent  |-> <<76>> \o LaidBaseReferenceMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OptionDirectoryMessageCode, body |-> LaidOptionDirectoryMessage[1].value] ],
         sent  |-> <<82>> \o LaidOptionDirectoryMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SecurityOpenMessageCode, body |-> LaidSecurityOpenMessage[1].value] ],
         sent  |-> <<79>> \o LaidSecurityOpenMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AddOrderShortMessageCode, body |-> LaidAddOrderShortMessage[1].value] ],
         sent  |-> <<97>> \o LaidAddOrderShortMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AddOrderLongMessageCode, body |-> LaidAddOrderLongMessage[1].value] ],
         sent  |-> <<65>> \o LaidAddOrderLongMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AddQuoteShortMessageCode, body |-> LaidAddQuoteShortMessage[1].value] ],
         sent  |-> <<106>> \o LaidAddQuoteShortMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AddQuoteLongMessageCode, body |-> LaidAddQuoteLongMessage[1].value] ],
         sent  |-> <<74>> \o LaidAddQuoteLongMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SingleSideExecutedMessageCode, body |-> LaidSingleSideExecutedMessage[1].value] ],
         sent  |-> <<69>> \o LaidSingleSideExecutedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> LaidSingleSideExecutedWithPriceMessage[1].value] ],
         sent  |-> <<67>> \o LaidSingleSideExecutedWithPriceMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SingleSideCancelMessageCode, body |-> LaidSingleSideCancelMessage[1].value] ],
         sent  |-> <<88>> \o LaidSingleSideCancelMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SingleSideReplaceShortMessageCode, body |-> LaidSingleSideReplaceShortMessage[1].value] ],
         sent  |-> <<117>> \o LaidSingleSideReplaceShortMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SingleSideReplaceLongMessageCode, body |-> LaidSingleSideReplaceLongMessage[1].value] ],
         sent  |-> <<85>> \o LaidSingleSideReplaceLongMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderReplaceShortMessageCode, body |-> LaidOrderReplaceShortMessage[1].value] ],
         sent  |-> <<118>> \o LaidOrderReplaceShortMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderReplaceLongMessageCode, body |-> LaidOrderReplaceLongMessage[1].value] ],
         sent  |-> <<86>> \o LaidOrderReplaceLongMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SingleSideDeleteMessageCode, body |-> LaidSingleSideDeleteMessage[1].value] ],
         sent  |-> <<68>> \o LaidSingleSideDeleteMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SingleSideUpdateMessageCode, body |-> LaidSingleSideUpdateMessage[1].value] ],
         sent  |-> <<71>> \o LaidSingleSideUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> QuoteReplaceShortMessageCode, body |-> LaidQuoteReplaceShortMessage[1].value] ],
         sent  |-> <<107>> \o LaidQuoteReplaceShortMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> QuoteReplaceLongMessageCode, body |-> LaidQuoteReplaceLongMessage[1].value] ],
         sent  |-> <<75>> \o LaidQuoteReplaceLongMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> QuoteDeleteMessageCode, body |-> LaidQuoteDeleteMessage[1].value] ],
         sent  |-> <<89>> \o LaidQuoteDeleteMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BlockDeleteMessageCode, body |-> LaidBlockDeleteMessage[1].value] ],
         sent  |-> <<90>> \o LaidBlockDeleteMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> NonAuctionOptionsTradeMessageCode, body |-> LaidNonAuctionOptionsTradeMessage[1].value] ],
         sent  |-> <<80>> \o LaidNonAuctionOptionsTradeMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OptionsCrossTradeMessageCode, body |-> LaidOptionsCrossTradeMessage[1].value] ],
         sent  |-> <<81>> \o LaidOptionsCrossTradeMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BrokenTradeOrderExecutedMessageCode, body |-> LaidBrokenTradeOrderExecutedMessage[1].value] ],
         sent  |-> <<66>> \o LaidBrokenTradeOrderExecutedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AuctionNotificationMessageCode, body |-> LaidAuctionNotificationMessage[1].value] ],
         sent  |-> <<73>> \o LaidAuctionNotificationMessage[1].sent ],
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

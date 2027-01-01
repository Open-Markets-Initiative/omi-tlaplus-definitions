------------------ MODULE PhlxOptions_DepthOfMarket_v1_5 -------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Depth Of Market v1.5                                           *)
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
(*                                                                         *)
(* Note: a Message Count of 0 marks End Of Session and carries no Message. *)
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
(* Add Order Message Short Form: 21 bytes                                  *)
(***************************************************************************)

AddOrderMessageShortForm ==
    [ nanoseconds               : Sample(4),
      orderReferenceNumberDelta : Sample(4),
      marketSide                : Sample(1),
      optionId                  : Sample(4),
      shortPrice                : Sample(2),
      shortVolume               : Sample(2),
      orderId                   : Sample(4) ]

EncodeAddOrderMessageShortForm(message) ==
    message.nanoseconds
        \o message.orderReferenceNumberDelta
        \o message.marketSide
        \o message.optionId
        \o message.shortPrice
        \o message.shortVolume
        \o message.orderId

DecodeAddOrderMessageShortForm(bytes) ==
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

ZeroAddOrderMessageShortForm ==
    [ nanoseconds               |-> [i \in 1 .. 4 |-> 0],
      orderReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      marketSide                |-> [i \in 1 .. 1 |-> 0],
      optionId                  |-> [i \in 1 .. 4 |-> 0],
      shortPrice                |-> [i \in 1 .. 2 |-> 0],
      shortVolume               |-> [i \in 1 .. 2 |-> 0],
      orderId                   |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message Short Form at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessageShortForm ==
    { ZeroAddOrderMessageShortForm }
        \cup { [ZeroAddOrderMessageShortForm EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageShortForm EXCEPT !.orderReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageShortForm EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessageShortForm EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageShortForm EXCEPT !.shortPrice = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMessageShortForm EXCEPT !.shortVolume = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMessageShortForm EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Order Message Long Form: 25 bytes                                   *)
(***************************************************************************)

AddOrderMessageLongForm ==
    [ nanoseconds               : Sample(4),
      orderReferenceNumberDelta : Sample(4),
      marketSide                : Sample(1),
      optionId                  : Sample(4),
      price                     : Sample(4),
      volume                    : Sample(4),
      orderId                   : Sample(4) ]

EncodeAddOrderMessageLongForm(message) ==
    message.nanoseconds
        \o message.orderReferenceNumberDelta
        \o message.marketSide
        \o message.optionId
        \o message.price
        \o message.volume
        \o message.orderId

DecodeAddOrderMessageLongForm(bytes) ==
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

ZeroAddOrderMessageLongForm ==
    [ nanoseconds               |-> [i \in 1 .. 4 |-> 0],
      orderReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      marketSide                |-> [i \in 1 .. 1 |-> 0],
      optionId                  |-> [i \in 1 .. 4 |-> 0],
      price                     |-> [i \in 1 .. 4 |-> 0],
      volume                    |-> [i \in 1 .. 4 |-> 0],
      orderId                   |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message Long Form at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessageLongForm ==
    { ZeroAddOrderMessageLongForm }
        \cup { [ZeroAddOrderMessageLongForm EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageLongForm EXCEPT !.orderReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageLongForm EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessageLongForm EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageLongForm EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageLongForm EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageLongForm EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Quote Message Short Form: 24 bytes                                  *)
(***************************************************************************)

AddQuoteMessageShortForm ==
    [ nanoseconds             : Sample(4),
      bidReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta : Sample(4),
      optionId                : Sample(4),
      bidPrice                : Sample(2),
      shortBidSize            : Sample(2),
      askPrice                : Sample(2),
      shortAskSize            : Sample(2) ]

EncodeAddQuoteMessageShortForm(message) ==
    message.nanoseconds
        \o message.bidReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.optionId
        \o message.bidPrice
        \o message.shortBidSize
        \o message.askPrice
        \o message.shortAskSize

DecodeAddQuoteMessageShortForm(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET optionId == ReadBytes(askReferenceNumberDelta.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(optionId.rest, 2) IN IF ~bidPrice.ok THEN Fail ELSE
    LET shortBidSize == ReadBytes(bidPrice.rest, 2) IN IF ~shortBidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(shortBidSize.rest, 2) IN IF ~askPrice.ok THEN Fail ELSE
    LET shortAskSize == ReadBytes(askPrice.rest, 2) IN IF ~shortAskSize.ok THEN Fail ELSE
    Ok([ nanoseconds             |-> nanoseconds.value,
         bidReferenceNumberDelta |-> bidReferenceNumberDelta.value,
         askReferenceNumberDelta |-> askReferenceNumberDelta.value,
         optionId                |-> optionId.value,
         bidPrice                |-> bidPrice.value,
         shortBidSize            |-> shortBidSize.value,
         askPrice                |-> askPrice.value,
         shortAskSize            |-> shortAskSize.value ], shortAskSize.rest)

ZeroAddQuoteMessageShortForm ==
    [ nanoseconds             |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      optionId                |-> [i \in 1 .. 4 |-> 0],
      bidPrice                |-> [i \in 1 .. 2 |-> 0],
      shortBidSize            |-> [i \in 1 .. 2 |-> 0],
      askPrice                |-> [i \in 1 .. 2 |-> 0],
      shortAskSize            |-> [i \in 1 .. 2 |-> 0] ]

(* Add Quote Message Short Form at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteMessageShortForm ==
    { ZeroAddQuoteMessageShortForm }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.bidPrice = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.shortBidSize = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.askPrice = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageShortForm EXCEPT !.shortAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Quote Message Long Form: 32 bytes                                   *)
(***************************************************************************)

AddQuoteMessageLongForm ==
    [ nanoseconds             : Sample(4),
      bidReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta : Sample(4),
      optionId                : Sample(4),
      bid                     : Sample(4),
      bidSize                 : Sample(4),
      ask                     : Sample(4),
      askSize                 : Sample(4) ]

EncodeAddQuoteMessageLongForm(message) ==
    message.nanoseconds
        \o message.bidReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.optionId
        \o message.bid
        \o message.bidSize
        \o message.ask
        \o message.askSize

DecodeAddQuoteMessageLongForm(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET optionId == ReadBytes(askReferenceNumberDelta.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET bid == ReadBytes(optionId.rest, 4) IN IF ~bid.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bid.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET ask == ReadBytes(bidSize.rest, 4) IN IF ~ask.ok THEN Fail ELSE
    LET askSize == ReadBytes(ask.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    Ok([ nanoseconds             |-> nanoseconds.value,
         bidReferenceNumberDelta |-> bidReferenceNumberDelta.value,
         askReferenceNumberDelta |-> askReferenceNumberDelta.value,
         optionId                |-> optionId.value,
         bid                     |-> bid.value,
         bidSize                 |-> bidSize.value,
         ask                     |-> ask.value,
         askSize                 |-> askSize.value ], askSize.rest)

ZeroAddQuoteMessageLongForm ==
    [ nanoseconds             |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      optionId                |-> [i \in 1 .. 4 |-> 0],
      bid                     |-> [i \in 1 .. 4 |-> 0],
      bidSize                 |-> [i \in 1 .. 4 |-> 0],
      ask                     |-> [i \in 1 .. 4 |-> 0],
      askSize                 |-> [i \in 1 .. 4 |-> 0] ]

(* Add Quote Message Long Form at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteMessageLongForm ==
    { ZeroAddQuoteMessageLongForm }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.bid = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.ask = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongForm EXCEPT !.askSize = one] : one \in Sample(4) }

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
(* Single Side Replace Message Short Form: 16 bytes                        *)
(***************************************************************************)

SingleSideReplaceMessageShortForm ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      shortPrice                   : Sample(2),
      shortVolume                  : Sample(2) ]

EncodeSingleSideReplaceMessageShortForm(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.shortPrice
        \o message.shortVolume

DecodeSingleSideReplaceMessageShortForm(bytes) ==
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

ZeroSingleSideReplaceMessageShortForm ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      shortPrice                   |-> [i \in 1 .. 2 |-> 0],
      shortVolume                  |-> [i \in 1 .. 2 |-> 0] ]

(* Single Side Replace Message Short Form at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideReplaceMessageShortForm ==
    { ZeroSingleSideReplaceMessageShortForm }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.shortPrice = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.shortVolume = one] : one \in Sample(2) }

(***************************************************************************)
(* Single Side Replace Message Long Form: 20 bytes                         *)
(***************************************************************************)

SingleSideReplaceMessageLongForm ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      price                        : Sample(4),
      volume                       : Sample(4) ]

EncodeSingleSideReplaceMessageLongForm(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.price
        \o message.volume

DecodeSingleSideReplaceMessageLongForm(bytes) ==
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

ZeroSingleSideReplaceMessageLongForm ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      price                        |-> [i \in 1 .. 4 |-> 0],
      volume                       |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Replace Message Long Form at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideReplaceMessageLongForm ==
    { ZeroSingleSideReplaceMessageLongForm }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Replace Message Short Form: 20 bytes                              *)
(***************************************************************************)

OrderReplaceMessageShortForm ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      shortPrice                   : Sample(2),
      shortVolume                  : Sample(2),
      orderId                      : Sample(4) ]

EncodeOrderReplaceMessageShortForm(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.shortPrice
        \o message.shortVolume
        \o message.orderId

DecodeOrderReplaceMessageShortForm(bytes) ==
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

ZeroOrderReplaceMessageShortForm ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      shortPrice                   |-> [i \in 1 .. 2 |-> 0],
      shortVolume                  |-> [i \in 1 .. 2 |-> 0],
      orderId                      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Replace Message Short Form at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceMessageShortForm ==
    { ZeroOrderReplaceMessageShortForm }
        \cup { [ZeroOrderReplaceMessageShortForm EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessageShortForm EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessageShortForm EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessageShortForm EXCEPT !.shortPrice = one] : one \in Sample(2) }
        \cup { [ZeroOrderReplaceMessageShortForm EXCEPT !.shortVolume = one] : one \in Sample(2) }
        \cup { [ZeroOrderReplaceMessageShortForm EXCEPT !.orderId = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Replace Long Form Message: 24 bytes                         *)
(***************************************************************************)

SingleSideReplaceLongFormMessage ==
    [ nanoseconds                  : Sample(4),
      originalReferenceNumberDelta : Sample(4),
      newReferenceNumberDelta      : Sample(4),
      price                        : Sample(4),
      volume                       : Sample(4),
      orderId                      : Sample(4) ]

EncodeSingleSideReplaceLongFormMessage(message) ==
    message.nanoseconds
        \o message.originalReferenceNumberDelta
        \o message.newReferenceNumberDelta
        \o message.price
        \o message.volume
        \o message.orderId

DecodeSingleSideReplaceLongFormMessage(bytes) ==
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

ZeroSingleSideReplaceLongFormMessage ==
    [ nanoseconds                  |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      newReferenceNumberDelta      |-> [i \in 1 .. 4 |-> 0],
      price                        |-> [i \in 1 .. 4 |-> 0],
      volume                       |-> [i \in 1 .. 4 |-> 0],
      orderId                      |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Replace Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideReplaceLongFormMessage ==
    { ZeroSingleSideReplaceLongFormMessage }
        \cup { [ZeroSingleSideReplaceLongFormMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongFormMessage EXCEPT !.originalReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongFormMessage EXCEPT !.newReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongFormMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongFormMessage EXCEPT !.volume = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceLongFormMessage EXCEPT !.orderId = one] : one \in Sample(4) }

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
(* Quote Replace Short Form Message: 28 bytes                              *)
(***************************************************************************)

QuoteReplaceShortFormMessage ==
    [ nanoseconds                     : Sample(4),
      originalBidReferenceNumberDelta : Sample(4),
      bidReferenceNumberDelta         : Sample(4),
      originalAskReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta         : Sample(4),
      bidPrice                        : Sample(2),
      shortBidSize                    : Sample(2),
      askPrice                        : Sample(2),
      shortAskSize                    : Sample(2) ]

EncodeQuoteReplaceShortFormMessage(message) ==
    message.nanoseconds
        \o message.originalBidReferenceNumberDelta
        \o message.bidReferenceNumberDelta
        \o message.originalAskReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.bidPrice
        \o message.shortBidSize
        \o message.askPrice
        \o message.shortAskSize

DecodeQuoteReplaceShortFormMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalBidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalBidReferenceNumberDelta.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(originalBidReferenceNumberDelta.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET originalAskReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~originalAskReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(originalAskReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askReferenceNumberDelta.rest, 2) IN IF ~bidPrice.ok THEN Fail ELSE
    LET shortBidSize == ReadBytes(bidPrice.rest, 2) IN IF ~shortBidSize.ok THEN Fail ELSE
    LET askPrice == ReadBytes(shortBidSize.rest, 2) IN IF ~askPrice.ok THEN Fail ELSE
    LET shortAskSize == ReadBytes(askPrice.rest, 2) IN IF ~shortAskSize.ok THEN Fail ELSE
    Ok([ nanoseconds                     |-> nanoseconds.value,
         originalBidReferenceNumberDelta |-> originalBidReferenceNumberDelta.value,
         bidReferenceNumberDelta         |-> bidReferenceNumberDelta.value,
         originalAskReferenceNumberDelta |-> originalAskReferenceNumberDelta.value,
         askReferenceNumberDelta         |-> askReferenceNumberDelta.value,
         bidPrice                        |-> bidPrice.value,
         shortBidSize                    |-> shortBidSize.value,
         askPrice                        |-> askPrice.value,
         shortAskSize                    |-> shortAskSize.value ], shortAskSize.rest)

ZeroQuoteReplaceShortFormMessage ==
    [ nanoseconds                     |-> [i \in 1 .. 4 |-> 0],
      originalBidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      originalAskReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      bidPrice                        |-> [i \in 1 .. 2 |-> 0],
      shortBidSize                    |-> [i \in 1 .. 2 |-> 0],
      askPrice                        |-> [i \in 1 .. 2 |-> 0],
      shortAskSize                    |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Replace Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceShortFormMessage ==
    { ZeroQuoteReplaceShortFormMessage }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.originalBidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.originalAskReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.bidPrice = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.shortBidSize = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.askPrice = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.shortAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Quote Replace Long Form Message: 36 bytes                               *)
(***************************************************************************)

QuoteReplaceLongFormMessage ==
    [ nanoseconds                     : Sample(4),
      originalBidReferenceNumberDelta : Sample(4),
      bidReferenceNumberDelta         : Sample(4),
      originalAskReferenceNumberDelta : Sample(4),
      askReferenceNumberDelta         : Sample(4),
      bid                             : Sample(4),
      bidSize                         : Sample(4),
      ask                             : Sample(4),
      askSize                         : Sample(4) ]

EncodeQuoteReplaceLongFormMessage(message) ==
    message.nanoseconds
        \o message.originalBidReferenceNumberDelta
        \o message.bidReferenceNumberDelta
        \o message.originalAskReferenceNumberDelta
        \o message.askReferenceNumberDelta
        \o message.bid
        \o message.bidSize
        \o message.ask
        \o message.askSize

DecodeQuoteReplaceLongFormMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalBidReferenceNumberDelta == ReadBytes(nanoseconds.rest, 4) IN IF ~originalBidReferenceNumberDelta.ok THEN Fail ELSE
    LET bidReferenceNumberDelta == ReadBytes(originalBidReferenceNumberDelta.rest, 4) IN IF ~bidReferenceNumberDelta.ok THEN Fail ELSE
    LET originalAskReferenceNumberDelta == ReadBytes(bidReferenceNumberDelta.rest, 4) IN IF ~originalAskReferenceNumberDelta.ok THEN Fail ELSE
    LET askReferenceNumberDelta == ReadBytes(originalAskReferenceNumberDelta.rest, 4) IN IF ~askReferenceNumberDelta.ok THEN Fail ELSE
    LET bid == ReadBytes(askReferenceNumberDelta.rest, 4) IN IF ~bid.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bid.rest, 4) IN IF ~bidSize.ok THEN Fail ELSE
    LET ask == ReadBytes(bidSize.rest, 4) IN IF ~ask.ok THEN Fail ELSE
    LET askSize == ReadBytes(ask.rest, 4) IN IF ~askSize.ok THEN Fail ELSE
    Ok([ nanoseconds                     |-> nanoseconds.value,
         originalBidReferenceNumberDelta |-> originalBidReferenceNumberDelta.value,
         bidReferenceNumberDelta         |-> bidReferenceNumberDelta.value,
         originalAskReferenceNumberDelta |-> originalAskReferenceNumberDelta.value,
         askReferenceNumberDelta         |-> askReferenceNumberDelta.value,
         bid                             |-> bid.value,
         bidSize                         |-> bidSize.value,
         ask                             |-> ask.value,
         askSize                         |-> askSize.value ], askSize.rest)

ZeroQuoteReplaceLongFormMessage ==
    [ nanoseconds                     |-> [i \in 1 .. 4 |-> 0],
      originalBidReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      originalAskReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0],
      askReferenceNumberDelta         |-> [i \in 1 .. 4 |-> 0],
      bid                             |-> [i \in 1 .. 4 |-> 0],
      bidSize                         |-> [i \in 1 .. 4 |-> 0],
      ask                             |-> [i \in 1 .. 4 |-> 0],
      askSize                         |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Replace Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceLongFormMessage ==
    { ZeroQuoteReplaceLongFormMessage }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.originalBidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.bidReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.originalAskReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.askReferenceNumberDelta = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.bid = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.bidSize = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.ask = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.askSize = one] : one \in Sample(4) }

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
      numberOfReferenceNumberDeltas : 0 .. 255,
      cancelledReferenceNumberDelta : Sample(4) ]

EncodeBlockDeleteMessage(message) ==
    message.nanoseconds
        \o EncodeUIntBE(message.numberOfReferenceNumberDeltas, 2)
        \o message.cancelledReferenceNumberDelta

DecodeBlockDeleteMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET numberOfReferenceNumberDeltas == ReadUIntBE(nanoseconds.rest, 2) IN IF ~numberOfReferenceNumberDeltas.ok THEN Fail ELSE
    LET cancelledReferenceNumberDelta == ReadBytes(numberOfReferenceNumberDeltas.rest, 4) IN IF ~cancelledReferenceNumberDelta.ok THEN Fail ELSE
    Ok([ nanoseconds                   |-> nanoseconds.value,
         numberOfReferenceNumberDeltas |-> numberOfReferenceNumberDeltas.value,
         cancelledReferenceNumberDelta |-> cancelledReferenceNumberDelta.value ], cancelledReferenceNumberDelta.rest)

ZeroBlockDeleteMessage ==
    [ nanoseconds                   |-> [i \in 1 .. 4 |-> 0],
      numberOfReferenceNumberDeltas |-> 0,
      cancelledReferenceNumberDelta |-> [i \in 1 .. 4 |-> 0] ]

(* Block Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedBlockDeleteMessage ==
    { ZeroBlockDeleteMessage }
        \cup { [ZeroBlockDeleteMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroBlockDeleteMessage EXCEPT !.numberOfReferenceNumberDeltas = one] : one \in {0, 1, 255} }
        \cup { [ZeroBlockDeleteMessage EXCEPT !.cancelledReferenceNumberDelta = one] : one \in Sample(4) }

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
(* Broken Trade Order Execution Message: 12 bytes                          *)
(***************************************************************************)

BrokenTradeOrderExecutionMessage ==
    [ nanoseconds : Sample(4),
      crossNumber : Sample(4),
      matchNumber : Sample(4) ]

EncodeBrokenTradeOrderExecutionMessage(message) ==
    message.nanoseconds
        \o message.crossNumber
        \o message.matchNumber

DecodeBrokenTradeOrderExecutionMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(nanoseconds.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         crossNumber |-> crossNumber.value,
         matchNumber |-> matchNumber.value ], matchNumber.rest)

ZeroBrokenTradeOrderExecutionMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      crossNumber |-> [i \in 1 .. 4 |-> 0],
      matchNumber |-> [i \in 1 .. 4 |-> 0] ]

(* Broken Trade Order Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeOrderExecutionMessage ==
    { ZeroBrokenTradeOrderExecutionMessage }
        \cup { [ZeroBrokenTradeOrderExecutionMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeOrderExecutionMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeOrderExecutionMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }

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
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SecondsMessageCode == 84  \* "T"
SystemEventMessageCode == 83  \* "S"
BaseReferenceMessageCode == 76  \* "L"
OptionDirectoryMessageCode == 82  \* "R"
TradingActionMessageCode == 72  \* "H"
SecurityOpenMessageCode == 79  \* "O"
AddOrderMessageShortFormCode == 97  \* "a"
AddOrderMessageLongFormCode == 65  \* "A"
AddQuoteMessageShortFormCode == 106  \* "j"
AddQuoteMessageLongFormCode == 74  \* "J"
SingleSideExecutedMessageCode == 69  \* "E"
SingleSideExecutedWithPriceMessageCode == 67  \* "C"
SingleSideCancelMessageCode == 88  \* "X"
SingleSideReplaceMessageShortFormCode == 117  \* "u"
SingleSideReplaceMessageLongFormCode == 85  \* "U"
OrderReplaceMessageShortFormCode == 118  \* "v"
SingleSideReplaceLongFormMessageCode == 86  \* "V"
SingleSideDeleteMessageCode == 68  \* "D"
SingleSideUpdateMessageCode == 71  \* "G"
QuoteReplaceShortFormMessageCode == 107  \* "k"
QuoteReplaceLongFormMessageCode == 75  \* "K"
QuoteDeleteMessageCode == 89  \* "Y"
BlockDeleteMessageCode == 90  \* "Z"
NonAuctionOptionsTradeMessageCode == 80  \* "P"
OptionsCrossTradeMessageCode == 81  \* "Q"
BrokenTradeOrderExecutionMessageCode == 66  \* "B"
AuctionNotificationMessageCode == 73  \* "I"

Payload ==
    [ tag : {SecondsMessageCode}, body : SecondsMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {BaseReferenceMessageCode}, body : BaseReferenceMessage ]
        \cup [ tag : {OptionDirectoryMessageCode}, body : OptionDirectoryMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {SecurityOpenMessageCode}, body : SecurityOpenMessage ]
        \cup [ tag : {AddOrderMessageShortFormCode}, body : AddOrderMessageShortForm ]
        \cup [ tag : {AddOrderMessageLongFormCode}, body : AddOrderMessageLongForm ]
        \cup [ tag : {AddQuoteMessageShortFormCode}, body : AddQuoteMessageShortForm ]
        \cup [ tag : {AddQuoteMessageLongFormCode}, body : AddQuoteMessageLongForm ]
        \cup [ tag : {SingleSideExecutedMessageCode}, body : SingleSideExecutedMessage ]
        \cup [ tag : {SingleSideExecutedWithPriceMessageCode}, body : SingleSideExecutedWithPriceMessage ]
        \cup [ tag : {SingleSideCancelMessageCode}, body : SingleSideCancelMessage ]
        \cup [ tag : {SingleSideReplaceMessageShortFormCode}, body : SingleSideReplaceMessageShortForm ]
        \cup [ tag : {SingleSideReplaceMessageLongFormCode}, body : SingleSideReplaceMessageLongForm ]
        \cup [ tag : {OrderReplaceMessageShortFormCode}, body : OrderReplaceMessageShortForm ]
        \cup [ tag : {SingleSideReplaceLongFormMessageCode}, body : SingleSideReplaceLongFormMessage ]
        \cup [ tag : {SingleSideDeleteMessageCode}, body : SingleSideDeleteMessage ]
        \cup [ tag : {SingleSideUpdateMessageCode}, body : SingleSideUpdateMessage ]
        \cup [ tag : {QuoteReplaceShortFormMessageCode}, body : QuoteReplaceShortFormMessage ]
        \cup [ tag : {QuoteReplaceLongFormMessageCode}, body : QuoteReplaceLongFormMessage ]
        \cup [ tag : {QuoteDeleteMessageCode}, body : QuoteDeleteMessage ]
        \cup [ tag : {BlockDeleteMessageCode}, body : BlockDeleteMessage ]
        \cup [ tag : {NonAuctionOptionsTradeMessageCode}, body : NonAuctionOptionsTradeMessage ]
        \cup [ tag : {OptionsCrossTradeMessageCode}, body : OptionsCrossTradeMessage ]
        \cup [ tag : {BrokenTradeOrderExecutionMessageCode}, body : BrokenTradeOrderExecutionMessage ]
        \cup [ tag : {AuctionNotificationMessageCode}, body : AuctionNotificationMessage ]

EncodePayload(message) ==
    CASE message.tag = SecondsMessageCode -> EncodeSecondsMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = BaseReferenceMessageCode -> EncodeBaseReferenceMessage(message.body)
      [] message.tag = OptionDirectoryMessageCode -> EncodeOptionDirectoryMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = SecurityOpenMessageCode -> EncodeSecurityOpenMessage(message.body)
      [] message.tag = AddOrderMessageShortFormCode -> EncodeAddOrderMessageShortForm(message.body)
      [] message.tag = AddOrderMessageLongFormCode -> EncodeAddOrderMessageLongForm(message.body)
      [] message.tag = AddQuoteMessageShortFormCode -> EncodeAddQuoteMessageShortForm(message.body)
      [] message.tag = AddQuoteMessageLongFormCode -> EncodeAddQuoteMessageLongForm(message.body)
      [] message.tag = SingleSideExecutedMessageCode -> EncodeSingleSideExecutedMessage(message.body)
      [] message.tag = SingleSideExecutedWithPriceMessageCode -> EncodeSingleSideExecutedWithPriceMessage(message.body)
      [] message.tag = SingleSideCancelMessageCode -> EncodeSingleSideCancelMessage(message.body)
      [] message.tag = SingleSideReplaceMessageShortFormCode -> EncodeSingleSideReplaceMessageShortForm(message.body)
      [] message.tag = SingleSideReplaceMessageLongFormCode -> EncodeSingleSideReplaceMessageLongForm(message.body)
      [] message.tag = OrderReplaceMessageShortFormCode -> EncodeOrderReplaceMessageShortForm(message.body)
      [] message.tag = SingleSideReplaceLongFormMessageCode -> EncodeSingleSideReplaceLongFormMessage(message.body)
      [] message.tag = SingleSideDeleteMessageCode -> EncodeSingleSideDeleteMessage(message.body)
      [] message.tag = SingleSideUpdateMessageCode -> EncodeSingleSideUpdateMessage(message.body)
      [] message.tag = QuoteReplaceShortFormMessageCode -> EncodeQuoteReplaceShortFormMessage(message.body)
      [] message.tag = QuoteReplaceLongFormMessageCode -> EncodeQuoteReplaceLongFormMessage(message.body)
      [] message.tag = QuoteDeleteMessageCode -> EncodeQuoteDeleteMessage(message.body)
      [] message.tag = BlockDeleteMessageCode -> EncodeBlockDeleteMessage(message.body)
      [] message.tag = NonAuctionOptionsTradeMessageCode -> EncodeNonAuctionOptionsTradeMessage(message.body)
      [] message.tag = OptionsCrossTradeMessageCode -> EncodeOptionsCrossTradeMessage(message.body)
      [] message.tag = BrokenTradeOrderExecutionMessageCode -> EncodeBrokenTradeOrderExecutionMessage(message.body)
      [] message.tag = AuctionNotificationMessageCode -> EncodeAuctionNotificationMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SecondsMessageCode -> DecodeSecondsMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = BaseReferenceMessageCode -> DecodeBaseReferenceMessage(bytes)
              [] tag = OptionDirectoryMessageCode -> DecodeOptionDirectoryMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = SecurityOpenMessageCode -> DecodeSecurityOpenMessage(bytes)
              [] tag = AddOrderMessageShortFormCode -> DecodeAddOrderMessageShortForm(bytes)
              [] tag = AddOrderMessageLongFormCode -> DecodeAddOrderMessageLongForm(bytes)
              [] tag = AddQuoteMessageShortFormCode -> DecodeAddQuoteMessageShortForm(bytes)
              [] tag = AddQuoteMessageLongFormCode -> DecodeAddQuoteMessageLongForm(bytes)
              [] tag = SingleSideExecutedMessageCode -> DecodeSingleSideExecutedMessage(bytes)
              [] tag = SingleSideExecutedWithPriceMessageCode -> DecodeSingleSideExecutedWithPriceMessage(bytes)
              [] tag = SingleSideCancelMessageCode -> DecodeSingleSideCancelMessage(bytes)
              [] tag = SingleSideReplaceMessageShortFormCode -> DecodeSingleSideReplaceMessageShortForm(bytes)
              [] tag = SingleSideReplaceMessageLongFormCode -> DecodeSingleSideReplaceMessageLongForm(bytes)
              [] tag = OrderReplaceMessageShortFormCode -> DecodeOrderReplaceMessageShortForm(bytes)
              [] tag = SingleSideReplaceLongFormMessageCode -> DecodeSingleSideReplaceLongFormMessage(bytes)
              [] tag = SingleSideDeleteMessageCode -> DecodeSingleSideDeleteMessage(bytes)
              [] tag = SingleSideUpdateMessageCode -> DecodeSingleSideUpdateMessage(bytes)
              [] tag = QuoteReplaceShortFormMessageCode -> DecodeQuoteReplaceShortFormMessage(bytes)
              [] tag = QuoteReplaceLongFormMessageCode -> DecodeQuoteReplaceLongFormMessage(bytes)
              [] tag = QuoteDeleteMessageCode -> DecodeQuoteDeleteMessage(bytes)
              [] tag = BlockDeleteMessageCode -> DecodeBlockDeleteMessage(bytes)
              [] tag = NonAuctionOptionsTradeMessageCode -> DecodeNonAuctionOptionsTradeMessage(bytes)
              [] tag = OptionsCrossTradeMessageCode -> DecodeOptionsCrossTradeMessage(bytes)
              [] tag = BrokenTradeOrderExecutionMessageCode -> DecodeBrokenTradeOrderExecutionMessage(bytes)
              [] tag = AuctionNotificationMessageCode -> DecodeAuctionNotificationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SecondsMessageCode, body |-> ZeroSecondsMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SecondsMessageCode, body |-> one] : one \in CheckedSecondsMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> BaseReferenceMessageCode, body |-> one] : one \in CheckedBaseReferenceMessage }
        \cup { [tag |-> OptionDirectoryMessageCode, body |-> one] : one \in CheckedOptionDirectoryMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> SecurityOpenMessageCode, body |-> one] : one \in CheckedSecurityOpenMessage }
        \cup { [tag |-> AddOrderMessageShortFormCode, body |-> one] : one \in CheckedAddOrderMessageShortForm }
        \cup { [tag |-> AddOrderMessageLongFormCode, body |-> one] : one \in CheckedAddOrderMessageLongForm }
        \cup { [tag |-> AddQuoteMessageShortFormCode, body |-> one] : one \in CheckedAddQuoteMessageShortForm }
        \cup { [tag |-> AddQuoteMessageLongFormCode, body |-> one] : one \in CheckedAddQuoteMessageLongForm }
        \cup { [tag |-> SingleSideExecutedMessageCode, body |-> one] : one \in CheckedSingleSideExecutedMessage }
        \cup { [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> one] : one \in CheckedSingleSideExecutedWithPriceMessage }
        \cup { [tag |-> SingleSideCancelMessageCode, body |-> one] : one \in CheckedSingleSideCancelMessage }
        \cup { [tag |-> SingleSideReplaceMessageShortFormCode, body |-> one] : one \in CheckedSingleSideReplaceMessageShortForm }
        \cup { [tag |-> SingleSideReplaceMessageLongFormCode, body |-> one] : one \in CheckedSingleSideReplaceMessageLongForm }
        \cup { [tag |-> OrderReplaceMessageShortFormCode, body |-> one] : one \in CheckedOrderReplaceMessageShortForm }
        \cup { [tag |-> SingleSideReplaceLongFormMessageCode, body |-> one] : one \in CheckedSingleSideReplaceLongFormMessage }
        \cup { [tag |-> SingleSideDeleteMessageCode, body |-> one] : one \in CheckedSingleSideDeleteMessage }
        \cup { [tag |-> SingleSideUpdateMessageCode, body |-> one] : one \in CheckedSingleSideUpdateMessage }
        \cup { [tag |-> QuoteReplaceShortFormMessageCode, body |-> one] : one \in CheckedQuoteReplaceShortFormMessage }
        \cup { [tag |-> QuoteReplaceLongFormMessageCode, body |-> one] : one \in CheckedQuoteReplaceLongFormMessage }
        \cup { [tag |-> QuoteDeleteMessageCode, body |-> one] : one \in CheckedQuoteDeleteMessage }
        \cup { [tag |-> BlockDeleteMessageCode, body |-> one] : one \in CheckedBlockDeleteMessage }
        \cup { [tag |-> NonAuctionOptionsTradeMessageCode, body |-> one] : one \in CheckedNonAuctionOptionsTradeMessage }
        \cup { [tag |-> OptionsCrossTradeMessageCode, body |-> one] : one \in CheckedOptionsCrossTradeMessage }
        \cup { [tag |-> BrokenTradeOrderExecutionMessageCode, body |-> one] : one \in CheckedBrokenTradeOrderExecutionMessage }
        \cup { [tag |-> AuctionNotificationMessageCode, body |-> one] : one \in CheckedAuctionNotificationMessage }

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
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SecondsMessageCode, body |-> ZeroSecondsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BaseReferenceMessageCode, body |-> ZeroBaseReferenceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionDirectoryMessageCode, body |-> ZeroOptionDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingActionMessageCode, body |-> ZeroTradingActionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityOpenMessageCode, body |-> ZeroSecurityOpenMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMessageShortFormCode, body |-> ZeroAddOrderMessageShortForm]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddOrderMessageLongFormCode, body |-> ZeroAddOrderMessageLongForm]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddQuoteMessageShortFormCode, body |-> ZeroAddQuoteMessageShortForm]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AddQuoteMessageLongFormCode, body |-> ZeroAddQuoteMessageLongForm]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideExecutedMessageCode, body |-> ZeroSingleSideExecutedMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> ZeroSingleSideExecutedWithPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideCancelMessageCode, body |-> ZeroSingleSideCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideReplaceMessageShortFormCode, body |-> ZeroSingleSideReplaceMessageShortForm]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideReplaceMessageLongFormCode, body |-> ZeroSingleSideReplaceMessageLongForm]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderReplaceMessageShortFormCode, body |-> ZeroOrderReplaceMessageShortForm]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideReplaceLongFormMessageCode, body |-> ZeroSingleSideReplaceLongFormMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideDeleteMessageCode, body |-> ZeroSingleSideDeleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SingleSideUpdateMessageCode, body |-> ZeroSingleSideUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteReplaceShortFormMessageCode, body |-> ZeroQuoteReplaceShortFormMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteReplaceLongFormMessageCode, body |-> ZeroQuoteReplaceLongFormMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteDeleteMessageCode, body |-> ZeroQuoteDeleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BlockDeleteMessageCode, body |-> ZeroBlockDeleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NonAuctionOptionsTradeMessageCode, body |-> ZeroNonAuctionOptionsTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OptionsCrossTradeMessageCode, body |-> ZeroOptionsCrossTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BrokenTradeOrderExecutionMessageCode, body |-> ZeroBrokenTradeOrderExecutionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AuctionNotificationMessageCode, body |-> ZeroAuctionNotificationMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session        : Sample(10),
      sequenceNumber : Sample(8),
      message        : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.session
        \o message.sequenceNumber
        \o EncodeUIntBE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 10) IN IF ~session.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(session.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(sequenceNumber.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session        |-> session.value,
         sequenceNumber |-> sequenceNumber.value,
         message        |-> message.value ], message.rest)

ZeroPacket ==
    [ session        |-> [i \in 1 .. 10 |-> 0],
      sequenceNumber |-> [i \in 1 .. 8 |-> 0],
      message        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(10) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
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

(* Every Add Order Message Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessageShortForm ==
    \A message \in CheckedAddOrderMessageShortForm :
        LET read == DecodeAddOrderMessageShortForm(EncodeAddOrderMessageShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Message Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessageLongForm ==
    \A message \in CheckedAddOrderMessageLongForm :
        LET read == DecodeAddOrderMessageLongForm(EncodeAddOrderMessageLongForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Message Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteMessageShortForm ==
    \A message \in CheckedAddQuoteMessageShortForm :
        LET read == DecodeAddQuoteMessageShortForm(EncodeAddQuoteMessageShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Message Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteMessageLongForm ==
    \A message \in CheckedAddQuoteMessageLongForm :
        LET read == DecodeAddQuoteMessageLongForm(EncodeAddQuoteMessageLongForm(message))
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

(* Every Single Side Replace Message Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideReplaceMessageShortForm ==
    \A message \in CheckedSingleSideReplaceMessageShortForm :
        LET read == DecodeSingleSideReplaceMessageShortForm(EncodeSingleSideReplaceMessageShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Replace Message Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideReplaceMessageLongForm ==
    \A message \in CheckedSingleSideReplaceMessageLongForm :
        LET read == DecodeSingleSideReplaceMessageLongForm(EncodeSingleSideReplaceMessageLongForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Replace Message Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceMessageShortForm ==
    \A message \in CheckedOrderReplaceMessageShortForm :
        LET read == DecodeOrderReplaceMessageShortForm(EncodeOrderReplaceMessageShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Replace Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideReplaceLongFormMessage ==
    \A message \in CheckedSingleSideReplaceLongFormMessage :
        LET read == DecodeSingleSideReplaceLongFormMessage(EncodeSingleSideReplaceLongFormMessage(message))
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

(* Every Quote Replace Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteReplaceShortFormMessage ==
    \A message \in CheckedQuoteReplaceShortFormMessage :
        LET read == DecodeQuoteReplaceShortFormMessage(EncodeQuoteReplaceShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Replace Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteReplaceLongFormMessage ==
    \A message \in CheckedQuoteReplaceLongFormMessage :
        LET read == DecodeQuoteReplaceLongFormMessage(EncodeQuoteReplaceLongFormMessage(message))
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

(* Every Broken Trade Order Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenTradeOrderExecutionMessage ==
    \A message \in CheckedBrokenTradeOrderExecutionMessage :
        LET read == DecodeBrokenTradeOrderExecutionMessage(EncodeBrokenTradeOrderExecutionMessage(message))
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
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* Add Order Message Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessageShortForm ==
    << [ value |-> [ nanoseconds               |-> Placed(1, 4),
                     orderReferenceNumberDelta |-> Placed(5, 4),
                     marketSide                |-> Placed(9, 1),
                     optionId                  |-> Placed(10, 4),
                     shortPrice                |-> Placed(14, 2),
                     shortVolume               |-> Placed(16, 2),
                     orderId                   |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Add Order Message Short Form writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessageShortForm ==
    \A at \in DOMAIN LaidAddOrderMessageShortForm :
        LET laid == LaidAddOrderMessageShortForm[at]
            read == DecodeAddOrderMessageShortForm(laid.sent)
        IN  /\ EncodeAddOrderMessageShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessageLongForm ==
    << [ value |-> [ nanoseconds               |-> Placed(1, 4),
                     orderReferenceNumberDelta |-> Placed(5, 4),
                     marketSide                |-> Placed(9, 1),
                     optionId                  |-> Placed(10, 4),
                     price                     |-> Placed(14, 4),
                     volume                    |-> Placed(18, 4),
                     orderId                   |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Add Order Message Long Form writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessageLongForm ==
    \A at \in DOMAIN LaidAddOrderMessageLongForm :
        LET laid == LaidAddOrderMessageLongForm[at]
            read == DecodeAddOrderMessageLongForm(laid.sent)
        IN  /\ EncodeAddOrderMessageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Message Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteMessageShortForm ==
    << [ value |-> [ nanoseconds             |-> Placed(1, 4),
                     bidReferenceNumberDelta |-> Placed(5, 4),
                     askReferenceNumberDelta |-> Placed(9, 4),
                     optionId                |-> Placed(13, 4),
                     bidPrice                |-> Placed(17, 2),
                     shortBidSize            |-> Placed(19, 2),
                     askPrice                |-> Placed(21, 2),
                     shortAskSize            |-> Placed(23, 2) ],
         sent  |-> Placed(1, 24) ] >>

(* Add Quote Message Short Form writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteMessageShortForm ==
    \A at \in DOMAIN LaidAddQuoteMessageShortForm :
        LET laid == LaidAddQuoteMessageShortForm[at]
            read == DecodeAddQuoteMessageShortForm(laid.sent)
        IN  /\ EncodeAddQuoteMessageShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Message Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteMessageLongForm ==
    << [ value |-> [ nanoseconds             |-> Placed(1, 4),
                     bidReferenceNumberDelta |-> Placed(5, 4),
                     askReferenceNumberDelta |-> Placed(9, 4),
                     optionId                |-> Placed(13, 4),
                     bid                     |-> Placed(17, 4),
                     bidSize                 |-> Placed(21, 4),
                     ask                     |-> Placed(25, 4),
                     askSize                 |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Add Quote Message Long Form writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteMessageLongForm ==
    \A at \in DOMAIN LaidAddQuoteMessageLongForm :
        LET laid == LaidAddQuoteMessageLongForm[at]
            read == DecodeAddQuoteMessageLongForm(laid.sent)
        IN  /\ EncodeAddQuoteMessageLongForm(laid.value) = laid.sent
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

(* Single Side Replace Message Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideReplaceMessageShortForm ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     shortPrice                   |-> Placed(13, 2),
                     shortVolume                  |-> Placed(15, 2) ],
         sent  |-> Placed(1, 16) ] >>

(* Single Side Replace Message Short Form writes every byte where the model places it, and reads it from there *)
LayoutSingleSideReplaceMessageShortForm ==
    \A at \in DOMAIN LaidSingleSideReplaceMessageShortForm :
        LET laid == LaidSingleSideReplaceMessageShortForm[at]
            read == DecodeSingleSideReplaceMessageShortForm(laid.sent)
        IN  /\ EncodeSingleSideReplaceMessageShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Replace Message Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideReplaceMessageLongForm ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     price                        |-> Placed(13, 4),
                     volume                       |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Single Side Replace Message Long Form writes every byte where the model places it, and reads it from there *)
LayoutSingleSideReplaceMessageLongForm ==
    \A at \in DOMAIN LaidSingleSideReplaceMessageLongForm :
        LET laid == LaidSingleSideReplaceMessageLongForm[at]
            read == DecodeSingleSideReplaceMessageLongForm(laid.sent)
        IN  /\ EncodeSingleSideReplaceMessageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Message Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceMessageShortForm ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     shortPrice                   |-> Placed(13, 2),
                     shortVolume                  |-> Placed(15, 2),
                     orderId                      |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Order Replace Message Short Form writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceMessageShortForm ==
    \A at \in DOMAIN LaidOrderReplaceMessageShortForm :
        LET laid == LaidOrderReplaceMessageShortForm[at]
            read == DecodeOrderReplaceMessageShortForm(laid.sent)
        IN  /\ EncodeOrderReplaceMessageShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Replace Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideReplaceLongFormMessage ==
    << [ value |-> [ nanoseconds                  |-> Placed(1, 4),
                     originalReferenceNumberDelta |-> Placed(5, 4),
                     newReferenceNumberDelta      |-> Placed(9, 4),
                     price                        |-> Placed(13, 4),
                     volume                       |-> Placed(17, 4),
                     orderId                      |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Single Side Replace Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideReplaceLongFormMessage ==
    \A at \in DOMAIN LaidSingleSideReplaceLongFormMessage :
        LET laid == LaidSingleSideReplaceLongFormMessage[at]
            read == DecodeSingleSideReplaceLongFormMessage(laid.sent)
        IN  /\ EncodeSingleSideReplaceLongFormMessage(laid.value) = laid.sent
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

(* Quote Replace Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReplaceShortFormMessage ==
    << [ value |-> [ nanoseconds                     |-> Placed(1, 4),
                     originalBidReferenceNumberDelta |-> Placed(5, 4),
                     bidReferenceNumberDelta         |-> Placed(9, 4),
                     originalAskReferenceNumberDelta |-> Placed(13, 4),
                     askReferenceNumberDelta         |-> Placed(17, 4),
                     bidPrice                        |-> Placed(21, 2),
                     shortBidSize                    |-> Placed(23, 2),
                     askPrice                        |-> Placed(25, 2),
                     shortAskSize                    |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

(* Quote Replace Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteReplaceShortFormMessage ==
    \A at \in DOMAIN LaidQuoteReplaceShortFormMessage :
        LET laid == LaidQuoteReplaceShortFormMessage[at]
            read == DecodeQuoteReplaceShortFormMessage(laid.sent)
        IN  /\ EncodeQuoteReplaceShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Replace Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReplaceLongFormMessage ==
    << [ value |-> [ nanoseconds                     |-> Placed(1, 4),
                     originalBidReferenceNumberDelta |-> Placed(5, 4),
                     bidReferenceNumberDelta         |-> Placed(9, 4),
                     originalAskReferenceNumberDelta |-> Placed(13, 4),
                     askReferenceNumberDelta         |-> Placed(17, 4),
                     bid                             |-> Placed(21, 4),
                     bidSize                         |-> Placed(25, 4),
                     ask                             |-> Placed(29, 4),
                     askSize                         |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Quote Replace Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteReplaceLongFormMessage ==
    \A at \in DOMAIN LaidQuoteReplaceLongFormMessage :
        LET laid == LaidQuoteReplaceLongFormMessage[at]
            read == DecodeQuoteReplaceLongFormMessage(laid.sent)
        IN  /\ EncodeQuoteReplaceLongFormMessage(laid.value) = laid.sent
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
                     numberOfReferenceNumberDeltas |-> 1286,
                     cancelledReferenceNumberDelta |-> Placed(7, 4) ],
         sent  |-> Placed(1, 4) \o <<5, 6>> \o Placed(7, 4) ] >>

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

(* Broken Trade Order Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenTradeOrderExecutionMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     crossNumber |-> Placed(5, 4),
                     matchNumber |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Broken Trade Order Execution Message writes every byte where the model places it, and reads it from there *)
LayoutBrokenTradeOrderExecutionMessage ==
    \A at \in DOMAIN LaidBrokenTradeOrderExecutionMessage :
        LET laid == LaidBrokenTradeOrderExecutionMessage[at]
            read == DecodeBrokenTradeOrderExecutionMessage(laid.sent)
        IN  /\ EncodeBrokenTradeOrderExecutionMessage(laid.value) = laid.sent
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

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> SecondsMessageCode, body |-> LaidSecondsMessage[1].value] ],
         sent  |-> <<0, 5, 84>> \o LaidSecondsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 6, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BaseReferenceMessageCode, body |-> LaidBaseReferenceMessage[1].value] ],
         sent  |-> <<0, 13, 76>> \o LaidBaseReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionDirectoryMessageCode, body |-> LaidOptionDirectoryMessage[1].value] ],
         sent  |-> <<0, 40, 82>> \o LaidOptionDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<0, 10, 72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecurityOpenMessageCode, body |-> LaidSecurityOpenMessage[1].value] ],
         sent  |-> <<0, 10, 79>> \o LaidSecurityOpenMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderMessageShortFormCode, body |-> LaidAddOrderMessageShortForm[1].value] ],
         sent  |-> <<0, 22, 97>> \o LaidAddOrderMessageShortForm[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddOrderMessageLongFormCode, body |-> LaidAddOrderMessageLongForm[1].value] ],
         sent  |-> <<0, 26, 65>> \o LaidAddOrderMessageLongForm[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddQuoteMessageShortFormCode, body |-> LaidAddQuoteMessageShortForm[1].value] ],
         sent  |-> <<0, 25, 106>> \o LaidAddQuoteMessageShortForm[1].sent ],
       [ value |-> [ payload |-> [tag |-> AddQuoteMessageLongFormCode, body |-> LaidAddQuoteMessageLongForm[1].value] ],
         sent  |-> <<0, 33, 74>> \o LaidAddQuoteMessageLongForm[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideExecutedMessageCode, body |-> LaidSingleSideExecutedMessage[1].value] ],
         sent  |-> <<0, 21, 69>> \o LaidSingleSideExecutedMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> LaidSingleSideExecutedWithPriceMessage[1].value] ],
         sent  |-> <<0, 26, 67>> \o LaidSingleSideExecutedWithPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideCancelMessageCode, body |-> LaidSingleSideCancelMessage[1].value] ],
         sent  |-> <<0, 13, 88>> \o LaidSingleSideCancelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideReplaceMessageShortFormCode, body |-> LaidSingleSideReplaceMessageShortForm[1].value] ],
         sent  |-> <<0, 17, 117>> \o LaidSingleSideReplaceMessageShortForm[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideReplaceMessageLongFormCode, body |-> LaidSingleSideReplaceMessageLongForm[1].value] ],
         sent  |-> <<0, 21, 85>> \o LaidSingleSideReplaceMessageLongForm[1].sent ],
       [ value |-> [ payload |-> [tag |-> OrderReplaceMessageShortFormCode, body |-> LaidOrderReplaceMessageShortForm[1].value] ],
         sent  |-> <<0, 21, 118>> \o LaidOrderReplaceMessageShortForm[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideReplaceLongFormMessageCode, body |-> LaidSingleSideReplaceLongFormMessage[1].value] ],
         sent  |-> <<0, 25, 86>> \o LaidSingleSideReplaceLongFormMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideDeleteMessageCode, body |-> LaidSingleSideDeleteMessage[1].value] ],
         sent  |-> <<0, 9, 68>> \o LaidSingleSideDeleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SingleSideUpdateMessageCode, body |-> LaidSingleSideUpdateMessage[1].value] ],
         sent  |-> <<0, 18, 71>> \o LaidSingleSideUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteReplaceShortFormMessageCode, body |-> LaidQuoteReplaceShortFormMessage[1].value] ],
         sent  |-> <<0, 29, 107>> \o LaidQuoteReplaceShortFormMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteReplaceLongFormMessageCode, body |-> LaidQuoteReplaceLongFormMessage[1].value] ],
         sent  |-> <<0, 37, 75>> \o LaidQuoteReplaceLongFormMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> QuoteDeleteMessageCode, body |-> LaidQuoteDeleteMessage[1].value] ],
         sent  |-> <<0, 13, 89>> \o LaidQuoteDeleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BlockDeleteMessageCode, body |-> LaidBlockDeleteMessage[1].value] ],
         sent  |-> <<0, 11, 90>> \o LaidBlockDeleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NonAuctionOptionsTradeMessageCode, body |-> LaidNonAuctionOptionsTradeMessage[1].value] ],
         sent  |-> <<0, 26, 80>> \o LaidNonAuctionOptionsTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsCrossTradeMessageCode, body |-> LaidOptionsCrossTradeMessage[1].value] ],
         sent  |-> <<0, 26, 81>> \o LaidOptionsCrossTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BrokenTradeOrderExecutionMessageCode, body |-> LaidBrokenTradeOrderExecutionMessage[1].value] ],
         sent  |-> <<0, 13, 66>> \o LaidBrokenTradeOrderExecutionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AuctionNotificationMessageCode, body |-> LaidAuctionNotificationMessage[1].value] ],
         sent  |-> <<0, 31, 73>> \o LaidAuctionNotificationMessage[1].sent ] >>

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
    << [ value |-> [ session        |-> Placed(1, 10),
                     sequenceNumber |-> Placed(11, 8),
                     message        |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 18) \o <<0, 2>> \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

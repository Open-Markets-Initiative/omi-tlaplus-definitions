--------------------- MODULE NomOptions_Itto_v4_0_Udp ----------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Itch To Trade Options v4.0                                     *)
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
(* System Event Message: 9 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      eventCode      : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         eventCode      |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      eventCode      |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Options Directory Message: 43 bytes                                     *)
(***************************************************************************)

OptionsDirectoryMessage ==
    [ trackingNumber      : Sample(2),
      timestamp           : Sample(6),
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

EncodeOptionsDirectoryMessage(message) ==
    message.trackingNumber
        \o message.timestamp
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

DecodeOptionsDirectoryMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET optionId == ReadBytes(timestamp.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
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
    Ok([ trackingNumber      |-> trackingNumber.value,
         timestamp           |-> timestamp.value,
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

ZeroOptionsDirectoryMessage ==
    [ trackingNumber      |-> [i \in 1 .. 2 |-> 0],
      timestamp           |-> [i \in 1 .. 6 |-> 0],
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

(* Options Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsDirectoryMessage ==
    { ZeroOptionsDirectoryMessage }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.securitySymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.expirationYear = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.expirationMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.expirationDate = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.explicitStrikePrice = one] : one \in Sample(4) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.source = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(13) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.optionsClosingType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.tradable = one] : one \in Sample(1) }
        \cup { [ZeroOptionsDirectoryMessage EXCEPT !.mpv = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Action Message: 13 bytes                                        *)
(***************************************************************************)

TradingActionMessage ==
    [ trackingNumber      : Sample(2),
      timestamp           : Sample(6),
      optionId            : Sample(4),
      currentTradingState : Sample(1) ]

EncodeTradingActionMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.optionId
        \o message.currentTradingState

DecodeTradingActionMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET optionId == ReadBytes(timestamp.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET currentTradingState == ReadBytes(optionId.rest, 1) IN IF ~currentTradingState.ok THEN Fail ELSE
    Ok([ trackingNumber      |-> trackingNumber.value,
         timestamp           |-> timestamp.value,
         optionId            |-> optionId.value,
         currentTradingState |-> currentTradingState.value ], currentTradingState.rest)

ZeroTradingActionMessage ==
    [ trackingNumber      |-> [i \in 1 .. 2 |-> 0],
      timestamp           |-> [i \in 1 .. 6 |-> 0],
      optionId            |-> [i \in 1 .. 4 |-> 0],
      currentTradingState |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingActionMessage ==
    { ZeroTradingActionMessage }
        \cup { [ZeroTradingActionMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroTradingActionMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroTradingActionMessage EXCEPT !.currentTradingState = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Open Message: 13 bytes                                         *)
(***************************************************************************)

SecurityOpenMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      optionId       : Sample(4),
      openState      : Sample(1) ]

EncodeSecurityOpenMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.optionId
        \o message.openState

DecodeSecurityOpenMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET optionId == ReadBytes(timestamp.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET openState == ReadBytes(optionId.rest, 1) IN IF ~openState.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         optionId       |-> optionId.value,
         openState      |-> openState.value ], openState.rest)

ZeroSecurityOpenMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      openState      |-> [i \in 1 .. 1 |-> 0] ]

(* Security Open Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityOpenMessage ==
    { ZeroSecurityOpenMessage }
        \cup { [ZeroSecurityOpenMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSecurityOpenMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSecurityOpenMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityOpenMessage EXCEPT !.openState = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Message Short Message Form: 25 bytes                          *)
(***************************************************************************)

AddOrderMessageShortMessageForm ==
    [ trackingNumber       : Sample(2),
      timestamp            : Sample(6),
      orderReferenceNumber : Sample(8),
      marketSide           : Sample(1),
      optionId             : Sample(4),
      priceShort           : Sample(2),
      volumeShort          : Sample(2) ]

EncodeAddOrderMessageShortMessageForm(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.orderReferenceNumber
        \o message.marketSide
        \o message.optionId
        \o message.priceShort
        \o message.volumeShort

DecodeAddOrderMessageShortMessageForm(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET marketSide == ReadBytes(orderReferenceNumber.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    LET optionId == ReadBytes(marketSide.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET priceShort == ReadBytes(optionId.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET volumeShort == ReadBytes(priceShort.rest, 2) IN IF ~volumeShort.ok THEN Fail ELSE
    Ok([ trackingNumber       |-> trackingNumber.value,
         timestamp            |-> timestamp.value,
         orderReferenceNumber |-> orderReferenceNumber.value,
         marketSide           |-> marketSide.value,
         optionId             |-> optionId.value,
         priceShort           |-> priceShort.value,
         volumeShort          |-> volumeShort.value ], volumeShort.rest)

ZeroAddOrderMessageShortMessageForm ==
    [ trackingNumber       |-> [i \in 1 .. 2 |-> 0],
      timestamp            |-> [i \in 1 .. 6 |-> 0],
      orderReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      marketSide           |-> [i \in 1 .. 1 |-> 0],
      optionId             |-> [i \in 1 .. 4 |-> 0],
      priceShort           |-> [i \in 1 .. 2 |-> 0],
      volumeShort          |-> [i \in 1 .. 2 |-> 0] ]

(* Add Order Message Short Message Form at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessageShortMessageForm ==
    { ZeroAddOrderMessageShortMessageForm }
        \cup { [ZeroAddOrderMessageShortMessageForm EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMessageShortMessageForm EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroAddOrderMessageShortMessageForm EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessageShortMessageForm EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessageShortMessageForm EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageShortMessageForm EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMessageShortMessageForm EXCEPT !.volumeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Order Message Long Form Message: 29 bytes                           *)
(***************************************************************************)

AddOrderMessageLongFormMessage ==
    [ trackingNumber       : Sample(2),
      timestamp            : Sample(6),
      orderReferenceNumber : Sample(8),
      marketSide           : Sample(1),
      optionId             : Sample(4),
      priceLong            : Sample(4),
      volumeLong           : Sample(4) ]

EncodeAddOrderMessageLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.orderReferenceNumber
        \o message.marketSide
        \o message.optionId
        \o message.priceLong
        \o message.volumeLong

DecodeAddOrderMessageLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET marketSide == ReadBytes(orderReferenceNumber.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    LET optionId == ReadBytes(marketSide.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET priceLong == ReadBytes(optionId.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber       |-> trackingNumber.value,
         timestamp            |-> timestamp.value,
         orderReferenceNumber |-> orderReferenceNumber.value,
         marketSide           |-> marketSide.value,
         optionId             |-> optionId.value,
         priceLong            |-> priceLong.value,
         volumeLong           |-> volumeLong.value ], volumeLong.rest)

ZeroAddOrderMessageLongFormMessage ==
    [ trackingNumber       |-> [i \in 1 .. 2 |-> 0],
      timestamp            |-> [i \in 1 .. 6 |-> 0],
      orderReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      marketSide           |-> [i \in 1 .. 1 |-> 0],
      optionId             |-> [i \in 1 .. 4 |-> 0],
      priceLong            |-> [i \in 1 .. 4 |-> 0],
      volumeLong           |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessageLongFormMessage ==
    { ZeroAddOrderMessageLongFormMessage }
        \cup { [ZeroAddOrderMessageLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderMessageLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroAddOrderMessageLongFormMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessageLongFormMessage EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessageLongFormMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageLongFormMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessageLongFormMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Add Quote Message Short Form Message: 36 bytes                          *)
(***************************************************************************)

AddQuoteMessageShortFormMessage ==
    [ trackingNumber     : Sample(2),
      timestamp          : Sample(6),
      bidReferenceNumber : Sample(8),
      askReferenceNumber : Sample(8),
      optionId           : Sample(4),
      bidPriceShort      : Sample(2),
      bidSizeShort       : Sample(2),
      askPriceShort      : Sample(2),
      askSizeShort       : Sample(2) ]

EncodeAddQuoteMessageShortFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.bidReferenceNumber
        \o message.askReferenceNumber
        \o message.optionId
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.askPriceShort
        \o message.askSizeShort

DecodeAddQuoteMessageShortFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET optionId == ReadBytes(askReferenceNumber.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(optionId.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    Ok([ trackingNumber     |-> trackingNumber.value,
         timestamp          |-> timestamp.value,
         bidReferenceNumber |-> bidReferenceNumber.value,
         askReferenceNumber |-> askReferenceNumber.value,
         optionId           |-> optionId.value,
         bidPriceShort      |-> bidPriceShort.value,
         bidSizeShort       |-> bidSizeShort.value,
         askPriceShort      |-> askPriceShort.value,
         askSizeShort       |-> askSizeShort.value ], askSizeShort.rest)

ZeroAddQuoteMessageShortFormMessage ==
    [ trackingNumber     |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 6 |-> 0],
      bidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      optionId           |-> [i \in 1 .. 4 |-> 0],
      bidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      askPriceShort      |-> [i \in 1 .. 2 |-> 0],
      askSizeShort       |-> [i \in 1 .. 2 |-> 0] ]

(* Add Quote Message Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteMessageShortFormMessage ==
    { ZeroAddQuoteMessageShortFormMessage }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageShortFormMessage EXCEPT !.askSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Quote Message Long Form Message: 44 bytes                           *)
(***************************************************************************)

AddQuoteMessageLongFormMessage ==
    [ trackingNumber     : Sample(2),
      timestamp          : Sample(6),
      bidReferenceNumber : Sample(8),
      askReferenceNumber : Sample(8),
      optionId           : Sample(4),
      bid                : Sample(4),
      bidSizeLong        : Sample(4),
      ask                : Sample(4),
      askSizeLong        : Sample(4) ]

EncodeAddQuoteMessageLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.bidReferenceNumber
        \o message.askReferenceNumber
        \o message.optionId
        \o message.bid
        \o message.bidSizeLong
        \o message.ask
        \o message.askSizeLong

DecodeAddQuoteMessageLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET optionId == ReadBytes(askReferenceNumber.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET bid == ReadBytes(optionId.rest, 4) IN IF ~bid.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bid.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET ask == ReadBytes(bidSizeLong.rest, 4) IN IF ~ask.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(ask.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    Ok([ trackingNumber     |-> trackingNumber.value,
         timestamp          |-> timestamp.value,
         bidReferenceNumber |-> bidReferenceNumber.value,
         askReferenceNumber |-> askReferenceNumber.value,
         optionId           |-> optionId.value,
         bid                |-> bid.value,
         bidSizeLong        |-> bidSizeLong.value,
         ask                |-> ask.value,
         askSizeLong        |-> askSizeLong.value ], askSizeLong.rest)

ZeroAddQuoteMessageLongFormMessage ==
    [ trackingNumber     |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 6 |-> 0],
      bidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      optionId           |-> [i \in 1 .. 4 |-> 0],
      bid                |-> [i \in 1 .. 4 |-> 0],
      bidSizeLong        |-> [i \in 1 .. 4 |-> 0],
      ask                |-> [i \in 1 .. 4 |-> 0],
      askSizeLong        |-> [i \in 1 .. 4 |-> 0] ]

(* Add Quote Message Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteMessageLongFormMessage ==
    { ZeroAddQuoteMessageLongFormMessage }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.bid = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.ask = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteMessageLongFormMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Executed Message: 28 bytes                                  *)
(***************************************************************************)

SingleSideExecutedMessage ==
    [ trackingNumber    : Sample(2),
      timestamp         : Sample(6),
      referenceNumber   : Sample(8),
      executedContracts : Sample(4),
      crossNumber       : Sample(4),
      matchNumber       : Sample(4) ]

EncodeSingleSideExecutedMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.referenceNumber
        \o message.executedContracts
        \o message.crossNumber
        \o message.matchNumber

DecodeSingleSideExecutedMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    LET executedContracts == ReadBytes(referenceNumber.rest, 4) IN IF ~executedContracts.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(executedContracts.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ trackingNumber    |-> trackingNumber.value,
         timestamp         |-> timestamp.value,
         referenceNumber   |-> referenceNumber.value,
         executedContracts |-> executedContracts.value,
         crossNumber       |-> crossNumber.value,
         matchNumber       |-> matchNumber.value ], matchNumber.rest)

ZeroSingleSideExecutedMessage ==
    [ trackingNumber    |-> [i \in 1 .. 2 |-> 0],
      timestamp         |-> [i \in 1 .. 6 |-> 0],
      referenceNumber   |-> [i \in 1 .. 8 |-> 0],
      executedContracts |-> [i \in 1 .. 4 |-> 0],
      crossNumber       |-> [i \in 1 .. 4 |-> 0],
      matchNumber       |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideExecutedMessage ==
    { ZeroSingleSideExecutedMessage }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.executedContracts = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Executed With Price Message: 33 bytes                       *)
(***************************************************************************)

SingleSideExecutedWithPriceMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(6),
      referenceNumber : Sample(8),
      crossNumber     : Sample(4),
      matchNumber     : Sample(4),
      printable       : Sample(1),
      priceLong       : Sample(4),
      volumeLong      : Sample(4) ]

EncodeSingleSideExecutedWithPriceMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.referenceNumber
        \o message.crossNumber
        \o message.matchNumber
        \o message.printable
        \o message.priceLong
        \o message.volumeLong

DecodeSingleSideExecutedWithPriceMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(referenceNumber.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET printable == ReadBytes(matchNumber.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET priceLong == ReadBytes(printable.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         referenceNumber |-> referenceNumber.value,
         crossNumber     |-> crossNumber.value,
         matchNumber     |-> matchNumber.value,
         printable       |-> printable.value,
         priceLong       |-> priceLong.value,
         volumeLong      |-> volumeLong.value ], volumeLong.rest)

ZeroSingleSideExecutedWithPriceMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 6 |-> 0],
      referenceNumber |-> [i \in 1 .. 8 |-> 0],
      crossNumber     |-> [i \in 1 .. 4 |-> 0],
      matchNumber     |-> [i \in 1 .. 4 |-> 0],
      printable       |-> [i \in 1 .. 1 |-> 0],
      priceLong       |-> [i \in 1 .. 4 |-> 0],
      volumeLong      |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Executed With Price Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideExecutedWithPriceMessage ==
    { ZeroSingleSideExecutedWithPriceMessage }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideExecutedWithPriceMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Message: 20 bytes                                          *)
(***************************************************************************)

OrderCancelMessage ==
    [ trackingNumber       : Sample(2),
      timestamp            : Sample(6),
      orderReferenceNumber : Sample(8),
      cancelledContracts   : Sample(4) ]

EncodeOrderCancelMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.orderReferenceNumber
        \o message.cancelledContracts

DecodeOrderCancelMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET cancelledContracts == ReadBytes(orderReferenceNumber.rest, 4) IN IF ~cancelledContracts.ok THEN Fail ELSE
    Ok([ trackingNumber       |-> trackingNumber.value,
         timestamp            |-> timestamp.value,
         orderReferenceNumber |-> orderReferenceNumber.value,
         cancelledContracts   |-> cancelledContracts.value ], cancelledContracts.rest)

ZeroOrderCancelMessage ==
    [ trackingNumber       |-> [i \in 1 .. 2 |-> 0],
      timestamp            |-> [i \in 1 .. 6 |-> 0],
      orderReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      cancelledContracts   |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelMessage ==
    { ZeroOrderCancelMessage }
        \cup { [ZeroOrderCancelMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.cancelledContracts = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Replace Message Short Form: 28 bytes                        *)
(***************************************************************************)

SingleSideReplaceMessageShortForm ==
    [ trackingNumber          : Sample(2),
      timestamp               : Sample(6),
      originalReferenceNumber : Sample(8),
      newReferenceNumber      : Sample(8),
      priceShort              : Sample(2),
      volumeShort             : Sample(2) ]

EncodeSingleSideReplaceMessageShortForm(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.originalReferenceNumber
        \o message.newReferenceNumber
        \o message.priceShort
        \o message.volumeShort

DecodeSingleSideReplaceMessageShortForm(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET originalReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~originalReferenceNumber.ok THEN Fail ELSE
    LET newReferenceNumber == ReadBytes(originalReferenceNumber.rest, 8) IN IF ~newReferenceNumber.ok THEN Fail ELSE
    LET priceShort == ReadBytes(newReferenceNumber.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET volumeShort == ReadBytes(priceShort.rest, 2) IN IF ~volumeShort.ok THEN Fail ELSE
    Ok([ trackingNumber          |-> trackingNumber.value,
         timestamp               |-> timestamp.value,
         originalReferenceNumber |-> originalReferenceNumber.value,
         newReferenceNumber      |-> newReferenceNumber.value,
         priceShort              |-> priceShort.value,
         volumeShort             |-> volumeShort.value ], volumeShort.rest)

ZeroSingleSideReplaceMessageShortForm ==
    [ trackingNumber          |-> [i \in 1 .. 2 |-> 0],
      timestamp               |-> [i \in 1 .. 6 |-> 0],
      originalReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      newReferenceNumber      |-> [i \in 1 .. 8 |-> 0],
      priceShort              |-> [i \in 1 .. 2 |-> 0],
      volumeShort             |-> [i \in 1 .. 2 |-> 0] ]

(* Single Side Replace Message Short Form at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideReplaceMessageShortForm ==
    { ZeroSingleSideReplaceMessageShortForm }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.originalReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.newReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideReplaceMessageShortForm EXCEPT !.volumeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Single Side Replace Message Long Form: 32 bytes                         *)
(***************************************************************************)

SingleSideReplaceMessageLongForm ==
    [ trackingNumber          : Sample(2),
      timestamp               : Sample(6),
      originalReferenceNumber : Sample(8),
      newReferenceNumber      : Sample(8),
      priceLong               : Sample(4),
      volumeLong              : Sample(4) ]

EncodeSingleSideReplaceMessageLongForm(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.originalReferenceNumber
        \o message.newReferenceNumber
        \o message.priceLong
        \o message.volumeLong

DecodeSingleSideReplaceMessageLongForm(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET originalReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~originalReferenceNumber.ok THEN Fail ELSE
    LET newReferenceNumber == ReadBytes(originalReferenceNumber.rest, 8) IN IF ~newReferenceNumber.ok THEN Fail ELSE
    LET priceLong == ReadBytes(newReferenceNumber.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber          |-> trackingNumber.value,
         timestamp               |-> timestamp.value,
         originalReferenceNumber |-> originalReferenceNumber.value,
         newReferenceNumber      |-> newReferenceNumber.value,
         priceLong               |-> priceLong.value,
         volumeLong              |-> volumeLong.value ], volumeLong.rest)

ZeroSingleSideReplaceMessageLongForm ==
    [ trackingNumber          |-> [i \in 1 .. 2 |-> 0],
      timestamp               |-> [i \in 1 .. 6 |-> 0],
      originalReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      newReferenceNumber      |-> [i \in 1 .. 8 |-> 0],
      priceLong               |-> [i \in 1 .. 4 |-> 0],
      volumeLong              |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Replace Message Long Form at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideReplaceMessageLongForm ==
    { ZeroSingleSideReplaceMessageLongForm }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.originalReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.newReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideReplaceMessageLongForm EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Single Side Delete Message: 16 bytes                                    *)
(***************************************************************************)

SingleSideDeleteMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(6),
      referenceNumber : Sample(8) ]

EncodeSingleSideDeleteMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.referenceNumber

DecodeSingleSideDeleteMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         referenceNumber |-> referenceNumber.value ], referenceNumber.rest)

ZeroSingleSideDeleteMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 6 |-> 0],
      referenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Single Side Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideDeleteMessage ==
    { ZeroSingleSideDeleteMessage }
        \cup { [ZeroSingleSideDeleteMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideDeleteMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideDeleteMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Single Side Change Message: 25 bytes                                    *)
(***************************************************************************)

SingleSideChangeMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(6),
      referenceNumber : Sample(8),
      changeReason    : Sample(1),
      priceLong       : Sample(4),
      volumeLong      : Sample(4) ]

EncodeSingleSideChangeMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.referenceNumber
        \o message.changeReason
        \o message.priceLong
        \o message.volumeLong

DecodeSingleSideChangeMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    LET changeReason == ReadBytes(referenceNumber.rest, 1) IN IF ~changeReason.ok THEN Fail ELSE
    LET priceLong == ReadBytes(changeReason.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         referenceNumber |-> referenceNumber.value,
         changeReason    |-> changeReason.value,
         priceLong       |-> priceLong.value,
         volumeLong      |-> volumeLong.value ], volumeLong.rest)

ZeroSingleSideChangeMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 6 |-> 0],
      referenceNumber |-> [i \in 1 .. 8 |-> 0],
      changeReason    |-> [i \in 1 .. 1 |-> 0],
      priceLong       |-> [i \in 1 .. 4 |-> 0],
      volumeLong      |-> [i \in 1 .. 4 |-> 0] ]

(* Single Side Change Message at zero, then each field in turn at the values it is checked at *)
CheckedSingleSideChangeMessage ==
    { ZeroSingleSideChangeMessage }
        \cup { [ZeroSingleSideChangeMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSingleSideChangeMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSingleSideChangeMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSingleSideChangeMessage EXCEPT !.changeReason = one] : one \in Sample(1) }
        \cup { [ZeroSingleSideChangeMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroSingleSideChangeMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Replace Message Short Form: 48 bytes                              *)
(***************************************************************************)

QuoteReplaceMessageShortForm ==
    [ trackingNumber             : Sample(2),
      timestamp                  : Sample(6),
      originalBidReferenceNumber : Sample(8),
      bidReferenceNumber         : Sample(8),
      originalAskReferenceNumber : Sample(8),
      askReferenceNumber         : Sample(8),
      bidPriceShort              : Sample(2),
      bidSizeShort               : Sample(2),
      askPriceShort              : Sample(2),
      askSizeShort               : Sample(2) ]

EncodeQuoteReplaceMessageShortForm(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.originalBidReferenceNumber
        \o message.bidReferenceNumber
        \o message.originalAskReferenceNumber
        \o message.askReferenceNumber
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.askPriceShort
        \o message.askSizeShort

DecodeQuoteReplaceMessageShortForm(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET originalBidReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~originalBidReferenceNumber.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(originalBidReferenceNumber.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET originalAskReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~originalAskReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(originalAskReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(askReferenceNumber.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    Ok([ trackingNumber             |-> trackingNumber.value,
         timestamp                  |-> timestamp.value,
         originalBidReferenceNumber |-> originalBidReferenceNumber.value,
         bidReferenceNumber         |-> bidReferenceNumber.value,
         originalAskReferenceNumber |-> originalAskReferenceNumber.value,
         askReferenceNumber         |-> askReferenceNumber.value,
         bidPriceShort              |-> bidPriceShort.value,
         bidSizeShort               |-> bidSizeShort.value,
         askPriceShort              |-> askPriceShort.value,
         askSizeShort               |-> askSizeShort.value ], askSizeShort.rest)

ZeroQuoteReplaceMessageShortForm ==
    [ trackingNumber             |-> [i \in 1 .. 2 |-> 0],
      timestamp                  |-> [i \in 1 .. 6 |-> 0],
      originalBidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      bidReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      originalAskReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      bidPriceShort              |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort               |-> [i \in 1 .. 2 |-> 0],
      askPriceShort              |-> [i \in 1 .. 2 |-> 0],
      askSizeShort               |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Replace Message Short Form at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceMessageShortForm ==
    { ZeroQuoteReplaceMessageShortForm }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.originalBidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.originalAskReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceMessageShortForm EXCEPT !.askSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Quote Replace Message Long Form: 56 bytes                               *)
(***************************************************************************)

QuoteReplaceMessageLongForm ==
    [ trackingNumber             : Sample(2),
      timestamp                  : Sample(6),
      originalBidReferenceNumber : Sample(8),
      bidReferenceNumber         : Sample(8),
      originalAskReferenceNumber : Sample(8),
      askReferenceNumber         : Sample(8),
      bidPriceLong               : Sample(4),
      bidSizeLong                : Sample(4),
      askPriceLong               : Sample(4),
      askSizeLong                : Sample(4) ]

EncodeQuoteReplaceMessageLongForm(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.originalBidReferenceNumber
        \o message.bidReferenceNumber
        \o message.originalAskReferenceNumber
        \o message.askReferenceNumber
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.askPriceLong
        \o message.askSizeLong

DecodeQuoteReplaceMessageLongForm(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET originalBidReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~originalBidReferenceNumber.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(originalBidReferenceNumber.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET originalAskReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~originalAskReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(originalAskReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(askReferenceNumber.rest, 4) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    Ok([ trackingNumber             |-> trackingNumber.value,
         timestamp                  |-> timestamp.value,
         originalBidReferenceNumber |-> originalBidReferenceNumber.value,
         bidReferenceNumber         |-> bidReferenceNumber.value,
         originalAskReferenceNumber |-> originalAskReferenceNumber.value,
         askReferenceNumber         |-> askReferenceNumber.value,
         bidPriceLong               |-> bidPriceLong.value,
         bidSizeLong                |-> bidSizeLong.value,
         askPriceLong               |-> askPriceLong.value,
         askSizeLong                |-> askSizeLong.value ], askSizeLong.rest)

ZeroQuoteReplaceMessageLongForm ==
    [ trackingNumber             |-> [i \in 1 .. 2 |-> 0],
      timestamp                  |-> [i \in 1 .. 6 |-> 0],
      originalBidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      bidReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      originalAskReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      bidPriceLong               |-> [i \in 1 .. 4 |-> 0],
      bidSizeLong                |-> [i \in 1 .. 4 |-> 0],
      askPriceLong               |-> [i \in 1 .. 4 |-> 0],
      askSizeLong                |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Replace Message Long Form at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceMessageLongForm ==
    { ZeroQuoteReplaceMessageLongForm }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.originalBidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.originalAskReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.bidPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.askPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceMessageLongForm EXCEPT !.askSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Delete Message: 24 bytes                                          *)
(***************************************************************************)

QuoteDeleteMessage ==
    [ trackingNumber     : Sample(2),
      timestamp          : Sample(6),
      bidReferenceNumber : Sample(8),
      askReferenceNumber : Sample(8) ]

EncodeQuoteDeleteMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.bidReferenceNumber
        \o message.askReferenceNumber

DecodeQuoteDeleteMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(timestamp.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    Ok([ trackingNumber     |-> trackingNumber.value,
         timestamp          |-> timestamp.value,
         bidReferenceNumber |-> bidReferenceNumber.value,
         askReferenceNumber |-> askReferenceNumber.value ], askReferenceNumber.rest)

ZeroQuoteDeleteMessage ==
    [ trackingNumber     |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 6 |-> 0],
      bidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Quote Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteDeleteMessage ==
    { ZeroQuoteDeleteMessage }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Options Trade Messages Non Auction: 29 bytes                            *)
(***************************************************************************)

OptionsTradeMessagesNonAuction ==
    [ trackingNumber   : Sample(2),
      timestamp        : Sample(6),
      buySellIndicator : Sample(1),
      optionId         : Sample(4),
      crossNumber      : Sample(4),
      matchNumber      : Sample(4),
      priceLong        : Sample(4),
      volumeLong       : Sample(4) ]

EncodeOptionsTradeMessagesNonAuction(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.buySellIndicator
        \o message.optionId
        \o message.crossNumber
        \o message.matchNumber
        \o message.priceLong
        \o message.volumeLong

DecodeOptionsTradeMessagesNonAuction(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(timestamp.rest, 1) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET optionId == ReadBytes(buySellIndicator.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(optionId.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET priceLong == ReadBytes(matchNumber.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber   |-> trackingNumber.value,
         timestamp        |-> timestamp.value,
         buySellIndicator |-> buySellIndicator.value,
         optionId         |-> optionId.value,
         crossNumber      |-> crossNumber.value,
         matchNumber      |-> matchNumber.value,
         priceLong        |-> priceLong.value,
         volumeLong       |-> volumeLong.value ], volumeLong.rest)

ZeroOptionsTradeMessagesNonAuction ==
    [ trackingNumber   |-> [i \in 1 .. 2 |-> 0],
      timestamp        |-> [i \in 1 .. 6 |-> 0],
      buySellIndicator |-> [i \in 1 .. 1 |-> 0],
      optionId         |-> [i \in 1 .. 4 |-> 0],
      crossNumber      |-> [i \in 1 .. 4 |-> 0],
      matchNumber      |-> [i \in 1 .. 4 |-> 0],
      priceLong        |-> [i \in 1 .. 4 |-> 0],
      volumeLong       |-> [i \in 1 .. 4 |-> 0] ]

(* Options Trade Messages Non Auction at zero, then each field in turn at the values it is checked at *)
CheckedOptionsTradeMessagesNonAuction ==
    { ZeroOptionsTradeMessagesNonAuction }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.buySellIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroOptionsTradeMessagesNonAuction EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Options Cross Trade Message: 29 bytes                                   *)
(***************************************************************************)

OptionsCrossTradeMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      optionId       : Sample(4),
      crossNumber    : Sample(4),
      matchNumber    : Sample(4),
      crossType      : Sample(1),
      priceLong      : Sample(4),
      volumeLong     : Sample(4) ]

EncodeOptionsCrossTradeMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.optionId
        \o message.crossNumber
        \o message.matchNumber
        \o message.crossType
        \o message.priceLong
        \o message.volumeLong

DecodeOptionsCrossTradeMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET optionId == ReadBytes(timestamp.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(optionId.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET crossType == ReadBytes(matchNumber.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET priceLong == ReadBytes(crossType.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         optionId       |-> optionId.value,
         crossNumber    |-> crossNumber.value,
         matchNumber    |-> matchNumber.value,
         crossType      |-> crossType.value,
         priceLong      |-> priceLong.value,
         volumeLong     |-> volumeLong.value ], volumeLong.rest)

ZeroOptionsCrossTradeMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      optionId       |-> [i \in 1 .. 4 |-> 0],
      crossNumber    |-> [i \in 1 .. 4 |-> 0],
      matchNumber    |-> [i \in 1 .. 4 |-> 0],
      crossType      |-> [i \in 1 .. 1 |-> 0],
      priceLong      |-> [i \in 1 .. 4 |-> 0],
      volumeLong     |-> [i \in 1 .. 4 |-> 0] ]

(* Options Cross Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsCrossTradeMessage ==
    { ZeroOptionsCrossTradeMessage }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroOptionsCrossTradeMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Broken Trade Order Executed Message: 16 bytes                           *)
(***************************************************************************)

BrokenTradeOrderExecutedMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      crossNumber    : Sample(4),
      matchNumber    : Sample(4) ]

EncodeBrokenTradeOrderExecutedMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.crossNumber
        \o message.matchNumber

DecodeBrokenTradeOrderExecutedMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(timestamp.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         crossNumber    |-> crossNumber.value,
         matchNumber    |-> matchNumber.value ], matchNumber.rest)

ZeroBrokenTradeOrderExecutedMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      crossNumber    |-> [i \in 1 .. 4 |-> 0],
      matchNumber    |-> [i \in 1 .. 4 |-> 0] ]

(* Broken Trade Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeOrderExecutedMessage ==
    { ZeroBrokenTradeOrderExecutedMessage }
        \cup { [ZeroBrokenTradeOrderExecutedMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroBrokenTradeOrderExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroBrokenTradeOrderExecutedMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroBrokenTradeOrderExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Noii Message: 34 bytes                                                  *)
(***************************************************************************)

NoiiMessage ==
    [ trackingNumber        : Sample(2),
      timestamp             : Sample(6),
      auctionId             : Sample(4),
      auctionType           : Sample(1),
      pairedContracts       : Sample(4),
      imbalanceDirection    : Sample(1),
      optionId              : Sample(4),
      imbalancePrice        : Sample(4),
      imbalanceVolume       : Sample(4),
      customerFirmIndicator : Sample(1),
      reserved3             : Sample(3) ]

EncodeNoiiMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.auctionId
        \o message.auctionType
        \o message.pairedContracts
        \o message.imbalanceDirection
        \o message.optionId
        \o message.imbalancePrice
        \o message.imbalanceVolume
        \o message.customerFirmIndicator
        \o message.reserved3

DecodeNoiiMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET auctionId == ReadBytes(timestamp.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET auctionType == ReadBytes(auctionId.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET pairedContracts == ReadBytes(auctionType.rest, 4) IN IF ~pairedContracts.ok THEN Fail ELSE
    LET imbalanceDirection == ReadBytes(pairedContracts.rest, 1) IN IF ~imbalanceDirection.ok THEN Fail ELSE
    LET optionId == ReadBytes(imbalanceDirection.rest, 4) IN IF ~optionId.ok THEN Fail ELSE
    LET imbalancePrice == ReadBytes(optionId.rest, 4) IN IF ~imbalancePrice.ok THEN Fail ELSE
    LET imbalanceVolume == ReadBytes(imbalancePrice.rest, 4) IN IF ~imbalanceVolume.ok THEN Fail ELSE
    LET customerFirmIndicator == ReadBytes(imbalanceVolume.rest, 1) IN IF ~customerFirmIndicator.ok THEN Fail ELSE
    LET reserved3 == ReadBytes(customerFirmIndicator.rest, 3) IN IF ~reserved3.ok THEN Fail ELSE
    Ok([ trackingNumber        |-> trackingNumber.value,
         timestamp             |-> timestamp.value,
         auctionId             |-> auctionId.value,
         auctionType           |-> auctionType.value,
         pairedContracts       |-> pairedContracts.value,
         imbalanceDirection    |-> imbalanceDirection.value,
         optionId              |-> optionId.value,
         imbalancePrice        |-> imbalancePrice.value,
         imbalanceVolume       |-> imbalanceVolume.value,
         customerFirmIndicator |-> customerFirmIndicator.value,
         reserved3             |-> reserved3.value ], reserved3.rest)

ZeroNoiiMessage ==
    [ trackingNumber        |-> [i \in 1 .. 2 |-> 0],
      timestamp             |-> [i \in 1 .. 6 |-> 0],
      auctionId             |-> [i \in 1 .. 4 |-> 0],
      auctionType           |-> [i \in 1 .. 1 |-> 0],
      pairedContracts       |-> [i \in 1 .. 4 |-> 0],
      imbalanceDirection    |-> [i \in 1 .. 1 |-> 0],
      optionId              |-> [i \in 1 .. 4 |-> 0],
      imbalancePrice        |-> [i \in 1 .. 4 |-> 0],
      imbalanceVolume       |-> [i \in 1 .. 4 |-> 0],
      customerFirmIndicator |-> [i \in 1 .. 1 |-> 0],
      reserved3             |-> [i \in 1 .. 3 |-> 0] ]

(* Noii Message at zero, then each field in turn at the values it is checked at *)
CheckedNoiiMessage ==
    { ZeroNoiiMessage }
        \cup { [ZeroNoiiMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroNoiiMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroNoiiMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroNoiiMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroNoiiMessage EXCEPT !.pairedContracts = one] : one \in Sample(4) }
        \cup { [ZeroNoiiMessage EXCEPT !.imbalanceDirection = one] : one \in Sample(1) }
        \cup { [ZeroNoiiMessage EXCEPT !.optionId = one] : one \in Sample(4) }
        \cup { [ZeroNoiiMessage EXCEPT !.imbalancePrice = one] : one \in Sample(4) }
        \cup { [ZeroNoiiMessage EXCEPT !.imbalanceVolume = one] : one \in Sample(4) }
        \cup { [ZeroNoiiMessage EXCEPT !.customerFirmIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNoiiMessage EXCEPT !.reserved3 = one] : one \in Sample(3) }

(***************************************************************************)
(* Udp Payload, selected by Message Type                                   *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
OptionsDirectoryMessageCode == 82  \* "R"
TradingActionMessageCode == 72  \* "H"
SecurityOpenMessageCode == 79  \* "O"
AddOrderMessageShortMessageFormCode == 97  \* "a"
AddOrderMessageLongFormMessageCode == 65  \* "A"
AddQuoteMessageShortFormMessageCode == 106  \* "j"
AddQuoteMessageLongFormMessageCode == 74  \* "J"
SingleSideExecutedMessageCode == 69  \* "E"
SingleSideExecutedWithPriceMessageCode == 67  \* "C"
OrderCancelMessageCode == 88  \* "X"
SingleSideReplaceMessageShortFormCode == 117  \* "u"
SingleSideReplaceMessageLongFormCode == 85  \* "U"
SingleSideDeleteMessageCode == 68  \* "D"
SingleSideChangeMessageCode == 71  \* "G"
QuoteReplaceMessageShortFormCode == 107  \* "k"
QuoteReplaceMessageLongFormCode == 75  \* "K"
QuoteDeleteMessageCode == 89  \* "Y"
OptionsTradeMessagesNonAuctionCode == 80  \* "P"
OptionsCrossTradeMessageCode == 81  \* "Q"
BrokenTradeOrderExecutedMessageCode == 66  \* "B"
NoiiMessageCode == 73  \* "I"

UdpPayload ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {OptionsDirectoryMessageCode}, body : OptionsDirectoryMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {SecurityOpenMessageCode}, body : SecurityOpenMessage ]
        \cup [ tag : {AddOrderMessageShortMessageFormCode}, body : AddOrderMessageShortMessageForm ]
        \cup [ tag : {AddOrderMessageLongFormMessageCode}, body : AddOrderMessageLongFormMessage ]
        \cup [ tag : {AddQuoteMessageShortFormMessageCode}, body : AddQuoteMessageShortFormMessage ]
        \cup [ tag : {AddQuoteMessageLongFormMessageCode}, body : AddQuoteMessageLongFormMessage ]
        \cup [ tag : {SingleSideExecutedMessageCode}, body : SingleSideExecutedMessage ]
        \cup [ tag : {SingleSideExecutedWithPriceMessageCode}, body : SingleSideExecutedWithPriceMessage ]
        \cup [ tag : {OrderCancelMessageCode}, body : OrderCancelMessage ]
        \cup [ tag : {SingleSideReplaceMessageShortFormCode}, body : SingleSideReplaceMessageShortForm ]
        \cup [ tag : {SingleSideReplaceMessageLongFormCode}, body : SingleSideReplaceMessageLongForm ]
        \cup [ tag : {SingleSideDeleteMessageCode}, body : SingleSideDeleteMessage ]
        \cup [ tag : {SingleSideChangeMessageCode}, body : SingleSideChangeMessage ]
        \cup [ tag : {QuoteReplaceMessageShortFormCode}, body : QuoteReplaceMessageShortForm ]
        \cup [ tag : {QuoteReplaceMessageLongFormCode}, body : QuoteReplaceMessageLongForm ]
        \cup [ tag : {QuoteDeleteMessageCode}, body : QuoteDeleteMessage ]
        \cup [ tag : {OptionsTradeMessagesNonAuctionCode}, body : OptionsTradeMessagesNonAuction ]
        \cup [ tag : {OptionsCrossTradeMessageCode}, body : OptionsCrossTradeMessage ]
        \cup [ tag : {BrokenTradeOrderExecutedMessageCode}, body : BrokenTradeOrderExecutedMessage ]
        \cup [ tag : {NoiiMessageCode}, body : NoiiMessage ]

EncodeUdpPayload(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = OptionsDirectoryMessageCode -> EncodeOptionsDirectoryMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = SecurityOpenMessageCode -> EncodeSecurityOpenMessage(message.body)
      [] message.tag = AddOrderMessageShortMessageFormCode -> EncodeAddOrderMessageShortMessageForm(message.body)
      [] message.tag = AddOrderMessageLongFormMessageCode -> EncodeAddOrderMessageLongFormMessage(message.body)
      [] message.tag = AddQuoteMessageShortFormMessageCode -> EncodeAddQuoteMessageShortFormMessage(message.body)
      [] message.tag = AddQuoteMessageLongFormMessageCode -> EncodeAddQuoteMessageLongFormMessage(message.body)
      [] message.tag = SingleSideExecutedMessageCode -> EncodeSingleSideExecutedMessage(message.body)
      [] message.tag = SingleSideExecutedWithPriceMessageCode -> EncodeSingleSideExecutedWithPriceMessage(message.body)
      [] message.tag = OrderCancelMessageCode -> EncodeOrderCancelMessage(message.body)
      [] message.tag = SingleSideReplaceMessageShortFormCode -> EncodeSingleSideReplaceMessageShortForm(message.body)
      [] message.tag = SingleSideReplaceMessageLongFormCode -> EncodeSingleSideReplaceMessageLongForm(message.body)
      [] message.tag = SingleSideDeleteMessageCode -> EncodeSingleSideDeleteMessage(message.body)
      [] message.tag = SingleSideChangeMessageCode -> EncodeSingleSideChangeMessage(message.body)
      [] message.tag = QuoteReplaceMessageShortFormCode -> EncodeQuoteReplaceMessageShortForm(message.body)
      [] message.tag = QuoteReplaceMessageLongFormCode -> EncodeQuoteReplaceMessageLongForm(message.body)
      [] message.tag = QuoteDeleteMessageCode -> EncodeQuoteDeleteMessage(message.body)
      [] message.tag = OptionsTradeMessagesNonAuctionCode -> EncodeOptionsTradeMessagesNonAuction(message.body)
      [] message.tag = OptionsCrossTradeMessageCode -> EncodeOptionsCrossTradeMessage(message.body)
      [] message.tag = BrokenTradeOrderExecutedMessageCode -> EncodeBrokenTradeOrderExecutedMessage(message.body)
      [] message.tag = NoiiMessageCode -> EncodeNoiiMessage(message.body)

DecodeUdpPayload(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = OptionsDirectoryMessageCode -> DecodeOptionsDirectoryMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = SecurityOpenMessageCode -> DecodeSecurityOpenMessage(bytes)
              [] tag = AddOrderMessageShortMessageFormCode -> DecodeAddOrderMessageShortMessageForm(bytes)
              [] tag = AddOrderMessageLongFormMessageCode -> DecodeAddOrderMessageLongFormMessage(bytes)
              [] tag = AddQuoteMessageShortFormMessageCode -> DecodeAddQuoteMessageShortFormMessage(bytes)
              [] tag = AddQuoteMessageLongFormMessageCode -> DecodeAddQuoteMessageLongFormMessage(bytes)
              [] tag = SingleSideExecutedMessageCode -> DecodeSingleSideExecutedMessage(bytes)
              [] tag = SingleSideExecutedWithPriceMessageCode -> DecodeSingleSideExecutedWithPriceMessage(bytes)
              [] tag = OrderCancelMessageCode -> DecodeOrderCancelMessage(bytes)
              [] tag = SingleSideReplaceMessageShortFormCode -> DecodeSingleSideReplaceMessageShortForm(bytes)
              [] tag = SingleSideReplaceMessageLongFormCode -> DecodeSingleSideReplaceMessageLongForm(bytes)
              [] tag = SingleSideDeleteMessageCode -> DecodeSingleSideDeleteMessage(bytes)
              [] tag = SingleSideChangeMessageCode -> DecodeSingleSideChangeMessage(bytes)
              [] tag = QuoteReplaceMessageShortFormCode -> DecodeQuoteReplaceMessageShortForm(bytes)
              [] tag = QuoteReplaceMessageLongFormCode -> DecodeQuoteReplaceMessageLongForm(bytes)
              [] tag = QuoteDeleteMessageCode -> DecodeQuoteDeleteMessage(bytes)
              [] tag = OptionsTradeMessagesNonAuctionCode -> DecodeOptionsTradeMessagesNonAuction(bytes)
              [] tag = OptionsCrossTradeMessageCode -> DecodeOptionsCrossTradeMessage(bytes)
              [] tag = BrokenTradeOrderExecutedMessageCode -> DecodeBrokenTradeOrderExecutedMessage(bytes)
              [] tag = NoiiMessageCode -> DecodeNoiiMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroUdpPayload == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Udp Payload in turn, at the values the message it names is checked at *)
CheckedUdpPayload ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> OptionsDirectoryMessageCode, body |-> one] : one \in CheckedOptionsDirectoryMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> SecurityOpenMessageCode, body |-> one] : one \in CheckedSecurityOpenMessage }
        \cup { [tag |-> AddOrderMessageShortMessageFormCode, body |-> one] : one \in CheckedAddOrderMessageShortMessageForm }
        \cup { [tag |-> AddOrderMessageLongFormMessageCode, body |-> one] : one \in CheckedAddOrderMessageLongFormMessage }
        \cup { [tag |-> AddQuoteMessageShortFormMessageCode, body |-> one] : one \in CheckedAddQuoteMessageShortFormMessage }
        \cup { [tag |-> AddQuoteMessageLongFormMessageCode, body |-> one] : one \in CheckedAddQuoteMessageLongFormMessage }
        \cup { [tag |-> SingleSideExecutedMessageCode, body |-> one] : one \in CheckedSingleSideExecutedMessage }
        \cup { [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> one] : one \in CheckedSingleSideExecutedWithPriceMessage }
        \cup { [tag |-> OrderCancelMessageCode, body |-> one] : one \in CheckedOrderCancelMessage }
        \cup { [tag |-> SingleSideReplaceMessageShortFormCode, body |-> one] : one \in CheckedSingleSideReplaceMessageShortForm }
        \cup { [tag |-> SingleSideReplaceMessageLongFormCode, body |-> one] : one \in CheckedSingleSideReplaceMessageLongForm }
        \cup { [tag |-> SingleSideDeleteMessageCode, body |-> one] : one \in CheckedSingleSideDeleteMessage }
        \cup { [tag |-> SingleSideChangeMessageCode, body |-> one] : one \in CheckedSingleSideChangeMessage }
        \cup { [tag |-> QuoteReplaceMessageShortFormCode, body |-> one] : one \in CheckedQuoteReplaceMessageShortForm }
        \cup { [tag |-> QuoteReplaceMessageLongFormCode, body |-> one] : one \in CheckedQuoteReplaceMessageLongForm }
        \cup { [tag |-> QuoteDeleteMessageCode, body |-> one] : one \in CheckedQuoteDeleteMessage }
        \cup { [tag |-> OptionsTradeMessagesNonAuctionCode, body |-> one] : one \in CheckedOptionsTradeMessagesNonAuction }
        \cup { [tag |-> OptionsCrossTradeMessageCode, body |-> one] : one \in CheckedOptionsCrossTradeMessage }
        \cup { [tag |-> BrokenTradeOrderExecutedMessageCode, body |-> one] : one \in CheckedBrokenTradeOrderExecutedMessage }
        \cup { [tag |-> NoiiMessageCode, body |-> one] : one \in CheckedNoiiMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ udpPayload : UdpPayload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.udpPayload.tag, 1)
        \o EncodeUdpPayload(message.udpPayload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET udpPayload == DecodeUdpPayload(messageType.value, messageType.rest) IN IF ~udpPayload.ok THEN Fail ELSE
    Ok([ udpPayload |-> udpPayload.value ], udpPayload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ udpPayload |-> ZeroUdpPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.udpPayload = one] : one \in CheckedUdpPayload }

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
    { [ZeroMessage EXCEPT !.udpPayload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OptionsDirectoryMessageCode, body |-> ZeroOptionsDirectoryMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> TradingActionMessageCode, body |-> ZeroTradingActionMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> SecurityOpenMessageCode, body |-> ZeroSecurityOpenMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddOrderMessageShortMessageFormCode, body |-> ZeroAddOrderMessageShortMessageForm]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddOrderMessageLongFormMessageCode, body |-> ZeroAddOrderMessageLongFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddQuoteMessageShortFormMessageCode, body |-> ZeroAddQuoteMessageShortFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddQuoteMessageLongFormMessageCode, body |-> ZeroAddQuoteMessageLongFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> SingleSideExecutedMessageCode, body |-> ZeroSingleSideExecutedMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> ZeroSingleSideExecutedWithPriceMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderCancelMessageCode, body |-> ZeroOrderCancelMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> SingleSideReplaceMessageShortFormCode, body |-> ZeroSingleSideReplaceMessageShortForm]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> SingleSideReplaceMessageLongFormCode, body |-> ZeroSingleSideReplaceMessageLongForm]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> SingleSideDeleteMessageCode, body |-> ZeroSingleSideDeleteMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> SingleSideChangeMessageCode, body |-> ZeroSingleSideChangeMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> QuoteReplaceMessageShortFormCode, body |-> ZeroQuoteReplaceMessageShortForm]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> QuoteReplaceMessageLongFormCode, body |-> ZeroQuoteReplaceMessageLongForm]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> QuoteDeleteMessageCode, body |-> ZeroQuoteDeleteMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OptionsTradeMessagesNonAuctionCode, body |-> ZeroOptionsTradeMessagesNonAuction]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OptionsCrossTradeMessageCode, body |-> ZeroOptionsCrossTradeMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> BrokenTradeOrderExecutedMessageCode, body |-> ZeroBrokenTradeOrderExecutedMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> NoiiMessageCode, body |-> ZeroNoiiMessage]] }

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

(* Every Security Open Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityOpenMessage ==
    \A message \in CheckedSecurityOpenMessage :
        LET read == DecodeSecurityOpenMessage(EncodeSecurityOpenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Message Short Message Form decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessageShortMessageForm ==
    \A message \in CheckedAddOrderMessageShortMessageForm :
        LET read == DecodeAddOrderMessageShortMessageForm(EncodeAddOrderMessageShortMessageForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Message Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderMessageLongFormMessage ==
    \A message \in CheckedAddOrderMessageLongFormMessage :
        LET read == DecodeAddOrderMessageLongFormMessage(EncodeAddOrderMessageLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Message Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteMessageShortFormMessage ==
    \A message \in CheckedAddQuoteMessageShortFormMessage :
        LET read == DecodeAddQuoteMessageShortFormMessage(EncodeAddQuoteMessageShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Message Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteMessageLongFormMessage ==
    \A message \in CheckedAddQuoteMessageLongFormMessage :
        LET read == DecodeAddQuoteMessageLongFormMessage(EncodeAddQuoteMessageLongFormMessage(message))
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

(* Every Order Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderCancelMessage ==
    \A message \in CheckedOrderCancelMessage :
        LET read == DecodeOrderCancelMessage(EncodeOrderCancelMessage(message))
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

(* Every Single Side Delete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideDeleteMessage ==
    \A message \in CheckedSingleSideDeleteMessage :
        LET read == DecodeSingleSideDeleteMessage(EncodeSingleSideDeleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Single Side Change Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSingleSideChangeMessage ==
    \A message \in CheckedSingleSideChangeMessage :
        LET read == DecodeSingleSideChangeMessage(EncodeSingleSideChangeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Replace Message Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteReplaceMessageShortForm ==
    \A message \in CheckedQuoteReplaceMessageShortForm :
        LET read == DecodeQuoteReplaceMessageShortForm(EncodeQuoteReplaceMessageShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Replace Message Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteReplaceMessageLongForm ==
    \A message \in CheckedQuoteReplaceMessageLongForm :
        LET read == DecodeQuoteReplaceMessageLongForm(EncodeQuoteReplaceMessageLongForm(message))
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

(* Every Options Trade Messages Non Auction decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsTradeMessagesNonAuction ==
    \A message \in CheckedOptionsTradeMessagesNonAuction :
        LET read == DecodeOptionsTradeMessagesNonAuction(EncodeOptionsTradeMessagesNonAuction(message))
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

(* Every Noii Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNoiiMessage ==
    \A message \in CheckedNoiiMessage :
        LET read == DecodeNoiiMessage(EncodeNoiiMessage(message))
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

(* A Udp Payload is selected by the Message Type it is written under *)
SelectsUdpPayload ==
    \A message \in CheckedUdpPayload :
        LET sent == EncodeUdpPayload(message)
            read == DecodeUdpPayload(message.tag, sent)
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

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     eventCode      |-> Placed(9, 1) ],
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

(* Options Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsDirectoryMessage ==
    << [ value |-> [ trackingNumber      |-> Placed(1, 2),
                     timestamp           |-> Placed(3, 6),
                     optionId            |-> Placed(9, 4),
                     securitySymbol      |-> Placed(13, 6),
                     expirationYear      |-> Placed(19, 1),
                     expirationMonth     |-> Placed(20, 1),
                     expirationDate      |-> Placed(21, 1),
                     explicitStrikePrice |-> Placed(22, 4),
                     optionType          |-> Placed(26, 1),
                     source              |-> Placed(27, 1),
                     underlyingSymbol    |-> Placed(28, 13),
                     optionsClosingType  |-> Placed(41, 1),
                     tradable            |-> Placed(42, 1),
                     mpv                 |-> Placed(43, 1) ],
         sent  |-> Placed(1, 43) ] >>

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
    << [ value |-> [ trackingNumber      |-> Placed(1, 2),
                     timestamp           |-> Placed(3, 6),
                     optionId            |-> Placed(9, 4),
                     currentTradingState |-> Placed(13, 1) ],
         sent  |-> Placed(1, 13) ] >>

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
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     optionId       |-> Placed(9, 4),
                     openState      |-> Placed(13, 1) ],
         sent  |-> Placed(1, 13) ] >>

(* Security Open Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityOpenMessage ==
    \A at \in DOMAIN LaidSecurityOpenMessage :
        LET laid == LaidSecurityOpenMessage[at]
            read == DecodeSecurityOpenMessage(laid.sent)
        IN  /\ EncodeSecurityOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message Short Message Form laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessageShortMessageForm ==
    << [ value |-> [ trackingNumber       |-> Placed(1, 2),
                     timestamp            |-> Placed(3, 6),
                     orderReferenceNumber |-> Placed(9, 8),
                     marketSide           |-> Placed(17, 1),
                     optionId             |-> Placed(18, 4),
                     priceShort           |-> Placed(22, 2),
                     volumeShort          |-> Placed(24, 2) ],
         sent  |-> Placed(1, 25) ] >>

(* Add Order Message Short Message Form writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessageShortMessageForm ==
    \A at \in DOMAIN LaidAddOrderMessageShortMessageForm :
        LET laid == LaidAddOrderMessageShortMessageForm[at]
            read == DecodeAddOrderMessageShortMessageForm(laid.sent)
        IN  /\ EncodeAddOrderMessageShortMessageForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessageLongFormMessage ==
    << [ value |-> [ trackingNumber       |-> Placed(1, 2),
                     timestamp            |-> Placed(3, 6),
                     orderReferenceNumber |-> Placed(9, 8),
                     marketSide           |-> Placed(17, 1),
                     optionId             |-> Placed(18, 4),
                     priceLong            |-> Placed(22, 4),
                     volumeLong           |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

(* Add Order Message Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessageLongFormMessage ==
    \A at \in DOMAIN LaidAddOrderMessageLongFormMessage :
        LET laid == LaidAddOrderMessageLongFormMessage[at]
            read == DecodeAddOrderMessageLongFormMessage(laid.sent)
        IN  /\ EncodeAddOrderMessageLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Message Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteMessageShortFormMessage ==
    << [ value |-> [ trackingNumber     |-> Placed(1, 2),
                     timestamp          |-> Placed(3, 6),
                     bidReferenceNumber |-> Placed(9, 8),
                     askReferenceNumber |-> Placed(17, 8),
                     optionId           |-> Placed(25, 4),
                     bidPriceShort      |-> Placed(29, 2),
                     bidSizeShort       |-> Placed(31, 2),
                     askPriceShort      |-> Placed(33, 2),
                     askSizeShort       |-> Placed(35, 2) ],
         sent  |-> Placed(1, 36) ] >>

(* Add Quote Message Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteMessageShortFormMessage ==
    \A at \in DOMAIN LaidAddQuoteMessageShortFormMessage :
        LET laid == LaidAddQuoteMessageShortFormMessage[at]
            read == DecodeAddQuoteMessageShortFormMessage(laid.sent)
        IN  /\ EncodeAddQuoteMessageShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Message Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteMessageLongFormMessage ==
    << [ value |-> [ trackingNumber     |-> Placed(1, 2),
                     timestamp          |-> Placed(3, 6),
                     bidReferenceNumber |-> Placed(9, 8),
                     askReferenceNumber |-> Placed(17, 8),
                     optionId           |-> Placed(25, 4),
                     bid                |-> Placed(29, 4),
                     bidSizeLong        |-> Placed(33, 4),
                     ask                |-> Placed(37, 4),
                     askSizeLong        |-> Placed(41, 4) ],
         sent  |-> Placed(1, 44) ] >>

(* Add Quote Message Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteMessageLongFormMessage ==
    \A at \in DOMAIN LaidAddQuoteMessageLongFormMessage :
        LET laid == LaidAddQuoteMessageLongFormMessage[at]
            read == DecodeAddQuoteMessageLongFormMessage(laid.sent)
        IN  /\ EncodeAddQuoteMessageLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideExecutedMessage ==
    << [ value |-> [ trackingNumber    |-> Placed(1, 2),
                     timestamp         |-> Placed(3, 6),
                     referenceNumber   |-> Placed(9, 8),
                     executedContracts |-> Placed(17, 4),
                     crossNumber       |-> Placed(21, 4),
                     matchNumber       |-> Placed(25, 4) ],
         sent  |-> Placed(1, 28) ] >>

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
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 6),
                     referenceNumber |-> Placed(9, 8),
                     crossNumber     |-> Placed(17, 4),
                     matchNumber     |-> Placed(21, 4),
                     printable       |-> Placed(25, 1),
                     priceLong       |-> Placed(26, 4),
                     volumeLong      |-> Placed(30, 4) ],
         sent  |-> Placed(1, 33) ] >>

(* Single Side Executed With Price Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideExecutedWithPriceMessage ==
    \A at \in DOMAIN LaidSingleSideExecutedWithPriceMessage :
        LET laid == LaidSingleSideExecutedWithPriceMessage[at]
            read == DecodeSingleSideExecutedWithPriceMessage(laid.sent)
        IN  /\ EncodeSingleSideExecutedWithPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelMessage ==
    << [ value |-> [ trackingNumber       |-> Placed(1, 2),
                     timestamp            |-> Placed(3, 6),
                     orderReferenceNumber |-> Placed(9, 8),
                     cancelledContracts   |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Order Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelMessage ==
    \A at \in DOMAIN LaidOrderCancelMessage :
        LET laid == LaidOrderCancelMessage[at]
            read == DecodeOrderCancelMessage(laid.sent)
        IN  /\ EncodeOrderCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Replace Message Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideReplaceMessageShortForm ==
    << [ value |-> [ trackingNumber          |-> Placed(1, 2),
                     timestamp               |-> Placed(3, 6),
                     originalReferenceNumber |-> Placed(9, 8),
                     newReferenceNumber      |-> Placed(17, 8),
                     priceShort              |-> Placed(25, 2),
                     volumeShort             |-> Placed(27, 2) ],
         sent  |-> Placed(1, 28) ] >>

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
    << [ value |-> [ trackingNumber          |-> Placed(1, 2),
                     timestamp               |-> Placed(3, 6),
                     originalReferenceNumber |-> Placed(9, 8),
                     newReferenceNumber      |-> Placed(17, 8),
                     priceLong               |-> Placed(25, 4),
                     volumeLong              |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Single Side Replace Message Long Form writes every byte where the model places it, and reads it from there *)
LayoutSingleSideReplaceMessageLongForm ==
    \A at \in DOMAIN LaidSingleSideReplaceMessageLongForm :
        LET laid == LaidSingleSideReplaceMessageLongForm[at]
            read == DecodeSingleSideReplaceMessageLongForm(laid.sent)
        IN  /\ EncodeSingleSideReplaceMessageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideDeleteMessage ==
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 6),
                     referenceNumber |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Single Side Delete Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideDeleteMessage ==
    \A at \in DOMAIN LaidSingleSideDeleteMessage :
        LET laid == LaidSingleSideDeleteMessage[at]
            read == DecodeSingleSideDeleteMessage(laid.sent)
        IN  /\ EncodeSingleSideDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Single Side Change Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSingleSideChangeMessage ==
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 6),
                     referenceNumber |-> Placed(9, 8),
                     changeReason    |-> Placed(17, 1),
                     priceLong       |-> Placed(18, 4),
                     volumeLong      |-> Placed(22, 4) ],
         sent  |-> Placed(1, 25) ] >>

(* Single Side Change Message writes every byte where the model places it, and reads it from there *)
LayoutSingleSideChangeMessage ==
    \A at \in DOMAIN LaidSingleSideChangeMessage :
        LET laid == LaidSingleSideChangeMessage[at]
            read == DecodeSingleSideChangeMessage(laid.sent)
        IN  /\ EncodeSingleSideChangeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Replace Message Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReplaceMessageShortForm ==
    << [ value |-> [ trackingNumber             |-> Placed(1, 2),
                     timestamp                  |-> Placed(3, 6),
                     originalBidReferenceNumber |-> Placed(9, 8),
                     bidReferenceNumber         |-> Placed(17, 8),
                     originalAskReferenceNumber |-> Placed(25, 8),
                     askReferenceNumber         |-> Placed(33, 8),
                     bidPriceShort              |-> Placed(41, 2),
                     bidSizeShort               |-> Placed(43, 2),
                     askPriceShort              |-> Placed(45, 2),
                     askSizeShort               |-> Placed(47, 2) ],
         sent  |-> Placed(1, 48) ] >>

(* Quote Replace Message Short Form writes every byte where the model places it, and reads it from there *)
LayoutQuoteReplaceMessageShortForm ==
    \A at \in DOMAIN LaidQuoteReplaceMessageShortForm :
        LET laid == LaidQuoteReplaceMessageShortForm[at]
            read == DecodeQuoteReplaceMessageShortForm(laid.sent)
        IN  /\ EncodeQuoteReplaceMessageShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Replace Message Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReplaceMessageLongForm ==
    << [ value |-> [ trackingNumber             |-> Placed(1, 2),
                     timestamp                  |-> Placed(3, 6),
                     originalBidReferenceNumber |-> Placed(9, 8),
                     bidReferenceNumber         |-> Placed(17, 8),
                     originalAskReferenceNumber |-> Placed(25, 8),
                     askReferenceNumber         |-> Placed(33, 8),
                     bidPriceLong               |-> Placed(41, 4),
                     bidSizeLong                |-> Placed(45, 4),
                     askPriceLong               |-> Placed(49, 4),
                     askSizeLong                |-> Placed(53, 4) ],
         sent  |-> Placed(1, 56) ] >>

(* Quote Replace Message Long Form writes every byte where the model places it, and reads it from there *)
LayoutQuoteReplaceMessageLongForm ==
    \A at \in DOMAIN LaidQuoteReplaceMessageLongForm :
        LET laid == LaidQuoteReplaceMessageLongForm[at]
            read == DecodeQuoteReplaceMessageLongForm(laid.sent)
        IN  /\ EncodeQuoteReplaceMessageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteDeleteMessage ==
    << [ value |-> [ trackingNumber     |-> Placed(1, 2),
                     timestamp          |-> Placed(3, 6),
                     bidReferenceNumber |-> Placed(9, 8),
                     askReferenceNumber |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Quote Delete Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteDeleteMessage ==
    \A at \in DOMAIN LaidQuoteDeleteMessage :
        LET laid == LaidQuoteDeleteMessage[at]
            read == DecodeQuoteDeleteMessage(laid.sent)
        IN  /\ EncodeQuoteDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Trade Messages Non Auction laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsTradeMessagesNonAuction ==
    << [ value |-> [ trackingNumber   |-> Placed(1, 2),
                     timestamp        |-> Placed(3, 6),
                     buySellIndicator |-> Placed(9, 1),
                     optionId         |-> Placed(10, 4),
                     crossNumber      |-> Placed(14, 4),
                     matchNumber      |-> Placed(18, 4),
                     priceLong        |-> Placed(22, 4),
                     volumeLong       |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

(* Options Trade Messages Non Auction writes every byte where the model places it, and reads it from there *)
LayoutOptionsTradeMessagesNonAuction ==
    \A at \in DOMAIN LaidOptionsTradeMessagesNonAuction :
        LET laid == LaidOptionsTradeMessagesNonAuction[at]
            read == DecodeOptionsTradeMessagesNonAuction(laid.sent)
        IN  /\ EncodeOptionsTradeMessagesNonAuction(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Cross Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsCrossTradeMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     optionId       |-> Placed(9, 4),
                     crossNumber    |-> Placed(13, 4),
                     matchNumber    |-> Placed(17, 4),
                     crossType      |-> Placed(21, 1),
                     priceLong      |-> Placed(22, 4),
                     volumeLong     |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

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
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     crossNumber    |-> Placed(9, 4),
                     matchNumber    |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Broken Trade Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutBrokenTradeOrderExecutedMessage ==
    \A at \in DOMAIN LaidBrokenTradeOrderExecutedMessage :
        LET laid == LaidBrokenTradeOrderExecutedMessage[at]
            read == DecodeBrokenTradeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeBrokenTradeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Noii Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNoiiMessage ==
    << [ value |-> [ trackingNumber        |-> Placed(1, 2),
                     timestamp             |-> Placed(3, 6),
                     auctionId             |-> Placed(9, 4),
                     auctionType           |-> Placed(13, 1),
                     pairedContracts       |-> Placed(14, 4),
                     imbalanceDirection    |-> Placed(18, 1),
                     optionId              |-> Placed(19, 4),
                     imbalancePrice        |-> Placed(23, 4),
                     imbalanceVolume       |-> Placed(27, 4),
                     customerFirmIndicator |-> Placed(31, 1),
                     reserved3             |-> Placed(32, 3) ],
         sent  |-> Placed(1, 34) ] >>

(* Noii Message writes every byte where the model places it, and reads it from there *)
LayoutNoiiMessage ==
    \A at \in DOMAIN LaidNoiiMessage :
        LET laid == LaidNoiiMessage[at]
            read == DecodeNoiiMessage(laid.sent)
        IN  /\ EncodeNoiiMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ udpPayload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 10, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OptionsDirectoryMessageCode, body |-> LaidOptionsDirectoryMessage[1].value] ],
         sent  |-> <<0, 44, 82>> \o LaidOptionsDirectoryMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<0, 14, 72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> SecurityOpenMessageCode, body |-> LaidSecurityOpenMessage[1].value] ],
         sent  |-> <<0, 14, 79>> \o LaidSecurityOpenMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddOrderMessageShortMessageFormCode, body |-> LaidAddOrderMessageShortMessageForm[1].value] ],
         sent  |-> <<0, 26, 97>> \o LaidAddOrderMessageShortMessageForm[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddOrderMessageLongFormMessageCode, body |-> LaidAddOrderMessageLongFormMessage[1].value] ],
         sent  |-> <<0, 30, 65>> \o LaidAddOrderMessageLongFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddQuoteMessageShortFormMessageCode, body |-> LaidAddQuoteMessageShortFormMessage[1].value] ],
         sent  |-> <<0, 37, 106>> \o LaidAddQuoteMessageShortFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddQuoteMessageLongFormMessageCode, body |-> LaidAddQuoteMessageLongFormMessage[1].value] ],
         sent  |-> <<0, 45, 74>> \o LaidAddQuoteMessageLongFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> SingleSideExecutedMessageCode, body |-> LaidSingleSideExecutedMessage[1].value] ],
         sent  |-> <<0, 29, 69>> \o LaidSingleSideExecutedMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> SingleSideExecutedWithPriceMessageCode, body |-> LaidSingleSideExecutedWithPriceMessage[1].value] ],
         sent  |-> <<0, 34, 67>> \o LaidSingleSideExecutedWithPriceMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderCancelMessageCode, body |-> LaidOrderCancelMessage[1].value] ],
         sent  |-> <<0, 21, 88>> \o LaidOrderCancelMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> SingleSideReplaceMessageShortFormCode, body |-> LaidSingleSideReplaceMessageShortForm[1].value] ],
         sent  |-> <<0, 29, 117>> \o LaidSingleSideReplaceMessageShortForm[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> SingleSideReplaceMessageLongFormCode, body |-> LaidSingleSideReplaceMessageLongForm[1].value] ],
         sent  |-> <<0, 33, 85>> \o LaidSingleSideReplaceMessageLongForm[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> SingleSideDeleteMessageCode, body |-> LaidSingleSideDeleteMessage[1].value] ],
         sent  |-> <<0, 17, 68>> \o LaidSingleSideDeleteMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> SingleSideChangeMessageCode, body |-> LaidSingleSideChangeMessage[1].value] ],
         sent  |-> <<0, 26, 71>> \o LaidSingleSideChangeMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> QuoteReplaceMessageShortFormCode, body |-> LaidQuoteReplaceMessageShortForm[1].value] ],
         sent  |-> <<0, 49, 107>> \o LaidQuoteReplaceMessageShortForm[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> QuoteReplaceMessageLongFormCode, body |-> LaidQuoteReplaceMessageLongForm[1].value] ],
         sent  |-> <<0, 57, 75>> \o LaidQuoteReplaceMessageLongForm[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> QuoteDeleteMessageCode, body |-> LaidQuoteDeleteMessage[1].value] ],
         sent  |-> <<0, 25, 89>> \o LaidQuoteDeleteMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OptionsTradeMessagesNonAuctionCode, body |-> LaidOptionsTradeMessagesNonAuction[1].value] ],
         sent  |-> <<0, 30, 80>> \o LaidOptionsTradeMessagesNonAuction[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OptionsCrossTradeMessageCode, body |-> LaidOptionsCrossTradeMessage[1].value] ],
         sent  |-> <<0, 30, 81>> \o LaidOptionsCrossTradeMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> BrokenTradeOrderExecutedMessageCode, body |-> LaidBrokenTradeOrderExecutedMessage[1].value] ],
         sent  |-> <<0, 17, 66>> \o LaidBrokenTradeOrderExecutedMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> NoiiMessageCode, body |-> LaidNoiiMessage[1].value] ],
         sent  |-> <<0, 35, 73>> \o LaidNoiiMessage[1].sent ] >>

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

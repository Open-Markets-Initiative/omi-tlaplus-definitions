----------------- MODULE NtxOptions_DepthOfMarket_v2_2_Udp -----------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Depth Of Market v2.2                                           *)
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
(* Derivative Directory Message: 86 bytes                                  *)
(***************************************************************************)

DerivativeDirectoryMessage ==
    [ trackingNumber      : Sample(2),
      timestamp           : Sample(8),
      instrumentId        : Sample(4),
      securitySymbol      : Sample(6),
      expirationYear      : Sample(1),
      expirationMonth     : Sample(1),
      expirationDate      : Sample(1),
      explicitStrikePrice : Sample(4),
      optionType          : Sample(1),
      underlyingSymbol    : Sample(13),
      closingType         : Sample(1),
      tradable            : Sample(1),
      mpv                 : Sample(1),
      isin                : Sample(12),
      tickSizeTableId     : Sample(2),
      priceNotation       : Sample(1),
      volumeNotation      : Sample(1),
      financialProduct    : Sample(2),
      marketSegmentId     : Sample(1),
      tradingCurrency     : Sample(3),
      mic                 : Sample(4),
      instrumentLongName  : Sample(16) ]

EncodeDerivativeDirectoryMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.securitySymbol
        \o message.expirationYear
        \o message.expirationMonth
        \o message.expirationDate
        \o message.explicitStrikePrice
        \o message.optionType
        \o message.underlyingSymbol
        \o message.closingType
        \o message.tradable
        \o message.mpv
        \o message.isin
        \o message.tickSizeTableId
        \o message.priceNotation
        \o message.volumeNotation
        \o message.financialProduct
        \o message.marketSegmentId
        \o message.tradingCurrency
        \o message.mic
        \o message.instrumentLongName

DecodeDerivativeDirectoryMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET securitySymbol == ReadBytes(instrumentId.rest, 6) IN IF ~securitySymbol.ok THEN Fail ELSE
    LET expirationYear == ReadBytes(securitySymbol.rest, 1) IN IF ~expirationYear.ok THEN Fail ELSE
    LET expirationMonth == ReadBytes(expirationYear.rest, 1) IN IF ~expirationMonth.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(expirationMonth.rest, 1) IN IF ~expirationDate.ok THEN Fail ELSE
    LET explicitStrikePrice == ReadBytes(expirationDate.rest, 4) IN IF ~explicitStrikePrice.ok THEN Fail ELSE
    LET optionType == ReadBytes(explicitStrikePrice.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(optionType.rest, 13) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET closingType == ReadBytes(underlyingSymbol.rest, 1) IN IF ~closingType.ok THEN Fail ELSE
    LET tradable == ReadBytes(closingType.rest, 1) IN IF ~tradable.ok THEN Fail ELSE
    LET mpv == ReadBytes(tradable.rest, 1) IN IF ~mpv.ok THEN Fail ELSE
    LET isin == ReadBytes(mpv.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET tickSizeTableId == ReadBytes(isin.rest, 2) IN IF ~tickSizeTableId.ok THEN Fail ELSE
    LET priceNotation == ReadBytes(tickSizeTableId.rest, 1) IN IF ~priceNotation.ok THEN Fail ELSE
    LET volumeNotation == ReadBytes(priceNotation.rest, 1) IN IF ~volumeNotation.ok THEN Fail ELSE
    LET financialProduct == ReadBytes(volumeNotation.rest, 2) IN IF ~financialProduct.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(financialProduct.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingCurrency == ReadBytes(marketSegmentId.rest, 3) IN IF ~tradingCurrency.ok THEN Fail ELSE
    LET mic == ReadBytes(tradingCurrency.rest, 4) IN IF ~mic.ok THEN Fail ELSE
    LET instrumentLongName == ReadBytes(mic.rest, 16) IN IF ~instrumentLongName.ok THEN Fail ELSE
    Ok([ trackingNumber      |-> trackingNumber.value,
         timestamp           |-> timestamp.value,
         instrumentId        |-> instrumentId.value,
         securitySymbol      |-> securitySymbol.value,
         expirationYear      |-> expirationYear.value,
         expirationMonth     |-> expirationMonth.value,
         expirationDate      |-> expirationDate.value,
         explicitStrikePrice |-> explicitStrikePrice.value,
         optionType          |-> optionType.value,
         underlyingSymbol    |-> underlyingSymbol.value,
         closingType         |-> closingType.value,
         tradable            |-> tradable.value,
         mpv                 |-> mpv.value,
         isin                |-> isin.value,
         tickSizeTableId     |-> tickSizeTableId.value,
         priceNotation       |-> priceNotation.value,
         volumeNotation      |-> volumeNotation.value,
         financialProduct    |-> financialProduct.value,
         marketSegmentId     |-> marketSegmentId.value,
         tradingCurrency     |-> tradingCurrency.value,
         mic                 |-> mic.value,
         instrumentLongName  |-> instrumentLongName.value ], instrumentLongName.rest)

ZeroDerivativeDirectoryMessage ==
    [ trackingNumber      |-> [i \in 1 .. 2 |-> 0],
      timestamp           |-> [i \in 1 .. 8 |-> 0],
      instrumentId        |-> [i \in 1 .. 4 |-> 0],
      securitySymbol      |-> [i \in 1 .. 6 |-> 0],
      expirationYear      |-> [i \in 1 .. 1 |-> 0],
      expirationMonth     |-> [i \in 1 .. 1 |-> 0],
      expirationDate      |-> [i \in 1 .. 1 |-> 0],
      explicitStrikePrice |-> [i \in 1 .. 4 |-> 0],
      optionType          |-> [i \in 1 .. 1 |-> 0],
      underlyingSymbol    |-> [i \in 1 .. 13 |-> 0],
      closingType         |-> [i \in 1 .. 1 |-> 0],
      tradable            |-> [i \in 1 .. 1 |-> 0],
      mpv                 |-> [i \in 1 .. 1 |-> 0],
      isin                |-> [i \in 1 .. 12 |-> 0],
      tickSizeTableId     |-> [i \in 1 .. 2 |-> 0],
      priceNotation       |-> [i \in 1 .. 1 |-> 0],
      volumeNotation      |-> [i \in 1 .. 1 |-> 0],
      financialProduct    |-> [i \in 1 .. 2 |-> 0],
      marketSegmentId     |-> [i \in 1 .. 1 |-> 0],
      tradingCurrency     |-> [i \in 1 .. 3 |-> 0],
      mic                 |-> [i \in 1 .. 4 |-> 0],
      instrumentLongName  |-> [i \in 1 .. 16 |-> 0] ]

(* Derivative Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativeDirectoryMessage ==
    { ZeroDerivativeDirectoryMessage }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.securitySymbol = one] : one \in Sample(6) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.expirationYear = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.expirationMonth = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.expirationDate = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.explicitStrikePrice = one] : one \in Sample(4) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(13) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.closingType = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.tradable = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.mpv = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.tickSizeTableId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.priceNotation = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.volumeNotation = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.financialProduct = one] : one \in Sample(2) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.tradingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.mic = one] : one \in Sample(4) }
        \cup { [ZeroDerivativeDirectoryMessage EXCEPT !.instrumentLongName = one] : one \in Sample(16) }

(***************************************************************************)
(* Trading Action Message: 15 bytes                                        *)
(***************************************************************************)

TradingActionMessage ==
    [ trackingNumber      : Sample(2),
      timestamp           : Sample(8),
      instrumentId        : Sample(4),
      currentTradingState : Sample(1) ]

EncodeTradingActionMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.currentTradingState

DecodeTradingActionMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET currentTradingState == ReadBytes(instrumentId.rest, 1) IN IF ~currentTradingState.ok THEN Fail ELSE
    Ok([ trackingNumber      |-> trackingNumber.value,
         timestamp           |-> timestamp.value,
         instrumentId        |-> instrumentId.value,
         currentTradingState |-> currentTradingState.value ], currentTradingState.rest)

ZeroTradingActionMessage ==
    [ trackingNumber      |-> [i \in 1 .. 2 |-> 0],
      timestamp           |-> [i \in 1 .. 8 |-> 0],
      instrumentId        |-> [i \in 1 .. 4 |-> 0],
      currentTradingState |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingActionMessage ==
    { ZeroTradingActionMessage }
        \cup { [ZeroTradingActionMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradingActionMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroTradingActionMessage EXCEPT !.currentTradingState = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Short Form Message: 30 bytes                                  *)
(***************************************************************************)

AddOrderShortFormMessage ==
    [ trackingNumber       : Sample(2),
      timestamp            : Sample(8),
      instrumentId         : Sample(4),
      orderReferenceNumber : Sample(8),
      marketSide           : Sample(1),
      orderCapacity        : Sample(1),
      priceShort           : Sample(2),
      volumeShort          : Sample(2),
      rank                 : Sample(2) ]

EncodeAddOrderShortFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.orderReferenceNumber
        \o message.marketSide
        \o message.orderCapacity
        \o message.priceShort
        \o message.volumeShort
        \o message.rank

DecodeAddOrderShortFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET marketSide == ReadBytes(orderReferenceNumber.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(marketSide.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET priceShort == ReadBytes(orderCapacity.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET volumeShort == ReadBytes(priceShort.rest, 2) IN IF ~volumeShort.ok THEN Fail ELSE
    LET rank == ReadBytes(volumeShort.rest, 2) IN IF ~rank.ok THEN Fail ELSE
    Ok([ trackingNumber       |-> trackingNumber.value,
         timestamp            |-> timestamp.value,
         instrumentId         |-> instrumentId.value,
         orderReferenceNumber |-> orderReferenceNumber.value,
         marketSide           |-> marketSide.value,
         orderCapacity        |-> orderCapacity.value,
         priceShort           |-> priceShort.value,
         volumeShort          |-> volumeShort.value,
         rank                 |-> rank.value ], rank.rest)

ZeroAddOrderShortFormMessage ==
    [ trackingNumber       |-> [i \in 1 .. 2 |-> 0],
      timestamp            |-> [i \in 1 .. 8 |-> 0],
      instrumentId         |-> [i \in 1 .. 4 |-> 0],
      orderReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      marketSide           |-> [i \in 1 .. 1 |-> 0],
      orderCapacity        |-> [i \in 1 .. 1 |-> 0],
      priceShort           |-> [i \in 1 .. 2 |-> 0],
      volumeShort          |-> [i \in 1 .. 2 |-> 0],
      rank                 |-> [i \in 1 .. 2 |-> 0] ]

(* Add Order Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderShortFormMessage ==
    { ZeroAddOrderShortFormMessage }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.volumeShort = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderShortFormMessage EXCEPT !.rank = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Order Long Form Message: 34 bytes                                   *)
(***************************************************************************)

AddOrderLongFormMessage ==
    [ trackingNumber       : Sample(2),
      timestamp            : Sample(8),
      instrumentId         : Sample(4),
      orderReferenceNumber : Sample(8),
      marketSide           : Sample(1),
      orderCapacity        : Sample(1),
      priceLong            : Sample(4),
      volumeLong           : Sample(4),
      rank                 : Sample(2) ]

EncodeAddOrderLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.orderReferenceNumber
        \o message.marketSide
        \o message.orderCapacity
        \o message.priceLong
        \o message.volumeLong
        \o message.rank

DecodeAddOrderLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET marketSide == ReadBytes(orderReferenceNumber.rest, 1) IN IF ~marketSide.ok THEN Fail ELSE
    LET orderCapacity == ReadBytes(marketSide.rest, 1) IN IF ~orderCapacity.ok THEN Fail ELSE
    LET priceLong == ReadBytes(orderCapacity.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    LET rank == ReadBytes(volumeLong.rest, 2) IN IF ~rank.ok THEN Fail ELSE
    Ok([ trackingNumber       |-> trackingNumber.value,
         timestamp            |-> timestamp.value,
         instrumentId         |-> instrumentId.value,
         orderReferenceNumber |-> orderReferenceNumber.value,
         marketSide           |-> marketSide.value,
         orderCapacity        |-> orderCapacity.value,
         priceLong            |-> priceLong.value,
         volumeLong           |-> volumeLong.value,
         rank                 |-> rank.value ], rank.rest)

ZeroAddOrderLongFormMessage ==
    [ trackingNumber       |-> [i \in 1 .. 2 |-> 0],
      timestamp            |-> [i \in 1 .. 8 |-> 0],
      instrumentId         |-> [i \in 1 .. 4 |-> 0],
      orderReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      marketSide           |-> [i \in 1 .. 1 |-> 0],
      orderCapacity        |-> [i \in 1 .. 1 |-> 0],
      priceLong            |-> [i \in 1 .. 4 |-> 0],
      volumeLong           |-> [i \in 1 .. 4 |-> 0],
      rank                 |-> [i \in 1 .. 2 |-> 0] ]

(* Add Order Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderLongFormMessage ==
    { ZeroAddOrderLongFormMessage }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.marketSide = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.orderCapacity = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderLongFormMessage EXCEPT !.rank = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Quote Short Form Message: 38 bytes                                  *)
(***************************************************************************)

AddQuoteShortFormMessage ==
    [ trackingNumber     : Sample(2),
      timestamp          : Sample(8),
      instrumentId       : Sample(4),
      bidReferenceNumber : Sample(8),
      askReferenceNumber : Sample(8),
      bidPriceShort      : Sample(2),
      bidSizeShort       : Sample(2),
      askPriceShort      : Sample(2),
      askSizeShort       : Sample(2) ]

EncodeAddQuoteShortFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.bidReferenceNumber
        \o message.askReferenceNumber
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.askPriceShort
        \o message.askSizeShort

DecodeAddQuoteShortFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(askReferenceNumber.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    Ok([ trackingNumber     |-> trackingNumber.value,
         timestamp          |-> timestamp.value,
         instrumentId       |-> instrumentId.value,
         bidReferenceNumber |-> bidReferenceNumber.value,
         askReferenceNumber |-> askReferenceNumber.value,
         bidPriceShort      |-> bidPriceShort.value,
         bidSizeShort       |-> bidSizeShort.value,
         askPriceShort      |-> askPriceShort.value,
         askSizeShort       |-> askSizeShort.value ], askSizeShort.rest)

ZeroAddQuoteShortFormMessage ==
    [ trackingNumber     |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      instrumentId       |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      bidPriceShort      |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort       |-> [i \in 1 .. 2 |-> 0],
      askPriceShort      |-> [i \in 1 .. 2 |-> 0],
      askSizeShort       |-> [i \in 1 .. 2 |-> 0] ]

(* Add Quote Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteShortFormMessage ==
    { ZeroAddQuoteShortFormMessage }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteShortFormMessage EXCEPT !.askSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Add Quote Long Form Message: 46 bytes                                   *)
(***************************************************************************)

AddQuoteLongFormMessage ==
    [ trackingNumber     : Sample(2),
      timestamp          : Sample(8),
      instrumentId       : Sample(4),
      bidReferenceNumber : Sample(8),
      askReferenceNumber : Sample(8),
      bidPriceLong       : Sample(4),
      bidSizeLong        : Sample(4),
      askPriceLong       : Sample(4),
      askSizeLong        : Sample(4) ]

EncodeAddQuoteLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.bidReferenceNumber
        \o message.askReferenceNumber
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.askPriceLong
        \o message.askSizeLong

DecodeAddQuoteLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(askReferenceNumber.rest, 4) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    Ok([ trackingNumber     |-> trackingNumber.value,
         timestamp          |-> timestamp.value,
         instrumentId       |-> instrumentId.value,
         bidReferenceNumber |-> bidReferenceNumber.value,
         askReferenceNumber |-> askReferenceNumber.value,
         bidPriceLong       |-> bidPriceLong.value,
         bidSizeLong        |-> bidSizeLong.value,
         askPriceLong       |-> askPriceLong.value,
         askSizeLong        |-> askSizeLong.value ], askSizeLong.rest)

ZeroAddQuoteLongFormMessage ==
    [ trackingNumber     |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      instrumentId       |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      bidPriceLong       |-> [i \in 1 .. 4 |-> 0],
      bidSizeLong        |-> [i \in 1 .. 4 |-> 0],
      askPriceLong       |-> [i \in 1 .. 4 |-> 0],
      askSizeLong        |-> [i \in 1 .. 4 |-> 0] ]

(* Add Quote Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedAddQuoteLongFormMessage ==
    { ZeroAddQuoteLongFormMessage }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.bidPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.askPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroAddQuoteLongFormMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Executed Message: 38 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(8),
      instrumentId    : Sample(4),
      strategyId      : Sample(4),
      referenceNumber : Sample(8),
      executedVolume  : Sample(4),
      crossNumber     : Sample(4),
      matchNumber     : Sample(4) ]

EncodeOrderExecutedMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.strategyId
        \o message.referenceNumber
        \o message.executedVolume
        \o message.crossNumber
        \o message.matchNumber

DecodeOrderExecutedMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET strategyId == ReadBytes(instrumentId.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(strategyId.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    LET executedVolume == ReadBytes(referenceNumber.rest, 4) IN IF ~executedVolume.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(executedVolume.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         instrumentId    |-> instrumentId.value,
         strategyId      |-> strategyId.value,
         referenceNumber |-> referenceNumber.value,
         executedVolume  |-> executedVolume.value,
         crossNumber     |-> crossNumber.value,
         matchNumber     |-> matchNumber.value ], matchNumber.rest)

ZeroOrderExecutedMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 8 |-> 0],
      instrumentId    |-> [i \in 1 .. 4 |-> 0],
      strategyId      |-> [i \in 1 .. 4 |-> 0],
      referenceNumber |-> [i \in 1 .. 8 |-> 0],
      executedVolume  |-> [i \in 1 .. 4 |-> 0],
      crossNumber     |-> [i \in 1 .. 4 |-> 0],
      matchNumber     |-> [i \in 1 .. 4 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executedVolume = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Executed With Price Message: 43 bytes                             *)
(***************************************************************************)

OrderExecutedWithPriceMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(8),
      instrumentId    : Sample(4),
      strategyId      : Sample(4),
      referenceNumber : Sample(8),
      crossNumber     : Sample(4),
      matchNumber     : Sample(4),
      printable       : Sample(1),
      priceLong       : Sample(4),
      volumeLong      : Sample(4) ]

EncodeOrderExecutedWithPriceMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.strategyId
        \o message.referenceNumber
        \o message.crossNumber
        \o message.matchNumber
        \o message.printable
        \o message.priceLong
        \o message.volumeLong

DecodeOrderExecutedWithPriceMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET strategyId == ReadBytes(instrumentId.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(strategyId.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(referenceNumber.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET printable == ReadBytes(matchNumber.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET priceLong == ReadBytes(printable.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         instrumentId    |-> instrumentId.value,
         strategyId      |-> strategyId.value,
         referenceNumber |-> referenceNumber.value,
         crossNumber     |-> crossNumber.value,
         matchNumber     |-> matchNumber.value,
         printable       |-> printable.value,
         priceLong       |-> priceLong.value,
         volumeLong      |-> volumeLong.value ], volumeLong.rest)

ZeroOrderExecutedWithPriceMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 8 |-> 0],
      instrumentId    |-> [i \in 1 .. 4 |-> 0],
      strategyId      |-> [i \in 1 .. 4 |-> 0],
      referenceNumber |-> [i \in 1 .. 8 |-> 0],
      crossNumber     |-> [i \in 1 .. 4 |-> 0],
      matchNumber     |-> [i \in 1 .. 4 |-> 0],
      printable       |-> [i \in 1 .. 1 |-> 0],
      priceLong       |-> [i \in 1 .. 4 |-> 0],
      volumeLong      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Executed With Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedWithPriceMessage ==
    { ZeroOrderExecutedWithPriceMessage }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Cancel Message: 26 bytes                                          *)
(***************************************************************************)

OrderCancelMessage ==
    [ trackingNumber       : Sample(2),
      timestamp            : Sample(8),
      instrumentId         : Sample(4),
      orderReferenceNumber : Sample(8),
      cancelledVolume      : Sample(4) ]

EncodeOrderCancelMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.orderReferenceNumber
        \o message.cancelledVolume

DecodeOrderCancelMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET cancelledVolume == ReadBytes(orderReferenceNumber.rest, 4) IN IF ~cancelledVolume.ok THEN Fail ELSE
    Ok([ trackingNumber       |-> trackingNumber.value,
         timestamp            |-> timestamp.value,
         instrumentId         |-> instrumentId.value,
         orderReferenceNumber |-> orderReferenceNumber.value,
         cancelledVolume      |-> cancelledVolume.value ], cancelledVolume.rest)

ZeroOrderCancelMessage ==
    [ trackingNumber       |-> [i \in 1 .. 2 |-> 0],
      timestamp            |-> [i \in 1 .. 8 |-> 0],
      instrumentId         |-> [i \in 1 .. 4 |-> 0],
      orderReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      cancelledVolume      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderCancelMessage ==
    { ZeroOrderCancelMessage }
        \cup { [ZeroOrderCancelMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderCancelMessage EXCEPT !.cancelledVolume = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Replace Short Form Message: 34 bytes                              *)
(***************************************************************************)

OrderReplaceShortFormMessage ==
    [ trackingNumber          : Sample(2),
      timestamp               : Sample(8),
      instrumentId            : Sample(4),
      originalReferenceNumber : Sample(8),
      newReferenceNumber      : Sample(8),
      priceShort              : Sample(2),
      volumeShort             : Sample(2) ]

EncodeOrderReplaceShortFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.originalReferenceNumber
        \o message.newReferenceNumber
        \o message.priceShort
        \o message.volumeShort

DecodeOrderReplaceShortFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET originalReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~originalReferenceNumber.ok THEN Fail ELSE
    LET newReferenceNumber == ReadBytes(originalReferenceNumber.rest, 8) IN IF ~newReferenceNumber.ok THEN Fail ELSE
    LET priceShort == ReadBytes(newReferenceNumber.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET volumeShort == ReadBytes(priceShort.rest, 2) IN IF ~volumeShort.ok THEN Fail ELSE
    Ok([ trackingNumber          |-> trackingNumber.value,
         timestamp               |-> timestamp.value,
         instrumentId            |-> instrumentId.value,
         originalReferenceNumber |-> originalReferenceNumber.value,
         newReferenceNumber      |-> newReferenceNumber.value,
         priceShort              |-> priceShort.value,
         volumeShort             |-> volumeShort.value ], volumeShort.rest)

ZeroOrderReplaceShortFormMessage ==
    [ trackingNumber          |-> [i \in 1 .. 2 |-> 0],
      timestamp               |-> [i \in 1 .. 8 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      newReferenceNumber      |-> [i \in 1 .. 8 |-> 0],
      priceShort              |-> [i \in 1 .. 2 |-> 0],
      volumeShort             |-> [i \in 1 .. 2 |-> 0] ]

(* Order Replace Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceShortFormMessage ==
    { ZeroOrderReplaceShortFormMessage }
        \cup { [ZeroOrderReplaceShortFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderReplaceShortFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceShortFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceShortFormMessage EXCEPT !.originalReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceShortFormMessage EXCEPT !.newReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceShortFormMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroOrderReplaceShortFormMessage EXCEPT !.volumeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Order Replace Long Form Message: 38 bytes                               *)
(***************************************************************************)

OrderReplaceLongFormMessage ==
    [ trackingNumber          : Sample(2),
      timestamp               : Sample(8),
      instrumentId            : Sample(4),
      originalReferenceNumber : Sample(8),
      newReferenceNumber      : Sample(8),
      priceLong               : Sample(4),
      volumeLong              : Sample(4) ]

EncodeOrderReplaceLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.originalReferenceNumber
        \o message.newReferenceNumber
        \o message.priceLong
        \o message.volumeLong

DecodeOrderReplaceLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET originalReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~originalReferenceNumber.ok THEN Fail ELSE
    LET newReferenceNumber == ReadBytes(originalReferenceNumber.rest, 8) IN IF ~newReferenceNumber.ok THEN Fail ELSE
    LET priceLong == ReadBytes(newReferenceNumber.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber          |-> trackingNumber.value,
         timestamp               |-> timestamp.value,
         instrumentId            |-> instrumentId.value,
         originalReferenceNumber |-> originalReferenceNumber.value,
         newReferenceNumber      |-> newReferenceNumber.value,
         priceLong               |-> priceLong.value,
         volumeLong              |-> volumeLong.value ], volumeLong.rest)

ZeroOrderReplaceLongFormMessage ==
    [ trackingNumber          |-> [i \in 1 .. 2 |-> 0],
      timestamp               |-> [i \in 1 .. 8 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      originalReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      newReferenceNumber      |-> [i \in 1 .. 8 |-> 0],
      priceLong               |-> [i \in 1 .. 4 |-> 0],
      volumeLong              |-> [i \in 1 .. 4 |-> 0] ]

(* Order Replace Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceLongFormMessage ==
    { ZeroOrderReplaceLongFormMessage }
        \cup { [ZeroOrderReplaceLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderReplaceLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceLongFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceLongFormMessage EXCEPT !.originalReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceLongFormMessage EXCEPT !.newReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceLongFormMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceLongFormMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Delete Message: 22 bytes                                          *)
(***************************************************************************)

OrderDeleteMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(8),
      instrumentId    : Sample(4),
      referenceNumber : Sample(8) ]

EncodeOrderDeleteMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.referenceNumber

DecodeOrderDeleteMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         instrumentId    |-> instrumentId.value,
         referenceNumber |-> referenceNumber.value ], referenceNumber.rest)

ZeroOrderDeleteMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 8 |-> 0],
      instrumentId    |-> [i \in 1 .. 4 |-> 0],
      referenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Order Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderDeleteMessage ==
    { ZeroOrderDeleteMessage }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Change Message: 31 bytes                                          *)
(***************************************************************************)

OrderChangeMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(8),
      instrumentId    : Sample(4),
      referenceNumber : Sample(8),
      changeReason    : Sample(1),
      priceLong       : Sample(4),
      volumeLong      : Sample(4) ]

EncodeOrderChangeMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.referenceNumber
        \o message.changeReason
        \o message.priceLong
        \o message.volumeLong

DecodeOrderChangeMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET referenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~referenceNumber.ok THEN Fail ELSE
    LET changeReason == ReadBytes(referenceNumber.rest, 1) IN IF ~changeReason.ok THEN Fail ELSE
    LET priceLong == ReadBytes(changeReason.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         instrumentId    |-> instrumentId.value,
         referenceNumber |-> referenceNumber.value,
         changeReason    |-> changeReason.value,
         priceLong       |-> priceLong.value,
         volumeLong      |-> volumeLong.value ], volumeLong.rest)

ZeroOrderChangeMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 8 |-> 0],
      instrumentId    |-> [i \in 1 .. 4 |-> 0],
      referenceNumber |-> [i \in 1 .. 8 |-> 0],
      changeReason    |-> [i \in 1 .. 1 |-> 0],
      priceLong       |-> [i \in 1 .. 4 |-> 0],
      volumeLong      |-> [i \in 1 .. 4 |-> 0] ]

(* Order Change Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderChangeMessage ==
    { ZeroOrderChangeMessage }
        \cup { [ZeroOrderChangeMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOrderChangeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderChangeMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroOrderChangeMessage EXCEPT !.referenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderChangeMessage EXCEPT !.changeReason = one] : one \in Sample(1) }
        \cup { [ZeroOrderChangeMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroOrderChangeMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Replace Short Form Message: 54 bytes                              *)
(***************************************************************************)

QuoteReplaceShortFormMessage ==
    [ trackingNumber             : Sample(2),
      timestamp                  : Sample(8),
      instrumentId               : Sample(4),
      originalBidReferenceNumber : Sample(8),
      bidReferenceNumber         : Sample(8),
      originalAskReferenceNumber : Sample(8),
      askReferenceNumber         : Sample(8),
      bidPriceShort              : Sample(2),
      bidSizeShort               : Sample(2),
      askPriceShort              : Sample(2),
      askSizeShort               : Sample(2) ]

EncodeQuoteReplaceShortFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.originalBidReferenceNumber
        \o message.bidReferenceNumber
        \o message.originalAskReferenceNumber
        \o message.askReferenceNumber
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.askPriceShort
        \o message.askSizeShort

DecodeQuoteReplaceShortFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET originalBidReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~originalBidReferenceNumber.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(originalBidReferenceNumber.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET originalAskReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~originalAskReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(originalAskReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(askReferenceNumber.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    Ok([ trackingNumber             |-> trackingNumber.value,
         timestamp                  |-> timestamp.value,
         instrumentId               |-> instrumentId.value,
         originalBidReferenceNumber |-> originalBidReferenceNumber.value,
         bidReferenceNumber         |-> bidReferenceNumber.value,
         originalAskReferenceNumber |-> originalAskReferenceNumber.value,
         askReferenceNumber         |-> askReferenceNumber.value,
         bidPriceShort              |-> bidPriceShort.value,
         bidSizeShort               |-> bidSizeShort.value,
         askPriceShort              |-> askPriceShort.value,
         askSizeShort               |-> askSizeShort.value ], askSizeShort.rest)

ZeroQuoteReplaceShortFormMessage ==
    [ trackingNumber             |-> [i \in 1 .. 2 |-> 0],
      timestamp                  |-> [i \in 1 .. 8 |-> 0],
      instrumentId               |-> [i \in 1 .. 4 |-> 0],
      originalBidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      bidReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      originalAskReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      bidPriceShort              |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort               |-> [i \in 1 .. 2 |-> 0],
      askPriceShort              |-> [i \in 1 .. 2 |-> 0],
      askSizeShort               |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Replace Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceShortFormMessage ==
    { ZeroQuoteReplaceShortFormMessage }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.originalBidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.originalAskReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceShortFormMessage EXCEPT !.askSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Quote Replace Long Form Message: 62 bytes                               *)
(***************************************************************************)

QuoteReplaceLongFormMessage ==
    [ trackingNumber             : Sample(2),
      timestamp                  : Sample(8),
      instrumentId               : Sample(4),
      originalBidReferenceNumber : Sample(8),
      bidReferenceNumber         : Sample(8),
      originalAskReferenceNumber : Sample(8),
      askReferenceNumber         : Sample(8),
      bidPriceLong               : Sample(4),
      bidSizeLong                : Sample(4),
      askPriceLong               : Sample(4),
      askSizeLong                : Sample(4) ]

EncodeQuoteReplaceLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.originalBidReferenceNumber
        \o message.bidReferenceNumber
        \o message.originalAskReferenceNumber
        \o message.askReferenceNumber
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.askPriceLong
        \o message.askSizeLong

DecodeQuoteReplaceLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET originalBidReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~originalBidReferenceNumber.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(originalBidReferenceNumber.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET originalAskReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~originalAskReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(originalAskReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(askReferenceNumber.rest, 4) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    Ok([ trackingNumber             |-> trackingNumber.value,
         timestamp                  |-> timestamp.value,
         instrumentId               |-> instrumentId.value,
         originalBidReferenceNumber |-> originalBidReferenceNumber.value,
         bidReferenceNumber         |-> bidReferenceNumber.value,
         originalAskReferenceNumber |-> originalAskReferenceNumber.value,
         askReferenceNumber         |-> askReferenceNumber.value,
         bidPriceLong               |-> bidPriceLong.value,
         bidSizeLong                |-> bidSizeLong.value,
         askPriceLong               |-> askPriceLong.value,
         askSizeLong                |-> askSizeLong.value ], askSizeLong.rest)

ZeroQuoteReplaceLongFormMessage ==
    [ trackingNumber             |-> [i \in 1 .. 2 |-> 0],
      timestamp                  |-> [i \in 1 .. 8 |-> 0],
      instrumentId               |-> [i \in 1 .. 4 |-> 0],
      originalBidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      bidReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      originalAskReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber         |-> [i \in 1 .. 8 |-> 0],
      bidPriceLong               |-> [i \in 1 .. 4 |-> 0],
      bidSizeLong                |-> [i \in 1 .. 4 |-> 0],
      askPriceLong               |-> [i \in 1 .. 4 |-> 0],
      askSizeLong                |-> [i \in 1 .. 4 |-> 0] ]

(* Quote Replace Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteReplaceLongFormMessage ==
    { ZeroQuoteReplaceLongFormMessage }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.originalBidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.originalAskReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.bidPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.askPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroQuoteReplaceLongFormMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Quote Delete Message: 30 bytes                                          *)
(***************************************************************************)

QuoteDeleteMessage ==
    [ trackingNumber     : Sample(2),
      timestamp          : Sample(8),
      instrumentId       : Sample(4),
      bidReferenceNumber : Sample(8),
      askReferenceNumber : Sample(8) ]

EncodeQuoteDeleteMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.bidReferenceNumber
        \o message.askReferenceNumber

DecodeQuoteDeleteMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET bidReferenceNumber == ReadBytes(instrumentId.rest, 8) IN IF ~bidReferenceNumber.ok THEN Fail ELSE
    LET askReferenceNumber == ReadBytes(bidReferenceNumber.rest, 8) IN IF ~askReferenceNumber.ok THEN Fail ELSE
    Ok([ trackingNumber     |-> trackingNumber.value,
         timestamp          |-> timestamp.value,
         instrumentId       |-> instrumentId.value,
         bidReferenceNumber |-> bidReferenceNumber.value,
         askReferenceNumber |-> askReferenceNumber.value ], askReferenceNumber.rest)

ZeroQuoteDeleteMessage ==
    [ trackingNumber     |-> [i \in 1 .. 2 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      instrumentId       |-> [i \in 1 .. 4 |-> 0],
      bidReferenceNumber |-> [i \in 1 .. 8 |-> 0],
      askReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Quote Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteDeleteMessage ==
    { ZeroQuoteDeleteMessage }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.bidReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroQuoteDeleteMessage EXCEPT !.askReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Message: 37 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(8),
      instrumentId   : Sample(4),
      crossNumber    : Sample(4),
      matchNumber    : Sample(4),
      strategyId     : Sample(4),
      crossType      : Sample(1),
      priceLong      : Sample(4),
      volumeLong     : Sample(4),
      printable      : Sample(1),
      tradeType      : Sample(1) ]

EncodeTradeMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.crossNumber
        \o message.matchNumber
        \o message.strategyId
        \o message.crossType
        \o message.priceLong
        \o message.volumeLong
        \o message.printable
        \o message.tradeType

DecodeTradeMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET crossNumber == ReadBytes(instrumentId.rest, 4) IN IF ~crossNumber.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(crossNumber.rest, 4) IN IF ~matchNumber.ok THEN Fail ELSE
    LET strategyId == ReadBytes(matchNumber.rest, 4) IN IF ~strategyId.ok THEN Fail ELSE
    LET crossType == ReadBytes(strategyId.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET priceLong == ReadBytes(crossType.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volumeLong == ReadBytes(priceLong.rest, 4) IN IF ~volumeLong.ok THEN Fail ELSE
    LET printable == ReadBytes(volumeLong.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET tradeType == ReadBytes(printable.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         instrumentId   |-> instrumentId.value,
         crossNumber    |-> crossNumber.value,
         matchNumber    |-> matchNumber.value,
         strategyId     |-> strategyId.value,
         crossType      |-> crossType.value,
         priceLong      |-> priceLong.value,
         volumeLong     |-> volumeLong.value,
         printable      |-> printable.value,
         tradeType      |-> tradeType.value ], tradeType.rest)

ZeroTradeMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 8 |-> 0],
      instrumentId   |-> [i \in 1 .. 4 |-> 0],
      crossNumber    |-> [i \in 1 .. 4 |-> 0],
      matchNumber    |-> [i \in 1 .. 4 |-> 0],
      strategyId     |-> [i \in 1 .. 4 |-> 0],
      crossType      |-> [i \in 1 .. 1 |-> 0],
      priceLong      |-> [i \in 1 .. 4 |-> 0],
      volumeLong     |-> [i \in 1 .. 4 |-> 0],
      printable      |-> [i \in 1 .. 1 |-> 0],
      tradeType      |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.crossNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.strategyId = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.volumeLong = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeType = one] : one \in Sample(1) }

(***************************************************************************)
(* Net Order Imbalance Message: 49 bytes                                   *)
(***************************************************************************)

NetOrderImbalanceMessage ==
    [ trackingNumber        : Sample(2),
      timestamp             : Sample(8),
      instrumentId          : Sample(4),
      auctionId             : Sample(4),
      auctionType           : Sample(1),
      pairedQuantity        : Sample(4),
      imbalanceDirection    : Sample(1),
      imbalancePrice        : Sample(4),
      imbalanceVolume       : Sample(4),
      customerFirmIndicator : Sample(1),
      bestBidPrice          : Sample(4),
      bestBidQuantity       : Sample(4),
      bestAskPrice          : Sample(4),
      bestAskQuantity       : Sample(4) ]

EncodeNetOrderImbalanceMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.auctionId
        \o message.auctionType
        \o message.pairedQuantity
        \o message.imbalanceDirection
        \o message.imbalancePrice
        \o message.imbalanceVolume
        \o message.customerFirmIndicator
        \o message.bestBidPrice
        \o message.bestBidQuantity
        \o message.bestAskPrice
        \o message.bestAskQuantity

DecodeNetOrderImbalanceMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET auctionId == ReadBytes(instrumentId.rest, 4) IN IF ~auctionId.ok THEN Fail ELSE
    LET auctionType == ReadBytes(auctionId.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET pairedQuantity == ReadBytes(auctionType.rest, 4) IN IF ~pairedQuantity.ok THEN Fail ELSE
    LET imbalanceDirection == ReadBytes(pairedQuantity.rest, 1) IN IF ~imbalanceDirection.ok THEN Fail ELSE
    LET imbalancePrice == ReadBytes(imbalanceDirection.rest, 4) IN IF ~imbalancePrice.ok THEN Fail ELSE
    LET imbalanceVolume == ReadBytes(imbalancePrice.rest, 4) IN IF ~imbalanceVolume.ok THEN Fail ELSE
    LET customerFirmIndicator == ReadBytes(imbalanceVolume.rest, 1) IN IF ~customerFirmIndicator.ok THEN Fail ELSE
    LET bestBidPrice == ReadBytes(customerFirmIndicator.rest, 4) IN IF ~bestBidPrice.ok THEN Fail ELSE
    LET bestBidQuantity == ReadBytes(bestBidPrice.rest, 4) IN IF ~bestBidQuantity.ok THEN Fail ELSE
    LET bestAskPrice == ReadBytes(bestBidQuantity.rest, 4) IN IF ~bestAskPrice.ok THEN Fail ELSE
    LET bestAskQuantity == ReadBytes(bestAskPrice.rest, 4) IN IF ~bestAskQuantity.ok THEN Fail ELSE
    Ok([ trackingNumber        |-> trackingNumber.value,
         timestamp             |-> timestamp.value,
         instrumentId          |-> instrumentId.value,
         auctionId             |-> auctionId.value,
         auctionType           |-> auctionType.value,
         pairedQuantity        |-> pairedQuantity.value,
         imbalanceDirection    |-> imbalanceDirection.value,
         imbalancePrice        |-> imbalancePrice.value,
         imbalanceVolume       |-> imbalanceVolume.value,
         customerFirmIndicator |-> customerFirmIndicator.value,
         bestBidPrice          |-> bestBidPrice.value,
         bestBidQuantity       |-> bestBidQuantity.value,
         bestAskPrice          |-> bestAskPrice.value,
         bestAskQuantity       |-> bestAskQuantity.value ], bestAskQuantity.rest)

ZeroNetOrderImbalanceMessage ==
    [ trackingNumber        |-> [i \in 1 .. 2 |-> 0],
      timestamp             |-> [i \in 1 .. 8 |-> 0],
      instrumentId          |-> [i \in 1 .. 4 |-> 0],
      auctionId             |-> [i \in 1 .. 4 |-> 0],
      auctionType           |-> [i \in 1 .. 1 |-> 0],
      pairedQuantity        |-> [i \in 1 .. 4 |-> 0],
      imbalanceDirection    |-> [i \in 1 .. 1 |-> 0],
      imbalancePrice        |-> [i \in 1 .. 4 |-> 0],
      imbalanceVolume       |-> [i \in 1 .. 4 |-> 0],
      customerFirmIndicator |-> [i \in 1 .. 1 |-> 0],
      bestBidPrice          |-> [i \in 1 .. 4 |-> 0],
      bestBidQuantity       |-> [i \in 1 .. 4 |-> 0],
      bestAskPrice          |-> [i \in 1 .. 4 |-> 0],
      bestAskQuantity       |-> [i \in 1 .. 4 |-> 0] ]

(* Net Order Imbalance Message at zero, then each field in turn at the values it is checked at *)
CheckedNetOrderImbalanceMessage ==
    { ZeroNetOrderImbalanceMessage }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.auctionId = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.pairedQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.imbalanceDirection = one] : one \in Sample(1) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.imbalancePrice = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.imbalanceVolume = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.customerFirmIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.bestBidPrice = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.bestBidQuantity = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.bestAskPrice = one] : one \in Sample(4) }
        \cup { [ZeroNetOrderImbalanceMessage EXCEPT !.bestAskQuantity = one] : one \in Sample(4) }

(***************************************************************************)
(* Udp Payload, selected by Message Type                                   *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
DerivativeDirectoryMessageCode == 82  \* "R"
TradingActionMessageCode == 72  \* "H"
AddOrderShortFormMessageCode == 97  \* "a"
AddOrderLongFormMessageCode == 65  \* "A"
AddQuoteShortFormMessageCode == 106  \* "j"
AddQuoteLongFormMessageCode == 74  \* "J"
OrderExecutedMessageCode == 69  \* "E"
OrderExecutedWithPriceMessageCode == 67  \* "C"
OrderCancelMessageCode == 88  \* "X"
OrderReplaceShortFormMessageCode == 117  \* "u"
OrderReplaceLongFormMessageCode == 85  \* "U"
OrderDeleteMessageCode == 68  \* "D"
OrderChangeMessageCode == 71  \* "G"
QuoteReplaceShortFormMessageCode == 107  \* "k"
QuoteReplaceLongFormMessageCode == 75  \* "K"
QuoteDeleteMessageCode == 89  \* "Y"
TradeMessageCode == 81  \* "Q"
NetOrderImbalanceMessageCode == 73  \* "I"

UdpPayload ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {DerivativeDirectoryMessageCode}, body : DerivativeDirectoryMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {AddOrderShortFormMessageCode}, body : AddOrderShortFormMessage ]
        \cup [ tag : {AddOrderLongFormMessageCode}, body : AddOrderLongFormMessage ]
        \cup [ tag : {AddQuoteShortFormMessageCode}, body : AddQuoteShortFormMessage ]
        \cup [ tag : {AddQuoteLongFormMessageCode}, body : AddQuoteLongFormMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]
        \cup [ tag : {OrderExecutedWithPriceMessageCode}, body : OrderExecutedWithPriceMessage ]
        \cup [ tag : {OrderCancelMessageCode}, body : OrderCancelMessage ]
        \cup [ tag : {OrderReplaceShortFormMessageCode}, body : OrderReplaceShortFormMessage ]
        \cup [ tag : {OrderReplaceLongFormMessageCode}, body : OrderReplaceLongFormMessage ]
        \cup [ tag : {OrderDeleteMessageCode}, body : OrderDeleteMessage ]
        \cup [ tag : {OrderChangeMessageCode}, body : OrderChangeMessage ]
        \cup [ tag : {QuoteReplaceShortFormMessageCode}, body : QuoteReplaceShortFormMessage ]
        \cup [ tag : {QuoteReplaceLongFormMessageCode}, body : QuoteReplaceLongFormMessage ]
        \cup [ tag : {QuoteDeleteMessageCode}, body : QuoteDeleteMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {NetOrderImbalanceMessageCode}, body : NetOrderImbalanceMessage ]

EncodeUdpPayload(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = DerivativeDirectoryMessageCode -> EncodeDerivativeDirectoryMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = AddOrderShortFormMessageCode -> EncodeAddOrderShortFormMessage(message.body)
      [] message.tag = AddOrderLongFormMessageCode -> EncodeAddOrderLongFormMessage(message.body)
      [] message.tag = AddQuoteShortFormMessageCode -> EncodeAddQuoteShortFormMessage(message.body)
      [] message.tag = AddQuoteLongFormMessageCode -> EncodeAddQuoteLongFormMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)
      [] message.tag = OrderExecutedWithPriceMessageCode -> EncodeOrderExecutedWithPriceMessage(message.body)
      [] message.tag = OrderCancelMessageCode -> EncodeOrderCancelMessage(message.body)
      [] message.tag = OrderReplaceShortFormMessageCode -> EncodeOrderReplaceShortFormMessage(message.body)
      [] message.tag = OrderReplaceLongFormMessageCode -> EncodeOrderReplaceLongFormMessage(message.body)
      [] message.tag = OrderDeleteMessageCode -> EncodeOrderDeleteMessage(message.body)
      [] message.tag = OrderChangeMessageCode -> EncodeOrderChangeMessage(message.body)
      [] message.tag = QuoteReplaceShortFormMessageCode -> EncodeQuoteReplaceShortFormMessage(message.body)
      [] message.tag = QuoteReplaceLongFormMessageCode -> EncodeQuoteReplaceLongFormMessage(message.body)
      [] message.tag = QuoteDeleteMessageCode -> EncodeQuoteDeleteMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = NetOrderImbalanceMessageCode -> EncodeNetOrderImbalanceMessage(message.body)

DecodeUdpPayload(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = DerivativeDirectoryMessageCode -> DecodeDerivativeDirectoryMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = AddOrderShortFormMessageCode -> DecodeAddOrderShortFormMessage(bytes)
              [] tag = AddOrderLongFormMessageCode -> DecodeAddOrderLongFormMessage(bytes)
              [] tag = AddQuoteShortFormMessageCode -> DecodeAddQuoteShortFormMessage(bytes)
              [] tag = AddQuoteLongFormMessageCode -> DecodeAddQuoteLongFormMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] tag = OrderExecutedWithPriceMessageCode -> DecodeOrderExecutedWithPriceMessage(bytes)
              [] tag = OrderCancelMessageCode -> DecodeOrderCancelMessage(bytes)
              [] tag = OrderReplaceShortFormMessageCode -> DecodeOrderReplaceShortFormMessage(bytes)
              [] tag = OrderReplaceLongFormMessageCode -> DecodeOrderReplaceLongFormMessage(bytes)
              [] tag = OrderDeleteMessageCode -> DecodeOrderDeleteMessage(bytes)
              [] tag = OrderChangeMessageCode -> DecodeOrderChangeMessage(bytes)
              [] tag = QuoteReplaceShortFormMessageCode -> DecodeQuoteReplaceShortFormMessage(bytes)
              [] tag = QuoteReplaceLongFormMessageCode -> DecodeQuoteReplaceLongFormMessage(bytes)
              [] tag = QuoteDeleteMessageCode -> DecodeQuoteDeleteMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = NetOrderImbalanceMessageCode -> DecodeNetOrderImbalanceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroUdpPayload == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Udp Payload in turn, at the values the message it names is checked at *)
CheckedUdpPayload ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> DerivativeDirectoryMessageCode, body |-> one] : one \in CheckedDerivativeDirectoryMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> AddOrderShortFormMessageCode, body |-> one] : one \in CheckedAddOrderShortFormMessage }
        \cup { [tag |-> AddOrderLongFormMessageCode, body |-> one] : one \in CheckedAddOrderLongFormMessage }
        \cup { [tag |-> AddQuoteShortFormMessageCode, body |-> one] : one \in CheckedAddQuoteShortFormMessage }
        \cup { [tag |-> AddQuoteLongFormMessageCode, body |-> one] : one \in CheckedAddQuoteLongFormMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }
        \cup { [tag |-> OrderExecutedWithPriceMessageCode, body |-> one] : one \in CheckedOrderExecutedWithPriceMessage }
        \cup { [tag |-> OrderCancelMessageCode, body |-> one] : one \in CheckedOrderCancelMessage }
        \cup { [tag |-> OrderReplaceShortFormMessageCode, body |-> one] : one \in CheckedOrderReplaceShortFormMessage }
        \cup { [tag |-> OrderReplaceLongFormMessageCode, body |-> one] : one \in CheckedOrderReplaceLongFormMessage }
        \cup { [tag |-> OrderDeleteMessageCode, body |-> one] : one \in CheckedOrderDeleteMessage }
        \cup { [tag |-> OrderChangeMessageCode, body |-> one] : one \in CheckedOrderChangeMessage }
        \cup { [tag |-> QuoteReplaceShortFormMessageCode, body |-> one] : one \in CheckedQuoteReplaceShortFormMessage }
        \cup { [tag |-> QuoteReplaceLongFormMessageCode, body |-> one] : one \in CheckedQuoteReplaceLongFormMessage }
        \cup { [tag |-> QuoteDeleteMessageCode, body |-> one] : one \in CheckedQuoteDeleteMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> NetOrderImbalanceMessageCode, body |-> one] : one \in CheckedNetOrderImbalanceMessage }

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
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> DerivativeDirectoryMessageCode, body |-> ZeroDerivativeDirectoryMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> TradingActionMessageCode, body |-> ZeroTradingActionMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddOrderShortFormMessageCode, body |-> ZeroAddOrderShortFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddOrderLongFormMessageCode, body |-> ZeroAddOrderLongFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddQuoteShortFormMessageCode, body |-> ZeroAddQuoteShortFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> AddQuoteLongFormMessageCode, body |-> ZeroAddQuoteLongFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderExecutedMessageCode, body |-> ZeroOrderExecutedMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderExecutedWithPriceMessageCode, body |-> ZeroOrderExecutedWithPriceMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderCancelMessageCode, body |-> ZeroOrderCancelMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderReplaceShortFormMessageCode, body |-> ZeroOrderReplaceShortFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderReplaceLongFormMessageCode, body |-> ZeroOrderReplaceLongFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderDeleteMessageCode, body |-> ZeroOrderDeleteMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> OrderChangeMessageCode, body |-> ZeroOrderChangeMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> QuoteReplaceShortFormMessageCode, body |-> ZeroQuoteReplaceShortFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> QuoteReplaceLongFormMessageCode, body |-> ZeroQuoteReplaceLongFormMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> QuoteDeleteMessageCode, body |-> ZeroQuoteDeleteMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.udpPayload = [tag |-> NetOrderImbalanceMessageCode, body |-> ZeroNetOrderImbalanceMessage]] }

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

(* Every Derivative Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativeDirectoryMessage ==
    \A message \in CheckedDerivativeDirectoryMessage :
        LET read == DecodeDerivativeDirectoryMessage(EncodeDerivativeDirectoryMessage(message))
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

(* Every Add Order Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderShortFormMessage ==
    \A message \in CheckedAddOrderShortFormMessage :
        LET read == DecodeAddOrderShortFormMessage(EncodeAddOrderShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Order Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddOrderLongFormMessage ==
    \A message \in CheckedAddOrderLongFormMessage :
        LET read == DecodeAddOrderLongFormMessage(EncodeAddOrderLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteShortFormMessage ==
    \A message \in CheckedAddQuoteShortFormMessage :
        LET read == DecodeAddQuoteShortFormMessage(EncodeAddQuoteShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Add Quote Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAddQuoteLongFormMessage ==
    \A message \in CheckedAddQuoteLongFormMessage :
        LET read == DecodeAddQuoteLongFormMessage(EncodeAddQuoteLongFormMessage(message))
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

(* Every Order Executed With Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutedWithPriceMessage ==
    \A message \in CheckedOrderExecutedWithPriceMessage :
        LET read == DecodeOrderExecutedWithPriceMessage(EncodeOrderExecutedWithPriceMessage(message))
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

(* Every Order Replace Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceShortFormMessage ==
    \A message \in CheckedOrderReplaceShortFormMessage :
        LET read == DecodeOrderReplaceShortFormMessage(EncodeOrderReplaceShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Replace Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceLongFormMessage ==
    \A message \in CheckedOrderReplaceLongFormMessage :
        LET read == DecodeOrderReplaceLongFormMessage(EncodeOrderReplaceLongFormMessage(message))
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

(* Every Order Change Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderChangeMessage ==
    \A message \in CheckedOrderChangeMessage :
        LET read == DecodeOrderChangeMessage(EncodeOrderChangeMessage(message))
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

(* Every Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMessage ==
    \A message \in CheckedTradeMessage :
        LET read == DecodeTradeMessage(EncodeTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Net Order Imbalance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNetOrderImbalanceMessage ==
    \A message \in CheckedNetOrderImbalanceMessage :
        LET read == DecodeNetOrderImbalanceMessage(EncodeNetOrderImbalanceMessage(message))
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

(* Derivative Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativeDirectoryMessage ==
    << [ value |-> [ trackingNumber      |-> Placed(1, 2),
                     timestamp           |-> Placed(3, 8),
                     instrumentId        |-> Placed(11, 4),
                     securitySymbol      |-> Placed(15, 6),
                     expirationYear      |-> Placed(21, 1),
                     expirationMonth     |-> Placed(22, 1),
                     expirationDate      |-> Placed(23, 1),
                     explicitStrikePrice |-> Placed(24, 4),
                     optionType          |-> Placed(28, 1),
                     underlyingSymbol    |-> Placed(29, 13),
                     closingType         |-> Placed(42, 1),
                     tradable            |-> Placed(43, 1),
                     mpv                 |-> Placed(44, 1),
                     isin                |-> Placed(45, 12),
                     tickSizeTableId     |-> Placed(57, 2),
                     priceNotation       |-> Placed(59, 1),
                     volumeNotation      |-> Placed(60, 1),
                     financialProduct    |-> Placed(61, 2),
                     marketSegmentId     |-> Placed(63, 1),
                     tradingCurrency     |-> Placed(64, 3),
                     mic                 |-> Placed(67, 4),
                     instrumentLongName  |-> Placed(71, 16) ],
         sent  |-> Placed(1, 86) ] >>

(* Derivative Directory Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativeDirectoryMessage ==
    \A at \in DOMAIN LaidDerivativeDirectoryMessage :
        LET laid == LaidDerivativeDirectoryMessage[at]
            read == DecodeDerivativeDirectoryMessage(laid.sent)
        IN  /\ EncodeDerivativeDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingActionMessage ==
    << [ value |-> [ trackingNumber      |-> Placed(1, 2),
                     timestamp           |-> Placed(3, 8),
                     instrumentId        |-> Placed(11, 4),
                     currentTradingState |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutTradingActionMessage ==
    \A at \in DOMAIN LaidTradingActionMessage :
        LET laid == LaidTradingActionMessage[at]
            read == DecodeTradingActionMessage(laid.sent)
        IN  /\ EncodeTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderShortFormMessage ==
    << [ value |-> [ trackingNumber       |-> Placed(1, 2),
                     timestamp            |-> Placed(3, 8),
                     instrumentId         |-> Placed(11, 4),
                     orderReferenceNumber |-> Placed(15, 8),
                     marketSide           |-> Placed(23, 1),
                     orderCapacity        |-> Placed(24, 1),
                     priceShort           |-> Placed(25, 2),
                     volumeShort          |-> Placed(27, 2),
                     rank                 |-> Placed(29, 2) ],
         sent  |-> Placed(1, 30) ] >>

(* Add Order Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderShortFormMessage ==
    \A at \in DOMAIN LaidAddOrderShortFormMessage :
        LET laid == LaidAddOrderShortFormMessage[at]
            read == DecodeAddOrderShortFormMessage(laid.sent)
        IN  /\ EncodeAddOrderShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderLongFormMessage ==
    << [ value |-> [ trackingNumber       |-> Placed(1, 2),
                     timestamp            |-> Placed(3, 8),
                     instrumentId         |-> Placed(11, 4),
                     orderReferenceNumber |-> Placed(15, 8),
                     marketSide           |-> Placed(23, 1),
                     orderCapacity        |-> Placed(24, 1),
                     priceLong            |-> Placed(25, 4),
                     volumeLong           |-> Placed(29, 4),
                     rank                 |-> Placed(33, 2) ],
         sent  |-> Placed(1, 34) ] >>

(* Add Order Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderLongFormMessage ==
    \A at \in DOMAIN LaidAddOrderLongFormMessage :
        LET laid == LaidAddOrderLongFormMessage[at]
            read == DecodeAddOrderLongFormMessage(laid.sent)
        IN  /\ EncodeAddOrderLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteShortFormMessage ==
    << [ value |-> [ trackingNumber     |-> Placed(1, 2),
                     timestamp          |-> Placed(3, 8),
                     instrumentId       |-> Placed(11, 4),
                     bidReferenceNumber |-> Placed(15, 8),
                     askReferenceNumber |-> Placed(23, 8),
                     bidPriceShort      |-> Placed(31, 2),
                     bidSizeShort       |-> Placed(33, 2),
                     askPriceShort      |-> Placed(35, 2),
                     askSizeShort       |-> Placed(37, 2) ],
         sent  |-> Placed(1, 38) ] >>

(* Add Quote Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteShortFormMessage ==
    \A at \in DOMAIN LaidAddQuoteShortFormMessage :
        LET laid == LaidAddQuoteShortFormMessage[at]
            read == DecodeAddQuoteShortFormMessage(laid.sent)
        IN  /\ EncodeAddQuoteShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Quote Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddQuoteLongFormMessage ==
    << [ value |-> [ trackingNumber     |-> Placed(1, 2),
                     timestamp          |-> Placed(3, 8),
                     instrumentId       |-> Placed(11, 4),
                     bidReferenceNumber |-> Placed(15, 8),
                     askReferenceNumber |-> Placed(23, 8),
                     bidPriceLong       |-> Placed(31, 4),
                     bidSizeLong        |-> Placed(35, 4),
                     askPriceLong       |-> Placed(39, 4),
                     askSizeLong        |-> Placed(43, 4) ],
         sent  |-> Placed(1, 46) ] >>

(* Add Quote Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutAddQuoteLongFormMessage ==
    \A at \in DOMAIN LaidAddQuoteLongFormMessage :
        LET laid == LaidAddQuoteLongFormMessage[at]
            read == DecodeAddQuoteLongFormMessage(laid.sent)
        IN  /\ EncodeAddQuoteLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedMessage ==
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 8),
                     instrumentId    |-> Placed(11, 4),
                     strategyId      |-> Placed(15, 4),
                     referenceNumber |-> Placed(19, 8),
                     executedVolume  |-> Placed(27, 4),
                     crossNumber     |-> Placed(31, 4),
                     matchNumber     |-> Placed(35, 4) ],
         sent  |-> Placed(1, 38) ] >>

(* Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedMessage ==
    \A at \in DOMAIN LaidOrderExecutedMessage :
        LET laid == LaidOrderExecutedMessage[at]
            read == DecodeOrderExecutedMessage(laid.sent)
        IN  /\ EncodeOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed With Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedWithPriceMessage ==
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 8),
                     instrumentId    |-> Placed(11, 4),
                     strategyId      |-> Placed(15, 4),
                     referenceNumber |-> Placed(19, 8),
                     crossNumber     |-> Placed(27, 4),
                     matchNumber     |-> Placed(31, 4),
                     printable       |-> Placed(35, 1),
                     priceLong       |-> Placed(36, 4),
                     volumeLong      |-> Placed(40, 4) ],
         sent  |-> Placed(1, 43) ] >>

(* Order Executed With Price Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedWithPriceMessage ==
    \A at \in DOMAIN LaidOrderExecutedWithPriceMessage :
        LET laid == LaidOrderExecutedWithPriceMessage[at]
            read == DecodeOrderExecutedWithPriceMessage(laid.sent)
        IN  /\ EncodeOrderExecutedWithPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderCancelMessage ==
    << [ value |-> [ trackingNumber       |-> Placed(1, 2),
                     timestamp            |-> Placed(3, 8),
                     instrumentId         |-> Placed(11, 4),
                     orderReferenceNumber |-> Placed(15, 8),
                     cancelledVolume      |-> Placed(23, 4) ],
         sent  |-> Placed(1, 26) ] >>

(* Order Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutOrderCancelMessage ==
    \A at \in DOMAIN LaidOrderCancelMessage :
        LET laid == LaidOrderCancelMessage[at]
            read == DecodeOrderCancelMessage(laid.sent)
        IN  /\ EncodeOrderCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceShortFormMessage ==
    << [ value |-> [ trackingNumber          |-> Placed(1, 2),
                     timestamp               |-> Placed(3, 8),
                     instrumentId            |-> Placed(11, 4),
                     originalReferenceNumber |-> Placed(15, 8),
                     newReferenceNumber      |-> Placed(23, 8),
                     priceShort              |-> Placed(31, 2),
                     volumeShort             |-> Placed(33, 2) ],
         sent  |-> Placed(1, 34) ] >>

(* Order Replace Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceShortFormMessage ==
    \A at \in DOMAIN LaidOrderReplaceShortFormMessage :
        LET laid == LaidOrderReplaceShortFormMessage[at]
            read == DecodeOrderReplaceShortFormMessage(laid.sent)
        IN  /\ EncodeOrderReplaceShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceLongFormMessage ==
    << [ value |-> [ trackingNumber          |-> Placed(1, 2),
                     timestamp               |-> Placed(3, 8),
                     instrumentId            |-> Placed(11, 4),
                     originalReferenceNumber |-> Placed(15, 8),
                     newReferenceNumber      |-> Placed(23, 8),
                     priceLong               |-> Placed(31, 4),
                     volumeLong              |-> Placed(35, 4) ],
         sent  |-> Placed(1, 38) ] >>

(* Order Replace Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceLongFormMessage ==
    \A at \in DOMAIN LaidOrderReplaceLongFormMessage :
        LET laid == LaidOrderReplaceLongFormMessage[at]
            read == DecodeOrderReplaceLongFormMessage(laid.sent)
        IN  /\ EncodeOrderReplaceLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderDeleteMessage ==
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 8),
                     instrumentId    |-> Placed(11, 4),
                     referenceNumber |-> Placed(15, 8) ],
         sent  |-> Placed(1, 22) ] >>

(* Order Delete Message writes every byte where the model places it, and reads it from there *)
LayoutOrderDeleteMessage ==
    \A at \in DOMAIN LaidOrderDeleteMessage :
        LET laid == LaidOrderDeleteMessage[at]
            read == DecodeOrderDeleteMessage(laid.sent)
        IN  /\ EncodeOrderDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Change Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderChangeMessage ==
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 8),
                     instrumentId    |-> Placed(11, 4),
                     referenceNumber |-> Placed(15, 8),
                     changeReason    |-> Placed(23, 1),
                     priceLong       |-> Placed(24, 4),
                     volumeLong      |-> Placed(28, 4) ],
         sent  |-> Placed(1, 31) ] >>

(* Order Change Message writes every byte where the model places it, and reads it from there *)
LayoutOrderChangeMessage ==
    \A at \in DOMAIN LaidOrderChangeMessage :
        LET laid == LaidOrderChangeMessage[at]
            read == DecodeOrderChangeMessage(laid.sent)
        IN  /\ EncodeOrderChangeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Replace Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteReplaceShortFormMessage ==
    << [ value |-> [ trackingNumber             |-> Placed(1, 2),
                     timestamp                  |-> Placed(3, 8),
                     instrumentId               |-> Placed(11, 4),
                     originalBidReferenceNumber |-> Placed(15, 8),
                     bidReferenceNumber         |-> Placed(23, 8),
                     originalAskReferenceNumber |-> Placed(31, 8),
                     askReferenceNumber         |-> Placed(39, 8),
                     bidPriceShort              |-> Placed(47, 2),
                     bidSizeShort               |-> Placed(49, 2),
                     askPriceShort              |-> Placed(51, 2),
                     askSizeShort               |-> Placed(53, 2) ],
         sent  |-> Placed(1, 54) ] >>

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
    << [ value |-> [ trackingNumber             |-> Placed(1, 2),
                     timestamp                  |-> Placed(3, 8),
                     instrumentId               |-> Placed(11, 4),
                     originalBidReferenceNumber |-> Placed(15, 8),
                     bidReferenceNumber         |-> Placed(23, 8),
                     originalAskReferenceNumber |-> Placed(31, 8),
                     askReferenceNumber         |-> Placed(39, 8),
                     bidPriceLong               |-> Placed(47, 4),
                     bidSizeLong                |-> Placed(51, 4),
                     askPriceLong               |-> Placed(55, 4),
                     askSizeLong                |-> Placed(59, 4) ],
         sent  |-> Placed(1, 62) ] >>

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
    << [ value |-> [ trackingNumber     |-> Placed(1, 2),
                     timestamp          |-> Placed(3, 8),
                     instrumentId       |-> Placed(11, 4),
                     bidReferenceNumber |-> Placed(15, 8),
                     askReferenceNumber |-> Placed(23, 8) ],
         sent  |-> Placed(1, 30) ] >>

(* Quote Delete Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteDeleteMessage ==
    \A at \in DOMAIN LaidQuoteDeleteMessage :
        LET laid == LaidQuoteDeleteMessage[at]
            read == DecodeQuoteDeleteMessage(laid.sent)
        IN  /\ EncodeQuoteDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 8),
                     instrumentId   |-> Placed(11, 4),
                     crossNumber    |-> Placed(15, 4),
                     matchNumber    |-> Placed(19, 4),
                     strategyId     |-> Placed(23, 4),
                     crossType      |-> Placed(27, 1),
                     priceLong      |-> Placed(28, 4),
                     volumeLong     |-> Placed(32, 4),
                     printable      |-> Placed(36, 1),
                     tradeType      |-> Placed(37, 1) ],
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

(* Net Order Imbalance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNetOrderImbalanceMessage ==
    << [ value |-> [ trackingNumber        |-> Placed(1, 2),
                     timestamp             |-> Placed(3, 8),
                     instrumentId          |-> Placed(11, 4),
                     auctionId             |-> Placed(15, 4),
                     auctionType           |-> Placed(19, 1),
                     pairedQuantity        |-> Placed(20, 4),
                     imbalanceDirection    |-> Placed(24, 1),
                     imbalancePrice        |-> Placed(25, 4),
                     imbalanceVolume       |-> Placed(29, 4),
                     customerFirmIndicator |-> Placed(33, 1),
                     bestBidPrice          |-> Placed(34, 4),
                     bestBidQuantity       |-> Placed(38, 4),
                     bestAskPrice          |-> Placed(42, 4),
                     bestAskQuantity       |-> Placed(46, 4) ],
         sent  |-> Placed(1, 49) ] >>

(* Net Order Imbalance Message writes every byte where the model places it, and reads it from there *)
LayoutNetOrderImbalanceMessage ==
    \A at \in DOMAIN LaidNetOrderImbalanceMessage :
        LET laid == LaidNetOrderImbalanceMessage[at]
            read == DecodeNetOrderImbalanceMessage(laid.sent)
        IN  /\ EncodeNetOrderImbalanceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ udpPayload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 12, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> DerivativeDirectoryMessageCode, body |-> LaidDerivativeDirectoryMessage[1].value] ],
         sent  |-> <<0, 87, 82>> \o LaidDerivativeDirectoryMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<0, 16, 72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddOrderShortFormMessageCode, body |-> LaidAddOrderShortFormMessage[1].value] ],
         sent  |-> <<0, 31, 97>> \o LaidAddOrderShortFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddOrderLongFormMessageCode, body |-> LaidAddOrderLongFormMessage[1].value] ],
         sent  |-> <<0, 35, 65>> \o LaidAddOrderLongFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddQuoteShortFormMessageCode, body |-> LaidAddQuoteShortFormMessage[1].value] ],
         sent  |-> <<0, 39, 106>> \o LaidAddQuoteShortFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> AddQuoteLongFormMessageCode, body |-> LaidAddQuoteLongFormMessage[1].value] ],
         sent  |-> <<0, 47, 74>> \o LaidAddQuoteLongFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value] ],
         sent  |-> <<0, 39, 69>> \o LaidOrderExecutedMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderExecutedWithPriceMessageCode, body |-> LaidOrderExecutedWithPriceMessage[1].value] ],
         sent  |-> <<0, 44, 67>> \o LaidOrderExecutedWithPriceMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderCancelMessageCode, body |-> LaidOrderCancelMessage[1].value] ],
         sent  |-> <<0, 27, 88>> \o LaidOrderCancelMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderReplaceShortFormMessageCode, body |-> LaidOrderReplaceShortFormMessage[1].value] ],
         sent  |-> <<0, 35, 117>> \o LaidOrderReplaceShortFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderReplaceLongFormMessageCode, body |-> LaidOrderReplaceLongFormMessage[1].value] ],
         sent  |-> <<0, 39, 85>> \o LaidOrderReplaceLongFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderDeleteMessageCode, body |-> LaidOrderDeleteMessage[1].value] ],
         sent  |-> <<0, 23, 68>> \o LaidOrderDeleteMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> OrderChangeMessageCode, body |-> LaidOrderChangeMessage[1].value] ],
         sent  |-> <<0, 32, 71>> \o LaidOrderChangeMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> QuoteReplaceShortFormMessageCode, body |-> LaidQuoteReplaceShortFormMessage[1].value] ],
         sent  |-> <<0, 55, 107>> \o LaidQuoteReplaceShortFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> QuoteReplaceLongFormMessageCode, body |-> LaidQuoteReplaceLongFormMessage[1].value] ],
         sent  |-> <<0, 63, 75>> \o LaidQuoteReplaceLongFormMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> QuoteDeleteMessageCode, body |-> LaidQuoteDeleteMessage[1].value] ],
         sent  |-> <<0, 31, 89>> \o LaidQuoteDeleteMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<0, 38, 81>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ udpPayload |-> [tag |-> NetOrderImbalanceMessageCode, body |-> LaidNetOrderImbalanceMessage[1].value] ],
         sent  |-> <<0, 50, 73>> \o LaidNetOrderImbalanceMessage[1].sent ] >>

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

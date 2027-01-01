---------------- MODULE NtxOptions_TopOfMarket_v2_2_Server -----------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Top Of Market v2.2                                             *)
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
(* Best Bid And Ask Update Short Form Message: 35 bytes                    *)
(***************************************************************************)

BestBidAndAskUpdateShortFormMessage ==
    [ trackingNumber          : Sample(2),
      timestamp               : Sample(8),
      instrumentId            : Sample(4),
      quoteCondition          : Sample(1),
      bidMarketOrderSizeShort : Sample(2),
      bidPriceShort           : Sample(2),
      bidSizeShort            : Sample(2),
      bidCustSizeShort        : Sample(2),
      bidProcustSizeShort     : Sample(2),
      askMarketOrderSizeShort : Sample(2),
      askPriceShort           : Sample(2),
      askSizeShort            : Sample(2),
      askCustSizeShort        : Sample(2),
      askProcustSizeShort     : Sample(2) ]

EncodeBestBidAndAskUpdateShortFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.quoteCondition
        \o message.bidMarketOrderSizeShort
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.bidCustSizeShort
        \o message.bidProcustSizeShort
        \o message.askMarketOrderSizeShort
        \o message.askPriceShort
        \o message.askSizeShort
        \o message.askCustSizeShort
        \o message.askProcustSizeShort

DecodeBestBidAndAskUpdateShortFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(instrumentId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET bidMarketOrderSizeShort == ReadBytes(quoteCondition.rest, 2) IN IF ~bidMarketOrderSizeShort.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(bidMarketOrderSizeShort.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET bidCustSizeShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~bidCustSizeShort.ok THEN Fail ELSE
    LET bidProcustSizeShort == ReadBytes(bidCustSizeShort.rest, 2) IN IF ~bidProcustSizeShort.ok THEN Fail ELSE
    LET askMarketOrderSizeShort == ReadBytes(bidProcustSizeShort.rest, 2) IN IF ~askMarketOrderSizeShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(askMarketOrderSizeShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    LET askCustSizeShort == ReadBytes(askSizeShort.rest, 2) IN IF ~askCustSizeShort.ok THEN Fail ELSE
    LET askProcustSizeShort == ReadBytes(askCustSizeShort.rest, 2) IN IF ~askProcustSizeShort.ok THEN Fail ELSE
    Ok([ trackingNumber          |-> trackingNumber.value,
         timestamp               |-> timestamp.value,
         instrumentId            |-> instrumentId.value,
         quoteCondition          |-> quoteCondition.value,
         bidMarketOrderSizeShort |-> bidMarketOrderSizeShort.value,
         bidPriceShort           |-> bidPriceShort.value,
         bidSizeShort            |-> bidSizeShort.value,
         bidCustSizeShort        |-> bidCustSizeShort.value,
         bidProcustSizeShort     |-> bidProcustSizeShort.value,
         askMarketOrderSizeShort |-> askMarketOrderSizeShort.value,
         askPriceShort           |-> askPriceShort.value,
         askSizeShort            |-> askSizeShort.value,
         askCustSizeShort        |-> askCustSizeShort.value,
         askProcustSizeShort     |-> askProcustSizeShort.value ], askProcustSizeShort.rest)

ZeroBestBidAndAskUpdateShortFormMessage ==
    [ trackingNumber          |-> [i \in 1 .. 2 |-> 0],
      timestamp               |-> [i \in 1 .. 8 |-> 0],
      instrumentId            |-> [i \in 1 .. 4 |-> 0],
      quoteCondition          |-> [i \in 1 .. 1 |-> 0],
      bidMarketOrderSizeShort |-> [i \in 1 .. 2 |-> 0],
      bidPriceShort           |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort            |-> [i \in 1 .. 2 |-> 0],
      bidCustSizeShort        |-> [i \in 1 .. 2 |-> 0],
      bidProcustSizeShort     |-> [i \in 1 .. 2 |-> 0],
      askMarketOrderSizeShort |-> [i \in 1 .. 2 |-> 0],
      askPriceShort           |-> [i \in 1 .. 2 |-> 0],
      askSizeShort            |-> [i \in 1 .. 2 |-> 0],
      askCustSizeShort        |-> [i \in 1 .. 2 |-> 0],
      askProcustSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* Best Bid And Ask Update Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedBestBidAndAskUpdateShortFormMessage ==
    { ZeroBestBidAndAskUpdateShortFormMessage }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.bidMarketOrderSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.bidCustSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.bidProcustSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.askMarketOrderSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.askSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.askCustSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateShortFormMessage EXCEPT !.askProcustSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Best Bid And Ask Update Long Form Message: 55 bytes                     *)
(***************************************************************************)

BestBidAndAskUpdateLongFormMessage ==
    [ trackingNumber         : Sample(2),
      timestamp              : Sample(8),
      instrumentId           : Sample(4),
      quoteCondition         : Sample(1),
      bidMarketOrderSizeLong : Sample(4),
      bidPriceLong           : Sample(4),
      bidSizeLong            : Sample(4),
      bidCustSizeLong        : Sample(4),
      bidProcustSizeLong     : Sample(4),
      askMarketOrderSizeLong : Sample(4),
      askPriceLong           : Sample(4),
      askSizeLong            : Sample(4),
      askCustSizeLong        : Sample(4),
      askProcustSizeLong     : Sample(4) ]

EncodeBestBidAndAskUpdateLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.quoteCondition
        \o message.bidMarketOrderSizeLong
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.bidCustSizeLong
        \o message.bidProcustSizeLong
        \o message.askMarketOrderSizeLong
        \o message.askPriceLong
        \o message.askSizeLong
        \o message.askCustSizeLong
        \o message.askProcustSizeLong

DecodeBestBidAndAskUpdateLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(instrumentId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET bidMarketOrderSizeLong == ReadBytes(quoteCondition.rest, 4) IN IF ~bidMarketOrderSizeLong.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(bidMarketOrderSizeLong.rest, 4) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET bidCustSizeLong == ReadBytes(bidSizeLong.rest, 4) IN IF ~bidCustSizeLong.ok THEN Fail ELSE
    LET bidProcustSizeLong == ReadBytes(bidCustSizeLong.rest, 4) IN IF ~bidProcustSizeLong.ok THEN Fail ELSE
    LET askMarketOrderSizeLong == ReadBytes(bidProcustSizeLong.rest, 4) IN IF ~askMarketOrderSizeLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(askMarketOrderSizeLong.rest, 4) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET askCustSizeLong == ReadBytes(askSizeLong.rest, 4) IN IF ~askCustSizeLong.ok THEN Fail ELSE
    LET askProcustSizeLong == ReadBytes(askCustSizeLong.rest, 4) IN IF ~askProcustSizeLong.ok THEN Fail ELSE
    Ok([ trackingNumber         |-> trackingNumber.value,
         timestamp              |-> timestamp.value,
         instrumentId           |-> instrumentId.value,
         quoteCondition         |-> quoteCondition.value,
         bidMarketOrderSizeLong |-> bidMarketOrderSizeLong.value,
         bidPriceLong           |-> bidPriceLong.value,
         bidSizeLong            |-> bidSizeLong.value,
         bidCustSizeLong        |-> bidCustSizeLong.value,
         bidProcustSizeLong     |-> bidProcustSizeLong.value,
         askMarketOrderSizeLong |-> askMarketOrderSizeLong.value,
         askPriceLong           |-> askPriceLong.value,
         askSizeLong            |-> askSizeLong.value,
         askCustSizeLong        |-> askCustSizeLong.value,
         askProcustSizeLong     |-> askProcustSizeLong.value ], askProcustSizeLong.rest)

ZeroBestBidAndAskUpdateLongFormMessage ==
    [ trackingNumber         |-> [i \in 1 .. 2 |-> 0],
      timestamp              |-> [i \in 1 .. 8 |-> 0],
      instrumentId           |-> [i \in 1 .. 4 |-> 0],
      quoteCondition         |-> [i \in 1 .. 1 |-> 0],
      bidMarketOrderSizeLong |-> [i \in 1 .. 4 |-> 0],
      bidPriceLong           |-> [i \in 1 .. 4 |-> 0],
      bidSizeLong            |-> [i \in 1 .. 4 |-> 0],
      bidCustSizeLong        |-> [i \in 1 .. 4 |-> 0],
      bidProcustSizeLong     |-> [i \in 1 .. 4 |-> 0],
      askMarketOrderSizeLong |-> [i \in 1 .. 4 |-> 0],
      askPriceLong           |-> [i \in 1 .. 4 |-> 0],
      askSizeLong            |-> [i \in 1 .. 4 |-> 0],
      askCustSizeLong        |-> [i \in 1 .. 4 |-> 0],
      askProcustSizeLong     |-> [i \in 1 .. 4 |-> 0] ]

(* Best Bid And Ask Update Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedBestBidAndAskUpdateLongFormMessage ==
    { ZeroBestBidAndAskUpdateLongFormMessage }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.bidMarketOrderSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.bidPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.bidCustSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.bidProcustSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.askMarketOrderSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.askPriceLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.askCustSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidAndAskUpdateLongFormMessage EXCEPT !.askProcustSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Bid Or Ask Update Short Form Message: 25 bytes                     *)
(***************************************************************************)

BestBidOrAskUpdateShortFormMessage ==
    [ trackingNumber       : Sample(2),
      timestamp            : Sample(8),
      instrumentId         : Sample(4),
      quoteCondition       : Sample(1),
      marketOrderSizeShort : Sample(2),
      priceShort           : Sample(2),
      sizeShort            : Sample(2),
      custSizeShort        : Sample(2),
      procustSizeShort     : Sample(2) ]

EncodeBestBidOrAskUpdateShortFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.quoteCondition
        \o message.marketOrderSizeShort
        \o message.priceShort
        \o message.sizeShort
        \o message.custSizeShort
        \o message.procustSizeShort

DecodeBestBidOrAskUpdateShortFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(instrumentId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET marketOrderSizeShort == ReadBytes(quoteCondition.rest, 2) IN IF ~marketOrderSizeShort.ok THEN Fail ELSE
    LET priceShort == ReadBytes(marketOrderSizeShort.rest, 2) IN IF ~priceShort.ok THEN Fail ELSE
    LET sizeShort == ReadBytes(priceShort.rest, 2) IN IF ~sizeShort.ok THEN Fail ELSE
    LET custSizeShort == ReadBytes(sizeShort.rest, 2) IN IF ~custSizeShort.ok THEN Fail ELSE
    LET procustSizeShort == ReadBytes(custSizeShort.rest, 2) IN IF ~procustSizeShort.ok THEN Fail ELSE
    Ok([ trackingNumber       |-> trackingNumber.value,
         timestamp            |-> timestamp.value,
         instrumentId         |-> instrumentId.value,
         quoteCondition       |-> quoteCondition.value,
         marketOrderSizeShort |-> marketOrderSizeShort.value,
         priceShort           |-> priceShort.value,
         sizeShort            |-> sizeShort.value,
         custSizeShort        |-> custSizeShort.value,
         procustSizeShort     |-> procustSizeShort.value ], procustSizeShort.rest)

ZeroBestBidOrAskUpdateShortFormMessage ==
    [ trackingNumber       |-> [i \in 1 .. 2 |-> 0],
      timestamp            |-> [i \in 1 .. 8 |-> 0],
      instrumentId         |-> [i \in 1 .. 4 |-> 0],
      quoteCondition       |-> [i \in 1 .. 1 |-> 0],
      marketOrderSizeShort |-> [i \in 1 .. 2 |-> 0],
      priceShort           |-> [i \in 1 .. 2 |-> 0],
      sizeShort            |-> [i \in 1 .. 2 |-> 0],
      custSizeShort        |-> [i \in 1 .. 2 |-> 0],
      procustSizeShort     |-> [i \in 1 .. 2 |-> 0] ]

(* Best Bid Or Ask Update Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedBestBidOrAskUpdateShortFormMessage ==
    { ZeroBestBidOrAskUpdateShortFormMessage }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.marketOrderSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.priceShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.sizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.custSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroBestBidOrAskUpdateShortFormMessage EXCEPT !.procustSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* Best Bid Or Ask Update Long Form Message: 35 bytes                      *)
(***************************************************************************)

BestBidOrAskUpdateLongFormMessage ==
    [ trackingNumber      : Sample(2),
      timestamp           : Sample(8),
      instrumentId        : Sample(4),
      quoteCondition      : Sample(1),
      marketOrderSizeLong : Sample(4),
      priceLong           : Sample(4),
      sizeLong            : Sample(4),
      custSizeLong        : Sample(4),
      procustSizeLong     : Sample(4) ]

EncodeBestBidOrAskUpdateLongFormMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.quoteCondition
        \o message.marketOrderSizeLong
        \o message.priceLong
        \o message.sizeLong
        \o message.custSizeLong
        \o message.procustSizeLong

DecodeBestBidOrAskUpdateLongFormMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(instrumentId.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET marketOrderSizeLong == ReadBytes(quoteCondition.rest, 4) IN IF ~marketOrderSizeLong.ok THEN Fail ELSE
    LET priceLong == ReadBytes(marketOrderSizeLong.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET sizeLong == ReadBytes(priceLong.rest, 4) IN IF ~sizeLong.ok THEN Fail ELSE
    LET custSizeLong == ReadBytes(sizeLong.rest, 4) IN IF ~custSizeLong.ok THEN Fail ELSE
    LET procustSizeLong == ReadBytes(custSizeLong.rest, 4) IN IF ~procustSizeLong.ok THEN Fail ELSE
    Ok([ trackingNumber      |-> trackingNumber.value,
         timestamp           |-> timestamp.value,
         instrumentId        |-> instrumentId.value,
         quoteCondition      |-> quoteCondition.value,
         marketOrderSizeLong |-> marketOrderSizeLong.value,
         priceLong           |-> priceLong.value,
         sizeLong            |-> sizeLong.value,
         custSizeLong        |-> custSizeLong.value,
         procustSizeLong     |-> procustSizeLong.value ], procustSizeLong.rest)

ZeroBestBidOrAskUpdateLongFormMessage ==
    [ trackingNumber      |-> [i \in 1 .. 2 |-> 0],
      timestamp           |-> [i \in 1 .. 8 |-> 0],
      instrumentId        |-> [i \in 1 .. 4 |-> 0],
      quoteCondition      |-> [i \in 1 .. 1 |-> 0],
      marketOrderSizeLong |-> [i \in 1 .. 4 |-> 0],
      priceLong           |-> [i \in 1 .. 4 |-> 0],
      sizeLong            |-> [i \in 1 .. 4 |-> 0],
      custSizeLong        |-> [i \in 1 .. 4 |-> 0],
      procustSizeLong     |-> [i \in 1 .. 4 |-> 0] ]

(* Best Bid Or Ask Update Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedBestBidOrAskUpdateLongFormMessage ==
    { ZeroBestBidOrAskUpdateLongFormMessage }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.marketOrderSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.sizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.custSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOrAskUpdateLongFormMessage EXCEPT !.procustSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Report Message: 27 bytes                                          *)
(***************************************************************************)

TradeReportMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(8),
      instrumentId   : Sample(4),
      crossId        : Sample(4),
      tradeCondition : Sample(1),
      priceLong      : Sample(4),
      volume         : Sample(4) ]

EncodeTradeReportMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.crossId
        \o message.tradeCondition
        \o message.priceLong
        \o message.volume

DecodeTradeReportMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET crossId == ReadBytes(instrumentId.rest, 4) IN IF ~crossId.ok THEN Fail ELSE
    LET tradeCondition == ReadBytes(crossId.rest, 1) IN IF ~tradeCondition.ok THEN Fail ELSE
    LET priceLong == ReadBytes(tradeCondition.rest, 4) IN IF ~priceLong.ok THEN Fail ELSE
    LET volume == ReadBytes(priceLong.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         instrumentId   |-> instrumentId.value,
         crossId        |-> crossId.value,
         tradeCondition |-> tradeCondition.value,
         priceLong      |-> priceLong.value,
         volume         |-> volume.value ], volume.rest)

ZeroTradeReportMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 8 |-> 0],
      instrumentId   |-> [i \in 1 .. 4 |-> 0],
      crossId        |-> [i \in 1 .. 4 |-> 0],
      tradeCondition |-> [i \in 1 .. 1 |-> 0],
      priceLong      |-> [i \in 1 .. 4 |-> 0],
      volume         |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.crossId = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeCondition = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.priceLong = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Broken Trade Report Message: 26 bytes                                   *)
(***************************************************************************)

BrokenTradeReportMessage ==
    [ trackingNumber  : Sample(2),
      timestamp       : Sample(8),
      instrumentId    : Sample(4),
      originalCrossId : Sample(4),
      originalPrice   : Sample(4),
      originalVolume  : Sample(4) ]

EncodeBrokenTradeReportMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.instrumentId
        \o message.originalCrossId
        \o message.originalPrice
        \o message.originalVolume

DecodeBrokenTradeReportMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(timestamp.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET originalCrossId == ReadBytes(instrumentId.rest, 4) IN IF ~originalCrossId.ok THEN Fail ELSE
    LET originalPrice == ReadBytes(originalCrossId.rest, 4) IN IF ~originalPrice.ok THEN Fail ELSE
    LET originalVolume == ReadBytes(originalPrice.rest, 4) IN IF ~originalVolume.ok THEN Fail ELSE
    Ok([ trackingNumber  |-> trackingNumber.value,
         timestamp       |-> timestamp.value,
         instrumentId    |-> instrumentId.value,
         originalCrossId |-> originalCrossId.value,
         originalPrice   |-> originalPrice.value,
         originalVolume  |-> originalVolume.value ], originalVolume.rest)

ZeroBrokenTradeReportMessage ==
    [ trackingNumber  |-> [i \in 1 .. 2 |-> 0],
      timestamp       |-> [i \in 1 .. 8 |-> 0],
      instrumentId    |-> [i \in 1 .. 4 |-> 0],
      originalCrossId |-> [i \in 1 .. 4 |-> 0],
      originalPrice   |-> [i \in 1 .. 4 |-> 0],
      originalVolume  |-> [i \in 1 .. 4 |-> 0] ]

(* Broken Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeReportMessage ==
    { ZeroBrokenTradeReportMessage }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBrokenTradeReportMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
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

SystemEventMessageCode == 83  \* "S"
DerivativeDirectoryMessageCode == 82  \* "R"
TradingActionMessageCode == 72  \* "H"
BestBidAndAskUpdateShortFormMessageCode == 113  \* "q"
BestBidAndAskUpdateLongFormMessageCode == 81  \* "Q"
BestBidOrAskUpdateShortFormMessageCode == 98  \* "b"
BestBidOrAskUpdateLongFormMessageCode == 66  \* "B"
TradeReportMessageCode == 84  \* "T"
BrokenTradeReportMessageCode == 88  \* "X"
EndOfReplaySequenceMessageCode == 77  \* "M"
BestBidOrAskUpdateShortFormMessageCode2 == 97  \* "a"
BestBidOrAskUpdateLongFormMessageCode2 == 65  \* "A"

SequencedMessage ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {DerivativeDirectoryMessageCode}, body : DerivativeDirectoryMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {BestBidAndAskUpdateShortFormMessageCode}, body : BestBidAndAskUpdateShortFormMessage ]
        \cup [ tag : {BestBidAndAskUpdateLongFormMessageCode}, body : BestBidAndAskUpdateLongFormMessage ]
        \cup [ tag : {BestBidOrAskUpdateShortFormMessageCode}, body : BestBidOrAskUpdateShortFormMessage ]
        \cup [ tag : {BestBidOrAskUpdateLongFormMessageCode}, body : BestBidOrAskUpdateLongFormMessage ]
        \cup [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {BrokenTradeReportMessageCode}, body : BrokenTradeReportMessage ]
        \cup [ tag : {EndOfReplaySequenceMessageCode}, body : EndOfReplaySequenceMessage ]
        \cup [ tag : {BestBidOrAskUpdateShortFormMessageCode2}, body : BestBidOrAskUpdateShortFormMessage ]
        \cup [ tag : {BestBidOrAskUpdateLongFormMessageCode2}, body : BestBidOrAskUpdateLongFormMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = DerivativeDirectoryMessageCode -> EncodeDerivativeDirectoryMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = BestBidAndAskUpdateShortFormMessageCode -> EncodeBestBidAndAskUpdateShortFormMessage(message.body)
      [] message.tag = BestBidAndAskUpdateLongFormMessageCode -> EncodeBestBidAndAskUpdateLongFormMessage(message.body)
      [] message.tag = BestBidOrAskUpdateShortFormMessageCode -> EncodeBestBidOrAskUpdateShortFormMessage(message.body)
      [] message.tag = BestBidOrAskUpdateLongFormMessageCode -> EncodeBestBidOrAskUpdateLongFormMessage(message.body)
      [] message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = BrokenTradeReportMessageCode -> EncodeBrokenTradeReportMessage(message.body)
      [] message.tag = EndOfReplaySequenceMessageCode -> EncodeEndOfReplaySequenceMessage(message.body)
      [] message.tag = BestBidOrAskUpdateShortFormMessageCode2 -> EncodeBestBidOrAskUpdateShortFormMessage(message.body)
      [] message.tag = BestBidOrAskUpdateLongFormMessageCode2 -> EncodeBestBidOrAskUpdateLongFormMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = DerivativeDirectoryMessageCode -> DecodeDerivativeDirectoryMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = BestBidAndAskUpdateShortFormMessageCode -> DecodeBestBidAndAskUpdateShortFormMessage(bytes)
              [] tag = BestBidAndAskUpdateLongFormMessageCode -> DecodeBestBidAndAskUpdateLongFormMessage(bytes)
              [] tag = BestBidOrAskUpdateShortFormMessageCode -> DecodeBestBidOrAskUpdateShortFormMessage(bytes)
              [] tag = BestBidOrAskUpdateLongFormMessageCode -> DecodeBestBidOrAskUpdateLongFormMessage(bytes)
              [] tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = BrokenTradeReportMessageCode -> DecodeBrokenTradeReportMessage(bytes)
              [] tag = EndOfReplaySequenceMessageCode -> DecodeEndOfReplaySequenceMessage(bytes)
              [] tag = BestBidOrAskUpdateShortFormMessageCode2 -> DecodeBestBidOrAskUpdateShortFormMessage(bytes)
              [] tag = BestBidOrAskUpdateLongFormMessageCode2 -> DecodeBestBidOrAskUpdateLongFormMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> DerivativeDirectoryMessageCode, body |-> one] : one \in CheckedDerivativeDirectoryMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> BestBidAndAskUpdateShortFormMessageCode, body |-> one] : one \in CheckedBestBidAndAskUpdateShortFormMessage }
        \cup { [tag |-> BestBidAndAskUpdateLongFormMessageCode, body |-> one] : one \in CheckedBestBidAndAskUpdateLongFormMessage }
        \cup { [tag |-> BestBidOrAskUpdateShortFormMessageCode, body |-> one] : one \in CheckedBestBidOrAskUpdateShortFormMessage }
        \cup { [tag |-> BestBidOrAskUpdateLongFormMessageCode, body |-> one] : one \in CheckedBestBidOrAskUpdateLongFormMessage }
        \cup { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> BrokenTradeReportMessageCode, body |-> one] : one \in CheckedBrokenTradeReportMessage }
        \cup { [tag |-> EndOfReplaySequenceMessageCode, body |-> one] : one \in CheckedEndOfReplaySequenceMessage }
        \cup { [tag |-> BestBidOrAskUpdateShortFormMessageCode2, body |-> one] : one \in CheckedBestBidOrAskUpdateShortFormMessage }
        \cup { [tag |-> BestBidOrAskUpdateLongFormMessageCode2, body |-> one] : one \in CheckedBestBidOrAskUpdateLongFormMessage }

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

(* Every Best Bid And Ask Update Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestBidAndAskUpdateShortFormMessage ==
    \A message \in CheckedBestBidAndAskUpdateShortFormMessage :
        LET read == DecodeBestBidAndAskUpdateShortFormMessage(EncodeBestBidAndAskUpdateShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Bid And Ask Update Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestBidAndAskUpdateLongFormMessage ==
    \A message \in CheckedBestBidAndAskUpdateLongFormMessage :
        LET read == DecodeBestBidAndAskUpdateLongFormMessage(EncodeBestBidAndAskUpdateLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Bid Or Ask Update Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestBidOrAskUpdateShortFormMessage ==
    \A message \in CheckedBestBidOrAskUpdateShortFormMessage :
        LET read == DecodeBestBidOrAskUpdateShortFormMessage(EncodeBestBidOrAskUpdateShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Bid Or Ask Update Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestBidOrAskUpdateLongFormMessage ==
    \A message \in CheckedBestBidOrAskUpdateLongFormMessage :
        LET read == DecodeBestBidOrAskUpdateLongFormMessage(EncodeBestBidOrAskUpdateLongFormMessage(message))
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

(* Best Bid And Ask Update Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestBidAndAskUpdateShortFormMessage ==
    << [ value |-> [ trackingNumber          |-> Placed(1, 2),
                     timestamp               |-> Placed(3, 8),
                     instrumentId            |-> Placed(11, 4),
                     quoteCondition          |-> Placed(15, 1),
                     bidMarketOrderSizeShort |-> Placed(16, 2),
                     bidPriceShort           |-> Placed(18, 2),
                     bidSizeShort            |-> Placed(20, 2),
                     bidCustSizeShort        |-> Placed(22, 2),
                     bidProcustSizeShort     |-> Placed(24, 2),
                     askMarketOrderSizeShort |-> Placed(26, 2),
                     askPriceShort           |-> Placed(28, 2),
                     askSizeShort            |-> Placed(30, 2),
                     askCustSizeShort        |-> Placed(32, 2),
                     askProcustSizeShort     |-> Placed(34, 2) ],
         sent  |-> Placed(1, 35) ] >>

(* Best Bid And Ask Update Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutBestBidAndAskUpdateShortFormMessage ==
    \A at \in DOMAIN LaidBestBidAndAskUpdateShortFormMessage :
        LET laid == LaidBestBidAndAskUpdateShortFormMessage[at]
            read == DecodeBestBidAndAskUpdateShortFormMessage(laid.sent)
        IN  /\ EncodeBestBidAndAskUpdateShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Bid And Ask Update Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestBidAndAskUpdateLongFormMessage ==
    << [ value |-> [ trackingNumber         |-> Placed(1, 2),
                     timestamp              |-> Placed(3, 8),
                     instrumentId           |-> Placed(11, 4),
                     quoteCondition         |-> Placed(15, 1),
                     bidMarketOrderSizeLong |-> Placed(16, 4),
                     bidPriceLong           |-> Placed(20, 4),
                     bidSizeLong            |-> Placed(24, 4),
                     bidCustSizeLong        |-> Placed(28, 4),
                     bidProcustSizeLong     |-> Placed(32, 4),
                     askMarketOrderSizeLong |-> Placed(36, 4),
                     askPriceLong           |-> Placed(40, 4),
                     askSizeLong            |-> Placed(44, 4),
                     askCustSizeLong        |-> Placed(48, 4),
                     askProcustSizeLong     |-> Placed(52, 4) ],
         sent  |-> Placed(1, 55) ] >>

(* Best Bid And Ask Update Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutBestBidAndAskUpdateLongFormMessage ==
    \A at \in DOMAIN LaidBestBidAndAskUpdateLongFormMessage :
        LET laid == LaidBestBidAndAskUpdateLongFormMessage[at]
            read == DecodeBestBidAndAskUpdateLongFormMessage(laid.sent)
        IN  /\ EncodeBestBidAndAskUpdateLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Bid Or Ask Update Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestBidOrAskUpdateShortFormMessage ==
    << [ value |-> [ trackingNumber       |-> Placed(1, 2),
                     timestamp            |-> Placed(3, 8),
                     instrumentId         |-> Placed(11, 4),
                     quoteCondition       |-> Placed(15, 1),
                     marketOrderSizeShort |-> Placed(16, 2),
                     priceShort           |-> Placed(18, 2),
                     sizeShort            |-> Placed(20, 2),
                     custSizeShort        |-> Placed(22, 2),
                     procustSizeShort     |-> Placed(24, 2) ],
         sent  |-> Placed(1, 25) ] >>

(* Best Bid Or Ask Update Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutBestBidOrAskUpdateShortFormMessage ==
    \A at \in DOMAIN LaidBestBidOrAskUpdateShortFormMessage :
        LET laid == LaidBestBidOrAskUpdateShortFormMessage[at]
            read == DecodeBestBidOrAskUpdateShortFormMessage(laid.sent)
        IN  /\ EncodeBestBidOrAskUpdateShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Bid Or Ask Update Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestBidOrAskUpdateLongFormMessage ==
    << [ value |-> [ trackingNumber      |-> Placed(1, 2),
                     timestamp           |-> Placed(3, 8),
                     instrumentId        |-> Placed(11, 4),
                     quoteCondition      |-> Placed(15, 1),
                     marketOrderSizeLong |-> Placed(16, 4),
                     priceLong           |-> Placed(20, 4),
                     sizeLong            |-> Placed(24, 4),
                     custSizeLong        |-> Placed(28, 4),
                     procustSizeLong     |-> Placed(32, 4) ],
         sent  |-> Placed(1, 35) ] >>

(* Best Bid Or Ask Update Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutBestBidOrAskUpdateLongFormMessage ==
    \A at \in DOMAIN LaidBestBidOrAskUpdateLongFormMessage :
        LET laid == LaidBestBidOrAskUpdateLongFormMessage[at]
            read == DecodeBestBidOrAskUpdateLongFormMessage(laid.sent)
        IN  /\ EncodeBestBidOrAskUpdateLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 8),
                     instrumentId   |-> Placed(11, 4),
                     crossId        |-> Placed(15, 4),
                     tradeCondition |-> Placed(19, 1),
                     priceLong      |-> Placed(20, 4),
                     volume         |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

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
    << [ value |-> [ trackingNumber  |-> Placed(1, 2),
                     timestamp       |-> Placed(3, 8),
                     instrumentId    |-> Placed(11, 4),
                     originalCrossId |-> Placed(15, 4),
                     originalPrice   |-> Placed(19, 4),
                     originalVolume  |-> Placed(23, 4) ],
         sent  |-> Placed(1, 26) ] >>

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
    << [ value |-> [ sequencedMessage |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> DerivativeDirectoryMessageCode, body |-> LaidDerivativeDirectoryMessage[1].value] ],
         sent  |-> <<82>> \o LaidDerivativeDirectoryMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BestBidAndAskUpdateShortFormMessageCode, body |-> LaidBestBidAndAskUpdateShortFormMessage[1].value] ],
         sent  |-> <<113>> \o LaidBestBidAndAskUpdateShortFormMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BestBidAndAskUpdateLongFormMessageCode, body |-> LaidBestBidAndAskUpdateLongFormMessage[1].value] ],
         sent  |-> <<81>> \o LaidBestBidAndAskUpdateLongFormMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BestBidOrAskUpdateShortFormMessageCode, body |-> LaidBestBidOrAskUpdateShortFormMessage[1].value] ],
         sent  |-> <<98>> \o LaidBestBidOrAskUpdateShortFormMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BestBidOrAskUpdateLongFormMessageCode, body |-> LaidBestBidOrAskUpdateLongFormMessage[1].value] ],
         sent  |-> <<66>> \o LaidBestBidOrAskUpdateLongFormMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value] ],
         sent  |-> <<84>> \o LaidTradeReportMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BrokenTradeReportMessageCode, body |-> LaidBrokenTradeReportMessage[1].value] ],
         sent  |-> <<88>> \o LaidBrokenTradeReportMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> EndOfReplaySequenceMessageCode, body |-> LaidEndOfReplaySequenceMessage[1].value] ],
         sent  |-> <<77>> \o LaidEndOfReplaySequenceMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BestBidOrAskUpdateShortFormMessageCode2, body |-> LaidBestBidOrAskUpdateShortFormMessage[1].value] ],
         sent  |-> <<97>> \o LaidBestBidOrAskUpdateShortFormMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BestBidOrAskUpdateLongFormMessageCode2, body |-> LaidBestBidOrAskUpdateLongFormMessage[1].value] ],
         sent  |-> <<65>> \o LaidBestBidOrAskUpdateLongFormMessage[1].sent ] >>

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

----------- MODULE SaudiExchange_TotalView_v1_9_Composite_Server -----------
(***************************************************************************)
(* Saudi Exchange TotalView Itch v1.9.Composite                            *)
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
(* Note: Title is the bytes ahead of the first 0, which ends it and is     *)
(* written after it; a field that holds that byte could not be told from   *)
(* one it ends, so it is checked at bytes that do not.                     *)
(*                                                                         *)
(* Note: Reference is the bytes ahead of the first 0, which ends it and is *)
(* written after it; a field that holds that byte could not be told from   *)
(* one it ends, so it is checked at bytes that do not.                     *)
(*                                                                         *)
(* Note: News Text is the bytes ahead of the first 0, which ends it and is *)
(* written after it; a field that holds that byte could not be told from   *)
(* one it ends, so it is checked at bytes that do not.                     *)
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

(* A record closed by a terminator is the bytes ahead of the first one. Scanning for it *)
(* is how far the record reaches: the body is what lies before the byte, and what lies *)
(* after it is the next record's. A run of them with no terminator left is no record at *)
(* all, so the reader fails rather than taking the rest. *)
RECURSIVE Terminated(_, _)
Terminated(bytes, terminator) ==
    IF bytes = << >>
    THEN 0
    ELSE IF Head(bytes) = terminator
         THEN 1
         ELSE LET after == Terminated(Tail(bytes), terminator)
              IN  IF after = 0 THEN 0 ELSE after + 1

(* The body a terminator closes, and the bytes after the byte that closed it *)
ReadClosed(bytes, terminator) ==
    LET at == Terminated(bytes, terminator) IN
    IF at = 0
    THEN Fail
    ELSE Ok(SubSeq(bytes, 1, at - 1), SubSeq(bytes, at + 1, Len(bytes)))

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
(* Timestamp Seconds Message: 4 bytes                                      *)
(***************************************************************************)

TimestampSecondsMessage ==
    [ second : Sample(4) ]

EncodeTimestampSecondsMessage(message) ==
    message.second

DecodeTimestampSecondsMessage(bytes) ==
    LET second == ReadBytes(bytes, 4) IN IF ~second.ok THEN Fail ELSE
    Ok([ second |-> second.value ], second.rest)

ZeroTimestampSecondsMessage ==
    [ second |-> [i \in 1 .. 4 |-> 0] ]

(* Timestamp Seconds Message at zero, then each field in turn at the values it is checked at *)
CheckedTimestampSecondsMessage ==
    { ZeroTimestampSecondsMessage }
        \cup { [ZeroTimestampSecondsMessage EXCEPT !.second = one] : one \in Sample(4) }

(***************************************************************************)
(* System Event Message: 29 bytes                                          *)
(***************************************************************************)

SystemEventMessage ==
    [ nanoseconds       : Sample(4),
      group             : Sample(20),
      eventCode         : Sample(1),
      orderbookOptional : Sample(4) ]

EncodeSystemEventMessage(message) ==
    message.nanoseconds
        \o message.group
        \o message.eventCode
        \o message.orderbookOptional

DecodeSystemEventMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET group == ReadBytes(nanoseconds.rest, 20) IN IF ~group.ok THEN Fail ELSE
    LET eventCode == ReadBytes(group.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    LET orderbookOptional == ReadBytes(eventCode.rest, 4) IN IF ~orderbookOptional.ok THEN Fail ELSE
    Ok([ nanoseconds       |-> nanoseconds.value,
         group             |-> group.value,
         eventCode         |-> eventCode.value,
         orderbookOptional |-> orderbookOptional.value ], orderbookOptional.rest)

ZeroSystemEventMessage ==
    [ nanoseconds       |-> [i \in 1 .. 4 |-> 0],
      group             |-> [i \in 1 .. 20 |-> 0],
      eventCode         |-> [i \in 1 .. 1 |-> 0],
      orderbookOptional |-> [i \in 1 .. 4 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroSystemEventMessage EXCEPT !.group = one] : one \in Sample(20) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.orderbookOptional = one] : one \in Sample(4) }

(***************************************************************************)
(* Price Tick Size Message: 16 bytes                                       *)
(***************************************************************************)

PriceTickSizeMessage ==
    [ nanoseconds          : Sample(4),
      priceTickSizeTableId : Sample(4),
      priceTickSize        : Sample(4),
      priceStart           : Sample(4) ]

EncodePriceTickSizeMessage(message) ==
    message.nanoseconds
        \o message.priceTickSizeTableId
        \o message.priceTickSize
        \o message.priceStart

DecodePriceTickSizeMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET priceTickSizeTableId == ReadBytes(nanoseconds.rest, 4) IN IF ~priceTickSizeTableId.ok THEN Fail ELSE
    LET priceTickSize == ReadBytes(priceTickSizeTableId.rest, 4) IN IF ~priceTickSize.ok THEN Fail ELSE
    LET priceStart == ReadBytes(priceTickSize.rest, 4) IN IF ~priceStart.ok THEN Fail ELSE
    Ok([ nanoseconds          |-> nanoseconds.value,
         priceTickSizeTableId |-> priceTickSizeTableId.value,
         priceTickSize        |-> priceTickSize.value,
         priceStart           |-> priceStart.value ], priceStart.rest)

ZeroPriceTickSizeMessage ==
    [ nanoseconds          |-> [i \in 1 .. 4 |-> 0],
      priceTickSizeTableId |-> [i \in 1 .. 4 |-> 0],
      priceTickSize        |-> [i \in 1 .. 4 |-> 0],
      priceStart           |-> [i \in 1 .. 4 |-> 0] ]

(* Price Tick Size Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceTickSizeMessage ==
    { ZeroPriceTickSizeMessage }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceTickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceTickSize = one] : one \in Sample(4) }
        \cup { [ZeroPriceTickSizeMessage EXCEPT !.priceStart = one] : one \in Sample(4) }

(***************************************************************************)
(* Quantity Tick Size Message: 24 bytes                                    *)
(***************************************************************************)

QuantityTickSizeMessage ==
    [ nanoseconds             : Sample(4),
      quantityTickSizeTableId : Sample(4),
      quantityTickSize        : Sample(8),
      quantityStart           : Sample(8) ]

EncodeQuantityTickSizeMessage(message) ==
    message.nanoseconds
        \o message.quantityTickSizeTableId
        \o message.quantityTickSize
        \o message.quantityStart

DecodeQuantityTickSizeMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET quantityTickSizeTableId == ReadBytes(nanoseconds.rest, 4) IN IF ~quantityTickSizeTableId.ok THEN Fail ELSE
    LET quantityTickSize == ReadBytes(quantityTickSizeTableId.rest, 8) IN IF ~quantityTickSize.ok THEN Fail ELSE
    LET quantityStart == ReadBytes(quantityTickSize.rest, 8) IN IF ~quantityStart.ok THEN Fail ELSE
    Ok([ nanoseconds             |-> nanoseconds.value,
         quantityTickSizeTableId |-> quantityTickSizeTableId.value,
         quantityTickSize        |-> quantityTickSize.value,
         quantityStart           |-> quantityStart.value ], quantityStart.rest)

ZeroQuantityTickSizeMessage ==
    [ nanoseconds             |-> [i \in 1 .. 4 |-> 0],
      quantityTickSizeTableId |-> [i \in 1 .. 4 |-> 0],
      quantityTickSize        |-> [i \in 1 .. 8 |-> 0],
      quantityStart           |-> [i \in 1 .. 8 |-> 0] ]

(* Quantity Tick Size Message at zero, then each field in turn at the values it is checked at *)
CheckedQuantityTickSizeMessage ==
    { ZeroQuantityTickSizeMessage }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityTickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityTickSize = one] : one \in Sample(8) }
        \cup { [ZeroQuantityTickSizeMessage EXCEPT !.quantityStart = one] : one \in Sample(8) }

(***************************************************************************)
(* Orderbook Directory Message: 214 bytes                                  *)
(***************************************************************************)

OrderbookDirectoryMessage ==
    [ nanoseconds             : Sample(4),
      orderbook               : Sample(4),
      isin                    : Sample(12),
      secCode                 : Sample(100),
      currency                : Sample(3),
      group                   : Sample(20),
      minimumQuantity         : Sample(8),
      quantityTickSizeTableId : Sample(4),
      priceTickSizeTableId    : Sample(4),
      priceDecimals           : Sample(4),
      delistingOrMaturityDate : Sample(4),
      quotationBasis          : Sample(10),
      instrument              : Sample(12),
      underlyingOrderbook     : Sample(4),
      strikePrice             : Sample(4),
      strikeInterval          : Sample(4),
      strikePriceDecimal      : Sample(4),
      putCall                 : Sample(1),
      yieldDecimals           : Sample(4),
      openInterest            : Sample(4) ]

EncodeOrderbookDirectoryMessage(message) ==
    message.nanoseconds
        \o message.orderbook
        \o message.isin
        \o message.secCode
        \o message.currency
        \o message.group
        \o message.minimumQuantity
        \o message.quantityTickSizeTableId
        \o message.priceTickSizeTableId
        \o message.priceDecimals
        \o message.delistingOrMaturityDate
        \o message.quotationBasis
        \o message.instrument
        \o message.underlyingOrderbook
        \o message.strikePrice
        \o message.strikeInterval
        \o message.strikePriceDecimal
        \o message.putCall
        \o message.yieldDecimals
        \o message.openInterest

DecodeOrderbookDirectoryMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderbook == ReadBytes(nanoseconds.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET isin == ReadBytes(orderbook.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET secCode == ReadBytes(isin.rest, 100) IN IF ~secCode.ok THEN Fail ELSE
    LET currency == ReadBytes(secCode.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET group == ReadBytes(currency.rest, 20) IN IF ~group.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(group.rest, 8) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET quantityTickSizeTableId == ReadBytes(minimumQuantity.rest, 4) IN IF ~quantityTickSizeTableId.ok THEN Fail ELSE
    LET priceTickSizeTableId == ReadBytes(quantityTickSizeTableId.rest, 4) IN IF ~priceTickSizeTableId.ok THEN Fail ELSE
    LET priceDecimals == ReadBytes(priceTickSizeTableId.rest, 4) IN IF ~priceDecimals.ok THEN Fail ELSE
    LET delistingOrMaturityDate == ReadBytes(priceDecimals.rest, 4) IN IF ~delistingOrMaturityDate.ok THEN Fail ELSE
    LET quotationBasis == ReadBytes(delistingOrMaturityDate.rest, 10) IN IF ~quotationBasis.ok THEN Fail ELSE
    LET instrument == ReadBytes(quotationBasis.rest, 12) IN IF ~instrument.ok THEN Fail ELSE
    LET underlyingOrderbook == ReadBytes(instrument.rest, 4) IN IF ~underlyingOrderbook.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(underlyingOrderbook.rest, 4) IN IF ~strikePrice.ok THEN Fail ELSE
    LET strikeInterval == ReadBytes(strikePrice.rest, 4) IN IF ~strikeInterval.ok THEN Fail ELSE
    LET strikePriceDecimal == ReadBytes(strikeInterval.rest, 4) IN IF ~strikePriceDecimal.ok THEN Fail ELSE
    LET putCall == ReadBytes(strikePriceDecimal.rest, 1) IN IF ~putCall.ok THEN Fail ELSE
    LET yieldDecimals == ReadBytes(putCall.rest, 4) IN IF ~yieldDecimals.ok THEN Fail ELSE
    LET openInterest == ReadBytes(yieldDecimals.rest, 4) IN IF ~openInterest.ok THEN Fail ELSE
    Ok([ nanoseconds             |-> nanoseconds.value,
         orderbook               |-> orderbook.value,
         isin                    |-> isin.value,
         secCode                 |-> secCode.value,
         currency                |-> currency.value,
         group                   |-> group.value,
         minimumQuantity         |-> minimumQuantity.value,
         quantityTickSizeTableId |-> quantityTickSizeTableId.value,
         priceTickSizeTableId    |-> priceTickSizeTableId.value,
         priceDecimals           |-> priceDecimals.value,
         delistingOrMaturityDate |-> delistingOrMaturityDate.value,
         quotationBasis          |-> quotationBasis.value,
         instrument              |-> instrument.value,
         underlyingOrderbook     |-> underlyingOrderbook.value,
         strikePrice             |-> strikePrice.value,
         strikeInterval          |-> strikeInterval.value,
         strikePriceDecimal      |-> strikePriceDecimal.value,
         putCall                 |-> putCall.value,
         yieldDecimals           |-> yieldDecimals.value,
         openInterest            |-> openInterest.value ], openInterest.rest)

ZeroOrderbookDirectoryMessage ==
    [ nanoseconds             |-> [i \in 1 .. 4 |-> 0],
      orderbook               |-> [i \in 1 .. 4 |-> 0],
      isin                    |-> [i \in 1 .. 12 |-> 0],
      secCode                 |-> [i \in 1 .. 100 |-> 0],
      currency                |-> [i \in 1 .. 3 |-> 0],
      group                   |-> [i \in 1 .. 20 |-> 0],
      minimumQuantity         |-> [i \in 1 .. 8 |-> 0],
      quantityTickSizeTableId |-> [i \in 1 .. 4 |-> 0],
      priceTickSizeTableId    |-> [i \in 1 .. 4 |-> 0],
      priceDecimals           |-> [i \in 1 .. 4 |-> 0],
      delistingOrMaturityDate |-> [i \in 1 .. 4 |-> 0],
      quotationBasis          |-> [i \in 1 .. 10 |-> 0],
      instrument              |-> [i \in 1 .. 12 |-> 0],
      underlyingOrderbook     |-> [i \in 1 .. 4 |-> 0],
      strikePrice             |-> [i \in 1 .. 4 |-> 0],
      strikeInterval          |-> [i \in 1 .. 4 |-> 0],
      strikePriceDecimal      |-> [i \in 1 .. 4 |-> 0],
      putCall                 |-> [i \in 1 .. 1 |-> 0],
      yieldDecimals           |-> [i \in 1 .. 4 |-> 0],
      openInterest            |-> [i \in 1 .. 4 |-> 0] ]

(* Orderbook Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookDirectoryMessage ==
    { ZeroOrderbookDirectoryMessage }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.secCode = one] : one \in Sample(100) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.group = one] : one \in Sample(20) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.minimumQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.quantityTickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceTickSizeTableId = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.priceDecimals = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.delistingOrMaturityDate = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.quotationBasis = one] : one \in Sample(10) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.instrument = one] : one \in Sample(12) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.underlyingOrderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.strikePrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.strikeInterval = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.strikePriceDecimal = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.putCall = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.yieldDecimals = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookDirectoryMessage EXCEPT !.openInterest = one] : one \in Sample(4) }

(***************************************************************************)
(* Orderbook Trading Action Message: 10 bytes                              *)
(***************************************************************************)

OrderbookTradingActionMessage ==
    [ nanoseconds         : Sample(4),
      orderbook           : Sample(4),
      tradingState        : Sample(1),
      tradingActionReason : Sample(1) ]

EncodeOrderbookTradingActionMessage(message) ==
    message.nanoseconds
        \o message.orderbook
        \o message.tradingState
        \o message.tradingActionReason

DecodeOrderbookTradingActionMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderbook == ReadBytes(nanoseconds.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET tradingState == ReadBytes(orderbook.rest, 1) IN IF ~tradingState.ok THEN Fail ELSE
    LET tradingActionReason == ReadBytes(tradingState.rest, 1) IN IF ~tradingActionReason.ok THEN Fail ELSE
    Ok([ nanoseconds         |-> nanoseconds.value,
         orderbook           |-> orderbook.value,
         tradingState        |-> tradingState.value,
         tradingActionReason |-> tradingActionReason.value ], tradingActionReason.rest)

ZeroOrderbookTradingActionMessage ==
    [ nanoseconds         |-> [i \in 1 .. 4 |-> 0],
      orderbook           |-> [i \in 1 .. 4 |-> 0],
      tradingState        |-> [i \in 1 .. 1 |-> 0],
      tradingActionReason |-> [i \in 1 .. 1 |-> 0] ]

(* Orderbook Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookTradingActionMessage ==
    { ZeroOrderbookTradingActionMessage }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.tradingState = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookTradingActionMessage EXCEPT !.tradingActionReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Add Order Message: 33 bytes                                             *)
(***************************************************************************)

AddOrderMessage ==
    [ nanoseconds : Sample(4),
      orderNumber : Sample(8),
      side        : Sample(1),
      quantity    : Sample(8),
      orderbook   : Sample(4),
      price       : Sample(4),
      yield       : Sample(4) ]

EncodeAddOrderMessage(message) ==
    message.nanoseconds
        \o message.orderNumber
        \o message.side
        \o message.quantity
        \o message.orderbook
        \o message.price
        \o message.yield

DecodeAddOrderMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(nanoseconds.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET side == ReadBytes(orderNumber.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantity == ReadBytes(side.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(quantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET price == ReadBytes(orderbook.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET yield == ReadBytes(price.rest, 4) IN IF ~yield.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         orderNumber |-> orderNumber.value,
         side        |-> side.value,
         quantity    |-> quantity.value,
         orderbook   |-> orderbook.value,
         price       |-> price.value,
         yield       |-> yield.value ], yield.rest)

ZeroAddOrderMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      orderNumber |-> [i \in 1 .. 8 |-> 0],
      side        |-> [i \in 1 .. 1 |-> 0],
      quantity    |-> [i \in 1 .. 8 |-> 0],
      orderbook   |-> [i \in 1 .. 4 |-> 0],
      price       |-> [i \in 1 .. 4 |-> 0],
      yield       |-> [i \in 1 .. 4 |-> 0] ]

(* Add Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAddOrderMessage ==
    { ZeroAddOrderMessage }
        \cup { [ZeroAddOrderMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAddOrderMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroAddOrderMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAddOrderMessage EXCEPT !.yield = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Executed Message: 29 bytes                                        *)
(***************************************************************************)

OrderExecutedMessage ==
    [ nanoseconds      : Sample(4),
      orderNumber      : Sample(8),
      executedQuantity : Sample(8),
      matchNumber      : Sample(8),
      tradeIndicator   : Sample(1) ]

EncodeOrderExecutedMessage(message) ==
    message.nanoseconds
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber
        \o message.tradeIndicator

DecodeOrderExecutedMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(nanoseconds.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET tradeIndicator == ReadBytes(matchNumber.rest, 1) IN IF ~tradeIndicator.ok THEN Fail ELSE
    Ok([ nanoseconds      |-> nanoseconds.value,
         orderNumber      |-> orderNumber.value,
         executedQuantity |-> executedQuantity.value,
         matchNumber      |-> matchNumber.value,
         tradeIndicator   |-> tradeIndicator.value ], tradeIndicator.rest)

ZeroOrderExecutedMessage ==
    [ nanoseconds      |-> [i \in 1 .. 4 |-> 0],
      orderNumber      |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 8 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      tradeIndicator   |-> [i \in 1 .. 1 |-> 0] ]

(* Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedMessage ==
    { ZeroOrderExecutedMessage }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedMessage EXCEPT !.tradeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Executed With Price Message: 38 bytes                             *)
(***************************************************************************)

OrderExecutedWithPriceMessage ==
    [ nanoseconds      : Sample(4),
      orderNumber      : Sample(8),
      executedQuantity : Sample(8),
      matchNumber      : Sample(8),
      tradeIndicator   : Sample(1),
      printable        : Sample(1),
      executionPrice   : Sample(4),
      executionYield   : Sample(4) ]

EncodeOrderExecutedWithPriceMessage(message) ==
    message.nanoseconds
        \o message.orderNumber
        \o message.executedQuantity
        \o message.matchNumber
        \o message.tradeIndicator
        \o message.printable
        \o message.executionPrice
        \o message.executionYield

DecodeOrderExecutedWithPriceMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(nanoseconds.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(orderNumber.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executedQuantity.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET tradeIndicator == ReadBytes(matchNumber.rest, 1) IN IF ~tradeIndicator.ok THEN Fail ELSE
    LET printable == ReadBytes(tradeIndicator.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(printable.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET executionYield == ReadBytes(executionPrice.rest, 4) IN IF ~executionYield.ok THEN Fail ELSE
    Ok([ nanoseconds      |-> nanoseconds.value,
         orderNumber      |-> orderNumber.value,
         executedQuantity |-> executedQuantity.value,
         matchNumber      |-> matchNumber.value,
         tradeIndicator   |-> tradeIndicator.value,
         printable        |-> printable.value,
         executionPrice   |-> executionPrice.value,
         executionYield   |-> executionYield.value ], executionYield.rest)

ZeroOrderExecutedWithPriceMessage ==
    [ nanoseconds      |-> [i \in 1 .. 4 |-> 0],
      orderNumber      |-> [i \in 1 .. 8 |-> 0],
      executedQuantity |-> [i \in 1 .. 8 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      tradeIndicator   |-> [i \in 1 .. 1 |-> 0],
      printable        |-> [i \in 1 .. 1 |-> 0],
      executionPrice   |-> [i \in 1 .. 4 |-> 0],
      executionYield   |-> [i \in 1 .. 4 |-> 0] ]

(* Order Executed With Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutedWithPriceMessage ==
    { ZeroOrderExecutedWithPriceMessage }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.tradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutedWithPriceMessage EXCEPT !.executionYield = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Message: 34 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ nanoseconds      : Sample(4),
      executedQuantity : Sample(8),
      orderbook        : Sample(4),
      printable        : Sample(1),
      executionPrice   : Sample(4),
      matchNumber      : Sample(8),
      tradeIndicator   : Sample(1),
      executionYield   : Sample(4) ]

EncodeTradeMessage(message) ==
    message.nanoseconds
        \o message.executedQuantity
        \o message.orderbook
        \o message.printable
        \o message.executionPrice
        \o message.matchNumber
        \o message.tradeIndicator
        \o message.executionYield

DecodeTradeMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET executedQuantity == ReadBytes(nanoseconds.rest, 8) IN IF ~executedQuantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(executedQuantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET printable == ReadBytes(orderbook.rest, 1) IN IF ~printable.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(printable.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(executionPrice.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET tradeIndicator == ReadBytes(matchNumber.rest, 1) IN IF ~tradeIndicator.ok THEN Fail ELSE
    LET executionYield == ReadBytes(tradeIndicator.rest, 4) IN IF ~executionYield.ok THEN Fail ELSE
    Ok([ nanoseconds      |-> nanoseconds.value,
         executedQuantity |-> executedQuantity.value,
         orderbook        |-> orderbook.value,
         printable        |-> printable.value,
         executionPrice   |-> executionPrice.value,
         matchNumber      |-> matchNumber.value,
         tradeIndicator   |-> tradeIndicator.value,
         executionYield   |-> executionYield.value ], executionYield.rest)

ZeroTradeMessage ==
    [ nanoseconds      |-> [i \in 1 .. 4 |-> 0],
      executedQuantity |-> [i \in 1 .. 8 |-> 0],
      orderbook        |-> [i \in 1 .. 4 |-> 0],
      printable        |-> [i \in 1 .. 1 |-> 0],
      executionPrice   |-> [i \in 1 .. 4 |-> 0],
      matchNumber      |-> [i \in 1 .. 8 |-> 0],
      tradeIndicator   |-> [i \in 1 .. 1 |-> 0],
      executionYield   |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.executedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.printable = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.executionYield = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Delete Message: 12 bytes                                          *)
(***************************************************************************)

OrderDeleteMessage ==
    [ nanoseconds : Sample(4),
      orderNumber : Sample(8) ]

EncodeOrderDeleteMessage(message) ==
    message.nanoseconds
        \o message.orderNumber

DecodeOrderDeleteMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(nanoseconds.rest, 8) IN IF ~orderNumber.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         orderNumber |-> orderNumber.value ], orderNumber.rest)

ZeroOrderDeleteMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      orderNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Order Delete Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderDeleteMessage ==
    { ZeroOrderDeleteMessage }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderDeleteMessage EXCEPT !.orderNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Replace Message: 36 bytes                                         *)
(***************************************************************************)

OrderReplaceMessage ==
    [ nanoseconds         : Sample(4),
      originalOrderNumber : Sample(8),
      newOrderNumber      : Sample(8),
      quantity            : Sample(8),
      price               : Sample(4),
      yield               : Sample(4) ]

EncodeOrderReplaceMessage(message) ==
    message.nanoseconds
        \o message.originalOrderNumber
        \o message.newOrderNumber
        \o message.quantity
        \o message.price
        \o message.yield

DecodeOrderReplaceMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET originalOrderNumber == ReadBytes(nanoseconds.rest, 8) IN IF ~originalOrderNumber.ok THEN Fail ELSE
    LET newOrderNumber == ReadBytes(originalOrderNumber.rest, 8) IN IF ~newOrderNumber.ok THEN Fail ELSE
    LET quantity == ReadBytes(newOrderNumber.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET yield == ReadBytes(price.rest, 4) IN IF ~yield.ok THEN Fail ELSE
    Ok([ nanoseconds         |-> nanoseconds.value,
         originalOrderNumber |-> originalOrderNumber.value,
         newOrderNumber      |-> newOrderNumber.value,
         quantity            |-> quantity.value,
         price               |-> price.value,
         yield               |-> yield.value ], yield.rest)

ZeroOrderReplaceMessage ==
    [ nanoseconds         |-> [i \in 1 .. 4 |-> 0],
      originalOrderNumber |-> [i \in 1 .. 8 |-> 0],
      newOrderNumber      |-> [i \in 1 .. 8 |-> 0],
      quantity            |-> [i \in 1 .. 8 |-> 0],
      price               |-> [i \in 1 .. 4 |-> 0],
      yield               |-> [i \in 1 .. 4 |-> 0] ]

(* Order Replace Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderReplaceMessage ==
    { ZeroOrderReplaceMessage }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.originalOrderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.newOrderNumber = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderReplaceMessage EXCEPT !.yield = one] : one \in Sample(4) }

(***************************************************************************)
(* Indicative Price Quantity Message: 29 bytes                             *)
(***************************************************************************)

IndicativePriceQuantityMessage ==
    [ nanoseconds                : Sample(4),
      theoreticalOpeningQuantity : Sample(8),
      orderbook                  : Sample(4),
      bestBid                    : Sample(4),
      bestOffer                  : Sample(4),
      theoreticalOpeningPrice    : Sample(4),
      crossType                  : Sample(1) ]

EncodeIndicativePriceQuantityMessage(message) ==
    message.nanoseconds
        \o message.theoreticalOpeningQuantity
        \o message.orderbook
        \o message.bestBid
        \o message.bestOffer
        \o message.theoreticalOpeningPrice
        \o message.crossType

DecodeIndicativePriceQuantityMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET theoreticalOpeningQuantity == ReadBytes(nanoseconds.rest, 8) IN IF ~theoreticalOpeningQuantity.ok THEN Fail ELSE
    LET orderbook == ReadBytes(theoreticalOpeningQuantity.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET bestBid == ReadBytes(orderbook.rest, 4) IN IF ~bestBid.ok THEN Fail ELSE
    LET bestOffer == ReadBytes(bestBid.rest, 4) IN IF ~bestOffer.ok THEN Fail ELSE
    LET theoreticalOpeningPrice == ReadBytes(bestOffer.rest, 4) IN IF ~theoreticalOpeningPrice.ok THEN Fail ELSE
    LET crossType == ReadBytes(theoreticalOpeningPrice.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    Ok([ nanoseconds                |-> nanoseconds.value,
         theoreticalOpeningQuantity |-> theoreticalOpeningQuantity.value,
         orderbook                  |-> orderbook.value,
         bestBid                    |-> bestBid.value,
         bestOffer                  |-> bestOffer.value,
         theoreticalOpeningPrice    |-> theoreticalOpeningPrice.value,
         crossType                  |-> crossType.value ], crossType.rest)

ZeroIndicativePriceQuantityMessage ==
    [ nanoseconds                |-> [i \in 1 .. 4 |-> 0],
      theoreticalOpeningQuantity |-> [i \in 1 .. 8 |-> 0],
      orderbook                  |-> [i \in 1 .. 4 |-> 0],
      bestBid                    |-> [i \in 1 .. 4 |-> 0],
      bestOffer                  |-> [i \in 1 .. 4 |-> 0],
      theoreticalOpeningPrice    |-> [i \in 1 .. 4 |-> 0],
      crossType                  |-> [i \in 1 .. 1 |-> 0] ]

(* Indicative Price Quantity Message at zero, then each field in turn at the values it is checked at *)
CheckedIndicativePriceQuantityMessage ==
    { ZeroIndicativePriceQuantityMessage }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.theoreticalOpeningQuantity = one] : one \in Sample(8) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.bestBid = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.bestOffer = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.theoreticalOpeningPrice = one] : one \in Sample(4) }
        \cup { [ZeroIndicativePriceQuantityMessage EXCEPT !.crossType = one] : one \in Sample(1) }

(***************************************************************************)
(* Orderbook Price Message: 14 bytes                                       *)
(***************************************************************************)

OrderbookPriceMessage ==
    [ nanoseconds          : Sample(4),
      orderbook            : Sample(4),
      price                : Sample(4),
      priceType            : Sample(1),
      orderbookPriceReason : Sample(1) ]

EncodeOrderbookPriceMessage(message) ==
    message.nanoseconds
        \o message.orderbook
        \o message.price
        \o message.priceType
        \o message.orderbookPriceReason

DecodeOrderbookPriceMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderbook == ReadBytes(nanoseconds.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET price == ReadBytes(orderbook.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET priceType == ReadBytes(price.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET orderbookPriceReason == ReadBytes(priceType.rest, 1) IN IF ~orderbookPriceReason.ok THEN Fail ELSE
    Ok([ nanoseconds          |-> nanoseconds.value,
         orderbook            |-> orderbook.value,
         price                |-> price.value,
         priceType            |-> priceType.value,
         orderbookPriceReason |-> orderbookPriceReason.value ], orderbookPriceReason.rest)

ZeroOrderbookPriceMessage ==
    [ nanoseconds          |-> [i \in 1 .. 4 |-> 0],
      orderbook            |-> [i \in 1 .. 4 |-> 0],
      price                |-> [i \in 1 .. 4 |-> 0],
      priceType            |-> [i \in 1 .. 1 |-> 0],
      orderbookPriceReason |-> [i \in 1 .. 1 |-> 0] ]

(* Orderbook Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderbookPriceMessage ==
    { ZeroOrderbookPriceMessage }
        \cup { [ZeroOrderbookPriceMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookPriceMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookPriceMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderbookPriceMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroOrderbookPriceMessage EXCEPT !.orderbookPriceReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Index Member Directory Message: 16 bytes                                *)
(***************************************************************************)

IndexMemberDirectoryMessage ==
    [ nanoseconds     : Sample(4),
      indexOrderbook  : Sample(4),
      memberOrderbook : Sample(4),
      weight          : Sample(4) ]

EncodeIndexMemberDirectoryMessage(message) ==
    message.nanoseconds
        \o message.indexOrderbook
        \o message.memberOrderbook
        \o message.weight

DecodeIndexMemberDirectoryMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET indexOrderbook == ReadBytes(nanoseconds.rest, 4) IN IF ~indexOrderbook.ok THEN Fail ELSE
    LET memberOrderbook == ReadBytes(indexOrderbook.rest, 4) IN IF ~memberOrderbook.ok THEN Fail ELSE
    LET weight == ReadBytes(memberOrderbook.rest, 4) IN IF ~weight.ok THEN Fail ELSE
    Ok([ nanoseconds     |-> nanoseconds.value,
         indexOrderbook  |-> indexOrderbook.value,
         memberOrderbook |-> memberOrderbook.value,
         weight          |-> weight.value ], weight.rest)

ZeroIndexMemberDirectoryMessage ==
    [ nanoseconds     |-> [i \in 1 .. 4 |-> 0],
      indexOrderbook  |-> [i \in 1 .. 4 |-> 0],
      memberOrderbook |-> [i \in 1 .. 4 |-> 0],
      weight          |-> [i \in 1 .. 4 |-> 0] ]

(* Index Member Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedIndexMemberDirectoryMessage ==
    { ZeroIndexMemberDirectoryMessage }
        \cup { [ZeroIndexMemberDirectoryMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroIndexMemberDirectoryMessage EXCEPT !.indexOrderbook = one] : one \in Sample(4) }
        \cup { [ZeroIndexMemberDirectoryMessage EXCEPT !.memberOrderbook = one] : one \in Sample(4) }
        \cup { [ZeroIndexMemberDirectoryMessage EXCEPT !.weight = one] : one \in Sample(4) }

(***************************************************************************)
(* Index Value Message: 16 bytes                                           *)
(***************************************************************************)

IndexValueMessage ==
    [ nanoseconds : Sample(4),
      orderbook   : Sample(4),
      value       : Sample(8) ]

EncodeIndexValueMessage(message) ==
    message.nanoseconds
        \o message.orderbook
        \o message.value

DecodeIndexValueMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderbook == ReadBytes(nanoseconds.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET value == ReadBytes(orderbook.rest, 8) IN IF ~value.ok THEN Fail ELSE
    Ok([ nanoseconds |-> nanoseconds.value,
         orderbook   |-> orderbook.value,
         value       |-> value.value ], value.rest)

ZeroIndexValueMessage ==
    [ nanoseconds |-> [i \in 1 .. 4 |-> 0],
      orderbook   |-> [i \in 1 .. 4 |-> 0],
      value       |-> [i \in 1 .. 8 |-> 0] ]

(* Index Value Message at zero, then each field in turn at the values it is checked at *)
CheckedIndexValueMessage ==
    { ZeroIndexValueMessage }
        \cup { [ZeroIndexValueMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroIndexValueMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroIndexValueMessage EXCEPT !.value = one] : one \in Sample(8) }

(***************************************************************************)
(* Best Bid Offer Message: 32 bytes                                        *)
(***************************************************************************)

BestBidOfferMessage ==
    [ nanoseconds   : Sample(4),
      orderbook     : Sample(4),
      bestBid       : Sample(4),
      bestBidSize   : Sample(8),
      bestOffer     : Sample(4),
      bestOfferSize : Sample(8) ]

EncodeBestBidOfferMessage(message) ==
    message.nanoseconds
        \o message.orderbook
        \o message.bestBid
        \o message.bestBidSize
        \o message.bestOffer
        \o message.bestOfferSize

DecodeBestBidOfferMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderbook == ReadBytes(nanoseconds.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET bestBid == ReadBytes(orderbook.rest, 4) IN IF ~bestBid.ok THEN Fail ELSE
    LET bestBidSize == ReadBytes(bestBid.rest, 8) IN IF ~bestBidSize.ok THEN Fail ELSE
    LET bestOffer == ReadBytes(bestBidSize.rest, 4) IN IF ~bestOffer.ok THEN Fail ELSE
    LET bestOfferSize == ReadBytes(bestOffer.rest, 8) IN IF ~bestOfferSize.ok THEN Fail ELSE
    Ok([ nanoseconds   |-> nanoseconds.value,
         orderbook     |-> orderbook.value,
         bestBid       |-> bestBid.value,
         bestBidSize   |-> bestBidSize.value,
         bestOffer     |-> bestOffer.value,
         bestOfferSize |-> bestOfferSize.value ], bestOfferSize.rest)

ZeroBestBidOfferMessage ==
    [ nanoseconds   |-> [i \in 1 .. 4 |-> 0],
      orderbook     |-> [i \in 1 .. 4 |-> 0],
      bestBid       |-> [i \in 1 .. 4 |-> 0],
      bestBidSize   |-> [i \in 1 .. 8 |-> 0],
      bestOffer     |-> [i \in 1 .. 4 |-> 0],
      bestOfferSize |-> [i \in 1 .. 8 |-> 0] ]

(* Best Bid Offer Message at zero, then each field in turn at the values it is checked at *)
CheckedBestBidOfferMessage ==
    { ZeroBestBidOfferMessage }
        \cup { [ZeroBestBidOfferMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOfferMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOfferMessage EXCEPT !.bestBid = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOfferMessage EXCEPT !.bestBidSize = one] : one \in Sample(8) }
        \cup { [ZeroBestBidOfferMessage EXCEPT !.bestOffer = one] : one \in Sample(4) }
        \cup { [ZeroBestBidOfferMessage EXCEPT !.bestOfferSize = one] : one \in Sample(8) }

(***************************************************************************)
(* News Message                                                            *)
(***************************************************************************)

NewsMessage ==
    [ nanoseconds  : Sample(4),
      orderbook    : Sample(4),
      newsId       : Sample(4),
      languageCode : Sample(2),
      title        : { text \in SampleBytes : \A at \in DOMAIN text : text[at] # 0 },
      reference    : { text \in SampleBytes : \A at \in DOMAIN text : text[at] # 0 },
      newsText     : { text \in SampleBytes : \A at \in DOMAIN text : text[at] # 0 } ]

EncodeNewsMessage(message) ==
    message.nanoseconds
        \o message.orderbook
        \o message.newsId
        \o message.languageCode
        \o message.title \o <<0>>
        \o message.reference \o <<0>>
        \o message.newsText \o <<0>>

DecodeNewsMessage(bytes) ==
    LET nanoseconds == ReadBytes(bytes, 4) IN IF ~nanoseconds.ok THEN Fail ELSE
    LET orderbook == ReadBytes(nanoseconds.rest, 4) IN IF ~orderbook.ok THEN Fail ELSE
    LET newsId == ReadBytes(orderbook.rest, 4) IN IF ~newsId.ok THEN Fail ELSE
    LET languageCode == ReadBytes(newsId.rest, 2) IN IF ~languageCode.ok THEN Fail ELSE
    LET title == ReadClosed(languageCode.rest, 0) IN IF ~title.ok THEN Fail ELSE
    LET reference == ReadClosed(title.rest, 0) IN IF ~reference.ok THEN Fail ELSE
    LET newsText == ReadClosed(reference.rest, 0) IN IF ~newsText.ok THEN Fail ELSE
    Ok([ nanoseconds  |-> nanoseconds.value,
         orderbook    |-> orderbook.value,
         newsId       |-> newsId.value,
         languageCode |-> languageCode.value,
         title        |-> title.value,
         reference    |-> reference.value,
         newsText     |-> newsText.value ], newsText.rest)

ZeroNewsMessage ==
    [ nanoseconds  |-> [i \in 1 .. 4 |-> 0],
      orderbook    |-> [i \in 1 .. 4 |-> 0],
      newsId       |-> [i \in 1 .. 4 |-> 0],
      languageCode |-> [i \in 1 .. 2 |-> 0],
      title        |-> << >>,
      reference    |-> << >>,
      newsText     |-> << >> ]

(* News Message at zero, then each field in turn at the values it is checked at *)
CheckedNewsMessage ==
    { ZeroNewsMessage }
        \cup { [ZeroNewsMessage EXCEPT !.nanoseconds = one] : one \in Sample(4) }
        \cup { [ZeroNewsMessage EXCEPT !.orderbook = one] : one \in Sample(4) }
        \cup { [ZeroNewsMessage EXCEPT !.newsId = one] : one \in Sample(4) }
        \cup { [ZeroNewsMessage EXCEPT !.languageCode = one] : one \in Sample(2) }
        \cup { [ZeroNewsMessage EXCEPT !.title = one] : one \in { text \in SampleBytes : \A at \in DOMAIN text : text[at] # 0 } }
        \cup { [ZeroNewsMessage EXCEPT !.reference = one] : one \in { text \in SampleBytes : \A at \in DOMAIN text : text[at] # 0 } }
        \cup { [ZeroNewsMessage EXCEPT !.newsText = one] : one \in { text \in SampleBytes : \A at \in DOMAIN text : text[at] # 0 } }

(***************************************************************************)
(* Sequenced Message, selected by Sequenced Message Type                   *)
(***************************************************************************)

TimestampSecondsMessageCode == 84  \* "T"
SystemEventMessageCode == 83  \* "S"
PriceTickSizeMessageCode == 76  \* "L"
QuantityTickSizeMessageCode == 77  \* "M"
OrderbookDirectoryMessageCode == 82  \* "R"
OrderbookTradingActionMessageCode == 72  \* "H"
AddOrderMessageCode == 65  \* "A"
OrderExecutedMessageCode == 69  \* "E"
OrderExecutedWithPriceMessageCode == 67  \* "C"
TradeMessageCode == 80  \* "P"
OrderDeleteMessageCode == 68  \* "D"
OrderReplaceMessageCode == 85  \* "U"
IndicativePriceQuantityMessageCode == 73  \* "I"
OrderbookPriceMessageCode == 88  \* "X"
IndexMemberDirectoryMessageCode == 89  \* "Y"
IndexValueMessageCode == 90  \* "Z"
BestBidOfferMessageCode == 81  \* "Q"
NewsMessageCode == 78  \* "N"

SequencedMessage ==
    [ tag : {TimestampSecondsMessageCode}, body : TimestampSecondsMessage ]
        \cup [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {PriceTickSizeMessageCode}, body : PriceTickSizeMessage ]
        \cup [ tag : {QuantityTickSizeMessageCode}, body : QuantityTickSizeMessage ]
        \cup [ tag : {OrderbookDirectoryMessageCode}, body : OrderbookDirectoryMessage ]
        \cup [ tag : {OrderbookTradingActionMessageCode}, body : OrderbookTradingActionMessage ]
        \cup [ tag : {AddOrderMessageCode}, body : AddOrderMessage ]
        \cup [ tag : {OrderExecutedMessageCode}, body : OrderExecutedMessage ]
        \cup [ tag : {OrderExecutedWithPriceMessageCode}, body : OrderExecutedWithPriceMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {OrderDeleteMessageCode}, body : OrderDeleteMessage ]
        \cup [ tag : {OrderReplaceMessageCode}, body : OrderReplaceMessage ]
        \cup [ tag : {IndicativePriceQuantityMessageCode}, body : IndicativePriceQuantityMessage ]
        \cup [ tag : {OrderbookPriceMessageCode}, body : OrderbookPriceMessage ]
        \cup [ tag : {IndexMemberDirectoryMessageCode}, body : IndexMemberDirectoryMessage ]
        \cup [ tag : {IndexValueMessageCode}, body : IndexValueMessage ]
        \cup [ tag : {BestBidOfferMessageCode}, body : BestBidOfferMessage ]
        \cup [ tag : {NewsMessageCode}, body : NewsMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = TimestampSecondsMessageCode -> EncodeTimestampSecondsMessage(message.body)
      [] message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = PriceTickSizeMessageCode -> EncodePriceTickSizeMessage(message.body)
      [] message.tag = QuantityTickSizeMessageCode -> EncodeQuantityTickSizeMessage(message.body)
      [] message.tag = OrderbookDirectoryMessageCode -> EncodeOrderbookDirectoryMessage(message.body)
      [] message.tag = OrderbookTradingActionMessageCode -> EncodeOrderbookTradingActionMessage(message.body)
      [] message.tag = AddOrderMessageCode -> EncodeAddOrderMessage(message.body)
      [] message.tag = OrderExecutedMessageCode -> EncodeOrderExecutedMessage(message.body)
      [] message.tag = OrderExecutedWithPriceMessageCode -> EncodeOrderExecutedWithPriceMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = OrderDeleteMessageCode -> EncodeOrderDeleteMessage(message.body)
      [] message.tag = OrderReplaceMessageCode -> EncodeOrderReplaceMessage(message.body)
      [] message.tag = IndicativePriceQuantityMessageCode -> EncodeIndicativePriceQuantityMessage(message.body)
      [] message.tag = OrderbookPriceMessageCode -> EncodeOrderbookPriceMessage(message.body)
      [] message.tag = IndexMemberDirectoryMessageCode -> EncodeIndexMemberDirectoryMessage(message.body)
      [] message.tag = IndexValueMessageCode -> EncodeIndexValueMessage(message.body)
      [] message.tag = BestBidOfferMessageCode -> EncodeBestBidOfferMessage(message.body)
      [] message.tag = NewsMessageCode -> EncodeNewsMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = TimestampSecondsMessageCode -> DecodeTimestampSecondsMessage(bytes)
              [] tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = PriceTickSizeMessageCode -> DecodePriceTickSizeMessage(bytes)
              [] tag = QuantityTickSizeMessageCode -> DecodeQuantityTickSizeMessage(bytes)
              [] tag = OrderbookDirectoryMessageCode -> DecodeOrderbookDirectoryMessage(bytes)
              [] tag = OrderbookTradingActionMessageCode -> DecodeOrderbookTradingActionMessage(bytes)
              [] tag = AddOrderMessageCode -> DecodeAddOrderMessage(bytes)
              [] tag = OrderExecutedMessageCode -> DecodeOrderExecutedMessage(bytes)
              [] tag = OrderExecutedWithPriceMessageCode -> DecodeOrderExecutedWithPriceMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = OrderDeleteMessageCode -> DecodeOrderDeleteMessage(bytes)
              [] tag = OrderReplaceMessageCode -> DecodeOrderReplaceMessage(bytes)
              [] tag = IndicativePriceQuantityMessageCode -> DecodeIndicativePriceQuantityMessage(bytes)
              [] tag = OrderbookPriceMessageCode -> DecodeOrderbookPriceMessage(bytes)
              [] tag = IndexMemberDirectoryMessageCode -> DecodeIndexMemberDirectoryMessage(bytes)
              [] tag = IndexValueMessageCode -> DecodeIndexValueMessage(bytes)
              [] tag = BestBidOfferMessageCode -> DecodeBestBidOfferMessage(bytes)
              [] tag = NewsMessageCode -> DecodeNewsMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> TimestampSecondsMessageCode, body |-> ZeroTimestampSecondsMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> TimestampSecondsMessageCode, body |-> one] : one \in CheckedTimestampSecondsMessage }
        \cup { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> PriceTickSizeMessageCode, body |-> one] : one \in CheckedPriceTickSizeMessage }
        \cup { [tag |-> QuantityTickSizeMessageCode, body |-> one] : one \in CheckedQuantityTickSizeMessage }
        \cup { [tag |-> OrderbookDirectoryMessageCode, body |-> one] : one \in CheckedOrderbookDirectoryMessage }
        \cup { [tag |-> OrderbookTradingActionMessageCode, body |-> one] : one \in CheckedOrderbookTradingActionMessage }
        \cup { [tag |-> AddOrderMessageCode, body |-> one] : one \in CheckedAddOrderMessage }
        \cup { [tag |-> OrderExecutedMessageCode, body |-> one] : one \in CheckedOrderExecutedMessage }
        \cup { [tag |-> OrderExecutedWithPriceMessageCode, body |-> one] : one \in CheckedOrderExecutedWithPriceMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> OrderDeleteMessageCode, body |-> one] : one \in CheckedOrderDeleteMessage }
        \cup { [tag |-> OrderReplaceMessageCode, body |-> one] : one \in CheckedOrderReplaceMessage }
        \cup { [tag |-> IndicativePriceQuantityMessageCode, body |-> one] : one \in CheckedIndicativePriceQuantityMessage }
        \cup { [tag |-> OrderbookPriceMessageCode, body |-> one] : one \in CheckedOrderbookPriceMessage }
        \cup { [tag |-> IndexMemberDirectoryMessageCode, body |-> one] : one \in CheckedIndexMemberDirectoryMessage }
        \cup { [tag |-> IndexValueMessageCode, body |-> one] : one \in CheckedIndexValueMessage }
        \cup { [tag |-> BestBidOfferMessageCode, body |-> one] : one \in CheckedBestBidOfferMessage }
        \cup { [tag |-> NewsMessageCode, body |-> one] : one \in CheckedNewsMessage }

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
ServerHeartbeatCode == 72  \* "H"
EndOfSessionCode == 90  \* "Z"

ServerPayload ==
    [ tag : {DebugPacketCode}, body : DebugPacket ]
        \cup [ tag : {LoginAcceptedPacketCode}, body : LoginAcceptedPacket ]
        \cup [ tag : {LoginRejectedPacketCode}, body : LoginRejectedPacket ]
        \cup [ tag : {SequencedDataPacketCode}, body : SequencedDataPacket ]
        \cup [ tag : {ServerHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {EndOfSessionCode}, body : {[empty |-> 0]} ]

EncodeServerPayload(message) ==
    CASE message.tag = DebugPacketCode -> EncodeDebugPacket(message.body)
      [] message.tag = LoginAcceptedPacketCode -> EncodeLoginAcceptedPacket(message.body)
      [] message.tag = LoginRejectedPacketCode -> EncodeLoginRejectedPacket(message.body)
      [] message.tag = SequencedDataPacketCode -> EncodeSequencedDataPacket(message.body)
      [] message.tag = ServerHeartbeatCode -> << >>
      [] message.tag = EndOfSessionCode -> << >>

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = DebugPacketCode -> DecodeDebugPacket(bytes)
              [] tag = LoginAcceptedPacketCode -> DecodeLoginAcceptedPacket(bytes)
              [] tag = LoginRejectedPacketCode -> DecodeLoginRejectedPacket(bytes)
              [] tag = SequencedDataPacketCode -> DecodeSequencedDataPacket(bytes)
              [] tag = ServerHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = EndOfSessionCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> DebugPacketCode, body |-> one] : one \in CheckedDebugPacket }
        \cup { [tag |-> LoginAcceptedPacketCode, body |-> one] : one \in CheckedLoginAcceptedPacket }
        \cup { [tag |-> LoginRejectedPacketCode, body |-> one] : one \in CheckedLoginRejectedPacket }
        \cup { [tag |-> SequencedDataPacketCode, body |-> one] : one \in CheckedSequencedDataPacket }
        \cup { [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] }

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
EndsSessionServerSoupBinTcpPacket(message) == message.serverPayload.tag \in {EndOfSessionCode}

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
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroServerSoupBinTcpPacket EXCEPT !.serverPayload = [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]] }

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

(* Every Timestamp Seconds Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimestampSecondsMessage ==
    \A message \in CheckedTimestampSecondsMessage :
        LET read == DecodeTimestampSecondsMessage(EncodeTimestampSecondsMessage(message))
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

(* Every Price Tick Size Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceTickSizeMessage ==
    \A message \in CheckedPriceTickSizeMessage :
        LET read == DecodePriceTickSizeMessage(EncodePriceTickSizeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quantity Tick Size Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuantityTickSizeMessage ==
    \A message \in CheckedQuantityTickSizeMessage :
        LET read == DecodeQuantityTickSizeMessage(EncodeQuantityTickSizeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orderbook Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookDirectoryMessage ==
    \A message \in CheckedOrderbookDirectoryMessage :
        LET read == DecodeOrderbookDirectoryMessage(EncodeOrderbookDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orderbook Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookTradingActionMessage ==
    \A message \in CheckedOrderbookTradingActionMessage :
        LET read == DecodeOrderbookTradingActionMessage(EncodeOrderbookTradingActionMessage(message))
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

(* Every Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMessage ==
    \A message \in CheckedTradeMessage :
        LET read == DecodeTradeMessage(EncodeTradeMessage(message))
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

(* Every Order Replace Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderReplaceMessage ==
    \A message \in CheckedOrderReplaceMessage :
        LET read == DecodeOrderReplaceMessage(EncodeOrderReplaceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indicative Price Quantity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicativePriceQuantityMessage ==
    \A message \in CheckedIndicativePriceQuantityMessage :
        LET read == DecodeIndicativePriceQuantityMessage(EncodeIndicativePriceQuantityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Orderbook Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderbookPriceMessage ==
    \A message \in CheckedOrderbookPriceMessage :
        LET read == DecodeOrderbookPriceMessage(EncodeOrderbookPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Index Member Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndexMemberDirectoryMessage ==
    \A message \in CheckedIndexMemberDirectoryMessage :
        LET read == DecodeIndexMemberDirectoryMessage(EncodeIndexMemberDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Index Value Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndexValueMessage ==
    \A message \in CheckedIndexValueMessage :
        LET read == DecodeIndexValueMessage(EncodeIndexValueMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Bid Offer Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestBidOfferMessage ==
    \A message \in CheckedBestBidOfferMessage :
        LET read == DecodeBestBidOfferMessage(EncodeBestBidOfferMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every News Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewsMessage ==
    \A message \in CheckedNewsMessage :
        LET read == DecodeNewsMessage(EncodeNewsMessage(message))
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
(* A byte of 0 would end what holds it, so it is written 128 further round *)
Placed(first, width) ==
    [index \in 1 .. width |->
        LET held == (first + index - 1) % 256
        IN  IF held \in {0} THEN (held + 128) % 256 ELSE held]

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

(* Timestamp Seconds Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimestampSecondsMessage ==
    << [ value |-> [ second |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Timestamp Seconds Message writes every byte where the model places it, and reads it from there *)
LayoutTimestampSecondsMessage ==
    \A at \in DOMAIN LaidTimestampSecondsMessage :
        LET laid == LaidTimestampSecondsMessage[at]
            read == DecodeTimestampSecondsMessage(laid.sent)
        IN  /\ EncodeTimestampSecondsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ nanoseconds       |-> Placed(1, 4),
                     group             |-> Placed(5, 20),
                     eventCode         |-> Placed(25, 1),
                     orderbookOptional |-> Placed(26, 4) ],
         sent  |-> Placed(1, 29) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Tick Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceTickSizeMessage ==
    << [ value |-> [ nanoseconds          |-> Placed(1, 4),
                     priceTickSizeTableId |-> Placed(5, 4),
                     priceTickSize        |-> Placed(9, 4),
                     priceStart           |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Price Tick Size Message writes every byte where the model places it, and reads it from there *)
LayoutPriceTickSizeMessage ==
    \A at \in DOMAIN LaidPriceTickSizeMessage :
        LET laid == LaidPriceTickSizeMessage[at]
            read == DecodePriceTickSizeMessage(laid.sent)
        IN  /\ EncodePriceTickSizeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quantity Tick Size Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuantityTickSizeMessage ==
    << [ value |-> [ nanoseconds             |-> Placed(1, 4),
                     quantityTickSizeTableId |-> Placed(5, 4),
                     quantityTickSize        |-> Placed(9, 8),
                     quantityStart           |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Quantity Tick Size Message writes every byte where the model places it, and reads it from there *)
LayoutQuantityTickSizeMessage ==
    \A at \in DOMAIN LaidQuantityTickSizeMessage :
        LET laid == LaidQuantityTickSizeMessage[at]
            read == DecodeQuantityTickSizeMessage(laid.sent)
        IN  /\ EncodeQuantityTickSizeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookDirectoryMessage ==
    << [ value |-> [ nanoseconds             |-> Placed(1, 4),
                     orderbook               |-> Placed(5, 4),
                     isin                    |-> Placed(9, 12),
                     secCode                 |-> Placed(21, 100),
                     currency                |-> Placed(121, 3),
                     group                   |-> Placed(124, 20),
                     minimumQuantity         |-> Placed(144, 8),
                     quantityTickSizeTableId |-> Placed(152, 4),
                     priceTickSizeTableId    |-> Placed(156, 4),
                     priceDecimals           |-> Placed(160, 4),
                     delistingOrMaturityDate |-> Placed(164, 4),
                     quotationBasis          |-> Placed(168, 10),
                     instrument              |-> Placed(178, 12),
                     underlyingOrderbook     |-> Placed(190, 4),
                     strikePrice             |-> Placed(194, 4),
                     strikeInterval          |-> Placed(198, 4),
                     strikePriceDecimal      |-> Placed(202, 4),
                     putCall                 |-> Placed(206, 1),
                     yieldDecimals           |-> Placed(207, 4),
                     openInterest            |-> Placed(211, 4) ],
         sent  |-> Placed(1, 214) ] >>

(* Orderbook Directory Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookDirectoryMessage ==
    \A at \in DOMAIN LaidOrderbookDirectoryMessage :
        LET laid == LaidOrderbookDirectoryMessage[at]
            read == DecodeOrderbookDirectoryMessage(laid.sent)
        IN  /\ EncodeOrderbookDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookTradingActionMessage ==
    << [ value |-> [ nanoseconds         |-> Placed(1, 4),
                     orderbook           |-> Placed(5, 4),
                     tradingState        |-> Placed(9, 1),
                     tradingActionReason |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Orderbook Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookTradingActionMessage ==
    \A at \in DOMAIN LaidOrderbookTradingActionMessage :
        LET laid == LaidOrderbookTradingActionMessage[at]
            read == DecodeOrderbookTradingActionMessage(laid.sent)
        IN  /\ EncodeOrderbookTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Add Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAddOrderMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     orderNumber |-> Placed(5, 8),
                     side        |-> Placed(13, 1),
                     quantity    |-> Placed(14, 8),
                     orderbook   |-> Placed(22, 4),
                     price       |-> Placed(26, 4),
                     yield       |-> Placed(30, 4) ],
         sent  |-> Placed(1, 33) ] >>

(* Add Order Message writes every byte where the model places it, and reads it from there *)
LayoutAddOrderMessage ==
    \A at \in DOMAIN LaidAddOrderMessage :
        LET laid == LaidAddOrderMessage[at]
            read == DecodeAddOrderMessage(laid.sent)
        IN  /\ EncodeAddOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutedMessage ==
    << [ value |-> [ nanoseconds      |-> Placed(1, 4),
                     orderNumber      |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 8),
                     matchNumber      |-> Placed(21, 8),
                     tradeIndicator   |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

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
    << [ value |-> [ nanoseconds      |-> Placed(1, 4),
                     orderNumber      |-> Placed(5, 8),
                     executedQuantity |-> Placed(13, 8),
                     matchNumber      |-> Placed(21, 8),
                     tradeIndicator   |-> Placed(29, 1),
                     printable        |-> Placed(30, 1),
                     executionPrice   |-> Placed(31, 4),
                     executionYield   |-> Placed(35, 4) ],
         sent  |-> Placed(1, 38) ] >>

(* Order Executed With Price Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutedWithPriceMessage ==
    \A at \in DOMAIN LaidOrderExecutedWithPriceMessage :
        LET laid == LaidOrderExecutedWithPriceMessage[at]
            read == DecodeOrderExecutedWithPriceMessage(laid.sent)
        IN  /\ EncodeOrderExecutedWithPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ nanoseconds      |-> Placed(1, 4),
                     executedQuantity |-> Placed(5, 8),
                     orderbook        |-> Placed(13, 4),
                     printable        |-> Placed(17, 1),
                     executionPrice   |-> Placed(18, 4),
                     matchNumber      |-> Placed(22, 8),
                     tradeIndicator   |-> Placed(30, 1),
                     executionYield   |-> Placed(31, 4) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Delete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderDeleteMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     orderNumber |-> Placed(5, 8) ],
         sent  |-> Placed(1, 12) ] >>

(* Order Delete Message writes every byte where the model places it, and reads it from there *)
LayoutOrderDeleteMessage ==
    \A at \in DOMAIN LaidOrderDeleteMessage :
        LET laid == LaidOrderDeleteMessage[at]
            read == DecodeOrderDeleteMessage(laid.sent)
        IN  /\ EncodeOrderDeleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Replace Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderReplaceMessage ==
    << [ value |-> [ nanoseconds         |-> Placed(1, 4),
                     originalOrderNumber |-> Placed(5, 8),
                     newOrderNumber      |-> Placed(13, 8),
                     quantity            |-> Placed(21, 8),
                     price               |-> Placed(29, 4),
                     yield               |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Order Replace Message writes every byte where the model places it, and reads it from there *)
LayoutOrderReplaceMessage ==
    \A at \in DOMAIN LaidOrderReplaceMessage :
        LET laid == LaidOrderReplaceMessage[at]
            read == DecodeOrderReplaceMessage(laid.sent)
        IN  /\ EncodeOrderReplaceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indicative Price Quantity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicativePriceQuantityMessage ==
    << [ value |-> [ nanoseconds                |-> Placed(1, 4),
                     theoreticalOpeningQuantity |-> Placed(5, 8),
                     orderbook                  |-> Placed(13, 4),
                     bestBid                    |-> Placed(17, 4),
                     bestOffer                  |-> Placed(21, 4),
                     theoreticalOpeningPrice    |-> Placed(25, 4),
                     crossType                  |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

(* Indicative Price Quantity Message writes every byte where the model places it, and reads it from there *)
LayoutIndicativePriceQuantityMessage ==
    \A at \in DOMAIN LaidIndicativePriceQuantityMessage :
        LET laid == LaidIndicativePriceQuantityMessage[at]
            read == DecodeIndicativePriceQuantityMessage(laid.sent)
        IN  /\ EncodeIndicativePriceQuantityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Orderbook Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderbookPriceMessage ==
    << [ value |-> [ nanoseconds          |-> Placed(1, 4),
                     orderbook            |-> Placed(5, 4),
                     price                |-> Placed(9, 4),
                     priceType            |-> Placed(13, 1),
                     orderbookPriceReason |-> Placed(14, 1) ],
         sent  |-> Placed(1, 14) ] >>

(* Orderbook Price Message writes every byte where the model places it, and reads it from there *)
LayoutOrderbookPriceMessage ==
    \A at \in DOMAIN LaidOrderbookPriceMessage :
        LET laid == LaidOrderbookPriceMessage[at]
            read == DecodeOrderbookPriceMessage(laid.sent)
        IN  /\ EncodeOrderbookPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Index Member Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndexMemberDirectoryMessage ==
    << [ value |-> [ nanoseconds     |-> Placed(1, 4),
                     indexOrderbook  |-> Placed(5, 4),
                     memberOrderbook |-> Placed(9, 4),
                     weight          |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Index Member Directory Message writes every byte where the model places it, and reads it from there *)
LayoutIndexMemberDirectoryMessage ==
    \A at \in DOMAIN LaidIndexMemberDirectoryMessage :
        LET laid == LaidIndexMemberDirectoryMessage[at]
            read == DecodeIndexMemberDirectoryMessage(laid.sent)
        IN  /\ EncodeIndexMemberDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Index Value Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIndexValueMessage ==
    << [ value |-> [ nanoseconds |-> Placed(1, 4),
                     orderbook   |-> Placed(5, 4),
                     value       |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Index Value Message writes every byte where the model places it, and reads it from there *)
LayoutIndexValueMessage ==
    \A at \in DOMAIN LaidIndexValueMessage :
        LET laid == LaidIndexValueMessage[at]
            read == DecodeIndexValueMessage(laid.sent)
        IN  /\ EncodeIndexValueMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Bid Offer Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestBidOfferMessage ==
    << [ value |-> [ nanoseconds   |-> Placed(1, 4),
                     orderbook     |-> Placed(5, 4),
                     bestBid       |-> Placed(9, 4),
                     bestBidSize   |-> Placed(13, 8),
                     bestOffer     |-> Placed(21, 4),
                     bestOfferSize |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Best Bid Offer Message writes every byte where the model places it, and reads it from there *)
LayoutBestBidOfferMessage ==
    \A at \in DOMAIN LaidBestBidOfferMessage :
        LET laid == LaidBestBidOfferMessage[at]
            read == DecodeBestBidOfferMessage(laid.sent)
        IN  /\ EncodeBestBidOfferMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsMessage ==
    << [ value |-> [ nanoseconds  |-> Placed(1, 4),
                     orderbook    |-> Placed(5, 4),
                     newsId       |-> Placed(9, 4),
                     languageCode |-> Placed(13, 2),
                     title        |-> Placed(15, 3),
                     reference    |-> Placed(19, 3),
                     newsText     |-> Placed(23, 3) ],
         sent  |-> Placed(1, 17) \o <<0>> \o Placed(19, 3) \o <<0>> \o Placed(23, 3) \o <<0>> ] >>

(* News Message writes every byte where the model places it, and reads it from there *)
LayoutNewsMessage ==
    \A at \in DOMAIN LaidNewsMessage :
        LET laid == LaidNewsMessage[at]
            read == DecodeNewsMessage(laid.sent)
        IN  /\ EncodeNewsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedDataPacket ==
    << [ value |-> [ sequencedMessage |-> [tag |-> TimestampSecondsMessageCode, body |-> LaidTimestampSecondsMessage[1].value] ],
         sent  |-> <<84>> \o LaidTimestampSecondsMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> PriceTickSizeMessageCode, body |-> LaidPriceTickSizeMessage[1].value] ],
         sent  |-> <<76>> \o LaidPriceTickSizeMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> QuantityTickSizeMessageCode, body |-> LaidQuantityTickSizeMessage[1].value] ],
         sent  |-> <<77>> \o LaidQuantityTickSizeMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderbookDirectoryMessageCode, body |-> LaidOrderbookDirectoryMessage[1].value] ],
         sent  |-> <<82>> \o LaidOrderbookDirectoryMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderbookTradingActionMessageCode, body |-> LaidOrderbookTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidOrderbookTradingActionMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AddOrderMessageCode, body |-> LaidAddOrderMessage[1].value] ],
         sent  |-> <<65>> \o LaidAddOrderMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderExecutedMessageCode, body |-> LaidOrderExecutedMessage[1].value] ],
         sent  |-> <<69>> \o LaidOrderExecutedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderExecutedWithPriceMessageCode, body |-> LaidOrderExecutedWithPriceMessage[1].value] ],
         sent  |-> <<67>> \o LaidOrderExecutedWithPriceMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ],
         sent  |-> <<80>> \o LaidTradeMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderDeleteMessageCode, body |-> LaidOrderDeleteMessage[1].value] ],
         sent  |-> <<68>> \o LaidOrderDeleteMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderReplaceMessageCode, body |-> LaidOrderReplaceMessage[1].value] ],
         sent  |-> <<85>> \o LaidOrderReplaceMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> IndicativePriceQuantityMessageCode, body |-> LaidIndicativePriceQuantityMessage[1].value] ],
         sent  |-> <<73>> \o LaidIndicativePriceQuantityMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderbookPriceMessageCode, body |-> LaidOrderbookPriceMessage[1].value] ],
         sent  |-> <<88>> \o LaidOrderbookPriceMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> IndexMemberDirectoryMessageCode, body |-> LaidIndexMemberDirectoryMessage[1].value] ],
         sent  |-> <<89>> \o LaidIndexMemberDirectoryMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> IndexValueMessageCode, body |-> LaidIndexValueMessage[1].value] ],
         sent  |-> <<90>> \o LaidIndexValueMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BestBidOfferMessageCode, body |-> LaidBestBidOfferMessage[1].value] ],
         sent  |-> <<81>> \o LaidBestBidOfferMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> NewsMessageCode, body |-> LaidNewsMessage[1].value] ],
         sent  |-> <<78>> \o LaidNewsMessage[1].sent ] >>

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
       [ value |-> [ serverPayload |-> [tag |-> ServerHeartbeatCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 1, 72>> ],
       [ value |-> [ serverPayload |-> [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] ],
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

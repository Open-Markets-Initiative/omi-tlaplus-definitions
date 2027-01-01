---------------- MODULE NsmEquities_Orders_v4_2_2018_Server ----------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Orders v4.2.2018                                               *)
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
(* System Event Message: 9 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ timestamp : Sample(8),
      eventCode : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.timestamp
        \o message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ timestamp |-> timestamp.value,
         eventCode |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ timestamp |-> [i \in 1 .. 8 |-> 0],
      eventCode |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Accepted Message: 65 bytes                                              *)
(***************************************************************************)

AcceptedMessage ==
    [ timestamp                   : Sample(8),
      orderToken                  : Sample(14),
      buySellIndicator            : Sample(1),
      shares                      : Sample(4),
      stock                       : Sample(8),
      price                       : Sample(4),
      timeInForce                 : Sample(4),
      firm                        : Sample(4),
      display                     : Sample(1),
      orderReferenceNumber        : Sample(8),
      capacity                    : Sample(1),
      intermarketSweepEligibility : Sample(1),
      minimumQuantity             : Sample(4),
      crossType                   : Sample(1),
      orderState                  : Sample(1),
      bboWeightIndicator          : Sample(1) ]

EncodeAcceptedMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.buySellIndicator
        \o message.shares
        \o message.stock
        \o message.price
        \o message.timeInForce
        \o message.firm
        \o message.display
        \o message.orderReferenceNumber
        \o message.capacity
        \o message.intermarketSweepEligibility
        \o message.minimumQuantity
        \o message.crossType
        \o message.orderState
        \o message.bboWeightIndicator

DecodeAcceptedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(orderToken.rest, 1) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET shares == ReadBytes(buySellIndicator.rest, 4) IN IF ~shares.ok THEN Fail ELSE
    LET stock == ReadBytes(shares.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET price == ReadBytes(stock.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 4) IN IF ~timeInForce.ok THEN Fail ELSE
    LET firm == ReadBytes(timeInForce.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET display == ReadBytes(firm.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(display.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET capacity == ReadBytes(orderReferenceNumber.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET intermarketSweepEligibility == ReadBytes(capacity.rest, 1) IN IF ~intermarketSweepEligibility.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(intermarketSweepEligibility.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET crossType == ReadBytes(minimumQuantity.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET orderState == ReadBytes(crossType.rest, 1) IN IF ~orderState.ok THEN Fail ELSE
    LET bboWeightIndicator == ReadBytes(orderState.rest, 1) IN IF ~bboWeightIndicator.ok THEN Fail ELSE
    Ok([ timestamp                   |-> timestamp.value,
         orderToken                  |-> orderToken.value,
         buySellIndicator            |-> buySellIndicator.value,
         shares                      |-> shares.value,
         stock                       |-> stock.value,
         price                       |-> price.value,
         timeInForce                 |-> timeInForce.value,
         firm                        |-> firm.value,
         display                     |-> display.value,
         orderReferenceNumber        |-> orderReferenceNumber.value,
         capacity                    |-> capacity.value,
         intermarketSweepEligibility |-> intermarketSweepEligibility.value,
         minimumQuantity             |-> minimumQuantity.value,
         crossType                   |-> crossType.value,
         orderState                  |-> orderState.value,
         bboWeightIndicator          |-> bboWeightIndicator.value ], bboWeightIndicator.rest)

ZeroAcceptedMessage ==
    [ timestamp                   |-> [i \in 1 .. 8 |-> 0],
      orderToken                  |-> [i \in 1 .. 14 |-> 0],
      buySellIndicator            |-> [i \in 1 .. 1 |-> 0],
      shares                      |-> [i \in 1 .. 4 |-> 0],
      stock                       |-> [i \in 1 .. 8 |-> 0],
      price                       |-> [i \in 1 .. 4 |-> 0],
      timeInForce                 |-> [i \in 1 .. 4 |-> 0],
      firm                        |-> [i \in 1 .. 4 |-> 0],
      display                     |-> [i \in 1 .. 1 |-> 0],
      orderReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      capacity                    |-> [i \in 1 .. 1 |-> 0],
      intermarketSweepEligibility |-> [i \in 1 .. 1 |-> 0],
      minimumQuantity             |-> [i \in 1 .. 4 |-> 0],
      crossType                   |-> [i \in 1 .. 1 |-> 0],
      orderState                  |-> [i \in 1 .. 1 |-> 0],
      bboWeightIndicator          |-> [i \in 1 .. 1 |-> 0] ]

(* Accepted Message at zero, then each field in turn at the values it is checked at *)
CheckedAcceptedMessage ==
    { ZeroAcceptedMessage }
        \cup { [ZeroAcceptedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAcceptedMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroAcceptedMessage EXCEPT !.buySellIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedMessage EXCEPT !.shares = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroAcceptedMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedMessage EXCEPT !.timeInForce = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroAcceptedMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedMessage EXCEPT !.intermarketSweepEligibility = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedMessage EXCEPT !.orderState = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedMessage EXCEPT !.bboWeightIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Replaced Message: 79 bytes                                              *)
(***************************************************************************)

ReplacedMessage ==
    [ timestamp                   : Sample(8),
      replacementOrderToken       : Sample(14),
      buySellIndicator            : Sample(1),
      shares                      : Sample(4),
      stock                       : Sample(8),
      price                       : Sample(4),
      timeInForce                 : Sample(4),
      firm                        : Sample(4),
      display                     : Sample(1),
      orderReferenceNumber        : Sample(8),
      capacity                    : Sample(1),
      intermarketSweepEligibility : Sample(1),
      minimumQuantity             : Sample(4),
      crossType                   : Sample(1),
      orderState                  : Sample(1),
      previousOrderToken          : Sample(14),
      bboWeightIndicator          : Sample(1) ]

EncodeReplacedMessage(message) ==
    message.timestamp
        \o message.replacementOrderToken
        \o message.buySellIndicator
        \o message.shares
        \o message.stock
        \o message.price
        \o message.timeInForce
        \o message.firm
        \o message.display
        \o message.orderReferenceNumber
        \o message.capacity
        \o message.intermarketSweepEligibility
        \o message.minimumQuantity
        \o message.crossType
        \o message.orderState
        \o message.previousOrderToken
        \o message.bboWeightIndicator

DecodeReplacedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET replacementOrderToken == ReadBytes(timestamp.rest, 14) IN IF ~replacementOrderToken.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(replacementOrderToken.rest, 1) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET shares == ReadBytes(buySellIndicator.rest, 4) IN IF ~shares.ok THEN Fail ELSE
    LET stock == ReadBytes(shares.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET price == ReadBytes(stock.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 4) IN IF ~timeInForce.ok THEN Fail ELSE
    LET firm == ReadBytes(timeInForce.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET display == ReadBytes(firm.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(display.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET capacity == ReadBytes(orderReferenceNumber.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET intermarketSweepEligibility == ReadBytes(capacity.rest, 1) IN IF ~intermarketSweepEligibility.ok THEN Fail ELSE
    LET minimumQuantity == ReadBytes(intermarketSweepEligibility.rest, 4) IN IF ~minimumQuantity.ok THEN Fail ELSE
    LET crossType == ReadBytes(minimumQuantity.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET orderState == ReadBytes(crossType.rest, 1) IN IF ~orderState.ok THEN Fail ELSE
    LET previousOrderToken == ReadBytes(orderState.rest, 14) IN IF ~previousOrderToken.ok THEN Fail ELSE
    LET bboWeightIndicator == ReadBytes(previousOrderToken.rest, 1) IN IF ~bboWeightIndicator.ok THEN Fail ELSE
    Ok([ timestamp                   |-> timestamp.value,
         replacementOrderToken       |-> replacementOrderToken.value,
         buySellIndicator            |-> buySellIndicator.value,
         shares                      |-> shares.value,
         stock                       |-> stock.value,
         price                       |-> price.value,
         timeInForce                 |-> timeInForce.value,
         firm                        |-> firm.value,
         display                     |-> display.value,
         orderReferenceNumber        |-> orderReferenceNumber.value,
         capacity                    |-> capacity.value,
         intermarketSweepEligibility |-> intermarketSweepEligibility.value,
         minimumQuantity             |-> minimumQuantity.value,
         crossType                   |-> crossType.value,
         orderState                  |-> orderState.value,
         previousOrderToken          |-> previousOrderToken.value,
         bboWeightIndicator          |-> bboWeightIndicator.value ], bboWeightIndicator.rest)

ZeroReplacedMessage ==
    [ timestamp                   |-> [i \in 1 .. 8 |-> 0],
      replacementOrderToken       |-> [i \in 1 .. 14 |-> 0],
      buySellIndicator            |-> [i \in 1 .. 1 |-> 0],
      shares                      |-> [i \in 1 .. 4 |-> 0],
      stock                       |-> [i \in 1 .. 8 |-> 0],
      price                       |-> [i \in 1 .. 4 |-> 0],
      timeInForce                 |-> [i \in 1 .. 4 |-> 0],
      firm                        |-> [i \in 1 .. 4 |-> 0],
      display                     |-> [i \in 1 .. 1 |-> 0],
      orderReferenceNumber        |-> [i \in 1 .. 8 |-> 0],
      capacity                    |-> [i \in 1 .. 1 |-> 0],
      intermarketSweepEligibility |-> [i \in 1 .. 1 |-> 0],
      minimumQuantity             |-> [i \in 1 .. 4 |-> 0],
      crossType                   |-> [i \in 1 .. 1 |-> 0],
      orderState                  |-> [i \in 1 .. 1 |-> 0],
      previousOrderToken          |-> [i \in 1 .. 14 |-> 0],
      bboWeightIndicator          |-> [i \in 1 .. 1 |-> 0] ]

(* Replaced Message at zero, then each field in turn at the values it is checked at *)
CheckedReplacedMessage ==
    { ZeroReplacedMessage }
        \cup { [ZeroReplacedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroReplacedMessage EXCEPT !.replacementOrderToken = one] : one \in Sample(14) }
        \cup { [ZeroReplacedMessage EXCEPT !.buySellIndicator = one] : one \in Sample(1) }
        \cup { [ZeroReplacedMessage EXCEPT !.shares = one] : one \in Sample(4) }
        \cup { [ZeroReplacedMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroReplacedMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroReplacedMessage EXCEPT !.timeInForce = one] : one \in Sample(4) }
        \cup { [ZeroReplacedMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroReplacedMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroReplacedMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroReplacedMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroReplacedMessage EXCEPT !.intermarketSweepEligibility = one] : one \in Sample(1) }
        \cup { [ZeroReplacedMessage EXCEPT !.minimumQuantity = one] : one \in Sample(4) }
        \cup { [ZeroReplacedMessage EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroReplacedMessage EXCEPT !.orderState = one] : one \in Sample(1) }
        \cup { [ZeroReplacedMessage EXCEPT !.previousOrderToken = one] : one \in Sample(14) }
        \cup { [ZeroReplacedMessage EXCEPT !.bboWeightIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Canceled Message: 27 bytes                                              *)
(***************************************************************************)

CanceledMessage ==
    [ timestamp         : Sample(8),
      orderToken        : Sample(14),
      decrementShares   : Sample(4),
      cancelOrderReason : Sample(1) ]

EncodeCanceledMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.decrementShares
        \o message.cancelOrderReason

DecodeCanceledMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET decrementShares == ReadBytes(orderToken.rest, 4) IN IF ~decrementShares.ok THEN Fail ELSE
    LET cancelOrderReason == ReadBytes(decrementShares.rest, 1) IN IF ~cancelOrderReason.ok THEN Fail ELSE
    Ok([ timestamp         |-> timestamp.value,
         orderToken        |-> orderToken.value,
         decrementShares   |-> decrementShares.value,
         cancelOrderReason |-> cancelOrderReason.value ], cancelOrderReason.rest)

ZeroCanceledMessage ==
    [ timestamp         |-> [i \in 1 .. 8 |-> 0],
      orderToken        |-> [i \in 1 .. 14 |-> 0],
      decrementShares   |-> [i \in 1 .. 4 |-> 0],
      cancelOrderReason |-> [i \in 1 .. 1 |-> 0] ]

(* Canceled Message at zero, then each field in turn at the values it is checked at *)
CheckedCanceledMessage ==
    { ZeroCanceledMessage }
        \cup { [ZeroCanceledMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroCanceledMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroCanceledMessage EXCEPT !.decrementShares = one] : one \in Sample(4) }
        \cup { [ZeroCanceledMessage EXCEPT !.cancelOrderReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Aiq Cancelled Message: 36 bytes                                         *)
(***************************************************************************)

AiqCancelledMessage ==
    [ timestamp                    : Sample(8),
      orderToken                   : Sample(14),
      decrementShares              : Sample(4),
      cancelOrderReason            : Sample(1),
      quantityPreventedFromTrading : Sample(4),
      executionPrice               : Sample(4),
      liquidityFlag                : Sample(1) ]

EncodeAiqCancelledMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.decrementShares
        \o message.cancelOrderReason
        \o message.quantityPreventedFromTrading
        \o message.executionPrice
        \o message.liquidityFlag

DecodeAiqCancelledMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET decrementShares == ReadBytes(orderToken.rest, 4) IN IF ~decrementShares.ok THEN Fail ELSE
    LET cancelOrderReason == ReadBytes(decrementShares.rest, 1) IN IF ~cancelOrderReason.ok THEN Fail ELSE
    LET quantityPreventedFromTrading == ReadBytes(cancelOrderReason.rest, 4) IN IF ~quantityPreventedFromTrading.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(quantityPreventedFromTrading.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionPrice.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    Ok([ timestamp                    |-> timestamp.value,
         orderToken                   |-> orderToken.value,
         decrementShares              |-> decrementShares.value,
         cancelOrderReason            |-> cancelOrderReason.value,
         quantityPreventedFromTrading |-> quantityPreventedFromTrading.value,
         executionPrice               |-> executionPrice.value,
         liquidityFlag                |-> liquidityFlag.value ], liquidityFlag.rest)

ZeroAiqCancelledMessage ==
    [ timestamp                    |-> [i \in 1 .. 8 |-> 0],
      orderToken                   |-> [i \in 1 .. 14 |-> 0],
      decrementShares              |-> [i \in 1 .. 4 |-> 0],
      cancelOrderReason            |-> [i \in 1 .. 1 |-> 0],
      quantityPreventedFromTrading |-> [i \in 1 .. 4 |-> 0],
      executionPrice               |-> [i \in 1 .. 4 |-> 0],
      liquidityFlag                |-> [i \in 1 .. 1 |-> 0] ]

(* Aiq Cancelled Message at zero, then each field in turn at the values it is checked at *)
CheckedAiqCancelledMessage ==
    { ZeroAiqCancelledMessage }
        \cup { [ZeroAiqCancelledMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAiqCancelledMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroAiqCancelledMessage EXCEPT !.decrementShares = one] : one \in Sample(4) }
        \cup { [ZeroAiqCancelledMessage EXCEPT !.cancelOrderReason = one] : one \in Sample(1) }
        \cup { [ZeroAiqCancelledMessage EXCEPT !.quantityPreventedFromTrading = one] : one \in Sample(4) }
        \cup { [ZeroAiqCancelledMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroAiqCancelledMessage EXCEPT !.liquidityFlag = one] : one \in Sample(1) }

(***************************************************************************)
(* Executed Message: 39 bytes                                              *)
(***************************************************************************)

ExecutedMessage ==
    [ timestamp      : Sample(8),
      orderToken     : Sample(14),
      executedShares : Sample(4),
      executionPrice : Sample(4),
      liquidityFlag  : Sample(1),
      matchNumber    : Sample(8) ]

EncodeExecutedMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.executedShares
        \o message.executionPrice
        \o message.liquidityFlag
        \o message.matchNumber

DecodeExecutedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET executedShares == ReadBytes(orderToken.rest, 4) IN IF ~executedShares.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(executedShares.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionPrice.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(liquidityFlag.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         orderToken     |-> orderToken.value,
         executedShares |-> executedShares.value,
         executionPrice |-> executionPrice.value,
         liquidityFlag  |-> liquidityFlag.value,
         matchNumber    |-> matchNumber.value ], matchNumber.rest)

ZeroExecutedMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      orderToken     |-> [i \in 1 .. 14 |-> 0],
      executedShares |-> [i \in 1 .. 4 |-> 0],
      executionPrice |-> [i \in 1 .. 4 |-> 0],
      liquidityFlag  |-> [i \in 1 .. 1 |-> 0],
      matchNumber    |-> [i \in 1 .. 8 |-> 0] ]

(* Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutedMessage ==
    { ZeroExecutedMessage }
        \cup { [ZeroExecutedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroExecutedMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroExecutedMessage EXCEPT !.executedShares = one] : one \in Sample(4) }
        \cup { [ZeroExecutedMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroExecutedMessage EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Broken Trade Message: 31 bytes                                          *)
(***************************************************************************)

BrokenTradeMessage ==
    [ timestamp         : Sample(8),
      orderToken        : Sample(14),
      matchNumber       : Sample(8),
      brokenTradeReason : Sample(1) ]

EncodeBrokenTradeMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.matchNumber
        \o message.brokenTradeReason

DecodeBrokenTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(orderToken.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET brokenTradeReason == ReadBytes(matchNumber.rest, 1) IN IF ~brokenTradeReason.ok THEN Fail ELSE
    Ok([ timestamp         |-> timestamp.value,
         orderToken        |-> orderToken.value,
         matchNumber       |-> matchNumber.value,
         brokenTradeReason |-> brokenTradeReason.value ], brokenTradeReason.rest)

ZeroBrokenTradeMessage ==
    [ timestamp         |-> [i \in 1 .. 8 |-> 0],
      orderToken        |-> [i \in 1 .. 14 |-> 0],
      matchNumber       |-> [i \in 1 .. 8 |-> 0],
      brokenTradeReason |-> [i \in 1 .. 1 |-> 0] ]

(* Broken Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeMessage ==
    { ZeroBrokenTradeMessage }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.brokenTradeReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Executed With Reference Price Message: 44 bytes                         *)
(***************************************************************************)

ExecutedWithReferencePriceMessage ==
    [ timestamp          : Sample(8),
      orderToken         : Sample(14),
      executedShares     : Sample(4),
      executionPrice     : Sample(4),
      liquidityFlag      : Sample(1),
      matchNumber        : Sample(8),
      referencePrice     : Sample(4),
      referencePriceType : Sample(1) ]

EncodeExecutedWithReferencePriceMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.executedShares
        \o message.executionPrice
        \o message.liquidityFlag
        \o message.matchNumber
        \o message.referencePrice
        \o message.referencePriceType

DecodeExecutedWithReferencePriceMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET executedShares == ReadBytes(orderToken.rest, 4) IN IF ~executedShares.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(executedShares.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionPrice.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(liquidityFlag.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(matchNumber.rest, 4) IN IF ~referencePrice.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(referencePrice.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ timestamp          |-> timestamp.value,
         orderToken         |-> orderToken.value,
         executedShares     |-> executedShares.value,
         executionPrice     |-> executionPrice.value,
         liquidityFlag      |-> liquidityFlag.value,
         matchNumber        |-> matchNumber.value,
         referencePrice     |-> referencePrice.value,
         referencePriceType |-> referencePriceType.value ], referencePriceType.rest)

ZeroExecutedWithReferencePriceMessage ==
    [ timestamp          |-> [i \in 1 .. 8 |-> 0],
      orderToken         |-> [i \in 1 .. 14 |-> 0],
      executedShares     |-> [i \in 1 .. 4 |-> 0],
      executionPrice     |-> [i \in 1 .. 4 |-> 0],
      liquidityFlag      |-> [i \in 1 .. 1 |-> 0],
      matchNumber        |-> [i \in 1 .. 8 |-> 0],
      referencePrice     |-> [i \in 1 .. 4 |-> 0],
      referencePriceType |-> [i \in 1 .. 1 |-> 0] ]

(* Executed With Reference Price Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutedWithReferencePriceMessage ==
    { ZeroExecutedWithReferencePriceMessage }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.executedShares = one] : one \in Sample(4) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.referencePrice = one] : one \in Sample(4) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Correction Message: 40 bytes                                      *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ timestamp      : Sample(8),
      orderToken     : Sample(14),
      executedShares : Sample(4),
      executionPrice : Sample(4),
      liquidityFlag  : Sample(1),
      matchNumber    : Sample(8),
      reason         : Sample(1) ]

EncodeTradeCorrectionMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.executedShares
        \o message.executionPrice
        \o message.liquidityFlag
        \o message.matchNumber
        \o message.reason

DecodeTradeCorrectionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET executedShares == ReadBytes(orderToken.rest, 4) IN IF ~executedShares.ok THEN Fail ELSE
    LET executionPrice == ReadBytes(executedShares.rest, 4) IN IF ~executionPrice.ok THEN Fail ELSE
    LET liquidityFlag == ReadBytes(executionPrice.rest, 1) IN IF ~liquidityFlag.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(liquidityFlag.rest, 8) IN IF ~matchNumber.ok THEN Fail ELSE
    LET reason == ReadBytes(matchNumber.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         orderToken     |-> orderToken.value,
         executedShares |-> executedShares.value,
         executionPrice |-> executionPrice.value,
         liquidityFlag  |-> liquidityFlag.value,
         matchNumber    |-> matchNumber.value,
         reason         |-> reason.value ], reason.rest)

ZeroTradeCorrectionMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      orderToken     |-> [i \in 1 .. 14 |-> 0],
      executedShares |-> [i \in 1 .. 4 |-> 0],
      executionPrice |-> [i \in 1 .. 4 |-> 0],
      liquidityFlag  |-> [i \in 1 .. 1 |-> 0],
      matchNumber    |-> [i \in 1 .. 8 |-> 0],
      reason         |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.executedShares = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.executionPrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.liquidityFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.matchNumber = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Rejected Order Message: 23 bytes                                        *)
(***************************************************************************)

RejectedOrderMessage ==
    [ timestamp           : Sample(8),
      orderToken          : Sample(14),
      rejectedOrderReason : Sample(1) ]

EncodeRejectedOrderMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.rejectedOrderReason

DecodeRejectedOrderMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET rejectedOrderReason == ReadBytes(orderToken.rest, 1) IN IF ~rejectedOrderReason.ok THEN Fail ELSE
    Ok([ timestamp           |-> timestamp.value,
         orderToken          |-> orderToken.value,
         rejectedOrderReason |-> rejectedOrderReason.value ], rejectedOrderReason.rest)

ZeroRejectedOrderMessage ==
    [ timestamp           |-> [i \in 1 .. 8 |-> 0],
      orderToken          |-> [i \in 1 .. 14 |-> 0],
      rejectedOrderReason |-> [i \in 1 .. 1 |-> 0] ]

(* Rejected Order Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectedOrderMessage ==
    { ZeroRejectedOrderMessage }
        \cup { [ZeroRejectedOrderMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroRejectedOrderMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroRejectedOrderMessage EXCEPT !.rejectedOrderReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Cancel Pending Message: 22 bytes                                        *)
(***************************************************************************)

CancelPendingMessage ==
    [ timestamp  : Sample(8),
      orderToken : Sample(14) ]

EncodeCancelPendingMessage(message) ==
    message.timestamp
        \o message.orderToken

DecodeCancelPendingMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    Ok([ timestamp  |-> timestamp.value,
         orderToken |-> orderToken.value ], orderToken.rest)

ZeroCancelPendingMessage ==
    [ timestamp  |-> [i \in 1 .. 8 |-> 0],
      orderToken |-> [i \in 1 .. 14 |-> 0] ]

(* Cancel Pending Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelPendingMessage ==
    { ZeroCancelPendingMessage }
        \cup { [ZeroCancelPendingMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroCancelPendingMessage EXCEPT !.orderToken = one] : one \in Sample(14) }

(***************************************************************************)
(* Cancel Reject Message: 22 bytes                                         *)
(***************************************************************************)

CancelRejectMessage ==
    [ timestamp  : Sample(8),
      orderToken : Sample(14) ]

EncodeCancelRejectMessage(message) ==
    message.timestamp
        \o message.orderToken

DecodeCancelRejectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    Ok([ timestamp  |-> timestamp.value,
         orderToken |-> orderToken.value ], orderToken.rest)

ZeroCancelRejectMessage ==
    [ timestamp  |-> [i \in 1 .. 8 |-> 0],
      orderToken |-> [i \in 1 .. 14 |-> 0] ]

(* Cancel Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelRejectMessage ==
    { ZeroCancelRejectMessage }
        \cup { [ZeroCancelRejectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroCancelRejectMessage EXCEPT !.orderToken = one] : one \in Sample(14) }

(***************************************************************************)
(* Order Priority Update Message: 35 bytes                                 *)
(***************************************************************************)

OrderPriorityUpdateMessage ==
    [ timestamp            : Sample(8),
      orderToken           : Sample(14),
      price                : Sample(4),
      display              : Sample(1),
      orderReferenceNumber : Sample(8) ]

EncodeOrderPriorityUpdateMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.price
        \o message.display
        \o message.orderReferenceNumber

DecodeOrderPriorityUpdateMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET price == ReadBytes(orderToken.rest, 4) IN IF ~price.ok THEN Fail ELSE
    LET display == ReadBytes(price.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(display.rest, 8) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    Ok([ timestamp            |-> timestamp.value,
         orderToken           |-> orderToken.value,
         price                |-> price.value,
         display              |-> display.value,
         orderReferenceNumber |-> orderReferenceNumber.value ], orderReferenceNumber.rest)

ZeroOrderPriorityUpdateMessage ==
    [ timestamp            |-> [i \in 1 .. 8 |-> 0],
      orderToken           |-> [i \in 1 .. 14 |-> 0],
      price                |-> [i \in 1 .. 4 |-> 0],
      display              |-> [i \in 1 .. 1 |-> 0],
      orderReferenceNumber |-> [i \in 1 .. 8 |-> 0] ]

(* Order Priority Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderPriorityUpdateMessage ==
    { ZeroOrderPriorityUpdateMessage }
        \cup { [ZeroOrderPriorityUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriorityUpdateMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderPriorityUpdateMessage EXCEPT !.price = one] : one \in Sample(4) }
        \cup { [ZeroOrderPriorityUpdateMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroOrderPriorityUpdateMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Modified Message: 27 bytes                                        *)
(***************************************************************************)

OrderModifiedMessage ==
    [ timestamp        : Sample(8),
      orderToken       : Sample(14),
      buySellIndicator : Sample(1),
      shares           : Sample(4) ]

EncodeOrderModifiedMessage(message) ==
    message.timestamp
        \o message.orderToken
        \o message.buySellIndicator
        \o message.shares

DecodeOrderModifiedMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET buySellIndicator == ReadBytes(orderToken.rest, 1) IN IF ~buySellIndicator.ok THEN Fail ELSE
    LET shares == ReadBytes(buySellIndicator.rest, 4) IN IF ~shares.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         orderToken       |-> orderToken.value,
         buySellIndicator |-> buySellIndicator.value,
         shares           |-> shares.value ], shares.rest)

ZeroOrderModifiedMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      orderToken       |-> [i \in 1 .. 14 |-> 0],
      buySellIndicator |-> [i \in 1 .. 1 |-> 0],
      shares           |-> [i \in 1 .. 4 |-> 0] ]

(* Order Modified Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderModifiedMessage ==
    { ZeroOrderModifiedMessage }
        \cup { [ZeroOrderModifiedMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOrderModifiedMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroOrderModifiedMessage EXCEPT !.buySellIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderModifiedMessage EXCEPT !.shares = one] : one \in Sample(4) }

(***************************************************************************)
(* Sequenced Trade Now Message: 22 bytes                                   *)
(***************************************************************************)

SequencedTradeNowMessage ==
    [ timestamp  : Sample(8),
      orderToken : Sample(14) ]

EncodeSequencedTradeNowMessage(message) ==
    message.timestamp
        \o message.orderToken

DecodeSequencedTradeNowMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET orderToken == ReadBytes(timestamp.rest, 14) IN IF ~orderToken.ok THEN Fail ELSE
    Ok([ timestamp  |-> timestamp.value,
         orderToken |-> orderToken.value ], orderToken.rest)

ZeroSequencedTradeNowMessage ==
    [ timestamp  |-> [i \in 1 .. 8 |-> 0],
      orderToken |-> [i \in 1 .. 14 |-> 0] ]

(* Sequenced Trade Now Message at zero, then each field in turn at the values it is checked at *)
CheckedSequencedTradeNowMessage ==
    { ZeroSequencedTradeNowMessage }
        \cup { [ZeroSequencedTradeNowMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSequencedTradeNowMessage EXCEPT !.orderToken = one] : one \in Sample(14) }

(***************************************************************************)
(* Sequenced Message, selected by Sequenced Message Type                   *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
AcceptedMessageCode == 65  \* "A"
ReplacedMessageCode == 85  \* "U"
CanceledMessageCode == 67  \* "C"
AiqCancelledMessageCode == 68  \* "D"
ExecutedMessageCode == 69  \* "E"
BrokenTradeMessageCode == 66  \* "B"
ExecutedWithReferencePriceMessageCode == 71  \* "G"
TradeCorrectionMessageCode == 70  \* "F"
RejectedOrderMessageCode == 74  \* "J"
CancelPendingMessageCode == 80  \* "P"
CancelRejectMessageCode == 73  \* "I"
OrderPriorityUpdateMessageCode == 84  \* "T"
OrderModifiedMessageCode == 77  \* "M"
SequencedTradeNowMessageCode == 78  \* "N"

SequencedMessage ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {AcceptedMessageCode}, body : AcceptedMessage ]
        \cup [ tag : {ReplacedMessageCode}, body : ReplacedMessage ]
        \cup [ tag : {CanceledMessageCode}, body : CanceledMessage ]
        \cup [ tag : {AiqCancelledMessageCode}, body : AiqCancelledMessage ]
        \cup [ tag : {ExecutedMessageCode}, body : ExecutedMessage ]
        \cup [ tag : {BrokenTradeMessageCode}, body : BrokenTradeMessage ]
        \cup [ tag : {ExecutedWithReferencePriceMessageCode}, body : ExecutedWithReferencePriceMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]
        \cup [ tag : {RejectedOrderMessageCode}, body : RejectedOrderMessage ]
        \cup [ tag : {CancelPendingMessageCode}, body : CancelPendingMessage ]
        \cup [ tag : {CancelRejectMessageCode}, body : CancelRejectMessage ]
        \cup [ tag : {OrderPriorityUpdateMessageCode}, body : OrderPriorityUpdateMessage ]
        \cup [ tag : {OrderModifiedMessageCode}, body : OrderModifiedMessage ]
        \cup [ tag : {SequencedTradeNowMessageCode}, body : SequencedTradeNowMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = AcceptedMessageCode -> EncodeAcceptedMessage(message.body)
      [] message.tag = ReplacedMessageCode -> EncodeReplacedMessage(message.body)
      [] message.tag = CanceledMessageCode -> EncodeCanceledMessage(message.body)
      [] message.tag = AiqCancelledMessageCode -> EncodeAiqCancelledMessage(message.body)
      [] message.tag = ExecutedMessageCode -> EncodeExecutedMessage(message.body)
      [] message.tag = BrokenTradeMessageCode -> EncodeBrokenTradeMessage(message.body)
      [] message.tag = ExecutedWithReferencePriceMessageCode -> EncodeExecutedWithReferencePriceMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)
      [] message.tag = RejectedOrderMessageCode -> EncodeRejectedOrderMessage(message.body)
      [] message.tag = CancelPendingMessageCode -> EncodeCancelPendingMessage(message.body)
      [] message.tag = CancelRejectMessageCode -> EncodeCancelRejectMessage(message.body)
      [] message.tag = OrderPriorityUpdateMessageCode -> EncodeOrderPriorityUpdateMessage(message.body)
      [] message.tag = OrderModifiedMessageCode -> EncodeOrderModifiedMessage(message.body)
      [] message.tag = SequencedTradeNowMessageCode -> EncodeSequencedTradeNowMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = AcceptedMessageCode -> DecodeAcceptedMessage(bytes)
              [] tag = ReplacedMessageCode -> DecodeReplacedMessage(bytes)
              [] tag = CanceledMessageCode -> DecodeCanceledMessage(bytes)
              [] tag = AiqCancelledMessageCode -> DecodeAiqCancelledMessage(bytes)
              [] tag = ExecutedMessageCode -> DecodeExecutedMessage(bytes)
              [] tag = BrokenTradeMessageCode -> DecodeBrokenTradeMessage(bytes)
              [] tag = ExecutedWithReferencePriceMessageCode -> DecodeExecutedWithReferencePriceMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] tag = RejectedOrderMessageCode -> DecodeRejectedOrderMessage(bytes)
              [] tag = CancelPendingMessageCode -> DecodeCancelPendingMessage(bytes)
              [] tag = CancelRejectMessageCode -> DecodeCancelRejectMessage(bytes)
              [] tag = OrderPriorityUpdateMessageCode -> DecodeOrderPriorityUpdateMessage(bytes)
              [] tag = OrderModifiedMessageCode -> DecodeOrderModifiedMessage(bytes)
              [] tag = SequencedTradeNowMessageCode -> DecodeSequencedTradeNowMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> AcceptedMessageCode, body |-> one] : one \in CheckedAcceptedMessage }
        \cup { [tag |-> ReplacedMessageCode, body |-> one] : one \in CheckedReplacedMessage }
        \cup { [tag |-> CanceledMessageCode, body |-> one] : one \in CheckedCanceledMessage }
        \cup { [tag |-> AiqCancelledMessageCode, body |-> one] : one \in CheckedAiqCancelledMessage }
        \cup { [tag |-> ExecutedMessageCode, body |-> one] : one \in CheckedExecutedMessage }
        \cup { [tag |-> BrokenTradeMessageCode, body |-> one] : one \in CheckedBrokenTradeMessage }
        \cup { [tag |-> ExecutedWithReferencePriceMessageCode, body |-> one] : one \in CheckedExecutedWithReferencePriceMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }
        \cup { [tag |-> RejectedOrderMessageCode, body |-> one] : one \in CheckedRejectedOrderMessage }
        \cup { [tag |-> CancelPendingMessageCode, body |-> one] : one \in CheckedCancelPendingMessage }
        \cup { [tag |-> CancelRejectMessageCode, body |-> one] : one \in CheckedCancelRejectMessage }
        \cup { [tag |-> OrderPriorityUpdateMessageCode, body |-> one] : one \in CheckedOrderPriorityUpdateMessage }
        \cup { [tag |-> OrderModifiedMessageCode, body |-> one] : one \in CheckedOrderModifiedMessage }
        \cup { [tag |-> SequencedTradeNowMessageCode, body |-> one] : one \in CheckedSequencedTradeNowMessage }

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

(* Every System Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventMessage ==
    \A message \in CheckedSystemEventMessage :
        LET read == DecodeSystemEventMessage(EncodeSystemEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Accepted Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAcceptedMessage ==
    \A message \in CheckedAcceptedMessage :
        LET read == DecodeAcceptedMessage(EncodeAcceptedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replaced Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplacedMessage ==
    \A message \in CheckedReplacedMessage :
        LET read == DecodeReplacedMessage(EncodeReplacedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Canceled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCanceledMessage ==
    \A message \in CheckedCanceledMessage :
        LET read == DecodeCanceledMessage(EncodeCanceledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Aiq Cancelled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAiqCancelledMessage ==
    \A message \in CheckedAiqCancelledMessage :
        LET read == DecodeAiqCancelledMessage(EncodeAiqCancelledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutedMessage ==
    \A message \in CheckedExecutedMessage :
        LET read == DecodeExecutedMessage(EncodeExecutedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenTradeMessage ==
    \A message \in CheckedBrokenTradeMessage :
        LET read == DecodeBrokenTradeMessage(EncodeBrokenTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Executed With Reference Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutedWithReferencePriceMessage ==
    \A message \in CheckedExecutedWithReferencePriceMessage :
        LET read == DecodeExecutedWithReferencePriceMessage(EncodeExecutedWithReferencePriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCorrectionMessage ==
    \A message \in CheckedTradeCorrectionMessage :
        LET read == DecodeTradeCorrectionMessage(EncodeTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rejected Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRejectedOrderMessage ==
    \A message \in CheckedRejectedOrderMessage :
        LET read == DecodeRejectedOrderMessage(EncodeRejectedOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Pending Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelPendingMessage ==
    \A message \in CheckedCancelPendingMessage :
        LET read == DecodeCancelPendingMessage(EncodeCancelPendingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelRejectMessage ==
    \A message \in CheckedCancelRejectMessage :
        LET read == DecodeCancelRejectMessage(EncodeCancelRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Priority Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderPriorityUpdateMessage ==
    \A message \in CheckedOrderPriorityUpdateMessage :
        LET read == DecodeOrderPriorityUpdateMessage(EncodeOrderPriorityUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Modified Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderModifiedMessage ==
    \A message \in CheckedOrderModifiedMessage :
        LET read == DecodeOrderModifiedMessage(EncodeOrderModifiedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequenced Trade Now Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedTradeNowMessage ==
    \A message \in CheckedSequencedTradeNowMessage :
        LET read == DecodeSequencedTradeNowMessage(EncodeSequencedTradeNowMessage(message))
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
    << [ value |-> [ timestamp |-> Placed(1, 8),
                     eventCode |-> Placed(9, 1) ],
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

(* Accepted Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAcceptedMessage ==
    << [ value |-> [ timestamp                   |-> Placed(1, 8),
                     orderToken                  |-> Placed(9, 14),
                     buySellIndicator            |-> Placed(23, 1),
                     shares                      |-> Placed(24, 4),
                     stock                       |-> Placed(28, 8),
                     price                       |-> Placed(36, 4),
                     timeInForce                 |-> Placed(40, 4),
                     firm                        |-> Placed(44, 4),
                     display                     |-> Placed(48, 1),
                     orderReferenceNumber        |-> Placed(49, 8),
                     capacity                    |-> Placed(57, 1),
                     intermarketSweepEligibility |-> Placed(58, 1),
                     minimumQuantity             |-> Placed(59, 4),
                     crossType                   |-> Placed(63, 1),
                     orderState                  |-> Placed(64, 1),
                     bboWeightIndicator          |-> Placed(65, 1) ],
         sent  |-> Placed(1, 65) ] >>

(* Accepted Message writes every byte where the model places it, and reads it from there *)
LayoutAcceptedMessage ==
    \A at \in DOMAIN LaidAcceptedMessage :
        LET laid == LaidAcceptedMessage[at]
            read == DecodeAcceptedMessage(laid.sent)
        IN  /\ EncodeAcceptedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replaced Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplacedMessage ==
    << [ value |-> [ timestamp                   |-> Placed(1, 8),
                     replacementOrderToken       |-> Placed(9, 14),
                     buySellIndicator            |-> Placed(23, 1),
                     shares                      |-> Placed(24, 4),
                     stock                       |-> Placed(28, 8),
                     price                       |-> Placed(36, 4),
                     timeInForce                 |-> Placed(40, 4),
                     firm                        |-> Placed(44, 4),
                     display                     |-> Placed(48, 1),
                     orderReferenceNumber        |-> Placed(49, 8),
                     capacity                    |-> Placed(57, 1),
                     intermarketSweepEligibility |-> Placed(58, 1),
                     minimumQuantity             |-> Placed(59, 4),
                     crossType                   |-> Placed(63, 1),
                     orderState                  |-> Placed(64, 1),
                     previousOrderToken          |-> Placed(65, 14),
                     bboWeightIndicator          |-> Placed(79, 1) ],
         sent  |-> Placed(1, 79) ] >>

(* Replaced Message writes every byte where the model places it, and reads it from there *)
LayoutReplacedMessage ==
    \A at \in DOMAIN LaidReplacedMessage :
        LET laid == LaidReplacedMessage[at]
            read == DecodeReplacedMessage(laid.sent)
        IN  /\ EncodeReplacedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Canceled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCanceledMessage ==
    << [ value |-> [ timestamp         |-> Placed(1, 8),
                     orderToken        |-> Placed(9, 14),
                     decrementShares   |-> Placed(23, 4),
                     cancelOrderReason |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Canceled Message writes every byte where the model places it, and reads it from there *)
LayoutCanceledMessage ==
    \A at \in DOMAIN LaidCanceledMessage :
        LET laid == LaidCanceledMessage[at]
            read == DecodeCanceledMessage(laid.sent)
        IN  /\ EncodeCanceledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Aiq Cancelled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAiqCancelledMessage ==
    << [ value |-> [ timestamp                    |-> Placed(1, 8),
                     orderToken                   |-> Placed(9, 14),
                     decrementShares              |-> Placed(23, 4),
                     cancelOrderReason            |-> Placed(27, 1),
                     quantityPreventedFromTrading |-> Placed(28, 4),
                     executionPrice               |-> Placed(32, 4),
                     liquidityFlag                |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Aiq Cancelled Message writes every byte where the model places it, and reads it from there *)
LayoutAiqCancelledMessage ==
    \A at \in DOMAIN LaidAiqCancelledMessage :
        LET laid == LaidAiqCancelledMessage[at]
            read == DecodeAiqCancelledMessage(laid.sent)
        IN  /\ EncodeAiqCancelledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutedMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     orderToken     |-> Placed(9, 14),
                     executedShares |-> Placed(23, 4),
                     executionPrice |-> Placed(27, 4),
                     liquidityFlag  |-> Placed(31, 1),
                     matchNumber    |-> Placed(32, 8) ],
         sent  |-> Placed(1, 39) ] >>

(* Executed Message writes every byte where the model places it, and reads it from there *)
LayoutExecutedMessage ==
    \A at \in DOMAIN LaidExecutedMessage :
        LET laid == LaidExecutedMessage[at]
            read == DecodeExecutedMessage(laid.sent)
        IN  /\ EncodeExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenTradeMessage ==
    << [ value |-> [ timestamp         |-> Placed(1, 8),
                     orderToken        |-> Placed(9, 14),
                     matchNumber       |-> Placed(23, 8),
                     brokenTradeReason |-> Placed(31, 1) ],
         sent  |-> Placed(1, 31) ] >>

(* Broken Trade Message writes every byte where the model places it, and reads it from there *)
LayoutBrokenTradeMessage ==
    \A at \in DOMAIN LaidBrokenTradeMessage :
        LET laid == LaidBrokenTradeMessage[at]
            read == DecodeBrokenTradeMessage(laid.sent)
        IN  /\ EncodeBrokenTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Executed With Reference Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutedWithReferencePriceMessage ==
    << [ value |-> [ timestamp          |-> Placed(1, 8),
                     orderToken         |-> Placed(9, 14),
                     executedShares     |-> Placed(23, 4),
                     executionPrice     |-> Placed(27, 4),
                     liquidityFlag      |-> Placed(31, 1),
                     matchNumber        |-> Placed(32, 8),
                     referencePrice     |-> Placed(40, 4),
                     referencePriceType |-> Placed(44, 1) ],
         sent  |-> Placed(1, 44) ] >>

(* Executed With Reference Price Message writes every byte where the model places it, and reads it from there *)
LayoutExecutedWithReferencePriceMessage ==
    \A at \in DOMAIN LaidExecutedWithReferencePriceMessage :
        LET laid == LaidExecutedWithReferencePriceMessage[at]
            read == DecodeExecutedWithReferencePriceMessage(laid.sent)
        IN  /\ EncodeExecutedWithReferencePriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     orderToken     |-> Placed(9, 14),
                     executedShares |-> Placed(23, 4),
                     executionPrice |-> Placed(27, 4),
                     liquidityFlag  |-> Placed(31, 1),
                     matchNumber    |-> Placed(32, 8),
                     reason         |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionMessage ==
    \A at \in DOMAIN LaidTradeCorrectionMessage :
        LET laid == LaidTradeCorrectionMessage[at]
            read == DecodeTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rejected Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectedOrderMessage ==
    << [ value |-> [ timestamp           |-> Placed(1, 8),
                     orderToken          |-> Placed(9, 14),
                     rejectedOrderReason |-> Placed(23, 1) ],
         sent  |-> Placed(1, 23) ] >>

(* Rejected Order Message writes every byte where the model places it, and reads it from there *)
LayoutRejectedOrderMessage ==
    \A at \in DOMAIN LaidRejectedOrderMessage :
        LET laid == LaidRejectedOrderMessage[at]
            read == DecodeRejectedOrderMessage(laid.sent)
        IN  /\ EncodeRejectedOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Pending Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelPendingMessage ==
    << [ value |-> [ timestamp  |-> Placed(1, 8),
                     orderToken |-> Placed(9, 14) ],
         sent  |-> Placed(1, 22) ] >>

(* Cancel Pending Message writes every byte where the model places it, and reads it from there *)
LayoutCancelPendingMessage ==
    \A at \in DOMAIN LaidCancelPendingMessage :
        LET laid == LaidCancelPendingMessage[at]
            read == DecodeCancelPendingMessage(laid.sent)
        IN  /\ EncodeCancelPendingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelRejectMessage ==
    << [ value |-> [ timestamp  |-> Placed(1, 8),
                     orderToken |-> Placed(9, 14) ],
         sent  |-> Placed(1, 22) ] >>

(* Cancel Reject Message writes every byte where the model places it, and reads it from there *)
LayoutCancelRejectMessage ==
    \A at \in DOMAIN LaidCancelRejectMessage :
        LET laid == LaidCancelRejectMessage[at]
            read == DecodeCancelRejectMessage(laid.sent)
        IN  /\ EncodeCancelRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Priority Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderPriorityUpdateMessage ==
    << [ value |-> [ timestamp            |-> Placed(1, 8),
                     orderToken           |-> Placed(9, 14),
                     price                |-> Placed(23, 4),
                     display              |-> Placed(27, 1),
                     orderReferenceNumber |-> Placed(28, 8) ],
         sent  |-> Placed(1, 35) ] >>

(* Order Priority Update Message writes every byte where the model places it, and reads it from there *)
LayoutOrderPriorityUpdateMessage ==
    \A at \in DOMAIN LaidOrderPriorityUpdateMessage :
        LET laid == LaidOrderPriorityUpdateMessage[at]
            read == DecodeOrderPriorityUpdateMessage(laid.sent)
        IN  /\ EncodeOrderPriorityUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Modified Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderModifiedMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     orderToken       |-> Placed(9, 14),
                     buySellIndicator |-> Placed(23, 1),
                     shares           |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* Order Modified Message writes every byte where the model places it, and reads it from there *)
LayoutOrderModifiedMessage ==
    \A at \in DOMAIN LaidOrderModifiedMessage :
        LET laid == LaidOrderModifiedMessage[at]
            read == DecodeOrderModifiedMessage(laid.sent)
        IN  /\ EncodeOrderModifiedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Trade Now Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedTradeNowMessage ==
    << [ value |-> [ timestamp  |-> Placed(1, 8),
                     orderToken |-> Placed(9, 14) ],
         sent  |-> Placed(1, 22) ] >>

(* Sequenced Trade Now Message writes every byte where the model places it, and reads it from there *)
LayoutSequencedTradeNowMessage ==
    \A at \in DOMAIN LaidSequencedTradeNowMessage :
        LET laid == LaidSequencedTradeNowMessage[at]
            read == DecodeSequencedTradeNowMessage(laid.sent)
        IN  /\ EncodeSequencedTradeNowMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedDataPacket ==
    << [ value |-> [ sequencedMessage |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AcceptedMessageCode, body |-> LaidAcceptedMessage[1].value] ],
         sent  |-> <<65>> \o LaidAcceptedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> ReplacedMessageCode, body |-> LaidReplacedMessage[1].value] ],
         sent  |-> <<85>> \o LaidReplacedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> CanceledMessageCode, body |-> LaidCanceledMessage[1].value] ],
         sent  |-> <<67>> \o LaidCanceledMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> AiqCancelledMessageCode, body |-> LaidAiqCancelledMessage[1].value] ],
         sent  |-> <<68>> \o LaidAiqCancelledMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> ExecutedMessageCode, body |-> LaidExecutedMessage[1].value] ],
         sent  |-> <<69>> \o LaidExecutedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> BrokenTradeMessageCode, body |-> LaidBrokenTradeMessage[1].value] ],
         sent  |-> <<66>> \o LaidBrokenTradeMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> ExecutedWithReferencePriceMessageCode, body |-> LaidExecutedWithReferencePriceMessage[1].value] ],
         sent  |-> <<71>> \o LaidExecutedWithReferencePriceMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value] ],
         sent  |-> <<70>> \o LaidTradeCorrectionMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> RejectedOrderMessageCode, body |-> LaidRejectedOrderMessage[1].value] ],
         sent  |-> <<74>> \o LaidRejectedOrderMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> CancelPendingMessageCode, body |-> LaidCancelPendingMessage[1].value] ],
         sent  |-> <<80>> \o LaidCancelPendingMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> CancelRejectMessageCode, body |-> LaidCancelRejectMessage[1].value] ],
         sent  |-> <<73>> \o LaidCancelRejectMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderPriorityUpdateMessageCode, body |-> LaidOrderPriorityUpdateMessage[1].value] ],
         sent  |-> <<84>> \o LaidOrderPriorityUpdateMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> OrderModifiedMessageCode, body |-> LaidOrderModifiedMessage[1].value] ],
         sent  |-> <<77>> \o LaidOrderModifiedMessage[1].sent ],
       [ value |-> [ sequencedMessage |-> [tag |-> SequencedTradeNowMessageCode, body |-> LaidSequencedTradeNowMessage[1].value] ],
         sent  |-> <<78>> \o LaidSequencedTradeNowMessage[1].sent ] >>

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
         sent  |-> <<0, 11, 83>> \o LaidSequencedDataPacket[1].sent ],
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

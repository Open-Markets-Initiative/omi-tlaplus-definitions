----------------- MODULE NsmEquities_Rash_v1_0_2016_Server -----------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Rash v1.0.2016                                                 *)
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
(* System Event Message: 1 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ eventCode : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET eventCode == ReadBytes(bytes, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ eventCode |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ eventCode |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Accepted Order Message: 146 bytes                                       *)
(***************************************************************************)

AcceptedOrderMessage ==
    [ orderTokenClientOrderId     : Sample(14),
      side                        : Sample(1),
      sharesOrderQty              : Sample(6),
      stockSymbol                 : Sample(6),
      price                       : Sample(10),
      timeInForce                 : Sample(5),
      firmClientId                : Sample(4),
      display                     : Sample(1),
      orderReferenceNumber        : Sample(9),
      minQty                      : Sample(6),
      maxFloor                    : Sample(6),
      pegType                     : Sample(1),
      pegDifferenceSign           : Sample(1),
      pegDifference               : Sample(10),
      discretionPrice             : Sample(10),
      discretionPegType           : Sample(1),
      discretionPegDifferenceSign : Sample(1),
      discretionPegDifference     : Sample(10),
      capacityRule80AIndicator    : Sample(1),
      randomReserve               : Sample(6),
      routeDestExecBroker         : Sample(4),
      custTerminalIdSenderSubId   : Sample(32),
      customerType                : Sample(1) ]

EncodeAcceptedOrderMessage(message) ==
    message.orderTokenClientOrderId
        \o message.side
        \o message.sharesOrderQty
        \o message.stockSymbol
        \o message.price
        \o message.timeInForce
        \o message.firmClientId
        \o message.display
        \o message.orderReferenceNumber
        \o message.minQty
        \o message.maxFloor
        \o message.pegType
        \o message.pegDifferenceSign
        \o message.pegDifference
        \o message.discretionPrice
        \o message.discretionPegType
        \o message.discretionPegDifferenceSign
        \o message.discretionPegDifference
        \o message.capacityRule80AIndicator
        \o message.randomReserve
        \o message.routeDestExecBroker
        \o message.custTerminalIdSenderSubId
        \o message.customerType

DecodeAcceptedOrderMessage(bytes) ==
    LET orderTokenClientOrderId == ReadBytes(bytes, 14) IN IF ~orderTokenClientOrderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderTokenClientOrderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET sharesOrderQty == ReadBytes(side.rest, 6) IN IF ~sharesOrderQty.ok THEN Fail ELSE
    LET stockSymbol == ReadBytes(sharesOrderQty.rest, 6) IN IF ~stockSymbol.ok THEN Fail ELSE
    LET price == ReadBytes(stockSymbol.rest, 10) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 5) IN IF ~timeInForce.ok THEN Fail ELSE
    LET firmClientId == ReadBytes(timeInForce.rest, 4) IN IF ~firmClientId.ok THEN Fail ELSE
    LET display == ReadBytes(firmClientId.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(display.rest, 9) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderReferenceNumber.rest, 6) IN IF ~minQty.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(minQty.rest, 6) IN IF ~maxFloor.ok THEN Fail ELSE
    LET pegType == ReadBytes(maxFloor.rest, 1) IN IF ~pegType.ok THEN Fail ELSE
    LET pegDifferenceSign == ReadBytes(pegType.rest, 1) IN IF ~pegDifferenceSign.ok THEN Fail ELSE
    LET pegDifference == ReadBytes(pegDifferenceSign.rest, 10) IN IF ~pegDifference.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(pegDifference.rest, 10) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET discretionPegType == ReadBytes(discretionPrice.rest, 1) IN IF ~discretionPegType.ok THEN Fail ELSE
    LET discretionPegDifferenceSign == ReadBytes(discretionPegType.rest, 1) IN IF ~discretionPegDifferenceSign.ok THEN Fail ELSE
    LET discretionPegDifference == ReadBytes(discretionPegDifferenceSign.rest, 10) IN IF ~discretionPegDifference.ok THEN Fail ELSE
    LET capacityRule80AIndicator == ReadBytes(discretionPegDifference.rest, 1) IN IF ~capacityRule80AIndicator.ok THEN Fail ELSE
    LET randomReserve == ReadBytes(capacityRule80AIndicator.rest, 6) IN IF ~randomReserve.ok THEN Fail ELSE
    LET routeDestExecBroker == ReadBytes(randomReserve.rest, 4) IN IF ~routeDestExecBroker.ok THEN Fail ELSE
    LET custTerminalIdSenderSubId == ReadBytes(routeDestExecBroker.rest, 32) IN IF ~custTerminalIdSenderSubId.ok THEN Fail ELSE
    LET customerType == ReadBytes(custTerminalIdSenderSubId.rest, 1) IN IF ~customerType.ok THEN Fail ELSE
    Ok([ orderTokenClientOrderId     |-> orderTokenClientOrderId.value,
         side                        |-> side.value,
         sharesOrderQty              |-> sharesOrderQty.value,
         stockSymbol                 |-> stockSymbol.value,
         price                       |-> price.value,
         timeInForce                 |-> timeInForce.value,
         firmClientId                |-> firmClientId.value,
         display                     |-> display.value,
         orderReferenceNumber        |-> orderReferenceNumber.value,
         minQty                      |-> minQty.value,
         maxFloor                    |-> maxFloor.value,
         pegType                     |-> pegType.value,
         pegDifferenceSign           |-> pegDifferenceSign.value,
         pegDifference               |-> pegDifference.value,
         discretionPrice             |-> discretionPrice.value,
         discretionPegType           |-> discretionPegType.value,
         discretionPegDifferenceSign |-> discretionPegDifferenceSign.value,
         discretionPegDifference     |-> discretionPegDifference.value,
         capacityRule80AIndicator    |-> capacityRule80AIndicator.value,
         randomReserve               |-> randomReserve.value,
         routeDestExecBroker         |-> routeDestExecBroker.value,
         custTerminalIdSenderSubId   |-> custTerminalIdSenderSubId.value,
         customerType                |-> customerType.value ], customerType.rest)

ZeroAcceptedOrderMessage ==
    [ orderTokenClientOrderId     |-> [i \in 1 .. 14 |-> 0],
      side                        |-> [i \in 1 .. 1 |-> 0],
      sharesOrderQty              |-> [i \in 1 .. 6 |-> 0],
      stockSymbol                 |-> [i \in 1 .. 6 |-> 0],
      price                       |-> [i \in 1 .. 10 |-> 0],
      timeInForce                 |-> [i \in 1 .. 5 |-> 0],
      firmClientId                |-> [i \in 1 .. 4 |-> 0],
      display                     |-> [i \in 1 .. 1 |-> 0],
      orderReferenceNumber        |-> [i \in 1 .. 9 |-> 0],
      minQty                      |-> [i \in 1 .. 6 |-> 0],
      maxFloor                    |-> [i \in 1 .. 6 |-> 0],
      pegType                     |-> [i \in 1 .. 1 |-> 0],
      pegDifferenceSign           |-> [i \in 1 .. 1 |-> 0],
      pegDifference               |-> [i \in 1 .. 10 |-> 0],
      discretionPrice             |-> [i \in 1 .. 10 |-> 0],
      discretionPegType           |-> [i \in 1 .. 1 |-> 0],
      discretionPegDifferenceSign |-> [i \in 1 .. 1 |-> 0],
      discretionPegDifference     |-> [i \in 1 .. 10 |-> 0],
      capacityRule80AIndicator    |-> [i \in 1 .. 1 |-> 0],
      randomReserve               |-> [i \in 1 .. 6 |-> 0],
      routeDestExecBroker         |-> [i \in 1 .. 4 |-> 0],
      custTerminalIdSenderSubId   |-> [i \in 1 .. 32 |-> 0],
      customerType                |-> [i \in 1 .. 1 |-> 0] ]

(* Accepted Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAcceptedOrderMessage ==
    { ZeroAcceptedOrderMessage }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.orderTokenClientOrderId = one] : one \in Sample(14) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.sharesOrderQty = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.stockSymbol = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.price = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.timeInForce = one] : one \in Sample(5) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.firmClientId = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.orderReferenceNumber = one] : one \in Sample(9) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.minQty = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.maxFloor = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.pegType = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.pegDifferenceSign = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.pegDifference = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.discretionPrice = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.discretionPegType = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.discretionPegDifferenceSign = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.discretionPegDifference = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.capacityRule80AIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.randomReserve = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.routeDestExecBroker = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.custTerminalIdSenderSubId = one] : one \in Sample(32) }
        \cup { [ZeroAcceptedOrderMessage EXCEPT !.customerType = one] : one \in Sample(1) }

(***************************************************************************)
(* Accepted Order Message With Cross Functionality: 148 bytes              *)
(***************************************************************************)

AcceptedOrderMessageWithCrossFunctionality ==
    [ orderTokenClientOrderId     : Sample(14),
      side                        : Sample(1),
      sharesOrderQty              : Sample(6),
      stockSymbol                 : Sample(6),
      price                       : Sample(10),
      timeInForce                 : Sample(5),
      firmClientId                : Sample(4),
      display                     : Sample(1),
      orderReferenceNumber        : Sample(9),
      minQty                      : Sample(6),
      maxFloor                    : Sample(6),
      pegType                     : Sample(1),
      pegDifferenceSign           : Sample(1),
      pegDifference               : Sample(10),
      discretionPrice             : Sample(10),
      discretionPegType           : Sample(1),
      discretionPegDifferenceSign : Sample(1),
      discretionPegDifference     : Sample(10),
      capacityRule80AIndicator    : Sample(1),
      randomReserve               : Sample(6),
      routeDestExecBroker         : Sample(4),
      custTerminalIdSenderSubId   : Sample(32),
      interMarketSweepEligibility : Sample(1),
      crossType                   : Sample(1),
      customerType                : Sample(1) ]

EncodeAcceptedOrderMessageWithCrossFunctionality(message) ==
    message.orderTokenClientOrderId
        \o message.side
        \o message.sharesOrderQty
        \o message.stockSymbol
        \o message.price
        \o message.timeInForce
        \o message.firmClientId
        \o message.display
        \o message.orderReferenceNumber
        \o message.minQty
        \o message.maxFloor
        \o message.pegType
        \o message.pegDifferenceSign
        \o message.pegDifference
        \o message.discretionPrice
        \o message.discretionPegType
        \o message.discretionPegDifferenceSign
        \o message.discretionPegDifference
        \o message.capacityRule80AIndicator
        \o message.randomReserve
        \o message.routeDestExecBroker
        \o message.custTerminalIdSenderSubId
        \o message.interMarketSweepEligibility
        \o message.crossType
        \o message.customerType

DecodeAcceptedOrderMessageWithCrossFunctionality(bytes) ==
    LET orderTokenClientOrderId == ReadBytes(bytes, 14) IN IF ~orderTokenClientOrderId.ok THEN Fail ELSE
    LET side == ReadBytes(orderTokenClientOrderId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET sharesOrderQty == ReadBytes(side.rest, 6) IN IF ~sharesOrderQty.ok THEN Fail ELSE
    LET stockSymbol == ReadBytes(sharesOrderQty.rest, 6) IN IF ~stockSymbol.ok THEN Fail ELSE
    LET price == ReadBytes(stockSymbol.rest, 10) IN IF ~price.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(price.rest, 5) IN IF ~timeInForce.ok THEN Fail ELSE
    LET firmClientId == ReadBytes(timeInForce.rest, 4) IN IF ~firmClientId.ok THEN Fail ELSE
    LET display == ReadBytes(firmClientId.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET orderReferenceNumber == ReadBytes(display.rest, 9) IN IF ~orderReferenceNumber.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderReferenceNumber.rest, 6) IN IF ~minQty.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(minQty.rest, 6) IN IF ~maxFloor.ok THEN Fail ELSE
    LET pegType == ReadBytes(maxFloor.rest, 1) IN IF ~pegType.ok THEN Fail ELSE
    LET pegDifferenceSign == ReadBytes(pegType.rest, 1) IN IF ~pegDifferenceSign.ok THEN Fail ELSE
    LET pegDifference == ReadBytes(pegDifferenceSign.rest, 10) IN IF ~pegDifference.ok THEN Fail ELSE
    LET discretionPrice == ReadBytes(pegDifference.rest, 10) IN IF ~discretionPrice.ok THEN Fail ELSE
    LET discretionPegType == ReadBytes(discretionPrice.rest, 1) IN IF ~discretionPegType.ok THEN Fail ELSE
    LET discretionPegDifferenceSign == ReadBytes(discretionPegType.rest, 1) IN IF ~discretionPegDifferenceSign.ok THEN Fail ELSE
    LET discretionPegDifference == ReadBytes(discretionPegDifferenceSign.rest, 10) IN IF ~discretionPegDifference.ok THEN Fail ELSE
    LET capacityRule80AIndicator == ReadBytes(discretionPegDifference.rest, 1) IN IF ~capacityRule80AIndicator.ok THEN Fail ELSE
    LET randomReserve == ReadBytes(capacityRule80AIndicator.rest, 6) IN IF ~randomReserve.ok THEN Fail ELSE
    LET routeDestExecBroker == ReadBytes(randomReserve.rest, 4) IN IF ~routeDestExecBroker.ok THEN Fail ELSE
    LET custTerminalIdSenderSubId == ReadBytes(routeDestExecBroker.rest, 32) IN IF ~custTerminalIdSenderSubId.ok THEN Fail ELSE
    LET interMarketSweepEligibility == ReadBytes(custTerminalIdSenderSubId.rest, 1) IN IF ~interMarketSweepEligibility.ok THEN Fail ELSE
    LET crossType == ReadBytes(interMarketSweepEligibility.rest, 1) IN IF ~crossType.ok THEN Fail ELSE
    LET customerType == ReadBytes(crossType.rest, 1) IN IF ~customerType.ok THEN Fail ELSE
    Ok([ orderTokenClientOrderId     |-> orderTokenClientOrderId.value,
         side                        |-> side.value,
         sharesOrderQty              |-> sharesOrderQty.value,
         stockSymbol                 |-> stockSymbol.value,
         price                       |-> price.value,
         timeInForce                 |-> timeInForce.value,
         firmClientId                |-> firmClientId.value,
         display                     |-> display.value,
         orderReferenceNumber        |-> orderReferenceNumber.value,
         minQty                      |-> minQty.value,
         maxFloor                    |-> maxFloor.value,
         pegType                     |-> pegType.value,
         pegDifferenceSign           |-> pegDifferenceSign.value,
         pegDifference               |-> pegDifference.value,
         discretionPrice             |-> discretionPrice.value,
         discretionPegType           |-> discretionPegType.value,
         discretionPegDifferenceSign |-> discretionPegDifferenceSign.value,
         discretionPegDifference     |-> discretionPegDifference.value,
         capacityRule80AIndicator    |-> capacityRule80AIndicator.value,
         randomReserve               |-> randomReserve.value,
         routeDestExecBroker         |-> routeDestExecBroker.value,
         custTerminalIdSenderSubId   |-> custTerminalIdSenderSubId.value,
         interMarketSweepEligibility |-> interMarketSweepEligibility.value,
         crossType                   |-> crossType.value,
         customerType                |-> customerType.value ], customerType.rest)

ZeroAcceptedOrderMessageWithCrossFunctionality ==
    [ orderTokenClientOrderId     |-> [i \in 1 .. 14 |-> 0],
      side                        |-> [i \in 1 .. 1 |-> 0],
      sharesOrderQty              |-> [i \in 1 .. 6 |-> 0],
      stockSymbol                 |-> [i \in 1 .. 6 |-> 0],
      price                       |-> [i \in 1 .. 10 |-> 0],
      timeInForce                 |-> [i \in 1 .. 5 |-> 0],
      firmClientId                |-> [i \in 1 .. 4 |-> 0],
      display                     |-> [i \in 1 .. 1 |-> 0],
      orderReferenceNumber        |-> [i \in 1 .. 9 |-> 0],
      minQty                      |-> [i \in 1 .. 6 |-> 0],
      maxFloor                    |-> [i \in 1 .. 6 |-> 0],
      pegType                     |-> [i \in 1 .. 1 |-> 0],
      pegDifferenceSign           |-> [i \in 1 .. 1 |-> 0],
      pegDifference               |-> [i \in 1 .. 10 |-> 0],
      discretionPrice             |-> [i \in 1 .. 10 |-> 0],
      discretionPegType           |-> [i \in 1 .. 1 |-> 0],
      discretionPegDifferenceSign |-> [i \in 1 .. 1 |-> 0],
      discretionPegDifference     |-> [i \in 1 .. 10 |-> 0],
      capacityRule80AIndicator    |-> [i \in 1 .. 1 |-> 0],
      randomReserve               |-> [i \in 1 .. 6 |-> 0],
      routeDestExecBroker         |-> [i \in 1 .. 4 |-> 0],
      custTerminalIdSenderSubId   |-> [i \in 1 .. 32 |-> 0],
      interMarketSweepEligibility |-> [i \in 1 .. 1 |-> 0],
      crossType                   |-> [i \in 1 .. 1 |-> 0],
      customerType                |-> [i \in 1 .. 1 |-> 0] ]

(* Accepted Order Message With Cross Functionality at zero, then each field in turn at the values it is checked at *)
CheckedAcceptedOrderMessageWithCrossFunctionality ==
    { ZeroAcceptedOrderMessageWithCrossFunctionality }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.orderTokenClientOrderId = one] : one \in Sample(14) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.sharesOrderQty = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.stockSymbol = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.price = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.timeInForce = one] : one \in Sample(5) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.firmClientId = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.orderReferenceNumber = one] : one \in Sample(9) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.minQty = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.maxFloor = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.pegType = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.pegDifferenceSign = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.pegDifference = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.discretionPrice = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.discretionPegType = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.discretionPegDifferenceSign = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.discretionPegDifference = one] : one \in Sample(10) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.capacityRule80AIndicator = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.randomReserve = one] : one \in Sample(6) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.routeDestExecBroker = one] : one \in Sample(4) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.custTerminalIdSenderSubId = one] : one \in Sample(32) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.interMarketSweepEligibility = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.crossType = one] : one \in Sample(1) }
        \cup { [ZeroAcceptedOrderMessageWithCrossFunctionality EXCEPT !.customerType = one] : one \in Sample(1) }

(***************************************************************************)
(* Canceled Order Message: 21 bytes                                        *)
(***************************************************************************)

CanceledOrderMessage ==
    [ orderTokenClientOrderId : Sample(14),
      shares                  : Sample(6),
      cancelReason            : Sample(1) ]

EncodeCanceledOrderMessage(message) ==
    message.orderTokenClientOrderId
        \o message.shares
        \o message.cancelReason

DecodeCanceledOrderMessage(bytes) ==
    LET orderTokenClientOrderId == ReadBytes(bytes, 14) IN IF ~orderTokenClientOrderId.ok THEN Fail ELSE
    LET shares == ReadBytes(orderTokenClientOrderId.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(shares.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    Ok([ orderTokenClientOrderId |-> orderTokenClientOrderId.value,
         shares                  |-> shares.value,
         cancelReason            |-> cancelReason.value ], cancelReason.rest)

ZeroCanceledOrderMessage ==
    [ orderTokenClientOrderId |-> [i \in 1 .. 14 |-> 0],
      shares                  |-> [i \in 1 .. 6 |-> 0],
      cancelReason            |-> [i \in 1 .. 1 |-> 0] ]

(* Canceled Order Message at zero, then each field in turn at the values it is checked at *)
CheckedCanceledOrderMessage ==
    { ZeroCanceledOrderMessage }
        \cup { [ZeroCanceledOrderMessage EXCEPT !.orderTokenClientOrderId = one] : one \in Sample(14) }
        \cup { [ZeroCanceledOrderMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroCanceledOrderMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Rejected Order Message: 15 bytes                                        *)
(***************************************************************************)

RejectedOrderMessage ==
    [ orderTokenClientOrderId : Sample(14),
      rejectReason            : Sample(1) ]

EncodeRejectedOrderMessage(message) ==
    message.orderTokenClientOrderId
        \o message.rejectReason

DecodeRejectedOrderMessage(bytes) ==
    LET orderTokenClientOrderId == ReadBytes(bytes, 14) IN IF ~orderTokenClientOrderId.ok THEN Fail ELSE
    LET rejectReason == ReadBytes(orderTokenClientOrderId.rest, 1) IN IF ~rejectReason.ok THEN Fail ELSE
    Ok([ orderTokenClientOrderId |-> orderTokenClientOrderId.value,
         rejectReason            |-> rejectReason.value ], rejectReason.rest)

ZeroRejectedOrderMessage ==
    [ orderTokenClientOrderId |-> [i \in 1 .. 14 |-> 0],
      rejectReason            |-> [i \in 1 .. 1 |-> 0] ]

(* Rejected Order Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectedOrderMessage ==
    { ZeroRejectedOrderMessage }
        \cup { [ZeroRejectedOrderMessage EXCEPT !.orderTokenClientOrderId = one] : one \in Sample(14) }
        \cup { [ZeroRejectedOrderMessage EXCEPT !.rejectReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Executed Order Message: 40 bytes                                        *)
(***************************************************************************)

ExecutedOrderMessage ==
    [ orderTokenClientOrderId : Sample(14),
      shares                  : Sample(6),
      price                   : Sample(10),
      liquidity               : Sample(1),
      matchNumber             : Sample(9) ]

EncodeExecutedOrderMessage(message) ==
    message.orderTokenClientOrderId
        \o message.shares
        \o message.price
        \o message.liquidity
        \o message.matchNumber

DecodeExecutedOrderMessage(bytes) ==
    LET orderTokenClientOrderId == ReadBytes(bytes, 14) IN IF ~orderTokenClientOrderId.ok THEN Fail ELSE
    LET shares == ReadBytes(orderTokenClientOrderId.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET price == ReadBytes(shares.rest, 10) IN IF ~price.ok THEN Fail ELSE
    LET liquidity == ReadBytes(price.rest, 1) IN IF ~liquidity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(liquidity.rest, 9) IN IF ~matchNumber.ok THEN Fail ELSE
    Ok([ orderTokenClientOrderId |-> orderTokenClientOrderId.value,
         shares                  |-> shares.value,
         price                   |-> price.value,
         liquidity               |-> liquidity.value,
         matchNumber             |-> matchNumber.value ], matchNumber.rest)

ZeroExecutedOrderMessage ==
    [ orderTokenClientOrderId |-> [i \in 1 .. 14 |-> 0],
      shares                  |-> [i \in 1 .. 6 |-> 0],
      price                   |-> [i \in 1 .. 10 |-> 0],
      liquidity               |-> [i \in 1 .. 1 |-> 0],
      matchNumber             |-> [i \in 1 .. 9 |-> 0] ]

(* Executed Order Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutedOrderMessage ==
    { ZeroExecutedOrderMessage }
        \cup { [ZeroExecutedOrderMessage EXCEPT !.orderTokenClientOrderId = one] : one \in Sample(14) }
        \cup { [ZeroExecutedOrderMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroExecutedOrderMessage EXCEPT !.price = one] : one \in Sample(10) }
        \cup { [ZeroExecutedOrderMessage EXCEPT !.liquidity = one] : one \in Sample(1) }
        \cup { [ZeroExecutedOrderMessage EXCEPT !.matchNumber = one] : one \in Sample(9) }

(***************************************************************************)
(* Broken Trade Message: 24 bytes                                          *)
(***************************************************************************)

BrokenTradeMessage ==
    [ orderToken        : Sample(14),
      matchNumber       : Sample(9),
      brokenTradeReason : Sample(1) ]

EncodeBrokenTradeMessage(message) ==
    message.orderToken
        \o message.matchNumber
        \o message.brokenTradeReason

DecodeBrokenTradeMessage(bytes) ==
    LET orderToken == ReadBytes(bytes, 14) IN IF ~orderToken.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(orderToken.rest, 9) IN IF ~matchNumber.ok THEN Fail ELSE
    LET brokenTradeReason == ReadBytes(matchNumber.rest, 1) IN IF ~brokenTradeReason.ok THEN Fail ELSE
    Ok([ orderToken        |-> orderToken.value,
         matchNumber       |-> matchNumber.value,
         brokenTradeReason |-> brokenTradeReason.value ], brokenTradeReason.rest)

ZeroBrokenTradeMessage ==
    [ orderToken        |-> [i \in 1 .. 14 |-> 0],
      matchNumber       |-> [i \in 1 .. 9 |-> 0],
      brokenTradeReason |-> [i \in 1 .. 1 |-> 0] ]

(* Broken Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenTradeMessage ==
    { ZeroBrokenTradeMessage }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.orderToken = one] : one \in Sample(14) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.matchNumber = one] : one \in Sample(9) }
        \cup { [ZeroBrokenTradeMessage EXCEPT !.brokenTradeReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Executed With Reference Price Message: 51 bytes                         *)
(***************************************************************************)

ExecutedWithReferencePriceMessage ==
    [ orderTokenClientOrderId : Sample(14),
      shares                  : Sample(6),
      price                   : Sample(10),
      liquidity               : Sample(1),
      matchNumber             : Sample(9),
      referencePrice          : Sample(10),
      referencePriceType      : Sample(1) ]

EncodeExecutedWithReferencePriceMessage(message) ==
    message.orderTokenClientOrderId
        \o message.shares
        \o message.price
        \o message.liquidity
        \o message.matchNumber
        \o message.referencePrice
        \o message.referencePriceType

DecodeExecutedWithReferencePriceMessage(bytes) ==
    LET orderTokenClientOrderId == ReadBytes(bytes, 14) IN IF ~orderTokenClientOrderId.ok THEN Fail ELSE
    LET shares == ReadBytes(orderTokenClientOrderId.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET price == ReadBytes(shares.rest, 10) IN IF ~price.ok THEN Fail ELSE
    LET liquidity == ReadBytes(price.rest, 1) IN IF ~liquidity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(liquidity.rest, 9) IN IF ~matchNumber.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(matchNumber.rest, 10) IN IF ~referencePrice.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(referencePrice.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ orderTokenClientOrderId |-> orderTokenClientOrderId.value,
         shares                  |-> shares.value,
         price                   |-> price.value,
         liquidity               |-> liquidity.value,
         matchNumber             |-> matchNumber.value,
         referencePrice          |-> referencePrice.value,
         referencePriceType      |-> referencePriceType.value ], referencePriceType.rest)

ZeroExecutedWithReferencePriceMessage ==
    [ orderTokenClientOrderId |-> [i \in 1 .. 14 |-> 0],
      shares                  |-> [i \in 1 .. 6 |-> 0],
      price                   |-> [i \in 1 .. 10 |-> 0],
      liquidity               |-> [i \in 1 .. 1 |-> 0],
      matchNumber             |-> [i \in 1 .. 9 |-> 0],
      referencePrice          |-> [i \in 1 .. 10 |-> 0],
      referencePriceType      |-> [i \in 1 .. 1 |-> 0] ]

(* Executed With Reference Price Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutedWithReferencePriceMessage ==
    { ZeroExecutedWithReferencePriceMessage }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.orderTokenClientOrderId = one] : one \in Sample(14) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.price = one] : one \in Sample(10) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.liquidity = one] : one \in Sample(1) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.matchNumber = one] : one \in Sample(9) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.referencePrice = one] : one \in Sample(10) }
        \cup { [ZeroExecutedWithReferencePriceMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Correction Message: 41 bytes                                      *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ orderTokenClientOrderId : Sample(14),
      shares                  : Sample(6),
      price                   : Sample(10),
      liquidity               : Sample(1),
      matchNumber             : Sample(9),
      tradeCorrectionReason   : Sample(1) ]

EncodeTradeCorrectionMessage(message) ==
    message.orderTokenClientOrderId
        \o message.shares
        \o message.price
        \o message.liquidity
        \o message.matchNumber
        \o message.tradeCorrectionReason

DecodeTradeCorrectionMessage(bytes) ==
    LET orderTokenClientOrderId == ReadBytes(bytes, 14) IN IF ~orderTokenClientOrderId.ok THEN Fail ELSE
    LET shares == ReadBytes(orderTokenClientOrderId.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET price == ReadBytes(shares.rest, 10) IN IF ~price.ok THEN Fail ELSE
    LET liquidity == ReadBytes(price.rest, 1) IN IF ~liquidity.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(liquidity.rest, 9) IN IF ~matchNumber.ok THEN Fail ELSE
    LET tradeCorrectionReason == ReadBytes(matchNumber.rest, 1) IN IF ~tradeCorrectionReason.ok THEN Fail ELSE
    Ok([ orderTokenClientOrderId |-> orderTokenClientOrderId.value,
         shares                  |-> shares.value,
         price                   |-> price.value,
         liquidity               |-> liquidity.value,
         matchNumber             |-> matchNumber.value,
         tradeCorrectionReason   |-> tradeCorrectionReason.value ], tradeCorrectionReason.rest)

ZeroTradeCorrectionMessage ==
    [ orderTokenClientOrderId |-> [i \in 1 .. 14 |-> 0],
      shares                  |-> [i \in 1 .. 6 |-> 0],
      price                   |-> [i \in 1 .. 10 |-> 0],
      liquidity               |-> [i \in 1 .. 1 |-> 0],
      matchNumber             |-> [i \in 1 .. 9 |-> 0],
      tradeCorrectionReason   |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.orderTokenClientOrderId = one] : one \in Sample(14) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.price = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.liquidity = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.matchNumber = one] : one \in Sample(9) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.tradeCorrectionReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Sequenced Message, selected by Sequenced Message Type                   *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
AcceptedOrderMessageCode == 65  \* "A"
AcceptedOrderMessageWithCrossFunctionalityCode == 82  \* "R"
CanceledOrderMessageCode == 67  \* "C"
RejectedOrderMessageCode == 74  \* "J"
ExecutedOrderMessageCode == 69  \* "E"
BrokenTradeMessageCode == 66  \* "B"
ExecutedWithReferencePriceMessageCode == 71  \* "G"
TradeCorrectionMessageCode == 70  \* "F"

SequencedMessage ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {AcceptedOrderMessageCode}, body : AcceptedOrderMessage ]
        \cup [ tag : {AcceptedOrderMessageWithCrossFunctionalityCode}, body : AcceptedOrderMessageWithCrossFunctionality ]
        \cup [ tag : {CanceledOrderMessageCode}, body : CanceledOrderMessage ]
        \cup [ tag : {RejectedOrderMessageCode}, body : RejectedOrderMessage ]
        \cup [ tag : {ExecutedOrderMessageCode}, body : ExecutedOrderMessage ]
        \cup [ tag : {BrokenTradeMessageCode}, body : BrokenTradeMessage ]
        \cup [ tag : {ExecutedWithReferencePriceMessageCode}, body : ExecutedWithReferencePriceMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = AcceptedOrderMessageCode -> EncodeAcceptedOrderMessage(message.body)
      [] message.tag = AcceptedOrderMessageWithCrossFunctionalityCode -> EncodeAcceptedOrderMessageWithCrossFunctionality(message.body)
      [] message.tag = CanceledOrderMessageCode -> EncodeCanceledOrderMessage(message.body)
      [] message.tag = RejectedOrderMessageCode -> EncodeRejectedOrderMessage(message.body)
      [] message.tag = ExecutedOrderMessageCode -> EncodeExecutedOrderMessage(message.body)
      [] message.tag = BrokenTradeMessageCode -> EncodeBrokenTradeMessage(message.body)
      [] message.tag = ExecutedWithReferencePriceMessageCode -> EncodeExecutedWithReferencePriceMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = AcceptedOrderMessageCode -> DecodeAcceptedOrderMessage(bytes)
              [] tag = AcceptedOrderMessageWithCrossFunctionalityCode -> DecodeAcceptedOrderMessageWithCrossFunctionality(bytes)
              [] tag = CanceledOrderMessageCode -> DecodeCanceledOrderMessage(bytes)
              [] tag = RejectedOrderMessageCode -> DecodeRejectedOrderMessage(bytes)
              [] tag = ExecutedOrderMessageCode -> DecodeExecutedOrderMessage(bytes)
              [] tag = BrokenTradeMessageCode -> DecodeBrokenTradeMessage(bytes)
              [] tag = ExecutedWithReferencePriceMessageCode -> DecodeExecutedWithReferencePriceMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> AcceptedOrderMessageCode, body |-> one] : one \in CheckedAcceptedOrderMessage }
        \cup { [tag |-> AcceptedOrderMessageWithCrossFunctionalityCode, body |-> one] : one \in CheckedAcceptedOrderMessageWithCrossFunctionality }
        \cup { [tag |-> CanceledOrderMessageCode, body |-> one] : one \in CheckedCanceledOrderMessage }
        \cup { [tag |-> RejectedOrderMessageCode, body |-> one] : one \in CheckedRejectedOrderMessage }
        \cup { [tag |-> ExecutedOrderMessageCode, body |-> one] : one \in CheckedExecutedOrderMessage }
        \cup { [tag |-> BrokenTradeMessageCode, body |-> one] : one \in CheckedBrokenTradeMessage }
        \cup { [tag |-> ExecutedWithReferencePriceMessageCode, body |-> one] : one \in CheckedExecutedWithReferencePriceMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }

(***************************************************************************)
(* Sequenced Data Packet                                                   *)
(***************************************************************************)

SequencedDataPacket ==
    [ timestamp        : Sample(8),
      sequencedMessage : SequencedMessage ]

EncodeSequencedDataPacket(message) ==
    message.timestamp
        \o EncodeUIntBE(message.sequencedMessage.tag, 1)
        \o EncodeSequencedMessage(message.sequencedMessage)

DecodeSequencedDataPacket(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET sequencedMessageType == ReadUIntBE(timestamp.rest, 1) IN IF ~sequencedMessageType.ok THEN Fail ELSE
    LET sequencedMessage == DecodeSequencedMessage(sequencedMessageType.value, sequencedMessageType.rest) IN IF ~sequencedMessage.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         sequencedMessage |-> sequencedMessage.value ], sequencedMessage.rest)

ZeroSequencedDataPacket ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      sequencedMessage |-> ZeroSequencedMessage ]

(* Sequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedSequencedDataPacket ==
    { ZeroSequencedDataPacket }
        \cup { [ZeroSequencedDataPacket EXCEPT !.timestamp = one] : one \in Sample(8) }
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

(* Every Accepted Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAcceptedOrderMessage ==
    \A message \in CheckedAcceptedOrderMessage :
        LET read == DecodeAcceptedOrderMessage(EncodeAcceptedOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Accepted Order Message With Cross Functionality decodes back to what was encoded, and leaves nothing over *)
RoundTripAcceptedOrderMessageWithCrossFunctionality ==
    \A message \in CheckedAcceptedOrderMessageWithCrossFunctionality :
        LET read == DecodeAcceptedOrderMessageWithCrossFunctionality(EncodeAcceptedOrderMessageWithCrossFunctionality(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Canceled Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCanceledOrderMessage ==
    \A message \in CheckedCanceledOrderMessage :
        LET read == DecodeCanceledOrderMessage(EncodeCanceledOrderMessage(message))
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

(* Every Executed Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutedOrderMessage ==
    \A message \in CheckedExecutedOrderMessage :
        LET read == DecodeExecutedOrderMessage(EncodeExecutedOrderMessage(message))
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
    << [ value |-> [ eventCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Accepted Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAcceptedOrderMessage ==
    << [ value |-> [ orderTokenClientOrderId     |-> Placed(1, 14),
                     side                        |-> Placed(15, 1),
                     sharesOrderQty              |-> Placed(16, 6),
                     stockSymbol                 |-> Placed(22, 6),
                     price                       |-> Placed(28, 10),
                     timeInForce                 |-> Placed(38, 5),
                     firmClientId                |-> Placed(43, 4),
                     display                     |-> Placed(47, 1),
                     orderReferenceNumber        |-> Placed(48, 9),
                     minQty                      |-> Placed(57, 6),
                     maxFloor                    |-> Placed(63, 6),
                     pegType                     |-> Placed(69, 1),
                     pegDifferenceSign           |-> Placed(70, 1),
                     pegDifference               |-> Placed(71, 10),
                     discretionPrice             |-> Placed(81, 10),
                     discretionPegType           |-> Placed(91, 1),
                     discretionPegDifferenceSign |-> Placed(92, 1),
                     discretionPegDifference     |-> Placed(93, 10),
                     capacityRule80AIndicator    |-> Placed(103, 1),
                     randomReserve               |-> Placed(104, 6),
                     routeDestExecBroker         |-> Placed(110, 4),
                     custTerminalIdSenderSubId   |-> Placed(114, 32),
                     customerType                |-> Placed(146, 1) ],
         sent  |-> Placed(1, 146) ] >>

(* Accepted Order Message writes every byte where the model places it, and reads it from there *)
LayoutAcceptedOrderMessage ==
    \A at \in DOMAIN LaidAcceptedOrderMessage :
        LET laid == LaidAcceptedOrderMessage[at]
            read == DecodeAcceptedOrderMessage(laid.sent)
        IN  /\ EncodeAcceptedOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Accepted Order Message With Cross Functionality laid out: what each field holds, and the bytes the model sends it as *)
LaidAcceptedOrderMessageWithCrossFunctionality ==
    << [ value |-> [ orderTokenClientOrderId     |-> Placed(1, 14),
                     side                        |-> Placed(15, 1),
                     sharesOrderQty              |-> Placed(16, 6),
                     stockSymbol                 |-> Placed(22, 6),
                     price                       |-> Placed(28, 10),
                     timeInForce                 |-> Placed(38, 5),
                     firmClientId                |-> Placed(43, 4),
                     display                     |-> Placed(47, 1),
                     orderReferenceNumber        |-> Placed(48, 9),
                     minQty                      |-> Placed(57, 6),
                     maxFloor                    |-> Placed(63, 6),
                     pegType                     |-> Placed(69, 1),
                     pegDifferenceSign           |-> Placed(70, 1),
                     pegDifference               |-> Placed(71, 10),
                     discretionPrice             |-> Placed(81, 10),
                     discretionPegType           |-> Placed(91, 1),
                     discretionPegDifferenceSign |-> Placed(92, 1),
                     discretionPegDifference     |-> Placed(93, 10),
                     capacityRule80AIndicator    |-> Placed(103, 1),
                     randomReserve               |-> Placed(104, 6),
                     routeDestExecBroker         |-> Placed(110, 4),
                     custTerminalIdSenderSubId   |-> Placed(114, 32),
                     interMarketSweepEligibility |-> Placed(146, 1),
                     crossType                   |-> Placed(147, 1),
                     customerType                |-> Placed(148, 1) ],
         sent  |-> Placed(1, 148) ] >>

(* Accepted Order Message With Cross Functionality writes every byte where the model places it, and reads it from there *)
LayoutAcceptedOrderMessageWithCrossFunctionality ==
    \A at \in DOMAIN LaidAcceptedOrderMessageWithCrossFunctionality :
        LET laid == LaidAcceptedOrderMessageWithCrossFunctionality[at]
            read == DecodeAcceptedOrderMessageWithCrossFunctionality(laid.sent)
        IN  /\ EncodeAcceptedOrderMessageWithCrossFunctionality(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Canceled Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCanceledOrderMessage ==
    << [ value |-> [ orderTokenClientOrderId |-> Placed(1, 14),
                     shares                  |-> Placed(15, 6),
                     cancelReason            |-> Placed(21, 1) ],
         sent  |-> Placed(1, 21) ] >>

(* Canceled Order Message writes every byte where the model places it, and reads it from there *)
LayoutCanceledOrderMessage ==
    \A at \in DOMAIN LaidCanceledOrderMessage :
        LET laid == LaidCanceledOrderMessage[at]
            read == DecodeCanceledOrderMessage(laid.sent)
        IN  /\ EncodeCanceledOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rejected Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectedOrderMessage ==
    << [ value |-> [ orderTokenClientOrderId |-> Placed(1, 14),
                     rejectReason            |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Rejected Order Message writes every byte where the model places it, and reads it from there *)
LayoutRejectedOrderMessage ==
    \A at \in DOMAIN LaidRejectedOrderMessage :
        LET laid == LaidRejectedOrderMessage[at]
            read == DecodeRejectedOrderMessage(laid.sent)
        IN  /\ EncodeRejectedOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Executed Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutedOrderMessage ==
    << [ value |-> [ orderTokenClientOrderId |-> Placed(1, 14),
                     shares                  |-> Placed(15, 6),
                     price                   |-> Placed(21, 10),
                     liquidity               |-> Placed(31, 1),
                     matchNumber             |-> Placed(32, 9) ],
         sent  |-> Placed(1, 40) ] >>

(* Executed Order Message writes every byte where the model places it, and reads it from there *)
LayoutExecutedOrderMessage ==
    \A at \in DOMAIN LaidExecutedOrderMessage :
        LET laid == LaidExecutedOrderMessage[at]
            read == DecodeExecutedOrderMessage(laid.sent)
        IN  /\ EncodeExecutedOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenTradeMessage ==
    << [ value |-> [ orderToken        |-> Placed(1, 14),
                     matchNumber       |-> Placed(15, 9),
                     brokenTradeReason |-> Placed(24, 1) ],
         sent  |-> Placed(1, 24) ] >>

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
    << [ value |-> [ orderTokenClientOrderId |-> Placed(1, 14),
                     shares                  |-> Placed(15, 6),
                     price                   |-> Placed(21, 10),
                     liquidity               |-> Placed(31, 1),
                     matchNumber             |-> Placed(32, 9),
                     referencePrice          |-> Placed(41, 10),
                     referencePriceType      |-> Placed(51, 1) ],
         sent  |-> Placed(1, 51) ] >>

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
    << [ value |-> [ orderTokenClientOrderId |-> Placed(1, 14),
                     shares                  |-> Placed(15, 6),
                     price                   |-> Placed(21, 10),
                     liquidity               |-> Placed(31, 1),
                     matchNumber             |-> Placed(32, 9),
                     tradeCorrectionReason   |-> Placed(41, 1) ],
         sent  |-> Placed(1, 41) ] >>

(* Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionMessage ==
    \A at \in DOMAIN LaidTradeCorrectionMessage :
        LET laid == LaidTradeCorrectionMessage[at]
            read == DecodeTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Data Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedDataPacket ==
    LET first ==
            [ timestamp        |-> Placed(1, 8),
              sequencedMessage |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 8) \o <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> AcceptedOrderMessageCode, body |-> LaidAcceptedOrderMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<65>> \o LaidAcceptedOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> AcceptedOrderMessageWithCrossFunctionalityCode, body |-> LaidAcceptedOrderMessageWithCrossFunctionality[1].value]],
         sent  |-> Placed(1, 8) \o <<82>> \o LaidAcceptedOrderMessageWithCrossFunctionality[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> CanceledOrderMessageCode, body |-> LaidCanceledOrderMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<67>> \o LaidCanceledOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> RejectedOrderMessageCode, body |-> LaidRejectedOrderMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<74>> \o LaidRejectedOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> ExecutedOrderMessageCode, body |-> LaidExecutedOrderMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<69>> \o LaidExecutedOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> BrokenTradeMessageCode, body |-> LaidBrokenTradeMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<66>> \o LaidBrokenTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> ExecutedWithReferencePriceMessageCode, body |-> LaidExecutedWithReferencePriceMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<71>> \o LaidExecutedWithReferencePriceMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value]],
         sent  |-> Placed(1, 8) \o <<70>> \o LaidTradeCorrectionMessage[1].sent ] >>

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

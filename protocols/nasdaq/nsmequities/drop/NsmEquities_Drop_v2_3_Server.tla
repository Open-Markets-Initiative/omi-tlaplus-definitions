------------------- MODULE NsmEquities_Drop_v2_3_Server --------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Drop v2.3                                                      *)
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
(* Note: Text is as wide as what is left of Debug Packet, bar the 1 byte   *)
(* read after it: it is read as the bytes left of what its record was      *)
(* given, which the records above it keep those bytes back from.           *)
(*                                                                         *)
(* Note: Server Frame is closed by Soup Lf, so its body is read as the     *)
(* bytes ahead of the first 10 and written back with that byte after it,   *)
(* which is what lets a run of them be told apart.                         *)
(*                                                                         *)
(* Note: Server Frame is of no one width: each is read by its own fields,  *)
(* and since every reading of it takes at least 2 bytes off the reader the *)
(* run ends where the data does.                                           *)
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
    [ text : SampleBytes ]

EncodeDebugPacket(message) ==
    message.text

DecodeDebugPacket(bytes) ==
    LET text == Ok(bytes, << >>) IN IF ~text.ok THEN Fail ELSE
    Ok([ text |-> text.value ], text.rest)

ZeroDebugPacket ==
    [ text |-> << >> ]

(* Debug Packet at zero, then each field in turn at the values it is checked at *)
CheckedDebugPacket ==
    { ZeroDebugPacket }
        \cup { [ZeroDebugPacket EXCEPT !.text = one] : one \in SampleBytes }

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
(* New Order Accepted Message: 121 bytes                                   *)
(***************************************************************************)

NewOrderAcceptedMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      timeInForce           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      liquidityCode         : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodeNewOrderAcceptedMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.timeInForce
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.liquidityCode
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodeNewOrderAcceptedMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(separator10.rest, 12) IN IF ~timeInForce.ok THEN Fail ELSE
    LET separator11 == ReadBytes(timeInForce.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET liquidityCode == ReadBytes(separator12.rest, 1) IN IF ~liquidityCode.ok THEN Fail ELSE
    LET separator13 == ReadBytes(liquidityCode.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         timeInForce           |-> timeInForce.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         liquidityCode         |-> liquidityCode.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroNewOrderAcceptedMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      liquidityCode         |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* New Order Accepted Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderAcceptedMessage ==
    { ZeroNewOrderAcceptedMessage }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.timeInForce = one] : one \in Sample(12) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.liquidityCode = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderAcceptedMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Existing Order Executed Message: 121 bytes                              *)
(***************************************************************************)

ExistingOrderExecutedMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      matchNumber           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      liquidityCode         : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodeExistingOrderExecutedMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.matchNumber
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.liquidityCode
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodeExistingOrderExecutedMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(separator10.rest, 12) IN IF ~matchNumber.ok THEN Fail ELSE
    LET separator11 == ReadBytes(matchNumber.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET liquidityCode == ReadBytes(separator12.rest, 1) IN IF ~liquidityCode.ok THEN Fail ELSE
    LET separator13 == ReadBytes(liquidityCode.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         matchNumber           |-> matchNumber.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         liquidityCode         |-> liquidityCode.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroExistingOrderExecutedMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      matchNumber           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      liquidityCode         |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* Existing Order Executed Message at zero, then each field in turn at the values it is checked at *)
CheckedExistingOrderExecutedMessage ==
    { ZeroExistingOrderExecutedMessage }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.matchNumber = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.liquidityCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderExecutedMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Existing Order Canceled Message: 121 bytes                              *)
(***************************************************************************)

ExistingOrderCanceledMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      timeInForce           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      cancelReason          : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodeExistingOrderCanceledMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.timeInForce
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.cancelReason
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodeExistingOrderCanceledMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(separator10.rest, 12) IN IF ~timeInForce.ok THEN Fail ELSE
    LET separator11 == ReadBytes(timeInForce.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(separator12.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET separator13 == ReadBytes(cancelReason.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         timeInForce           |-> timeInForce.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         cancelReason          |-> cancelReason.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroExistingOrderCanceledMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      cancelReason          |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* Existing Order Canceled Message at zero, then each field in turn at the values it is checked at *)
CheckedExistingOrderCanceledMessage ==
    { ZeroExistingOrderCanceledMessage }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.timeInForce = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCanceledMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Previous Execution Broken Message: 121 bytes                            *)
(***************************************************************************)

PreviousExecutionBrokenMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      matchNumber           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      liquidityCode         : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodePreviousExecutionBrokenMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.matchNumber
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.liquidityCode
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodePreviousExecutionBrokenMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(separator10.rest, 12) IN IF ~matchNumber.ok THEN Fail ELSE
    LET separator11 == ReadBytes(matchNumber.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET liquidityCode == ReadBytes(separator12.rest, 1) IN IF ~liquidityCode.ok THEN Fail ELSE
    LET separator13 == ReadBytes(liquidityCode.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         matchNumber           |-> matchNumber.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         liquidityCode         |-> liquidityCode.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroPreviousExecutionBrokenMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      matchNumber           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      liquidityCode         |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* Previous Execution Broken Message at zero, then each field in turn at the values it is checked at *)
CheckedPreviousExecutionBrokenMessage ==
    { ZeroPreviousExecutionBrokenMessage }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.matchNumber = one] : one \in Sample(12) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.liquidityCode = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroPreviousExecutionBrokenMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Existing Order Replaced Message: 121 bytes                              *)
(***************************************************************************)

ExistingOrderReplacedMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      timeInForce           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      liquidityCode         : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodeExistingOrderReplacedMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.timeInForce
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.liquidityCode
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodeExistingOrderReplacedMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(separator10.rest, 12) IN IF ~timeInForce.ok THEN Fail ELSE
    LET separator11 == ReadBytes(timeInForce.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET liquidityCode == ReadBytes(separator12.rest, 1) IN IF ~liquidityCode.ok THEN Fail ELSE
    LET separator13 == ReadBytes(liquidityCode.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         timeInForce           |-> timeInForce.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         liquidityCode         |-> liquidityCode.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroExistingOrderReplacedMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      liquidityCode         |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* Existing Order Replaced Message at zero, then each field in turn at the values it is checked at *)
CheckedExistingOrderReplacedMessage ==
    { ZeroExistingOrderReplacedMessage }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.timeInForce = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.liquidityCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderReplacedMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Existing Order Modified Message: 121 bytes                              *)
(***************************************************************************)

ExistingOrderModifiedMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      timeInForce           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      liquidityCode         : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodeExistingOrderModifiedMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.timeInForce
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.liquidityCode
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodeExistingOrderModifiedMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(separator10.rest, 12) IN IF ~timeInForce.ok THEN Fail ELSE
    LET separator11 == ReadBytes(timeInForce.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET liquidityCode == ReadBytes(separator12.rest, 1) IN IF ~liquidityCode.ok THEN Fail ELSE
    LET separator13 == ReadBytes(liquidityCode.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         timeInForce           |-> timeInForce.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         liquidityCode         |-> liquidityCode.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroExistingOrderModifiedMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      liquidityCode         |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* Existing Order Modified Message at zero, then each field in turn at the values it is checked at *)
CheckedExistingOrderModifiedMessage ==
    { ZeroExistingOrderModifiedMessage }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.timeInForce = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.liquidityCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderModifiedMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Existing Order Cancelled Aiq Message: 121 bytes                         *)
(***************************************************************************)

ExistingOrderCancelledAiqMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      timeInForce           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      cancelReason          : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodeExistingOrderCancelledAiqMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.timeInForce
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.cancelReason
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodeExistingOrderCancelledAiqMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(separator10.rest, 12) IN IF ~timeInForce.ok THEN Fail ELSE
    LET separator11 == ReadBytes(timeInForce.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET cancelReason == ReadBytes(separator12.rest, 1) IN IF ~cancelReason.ok THEN Fail ELSE
    LET separator13 == ReadBytes(cancelReason.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         timeInForce           |-> timeInForce.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         cancelReason          |-> cancelReason.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroExistingOrderCancelledAiqMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      timeInForce           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      cancelReason          |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* Existing Order Cancelled Aiq Message at zero, then each field in turn at the values it is checked at *)
CheckedExistingOrderCancelledAiqMessage ==
    { ZeroExistingOrderCancelledAiqMessage }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.timeInForce = one] : one \in Sample(12) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.cancelReason = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroExistingOrderCancelledAiqMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Correction Message: 121 bytes                                     *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ separator1            : Sample(1),
      source                : Sample(6),
      separator2            : Sample(1),
      orderToken            : Sample(15),
      separator3            : Sample(1),
      replacedToken         : Sample(10),
      separator4            : Sample(1),
      buySell               : Sample(1),
      separator5            : Sample(1),
      shares                : Sample(6),
      separator6            : Sample(1),
      stock                 : Sample(8),
      separator7            : Sample(1),
      price                 : Sample(11),
      separator8            : Sample(1),
      firm                  : Sample(4),
      separator9            : Sample(1),
      reference             : Sample(12),
      separator10           : Sample(1),
      matchNumber           : Sample(12),
      separator11           : Sample(1),
      capacity              : Sample(1),
      separator12           : Sample(1),
      liquidityCode         : Sample(1),
      separator13           : Sample(1),
      clearingCode          : Sample(1),
      separator14           : Sample(1),
      isoFlag               : Sample(1),
      separator15           : Sample(1),
      display               : Sample(1),
      separator16           : Sample(1),
      bboWeightingIndicator : Sample(1),
      separator17           : Sample(1),
      referencePrice        : Sample(11),
      separator18           : Sample(1),
      referencePriceType    : Sample(1) ]

EncodeTradeCorrectionMessage(message) ==
    message.separator1
        \o message.source
        \o message.separator2
        \o message.orderToken
        \o message.separator3
        \o message.replacedToken
        \o message.separator4
        \o message.buySell
        \o message.separator5
        \o message.shares
        \o message.separator6
        \o message.stock
        \o message.separator7
        \o message.price
        \o message.separator8
        \o message.firm
        \o message.separator9
        \o message.reference
        \o message.separator10
        \o message.matchNumber
        \o message.separator11
        \o message.capacity
        \o message.separator12
        \o message.liquidityCode
        \o message.separator13
        \o message.clearingCode
        \o message.separator14
        \o message.isoFlag
        \o message.separator15
        \o message.display
        \o message.separator16
        \o message.bboWeightingIndicator
        \o message.separator17
        \o message.referencePrice
        \o message.separator18
        \o message.referencePriceType

DecodeTradeCorrectionMessage(bytes) ==
    LET separator1 == ReadBytes(bytes, 1) IN IF ~separator1.ok THEN Fail ELSE
    LET source == ReadBytes(separator1.rest, 6) IN IF ~source.ok THEN Fail ELSE
    LET separator2 == ReadBytes(source.rest, 1) IN IF ~separator2.ok THEN Fail ELSE
    LET orderToken == ReadBytes(separator2.rest, 15) IN IF ~orderToken.ok THEN Fail ELSE
    LET separator3 == ReadBytes(orderToken.rest, 1) IN IF ~separator3.ok THEN Fail ELSE
    LET replacedToken == ReadBytes(separator3.rest, 10) IN IF ~replacedToken.ok THEN Fail ELSE
    LET separator4 == ReadBytes(replacedToken.rest, 1) IN IF ~separator4.ok THEN Fail ELSE
    LET buySell == ReadBytes(separator4.rest, 1) IN IF ~buySell.ok THEN Fail ELSE
    LET separator5 == ReadBytes(buySell.rest, 1) IN IF ~separator5.ok THEN Fail ELSE
    LET shares == ReadBytes(separator5.rest, 6) IN IF ~shares.ok THEN Fail ELSE
    LET separator6 == ReadBytes(shares.rest, 1) IN IF ~separator6.ok THEN Fail ELSE
    LET stock == ReadBytes(separator6.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET separator7 == ReadBytes(stock.rest, 1) IN IF ~separator7.ok THEN Fail ELSE
    LET price == ReadBytes(separator7.rest, 11) IN IF ~price.ok THEN Fail ELSE
    LET separator8 == ReadBytes(price.rest, 1) IN IF ~separator8.ok THEN Fail ELSE
    LET firm == ReadBytes(separator8.rest, 4) IN IF ~firm.ok THEN Fail ELSE
    LET separator9 == ReadBytes(firm.rest, 1) IN IF ~separator9.ok THEN Fail ELSE
    LET reference == ReadBytes(separator9.rest, 12) IN IF ~reference.ok THEN Fail ELSE
    LET separator10 == ReadBytes(reference.rest, 1) IN IF ~separator10.ok THEN Fail ELSE
    LET matchNumber == ReadBytes(separator10.rest, 12) IN IF ~matchNumber.ok THEN Fail ELSE
    LET separator11 == ReadBytes(matchNumber.rest, 1) IN IF ~separator11.ok THEN Fail ELSE
    LET capacity == ReadBytes(separator11.rest, 1) IN IF ~capacity.ok THEN Fail ELSE
    LET separator12 == ReadBytes(capacity.rest, 1) IN IF ~separator12.ok THEN Fail ELSE
    LET liquidityCode == ReadBytes(separator12.rest, 1) IN IF ~liquidityCode.ok THEN Fail ELSE
    LET separator13 == ReadBytes(liquidityCode.rest, 1) IN IF ~separator13.ok THEN Fail ELSE
    LET clearingCode == ReadBytes(separator13.rest, 1) IN IF ~clearingCode.ok THEN Fail ELSE
    LET separator14 == ReadBytes(clearingCode.rest, 1) IN IF ~separator14.ok THEN Fail ELSE
    LET isoFlag == ReadBytes(separator14.rest, 1) IN IF ~isoFlag.ok THEN Fail ELSE
    LET separator15 == ReadBytes(isoFlag.rest, 1) IN IF ~separator15.ok THEN Fail ELSE
    LET display == ReadBytes(separator15.rest, 1) IN IF ~display.ok THEN Fail ELSE
    LET separator16 == ReadBytes(display.rest, 1) IN IF ~separator16.ok THEN Fail ELSE
    LET bboWeightingIndicator == ReadBytes(separator16.rest, 1) IN IF ~bboWeightingIndicator.ok THEN Fail ELSE
    LET separator17 == ReadBytes(bboWeightingIndicator.rest, 1) IN IF ~separator17.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(separator17.rest, 11) IN IF ~referencePrice.ok THEN Fail ELSE
    LET separator18 == ReadBytes(referencePrice.rest, 1) IN IF ~separator18.ok THEN Fail ELSE
    LET referencePriceType == ReadBytes(separator18.rest, 1) IN IF ~referencePriceType.ok THEN Fail ELSE
    Ok([ separator1            |-> separator1.value,
         source                |-> source.value,
         separator2            |-> separator2.value,
         orderToken            |-> orderToken.value,
         separator3            |-> separator3.value,
         replacedToken         |-> replacedToken.value,
         separator4            |-> separator4.value,
         buySell               |-> buySell.value,
         separator5            |-> separator5.value,
         shares                |-> shares.value,
         separator6            |-> separator6.value,
         stock                 |-> stock.value,
         separator7            |-> separator7.value,
         price                 |-> price.value,
         separator8            |-> separator8.value,
         firm                  |-> firm.value,
         separator9            |-> separator9.value,
         reference             |-> reference.value,
         separator10           |-> separator10.value,
         matchNumber           |-> matchNumber.value,
         separator11           |-> separator11.value,
         capacity              |-> capacity.value,
         separator12           |-> separator12.value,
         liquidityCode         |-> liquidityCode.value,
         separator13           |-> separator13.value,
         clearingCode          |-> clearingCode.value,
         separator14           |-> separator14.value,
         isoFlag               |-> isoFlag.value,
         separator15           |-> separator15.value,
         display               |-> display.value,
         separator16           |-> separator16.value,
         bboWeightingIndicator |-> bboWeightingIndicator.value,
         separator17           |-> separator17.value,
         referencePrice        |-> referencePrice.value,
         separator18           |-> separator18.value,
         referencePriceType    |-> referencePriceType.value ], referencePriceType.rest)

ZeroTradeCorrectionMessage ==
    [ separator1            |-> [i \in 1 .. 1 |-> 0],
      source                |-> [i \in 1 .. 6 |-> 0],
      separator2            |-> [i \in 1 .. 1 |-> 0],
      orderToken            |-> [i \in 1 .. 15 |-> 0],
      separator3            |-> [i \in 1 .. 1 |-> 0],
      replacedToken         |-> [i \in 1 .. 10 |-> 0],
      separator4            |-> [i \in 1 .. 1 |-> 0],
      buySell               |-> [i \in 1 .. 1 |-> 0],
      separator5            |-> [i \in 1 .. 1 |-> 0],
      shares                |-> [i \in 1 .. 6 |-> 0],
      separator6            |-> [i \in 1 .. 1 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      separator7            |-> [i \in 1 .. 1 |-> 0],
      price                 |-> [i \in 1 .. 11 |-> 0],
      separator8            |-> [i \in 1 .. 1 |-> 0],
      firm                  |-> [i \in 1 .. 4 |-> 0],
      separator9            |-> [i \in 1 .. 1 |-> 0],
      reference             |-> [i \in 1 .. 12 |-> 0],
      separator10           |-> [i \in 1 .. 1 |-> 0],
      matchNumber           |-> [i \in 1 .. 12 |-> 0],
      separator11           |-> [i \in 1 .. 1 |-> 0],
      capacity              |-> [i \in 1 .. 1 |-> 0],
      separator12           |-> [i \in 1 .. 1 |-> 0],
      liquidityCode         |-> [i \in 1 .. 1 |-> 0],
      separator13           |-> [i \in 1 .. 1 |-> 0],
      clearingCode          |-> [i \in 1 .. 1 |-> 0],
      separator14           |-> [i \in 1 .. 1 |-> 0],
      isoFlag               |-> [i \in 1 .. 1 |-> 0],
      separator15           |-> [i \in 1 .. 1 |-> 0],
      display               |-> [i \in 1 .. 1 |-> 0],
      separator16           |-> [i \in 1 .. 1 |-> 0],
      bboWeightingIndicator |-> [i \in 1 .. 1 |-> 0],
      separator17           |-> [i \in 1 .. 1 |-> 0],
      referencePrice        |-> [i \in 1 .. 11 |-> 0],
      separator18           |-> [i \in 1 .. 1 |-> 0],
      referencePriceType    |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.source = one] : one \in Sample(6) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.orderToken = one] : one \in Sample(15) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator3 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.replacedToken = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator4 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.buySell = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator5 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.shares = one] : one \in Sample(6) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator6 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator7 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.price = one] : one \in Sample(11) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator8 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.firm = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator9 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.reference = one] : one \in Sample(12) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator10 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.matchNumber = one] : one \in Sample(12) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator11 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.capacity = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator12 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.liquidityCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator13 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.clearingCode = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator14 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.isoFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator15 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.display = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator16 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.bboWeightingIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator17 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.referencePrice = one] : one \in Sample(11) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.separator18 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.referencePriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Sequenced Message, selected by Message Type                             *)
(***************************************************************************)

NewOrderAcceptedMessageCode == 65  \* "A"
ExistingOrderExecutedMessageCode == 69  \* "E"
ExistingOrderCanceledMessageCode == 88  \* "X"
PreviousExecutionBrokenMessageCode == 66  \* "B"
ExistingOrderReplacedMessageCode == 85  \* "U"
ExistingOrderModifiedMessageCode == 77  \* "M"
ExistingOrderCancelledAiqMessageCode == 89  \* "Y"
TradeCorrectionMessageCode == 67  \* "C"

SequencedMessage ==
    [ tag : {NewOrderAcceptedMessageCode}, body : NewOrderAcceptedMessage ]
        \cup [ tag : {ExistingOrderExecutedMessageCode}, body : ExistingOrderExecutedMessage ]
        \cup [ tag : {ExistingOrderCanceledMessageCode}, body : ExistingOrderCanceledMessage ]
        \cup [ tag : {PreviousExecutionBrokenMessageCode}, body : PreviousExecutionBrokenMessage ]
        \cup [ tag : {ExistingOrderReplacedMessageCode}, body : ExistingOrderReplacedMessage ]
        \cup [ tag : {ExistingOrderModifiedMessageCode}, body : ExistingOrderModifiedMessage ]
        \cup [ tag : {ExistingOrderCancelledAiqMessageCode}, body : ExistingOrderCancelledAiqMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]

EncodeSequencedMessage(message) ==
    CASE message.tag = NewOrderAcceptedMessageCode -> EncodeNewOrderAcceptedMessage(message.body)
      [] message.tag = ExistingOrderExecutedMessageCode -> EncodeExistingOrderExecutedMessage(message.body)
      [] message.tag = ExistingOrderCanceledMessageCode -> EncodeExistingOrderCanceledMessage(message.body)
      [] message.tag = PreviousExecutionBrokenMessageCode -> EncodePreviousExecutionBrokenMessage(message.body)
      [] message.tag = ExistingOrderReplacedMessageCode -> EncodeExistingOrderReplacedMessage(message.body)
      [] message.tag = ExistingOrderModifiedMessageCode -> EncodeExistingOrderModifiedMessage(message.body)
      [] message.tag = ExistingOrderCancelledAiqMessageCode -> EncodeExistingOrderCancelledAiqMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)

DecodeSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = NewOrderAcceptedMessageCode -> DecodeNewOrderAcceptedMessage(bytes)
              [] tag = ExistingOrderExecutedMessageCode -> DecodeExistingOrderExecutedMessage(bytes)
              [] tag = ExistingOrderCanceledMessageCode -> DecodeExistingOrderCanceledMessage(bytes)
              [] tag = PreviousExecutionBrokenMessageCode -> DecodePreviousExecutionBrokenMessage(bytes)
              [] tag = ExistingOrderReplacedMessageCode -> DecodeExistingOrderReplacedMessage(bytes)
              [] tag = ExistingOrderModifiedMessageCode -> DecodeExistingOrderModifiedMessage(bytes)
              [] tag = ExistingOrderCancelledAiqMessageCode -> DecodeExistingOrderCancelledAiqMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessage == [tag |-> NewOrderAcceptedMessageCode, body |-> ZeroNewOrderAcceptedMessage]

(* Each Sequenced Message in turn, at the values the message it names is checked at *)
CheckedSequencedMessage ==
    { [tag |-> NewOrderAcceptedMessageCode, body |-> one] : one \in CheckedNewOrderAcceptedMessage }
        \cup { [tag |-> ExistingOrderExecutedMessageCode, body |-> one] : one \in CheckedExistingOrderExecutedMessage }
        \cup { [tag |-> ExistingOrderCanceledMessageCode, body |-> one] : one \in CheckedExistingOrderCanceledMessage }
        \cup { [tag |-> PreviousExecutionBrokenMessageCode, body |-> one] : one \in CheckedPreviousExecutionBrokenMessage }
        \cup { [tag |-> ExistingOrderReplacedMessageCode, body |-> one] : one \in CheckedExistingOrderReplacedMessage }
        \cup { [tag |-> ExistingOrderModifiedMessageCode, body |-> one] : one \in CheckedExistingOrderModifiedMessage }
        \cup { [tag |-> ExistingOrderCancelledAiqMessageCode, body |-> one] : one \in CheckedExistingOrderCancelledAiqMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }

(***************************************************************************)
(* Sequenced Data Packet                                                   *)
(***************************************************************************)

SequencedDataPacket ==
    [ timeStamp        : Sample(9),
      comma            : Sample(1),
      sequencedMessage : SequencedMessage ]

EncodeSequencedDataPacket(message) ==
    message.timeStamp
        \o message.comma
        \o EncodeUIntBE(message.sequencedMessage.tag, 1)
        \o EncodeSequencedMessage(message.sequencedMessage)

DecodeSequencedDataPacket(bytes) ==
    LET timeStamp == ReadBytes(bytes, 9) IN IF ~timeStamp.ok THEN Fail ELSE
    LET comma == ReadBytes(timeStamp.rest, 1) IN IF ~comma.ok THEN Fail ELSE
    LET messageType == ReadUIntBE(comma.rest, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET sequencedMessage == DecodeSequencedMessage(messageType.value, messageType.rest) IN IF ~sequencedMessage.ok THEN Fail ELSE
    Ok([ timeStamp        |-> timeStamp.value,
         comma            |-> comma.value,
         sequencedMessage |-> sequencedMessage.value ], sequencedMessage.rest)

ZeroSequencedDataPacket ==
    [ timeStamp        |-> [i \in 1 .. 9 |-> 0],
      comma            |-> [i \in 1 .. 1 |-> 0],
      sequencedMessage |-> ZeroSequencedMessage ]

(* Sequenced Data Packet at zero, then each field in turn at the values it is checked at *)
CheckedSequencedDataPacket ==
    { ZeroSequencedDataPacket }
        \cup { [ZeroSequencedDataPacket EXCEPT !.timeStamp = one] : one \in Sample(9) }
        \cup { [ZeroSequencedDataPacket EXCEPT !.comma = one] : one \in Sample(1) }
        \cup { [ZeroSequencedDataPacket EXCEPT !.sequencedMessage = one] : one \in CheckedSequencedMessage }

(***************************************************************************)
(* Server Payload, selected by Server Packet Type                          *)
(***************************************************************************)

DebugPacketCode == 43  \* "+"
LoginAcceptedPacketCode == 65  \* "A"
LoginRejectedPacketCode == 74  \* "J"
SequencedDataPacketCode == 83  \* "S"

ServerPayload ==
    [ tag : {DebugPacketCode}, body : DebugPacket ]
        \cup [ tag : {LoginAcceptedPacketCode}, body : LoginAcceptedPacket ]
        \cup [ tag : {LoginRejectedPacketCode}, body : LoginRejectedPacket ]
        \cup [ tag : {SequencedDataPacketCode}, body : SequencedDataPacket ]

EncodeServerPayload(message) ==
    CASE message.tag = DebugPacketCode -> EncodeDebugPacket(message.body)
      [] message.tag = LoginAcceptedPacketCode -> EncodeLoginAcceptedPacket(message.body)
      [] message.tag = LoginRejectedPacketCode -> EncodeLoginRejectedPacket(message.body)
      [] message.tag = SequencedDataPacketCode -> EncodeSequencedDataPacket(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = DebugPacketCode -> DecodeDebugPacket(bytes)
              [] tag = LoginAcceptedPacketCode -> DecodeLoginAcceptedPacket(bytes)
              [] tag = LoginRejectedPacketCode -> DecodeLoginRejectedPacket(bytes)
              [] tag = SequencedDataPacketCode -> DecodeSequencedDataPacket(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> DebugPacketCode, body |-> one] : one \in CheckedDebugPacket }
        \cup { [tag |-> LoginAcceptedPacketCode, body |-> one] : one \in CheckedLoginAcceptedPacket }
        \cup { [tag |-> LoginRejectedPacketCode, body |-> one] : one \in CheckedLoginRejectedPacket }
        \cup { [tag |-> SequencedDataPacketCode, body |-> one] : one \in CheckedSequencedDataPacket }

(***************************************************************************)
(* Server Frame, closed by Soup Lf                                         *)
(***************************************************************************)

ServerFrame ==
    [ serverPayload : ServerPayload ]

EncodeServerFrameBody(message) ==
    EncodeUIntBE(message.serverPayload.tag, 1)
        \o EncodeServerPayload(message.serverPayload)

(* Soup Lf closes the record, so it is written after the body it closes *)
EncodeServerFrame(message) == EncodeServerFrameBody(message) \o <<10>>

DecodeServerFrameBody(bytes) ==
    LET serverPacketType == ReadUIntBE(bytes, 1) IN IF ~serverPacketType.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(serverPacketType.value, serverPacketType.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ serverPayload |-> serverPayload.value ], serverPayload.rest)

(* Soup Lf closes the record, so the body is the bytes ahead of the first one *)
DecodeServerFrame(bytes) ==
    LET closed == ReadClosed(bytes, 10) IN IF ~closed.ok THEN Fail ELSE
    LET body == DecodeServerFrameBody(closed.value)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, closed.rest)

ZeroServerFrame ==
    [ serverPayload |-> ZeroServerPayload ]

(* Server Frame at zero, then each field in turn at the values it is checked at *)
CheckedServerFrame ==
    { ZeroServerFrame }
        \cup { [ZeroServerFrame EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

(* A run of Server Frame, written one after another *)
RECURSIVE EncodeServerFrameList(_)
EncodeServerFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeServerFrame(Head(messages)) \o EncodeServerFrameList(Tail(messages))

(* As many Server Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadServerFrameAll(_)
ReadServerFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeServerFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadServerFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Server Frame of each kind, for the lists that carry them *)
OneServerFrame ==
    { [ZeroServerFrame EXCEPT !.serverPayload = [tag |-> DebugPacketCode, body |-> ZeroDebugPacket]],
      [ZeroServerFrame EXCEPT !.serverPayload = [tag |-> LoginAcceptedPacketCode, body |-> ZeroLoginAcceptedPacket]],
      [ZeroServerFrame EXCEPT !.serverPayload = [tag |-> LoginRejectedPacketCode, body |-> ZeroLoginRejectedPacket]],
      [ZeroServerFrame EXCEPT !.serverPayload = [tag |-> SequencedDataPacketCode, body |-> ZeroSequencedDataPacket]] }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverFrame : SampleLists(OneServerFrame) ]

EncodeServerPacket(message) ==
    EncodeServerFrameList(message.serverFrame)

DecodeServerPacket(bytes) ==
    LET serverFrame == ReadServerFrameAll(bytes) IN IF ~serverFrame.ok THEN Fail ELSE
    Ok([ serverFrame |-> serverFrame.value ], serverFrame.rest)

ZeroServerPacket ==
    [ serverFrame |-> << >> ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverFrame = one] : one \in SampleLists(OneServerFrame) }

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

(* Every New Order Accepted Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderAcceptedMessage ==
    \A message \in CheckedNewOrderAcceptedMessage :
        LET read == DecodeNewOrderAcceptedMessage(EncodeNewOrderAcceptedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Existing Order Executed Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExistingOrderExecutedMessage ==
    \A message \in CheckedExistingOrderExecutedMessage :
        LET read == DecodeExistingOrderExecutedMessage(EncodeExistingOrderExecutedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Existing Order Canceled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExistingOrderCanceledMessage ==
    \A message \in CheckedExistingOrderCanceledMessage :
        LET read == DecodeExistingOrderCanceledMessage(EncodeExistingOrderCanceledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Previous Execution Broken Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPreviousExecutionBrokenMessage ==
    \A message \in CheckedPreviousExecutionBrokenMessage :
        LET read == DecodePreviousExecutionBrokenMessage(EncodePreviousExecutionBrokenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Existing Order Replaced Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExistingOrderReplacedMessage ==
    \A message \in CheckedExistingOrderReplacedMessage :
        LET read == DecodeExistingOrderReplacedMessage(EncodeExistingOrderReplacedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Existing Order Modified Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExistingOrderModifiedMessage ==
    \A message \in CheckedExistingOrderModifiedMessage :
        LET read == DecodeExistingOrderModifiedMessage(EncodeExistingOrderModifiedMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Existing Order Cancelled Aiq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExistingOrderCancelledAiqMessage ==
    \A message \in CheckedExistingOrderCancelledAiqMessage :
        LET read == DecodeExistingOrderCancelledAiqMessage(EncodeExistingOrderCancelledAiqMessage(message))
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

(* Every Server Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripServerFrame ==
    \A message \in CheckedServerFrame :
        LET read == DecodeServerFrame(EncodeServerFrame(message))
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

(* A Sequenced Message is selected by the Message Type it is written under *)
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

(* No Server Frame writes the Soup Lf that closes it inside its own body, so *)
(* the first one found is the end of the record. Checked over the messages below, which *)
(* is weaker than a proof that none could. *)
ClosesServerFrame ==
    \A message \in CheckedServerFrame :
        LET body == EncodeServerFrameBody(message)
        IN  \A i \in 1 .. Len(body) : body[i] # 10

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
(* A byte of 10 would end what holds it, so it is written 128 further round *)
Placed(first, width) ==
    [index \in 1 .. width |->
        LET held == (first + index - 1) % 256
        IN  IF held \in {10} THEN (held + 128) % 256 ELSE held]

(* Debug Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidDebugPacket ==
    << [ value |-> [ text |-> Placed(1, 3) ],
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

(* New Order Accepted Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderAcceptedMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     timeInForce           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     liquidityCode         |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

(* New Order Accepted Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderAcceptedMessage ==
    \A at \in DOMAIN LaidNewOrderAcceptedMessage :
        LET laid == LaidNewOrderAcceptedMessage[at]
            read == DecodeNewOrderAcceptedMessage(laid.sent)
        IN  /\ EncodeNewOrderAcceptedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Existing Order Executed Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExistingOrderExecutedMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     matchNumber           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     liquidityCode         |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

(* Existing Order Executed Message writes every byte where the model places it, and reads it from there *)
LayoutExistingOrderExecutedMessage ==
    \A at \in DOMAIN LaidExistingOrderExecutedMessage :
        LET laid == LaidExistingOrderExecutedMessage[at]
            read == DecodeExistingOrderExecutedMessage(laid.sent)
        IN  /\ EncodeExistingOrderExecutedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Existing Order Canceled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExistingOrderCanceledMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     timeInForce           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     cancelReason          |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

(* Existing Order Canceled Message writes every byte where the model places it, and reads it from there *)
LayoutExistingOrderCanceledMessage ==
    \A at \in DOMAIN LaidExistingOrderCanceledMessage :
        LET laid == LaidExistingOrderCanceledMessage[at]
            read == DecodeExistingOrderCanceledMessage(laid.sent)
        IN  /\ EncodeExistingOrderCanceledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Previous Execution Broken Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPreviousExecutionBrokenMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     matchNumber           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     liquidityCode         |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

(* Previous Execution Broken Message writes every byte where the model places it, and reads it from there *)
LayoutPreviousExecutionBrokenMessage ==
    \A at \in DOMAIN LaidPreviousExecutionBrokenMessage :
        LET laid == LaidPreviousExecutionBrokenMessage[at]
            read == DecodePreviousExecutionBrokenMessage(laid.sent)
        IN  /\ EncodePreviousExecutionBrokenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Existing Order Replaced Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExistingOrderReplacedMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     timeInForce           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     liquidityCode         |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

(* Existing Order Replaced Message writes every byte where the model places it, and reads it from there *)
LayoutExistingOrderReplacedMessage ==
    \A at \in DOMAIN LaidExistingOrderReplacedMessage :
        LET laid == LaidExistingOrderReplacedMessage[at]
            read == DecodeExistingOrderReplacedMessage(laid.sent)
        IN  /\ EncodeExistingOrderReplacedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Existing Order Modified Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExistingOrderModifiedMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     timeInForce           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     liquidityCode         |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

(* Existing Order Modified Message writes every byte where the model places it, and reads it from there *)
LayoutExistingOrderModifiedMessage ==
    \A at \in DOMAIN LaidExistingOrderModifiedMessage :
        LET laid == LaidExistingOrderModifiedMessage[at]
            read == DecodeExistingOrderModifiedMessage(laid.sent)
        IN  /\ EncodeExistingOrderModifiedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Existing Order Cancelled Aiq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExistingOrderCancelledAiqMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     timeInForce           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     cancelReason          |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

(* Existing Order Cancelled Aiq Message writes every byte where the model places it, and reads it from there *)
LayoutExistingOrderCancelledAiqMessage ==
    \A at \in DOMAIN LaidExistingOrderCancelledAiqMessage :
        LET laid == LaidExistingOrderCancelledAiqMessage[at]
            read == DecodeExistingOrderCancelledAiqMessage(laid.sent)
        IN  /\ EncodeExistingOrderCancelledAiqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionMessage ==
    << [ value |-> [ separator1            |-> Placed(1, 1),
                     source                |-> Placed(2, 6),
                     separator2            |-> Placed(8, 1),
                     orderToken            |-> Placed(9, 15),
                     separator3            |-> Placed(24, 1),
                     replacedToken         |-> Placed(25, 10),
                     separator4            |-> Placed(35, 1),
                     buySell               |-> Placed(36, 1),
                     separator5            |-> Placed(37, 1),
                     shares                |-> Placed(38, 6),
                     separator6            |-> Placed(44, 1),
                     stock                 |-> Placed(45, 8),
                     separator7            |-> Placed(53, 1),
                     price                 |-> Placed(54, 11),
                     separator8            |-> Placed(65, 1),
                     firm                  |-> Placed(66, 4),
                     separator9            |-> Placed(70, 1),
                     reference             |-> Placed(71, 12),
                     separator10           |-> Placed(83, 1),
                     matchNumber           |-> Placed(84, 12),
                     separator11           |-> Placed(96, 1),
                     capacity              |-> Placed(97, 1),
                     separator12           |-> Placed(98, 1),
                     liquidityCode         |-> Placed(99, 1),
                     separator13           |-> Placed(100, 1),
                     clearingCode          |-> Placed(101, 1),
                     separator14           |-> Placed(102, 1),
                     isoFlag               |-> Placed(103, 1),
                     separator15           |-> Placed(104, 1),
                     display               |-> Placed(105, 1),
                     separator16           |-> Placed(106, 1),
                     bboWeightingIndicator |-> Placed(107, 1),
                     separator17           |-> Placed(108, 1),
                     referencePrice        |-> Placed(109, 11),
                     separator18           |-> Placed(120, 1),
                     referencePriceType    |-> Placed(121, 1) ],
         sent  |-> Placed(1, 121) ] >>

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
            [ timeStamp        |-> Placed(1, 9),
              comma            |-> Placed(10, 1),
              sequencedMessage |-> [tag |-> NewOrderAcceptedMessageCode, body |-> LaidNewOrderAcceptedMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o <<65>> \o LaidNewOrderAcceptedMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> ExistingOrderExecutedMessageCode, body |-> LaidExistingOrderExecutedMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<69>> \o LaidExistingOrderExecutedMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> ExistingOrderCanceledMessageCode, body |-> LaidExistingOrderCanceledMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<88>> \o LaidExistingOrderCanceledMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> PreviousExecutionBrokenMessageCode, body |-> LaidPreviousExecutionBrokenMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<66>> \o LaidPreviousExecutionBrokenMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> ExistingOrderReplacedMessageCode, body |-> LaidExistingOrderReplacedMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<85>> \o LaidExistingOrderReplacedMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> ExistingOrderModifiedMessageCode, body |-> LaidExistingOrderModifiedMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<77>> \o LaidExistingOrderModifiedMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> ExistingOrderCancelledAiqMessageCode, body |-> LaidExistingOrderCancelledAiqMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<89>> \o LaidExistingOrderCancelledAiqMessage[1].sent ],
       [ value |-> [first EXCEPT !.sequencedMessage = [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<67>> \o LaidTradeCorrectionMessage[1].sent ] >>

(* Sequenced Data Packet writes every byte where the model places it, and reads it from there *)
LayoutSequencedDataPacket ==
    \A at \in DOMAIN LaidSequencedDataPacket :
        LET laid == LaidSequencedDataPacket[at]
            read == DecodeSequencedDataPacket(laid.sent)
        IN  /\ EncodeSequencedDataPacket(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidServerFrame ==
    << [ value |-> [ serverPayload |-> [tag |-> DebugPacketCode, body |-> LaidDebugPacket[1].value] ],
         sent  |-> <<43>> \o LaidDebugPacket[1].sent \o <<10>> ],
       [ value |-> [ serverPayload |-> [tag |-> LoginAcceptedPacketCode, body |-> LaidLoginAcceptedPacket[1].value] ],
         sent  |-> <<65>> \o LaidLoginAcceptedPacket[1].sent \o <<10>> ],
       [ value |-> [ serverPayload |-> [tag |-> LoginRejectedPacketCode, body |-> LaidLoginRejectedPacket[1].value] ],
         sent  |-> <<74>> \o LaidLoginRejectedPacket[1].sent \o <<10>> ],
       [ value |-> [ serverPayload |-> [tag |-> SequencedDataPacketCode, body |-> LaidSequencedDataPacket[1].value] ],
         sent  |-> <<83>> \o LaidSequencedDataPacket[1].sent \o <<10>> ] >>

(* Server Frame writes every byte where the model places it, and reads it from there *)
LayoutServerFrame ==
    \A at \in DOMAIN LaidServerFrame :
        LET laid == LaidServerFrame[at]
            read == DecodeServerFrame(laid.sent)
        IN  /\ EncodeServerFrame(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverFrame |-> <<LaidServerFrame[1].value, LaidServerFrame[2].value>> ],
         sent  |-> LaidServerFrame[1].sent \o LaidServerFrame[2].sent ] >>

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

--------------- MODULE LynxAts_MulticastLevel2_v2_01_Request ---------------
(***************************************************************************)
(* Tradelogiq Markets Inc. Lynx Multicast Level 2 v2.01                    *)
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
(* Request Packet: 20 bytes                                                *)
(***************************************************************************)

RequestPacket ==
    [ requestSession        : Sample(10),
      requestSequenceNumber : Sample(8),
      requestedMessageCount : Sample(2) ]

EncodeRequestPacket(message) ==
    message.requestSession
        \o message.requestSequenceNumber
        \o message.requestedMessageCount

DecodeRequestPacket(bytes) ==
    LET requestSession == ReadBytes(bytes, 10) IN IF ~requestSession.ok THEN Fail ELSE
    LET requestSequenceNumber == ReadBytes(requestSession.rest, 8) IN IF ~requestSequenceNumber.ok THEN Fail ELSE
    LET requestedMessageCount == ReadBytes(requestSequenceNumber.rest, 2) IN IF ~requestedMessageCount.ok THEN Fail ELSE
    Ok([ requestSession        |-> requestSession.value,
         requestSequenceNumber |-> requestSequenceNumber.value,
         requestedMessageCount |-> requestedMessageCount.value ], requestedMessageCount.rest)

ZeroRequestPacket ==
    [ requestSession        |-> [i \in 1 .. 10 |-> 0],
      requestSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      requestedMessageCount |-> [i \in 1 .. 2 |-> 0] ]

(* Request Packet at zero, then each field in turn at the values it is checked at *)
CheckedRequestPacket ==
    { ZeroRequestPacket }
        \cup { [ZeroRequestPacket EXCEPT !.requestSession = one] : one \in Sample(10) }
        \cup { [ZeroRequestPacket EXCEPT !.requestSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRequestPacket EXCEPT !.requestedMessageCount = one] : one \in Sample(2) }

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

(* Every Request Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestPacket ==
    \A message \in CheckedRequestPacket :
        LET read == DecodeRequestPacket(EncodeRequestPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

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

(* Request Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestPacket ==
    << [ value |-> [ requestSession        |-> Placed(1, 10),
                     requestSequenceNumber |-> Placed(11, 8),
                     requestedMessageCount |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Request Packet writes every byte where the model places it, and reads it from there *)
LayoutRequestPacket ==
    \A at \in DOMAIN LaidRequestPacket :
        LET laid == LaidRequestPacket[at]
            read == DecodeRequestPacket(laid.sent)
        IN  /\ EncodeRequestPacket(laid.value) = laid.sent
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

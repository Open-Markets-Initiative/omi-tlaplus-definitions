-------------------- MODULE NseCd_Snapshot_v7_0_Client ---------------------
(***************************************************************************)
(* National Stock Exchange of India Ltd Mtbt Order Book Snapshot Recovery  *)
(* v7.0                                                                    *)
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
(* Order Book Snapshot Recovery Request Message: 10 bytes                  *)
(***************************************************************************)

OrderBookSnapshotRecoveryRequestMessage ==
    [ streamId            : Sample(2),
      startSequenceNumber : Sample(4),
      endSequenceNumber   : Sample(4) ]

EncodeOrderBookSnapshotRecoveryRequestMessage(message) ==
    message.streamId
        \o message.startSequenceNumber
        \o message.endSequenceNumber

DecodeOrderBookSnapshotRecoveryRequestMessage(bytes) ==
    LET streamId == ReadBytes(bytes, 2) IN IF ~streamId.ok THEN Fail ELSE
    LET startSequenceNumber == ReadBytes(streamId.rest, 4) IN IF ~startSequenceNumber.ok THEN Fail ELSE
    LET endSequenceNumber == ReadBytes(startSequenceNumber.rest, 4) IN IF ~endSequenceNumber.ok THEN Fail ELSE
    Ok([ streamId            |-> streamId.value,
         startSequenceNumber |-> startSequenceNumber.value,
         endSequenceNumber   |-> endSequenceNumber.value ], endSequenceNumber.rest)

ZeroOrderBookSnapshotRecoveryRequestMessage ==
    [ streamId            |-> [i \in 1 .. 2 |-> 0],
      startSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      endSequenceNumber   |-> [i \in 1 .. 4 |-> 0] ]

(* Order Book Snapshot Recovery Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookSnapshotRecoveryRequestMessage ==
    { ZeroOrderBookSnapshotRecoveryRequestMessage }
        \cup { [ZeroOrderBookSnapshotRecoveryRequestMessage EXCEPT !.streamId = one] : one \in Sample(2) }
        \cup { [ZeroOrderBookSnapshotRecoveryRequestMessage EXCEPT !.startSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookSnapshotRecoveryRequestMessage EXCEPT !.endSequenceNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Client Payload, selected by Client Message Type                         *)
(***************************************************************************)

OrderBookSnapshotRecoveryRequestMessageCode == 79  \* "O"

ClientPayload ==
    [ tag : {OrderBookSnapshotRecoveryRequestMessageCode}, body : OrderBookSnapshotRecoveryRequestMessage ]

EncodeClientPayload(message) ==
    CASE message.tag = OrderBookSnapshotRecoveryRequestMessageCode -> EncodeOrderBookSnapshotRecoveryRequestMessage(message.body)

DecodeClientPayload(tag, bytes) ==
    LET read ==
            CASE tag = OrderBookSnapshotRecoveryRequestMessageCode -> DecodeOrderBookSnapshotRecoveryRequestMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> OrderBookSnapshotRecoveryRequestMessageCode, body |-> ZeroOrderBookSnapshotRecoveryRequestMessage]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> OrderBookSnapshotRecoveryRequestMessageCode, body |-> one] : one \in CheckedOrderBookSnapshotRecoveryRequestMessage }

(***************************************************************************)
(* Client Message                                                          *)
(***************************************************************************)

ClientMessage ==
    [ clientPayload : ClientPayload ]

EncodeClientMessage(message) ==
    EncodeUIntBE(message.clientPayload.tag, 1)
        \o EncodeClientPayload(message.clientPayload)

DecodeClientMessage(bytes) ==
    LET clientMessageType == ReadUIntBE(bytes, 1) IN IF ~clientMessageType.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(clientMessageType.value, clientMessageType.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    Ok([ clientPayload |-> clientPayload.value ], clientPayload.rest)

ZeroClientMessage ==
    [ clientPayload |-> ZeroClientPayload ]

(* Client Message at zero, then each field in turn at the values it is checked at *)
CheckedClientMessage ==
    { ZeroClientMessage }
        \cup { [ZeroClientMessage EXCEPT !.clientPayload = one] : one \in CheckedClientPayload }

(***************************************************************************)
(* Client Packet                                                           *)
(***************************************************************************)

ClientPacket ==
    [ clientMessage : ClientMessage ]

EncodeClientPacket(message) ==
    EncodeClientMessage(message.clientMessage)

DecodeClientPacket(bytes) ==
    LET clientMessage == DecodeClientMessage(bytes) IN IF ~clientMessage.ok THEN Fail ELSE
    Ok([ clientMessage |-> clientMessage.value ], clientMessage.rest)

ZeroClientPacket ==
    [ clientMessage |-> ZeroClientMessage ]

(* Client Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientPacket ==
    { ZeroClientPacket }
        \cup { [ZeroClientPacket EXCEPT !.clientMessage = one] : one \in CheckedClientMessage }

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

(* Every Order Book Snapshot Recovery Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookSnapshotRecoveryRequestMessage ==
    \A message \in CheckedOrderBookSnapshotRecoveryRequestMessage :
        LET read == DecodeOrderBookSnapshotRecoveryRequestMessage(EncodeOrderBookSnapshotRecoveryRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientMessage ==
    \A message \in CheckedClientMessage :
        LET read == DecodeClientMessage(EncodeClientMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripClientPacket ==
    \A message \in CheckedClientPacket :
        LET read == DecodeClientPacket(EncodeClientPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Client Payload is selected by the Client Message Type it is written under *)
SelectsClientPayload ==
    \A message \in CheckedClientPayload :
        LET sent == EncodeClientPayload(message)
            read == DecodeClientPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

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

(* Order Book Snapshot Recovery Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookSnapshotRecoveryRequestMessage ==
    << [ value |-> [ streamId            |-> Placed(1, 2),
                     startSequenceNumber |-> Placed(3, 4),
                     endSequenceNumber   |-> Placed(7, 4) ],
         sent  |-> Placed(1, 10) ] >>

(* Order Book Snapshot Recovery Request Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookSnapshotRecoveryRequestMessage ==
    \A at \in DOMAIN LaidOrderBookSnapshotRecoveryRequestMessage :
        LET laid == LaidOrderBookSnapshotRecoveryRequestMessage[at]
            read == DecodeOrderBookSnapshotRecoveryRequestMessage(laid.sent)
        IN  /\ EncodeOrderBookSnapshotRecoveryRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientMessage ==
    << [ value |-> [ clientPayload |-> [tag |-> OrderBookSnapshotRecoveryRequestMessageCode, body |-> LaidOrderBookSnapshotRecoveryRequestMessage[1].value] ],
         sent  |-> <<79>> \o LaidOrderBookSnapshotRecoveryRequestMessage[1].sent ] >>

(* Client Message writes every byte where the model places it, and reads it from there *)
LayoutClientMessage ==
    \A at \in DOMAIN LaidClientMessage :
        LET laid == LaidClientMessage[at]
            read == DecodeClientMessage(laid.sent)
        IN  /\ EncodeClientMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidClientPacket ==
    << [ value |-> [ clientMessage |-> LaidClientMessage[1].value ],
         sent  |-> LaidClientMessage[1].sent ] >>

(* Client Packet writes every byte where the model places it, and reads it from there *)
LayoutClientPacket ==
    \A at \in DOMAIN LaidClientPacket :
        LET laid == LaidClientPacket[at]
            read == DecodeClientPacket(laid.sent)
        IN  /\ EncodeClientPacket(laid.value) = laid.sent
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

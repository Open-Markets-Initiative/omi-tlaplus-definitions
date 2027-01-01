------------------- MODULE NseCd_Snapshot_v7_0_Response --------------------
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
(* Stream Header: 8 bytes                                                  *)
(***************************************************************************)

StreamHeader ==
    [ messageLength  : Sample(2),
      streamId       : Sample(2),
      sequenceNumber : Sample(4) ]

EncodeStreamHeader(message) ==
    message.messageLength
        \o message.streamId
        \o message.sequenceNumber

DecodeStreamHeader(bytes) ==
    LET messageLength == ReadBytes(bytes, 2) IN IF ~messageLength.ok THEN Fail ELSE
    LET streamId == ReadBytes(messageLength.rest, 2) IN IF ~streamId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(streamId.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    Ok([ messageLength  |-> messageLength.value,
         streamId       |-> streamId.value,
         sequenceNumber |-> sequenceNumber.value ], sequenceNumber.rest)

ZeroStreamHeader ==
    [ messageLength  |-> [i \in 1 .. 2 |-> 0],
      streamId       |-> [i \in 1 .. 2 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0] ]

(* Stream Header at zero, then each field in turn at the values it is checked at *)
CheckedStreamHeader ==
    { ZeroStreamHeader }
        \cup { [ZeroStreamHeader EXCEPT !.messageLength = one] : one \in Sample(2) }
        \cup { [ZeroStreamHeader EXCEPT !.streamId = one] : one \in Sample(2) }
        \cup { [ZeroStreamHeader EXCEPT !.sequenceNumber = one] : one \in Sample(4) }

(***************************************************************************)
(* Order Book Snapshot Recovery Response Message: 1 bytes                  *)
(***************************************************************************)

OrderBookSnapshotRecoveryResponseMessage ==
    [ requestStatus : Sample(1) ]

EncodeOrderBookSnapshotRecoveryResponseMessage(message) ==
    message.requestStatus

DecodeOrderBookSnapshotRecoveryResponseMessage(bytes) ==
    LET requestStatus == ReadBytes(bytes, 1) IN IF ~requestStatus.ok THEN Fail ELSE
    Ok([ requestStatus |-> requestStatus.value ], requestStatus.rest)

ZeroOrderBookSnapshotRecoveryResponseMessage ==
    [ requestStatus |-> [i \in 1 .. 1 |-> 0] ]

(* Order Book Snapshot Recovery Response Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookSnapshotRecoveryResponseMessage ==
    { ZeroOrderBookSnapshotRecoveryResponseMessage }
        \cup { [ZeroOrderBookSnapshotRecoveryResponseMessage EXCEPT !.requestStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Response Payload, selected by Response Message Type                     *)
(***************************************************************************)

OrderBookSnapshotRecoveryResponseMessageCode == 66  \* "B"

ResponsePayload ==
    [ tag : {OrderBookSnapshotRecoveryResponseMessageCode}, body : OrderBookSnapshotRecoveryResponseMessage ]

EncodeResponsePayload(message) ==
    CASE message.tag = OrderBookSnapshotRecoveryResponseMessageCode -> EncodeOrderBookSnapshotRecoveryResponseMessage(message.body)

DecodeResponsePayload(tag, bytes) ==
    LET read ==
            CASE tag = OrderBookSnapshotRecoveryResponseMessageCode -> DecodeOrderBookSnapshotRecoveryResponseMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroResponsePayload == [tag |-> OrderBookSnapshotRecoveryResponseMessageCode, body |-> ZeroOrderBookSnapshotRecoveryResponseMessage]

(* Each Response Payload in turn, at the values the message it names is checked at *)
CheckedResponsePayload ==
    { [tag |-> OrderBookSnapshotRecoveryResponseMessageCode, body |-> one] : one \in CheckedOrderBookSnapshotRecoveryResponseMessage }

(***************************************************************************)
(* Response Message                                                        *)
(***************************************************************************)

ResponseMessage ==
    [ responsePayload : ResponsePayload ]

EncodeResponseMessage(message) ==
    EncodeUIntBE(message.responsePayload.tag, 1)
        \o EncodeResponsePayload(message.responsePayload)

DecodeResponseMessage(bytes) ==
    LET responseMessageType == ReadUIntBE(bytes, 1) IN IF ~responseMessageType.ok THEN Fail ELSE
    LET responsePayload == DecodeResponsePayload(responseMessageType.value, responseMessageType.rest) IN IF ~responsePayload.ok THEN Fail ELSE
    Ok([ responsePayload |-> responsePayload.value ], responsePayload.rest)

ZeroResponseMessage ==
    [ responsePayload |-> ZeroResponsePayload ]

(* Response Message at zero, then each field in turn at the values it is checked at *)
CheckedResponseMessage ==
    { ZeroResponseMessage }
        \cup { [ZeroResponseMessage EXCEPT !.responsePayload = one] : one \in CheckedResponsePayload }

(***************************************************************************)
(* Response Packet                                                         *)
(***************************************************************************)

ResponsePacket ==
    [ streamHeader    : StreamHeader,
      responseMessage : ResponseMessage ]

EncodeResponsePacket(message) ==
    EncodeStreamHeader(message.streamHeader)
        \o EncodeResponseMessage(message.responseMessage)

DecodeResponsePacket(bytes) ==
    LET streamHeader == DecodeStreamHeader(bytes) IN IF ~streamHeader.ok THEN Fail ELSE
    LET responseMessage == DecodeResponseMessage(streamHeader.rest) IN IF ~responseMessage.ok THEN Fail ELSE
    Ok([ streamHeader    |-> streamHeader.value,
         responseMessage |-> responseMessage.value ], responseMessage.rest)

ZeroResponsePacket ==
    [ streamHeader    |-> ZeroStreamHeader,
      responseMessage |-> ZeroResponseMessage ]

(* Response Packet at zero, then each field in turn at the values it is checked at *)
CheckedResponsePacket ==
    { ZeroResponsePacket }
        \cup { [ZeroResponsePacket EXCEPT !.streamHeader = one] : one \in CheckedStreamHeader }
        \cup { [ZeroResponsePacket EXCEPT !.responseMessage = one] : one \in CheckedResponseMessage }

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

(* Every Stream Header decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamHeader ==
    \A message \in CheckedStreamHeader :
        LET read == DecodeStreamHeader(EncodeStreamHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Book Snapshot Recovery Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookSnapshotRecoveryResponseMessage ==
    \A message \in CheckedOrderBookSnapshotRecoveryResponseMessage :
        LET read == DecodeOrderBookSnapshotRecoveryResponseMessage(EncodeOrderBookSnapshotRecoveryResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripResponseMessage ==
    \A message \in CheckedResponseMessage :
        LET read == DecodeResponseMessage(EncodeResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Response Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripResponsePacket ==
    \A message \in CheckedResponsePacket :
        LET read == DecodeResponsePacket(EncodeResponsePacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Response Payload is selected by the Response Message Type it is written under *)
SelectsResponsePayload ==
    \A message \in CheckedResponsePayload :
        LET sent == EncodeResponsePayload(message)
            read == DecodeResponsePayload(message.tag, sent)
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

(* Stream Header laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamHeader ==
    << [ value |-> [ messageLength  |-> Placed(1, 2),
                     streamId       |-> Placed(3, 2),
                     sequenceNumber |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Stream Header writes every byte where the model places it, and reads it from there *)
LayoutStreamHeader ==
    \A at \in DOMAIN LaidStreamHeader :
        LET laid == LaidStreamHeader[at]
            read == DecodeStreamHeader(laid.sent)
        IN  /\ EncodeStreamHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Snapshot Recovery Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookSnapshotRecoveryResponseMessage ==
    << [ value |-> [ requestStatus |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Order Book Snapshot Recovery Response Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookSnapshotRecoveryResponseMessage ==
    \A at \in DOMAIN LaidOrderBookSnapshotRecoveryResponseMessage :
        LET laid == LaidOrderBookSnapshotRecoveryResponseMessage[at]
            read == DecodeOrderBookSnapshotRecoveryResponseMessage(laid.sent)
        IN  /\ EncodeOrderBookSnapshotRecoveryResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidResponseMessage ==
    << [ value |-> [ responsePayload |-> [tag |-> OrderBookSnapshotRecoveryResponseMessageCode, body |-> LaidOrderBookSnapshotRecoveryResponseMessage[1].value] ],
         sent  |-> <<66>> \o LaidOrderBookSnapshotRecoveryResponseMessage[1].sent ] >>

(* Response Message writes every byte where the model places it, and reads it from there *)
LayoutResponseMessage ==
    \A at \in DOMAIN LaidResponseMessage :
        LET laid == LaidResponseMessage[at]
            read == DecodeResponseMessage(laid.sent)
        IN  /\ EncodeResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Response Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidResponsePacket ==
    << [ value |-> [ streamHeader    |-> LaidStreamHeader[1].value,
                     responseMessage |-> LaidResponseMessage[1].value ],
         sent  |-> LaidStreamHeader[1].sent \o LaidResponseMessage[1].sent ] >>

(* Response Packet writes every byte where the model places it, and reads it from there *)
LayoutResponsePacket ==
    \A at \in DOMAIN LaidResponsePacket :
        LET laid == LaidResponsePacket[at]
            read == DecodeResponsePacket(laid.sent)
        IN  /\ EncodeResponsePacket(laid.value) = laid.sent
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

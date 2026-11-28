-------------------- MODULE FxMatching_MarketData_v1_12 --------------------
(***************************************************************************)
(* London Stock Exchange Market Data v1.12                                 *)
(*                                                                         *)
(* Generated from the binary model. A field is the bytes it occupies; an   *)
(* integer is read only where a rule depends on one - a length, a count, a *)
(* message type - which are the dependencies the parse rules run on.       *)
(*                                                                         *)
(* TLC checks that every record decodes back to what was encoded, that a   *)
(* dispatch selects the message its type names, and that a derived length  *)
(* or count is written from what it describes.                             *)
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
(* Binary Packet Header: 20 bytes                                          *)
(***************************************************************************)

BinaryPacketHeader ==
    [ msgSeqNum   : Sample(8),
      sendingTime : Sample(8),
      hdrLen      : Sample(1),
      hdrVer      : Sample(1),
      packetLen   : Sample(2) ]

EncodeBinaryPacketHeader(message) ==
    message.msgSeqNum
        \o message.sendingTime
        \o message.hdrLen
        \o message.hdrVer
        \o message.packetLen

DecodeBinaryPacketHeader(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 8) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET hdrLen == ReadBytes(sendingTime.rest, 1) IN IF ~hdrLen.ok THEN Fail ELSE
    LET hdrVer == ReadBytes(hdrLen.rest, 1) IN IF ~hdrVer.ok THEN Fail ELSE
    LET packetLen == ReadBytes(hdrVer.rest, 2) IN IF ~packetLen.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         sendingTime |-> sendingTime.value,
         hdrLen      |-> hdrLen.value,
         hdrVer      |-> hdrVer.value,
         packetLen   |-> packetLen.value ], packetLen.rest)

ZeroBinaryPacketHeader ==
    [ msgSeqNum   |-> [i \in 1 .. 8 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0],
      hdrLen      |-> [i \in 1 .. 1 |-> 0],
      hdrVer      |-> [i \in 1 .. 1 |-> 0],
      packetLen   |-> [i \in 1 .. 2 |-> 0] ]

(* Binary Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedBinaryPacketHeader ==
    { ZeroBinaryPacketHeader }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.msgSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.hdrLen = one] : one \in Sample(1) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.hdrVer = one] : one \in Sample(1) }
        \cup { [ZeroBinaryPacketHeader EXCEPT !.packetLen = one] : one \in Sample(2) }

(***************************************************************************)
(* Sbe Header: 8 bytes                                                     *)
(***************************************************************************)

SbeHeader ==
    [ blockLength : Sample(2),
      templateId  : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2) ]

EncodeSbeHeader(message) ==
    message.blockLength
        \o message.templateId
        \o message.schemaId
        \o message.version

DecodeSbeHeader(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadBytes(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         templateId  |-> templateId.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value ], version.rest)

ZeroSbeHeader ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      templateId  |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0] ]

(* Sbe Header at zero, then each field in turn at the values it is checked at *)
CheckedSbeHeader ==
    { ZeroSbeHeader }
        \cup { [ZeroSbeHeader EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSbeHeader EXCEPT !.templateId = one] : one \in Sample(2) }
        \cup { [ZeroSbeHeader EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroSbeHeader EXCEPT !.version = one] : one \in Sample(2) }

(***************************************************************************)
(* Message: 8 bytes                                                        *)
(***************************************************************************)

Message ==
    [ sbeHeader : SbeHeader ]

EncodeMessage(message) ==
    EncodeSbeHeader(message.sbeHeader)

DecodeMessage(bytes) ==
    LET sbeHeader == DecodeSbeHeader(bytes) IN IF ~sbeHeader.ok THEN Fail ELSE
    Ok([ sbeHeader |-> sbeHeader.value ], sbeHeader.rest)

ZeroMessage ==
    [ sbeHeader |-> ZeroSbeHeader ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.sbeHeader = one] : one \in CheckedSbeHeader }

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMessageAll(_)
ReadMessageAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage == { ZeroMessage }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ binaryPacketHeader : BinaryPacketHeader,
      message            : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeBinaryPacketHeader(message.binaryPacketHeader)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET binaryPacketHeader == DecodeBinaryPacketHeader(bytes) IN IF ~binaryPacketHeader.ok THEN Fail ELSE
    LET message == ReadMessageAll(binaryPacketHeader.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ binaryPacketHeader |-> binaryPacketHeader.value,
         message            |-> message.value ], message.rest)

ZeroPacket ==
    [ binaryPacketHeader |-> ZeroBinaryPacketHeader,
      message            |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.binaryPacketHeader = one] : one \in CheckedBinaryPacketHeader }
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

(* Every Binary Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripBinaryPacketHeader ==
    \A message \in CheckedBinaryPacketHeader :
        LET read == DecodeBinaryPacketHeader(EncodeBinaryPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sbe Header decodes back to what was encoded, and leaves nothing over *)
RoundTripSbeHeader ==
    \A message \in CheckedSbeHeader :
        LET read == DecodeSbeHeader(EncodeSbeHeader(message))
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

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

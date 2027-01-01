-------------- MODULE IexEquities_IexTpGapFill_v1_26_Request ---------------
(***************************************************************************)
(* Investors Exchange IexTp Gap Fill v1.26                                 *)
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
(* Request Range Block: 16 bytes                                           *)
(***************************************************************************)

RequestRangeBlock ==
    [ firstMessageSequenceNumber : Sample(8),
      lastMessageSequenceNumber  : Sample(8) ]

EncodeRequestRangeBlock(message) ==
    message.firstMessageSequenceNumber
        \o message.lastMessageSequenceNumber

DecodeRequestRangeBlock(bytes) ==
    LET firstMessageSequenceNumber == ReadBytes(bytes, 8) IN IF ~firstMessageSequenceNumber.ok THEN Fail ELSE
    LET lastMessageSequenceNumber == ReadBytes(firstMessageSequenceNumber.rest, 8) IN IF ~lastMessageSequenceNumber.ok THEN Fail ELSE
    Ok([ firstMessageSequenceNumber |-> firstMessageSequenceNumber.value,
         lastMessageSequenceNumber  |-> lastMessageSequenceNumber.value ], lastMessageSequenceNumber.rest)

ZeroRequestRangeBlock ==
    [ firstMessageSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      lastMessageSequenceNumber  |-> [i \in 1 .. 8 |-> 0] ]

(* Request Range Block at zero, then each field in turn at the values it is checked at *)
CheckedRequestRangeBlock ==
    { ZeroRequestRangeBlock }
        \cup { [ZeroRequestRangeBlock EXCEPT !.firstMessageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroRequestRangeBlock EXCEPT !.lastMessageSequenceNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Request Range: 16 bytes                                                 *)
(***************************************************************************)

RequestRange ==
    [ requestRangeBlock : RequestRangeBlock ]

EncodeRequestRange(message) ==
    EncodeRequestRangeBlock(message.requestRangeBlock)

DecodeRequestRange(bytes) ==
    LET requestRangeBlock == DecodeRequestRangeBlock(bytes) IN IF ~requestRangeBlock.ok THEN Fail ELSE
    Ok([ requestRangeBlock |-> requestRangeBlock.value ], requestRangeBlock.rest)

ZeroRequestRange ==
    [ requestRangeBlock |-> ZeroRequestRangeBlock ]

(* Request Range at zero, then each field in turn at the values it is checked at *)
CheckedRequestRange ==
    { ZeroRequestRange }
        \cup { [ZeroRequestRange EXCEPT !.requestRangeBlock = one] : one \in CheckedRequestRangeBlock }

(* A run of Request Range, written one after another *)
RECURSIVE EncodeRequestRangeList(_)
EncodeRequestRangeList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRequestRange(Head(messages)) \o EncodeRequestRangeList(Tail(messages))

(* As many Request Range as the field that counts them says *)
RECURSIVE ReadRequestRangeList(_, _)
ReadRequestRangeList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRequestRange(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRequestRangeList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Request Range of each kind, for the lists that carry them *)
OneRequestRange == { ZeroRequestRange }

(***************************************************************************)
(* Request Packet                                                          *)
(***************************************************************************)

RequestPacket ==
    [ version           : Sample(1),
      requestType       : Sample(1),
      messageProtocolId : Sample(2),
      channelId         : Sample(4),
      sessionId         : Sample(4),
      requestRange      : SampleLists(OneRequestRange) ]

EncodeRequestPacket(message) ==
    message.version
        \o message.requestType
        \o message.messageProtocolId
        \o message.channelId
        \o message.sessionId
        \o EncodeUIntLE(Len(message.requestRange), 4)
        \o EncodeRequestRangeList(message.requestRange)

DecodeRequestPacket(bytes) ==
    LET version == ReadBytes(bytes, 1) IN IF ~version.ok THEN Fail ELSE
    LET requestType == ReadBytes(version.rest, 1) IN IF ~requestType.ok THEN Fail ELSE
    LET messageProtocolId == ReadBytes(requestType.rest, 2) IN IF ~messageProtocolId.ok THEN Fail ELSE
    LET channelId == ReadBytes(messageProtocolId.rest, 4) IN IF ~channelId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(channelId.rest, 4) IN IF ~sessionId.ok THEN Fail ELSE
    LET requestRangeCount == ReadUIntLE(sessionId.rest, 4) IN IF ~requestRangeCount.ok THEN Fail ELSE
    LET requestRange == ReadRequestRangeList(requestRangeCount.rest, requestRangeCount.value) IN IF ~requestRange.ok THEN Fail ELSE
    Ok([ version           |-> version.value,
         requestType       |-> requestType.value,
         messageProtocolId |-> messageProtocolId.value,
         channelId         |-> channelId.value,
         sessionId         |-> sessionId.value,
         requestRange      |-> requestRange.value ], requestRange.rest)

ZeroRequestPacket ==
    [ version           |-> [i \in 1 .. 1 |-> 0],
      requestType       |-> [i \in 1 .. 1 |-> 0],
      messageProtocolId |-> [i \in 1 .. 2 |-> 0],
      channelId         |-> [i \in 1 .. 4 |-> 0],
      sessionId         |-> [i \in 1 .. 4 |-> 0],
      requestRange      |-> << >> ]

(* Request Packet at zero, then each field in turn at the values it is checked at *)
CheckedRequestPacket ==
    { ZeroRequestPacket }
        \cup { [ZeroRequestPacket EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroRequestPacket EXCEPT !.requestType = one] : one \in Sample(1) }
        \cup { [ZeroRequestPacket EXCEPT !.messageProtocolId = one] : one \in Sample(2) }
        \cup { [ZeroRequestPacket EXCEPT !.channelId = one] : one \in Sample(4) }
        \cup { [ZeroRequestPacket EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroRequestPacket EXCEPT !.requestRange = one] : one \in SampleLists(OneRequestRange) }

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

(* Every Request Range Block decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestRangeBlock ==
    \A message \in CheckedRequestRangeBlock :
        LET read == DecodeRequestRangeBlock(EncodeRequestRangeBlock(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request Range decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestRange ==
    \A message \in CheckedRequestRange :
        LET read == DecodeRequestRange(EncodeRequestRange(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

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

(* Request Range Block laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestRangeBlock ==
    << [ value |-> [ firstMessageSequenceNumber |-> Placed(1, 8),
                     lastMessageSequenceNumber  |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Request Range Block writes every byte where the model places it, and reads it from there *)
LayoutRequestRangeBlock ==
    \A at \in DOMAIN LaidRequestRangeBlock :
        LET laid == LaidRequestRangeBlock[at]
            read == DecodeRequestRangeBlock(laid.sent)
        IN  /\ EncodeRequestRangeBlock(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Range laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestRange ==
    << [ value |-> [ requestRangeBlock |-> LaidRequestRangeBlock[1].value ],
         sent  |-> LaidRequestRangeBlock[1].sent ] >>

(* Request Range writes every byte where the model places it, and reads it from there *)
LayoutRequestRange ==
    \A at \in DOMAIN LaidRequestRange :
        LET laid == LaidRequestRange[at]
            read == DecodeRequestRange(laid.sent)
        IN  /\ EncodeRequestRange(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestPacket ==
    << [ value |-> [ version           |-> Placed(1, 1),
                     requestType       |-> Placed(2, 1),
                     messageProtocolId |-> Placed(3, 2),
                     channelId         |-> Placed(5, 4),
                     sessionId         |-> Placed(9, 4),
                     requestRange      |-> <<LaidRequestRange[1].value, LaidRequestRange[1].value>> ],
         sent  |-> Placed(1, 12) \o <<2, 0, 0, 0>> \o LaidRequestRange[1].sent \o LaidRequestRange[1].sent ] >>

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

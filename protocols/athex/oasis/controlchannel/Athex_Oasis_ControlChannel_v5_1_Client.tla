-------------- MODULE Athex_Oasis_ControlChannel_v5_1_Client ---------------
(***************************************************************************)
(* Athens Exchange Group Iocp Control Channel v5.1                         *)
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
(* Client Login Message: 50 bytes                                          *)
(***************************************************************************)

ClientLoginMessage ==
    [ snum             : Sample(4),
      usernamehash     : Sample(21),
      userpasswordhash : Sample(21),
      randomnum        : Sample(4) ]

EncodeClientLoginMessage(message) ==
    message.snum
        \o message.usernamehash
        \o message.userpasswordhash
        \o message.randomnum

DecodeClientLoginMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET usernamehash == ReadBytes(snum.rest, 21) IN IF ~usernamehash.ok THEN Fail ELSE
    LET userpasswordhash == ReadBytes(usernamehash.rest, 21) IN IF ~userpasswordhash.ok THEN Fail ELSE
    LET randomnum == ReadBytes(userpasswordhash.rest, 4) IN IF ~randomnum.ok THEN Fail ELSE
    Ok([ snum             |-> snum.value,
         usernamehash     |-> usernamehash.value,
         userpasswordhash |-> userpasswordhash.value,
         randomnum        |-> randomnum.value ], randomnum.rest)

ZeroClientLoginMessage ==
    [ snum             |-> [i \in 1 .. 4 |-> 0],
      usernamehash     |-> [i \in 1 .. 21 |-> 0],
      userpasswordhash |-> [i \in 1 .. 21 |-> 0],
      randomnum        |-> [i \in 1 .. 4 |-> 0] ]

(* Client Login Message at zero, then each field in turn at the values it is checked at *)
CheckedClientLoginMessage ==
    { ZeroClientLoginMessage }
        \cup { [ZeroClientLoginMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroClientLoginMessage EXCEPT !.usernamehash = one] : one \in Sample(21) }
        \cup { [ZeroClientLoginMessage EXCEPT !.userpasswordhash = one] : one \in Sample(21) }
        \cup { [ZeroClientLoginMessage EXCEPT !.randomnum = one] : one \in Sample(4) }

(***************************************************************************)
(* Client Close Connection Message: 5 bytes                                *)
(***************************************************************************)

ClientCloseConnectionMessage ==
    [ snum    : Sample(4),
      channel : Sample(1) ]

EncodeClientCloseConnectionMessage(message) ==
    message.snum
        \o message.channel

DecodeClientCloseConnectionMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET channel == ReadBytes(snum.rest, 1) IN IF ~channel.ok THEN Fail ELSE
    Ok([ snum    |-> snum.value,
         channel |-> channel.value ], channel.rest)

ZeroClientCloseConnectionMessage ==
    [ snum    |-> [i \in 1 .. 4 |-> 0],
      channel |-> [i \in 1 .. 1 |-> 0] ]

(* Client Close Connection Message at zero, then each field in turn at the values it is checked at *)
CheckedClientCloseConnectionMessage ==
    { ZeroClientCloseConnectionMessage }
        \cup { [ZeroClientCloseConnectionMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroClientCloseConnectionMessage EXCEPT !.channel = one] : one \in Sample(1) }

(***************************************************************************)
(* Client Channel Status Message: 5 bytes                                  *)
(***************************************************************************)

ClientChannelStatusMessage ==
    [ snum    : Sample(4),
      channel : Sample(1) ]

EncodeClientChannelStatusMessage(message) ==
    message.snum
        \o message.channel

DecodeClientChannelStatusMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET channel == ReadBytes(snum.rest, 1) IN IF ~channel.ok THEN Fail ELSE
    Ok([ snum    |-> snum.value,
         channel |-> channel.value ], channel.rest)

ZeroClientChannelStatusMessage ==
    [ snum    |-> [i \in 1 .. 4 |-> 0],
      channel |-> [i \in 1 .. 1 |-> 0] ]

(* Client Channel Status Message at zero, then each field in turn at the values it is checked at *)
CheckedClientChannelStatusMessage ==
    { ZeroClientChannelStatusMessage }
        \cup { [ZeroClientChannelStatusMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroClientChannelStatusMessage EXCEPT !.channel = one] : one \in Sample(1) }

(***************************************************************************)
(* Client Transmission Message: 10 bytes                                   *)
(***************************************************************************)

ClientTransmissionMessage ==
    [ snum        : Sample(4),
      state       : Sample(1),
      dtype       : Sample(1),
      lstpacksent : Sample(4) ]

EncodeClientTransmissionMessage(message) ==
    message.snum
        \o message.state
        \o message.dtype
        \o message.lstpacksent

DecodeClientTransmissionMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET state == ReadBytes(snum.rest, 1) IN IF ~state.ok THEN Fail ELSE
    LET dtype == ReadBytes(state.rest, 1) IN IF ~dtype.ok THEN Fail ELSE
    LET lstpacksent == ReadBytes(dtype.rest, 4) IN IF ~lstpacksent.ok THEN Fail ELSE
    Ok([ snum        |-> snum.value,
         state       |-> state.value,
         dtype       |-> dtype.value,
         lstpacksent |-> lstpacksent.value ], lstpacksent.rest)

ZeroClientTransmissionMessage ==
    [ snum        |-> [i \in 1 .. 4 |-> 0],
      state       |-> [i \in 1 .. 1 |-> 0],
      dtype       |-> [i \in 1 .. 1 |-> 0],
      lstpacksent |-> [i \in 1 .. 4 |-> 0] ]

(* Client Transmission Message at zero, then each field in turn at the values it is checked at *)
CheckedClientTransmissionMessage ==
    { ZeroClientTransmissionMessage }
        \cup { [ZeroClientTransmissionMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroClientTransmissionMessage EXCEPT !.state = one] : one \in Sample(1) }
        \cup { [ZeroClientTransmissionMessage EXCEPT !.dtype = one] : one \in Sample(1) }
        \cup { [ZeroClientTransmissionMessage EXCEPT !.lstpacksent = one] : one \in Sample(4) }

(***************************************************************************)
(* Client Retransmission Message: 19 bytes                                 *)
(***************************************************************************)

ClientRetransmissionMessage ==
    [ snum    : Sample(4),
      state   : Sample(1),
      rid     : Sample(4),
      itype   : Sample(1),
      rcateg  : Sample(1),
      rrangeb : Sample(4),
      rrangee : Sample(4) ]

EncodeClientRetransmissionMessage(message) ==
    message.snum
        \o message.state
        \o message.rid
        \o message.itype
        \o message.rcateg
        \o message.rrangeb
        \o message.rrangee

DecodeClientRetransmissionMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET state == ReadBytes(snum.rest, 1) IN IF ~state.ok THEN Fail ELSE
    LET rid == ReadBytes(state.rest, 4) IN IF ~rid.ok THEN Fail ELSE
    LET itype == ReadBytes(rid.rest, 1) IN IF ~itype.ok THEN Fail ELSE
    LET rcateg == ReadBytes(itype.rest, 1) IN IF ~rcateg.ok THEN Fail ELSE
    LET rrangeb == ReadBytes(rcateg.rest, 4) IN IF ~rrangeb.ok THEN Fail ELSE
    LET rrangee == ReadBytes(rrangeb.rest, 4) IN IF ~rrangee.ok THEN Fail ELSE
    Ok([ snum    |-> snum.value,
         state   |-> state.value,
         rid     |-> rid.value,
         itype   |-> itype.value,
         rcateg  |-> rcateg.value,
         rrangeb |-> rrangeb.value,
         rrangee |-> rrangee.value ], rrangee.rest)

ZeroClientRetransmissionMessage ==
    [ snum    |-> [i \in 1 .. 4 |-> 0],
      state   |-> [i \in 1 .. 1 |-> 0],
      rid     |-> [i \in 1 .. 4 |-> 0],
      itype   |-> [i \in 1 .. 1 |-> 0],
      rcateg  |-> [i \in 1 .. 1 |-> 0],
      rrangeb |-> [i \in 1 .. 4 |-> 0],
      rrangee |-> [i \in 1 .. 4 |-> 0] ]

(* Client Retransmission Message at zero, then each field in turn at the values it is checked at *)
CheckedClientRetransmissionMessage ==
    { ZeroClientRetransmissionMessage }
        \cup { [ZeroClientRetransmissionMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroClientRetransmissionMessage EXCEPT !.state = one] : one \in Sample(1) }
        \cup { [ZeroClientRetransmissionMessage EXCEPT !.rid = one] : one \in Sample(4) }
        \cup { [ZeroClientRetransmissionMessage EXCEPT !.itype = one] : one \in Sample(1) }
        \cup { [ZeroClientRetransmissionMessage EXCEPT !.rcateg = one] : one \in Sample(1) }
        \cup { [ZeroClientRetransmissionMessage EXCEPT !.rrangeb = one] : one \in Sample(4) }
        \cup { [ZeroClientRetransmissionMessage EXCEPT !.rrangee = one] : one \in Sample(4) }

(***************************************************************************)
(* Client Payload, selected by Client Message Type                         *)
(***************************************************************************)

ClientLoginMessageCode == 17228  \* "CL"
ClientCloseConnectionMessageCode == 17219  \* "CC"
ClientChannelStatusMessageCode == 17235  \* "CS"
ClientTransmissionMessageCode == 17236  \* "CT"
ClientRetransmissionMessageCode == 17234  \* "CR"

ClientPayload ==
    [ tag : {ClientLoginMessageCode}, body : ClientLoginMessage ]
        \cup [ tag : {ClientCloseConnectionMessageCode}, body : ClientCloseConnectionMessage ]
        \cup [ tag : {ClientChannelStatusMessageCode}, body : ClientChannelStatusMessage ]
        \cup [ tag : {ClientTransmissionMessageCode}, body : ClientTransmissionMessage ]
        \cup [ tag : {ClientRetransmissionMessageCode}, body : ClientRetransmissionMessage ]

EncodeClientPayload(message) ==
    CASE message.tag = ClientLoginMessageCode -> EncodeClientLoginMessage(message.body)
      [] message.tag = ClientCloseConnectionMessageCode -> EncodeClientCloseConnectionMessage(message.body)
      [] message.tag = ClientChannelStatusMessageCode -> EncodeClientChannelStatusMessage(message.body)
      [] message.tag = ClientTransmissionMessageCode -> EncodeClientTransmissionMessage(message.body)
      [] message.tag = ClientRetransmissionMessageCode -> EncodeClientRetransmissionMessage(message.body)

DecodeClientPayload(tag, bytes) ==
    LET read ==
            CASE tag = ClientLoginMessageCode -> DecodeClientLoginMessage(bytes)
              [] tag = ClientCloseConnectionMessageCode -> DecodeClientCloseConnectionMessage(bytes)
              [] tag = ClientChannelStatusMessageCode -> DecodeClientChannelStatusMessage(bytes)
              [] tag = ClientTransmissionMessageCode -> DecodeClientTransmissionMessage(bytes)
              [] tag = ClientRetransmissionMessageCode -> DecodeClientRetransmissionMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroClientPayload == [tag |-> ClientLoginMessageCode, body |-> ZeroClientLoginMessage]

(* Each Client Payload in turn, at the values the message it names is checked at *)
CheckedClientPayload ==
    { [tag |-> ClientLoginMessageCode, body |-> one] : one \in CheckedClientLoginMessage }
        \cup { [tag |-> ClientCloseConnectionMessageCode, body |-> one] : one \in CheckedClientCloseConnectionMessage }
        \cup { [tag |-> ClientChannelStatusMessageCode, body |-> one] : one \in CheckedClientChannelStatusMessage }
        \cup { [tag |-> ClientTransmissionMessageCode, body |-> one] : one \in CheckedClientTransmissionMessage }
        \cup { [tag |-> ClientRetransmissionMessageCode, body |-> one] : one \in CheckedClientRetransmissionMessage }

(***************************************************************************)
(* Client Packet                                                           *)
(***************************************************************************)

ClientPacket ==
    [ clientPayload : ClientPayload ]

EncodeClientPacket(message) ==
    EncodeUIntBE(message.clientPayload.tag, 2)
        \o EncodeClientPayload(message.clientPayload)

DecodeClientPacket(bytes) ==
    LET clientMessageType == ReadUIntBE(bytes, 2) IN IF ~clientMessageType.ok THEN Fail ELSE
    LET clientPayload == DecodeClientPayload(clientMessageType.value, clientMessageType.rest) IN IF ~clientPayload.ok THEN Fail ELSE
    Ok([ clientPayload |-> clientPayload.value ], clientPayload.rest)

ZeroClientPacket ==
    [ clientPayload |-> ZeroClientPayload ]

(* Client Packet at zero, then each field in turn at the values it is checked at *)
CheckedClientPacket ==
    { ZeroClientPacket }
        \cup { [ZeroClientPacket EXCEPT !.clientPayload = one] : one \in CheckedClientPayload }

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

(* Every Client Login Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientLoginMessage ==
    \A message \in CheckedClientLoginMessage :
        LET read == DecodeClientLoginMessage(EncodeClientLoginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Close Connection Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientCloseConnectionMessage ==
    \A message \in CheckedClientCloseConnectionMessage :
        LET read == DecodeClientCloseConnectionMessage(EncodeClientCloseConnectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Channel Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientChannelStatusMessage ==
    \A message \in CheckedClientChannelStatusMessage :
        LET read == DecodeClientChannelStatusMessage(EncodeClientChannelStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Transmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientTransmissionMessage ==
    \A message \in CheckedClientTransmissionMessage :
        LET read == DecodeClientTransmissionMessage(EncodeClientTransmissionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Client Retransmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClientRetransmissionMessage ==
    \A message \in CheckedClientRetransmissionMessage :
        LET read == DecodeClientRetransmissionMessage(EncodeClientRetransmissionMessage(message))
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

(* Client Login Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientLoginMessage ==
    << [ value |-> [ snum             |-> Placed(1, 4),
                     usernamehash     |-> Placed(5, 21),
                     userpasswordhash |-> Placed(26, 21),
                     randomnum        |-> Placed(47, 4) ],
         sent  |-> Placed(1, 50) ] >>

(* Client Login Message writes every byte where the model places it, and reads it from there *)
LayoutClientLoginMessage ==
    \A at \in DOMAIN LaidClientLoginMessage :
        LET laid == LaidClientLoginMessage[at]
            read == DecodeClientLoginMessage(laid.sent)
        IN  /\ EncodeClientLoginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Close Connection Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientCloseConnectionMessage ==
    << [ value |-> [ snum    |-> Placed(1, 4),
                     channel |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Client Close Connection Message writes every byte where the model places it, and reads it from there *)
LayoutClientCloseConnectionMessage ==
    \A at \in DOMAIN LaidClientCloseConnectionMessage :
        LET laid == LaidClientCloseConnectionMessage[at]
            read == DecodeClientCloseConnectionMessage(laid.sent)
        IN  /\ EncodeClientCloseConnectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Channel Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientChannelStatusMessage ==
    << [ value |-> [ snum    |-> Placed(1, 4),
                     channel |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Client Channel Status Message writes every byte where the model places it, and reads it from there *)
LayoutClientChannelStatusMessage ==
    \A at \in DOMAIN LaidClientChannelStatusMessage :
        LET laid == LaidClientChannelStatusMessage[at]
            read == DecodeClientChannelStatusMessage(laid.sent)
        IN  /\ EncodeClientChannelStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Transmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientTransmissionMessage ==
    << [ value |-> [ snum        |-> Placed(1, 4),
                     state       |-> Placed(5, 1),
                     dtype       |-> Placed(6, 1),
                     lstpacksent |-> Placed(7, 4) ],
         sent  |-> Placed(1, 10) ] >>

(* Client Transmission Message writes every byte where the model places it, and reads it from there *)
LayoutClientTransmissionMessage ==
    \A at \in DOMAIN LaidClientTransmissionMessage :
        LET laid == LaidClientTransmissionMessage[at]
            read == DecodeClientTransmissionMessage(laid.sent)
        IN  /\ EncodeClientTransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Retransmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClientRetransmissionMessage ==
    << [ value |-> [ snum    |-> Placed(1, 4),
                     state   |-> Placed(5, 1),
                     rid     |-> Placed(6, 4),
                     itype   |-> Placed(10, 1),
                     rcateg  |-> Placed(11, 1),
                     rrangeb |-> Placed(12, 4),
                     rrangee |-> Placed(16, 4) ],
         sent  |-> Placed(1, 19) ] >>

(* Client Retransmission Message writes every byte where the model places it, and reads it from there *)
LayoutClientRetransmissionMessage ==
    \A at \in DOMAIN LaidClientRetransmissionMessage :
        LET laid == LaidClientRetransmissionMessage[at]
            read == DecodeClientRetransmissionMessage(laid.sent)
        IN  /\ EncodeClientRetransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Client Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidClientPacket ==
    << [ value |-> [ clientPayload |-> [tag |-> ClientLoginMessageCode, body |-> LaidClientLoginMessage[1].value] ],
         sent  |-> <<67, 76>> \o LaidClientLoginMessage[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ClientCloseConnectionMessageCode, body |-> LaidClientCloseConnectionMessage[1].value] ],
         sent  |-> <<67, 67>> \o LaidClientCloseConnectionMessage[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ClientChannelStatusMessageCode, body |-> LaidClientChannelStatusMessage[1].value] ],
         sent  |-> <<67, 83>> \o LaidClientChannelStatusMessage[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ClientTransmissionMessageCode, body |-> LaidClientTransmissionMessage[1].value] ],
         sent  |-> <<67, 84>> \o LaidClientTransmissionMessage[1].sent ],
       [ value |-> [ clientPayload |-> [tag |-> ClientRetransmissionMessageCode, body |-> LaidClientRetransmissionMessage[1].value] ],
         sent  |-> <<67, 82>> \o LaidClientRetransmissionMessage[1].sent ] >>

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

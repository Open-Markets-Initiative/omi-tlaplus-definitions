-------------- MODULE Athex_Oasis_ControlChannel_v5_1_Server ---------------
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
(* Server Login Message: 6 bytes                                           *)
(***************************************************************************)

ServerLoginMessage ==
    [ result : Sample(2),
      snum   : Sample(4) ]

EncodeServerLoginMessage(message) ==
    message.result
        \o message.snum

DecodeServerLoginMessage(bytes) ==
    LET result == ReadBytes(bytes, 2) IN IF ~result.ok THEN Fail ELSE
    LET snum == ReadBytes(result.rest, 4) IN IF ~snum.ok THEN Fail ELSE
    Ok([ result |-> result.value,
         snum   |-> snum.value ], snum.rest)

ZeroServerLoginMessage ==
    [ result |-> [i \in 1 .. 2 |-> 0],
      snum   |-> [i \in 1 .. 4 |-> 0] ]

(* Server Login Message at zero, then each field in turn at the values it is checked at *)
CheckedServerLoginMessage ==
    { ZeroServerLoginMessage }
        \cup { [ZeroServerLoginMessage EXCEPT !.result = one] : one \in Sample(2) }
        \cup { [ZeroServerLoginMessage EXCEPT !.snum = one] : one \in Sample(4) }

(***************************************************************************)
(* Server Close Connection Message: 7 bytes                                *)
(***************************************************************************)

ServerCloseConnectionMessage ==
    [ result  : Sample(2),
      snum    : Sample(4),
      channel : Sample(1) ]

EncodeServerCloseConnectionMessage(message) ==
    message.result
        \o message.snum
        \o message.channel

DecodeServerCloseConnectionMessage(bytes) ==
    LET result == ReadBytes(bytes, 2) IN IF ~result.ok THEN Fail ELSE
    LET snum == ReadBytes(result.rest, 4) IN IF ~snum.ok THEN Fail ELSE
    LET channel == ReadBytes(snum.rest, 1) IN IF ~channel.ok THEN Fail ELSE
    Ok([ result  |-> result.value,
         snum    |-> snum.value,
         channel |-> channel.value ], channel.rest)

ZeroServerCloseConnectionMessage ==
    [ result  |-> [i \in 1 .. 2 |-> 0],
      snum    |-> [i \in 1 .. 4 |-> 0],
      channel |-> [i \in 1 .. 1 |-> 0] ]

(* Server Close Connection Message at zero, then each field in turn at the values it is checked at *)
CheckedServerCloseConnectionMessage ==
    { ZeroServerCloseConnectionMessage }
        \cup { [ZeroServerCloseConnectionMessage EXCEPT !.result = one] : one \in Sample(2) }
        \cup { [ZeroServerCloseConnectionMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroServerCloseConnectionMessage EXCEPT !.channel = one] : one \in Sample(1) }

(***************************************************************************)
(* Server Channel Status Message: 7 bytes                                  *)
(***************************************************************************)

ServerChannelStatusMessage ==
    [ result  : Sample(2),
      snum    : Sample(4),
      channel : Sample(1) ]

EncodeServerChannelStatusMessage(message) ==
    message.result
        \o message.snum
        \o message.channel

DecodeServerChannelStatusMessage(bytes) ==
    LET result == ReadBytes(bytes, 2) IN IF ~result.ok THEN Fail ELSE
    LET snum == ReadBytes(result.rest, 4) IN IF ~snum.ok THEN Fail ELSE
    LET channel == ReadBytes(snum.rest, 1) IN IF ~channel.ok THEN Fail ELSE
    Ok([ result  |-> result.value,
         snum    |-> snum.value,
         channel |-> channel.value ], channel.rest)

ZeroServerChannelStatusMessage ==
    [ result  |-> [i \in 1 .. 2 |-> 0],
      snum    |-> [i \in 1 .. 4 |-> 0],
      channel |-> [i \in 1 .. 1 |-> 0] ]

(* Server Channel Status Message at zero, then each field in turn at the values it is checked at *)
CheckedServerChannelStatusMessage ==
    { ZeroServerChannelStatusMessage }
        \cup { [ZeroServerChannelStatusMessage EXCEPT !.result = one] : one \in Sample(2) }
        \cup { [ZeroServerChannelStatusMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroServerChannelStatusMessage EXCEPT !.channel = one] : one \in Sample(1) }

(***************************************************************************)
(* Server Transmission Message: 11 bytes                                   *)
(***************************************************************************)

ServerTransmissionMessage ==
    [ result      : Sample(2),
      snum        : Sample(4),
      state       : Sample(1),
      lstpacksent : Sample(4) ]

EncodeServerTransmissionMessage(message) ==
    message.result
        \o message.snum
        \o message.state
        \o message.lstpacksent

DecodeServerTransmissionMessage(bytes) ==
    LET result == ReadBytes(bytes, 2) IN IF ~result.ok THEN Fail ELSE
    LET snum == ReadBytes(result.rest, 4) IN IF ~snum.ok THEN Fail ELSE
    LET state == ReadBytes(snum.rest, 1) IN IF ~state.ok THEN Fail ELSE
    LET lstpacksent == ReadBytes(state.rest, 4) IN IF ~lstpacksent.ok THEN Fail ELSE
    Ok([ result      |-> result.value,
         snum        |-> snum.value,
         state       |-> state.value,
         lstpacksent |-> lstpacksent.value ], lstpacksent.rest)

ZeroServerTransmissionMessage ==
    [ result      |-> [i \in 1 .. 2 |-> 0],
      snum        |-> [i \in 1 .. 4 |-> 0],
      state       |-> [i \in 1 .. 1 |-> 0],
      lstpacksent |-> [i \in 1 .. 4 |-> 0] ]

(* Server Transmission Message at zero, then each field in turn at the values it is checked at *)
CheckedServerTransmissionMessage ==
    { ZeroServerTransmissionMessage }
        \cup { [ZeroServerTransmissionMessage EXCEPT !.result = one] : one \in Sample(2) }
        \cup { [ZeroServerTransmissionMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroServerTransmissionMessage EXCEPT !.state = one] : one \in Sample(1) }
        \cup { [ZeroServerTransmissionMessage EXCEPT !.lstpacksent = one] : one \in Sample(4) }

(***************************************************************************)
(* Server Retransmission Message: 19 bytes                                 *)
(***************************************************************************)

ServerRetransmissionMessage ==
    [ result  : Sample(2),
      snum    : Sample(4),
      state   : Sample(1),
      rid     : Sample(4),
      rrangeb : Sample(4),
      rrangee : Sample(4) ]

EncodeServerRetransmissionMessage(message) ==
    message.result
        \o message.snum
        \o message.state
        \o message.rid
        \o message.rrangeb
        \o message.rrangee

DecodeServerRetransmissionMessage(bytes) ==
    LET result == ReadBytes(bytes, 2) IN IF ~result.ok THEN Fail ELSE
    LET snum == ReadBytes(result.rest, 4) IN IF ~snum.ok THEN Fail ELSE
    LET state == ReadBytes(snum.rest, 1) IN IF ~state.ok THEN Fail ELSE
    LET rid == ReadBytes(state.rest, 4) IN IF ~rid.ok THEN Fail ELSE
    LET rrangeb == ReadBytes(rid.rest, 4) IN IF ~rrangeb.ok THEN Fail ELSE
    LET rrangee == ReadBytes(rrangeb.rest, 4) IN IF ~rrangee.ok THEN Fail ELSE
    Ok([ result  |-> result.value,
         snum    |-> snum.value,
         state   |-> state.value,
         rid     |-> rid.value,
         rrangeb |-> rrangeb.value,
         rrangee |-> rrangee.value ], rrangee.rest)

ZeroServerRetransmissionMessage ==
    [ result  |-> [i \in 1 .. 2 |-> 0],
      snum    |-> [i \in 1 .. 4 |-> 0],
      state   |-> [i \in 1 .. 1 |-> 0],
      rid     |-> [i \in 1 .. 4 |-> 0],
      rrangeb |-> [i \in 1 .. 4 |-> 0],
      rrangee |-> [i \in 1 .. 4 |-> 0] ]

(* Server Retransmission Message at zero, then each field in turn at the values it is checked at *)
CheckedServerRetransmissionMessage ==
    { ZeroServerRetransmissionMessage }
        \cup { [ZeroServerRetransmissionMessage EXCEPT !.result = one] : one \in Sample(2) }
        \cup { [ZeroServerRetransmissionMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroServerRetransmissionMessage EXCEPT !.state = one] : one \in Sample(1) }
        \cup { [ZeroServerRetransmissionMessage EXCEPT !.rid = one] : one \in Sample(4) }
        \cup { [ZeroServerRetransmissionMessage EXCEPT !.rrangeb = one] : one \in Sample(4) }
        \cup { [ZeroServerRetransmissionMessage EXCEPT !.rrangee = one] : one \in Sample(4) }

(***************************************************************************)
(* Server Authentication Challenge Message: 8 bytes                        *)
(***************************************************************************)

ServerAuthenticationChallengeMessage ==
    [ snum    : Sample(4),
      randnum : Sample(4) ]

EncodeServerAuthenticationChallengeMessage(message) ==
    message.snum
        \o message.randnum

DecodeServerAuthenticationChallengeMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET randnum == ReadBytes(snum.rest, 4) IN IF ~randnum.ok THEN Fail ELSE
    Ok([ snum    |-> snum.value,
         randnum |-> randnum.value ], randnum.rest)

ZeroServerAuthenticationChallengeMessage ==
    [ snum    |-> [i \in 1 .. 4 |-> 0],
      randnum |-> [i \in 1 .. 4 |-> 0] ]

(* Server Authentication Challenge Message at zero, then each field in turn at the values it is checked at *)
CheckedServerAuthenticationChallengeMessage ==
    { ZeroServerAuthenticationChallengeMessage }
        \cup { [ZeroServerAuthenticationChallengeMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroServerAuthenticationChallengeMessage EXCEPT !.randnum = one] : one \in Sample(4) }

(***************************************************************************)
(* Server General Error Message: 7 bytes                                   *)
(***************************************************************************)

ServerGeneralErrorMessage ==
    [ snum      : Sample(4),
      errortype : Sample(1),
      errorid   : Sample(2) ]

EncodeServerGeneralErrorMessage(message) ==
    message.snum
        \o message.errortype
        \o message.errorid

DecodeServerGeneralErrorMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET errortype == ReadBytes(snum.rest, 1) IN IF ~errortype.ok THEN Fail ELSE
    LET errorid == ReadBytes(errortype.rest, 2) IN IF ~errorid.ok THEN Fail ELSE
    Ok([ snum      |-> snum.value,
         errortype |-> errortype.value,
         errorid   |-> errorid.value ], errorid.rest)

ZeroServerGeneralErrorMessage ==
    [ snum      |-> [i \in 1 .. 4 |-> 0],
      errortype |-> [i \in 1 .. 1 |-> 0],
      errorid   |-> [i \in 1 .. 2 |-> 0] ]

(* Server General Error Message at zero, then each field in turn at the values it is checked at *)
CheckedServerGeneralErrorMessage ==
    { ZeroServerGeneralErrorMessage }
        \cup { [ZeroServerGeneralErrorMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroServerGeneralErrorMessage EXCEPT !.errortype = one] : one \in Sample(1) }
        \cup { [ZeroServerGeneralErrorMessage EXCEPT !.errorid = one] : one \in Sample(2) }

(***************************************************************************)
(* Server General Notification Message: 11 bytes                           *)
(***************************************************************************)

ServerGeneralNotificationMessage ==
    [ snum      : Sample(4),
      notiftype : Sample(1),
      notifid   : Sample(2),
      retrid    : Sample(4) ]

EncodeServerGeneralNotificationMessage(message) ==
    message.snum
        \o message.notiftype
        \o message.notifid
        \o message.retrid

DecodeServerGeneralNotificationMessage(bytes) ==
    LET snum == ReadBytes(bytes, 4) IN IF ~snum.ok THEN Fail ELSE
    LET notiftype == ReadBytes(snum.rest, 1) IN IF ~notiftype.ok THEN Fail ELSE
    LET notifid == ReadBytes(notiftype.rest, 2) IN IF ~notifid.ok THEN Fail ELSE
    LET retrid == ReadBytes(notifid.rest, 4) IN IF ~retrid.ok THEN Fail ELSE
    Ok([ snum      |-> snum.value,
         notiftype |-> notiftype.value,
         notifid   |-> notifid.value,
         retrid    |-> retrid.value ], retrid.rest)

ZeroServerGeneralNotificationMessage ==
    [ snum      |-> [i \in 1 .. 4 |-> 0],
      notiftype |-> [i \in 1 .. 1 |-> 0],
      notifid   |-> [i \in 1 .. 2 |-> 0],
      retrid    |-> [i \in 1 .. 4 |-> 0] ]

(* Server General Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedServerGeneralNotificationMessage ==
    { ZeroServerGeneralNotificationMessage }
        \cup { [ZeroServerGeneralNotificationMessage EXCEPT !.snum = one] : one \in Sample(4) }
        \cup { [ZeroServerGeneralNotificationMessage EXCEPT !.notiftype = one] : one \in Sample(1) }
        \cup { [ZeroServerGeneralNotificationMessage EXCEPT !.notifid = one] : one \in Sample(2) }
        \cup { [ZeroServerGeneralNotificationMessage EXCEPT !.retrid = one] : one \in Sample(4) }

(***************************************************************************)
(* Server Payload, selected by Server Message Type                         *)
(***************************************************************************)

ServerLoginMessageCode == 21324  \* "SL"
ServerCloseConnectionMessageCode == 21315  \* "SC"
ServerChannelStatusMessageCode == 21331  \* "SS"
ServerTransmissionMessageCode == 21332  \* "ST"
ServerRetransmissionMessageCode == 21330  \* "SR"
ServerAuthenticationChallengeMessageCode == 16707  \* "AC"
ServerGeneralErrorMessageCode == 18245  \* "GE"
ServerGeneralNotificationMessageCode == 18254  \* "GN"

ServerPayload ==
    [ tag : {ServerLoginMessageCode}, body : ServerLoginMessage ]
        \cup [ tag : {ServerCloseConnectionMessageCode}, body : ServerCloseConnectionMessage ]
        \cup [ tag : {ServerChannelStatusMessageCode}, body : ServerChannelStatusMessage ]
        \cup [ tag : {ServerTransmissionMessageCode}, body : ServerTransmissionMessage ]
        \cup [ tag : {ServerRetransmissionMessageCode}, body : ServerRetransmissionMessage ]
        \cup [ tag : {ServerAuthenticationChallengeMessageCode}, body : ServerAuthenticationChallengeMessage ]
        \cup [ tag : {ServerGeneralErrorMessageCode}, body : ServerGeneralErrorMessage ]
        \cup [ tag : {ServerGeneralNotificationMessageCode}, body : ServerGeneralNotificationMessage ]

EncodeServerPayload(message) ==
    CASE message.tag = ServerLoginMessageCode -> EncodeServerLoginMessage(message.body)
      [] message.tag = ServerCloseConnectionMessageCode -> EncodeServerCloseConnectionMessage(message.body)
      [] message.tag = ServerChannelStatusMessageCode -> EncodeServerChannelStatusMessage(message.body)
      [] message.tag = ServerTransmissionMessageCode -> EncodeServerTransmissionMessage(message.body)
      [] message.tag = ServerRetransmissionMessageCode -> EncodeServerRetransmissionMessage(message.body)
      [] message.tag = ServerAuthenticationChallengeMessageCode -> EncodeServerAuthenticationChallengeMessage(message.body)
      [] message.tag = ServerGeneralErrorMessageCode -> EncodeServerGeneralErrorMessage(message.body)
      [] message.tag = ServerGeneralNotificationMessageCode -> EncodeServerGeneralNotificationMessage(message.body)

DecodeServerPayload(tag, bytes) ==
    LET read ==
            CASE tag = ServerLoginMessageCode -> DecodeServerLoginMessage(bytes)
              [] tag = ServerCloseConnectionMessageCode -> DecodeServerCloseConnectionMessage(bytes)
              [] tag = ServerChannelStatusMessageCode -> DecodeServerChannelStatusMessage(bytes)
              [] tag = ServerTransmissionMessageCode -> DecodeServerTransmissionMessage(bytes)
              [] tag = ServerRetransmissionMessageCode -> DecodeServerRetransmissionMessage(bytes)
              [] tag = ServerAuthenticationChallengeMessageCode -> DecodeServerAuthenticationChallengeMessage(bytes)
              [] tag = ServerGeneralErrorMessageCode -> DecodeServerGeneralErrorMessage(bytes)
              [] tag = ServerGeneralNotificationMessageCode -> DecodeServerGeneralNotificationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerPayload == [tag |-> ServerLoginMessageCode, body |-> ZeroServerLoginMessage]

(* Each Server Payload in turn, at the values the message it names is checked at *)
CheckedServerPayload ==
    { [tag |-> ServerLoginMessageCode, body |-> one] : one \in CheckedServerLoginMessage }
        \cup { [tag |-> ServerCloseConnectionMessageCode, body |-> one] : one \in CheckedServerCloseConnectionMessage }
        \cup { [tag |-> ServerChannelStatusMessageCode, body |-> one] : one \in CheckedServerChannelStatusMessage }
        \cup { [tag |-> ServerTransmissionMessageCode, body |-> one] : one \in CheckedServerTransmissionMessage }
        \cup { [tag |-> ServerRetransmissionMessageCode, body |-> one] : one \in CheckedServerRetransmissionMessage }
        \cup { [tag |-> ServerAuthenticationChallengeMessageCode, body |-> one] : one \in CheckedServerAuthenticationChallengeMessage }
        \cup { [tag |-> ServerGeneralErrorMessageCode, body |-> one] : one \in CheckedServerGeneralErrorMessage }
        \cup { [tag |-> ServerGeneralNotificationMessageCode, body |-> one] : one \in CheckedServerGeneralNotificationMessage }

(***************************************************************************)
(* Server Packet                                                           *)
(***************************************************************************)

ServerPacket ==
    [ serverPayload : ServerPayload ]

EncodeServerPacket(message) ==
    EncodeUIntBE(message.serverPayload.tag, 2)
        \o EncodeServerPayload(message.serverPayload)

DecodeServerPacket(bytes) ==
    LET serverMessageType == ReadUIntBE(bytes, 2) IN IF ~serverMessageType.ok THEN Fail ELSE
    LET serverPayload == DecodeServerPayload(serverMessageType.value, serverMessageType.rest) IN IF ~serverPayload.ok THEN Fail ELSE
    Ok([ serverPayload |-> serverPayload.value ], serverPayload.rest)

ZeroServerPacket ==
    [ serverPayload |-> ZeroServerPayload ]

(* Server Packet at zero, then each field in turn at the values it is checked at *)
CheckedServerPacket ==
    { ZeroServerPacket }
        \cup { [ZeroServerPacket EXCEPT !.serverPayload = one] : one \in CheckedServerPayload }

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

(* Every Server Login Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerLoginMessage ==
    \A message \in CheckedServerLoginMessage :
        LET read == DecodeServerLoginMessage(EncodeServerLoginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Close Connection Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerCloseConnectionMessage ==
    \A message \in CheckedServerCloseConnectionMessage :
        LET read == DecodeServerCloseConnectionMessage(EncodeServerCloseConnectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Channel Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerChannelStatusMessage ==
    \A message \in CheckedServerChannelStatusMessage :
        LET read == DecodeServerChannelStatusMessage(EncodeServerChannelStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Transmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerTransmissionMessage ==
    \A message \in CheckedServerTransmissionMessage :
        LET read == DecodeServerTransmissionMessage(EncodeServerTransmissionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Retransmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerRetransmissionMessage ==
    \A message \in CheckedServerRetransmissionMessage :
        LET read == DecodeServerRetransmissionMessage(EncodeServerRetransmissionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Authentication Challenge Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerAuthenticationChallengeMessage ==
    \A message \in CheckedServerAuthenticationChallengeMessage :
        LET read == DecodeServerAuthenticationChallengeMessage(EncodeServerAuthenticationChallengeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server General Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerGeneralErrorMessage ==
    \A message \in CheckedServerGeneralErrorMessage :
        LET read == DecodeServerGeneralErrorMessage(EncodeServerGeneralErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server General Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerGeneralNotificationMessage ==
    \A message \in CheckedServerGeneralNotificationMessage :
        LET read == DecodeServerGeneralNotificationMessage(EncodeServerGeneralNotificationMessage(message))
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

(* A Server Payload is selected by the Server Message Type it is written under *)
SelectsServerPayload ==
    \A message \in CheckedServerPayload :
        LET sent == EncodeServerPayload(message)
            read == DecodeServerPayload(message.tag, sent)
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

(* Server Login Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerLoginMessage ==
    << [ value |-> [ result |-> Placed(1, 2),
                     snum   |-> Placed(3, 4) ],
         sent  |-> Placed(1, 6) ] >>

(* Server Login Message writes every byte where the model places it, and reads it from there *)
LayoutServerLoginMessage ==
    \A at \in DOMAIN LaidServerLoginMessage :
        LET laid == LaidServerLoginMessage[at]
            read == DecodeServerLoginMessage(laid.sent)
        IN  /\ EncodeServerLoginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Close Connection Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerCloseConnectionMessage ==
    << [ value |-> [ result  |-> Placed(1, 2),
                     snum    |-> Placed(3, 4),
                     channel |-> Placed(7, 1) ],
         sent  |-> Placed(1, 7) ] >>

(* Server Close Connection Message writes every byte where the model places it, and reads it from there *)
LayoutServerCloseConnectionMessage ==
    \A at \in DOMAIN LaidServerCloseConnectionMessage :
        LET laid == LaidServerCloseConnectionMessage[at]
            read == DecodeServerCloseConnectionMessage(laid.sent)
        IN  /\ EncodeServerCloseConnectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Channel Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerChannelStatusMessage ==
    << [ value |-> [ result  |-> Placed(1, 2),
                     snum    |-> Placed(3, 4),
                     channel |-> Placed(7, 1) ],
         sent  |-> Placed(1, 7) ] >>

(* Server Channel Status Message writes every byte where the model places it, and reads it from there *)
LayoutServerChannelStatusMessage ==
    \A at \in DOMAIN LaidServerChannelStatusMessage :
        LET laid == LaidServerChannelStatusMessage[at]
            read == DecodeServerChannelStatusMessage(laid.sent)
        IN  /\ EncodeServerChannelStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Transmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerTransmissionMessage ==
    << [ value |-> [ result      |-> Placed(1, 2),
                     snum        |-> Placed(3, 4),
                     state       |-> Placed(7, 1),
                     lstpacksent |-> Placed(8, 4) ],
         sent  |-> Placed(1, 11) ] >>

(* Server Transmission Message writes every byte where the model places it, and reads it from there *)
LayoutServerTransmissionMessage ==
    \A at \in DOMAIN LaidServerTransmissionMessage :
        LET laid == LaidServerTransmissionMessage[at]
            read == DecodeServerTransmissionMessage(laid.sent)
        IN  /\ EncodeServerTransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Retransmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerRetransmissionMessage ==
    << [ value |-> [ result  |-> Placed(1, 2),
                     snum    |-> Placed(3, 4),
                     state   |-> Placed(7, 1),
                     rid     |-> Placed(8, 4),
                     rrangeb |-> Placed(12, 4),
                     rrangee |-> Placed(16, 4) ],
         sent  |-> Placed(1, 19) ] >>

(* Server Retransmission Message writes every byte where the model places it, and reads it from there *)
LayoutServerRetransmissionMessage ==
    \A at \in DOMAIN LaidServerRetransmissionMessage :
        LET laid == LaidServerRetransmissionMessage[at]
            read == DecodeServerRetransmissionMessage(laid.sent)
        IN  /\ EncodeServerRetransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Authentication Challenge Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerAuthenticationChallengeMessage ==
    << [ value |-> [ snum    |-> Placed(1, 4),
                     randnum |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Server Authentication Challenge Message writes every byte where the model places it, and reads it from there *)
LayoutServerAuthenticationChallengeMessage ==
    \A at \in DOMAIN LaidServerAuthenticationChallengeMessage :
        LET laid == LaidServerAuthenticationChallengeMessage[at]
            read == DecodeServerAuthenticationChallengeMessage(laid.sent)
        IN  /\ EncodeServerAuthenticationChallengeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server General Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerGeneralErrorMessage ==
    << [ value |-> [ snum      |-> Placed(1, 4),
                     errortype |-> Placed(5, 1),
                     errorid   |-> Placed(6, 2) ],
         sent  |-> Placed(1, 7) ] >>

(* Server General Error Message writes every byte where the model places it, and reads it from there *)
LayoutServerGeneralErrorMessage ==
    \A at \in DOMAIN LaidServerGeneralErrorMessage :
        LET laid == LaidServerGeneralErrorMessage[at]
            read == DecodeServerGeneralErrorMessage(laid.sent)
        IN  /\ EncodeServerGeneralErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server General Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerGeneralNotificationMessage ==
    << [ value |-> [ snum      |-> Placed(1, 4),
                     notiftype |-> Placed(5, 1),
                     notifid   |-> Placed(6, 2),
                     retrid    |-> Placed(8, 4) ],
         sent  |-> Placed(1, 11) ] >>

(* Server General Notification Message writes every byte where the model places it, and reads it from there *)
LayoutServerGeneralNotificationMessage ==
    \A at \in DOMAIN LaidServerGeneralNotificationMessage :
        LET laid == LaidServerGeneralNotificationMessage[at]
            read == DecodeServerGeneralNotificationMessage(laid.sent)
        IN  /\ EncodeServerGeneralNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPacket ==
    << [ value |-> [ serverPayload |-> [tag |-> ServerLoginMessageCode, body |-> LaidServerLoginMessage[1].value] ],
         sent  |-> <<83, 76>> \o LaidServerLoginMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerCloseConnectionMessageCode, body |-> LaidServerCloseConnectionMessage[1].value] ],
         sent  |-> <<83, 67>> \o LaidServerCloseConnectionMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerChannelStatusMessageCode, body |-> LaidServerChannelStatusMessage[1].value] ],
         sent  |-> <<83, 83>> \o LaidServerChannelStatusMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerTransmissionMessageCode, body |-> LaidServerTransmissionMessage[1].value] ],
         sent  |-> <<83, 84>> \o LaidServerTransmissionMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerRetransmissionMessageCode, body |-> LaidServerRetransmissionMessage[1].value] ],
         sent  |-> <<83, 82>> \o LaidServerRetransmissionMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerAuthenticationChallengeMessageCode, body |-> LaidServerAuthenticationChallengeMessage[1].value] ],
         sent  |-> <<65, 67>> \o LaidServerAuthenticationChallengeMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerGeneralErrorMessageCode, body |-> LaidServerGeneralErrorMessage[1].value] ],
         sent  |-> <<71, 69>> \o LaidServerGeneralErrorMessage[1].sent ],
       [ value |-> [ serverPayload |-> [tag |-> ServerGeneralNotificationMessageCode, body |-> LaidServerGeneralNotificationMessage[1].value] ],
         sent  |-> <<71, 78>> \o LaidServerGeneralNotificationMessage[1].sent ] >>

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
